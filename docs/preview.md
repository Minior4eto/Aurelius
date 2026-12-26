# Appearance preview · 17 December 2026

The optional desktop/preview.qml entry uses the same components in a
window. The installed shell starts independently. Close the preview
before checking native layers or measuring idle memory.

Run in the dedicated Aurelius KVM guest under Hyprland. The test copy
for the layered shell is in ~/native-session. For another guest use the same commands from a checkout
with Quickshell and Python 3 or the generation 6 settings wrapper.
No rebuild, shortcuts outside the window or autostart changes are needed.

```sh
cd ~/native-session
bash tools/preview.sh
```

Open the gear or press Ctrl+, inside the preview. Switch scenes, drag
the height slider or use its arrow keys. Choose a swatch to lock the
accent or Unlock to follow the scene again. Automatic colours off uses
a neutral base. Save with Ctrl+Enter or discard with Escape. The bar is
a window preview. Workspace numbers request real switches in the guest.
Use Super+1 to return from another workspace.

From another guest terminal in the same directory try the following.

```sh
bash tools/preview.sh get bar.height
bash tools/preview.sh set bar.height 32
bash tools/preview.sh set wallpaper.source night
bash tools/preview.sh set palette.locks.accent '#FF4545'
bash tools/preview.sh set wallpaper.source dawn
bash tools/preview.sh set palette.locks.accent auto
bash tools/preview.sh undo
bash tools/preview.sh show
bash tools/preview.sh stop
```

Stop targets the preview path only. Undo swaps the last two saved
states. To try defaults without losing either, stop and run
`AURELIUS_PREVIEW_ROOT=$(mktemp -d) bash tools/preview.sh`. Use the
same root for any corresponding CLI edits.

## What owns each choice

- tools/preview.sh sets a disposable root at ~/.cache/aurelius-preview.
  Its aurelius/config.json is the sole editable file. Cache cleanup
  can remove it. The installed generation 6 settings are separate.
- tools/settings.py validates schemaVersion 1. Use bar.height 24–64,
  bar.layout as listed below, wallpaper.source dawn or night,
  palette.mode wallpaper or neutral and optional palette.locks.accent
  in #RRGGBB. The CLI accepts auto to remove the lock. A file lock
  serializes normal writers. GUI Save checks a content hash before
  replacing the file. previous.json holds one private undo snapshot.
- desktop/quickshell/Desktop.qml watches the file, debounces writes and
  keeps the running scene on validation errors. Repair malformed input
  directly and save again. Cancel stale drafts after outside edits.
  External editors bypass the lock and undo history. An invalid file
  on cold launch needs repair before the bar appears.
- Landscape.qml draws two local gradient fixtures. The bar derives
  colours from their shared sky, mist and mountain colours. Chip.qml
  draws the editor buttons. There is no photo sampler yet. Time and
  active workspace are live. Slots 1–5 are navigation placeholders.
  Agent limits and battery data are unavailable and shown as dashes.

## First guest checkpoint

Started on setup at fa6360b with two untracked reference directories
left untouched. Checked Nix 2.34.9, Qt 6.11.3, Quickshell 0.3.0 and
Hyprland 0.55.4 on Wayland at 1280×800. The first graphical login
failed and a slower retry worked. EGL and input warnings appeared
but the window rendered. The first slider had no visible track until
given an explicit height. The first default save failed to create a
file and was fixed before retesting.

- bash tests/check.sh passed. All nine writer tests passed again in
  KVM, including stale edits, migration, invalid input and undo.
- Saved 34 via the slider and read 34 through the CLI. Set 32 via CLI,
  saw it in the editor, switched scenes, locked red across both and
  unlocked. Undo restored red. Direct replacement changed the scene.
  Malformed JSON showed an error and retained the last appearance.
- Workspace 14, time and power stayed visible at 619 px beside Foot.
  Oversized labels elided in a separate test copy. The preview restarted
  at 32 px. After a guest reboot the file still held night and 32 px
  and the relaunched window rendered. The installed shell answered ping.

No Nix rebuild with the new writer, fresh install, three-boot memory
test or physical battery measurement this session. The prior 716 MB
peak excludes this preview. Milestone one is open. The next preview checks are below.
To undo the implementation stop the preview and revert the change.
Rebuild only if the new writer was installed.

## Bar and dock checkpoint · 17 December 2026

Right-click the bar or a dock icon to open Appearance. Bar.qml draws
full, floating, islands, split and minimal layouts. Split groups the
clock with the right side when space allows. Minimal and narrow views
hide detail without rewriting preferences. Click the clock or use
Ctrl+K for the current month. Escape dismisses it.

