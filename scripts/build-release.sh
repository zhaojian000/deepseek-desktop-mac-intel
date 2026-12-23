#!/bin/zsh
# Check the official DeepSeek Harness desktop stable feed, sync the matching
# upstream tag into a standalone source directory, build the Intel (x86_64)
# unsigned DMG, and publish it as a GitHub Release in RELEASE_REPO.
set -euo pipefail

BUILD_DIR="${BUILD_DIR:-/Users/zhaojian/workSpace/dsh-intel-src}"
SEED_REPO="${SEED_REPO:-/Users/zhaojian/workSpace/deepseek-harness}"
REPO_URL="${REPO_URL:-https://github.com/deepseek-ai/deepseek-harness.git}"
RELEASE_REPO="${RELEASE_REPO:-zhaojian000/deepseek-desktop-mac-intel}"
PROXY_URL="${PROXY_URL:-http://127.0.0.1:7897}"
FEED_URL="${FEED_URL:-https://download.deepseek.com/dsh-desk/feeds/mac-arm64/stable-mac.yml}"
NODE_BIN_DIR="${NODE_BIN_DIR:-/Users/zhaojian/.nvm/versions/node/v24.22.2/bin}"
PUBLISH_ONLY="${PUBLISH_ONLY:-0}"

export PATH="$NODE_BIN_DIR:/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export CI=true
export npm_config_manage_package_manager_versions=false
export NODE_USE_ENV_PROXY=1
export ELECTRON_GET_USE_PROXY=1
export NO_PROXY=localhost,127.0.0.1,::1

if [[ -n "$PROXY_URL" ]]; then
  proxy_hostport="${PROXY_URL#http://}"
  proxy_host="${proxy_hostport%%:*}"
  proxy_port="${proxy_hostport##*:}"
  if nc -z "$proxy_host" "$proxy_port" >/dev/null 2>&1; then
    export HTTP_PROXY="$PROXY_URL" HTTPS_PROXY="$PROXY_URL"
    export npm_config_proxy="$PROXY_URL" npm_config_https_proxy="$PROXY_URL"
    export DSH_DESKTOP_MACOS_DOWNLOAD_PROXY="$PROXY_URL"
  fi
fi

LOG_FILE="${LOG_FILE:-$HOME/Library/Logs/dsh-intel-release.log}"
log() { print -r -- "[$(date -u +%FT%TZ)] $*"; }
notify() { osascript -e "display notification \"$1\" with title \"DSH Intel release\"" >/dev/null 2>&1 || true; }

LOCK_DIR="${TMPDIR:-/tmp}/dsh-intel-release.lock"
if ! mkdir "$LOCK_DIR" 2>/dev/null; then
  log "another build-release run is already active"
  exit 0
fi
trap 'rmdir "$LOCK_DIR" 2>/dev/null || true' EXIT

VERSION=$(curl -fsSL --max-time 30 "$FEED_URL" | sed -n 's/^version:[[:space:]]*//p' | head -1 | tr -d '\r')
if [[ -z "$VERSION" ]]; then
  log "cannot read official version from $FEED_URL"
  notify "无法读取官方版本"
  exit 1
fi
log "official version: $VERSION"

if gh release view "v$VERSION" --repo "$RELEASE_REPO" >/dev/null 2>&1; then
  log "release v$VERSION already exists in $RELEASE_REPO; skipping"
  exit 0
fi

TAG="dsh-v$VERSION"
if [[ "$PUBLISH_ONLY" != 1 ]]; then
  if [[ ! -d "$BUILD_DIR/.git" ]]; then
    log "creating source directory $BUILD_DIR"
    if [[ -d "$SEED_REPO/.git" ]]; then
      git clone --local "$SEED_REPO" "$BUILD_DIR"
      git -C "$BUILD_DIR" remote set-url origin "$REPO_URL"
    else
      git clone "$REPO_URL" "$BUILD_DIR"
    fi
    if [[ -d "$SEED_REPO/apps/desktop/.desktop-build/downloads" ]]; then
      mkdir -p "$BUILD_DIR/apps/desktop/.desktop-build"
      cp -R "$SEED_REPO/apps/desktop/.desktop-build/downloads" "$BUILD_DIR/apps/desktop/.desktop-build/"
    fi
  fi

  git -C "$BUILD_DIR" fetch --tags --quiet
  COMMIT=$(git -C "$BUILD_DIR" rev-parse "refs/tags/$TAG^{commit}" 2>/dev/null) || {
    log "official tag $TAG is not available from $REPO_URL"
    notify "官方标签 $TAG 尚未出现"
    exit 1
  }
  git -C "$BUILD_DIR" checkout --detach "$TAG" --quiet
  git -C "$BUILD_DIR" reset --hard --quiet "$TAG"
  git -C "$BUILD_DIR" clean -fd --quiet
  log "synced $TAG ($COMMIT) in $BUILD_DIR"

  (
    cd "$BUILD_DIR"
    npx -y pnpm@11.28.5 install --frozen-lockfile
    npx -y pnpm@11.28.5 run package:desktop:mac:x64:unsigned
  ) 2>&1 | tee -a "$LOG_FILE"
