# Appearance preview · 17 December 2026

Run in the dedicated Aurelius KVM guest under Hyprland. The test copy
is in ~/studio. For another guest use the same commands from a checkout
with Quickshell and Python 3 or the generation 6 settings wrapper.
No rebuild, shortcuts outside the window or autostart changes are needed.

```sh
cd ~/studio
bash tools/preview.sh
```

Open the gear or press Ctrl+, inside the preview. Switch scenes, drag
the height slider or use its arrow keys. Choose a swatch to lock the
accent or Unlock to follow the scene again. Automatic colours off uses
a neutral base. Save with Ctrl+Enter or discard with Escape. The bar is
a window preview, so a workspace number shows state only.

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
  bar.layout floating or full, wallpaper.source dawn or night,
  palette.mode wallpaper or neutral and optional palette.locks.accent
  in #RRGGBB. The CLI accepts auto to remove the lock. A file lock
  serializes normal writers. GUI Save checks a content hash before
  replacing the file. previous.json holds one private undo snapshot.
- desktop/preview/shell.qml watches the file, debounces writes and
  keeps the running scene on validation errors. Repair malformed input
  directly and save again. Cancel stale drafts after outside edits.
  External editors bypass the lock and undo history. An invalid file
  on cold launch needs repair before the bar appears.
- Landscape.qml draws two local gradient fixtures. The bar derives
  colours from their shared sky, mist and mountain colours. Chip.qml
  draws the editor buttons. There is no photo sampler yet. Time and
  active workspace are live. Slots 1–5 are navigation placeholders.
  Agent limits and battery data are unavailable and shown as dashes.

## Guest checkpoint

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
peak excludes this preview. Milestone one is open. Next, review the
bar at both widths before integrating it into the guest session.
To undo the implementation stop the preview and revert the change.
Rebuild only if the new writer was installed.
