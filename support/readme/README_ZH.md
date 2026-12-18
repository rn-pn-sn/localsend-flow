<!-- [FLOW] Fork readme. On a merge, keep this file. -->

[Discord][discord] • [GitHub][github] • [GitHub LocalSend][github-localsend]

<img src="/support/readme/localflow-home.png" alt="LocalFlow 主界面">

[English (Default)](/README.md) • [中文](README_ZH.md) • [Русский](README_RU.md)

[discord]: https://discord.gg/GSRWmQNP87
[github]: https://github.com/rn-pn-sn/localsend-flow
[github-localsend]: https://github.com/localsend/localsend

## 导航

- [关于](#关于)
- [优势](#优势)
- [赞助](#赞助)
- [截图](#截图)
- [下载](#下载)
- [工作原理](#工作原理)
- [依赖层级](#依赖层级)
- [开始使用](#开始使用)
- [命令行界面](#命令行界面)
- [贡献](#贡献)
- [故障排查](#故障排查)
- [构建](#构建)
  - [Android](#android)
  - [iOS](#ios)
  - [macOS](#macos)
  - [Windows](#windows)
  - [Linux](#linux)

## 关于

LocalFlow 是 LocalSend 的专门分支，对文件传输有更细的控制。它用来管理大量设备和任务。

应用可用于 Android、macOS、Windows 和 Linux。

在 iOS 上可以使用，但不建议：受沙盒限制，许多核心功能不可用，因此目前请使用 LocalSend 客户端。面向越狱设备的单独版本会在以后开发。

## 优势

这个想法没有白费——项目明显加快了我的操作 🚀

- 可以为本机和收藏的设备设置颜色。
- 收藏的设备现在有流程（flow）。每个流程可以：
  - 选择保存文件夹
  - 选择筛选条件，让自动保存（Quick Save）选用这个流程
  - 选择收到文件后的动作（启动应用或打开文件）
  - 拒绝重复文件（同名文件）
  - 目前最多 3 个流程；如果需要更多，请告诉我们
- Android 客户端现在可以在后台接收文件。
- 新的 LocalFlow 配色。
- 可以选择字体。
- 其他一些小的界面改动。
- 客户端与原版 LocalSend 客户端完全兼容，并尽可能与它一起更新。

## 赞助

赞助事宜在 Mixin（12346288521）中商议。

## 截图

<p align="center">
  <img src="/support/readme/screenshot-devices.png" alt="附近的设备" width="200">
  &nbsp;
  <img src="/support/readme/screenshot-favorites.png" alt="收藏夹" width="200">
  &nbsp;
  <img src="/support/readme/screenshot-flows.png" alt="收藏设备的颜色与流程" width="200">
</p>
<p align="center">
  <img src="/support/readme/screenshot-receive.png" alt="来自 Thinger 的传入传输" width="200">
  &nbsp;
  <img src="/support/readme/screenshot-receive-sg.png" alt="来自 SG-One 的传入传输" width="200">
</p>

## 下载

建议从应用商店或软件包管理器下载本应用，因为应用没有自动更新。

| Windows                    | macOS                      | Linux                 | Android           | iOS              | Fire OS       |
|----------------------------|----------------------------|-----------------------|-------------------|------------------|---------------|
| ~~Winget~~                 | ~~App Store~~              | ~~Flathub~~           | ~~Play Store~~    | ~~App Store~~    | ~~Amazon~~    |
| ~~Scoop~~                  | ~~Homebrew~~               | ~~Nixpkgs~~           | ~~F-Droid~~       |                  |               |
| ~~Chocolatey~~             | [DMG Installer][latest]    | ~~Snap~~              | [APK][latest]     | [IPA][latest]    |               |
| [EXE Installer][latest]    |                            | ~~AUR~~               |                   |                  |               |
| [Portable ZIP][latest]     |                            | [TAR][latest]         |                   |                  |               |
|                            |                            | [DEB][latest]         |                   |                  |               |
|                            |                            | [AppImage][latest]    |                   |                  |               |

了解更多关于[发行渠道][]的信息。

[latest]: https://github.com/rn-pn-sn/localsend-flow/releases/latest
[发行渠道]: https://github.com/localsend/localsend/blob/main/CONTRIBUTING.md#distribution

**兼容性**

| 平台    | 最低版本   | 备注                                                                                                                          |
|---------|------------|-------------------------------------------------------------------------------------------------------------------------------|
| Android | 7.0        | 最后一个支持 Android 5 和 6 的版本是 v1.17.0。                                                                                |
| iOS     | 13.0       | 不建议使用本分支。受沙盒限制，许多核心功能不可用。请改用 [LocalSend](https://github.com/localsend/localsend)。                 |
| macOS   | 11 Big Sur | 请使用 OpenCore Legacy Patcher 2.0.2（见 [#1005](https://github.com/localsend/localsend/issues/1005#issuecomment-2449899384)） |
| Windows | 10         | 最后一个支持 Windows 7 的版本是 v1.15.4。                                                                                     |
| Linux   | 不适用     | 依赖：Gnome：`xdg-desktop-portal` 和 `xdg-desktop-portal-gtk`，KDE：`xdg-desktop-portal` 和 `xdg-desktop-portal-kde`          |

## 设置

多数情况下，LocalSend 开箱即用。如果发送或接收文件遇到问题，可能需要配置防火墙，允许 LocalSend 在本地网络上通信。

| 流量类型 | 协议     | 端口  | 操作 |
|----------|----------|-------|------|
| 传入     | TCP, UDP | 53317 | 允许 |
| 传出     | TCP, UDP | 任意  | 允许 |

在 Linux 上，以 `ufw` 为例：`sudo ufw allow 53317`。使用 `firewalld`：`sudo firewall-cmd --permanent --add-port=53317/tcp`、`sudo firewall-cmd --permanent --add-port=53317/udp`，然后执行 `sudo firewall-cmd --reload`。

另外，请确保关闭路由器上的 AP 隔离。通常默认是关闭的，但有些路由器会开启（尤其是访客网络）。
更多信息见[故障排查](#故障排查)。

**便携模式**

（在 v1.13.0 中引入）

在可执行文件所在目录创建一个名为 `settings.json` 的文件。
此文件可以为空。
应用会用这个文件保存设置，而不是默认位置。

**隐藏启动**

（更新于 v1.15.0）

要以隐藏方式启动应用（只在托盘中），使用 `--hidden` 参数（例如：`localsend_app.exe --hidden`）。

在 v1.14.0 及更早版本中，如果设置了 `autostart` 标志并且启用了隐藏设置，应用会隐藏启动。

## 工作原理

LocalSend 使用安全通信协议，让设备通过 REST API 相互通信。所有数据都通过 HTTPS 安全发送，TLS/SSL 证书在每台设备上即时生成，从而尽可能保证安全。

更多关于 LocalSend 协议的信息，请参阅[文档](https://github.com/localsend/protocol)。

## 依赖层级

![依赖层级](/support/docs/dependency-hierarchy.svg)

## 开始使用

要从源代码编译 LocalSend，请按以下步骤操作：

1. [直接](https://flutter.dev)安装 Flutter，或使用 [fvm](https://fvm.app)（所需版本见 [.fvmrc](/.fvmrc)）
2. 安装 [Rust](https://www.rust-lang.org/tools/install)
3. 克隆 `LocalSend` 仓库
4. 运行 `cd app` 进入 app 目录
5. 运行 `flutter pub get` 下载依赖
6. 运行 `flutter run` 启动应用

> [!NOTE]
> LocalSend 目前需要较旧的 Flutter 版本（见 [.fvmrc](/.fvmrc)），
> 因此构建问题可能是所需版本与系统已安装的 Flutter 版本不一致导致的。
> 为了让开发更一致，LocalSend 使用 [fvm](https://fvm.app) 管理此项目的 Flutter 版本。
> 安装 `fvm` 后，请运行 `fvm flutter`，而不是 `flutter`。

## 命令行界面

LocalSend CLI 是基于 LocalSend 协议 v2 的终端客户端。

[发布页](https://github.com/rn-pn-sn/localsend-flow/releases)上的 Linux CLI 归档提供 x86-64 和 ARM64。Alpine Linux 请使用 `-musl.tar.gz` 归档（静态 musl 二进制）；其他 Linux CLI 归档使用 glibc。

在 macOS 和 Linux 上，用 [Homebrew](https://brew.sh) 安装 CLI：

```shell
brew update
brew install localsend-cli
```

升级已有安装：

```shell
brew update
brew upgrade localsend-cli
```

运行 `localsend-cli --help` 可查看全部选项和快捷键。

用 `send` 命令发送一个或多个文件、目录，或两者混合：

```shell
localsend-cli send report.pdf photo.jpg ./project-backup
```

该命令会打开已发现设备的列表；交互选择目标设备，按 Enter 开始传输。

若不使用交互式设备列表而直接指定目标，请传入它的确切别名或 IP 地址：

```shell
localsend-cli send --to "Cute Tomato" report.pdf
localsend-cli send --to 192.168.27.26 report.pdf
```

别名必须能唯一确定一台已发现的设备。IP 地址会通过 HTTPS 在 LocalSend 的默认端口（`53317`）上直接探测。

要发送文本而不是文件，请把 `--text` 和 `--to` 一起使用。
传入 `-` 可从标准输入读取文本：

```shell
localsend-cli send --to "Cute Tomato" --text "https://localsend.org"
echo "Hello" | localsend-cli send --to "Cute Tomato" --text -
```

标准输入末尾的一个换行会被去掉。超过 64 KB 的文本会改为作为 `.txt` 文件发送。标准输入必须是 UTF-8，且不超过 16 MB；其他数据请作为文件发送。

目录会递归收集。所选根目录的名称和嵌套路径会在接收端保留。空目录不会发送，因为 LocalSend 传输的是文件条目，而不是目录条目。

## 贡献

LocalFlow 的目标，是让设备之间以及这些设备上的任务之间的交互尽可能快。只要服务于这个目标，任何实现都欢迎，包括不寻常的做法。

只接受 flow 层面的提交，并且必须遵循 [FORK.md](/FORK.md)。新的界面和逻辑放在 `app/lib/flow/`。对 LocalSend 应用本身的改动只能是带 `// [FLOW]` 注释的简短钩子。

没有 flow 钩子、直接改到 `localsend_app` 层面的变更会被拒绝。直接的代码修改和安全修复应提交到 [LocalSend](https://github.com/localsend/localsend) 仓库。

## 故障排查

| 问题       | 平台（发送端） | 平台（接收端） | 解决办法                                                                                              |
|------------|----------------|----------------|-------------------------------------------------------------------------------------------------------|
| 设备不可见 | 任何           | 任何           | 请关闭路由器上的 AP 隔离。如果开启了 AP 隔离，设备之间的连接会被禁止。                                |
| 设备不可见 | 任何           | Windows        | 请把网络配置为“专用”网络。网络为公用时，Windows 的限制更严格。                                        |
| 设备不可见 | macOS、iOS     | 任何           | 可以尝试在系统设置的“隐私”中切换“本地网络”权限。                                                      |
| 设备不可见 | 任何           | 任何           | 如果开启了 VPN，请允许本地/局域网流量，或暂时关闭 VPN。部分 VPN 默认会阻止本地网络连接。             |
| 设备不可见 | 任何           | 任何           | 使用手动发送，直接输入接收端的 IP 地址。如果这样可以，请把该设备加入收藏夹，之后会直接探测它。        |
| 速度太慢   | 任何           | 任何           | 使用 5 GHz；在两台设备上关闭加密                                                                      |
| 速度太慢   | 任何           | Android        | 已知问题。https://github.com/flutter-cavalry/saf_stream/issues/4                                      |

## 构建

以下命令仅供维护者使用。请在 `app` 目录下运行。

### Android

传统 APK

```bash
flutter build apk
```

用于 Google Play 的 AppBundle

```bash
flutter build appbundle
```

### iOS

```bash
flutter build ipa
```

### macOS

```bash
flutter build macos
```

### Windows

**传统方式**

```bash
flutter build windows
```

**本地 MSIX 应用**

```bash
flutter pub run msix:create
```

**商店就绪版**

```bash
flutter pub run msix:create --store
```

### Linux

**传统方式**

```bash
flutter build linux
```

**AppImage**

```bash
appimage-builder --recipe AppImageBuilder.yml
```

**Snap**

说明见 [localsend/snap/README.md](https://github.com/localsend/snap/blob/main/README.md)。
