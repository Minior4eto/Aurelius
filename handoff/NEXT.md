# Resume Aurelius desktop design

## 21 December · Verify wallpapers in KVM next

The host checkout has local image selection and a Daybreak fallback.
All 15 settings tests and media checks passed. Qt 6 parsed both edited
QML files. Static lint has Quickshell import warnings. The restricted
session could not access the display or create the libvirt runtime
directory. No guest boot, rebuild or visual result was verified.

Start with `virsh -c qemu:///session domstate Aurelius-Console`.
Follow [guest procedures](../docs/qemu.md) and test the
[wallpaper checklist](../docs/ownership.md#local-wallpaper).
Check QtQuick.Dialogs availability, picker focus and cancellation on
the overlay before moving to photo colours, glass and transitions.

## 17 December · Previous guest state

The dedicated Aurelius-Console KVM guest was left running generation 8
in Virtual Machine Manager. Start here tomorrow. Check the current guest
state and Git status before making changes.

## Completed

- Home Manager starts Quickshell with Hyprland. The wallpaper, bar, dock
  and settings use separate Wayland layers. Foot tiles below the bar.
  The windowed preview remains available for development.
- The guest was left on Moonrise with Islands, a 32 px bar, 89% glass
  opacity and 10 px corners. The settings survived rebuild and reboot.
- Verified native startup, two tiled terminals, dock Off and undo, and
  all 13 settings tests. Generation 6 remains the pre-migration fallback.
- The native shell landed in [c59f932](https://github.com/Minior4eto/Aurelius/commit/c59f932).
  See [guest qualification](https://github.com/Minior4eto/Aurelius/issues/23)
  and [visual review](https://github.com/Minior4eto/Aurelius/issues/24).

## Next

Read the local Quickshell brief and Sakura reference in
`aureliu-quickshell/`. Start with local image selection and a safe
fallback for missing images, then refine glass and transitions before
building the depth clock. Keep reference assets local.

Run `bash tests/check.sh` from the checkout and `bash tests/desktop.sh`
from the guest session with the preview closed. See [guest procedures](../docs/qemu.md)
for rollback and [measurement instructions](../docs/measurements.md)
for the three cold-boot idle runs. Fresh-guest reproduction and portal
checks are still open.
