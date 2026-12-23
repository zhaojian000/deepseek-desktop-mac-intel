# DeepSeek Harness Desktop — Intel (x86_64) macOS 非官方构建

[简体中文](#简体中文) | [English](#english)

## 简体中文

本仓库发布 DeepSeek Harness Desktop 的 Intel（x86_64）macOS 安装包，基于上游官方 release tag 构建。非官方构建，与 DeepSeek 官方无关。

### 下载

- Releases：<https://github.com/zhaojian000/deepseek-desktop-mac-intel/releases>
- 安装包：`deepseek-desktop-mac-intel.dmg`
- 每个 Release 附带 `SHA256SUMS.txt`（校验）和 `BUILD_INFO.txt`（版本、tag、commit、构建时间）

### 国内加速

GitHub 直连较慢时，可在原下载链接前拼接第三方镜像前缀（如 `https://gh-proxy.com/`）：

```sh
curl -L -C - -o deepseek-desktop-mac-intel.dmg \
  "https://gh-proxy.com/https://github.com/zhaojian000/deepseek-desktop-mac-intel/releases/download/v<version>/deepseek-desktop-mac-intel.dmg"
```

镜像为第三方转发，可用性不保证；下载后务必校验 SHA-256：

```sh
shasum -a 256 deepseek-desktop-mac-intel.dmg
```

### 安装

要求：Intel Mac，macOS 13.5 或更高。

1. 打开 DMG，将 `DeepSeek Harness.app` 拖到 `/Applications`
2. 首次打开若被拦截：系统设置 → 隐私与安全性 → 仍要打开，或执行：

```sh
xattr -dr com.apple.quarantine "/Applications/DeepSeek Harness.app"
```

### 说明

- 应用使用 ad-hoc 签名，未经过 Apple 公证
- 仅手动更新，不包含自动更新
- DMG 内应用名为 `DeepSeek Harness.app`，只有 DMG 文件名是 `deepseek-desktop-mac-intel.dmg`
- 源码来自上游 tag `dsh-v<version>`；许可证与第三方声明见 [LICENSE](LICENSE)、[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)

## English

This repository publishes Intel (x86_64) macOS installers for DeepSeek Harness Desktop, built from official upstream release tags. Unofficial builds; not affiliated with or endorsed by DeepSeek.

### Download

- Releases: <https://github.com/zhaojian000/deepseek-desktop-mac-intel/releases>
- Installer: `deepseek-desktop-mac-intel.dmg`
- Each release includes `SHA256SUMS.txt` (checksum) and `BUILD_INFO.txt` (version, tag, commit, build time)

### China mirror

If GitHub downloads are slow in mainland China, prepend a third-party mirror prefix (e.g. `https://gh-proxy.com/`) to the original download URL:

```sh
curl -L -C - -o deepseek-desktop-mac-intel.dmg \
  "https://gh-proxy.com/https://github.com/zhaojian000/deepseek-desktop-mac-intel/releases/download/v<version>/deepseek-desktop-mac-intel.dmg"
```

Mirrors are third-party relays with no availability guarantee; always verify the SHA-256 after downloading:

```sh
shasum -a 256 deepseek-desktop-mac-intel.dmg
```

### Install

Requirements: Intel Mac, macOS 13.5 or later.

1. Open the DMG and drag `DeepSeek Harness.app` to `/Applications`
2. If blocked on first launch, approve it in System Settings → Privacy & Security → Open Anyway, or run:

```sh
xattr -dr com.apple.quarantine "/Applications/DeepSeek Harness.app"
```

### Notes

- Ad-hoc signed, not notarized by Apple
- Manual updates only, no auto-update
- The app inside is named `DeepSeek Harness.app`; only the DMG filename is `deepseek-desktop-mac-intel.dmg`
- Source comes from upstream tag `dsh-v<version>`; see [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)
