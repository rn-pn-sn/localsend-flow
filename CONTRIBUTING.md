<!-- [FLOW] Fork contributing guide. On a merge, keep this file. -->

# Contributing to LocalFlow

LocalFlow is a fork of [LocalSend](https://github.com/localsend/localsend). Its goal is to make interaction between devices, and the tasks on those devices, as fast as possible. Any implementation is welcome when it serves that goal, including an unusual one.

This repository stays a fork. An update from upstream follows [FORK.md](FORK.md).

LocalFlow disallows AI generated contributions unless:

- they are bug fixes or
- very small or
- you prove your expertise in your field

## What is accepted

Commits are accepted only at the flow level, and they must follow [FORK.md](FORK.md).

- New UI and logic go in `app/lib/flow/`.
- A touch of an upstream file is a short hook with a `// [FLOW]` comment at the point of divergence. When a widget or a single field is enough, that is what goes in `flow/`.
- Add a row to the hook table in [FORK.md](FORK.md) for every upstream file you touch.
- A change on the `localsend_app` level with no flow hook is rejected.
- Protocol, crypto, the HTTP server, discovery, and other direct code changes belong in the [LocalSend](https://github.com/localsend/localsend) repository. Security fixes belong there too.
- A user-visible fork change gets a section in `app/lib/flow/CHANGELOG.md`. The heading is the upstream version plus `flow-N`, as in `1.19.2 flow-1`. The settings screen shows `(fN)` for the highest such section.

## Repository

| Path | What it is |
| --- | --- |
| `app/` | Flutter app. Fork UI and logic live in `app/lib/flow/`. |
| `packages/localsend_isolates/` | Dart isolate layer and the Flutter Rust bridge. |
| `packages/core/` | Rust protocol, HTTP, crypto, WebRTC. |
| `cli/` | Rust terminal client. |
| `server/` | WebRTC signaling server. |

The app depends only on `localsend_isolates`. Heavy networking runs off the main isolate. State management is Refena (`app/lib/provider/`).

## Run

Install [Flutter](https://flutter.dev) through [fvm](https://fvm.app) at the version in [.fvmrc](.fvmrc), and install [Rust](https://www.rust-lang.org/tools/install).

The same Flutter version is pinned in `.fvmrc`, `.github/workflows/ci.yml`, `app/pubspec.yaml`, and the `support/submodules/flutter` submodule. Use `fvm flutter` and `fvm dart`. The system-wide toolchain does not match this pin.

From `app/`:

```shell
fvm flutter pub get
fvm dart run build_runner build
fvm flutter run
```

`build_runner` generates `dart_mappable`, `freezed`, `flutter_gen`, and `mockito`. Run it again when a `FavoriteDevice` field or another mapped model changes. Run it on the whole `app/` tree. A narrow `--build-filter` makes build_runner delete the other generated files. If `app/test/mocks.mocks.dart` comes back wrapped at 80 columns, restore that file.

## Checks

CI runs these from `app/`. Generated code under `lib/gen` is deleted before the format check, so it is not format-checked.

```shell
fvm dart format --set-exit-if-changed lib test
fvm flutter analyze
fvm flutter test
```

Formatting is 150 columns (`page_width: 150` in `app/analysis_options.yaml`, `trailing_commas: preserve`). Format with `fvm dart format`. A tool that rewraps at 80 columns creates noise.

Flow tests live in `app/test/flow/`. A single file:

```shell
fvm flutter test test/flow/favorite_flow_test.dart
```

Rust, from `packages/core`, always with `--features full`. A bare `cargo check` fails there because modules are declared while their dependencies are optional.

```shell
cargo test --features full
cargo clippy --features full
```

`cargo check` is enough for `packages/localsend_isolates/rust`, `server`, and `cli`.

Regenerate the Flutter Rust bridge from `packages/localsend_isolates/` when its Rust API changes:

```shell
flutter_rust_bridge_codegen generate
```

That command can rewrap `app/test/mocks.mocks.dart` at 80 columns. Restore the file if it shows up in the diff.

## Translations

Upstream strings stay in `app/assets/i18n/`. Leave that JSON as LocalSend left it. A correction or a new language for those strings belongs in the [LocalSend](https://github.com/localsend/localsend) repository. Fields decorated with `@` are notes for translators. The app does not use them.

Fork phrases are Dart, and a missing phrase falls back to English:

| Copy | File |
| --- | --- |
| Flow editor and receive panels | `app/lib/flow/favorites/flow_labels.dart` |
| About description | `app/lib/flow/about/flow_about_description.dart` |
| About headings | `app/lib/flow/about/flow_about_labels.dart` |

`app/lib/flow/about/flow_credits.dart` keeps the word LocalSend on purpose. The brand script does not rewrite it. The teal color preset keeps the name LocalSend through `upstreamAppName`.

After slang regenerates strings, rewrite the visible app name. From `app/`:

```shell
fvm dart run slang
fvm dart run lib/flow/brand/apply_flow_brand.dart
```

`slang_build_runner` is disabled. The script rewrites the generated `LocalSend` token, including the Persian, Malayalam, and Bengali spellings, and forces every `appName` to LocalFlow. Running it again changes nothing.

## Pull requests

- Target `main`.
- Describe what the change does for a transfer or a task on the device.
- Cover the change with tests.
- Keep a hook short, and list it in [FORK.md](FORK.md).

## Bug reports

Fork behavior (favorites, flows, device color, theme, font, quick save, the action after a file is saved) goes to the [issue tracker](https://github.com/rn-pn-sn/localsend-flow/issues). Include the platform, the app version with its `(fN)` mark, and the steps that show the problem.

A failure that also happens on LocalSend (discovery, the protocol, a transfer with no flow involved) goes to the [LocalSend issue tracker](https://github.com/localsend/localsend/issues).

## Security

Report a security issue to LocalSend at [support@localsend.org](mailto:support@localsend.org). Do not open a public issue. The fix belongs in the [LocalSend](https://github.com/localsend/localsend) repository.

## Distribution

Builds of this fork are published on the [releases page](https://github.com/rn-pn-sn/localsend-flow/releases): Windows EXE and portable ZIP, macOS DMG, Linux TAR, DEB, and AppImage, and an Android APK.

Store and package-manager listings (Winget, Scoop, Chocolatey, Homebrew, Flathub, AUR, Nixpkgs, F-Droid, Snap, Play, App Store, Amazon) ship LocalSend. They are maintained upstream. See the [LocalSend distribution table](https://github.com/localsend/localsend/blob/main/CONTRIBUTING.md#distribution).

## Maintainer notes

### Release

The version string must match in all three places. CI fails on a mismatch.

- `version` in `app/pubspec.yaml` (the `+build` suffix is local)
- `#define MyAppVersion` in `support/scripts/compile_windows_exe-inno.iss`
- `version` in `cli/Cargo.toml`

Add the fork section to `app/lib/flow/CHANGELOG.md` before tagging. The GitHub tag and draft name are `vX.Y.Z-fN`, where `N` is the highest `flow-N` of that version. Release files are named `LocalFlow-X.Y.Z-fN-...` and `LocalFlow-CLI-X.Y.Z-fN-...`.

Start **Release Draft** from the Actions tab: https://github.com/rn-pn-sn/localsend-flow/actions/workflows/release.yml

Linux ARM64 jobs use `ubuntu-22.04-arm` and clone the pinned Flutter SDK, because Flutter does not publish Linux ARM64 binaries.

### Bump Flutter

To move the pin to a new version, update all four places:

1. `fvm use <version>` (writes `.fvmrc`)
2. The submodule:
   1. `git submodule update --init`
   2. `cd support/submodules/flutter`
   3. `git fetch`
   4. `git checkout <version>`
   5. `cd ../../..`
   6. `git add support/submodules/flutter`
3. `FLUTTER_VERSION` in `.github/workflows/ci.yml` (the build workflows pin the same value)
4. The `flutter` constraint in `app/pubspec.yaml`

### Release APK signing

A store-signed APK needs the release keystore. A local release build can use the debug key. In `app/android/app/build.gradle`:

```groovy
buildTypes {
  release {
    signingConfig signingConfigs.debug
  }
}
```

Leave `namespace`, `applicationId` (`org.localsend.localsend_flow`), and `compileSdkVersion` as this fork set them. [FORK.md](FORK.md) lists the files to keep on a merge.

### Update from upstream

Follow [FORK.md](FORK.md): merge, check every `// [FLOW]` against the hook table, and keep the hook. Take the rest of a conflicted hunk from upstream. Then regenerate mappers or translations when that file says to.