Dock.qml offers Appearance, Foot, Calendar and a scene preview.
Use Arrange pins to hide or restore actions and the arrows to reorder
them. Keep at least one action or choose Off to hide the whole dock.
Smart collapses when the focused workspace has more than one window,
including this preview. Auto collapses even when alone. Click the
bottom handle or press Ctrl+D with the preview focused to reveal it.
The dock lives inside the preview and reserves no desktop area.

The settings writer fills missing fields from the first preview in
memory until a save. Bar module switches accept on or off. Dock modes
are intelligent (Smart), auto, always or off. Pins are an ordered JSON
array. Pass their names separated by commas in the CLI.

```sh
bash tools/preview.sh set bar.agents off
bash tools/preview.sh set bar.layout islands
bash tools/preview.sh set bar.layout floating
bash tools/preview.sh get bar.agents
bash tools/preview.sh set bar.agents on
bash tools/preview.sh set dock.visibility intelligent
bash tools/preview.sh set dock.pins terminal,calendar,appearance
bash tools/preview.sh undo
```

All eleven writer tests passed locally and in KVM. The guest retained
agents off across all five layouts. We restored the modules, opened the
calendar, tiled Foot at 619 px beside the preview, saw Smart collapse
and recalled it with Ctrl+D. Reordered pins in the editor, checked the
order in the CLI and undid the change. Expanding pins originally scrolled
Save out of view. The fixed footer stayed visible on retest.

See the pointer retest below. The dock supports four fixed actions. Arbitrary app
pins, module dragging, hardware data and real desktop integration remain
open. No new reboot, rebuild or idle benchmark.
Stop the preview and revert this change to remove the feature. Use a
fresh preview root with the earlier writer because it rejects new fields.

## Modules and live readings · 17 December 2026

Click a reading, the overflow dots or the gear and Modules. In
desktop/quickshell/Modules.qml, drag a row above the clock to put it on
the left or below for the right. Toggle rows independently. The clock
stays anchored and its button switches the date. Save persists the order
through tools/settings.py. Escape cancels. The preview keeps the chosen
order when space runs out and exposes hidden readings in Modules.
The Appearance tab also changes icon size in Dock.qml.

```sh
cd ~/native-session
bash tools/preview.sh get bar.order
bash tools/preview.sh set bar.order agents,clock,scene,disk,ram,volume,power
bash tools/preview.sh undo
bash tools/preview.sh set bar.volume off
bash tools/preview.sh undo
bash tools/preview.sh set dock.size large
bash tools/preview.sh undo
```

All seven keys must appear once in bar.order. The CLI uses commas
and the file uses an array. Visibility uses on or off for bar.ram,
bar.scene, bar.disk and bar.volume alongside the original switches.
dock.size accepts small, medium and large. Existing previews gain
defaults in memory. To revert the implementation stop the preview,
revert the change and use a fresh preview root with the old writer.

Bar.qml reads guest MemTotal minus MemAvailable in decimal MB every
10 seconds and root filesystem usage from df every minute when shown
or inspected. PipeWire provides output volume and mute state. UPower
provides battery state when available. Agent limits remain unavailable.
This preview does not measure host hardware or change power policy.

All 12 settings tests passed locally and in KVM. Dragged RAM across
the clock, saved, verified the CLI order and undid it. Verified 16%
root use and 40% volume against guest commands. No guest battery.
Clicked workspace 2 and returned to 1. Tested large and medium dock
icons, launched Foot from the dock and recalled the dock by clicking
its handle beside Foot. Hover alone sometimes failed to keep it open
under virtual pointer input. Click or use Ctrl+D with preview focus.
The installed service still answered ping. No new reboot, rebuild
or controlled idle measurements. Milestone one remains open.
Next check hover on a physical pointer before expanding dock actions.

## Calendar and glass · 21 December 2026

Click the clock or dock date to open the calendar. Desktop.qml places
the time, date and fraction of the day elapsed beside the month when
there is room. At less than 480 px of calendar width the grid stands
alone. The arrows browse months, including year boundaries. Click the
month heading to return to today. Closing the sheet clears the offset.
The existing minute clock drives the display without another timer.

