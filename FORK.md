# LocalSend fork

This repository is not contributed back to LocalSend. An update from upstream should touch as few files as possible.

## Rule

New fork UI and logic live in `app/lib/flow/`. Those files are absent from the original, so a merge does not conflict on them.

In an original file, leave only a short hook and a `// [FLOW]` comment at the point of divergence. When a widget or a single field is enough, that is what goes in `flow/`.

## Updating from upstream

1. Merge upstream.
2. Find every `// [FLOW]` and check it against the list below.
3. Resolve conflicts only at these spots: keep the hook, take the rest from upstream.
4. If the `FavoriteDevice` model changed, regenerate the mappers in full from `app/`: `fvm dart run build_runner build`. A narrow `--build-filter` makes build_runner delete the other generated files. If the diff shows `app/test/mocks.mocks.dart` reformatted to 80 columns, restore that file.
5. If translations changed, from `app/`: `fvm dart run slang`, then `fvm dart run lib/flow/brand/apply_flow_brand.dart`. Locale JSON stays as upstream left it. Flow phrases are not in that JSON; they live in `app/lib/flow/favorites/flow_labels.dart`. The script rewrites the generated `LocalSend` token, the Persian, Malayalam, and Bengali spellings of that name, and forces every `appName` to LocalFlow. Running it again changes nothing.

## Hooks

