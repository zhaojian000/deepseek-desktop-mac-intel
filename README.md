# DeepSeek Harness Desktop — Intel (x86_64) macOS 非官方构建

本仓库发布 [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) Desktop 的 Intel（x86_64）macOS 构建，基于上游官方 release tag 构建。**非官方构建，与 DeepSeek 官方无关，也不代表官方背书。**

## 下载

- Releases：<https://github.com/zhaojian000/deepseek-desktop-mac-intel/releases>
- 安装包：`deepseek-desktop-mac-intel.dmg`
- 每个 Release 同时提供 `SHA256SUMS.txt` 和 `BUILD_INFO.txt`

## 系统要求

- Intel Mac（x86_64）
- macOS 13.5（Ventura）或更高版本
- 应用使用 ad-hoc 签名，**未经过 Apple 公证**

## 安装

1. 打开 DMG，把 `DeepSeek Harness.app` 拖到 `/Applications`
2. 首次打开如果被 Gatekeeper 拦截，到 **系统设置 → 隐私与安全性** 点击“仍要打开”，或执行：

```sh
xattr -dr com.apple.quarantine "/Applications/DeepSeek Harness.app"
```

## 说明

- DMG 内应用名为 `DeepSeek Harness.app`，只有 DMG 文件名是 `deepseek-desktop-mac-intel.dmg`
- 仅支持手动更新；未签名构建不包含自动更新 feed
- 安装前请用 Release 中的 `SHA256SUMS.txt` 校验 SHA-256
- 构建来源是上游 tag `dsh-v<version>`；`BUILD_INFO.txt` 记录 tag、commit、构建时间和最低系统版本
- 上游代码使用 MIT 许可证；第三方声明见 [LICENSE](LICENSE) 和 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)

## 构建

```sh
npx -y pnpm@11.28.5 run package:desktop:mac:x64:unsigned
```

在 Intel macOS 上，pnpm 11.28.5 没有 darwin-x64 独立二进制，因此本仓库通过 `npx` 运行 JS 版 pnpm，并设置 `npm_config_manage_package_manager_versions=false`。

## 自动更新

`scripts/build-release.sh` 会检查官方桌面 stable 版本 feed，确认上游存在对应的 `dsh-v<version>` tag，在独立源码目录 `/Users/zhaojian/workSpace/dsh-intel-src` 中同步并检出该 tag、构建 Intel DMG，然后发布 GitHub Release。

`scripts/install-launchd.sh` 会安装一个每日运行的用户级 LaunchAgent。日志位于 `~/Library/Logs/dsh-intel-release.log`。

```sh
./scripts/install-launchd.sh
```

可用环境变量覆盖：`BUILD_DIR`、`SEED_REPO`、`REPO_URL`、`RELEASE_REPO`、`PROXY_URL`、`FEED_URL`、`NODE_BIN_DIR`、`PUBLISH_ONLY=1`。

## 许可证

MIT，见 [LICENSE](LICENSE) 和 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
