# Where to change things

| Choice | Authoritative location | Test and undo |
|---|---|---|
| Release and dependencies | flake.nix selects branches, flake.lock fixes exact versions. Home Manager shares nixpkgs. | Check and build in the guest. Revert the dependency commit to restore both. |
| Guest boot, serial console, EFI permissions, disk labels, account | hosts/qemu/default.nix | Boot the disposable guest, test login and check that /boot has mode 0700. Restore the snapshot if boot fails. |
| Audio, battery service, lock password check, settings command | modules/base.nix | Run wpctl status, upower -e and aurelius-settings show. Revert and rebuild. |
| Quickshell and screen lock | home/default.nix, QML in desktop/quickshell/ | Call quickshell ipc -c aurelius call aurelius ping, expect aurelius-desktop. Press Super+L. Revert and rebuild. |
| Saved preferences | aurelius-settings only (tools/settings.py) | Set bar.height 32 then 34. Use undo for the last save. |
| System policy and Hyprland installation | modules/base.nix | Check start-hyprland, DHCP, firewall and absence of SSH after reboot. Select the previous generation to undo. |
| Hyprland layout, keybindings and Foot | home/default.nix via Home Manager | Run hyprctl configerrors and press Super+Enter. Revert source and rebuild. |
| Future laptop | hosts/g16/ reserved | No output until hardware is verified. Never import into QEMU. |
| Layer placement and input | desktop/quickshell/Desktop.qml owns surfaces. Bar.qml and Dock.qml own their contents. | Run bash tests/desktop.sh in the guest. Restore the prior generation to undo. |

Home Manager generates ~/.config/hypr/hyprland.lua. Edit the Lua block
in home/default.nix, rebuild in the guest and run `hyprctl reload` in
the graphical session. Editing the generated symlink would bypass its
owner. See the [keyboard test](qemu.md).

## Mutable settings

The [preview](preview.md) and CLI both call tools/settings.py. The new
writer uses $XDG_CONFIG_HOME/aurelius/config.json (default ~/.config).
The preview wrapper redirects XDG_CONFIG_HOME to a separate private
development root. Home Manager never writes either settings file.
A draft overrides saved values only until Save or Cancel.

Generation 6 ran the original command using preferences.json.
Its height survived a rebuild and reboot. When the new writer first
runs in a root containing only legacy preferences, it imports the
validated height and leaves the original as a backup. Once config.json
exists the new writer ignores preferences.json. After rollback, the
old command sees the old height. Reapply later changes explicitly.
Do not mix the two writers in the same root.


The installed desktop uses the system command. Open the gear and use
Save, or run these in a guest terminal.

```sh
aurelius-settings show
aurelius-settings set bar.opacity 89
aurelius-settings set bar.radius 10
aurelius-settings undo
```

Opacity accepts 75–100 percent and affects the bar and dock. The editor
keeps a denser background for legibility. Bar corners accept 0–32 logical
pixels, capped visually at half the height. Full width uses square corners.
Defaults are 94 and 16. Undo swaps the last two saved states, one edit
at a time. Home Manager installs the QML directory. Never edit its
generated symlink or copy the preview cache over an existing config.

## Local wallpaper

In Appearance, click Choose image… and select a PNG or JPEG in the guest.
Cancel discards the preview. Save records the absolute path through
tools/settings.py, leaving the image in place. The command line uses
the same preference. Substitute an existing guest file.

```sh
aurelius-settings set wallpaper.source "$HOME/Pictures/sky.jpg"
aurelius-settings get wallpaper.source
aurelius-settings undo
```

Desktop.qml crops the image to fill the screen. Palette.js derives colours
from local images in Automatic mode. Accent locks still apply.
The writer checks readability and extension. Qt checks decoding.
If a saved image fails to load, Daybreak stays visible and the path
remains editable. Choose another image or save a built-in scene.
Before reverting to an older generation, set wallpaper.source to dawn
or night because older writers reject paths.

To test in the guest, try a filename containing spaces and #, cancel,
then save and log back in. Move the test file away and restart the
shell. Check for Daybreak, change the bar height, and restore the file.
Verify the image on the next launch. Run `bash tests/desktop.sh` with
the preview closed.

## Desktop clock