| File | What changed |
| --- | --- |
| `app/lib/model/persistence/favorite_device.dart` | Optional `deviceType` and `color` (ARGB). Optional `flows` (named save targets). A flow may include an optional `action` and an optional `passReceivedFile` flag, off when the key is absent. Optional `autoAcceptMessages`, off when the key is absent: a short message is copied to the clipboard without a receive screen. A link still asks. Older records without any of these keys stay valid. |
| `app/lib/model/persistence/favorite_device.mapper.dart` | Generated mapper for those fields. Leave it unedited. |
| `app/lib/widget/dialogs/favorite_edit_dialog.dart` | Adding a favorite stores the type, from an already known device or from the register response. Editing the name or IP leaves the type in place. A color picker stores an optional highlight; null leaves the panels uncolored. A switch between the color and the flows stores automatic acceptance of short messages. A Flows section stores up to three named flows. A filter name cannot be reused on another flow of the same device. The dialog uses the window width. Editing a favorite has no title. Delete is a red button as wide as the form. |
| `app/lib/widget/dialogs/favorite_dialog.dart` | The list is a tile grid. A tap opens editing and does not start a transfer. |
| `app/test/widget/favorite_dialog_test.dart` | Dialog tests rewritten for tiles and editing. A deliberate divergence from upstream. |
| `app/lib/pages/tabs/settings_tab.dart` | Advanced settings stay on screen. Each former `if (advanced)` is an `AdvancedSetting` hook: the control stays inactive while the toggle is off, and the saved value is left as it is. The version line shows `(fN)` for the highest `flow-N` of this upstream version. The color menu includes LocalFlow. The teal preset stays labeled LocalSend. A Font row opens the system font list. A Device color row under the alias announces this device's color. The donate button is omitted. The copyright line names Tien Nam Do. The privacy-policy link is unchanged. On Android, a background-receive toggle sits under Quick Save for Favorites. |
| `app/lib/pages/tabs/settings_tab_controller.dart` | LocalFlow keeps the dark status-bar icons, same as OLED. |
| `app/lib/model/persistence/color_mode.dart` | `localflow`. LocalSend stays the teal scheme. A saved `localflowy` reads as `localflow`. |
| `app/lib/config/theme.dart` | `ColorMode.localflow` uses the near-black scheme and a transparent scaffold so the grid shows through. The page blurs behind a dialog. Every other mode is unchanged. A chosen system font is applied on top; the locale font stays as the fallback. |
| `app/lib/main.dart` | Watches the chosen system font so the theme rebuilds. Null keeps the locale font. A navigator observer counts open dialogs for the LocalFlow page blur. The window title is LocalFlow. |
| `app/lib/config/init_error.dart` | The startup-error window title and report heading are LocalFlow. |
| `app/lib/provider/persistence_provider.dart` | `flow_font_family` string. Absent means the locale font. `flow_device_color` string (decimal ARGB). Absent means this device announces no color. Save to history defaults to off when the key is absent. A saved choice stays. |
| `app/ios/Runner/AppDelegate.swift` | `systemFontFamilies` returns `UIFont.familyNames` on the existing delegate channel. |
| `app/lib/config/init.dart` | On Android, loads system font files before the first frame. `SyncState.deviceColor` starts from `flow_device_color`. Flow action icons are loaded before the first frame. If background receive is on, the foreground service starts while the app is still in front. On Windows with LocalFlow, window size and show wait until the first opaque frame. |
| `app/lib/pages/tabs/send_tab.dart` | Popup menu divider color comes from the LocalFlow helper. LocalSend light menus stay `Colors.teal.shade100`. A nearby tile uses the favorite color when one is saved, otherwise the color the device announced. |
| `app/lib/pages/tabs/receive_tab.dart` | A power button on the left quits the app. Tapping the logo starts a stopped server or restarts a running one. The logo glows on hover and spins faster until the restart notice closes. |
| `app/lib/pages/receive_page.dart` | The receive screen uses the favorite color when one is saved, otherwise the color the sender announced. No color leaves the page unchanged. A favorite with flows replaces Accept with a panel per flow plus the usual save. Those panels use that device color instead of the theme accent. Enter does not accept on its own. Whether a message is a link uses the shared rule in `app/lib/flow/receive/message_auto_accept.dart`. |
| `app/lib/pages/receive_options_page.dart` | The receive options screen does not offer a folder or gallery save. The session keeps the values from settings. |
| `app/lib/provider/network/server/controller/receive_controller.dart` | One file whose name matches a flow filter is saved into that flow when quick save is on. Several files, or no match, still ask which flow to use. A short message from a favorite with automatic acceptance is copied to the clipboard, answered with an empty accept, and does not open the receive screen or write history. A link still asks. Any other text message is unchanged. A chosen flow with an action runs it once when the session finishes without errors, and then the open-file dialog is skipped. The hook passes the saved paths; the flow passes them to the action only when `passReceivedFile` is on. A flow that rejects duplicates declines the request before any byte is written when that name is already in its folder, including an Android SAF folder. The usual save still numbers the file. On Android, with background receive on and the app not in front, a favorite whose quick-save rules match is accepted without a page, and any other request is left for the user with quick save suppressed. A silent session notifies and does not reset to the home page. |
| `app/lib/pages/progress_page.dart` | The destination line opens the folder a received file was saved into. Until a file has a path, it stays the session folder. |
| `app/lib/pages/receive_history_page.dart` | Open folder uses the newest saved file's folder. With no saved file it stays the settings folder. |
| `packages/localsend_isolates/lib/src/isolate/child/sync_provider.dart` | Optional `deviceColor`. Null means this device announces no color. |
| `packages/localsend_isolates/lib/src/isolate/parent/actions_sync.dart` | `IsolateSyncDeviceColorAction` publishes that color to the child isolates. |
| `packages/localsend_isolates/lib/model/device.dart` | Optional `color` on a discovered device. Missing means the peer announced none. |
| `packages/localsend_isolates/lib/util/rust.dart` | Copies `color` between Dart `Device` and the register, discovery, and stored-device DTOs. |
| `packages/localsend_isolates/lib/src/task/discovery/discovery.dart` | Passes `deviceColor` into discovery and, when it changes, updates the running discovery and announces again. |
| `packages/localsend_isolates/lib/src/task/server/http_server.dart` | Passes `color` into the server and can update it while the server is running. |
| `packages/localsend_isolates/lib/src/isolate/child/server_isolate.dart` | Starts the server with `deviceColor` and applies later changes without a restart. |
| `packages/core` v2 announce and register DTOs | Optional `color` (ARGB `u32`, `camelCase`). Omitted when unset. Missing JSON reads as none. WebRTC signaling does not carry it. Marked in `dto.rs`, `dto_v2.rs`, `client/mod.rs`, `server/mod.rs`, `v2.rs`, `v3.rs`, `state.rs`, `discovery/mod.rs`, `discovery/store.rs`, `model/discovery.rs`, `multicast/mod.rs`, `examples/stress_send.rs`, and `packages/core/tests/`. |
| `cli/` | The CLI announces no highlight. `color` is none on its register, client info, and multicast device. An inbound register keeps the color the peer sent. |
| `app/lib/pages/tabs/send_tab_vm.dart` | The explicit fade into an existing session keeps the page name and paints the LocalFlow grid behind the route. |
| `app/lib/pages/home_page.dart` | The page sits on the LocalFlow grid. The drop cover uses the page color when the scaffold is transparent. The rail title is LocalFlow. On Windows with LocalFlow, the first frame finishes deferred window placement. |
| `app/lib/provider/animation_provider.dart` | Default route transitions paint the LocalFlow grid and keep the page name. |
| `app/lib/provider/network/send_provider.dart` | The two fade transitions paint the LocalFlow grid and keep the page name. |
| `app/lib/widget/dialogs/custom_bottom_sheet.dart` | The sheet uses a solid cover so a transparent LocalFlow scaffold does not leave a hole. |
| `app/lib/util/alias_generator.dart` | Random device names are an English modifier and noun (`Short Window`). Locale word lists are not used. |
| `app/lib/pages/changelog_page.dart` | Fork changelog sections are merged above the matching upstream release. Each card title stays its fork heading (`1.19.2 flow-N`). |
| `app/lib/pages/about/about_page.dart` | The copyright line names Tien Nam Do. The localsend.org, Homepage, and Codeberg buttons are omitted. The description follows the current language and lives in `app/lib/flow/about/flow_about_description.dart`. The LocalFlow maintainer, the LocalSend author heading, and the note above contributors follow the current language and live in `app/lib/flow/about/flow_about_labels.dart`. Source Code (LocalFlow) is above Source Code (LocalSend). Fork contributors, packagers, and translators live in `app/lib/flow/about/flow_people.dart` and are shown above the original names. |
| `app/pubspec.yaml` | Bundles `lib/flow/CHANGELOG.md`. Direct `ffi` and `win32` dependencies read a Windows file icon for a flow action. |
| `app/lib/flow/brand/` | `flowAppName` is LocalFlow. `apply_flow_brand.dart` rewrites generated translations after slang, including the Persian, Malayalam, and Bengali spellings of the upstream name. |
| `app/lib/widget/local_send_logo.dart` | The caption under the logo is LocalFlow. |
| `app/lib/widget/rotating_widget.dart` | A duration change updates the spin speed. The receive-tab logo uses that while the server restarts. |
| `app/lib/util/native/tray_helper.dart` | The tray tooltip is LocalFlow. |
| `app/lib/util/native/context_menu_helper.dart` | The Send To shortcut is LocalFlow. Enabling deletes a shortcut left under LocalSend. |
| `app/lib/util/native/autostart_helper.dart` | The Windows startup value is LocalFlow. Enabling deletes a value left under LocalSend. |
| `app/lib/pages/troubleshoot_page.dart` | The Windows firewall rule name is LocalFlow. |
| `app/android/app/src/main/AndroidManifest.xml` | Launcher and quick-tile labels are LocalFlow. A FileProvider shares a received file with the flow action app. `VIBRATE` is declared for the clipboard notice. `SYSTEM_ALERT_WINDOW` lets a flow action open while the app is in the background. |
| `app/android/app/src/main/kotlin/org/localsend/localsend_flow/MainActivity.kt` | Lists launchable apps, returns an app icon, and launches a package for a flow action. The launch itself lives in `FlowActionLaunch.kt`: Android drops a background `startActivity` without an error, so a blocked launch is posted as a notification whose tap opens the action. When the flow passes the received file, one file is `ACTION_VIEW` and several are `ACTION_SEND_MULTIPLE`. `childExists` reports a name already stored in a SAF folder. One channel method shows the background-receive alert. One channel method shows the short clipboard notice. On start, deletes the earlier listening notification channel that played a sound. |
| `app/lib/util/native/channel/android_channel.dart` | `contentChildExists` asks that SAF query. |
| `app/android/app/src/debug/AndroidManifest.xml` | Debug launcher label is LocalFlow Debug. |
| `app/windows/runner/main.cpp` | Window title is LocalFlow. |
| `app/windows/runner/flutter_window.cpp` | Registers the clipboard-notice channel. The window itself is `flow_clipboard_notice.cpp`. |
| `app/windows/runner/CMakeLists.txt` | Builds `flow_clipboard_notice.cpp` and links `winmm` so the notice can play `Notification.Default`. |
| `app/windows/runner/flow_clipboard_notice.cpp` | A topmost tool window that does not activate the app and disappears after a few seconds. A repeat replaces the text, restarts the timer, and plays the system notification sound. Absent from upstream. |
| `app/windows/runner/Runner.rc` | File description and product name are LocalFlow. |
| `app/macos/Runner/Configs/AppInfo.xcconfig` | Bundle id is `org.localsend.localsend_flow`. |
| `app/linux/my_application.cc` | Window title and application name are LocalFlow. The platform channel is `org.localsend.localsend_flow/platform`. |
| `app/linux/packaging/deb/make_config.yaml` | Package display name is LocalFlow. |
| `app/linux/packaging/rpm/make_config.yaml` | Package display name is LocalFlow. |
| `support/build/appimage/org.localsend.localsend_flow.desktop` | Desktop entry name is LocalFlow. |
| `support/build/appimage/AppImageBuilder_x86_64.yml` | AppImage name is LocalFlow. The file name stays. |
| `support/build/appimage/AppImageBuilder_arm_64.yml` | AppImage name is LocalFlow. The file name stays. |
| `app/ios/Runner/Info.plist` | Display name is LocalFlow. |
| `app/macos/Runner/AppDelegate.swift` | Calls `restoreFlowActionAccess()` at launch. Four channel cases save, forget, open, and return the icon. Open can hand the received files to the chosen app. One channel case shows the clipboard notice. |
| `app/macos/Runner/FlowClipboardNotice.swift` | A panel that does not activate the app. A repeat replaces the text, restarts the timer, and plays the system alert sound. Absent from upstream. |
| `app/macos/Runner/Info.plist` | Display name and the Send To service label are LocalFlow. The service port name stays LocalSend. |
| `app/macos/ShareExtension/Info.plist` | Display name is LocalFlow. |
| `app/macos/Runner/Base.lproj/MainMenu.xib` | Menu and window titles are LocalFlow. |
| `support/scripts/compile_windows_exe-inno.iss` | Installer name is LocalFlow. AppId stays. Uninstall also removes a LocalSend startup value and Send To shortcut. The last page has an optional checkbox that deletes the installer after setup exits. |
| `support/build/msix/content/AppxManifest.xml` | Display name, tile, startup task, and share description are LocalFlow. Identity Name stays LocalSend.App. |
| `packages/core/assets/web/` | Browser page title and heading are LocalFlow. `v2_web_download.rs` expects that name. |
| `app/android/app/build.gradle` | `namespace` and `applicationId` are `org.localsend.localsend_flow`. `compileSdkVersion` is 37. Leave this file on a merge. |
| `app/android/build.gradle` | `compileSdkVersion` is 37. Leave this file on a merge. |
| `app/android/app/src/profile/AndroidManifest.xml` | Package is `org.localsend.localsend_flow`. |
| `app/ios/Runner.xcodeproj/project.pbxproj` | Bundle ids are `org.localsend.localsend_flow` and `org.localsend.localsend_flow.ShareExtension`. |
| `app/ios/Runner/Runner.entitlements` | App group is `group.org.localsend.localsend_flow`. |
| `app/ios/ShareExtension/ShareExtension.entitlements` | App group is `group.org.localsend.localsend_flow`. |
| `app/macos/Runner.xcodeproj/project.pbxproj` | Share extension bundle id is `org.localsend.localsend_flow.ShareExtension`. `FlowActionAccess.swift` and `FlowClipboardNotice.swift` are Runner sources. |
| `app/macos/Runner/FlowActionAccess.swift` | Security-scoped bookmarks for a flow action, plus open and icon. Open can hand the received files to the chosen app. Absent from upstream. |
| `app/android/app/src/main/res/xml/flow_file_paths.xml` | `root-path` so a received file in any folder can be handed to the action app. Absent from upstream. |
| `app/android/app/src/main/kotlin/org/localsend/localsend_flow/BackgroundReceiveNotification.kt` | High-importance notification for a request, a finished silent receive, a duplicate rejection, or a failed action. Tapping it reorders the existing activity to the front. A separate channel posts the clipboard notice on one id, with no activity intent, vibrates without sound, and removes it after a few seconds. The earlier silent channel is deleted. The first listening channel played a sound and is deleted on startup. Absent from upstream. |
| `app/linux/CMakeLists.txt` | `APPLICATION_ID` is `org.localsend.localsend_flow`. |
| `app/lib/util/native/cache_helper.dart` | iOS app group is `group.org.localsend.localsend_flow`. |
| `app/lib/util/native/platform_check.dart` | Platform channel is `org.localsend.localsend_flow/platform`. |
| `app/lib/util/native/software_rendering_helper.dart` | Platform channel is `org.localsend.localsend_flow/platform`. |
| `packages/localsend_isolates/lib/util/android_channel.dart` | Method channel is `org.localsend.localsend_flow/localsend`. |
| `packages/localsend_isolates/lib/util/foreground_service.dart` | While background receive is pinned, `stop()` keeps the service and restores the quiet waiting text. A transfer that is already using the service keeps its progress text until it ends. The listening notice peeks without sound. |
| `packages/localsend_isolates/rust/src/api/discovery.rs` | Passes `color` into discovery and can replace it without a restart. |
| `packages/localsend_isolates/rust/src/api/http.rs` | A test register body includes `color`. |
| `packages/localsend_isolates/rust/src/api/model.rs` | Mirrored register DTOs include optional `color`. |
| `packages/localsend_isolates/rust/src/api/server.rs` | `start_server` takes `color`. `set_color` updates register responses without a restart. |
| `.github/workflows/winget.yml` | A published release does not submit WinGet. The job does not run. Those packages stay with LocalSend. |
| `.github/workflows/build_windows_exe.yml` | The installer is unsigned and omits the MSIX helper. |
| `.github/workflows/build_windows_zip_x64.yml` | The portable zip is unsigned. |
| `.github/workflows/build_windows_zip_arm64.yml` | The portable zip is unsigned. |
| `.github/workflows/build_windows_cli_exe.yml` | The CLI executable is unsigned. |
| `.github/workflows/release.yml` | The Windows jobs do not request an Azure token. The draft tag is `vX.Y.Z-fN`, where `N` is the highest `flow-N` of that version. Release files are `LocalFlow-X.Y.Z-fN` and `LocalFlow-CLI-X.Y.Z-fN`. |
| `.github/release-drafter.yml` | The draft lists Full Changelog (LocalFlow) above Full Changelog (LocalSend). |
| `.github/workflows/build_linux_deb_x64.yml` | Deb desktop file id is `org.localsend.localsend_flow.desktop`. |
| `.github/workflows/build_linux_rpm_x64.yml` | Rpm desktop file id and `StartupWMClass` are `org.localsend.localsend_flow`. |
| `AGENTS.md` | The SAF method channel in the architecture note is `org.localsend.localsend_flow/localsend`. |
| `app/test/unit/provider/favorites_provider_test.dart` | A favorite saved before `deviceType` still loads. |
| `app/test/widget/favorite_edit_dialog_test.dart` | Delete is red and as wide as the form. Saving keeps the device type. |
| `app/test/widget/receive_page_test.dart` | A favorite with flows shows a panel. Enter does not accept on its own. A message keeps its own actions. |
| `README.md` | Fork readme. On a merge, keep this file. |
| `CONTRIBUTING.md` | Fork contributing guide. On a merge, keep this file. |
| `support/docs/dependency-hierarchy.d2` | The diagram has an `app/lib/flow/` node and the LocalFlow grid. |
| `support/docs/dependency-hierarchy.svg` | Rendered diagram, including the grid D2 does not draw. |
| `support/docs/README.md` | How to re-render the diagram and put the grid back. |