[Monolith](https://github.com/apolloKapa/monolith) inspired the separate
time column and restrained highlights. Aurelius uses its own QML and
existing palette. Bar.qml and Dock.qml share the rim and highlight
colours from Desktop.qml. The dock lifts hovered icons. The bar omits
a missing laptop battery without changing the saved power preference.
Glass opacity still comes from bar.opacity. These are translucent
gradients without a compositor blur dependency.

In KVM we viewed Daybreak and Moonrise, advanced from December 2026 to
January 2027 and returned via the heading. Check the narrow layout
separately. To undo, revert this visual change and rebuild, or select
generation 9. There is no preferences migration.

## Control centre · 21 December 2026

Click the gear to open Controls. Right-click the bar or use the dock's
Appearance button to go straight to the sliders. The tabs stay in view
when scrolling. Modules still handles order and visibility.

ControlCentre.qml draws the built-in landscapes as previews and offers
a local image picker. The Colours tile alternates automatic and neutral
palettes. Dock cycles through Smart, Always, Auto and Off. Date and
Agents toggle their existing bar preferences. The date may still be
hidden on narrow bars and in Minimal. Save commits the entire draft,
including edits made on other tabs. Cancel discards it. Use
`aurelius-settings undo` to reverse the last saved change.

Volume and mute affect the current PipeWire output immediately. Change
them back directly. They are separate from the preference draft and
hidden in the windowed development preview. No new service is required.

In the 1280×800 guest, test both scenes, open and cancel the picker,
toggle Date, change tabs and cancel. Check the original config remains.
Save Daybreak and undo. Compare the volume and mute state before and
after with `wpctl get-volume @DEFAULT_AUDIO_SINK@`. To remove the panel
revert the change and rebuild or choose generation 10.

## Local photo colours · 21 December 2026

Choose an image under Controls and leave Colours on Automatic.
The four swatches show the panel, text, suggested accent and active
accent in order. Pick an accent in Appearance and switch images to
keep the last swatch fixed. Unlock to use the suggestion again.
Neutral mode uses the existing neutral surface. Cancel discards the
draft. Save and then run `aurelius-settings undo` to test reversal.

Desktop.qml creates a Quickshell ColorQuantizer for each successfully
loaded photo. Palette.js groups samples by hue, favours saturated colours
and chooses a light or dark surface from the sample brightness. The
result stays in memory. An empty sample uses dark neutral tones.
A missing image keeps Daybreak. Sampling covers the whole image, so
panoramas can contribute colours outside the visible crop. Region-based
contrast checks and a reusable image cache remain open.

Run `node tests/palette.cjs` to test hue wraparound, grey fallback and
black or white text selection. In the guest, try both a light and dark
image, change to a grey one and move a test file away before restarting.
For a narrow screen check the compact control centre and grid-only
calendar. Landscape.qml scales both built-in scenes uniformly around
the sun or moon. Revert and rebuild or boot generation 11 to undo.

## Startup contrast · 21 December 2026

Desktop.qml loads the saved scene before enabling the 250 ms crossfade.
During a scene change the depth clock waits until its matching background
is at least 75% visible. The photo clock follows the photo opacity.
These are presentation details. No new preference or service is required.

To check, save Moonrise, restart Quickshell and watch the first visible
clock. Switch to Daybreak and back. The white clock should not appear
against the peach sky, and the background should stay visible between
scenes. Keeping the lower landscape ready avoids a blank frame while
its canvas paints. Revert the change and rebuild to undo.

## Visual review · 26 December 2026

These captures compare generation 16 and generation 17 at 1280 × 800
in the same KVM guest. Both used the same saved profile, including
the Islands layout and 32 px bar. The clock and live readings reflect
capture time. Click a thumbnail to inspect the full-size PNG.

| Scene | Before | After |
|---|---|---|
| Moonrise | [![Moonrise before](visual/before-moonrise.png)](visual/before-moonrise.png) | [![Moonrise after](visual/after-moonrise.png)](visual/after-moonrise.png) |
| Daybreak | [![Daybreak before](visual/before-daybreak.png)](visual/before-daybreak.png) | [![Daybreak after](visual/after-daybreak.png)](visual/after-daybreak.png) |

A third pair used a local coastal sunset JPEG. That image and its
screenshots stay local. The sampled warm colours, contrast panel and
photo icon appeared without changing the saved accent.

Open [Appearance](visual/appearance.png) to preview the new controls.
The screenshot shows Sans, Bold, Left and Satin. Save and restart
Quickshell, then check the selected values with the [shared writer](ownership.md).
Use Undo after a single save to restore the previous choices. For a
disposable preview use the commands at the top of this page.

The glass is drawn with translucent fills, a directional gradient and
two edges. Layered silhouettes soften the shadow. No blur service,
external icon download or continuous animation was added. The desktop
clock still uses the shared minute clock. Only the landscape clock
uses a Canvas and the existing ridge paths.
