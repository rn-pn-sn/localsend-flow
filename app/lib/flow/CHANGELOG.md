## 1.19.2 flow-5 (2026-12-19)

- feat: the receive-tab logo glows on hover and spins faster while the server restarts
- feat: restarting the server from the receive-tab logo shows whether it succeeded
- fix(android): a flow action opens after a background quick save, or a notification runs it when Android blocks the launch
- fix(android): the background listening notification no longer plays a sound

## 1.19.2 flow-4 (2026-12-19)

- fix(windows): LocalFlow no longer stretches the window on open
- feat: a power button on the receive tab quits the app
- feat: tapping the receive-tab logo starts or restarts the server
- feat: the clipboard notice plays the system sound on desktop and vibrates on mobile

## 1.19.2 flow-3 (2026-12-18)

- feat: a favorite can accept a short message automatically, copying it to the clipboard with a brief notice and leaving links on the receive screen
- feat(windows): the installer can delete its own file when setup finishes
- fix(android): background process and notification stabilization

## 1.19.2 flow-2 (2026-12-18)

- feat(android): optionally keep receiving in the background, with a notification that returns to the app and silent quick save from a favorite
- fix(windows): starting a console program as a flow action no longer fails

## 1.19.2 flow-1 (2026-12-17)

First LocalFlow release. Favorites route incoming files into named flows.

- feat: show favorites as a tile grid, each with an optional color that tints the device
- feat: give a favorite up to three flows, each with a folder, an optional icon, one exact file-name filter, and an optional action after the file is saved
- feat: ask which flow to use when that device sends a file; Quick Save takes one file whose name matches a filter, and a flow can refuse a name already in its folder
- feat: announce an optional color for this device, and add a LocalFlow theme and a system font