Right-click the bar and use Appearance → Desktop clock. Preview Depth,
Plain or Off, then Save or Cancel. The clock in the bar is independent.
The shared writer in tools/settings.py accepts the same choices.

```sh
aurelius-settings get wallpaper.depth
aurelius-settings set wallpaper.depth plain
aurelius-settings undo
```

Depth maps to `auto` and is the default for existing configurations.
Landscape.qml shares the two mountain outlines with DepthClock.qml.
The clock clips its digits against those paths using the landscape's
crop and scale. The existing minute clock drives the drawing. No
additional timer or background process is needed.

Local photos have no foreground mask. They use the plain clock with a
contrast panel, as do portrait, short or very wide views. In extremely
short views the desktop clock hides to leave room for the bar and dock.
Check both built-in scenes and switch to a local image to see the fallback.

Before booting generation 12, run `aurelius-settings set wallpaper.depth auto`
in generation 13. The writer omits the default key on disk so the earlier
writer can read the settings. Plain and Off require the newer writer.

## Network and battery status

Open the gear → Status or click a network or battery reading. The two
switches control bar visibility. Save applies the draft and Cancel discards
it. A battery reading requires a laptop battery reported by UPower.
The same switches are available in the guest terminal.

```sh
aurelius-settings set bar.network off
aurelius-settings undo
aurelius-settings get bar.power
```

Bar.qml listens for link and route changes with iproute2 and refreshes the
route list after a burst. Network.js chooses the usable main-table default
with the lowest metric. Wired and Wi-Fi are guesses from the interface name.
A route can exist without internet access. Policy routing, VPNs and multiple
default routes can send traffic elsewhere. No external probe is made.

StatusPanel.qml reads /proc/net/dev once per second while Status is visible
with a selected interface. Rates include all traffic on that interface.
The graph keeps up to 30 rate samples in memory and clears on close,
interface change or counter reset. Run `node tests/network.cjs` to check
route selection, missing data and rate calculations.

tools/settings.py inserts Network immediately before Audio on older layouts
without rewriting them on read. To roll back to generation 15, enable Network,
place it immediately before Audio in Modules and save. This omits the new
fields on disk. Check the same settings before using an older writer with
a backup created by a newer one.

## Visual settings

Open the sliders at the right of the bar → Appearance, or right-click
the bar. Narrow editors call this tab Style. Preview a choice and use
Save to keep it. Cancel discards the entire draft. The same
`aurelius-settings` writer validates the CLI and the editor. Version 1
files without a style block expand in memory. An explicit save omits
that block when all six choices match the defaults.

| Setting | Default | Other choices |
|---|---|---|
| style.typeface | serif (FreeSerif) | sans (FreeSans), mono (FreeMono) |
| style.weight | regular | bold |
| style.size | 100 | 70–120 percent |
| style.position | auto | left, center, right, lower |
| style.material | glass | satin, solid |
| style.radius | 22 | 0–32 logical pixels |

The desktop clock keeps the existing Depth, Plain and Off preference.
Auto placement follows the landscape focal point when Depth is available.
Manual positions and photos use a contrast panel. Left, center and right
sit near the top. Lower sits above the dock. Small screens limit the size.

Glass and Satin use the existing bar.opacity for the bar and dock.
Satin reduces the highlights. Solid keeps the saved opacity for later
and renders an opaque base. The clock panel and popovers retain a denser
background. Bar corners still use bar.radius independently. Full width
keeps square ends. Other outer surfaces use style.radius capped to fit.

```sh
aurelius-settings set style.typeface mono
aurelius-settings get style.typeface
aurelius-settings undo
```

To return to generation 16, restore all six defaults above and Save
before selecting the earlier generation. Its writer cannot read custom
style blocks. Avoid undoing into a newer backup on that generation.

In desktop/quickshell/, Theme.qml derives roles from the active scene,
palette mode and accent lock. Style.js holds the text scale, font families,
spacing and motion constants. Glass.qml draws highlights and a stepped
shadow without a blur pass. Symbol.qml loads the local icons/ SVGs.
Desktop.qml owns the draft and controls. DepthClock.qml, Bar.qml and
Dock.qml render them. Home Manager installs this directory as a unit.