Fork changelog: `app/lib/flow/CHANGELOG.md`. Merge and the `(fN)` label: `app/lib/flow/changelog.dart`. The page loads both files through `app/lib/flow/changelog_loader.dart`.

Program name: `app/lib/flow/brand/flow_app_name.dart`. Generated copy: `app/lib/flow/brand/apply_flow_brand.dart`, run after slang. It rewrites the Latin `LocalSend` token and the Persian, Malayalam, and Bengali spellings of that name, then forces every `appName` to LocalFlow. Hindi and Tamil sentences already use the Latin token. The teal color preset keeps the name LocalSend through `upstreamAppName`. About-page copy that must keep the word LocalSend lives in `app/lib/flow/about/flow_credits.dart`, so the script does not rewrite it. Fork people lists: `app/lib/flow/about/flow_people.dart`.

Wrapper: `app/lib/flow/settings/advanced_setting.dart`.

Grid: `app/lib/flow/favorites/favorite_devices_grid.dart`. Delete: `app/lib/flow/favorites/favorite_delete_button.dart`. The button is red and as wide as the form. Favorite color: `app/lib/flow/favorites/favorite_color.dart` and `favorite_color_picker.dart`. A null color paints nothing. The grid shows only the color saved on the favorite. Nearby tiles and the receive screen prefer that saved color over the color the peer announced. Flow panels on that screen use the same color as their fill. Adding a favorite does not copy the announced color. Tests: `app/test/flow/favorite_color_test.dart`.