else
  COMMIT=$(git -C "$BUILD_DIR" rev-parse "refs/tags/$TAG^{commit}" 2>/dev/null || echo unknown)
  log "PUBLISH_ONLY=1; using existing DMG for $VERSION in $BUILD_DIR"
fi

SRC="$BUILD_DIR/apps/desktop/.desktop-build/targets/mac-x64/unsigned-artifacts/deepseek-harness-$VERSION-mac-x64-unsigned.dmg"
if [[ ! -f "$SRC" ]]; then
  log "DMG not found: $SRC"
  notify "未找到 $VERSION 的 DMG"
  exit 1
fi

STAGE=$(mktemp -d "${TMPDIR:-/tmp}/dsh-release.XXXXXX")
cp "$SRC" "$STAGE/deepseek-desktop-mac-intel.dmg"
(cd "$STAGE" && shasum -a 256 deepseek-desktop-mac-intel.dmg > SHA256SUMS.txt)
SHA=$(awk '{print $1}' "$STAGE/SHA256SUMS.txt")
{
  print -r -- "version: $VERSION"
  print -r -- "tag: $TAG"
  print -r -- "commit: $COMMIT"
  print -r -- "built_at: $(date -u +%FT%TZ)"
  print -r -- "target: mac-x64 (Intel x86_64)"
  print -r -- "signing: ad-hoc, not notarized"
  print -r -- "minimum_macos: 13.5 (app plist 13.0, bundled Node minos 13.5)"
  print -r -- "sha256: $SHA"
  print -r -- "source: https://github.com/deepseek-ai/deepseek-harness/releases/tag/$TAG"
  print -r -- "cta: unofficial build; not affiliated with or endorsed by DeepSeek"
} > "$STAGE/BUILD_INFO.txt"
cat > "$STAGE/RELEASE_NOTES.md" <<EOF
## English

Unofficial Intel (x86_64) macOS build of DeepSeek Harness Desktop, built from upstream tag \`$TAG\` (\`$COMMIT\`).

- Unsigned and not notarized. On first launch approve it in System Settings → Privacy & Security, or run \`xattr -dr com.apple.quarantine "/Applications/DeepSeek Harness.app"\`.
- Requires macOS 13.5 or later on an Intel Mac.
- Manual updates only; no auto-update feed.
- Verify \`SHA256SUMS.txt\` before installing.
- In mainland China, if GitHub downloads are slow, prepend a mirror prefix (e.g. \`https://gh-proxy.com/\`) to the download URL, then verify the SHA-256.
- Not affiliated with or endorsed by DeepSeek. Upstream source code is MIT-licensed.

## 简体中文

基于上游 tag \`$TAG\`（\`$COMMIT\`）构建的 DeepSeek Harness Desktop Intel（x86_64）macOS 非官方版本。

- 未签名且未公证。首次打开若被拦截，请在系统设置 → 隐私与安全性中点击“仍要打开”，或执行 \`xattr -dr com.apple.quarantine "/Applications/DeepSeek Harness.app"\`。
- 要求 Intel Mac，macOS 13.5 或更高。
- 仅手动更新，不包含自动更新。
- 安装前请用 \`SHA256SUMS.txt\` 校验。
- 国内下载较慢时可在链接前拼接镜像前缀（如 \`https://gh-proxy.com/\`），下载后请校验 SHA-256。
- 非官方构建，与 DeepSeek 官方无关。上游源码为 MIT 许可。
EOF

if [[ "$VERSION" == *-* ]]; then
  gh release create "v$VERSION" \
    "$STAGE/deepseek-desktop-mac-intel.dmg" "$STAGE/SHA256SUMS.txt" "$STAGE/BUILD_INFO.txt" \
    --repo "$RELEASE_REPO" \
    --title "DeepSeek Harness Desktop $VERSION (Intel x86_64)" \
    --notes-file "$STAGE/RELEASE_NOTES.md" --prerelease
else
  gh release create "v$VERSION" \
    "$STAGE/deepseek-desktop-mac-intel.dmg" "$STAGE/SHA256SUMS.txt" "$STAGE/BUILD_INFO.txt" \
    --repo "$RELEASE_REPO" \
    --title "DeepSeek Harness Desktop $VERSION (Intel x86_64)" \
    --notes-file "$STAGE/RELEASE_NOTES.md"
fi

rm -rf "$STAGE"
log "published v$VERSION (sha256 $SHA)"
notify "已发布 Intel DMG $VERSION"
