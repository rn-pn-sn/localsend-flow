<!-- [FLOW] Fork readme. On a merge, keep this file. -->

[Discord][discord] • [GitHub][github] • [GitHub LocalSend][github-localsend]

<img src="support/readme/localflow-home.png" alt="LocalFlow home screen">

[English (Default)](README.md) • [中文](/support/readme/README_ZH.md) • [Русский](/support/readme/README_RU.md)

[discord]: https://discord.gg/GSRWmQNP87
[github]: https://github.com/rn-pn-sn/localsend-flow
[github-localsend]: https://github.com/localsend/localsend

## Navigation

- [About](#about)
- [Advantages](#advantages)
- [Sponsors](#sponsors)
- [Screenshots](#screenshots)
- [Download](#download)
- [How It Works](#how-it-works)
- [Dependency Hierarchy](#dependency-hierarchy)
- [Getting Started](#getting-started)
- [Command Line Interface](#command-line-interface)
- [Contributing](#contributing)
- [Troubleshooting](#troubleshooting)
- [Building](#building)
  - [Android](#android)
  - [iOS](#ios)
  - [macOS](#macos)
  - [Windows](#windows)
  - [Linux](#linux)

## About

LocalFlow is a specialized fork of LocalSend that offers a deeper level of control over file transfers. It is designed specifically to facilitate the management of a large number of devices and tasks.

The application is available for Android, macOS, Windows, and Linux.

On iOS it can be used, but that is not recommended: many core features are unavailable due to sandbox restrictions, so at the moment the LocalSend client is the one to use. A separate version for jailbroken devices will be developed in the future.

## Advantages

My idea paid off - this project significantly sped up my interaction 🚀

- Set a color for your device and for favorite devices.
- Favorite devices now have flows. Each flow lets you:
  - choose a save folder
  - choose a filter that picks this flow for Quick Save
  - choose an action after the files are received (launch an app or open a file)
  - reject duplicates (files with the same name)
  - use up to 3 flows for now; let us know if you need more
- The Android client can now receive files in the background.
- A new LocalFlow color scheme.
- Choose a font.
- Other small interface changes.
- The client is fully compatible with the original LocalSend client and is updated along with it whenever possible.

## Sponsors

Sponsorship is discussed in Mixin (12346288521).

## Screenshots

<p align="center">
  <img src="support/readme/screenshot-devices.png" alt="Nearby devices" width="200">
  &nbsp;
  <img src="support/readme/screenshot-favorites.png" alt="Favorites" width="200">
  &nbsp;
  <img src="support/readme/screenshot-flows.png" alt="Favorite color and flows" width="200">
</p>
<p align="center">
  <img src="support/readme/screenshot-receive.png" alt="Incoming transfer from Thinger" width="200">
  &nbsp;
  <img src="support/readme/screenshot-receive-sg.png" alt="Incoming transfer from SG-One" width="200">
</p>

## Download

It is recommended to download the app either from an app store or from a package manager because the app does not have an auto-update.

| Windows                    | macOS                      | Linux                 | Android           | iOS              | Fire OS       |
|----------------------------|----------------------------|-----------------------|-------------------|------------------|---------------|
| ~~Winget~~                 | ~~App Store~~              | ~~Flathub~~           | ~~Play Store~~    | ~~App Store~~    | ~~Amazon~~    |
| ~~Scoop~~                  | ~~Homebrew~~               | ~~Nixpkgs~~           | ~~F-Droid~~       |                  |               |
| ~~Chocolatey~~             | [DMG Installer][latest]    | ~~Snap~~              | [APK][latest]     |                  |               |
| [EXE Installer][latest]    |                            | ~~AUR~~               |                   |                  |               |
| [Portable ZIP][latest]     |                            | [TAR][latest]         |                   |                  |               |
|                            |                            | [DEB][latest]         |                   |                  |               |
|                            |                            | [AppImage][latest]    |                   |                  |               |

Read more about [distribution channels][].

[latest]: https://github.com/rn-pn-sn/localsend-flow/releases/latest
[distribution channels]: https://github.com/localsend/localsend/blob/main/CONTRIBUTING.md#distribution

**Compatibility**

| Platform | Minimum Version | Note                                                                                                                        |
|----------|-----------------|-----------------------------------------------------------------------------------------------------------------------------|
| Android  | 7.0             | The last version to support Android 5 and 6 is v1.17.0.                                                                     |
| iOS      | 13.0            | Using this fork is not recommended. Many core features are unavailable due to sandbox restrictions. Use [LocalSend](https://github.com/localsend/localsend) instead. |
| macOS    | 11 Big Sur      | Use OpenCore Legacy Patcher 2.0.2 (See [#1005](https://github.com/localsend/localsend/issues/1005#issuecomment-2449899384)) |
| Windows  | 10              | The last version to support Windows 7 is v1.15.4.   |
| Linux    | N.A.            | Deps: Gnome: `xdg-desktop-portal` and `xdg-desktop-portal-gtk`, KDE: `xdg-desktop-portal` and `xdg-desktop-portal-kde`      |

## Setup

In most cases, LocalSend should work out of the box. However, if you are having trouble sending or receiving files, you may need to configure your firewall to allow LocalSend to communicate over your local network.

| Traffic Type | Protocol | Port  | Action |
|--------------|----------|-------|--------|
| Incoming     | TCP, UDP | 53317 | Allow  |
| Outgoing     | TCP, UDP | Any   | Allow  |

On Linux, for example with `ufw`: `sudo ufw allow 53317`. With `firewalld`: `sudo firewall-cmd --permanent --add-port=53317/tcp`, `sudo firewall-cmd --permanent --add-port=53317/udp`, then `sudo firewall-cmd --reload`.

Also make sure to disable AP isolation on your router. It should be usually disabled by default but some routers may have it enabled (especially guest networks).
See [troubleshooting](#troubleshooting) for more information.

**Portable Mode**

(Introduced in v1.13.0)

Create a file named `settings.json` located in the same directory as the executable.
This file can be empty.
The app will use this file to store settings instead of the default location.

**Start hidden**

(Updated in v1.15.0)

To start the app hidden (only in tray), use the `--hidden` flag (example: `localsend_app.exe --hidden`).

On v1.14.0 and earlier, the app starts hidden if `autostart` flag is set, and the hidden setting is enabled.

## How It Works

LocalSend uses a secure communication protocol that allows devices to communicate with each other using a REST API. All data is sent securely over HTTPS, and the TLS/SSL certificate is generated on the fly on each device, ensuring maximum security.

For more information on the LocalSend Protocol, see the [documentation](https://github.com/localsend/protocol).

## Dependency Hierarchy

![Dependency hierarchy](support/docs/dependency-hierarchy.svg)

## Getting Started

To compile LocalSend from the source code, follow these steps:

1. Install Flutter [directly](https://flutter.dev) or using [fvm](https://fvm.app) (see [version required](.fvmrc))
2. Install [Rust](https://www.rust-lang.org/tools/install)
3. Clone the `LocalSend` repository
4. Run `cd app` to enter the app directory
5. Run `flutter pub get` to download dependencies
6. Run `flutter run` to start the app

> [!NOTE]
> LocalSend currently requires an older Flutter version (specified in [.fvmrc](.fvmrc))
> and thus build issues may be caused by a mismatch between the required and the (system-wide) installed Flutter version.  
> To make development more consistent, LocalSend uses [fvm](https://fvm.app) to manage the project Flutter version.
> After installing `fvm`, run `fvm flutter` instead of `flutter`.

## Command Line Interface

The LocalSend CLI is a terminal client built on LocalSend Protocol v2.

Linux CLI archives on the [releases page](https://github.com/rn-pn-sn/localsend-flow/releases) are available for x86-64 and ARM64. Use the `-musl.tar.gz` archives for Alpine Linux (static musl binaries); the other Linux CLI archives use glibc.

On macOS and Linux, install the CLI with [Homebrew](https://brew.sh):

```shell
brew update
brew install localsend-cli
```

To upgrade an existing installation:

```shell
brew update
brew upgrade localsend-cli
```

Run `localsend-cli --help` to see every available option and hotkey.

Use the `send` command with one or more files, directories, or a mixture of both:

```shell
localsend-cli send report.pdf photo.jpg ./project-backup
```

The command opens the discovered-device list; select the destination interactively
and press Enter to start the transfer.

To select the destination without an interactive device list, pass its exact alias
or IP address:

```shell
localsend-cli send --to "Cute Tomato" report.pdf
localsend-cli send --to 192.168.27.26 report.pdf
```

An alias must uniquely identify a discovered device. An IP address is probed directly
over HTTPS on LocalSend's default port (`53317`).

To send a text message instead of files, use `--text` together with `--to`.
Pass `-` to read the text from stdin:

```shell
localsend-cli send --to "Cute Tomato" --text "https://localsend.org"
echo "Hello" | localsend-cli send --to "Cute Tomato" --text -
```

A single trailing line break is dropped from stdin. Text longer than 64 KB is sent as
a `.txt` file instead. Stdin must be UTF-8 and at most 16 MB; send other data as a file.

Directories are collected recursively. Their selected root names and nested paths
are preserved on the receiver. Empty directories are not sent because LocalSend
transfers file entries rather than directory entries.

## Contributing

The goal of LocalFlow is to make interaction between devices, and the tasks on those devices, as fast as possible. Any implementation is welcome when it serves that goal, including unusual ones.

Commits are accepted only at the flow level, and they must follow [FORK.md](FORK.md). New UI and logic go in `app/lib/flow/`. A touch of the LocalSend app is only a short hook with a `// [FLOW]` comment.

A change to the `localsend_app` level with no flow hook is rejected. Direct code changes and security fixes belong in the [LocalSend](https://github.com/localsend/localsend) repository.

## Troubleshooting

| Issue              | Platform (Sending) | Platform (Receiving) | Solution                                                                                                                                |
|--------------------|--------------------|----------------------|-----------------------------------------------------------------------------------------------------------------------------------------|
| Device not visible | Any                | Any                  | Make sure to disable AP-Isolation on your router. If it is enabled, connections between devices are forbidden.                          |
| Device not visible | Any                | Windows              | Make sure to configure your network as a "private" network. Windows might be more restrictive when the network is configured as public. |
| Device not visible | macOS, iOS         | Any                  | You can try to toggle the "Local Network" permission under "Privacy" in the OS settings.                                                |
| Device not visible | Any                | Any                  | If a VPN is active, allow local/LAN traffic or temporarily disable the VPN. Some VPNs block local network connections by default.       |
| Device not visible | Any                | Any                  | Use manual sending to enter the receiver's IP address directly. If that works, add the device to favorites so it is probed directly.    |
| Speed too slow     | Any                | Any                  | Use 5 Ghz; Disable encryption on both devices                                                                                           |
| Speed too slow     | Any                | Android              | Known issue. https://github.com/flutter-cavalry/saf_stream/issues/4                                                                     |

## Building

These commands are intended for maintainers only. Make sure to run them from the `app` directory.

### Android

Traditional APK

```bash
flutter build apk
```

AppBundle for Google Play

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

**Traditional**

```bash
flutter build windows
```

**Local MSIX App**

```bash
flutter pub run msix:create
```

**Store ready**

```bash
flutter pub run msix:create --store
```

### Linux

**Traditional**

```bash
flutter build linux
```

**AppImage**

```bash
appimage-builder --recipe AppImageBuilder.yml
```

**Snap**

Instructions in [localsend/snap/README.md](https://github.com/localsend/snap/blob/main/README.md)