Flows: `app/lib/flow/favorites/favorite_flow.dart`, `favorite_flows_editor.dart`, and `favorite_flow_icon_picker.dart`. Up to three, each with a required name, an optional folder, an optional icon from `iconAlphabet` (the same icons as device verification), an optional file-name filter, and an optional action. A filter is one exact name. The same name cannot be saved on two flows of one device. Labels come from `app/lib/flow/favorites/flow_labels.dart`. A missing phrase falls back to English. No reorder controls; panels follow the order flows were added. The card puts the icon, the name and a red delete button on one line, then the folder, then the filter, then the action, then a switch that passes the received file and is active only when an action is set, then a switch that rejects a name already in the folder. Filter fields stay inactive until Quick Save or Quick Save for Favorites is on, and an orange hint under the flows says so. A set folder is the save target and turns gallery save off for that accept. An empty folder uses the session folder. When quick save is on and the request is a single file whose name equals a filter, that flow is accepted without asking. Two files or more always ask. The receive panels live in `app/lib/flow/receive/receive_flow_choice.dart`. They keep the theme accent unless the device has a color, which then fills them. The usual save and decline stay on the theme colors. The match lives in `app/lib/flow/receive/receive_flow.dart`. After a file is saved, the progress page and the history Open folder button open that file's folder instead of the settings default. On desktop the action is a file opened by the system (`ShellExecute` on Windows, `NSWorkspace.open` on macOS, a direct start for a Linux executable and `xdg-open` otherwise). On Android it is the package name of an installed app. iOS has no action field. The received file is not an argument unless that switch is on. Then Windows starts the program with the saved paths, Linux passes them to an executable or to `gio launch` for a `.desktop` file, macOS opens them with the chosen app, and Android sends one file as `ACTION_VIEW` or several as `ACTION_SEND_MULTIPLE`. While LocalFlow is in the background, Android allows that launch only with display-over-other-apps; otherwise a notification tap opens the action. A file that only landed in the gallery has no path, so the app still starts without it. A missing target, or one that cannot take the file, is logged and does not undo the save. The action icon replaces the alphabet icon in the card and on the receive panel when it is cached; the alphabet icon remains the fallback. Icons are read at startup into `flow_action_icons`. Tests: `app/test/flow/favorite_flow_test.dart`.

