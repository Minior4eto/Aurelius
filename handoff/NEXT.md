# Resume Aurelius desktop design

## 21 December · Generation 15

Generation 15 is running Moonrise with the clock and original settings.
The [startup change](../docs/preview.md) and [three cold boots](../docs/measurements.md)
passed. To undo the code, boot generation 13 or revert 35ec384 and rebuild.
Skip the intermediate generation 14, which showed a blank frame on switching
to Daybreak. Matching earlier source is in /etc/aurelius-gen13.

Milestone one stays open. Next verify network status and complete bar
interactions, then repeat the desktop and recovery checks on a fresh
disposable guest. Repeat the benchmark when the default workload changes.
The owner's laptop remains untested.

## 21 December · Generation 13

The depth clock is installed and visible on Moonrise. The previous
source is in /etc/aurelius-gen12. See [settings and rollback](../docs/ownership.md).
The locked guest build, live switch, reboot and desktop checks passed.
The first check during login ran before Quickshell was active. Two
checks after startup passed. The clock briefly appeared on Daybreak
during the initial fade to Moonrise. Original preferences were restored.

All 16 settings tests passed on host and guest. Checked both landscapes,
Plain via Save, Off via CLI, and automatic fallback on a photo and at
400×640. No additional crash report appeared. Next run the formal
three-boot memory test and review the startup fade. Custom photo masks
remain open.

## 21 December · Generation 12

The installed desktop passed the locked guest build, switch and native
checks. See [photo palette tests](../docs/preview.md). Verified warm,
cool, neutral and missing images, a red lock, a compact 400×640 panel
and the narrow calendar. Restored 1280×800 and Moonrise. The previous
source is in /etc/aurelius-gen11.

A staging shell crashed on IPC exit after live reload and display rotation.
The trace showed Qt shortcut destruction. A clean staging exit and
installed service restarts passed. The cause remains open. Check reboot,
then continue with the depth clock and regional contrast checks.

## 21 December · Generation 11

The control centre is active. The locked guest build, switch, installed
desktop checks, 15 host settings tests and media checks passed. Tested
both scenes, picker cancellation, Date preview, Save and Undo, mute and
volume. Restored Moonrise and 40% output. Generation 10 source is in
/etc/aurelius-gen10. See [control centre](../docs/preview.md).

Next check reboot and narrow panels, then sample local photos for shared
colours. The depth clock and formal idle tests remain open.

## 21 December · Generation 10

The calendar and glass pass is active in the VM. The locked guest build,
live switch, installed desktop check and 15 host settings tests passed.
A generation 10 reboot and narrow calendar check remain open. See
[design notes](../docs/preview.md). The previous source is in
/etc/aurelius-gen9. Keep the focus on visual design and review the
calendar with the owner before extending this treatment to Appearance.

## 21 December · Generation 9

The installed guest passed local wallpaper selection, reboot and missing
image checks. See [guest results and recovery](../docs/qemu.md). Moonrise
and the 32 px Islands bar are restored. The previous source is available
in /etc/aurelius-gen8. Run `bash tests/desktop.sh` in the guest session.

Next, sample local images for shared colours while preserving accent locks,
then refine glass and transitions. A photo currently uses Daybreak colours.
The desktop portal warning, fresh guest and idle benchmark remain open.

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
