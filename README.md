# DeepSeek Harness Desktop — Intel (x86_64) macOS builds

Unofficial Intel macOS builds of [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) Desktop, built from official upstream release tags. **Not affiliated with or endorsed by DeepSeek.**

非官方 Intel（x86_64）macOS 桌面版构建，基于上游官方 release tag 构建，与 DeepSeek 官方无关。

## Download / 下载

- Releases: <https://github.com/zhaojian000/deepseek-desktop-mac-intel/releases>
- Asset: `deepseek-desktop-mac-intel.dmg`
- Each release also includes `SHA256SUMS.txt` and `BUILD_INFO.txt`.

## Requirements / 系统要求

- Intel Mac (x86_64)
- macOS 13.5 (Ventura) or later
- The app is ad-hoc signed and **not notarized**. On first launch, allow it in **System Settings → Privacy & Security**, or run:

```sh
xattr -dr com.apple.quarantine "/Applications/DeepSeek Harness.app"
```

## Notes / 说明

- The app inside the DMG is `DeepSeek Harness.app`; only the DMG filename is `deepseek-desktop-mac-intel.dmg`.
- Manual updates only; the unsigned build has no auto-update feed.
- Verify the SHA-256 against `SHA256SUMS.txt` before installing.
- Built from upstream tag `dsh-v<version>`; `BUILD_INFO.txt` records the tag, commit, build time and minimum macOS.
- Upstream license is MIT; see [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Build / 构建

```sh
npx -y pnpm@11.28.5 run package:desktop:mac:x64:unsigned
```

On Intel macOS, pnpm 11.28.5 has no darwin-x64 standalone binary, so this repository uses the JS package through `npx` with `npm_config_manage_package_manager_versions=false`.

## Automation / 自动更新

`scripts/build-release.sh` checks the official desktop stable version feed, verifies the matching `dsh-v<version>` tag in the upstream repository, builds the Intel DMG in a dedicated git worktree, and publishes a GitHub Release.

`scripts/install-launchd.sh` installs a daily per-user LaunchAgent that runs the script. Logs: `~/Library/Logs/dsh-intel-release.log`.

```sh
./scripts/install-launchd.sh
```

Environment overrides: `UPSTREAM_REPO`, `WORKTREE_DIR`, `RELEASE_REPO`, `PROXY_URL`, `FEED_URL`, `NODE_BIN_DIR`, `PUBLISH_ONLY=1`.

## License

MIT — see [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