Background receive: `app/lib/flow/receive/background_receive.dart`, `background_receive_choice.dart`, and `background_receive_setting.dart`. The setting is off until the user turns it on, and the key `flow_background_receive` is absent then. Phrases live in `flow_labels.dart`. On Android, while the app is not in front, a favorite whose quick-save rules match is accepted with no page: the flow action runs when the OS allows a background launch, otherwise a notification tap runs it, and a receive with no action posts a success notification. Any other request posts a notification and waits. A duplicate name is declined without a dialog. Tests: `app/test/flow/background_receive_test.dart`.

Own device color: `app/lib/flow/device/flow_device_color.dart`. Changing it updates the running server and discovery and sends a new announcement.

Device names: `app/lib/flow/alias/random_alias.dart`.

Color theme: `app/lib/flow/theme/`. The scheme, the grid, and the dialog-depth counter live there. On Windows, LocalFlow sizes and shows the window after the first opaque frame (`windows_localflow_startup.dart`). Tests: `app/test/flow/local_flow_theme_test.dart` and `app/test/flow/windows_localflow_startup_test.dart`. Receive-tab exit and logo actions: `app/lib/flow/receive/flow_receive_exit_button.dart`, `flow_receive_logo.dart`. The logo glows on hover, spins faster while a restart notice is open, and stops when the server is stopped. Tests: `app/test/flow/receive_tab_actions_test.dart`.

Font: `app/lib/flow/font/`. Tests: `app/test/flow/flow_font_test.dart`. Android reads `fonts.xml` family and alias names, then registers font files the config never names (Nothing's NType and NDot). iOS uses the AppDelegate hook.

`app/lib/pages/tabs/send_tab_vm.dart` only wraps that one fade. The dialog no longer returns a device, so the send-from-favorites branch does not run. Devices on the network are still chosen from the list beside it.
