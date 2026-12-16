# Where to change things

| Choice | Authoritative location | Test and undo |
|---|---|---|
| Release and dependencies | flake.nix selects branches, flake.lock fixes exact versions. Home Manager shares nixpkgs. | Check and build in the guest. Revert the dependency commit to restore both. |
| Guest boot, serial console, EFI permissions, disk labels, account | hosts/qemu/default.nix | Boot the disposable guest, test login and check that /boot has mode 0700. Restore the snapshot if boot fails. |
| Audio, battery service, lock password check, settings command | modules/base.nix | Run wpctl status, upower -e and aurelius-settings show. Revert and rebuild. |
| Quickshell and screen lock | home/default.nix, QML in desktop/quickshell/ | Call quickshell ipc -c aurelius call aurelius ping, expect aurelius-setup. Press Super+L. Revert and rebuild. |
| Saved preferences | aurelius-settings only (tools/settings.py) | Set bar.height 32 then 34. Deleting the file restores defaults. |
| System policy and Hyprland installation | modules/base.nix | Check start-hyprland, DHCP, firewall and absence of SSH after reboot. Select the previous generation to undo. |
| Hyprland layout, keybindings and Foot | home/default.nix via Home Manager | Run hyprctl configerrors and press Super+Enter. Revert source and rebuild. |
| Future laptop | hosts/g16/ reserved | No output until hardware is verified. Never import into QEMU. |
| Future desktop | desktop/ for Qt 6/QML components and defaults | Test in the VM with the procedure below. |

Home Manager generates ~/.config/hypr/hyprland.lua. Edit the Lua block
in home/default.nix, rebuild in the guest and run `hyprctl reload` in
the graphical session. Editing the generated symlink would bypass its
owner. See the [keyboard test](qemu.md).

## Mutable settings design

System policy sets allowed values. Within those bounds temporary in-memory
overrides win over validated saved preferences, then shipped defaults.
The proposed file is ~/.config/aurelius/preferences.json. One writer
shared by GUI and CLI will validate the schema version and values,
serialize concurrent edits and atomically replace the file. Home Manager
must never generate or replace it. Keep generated views read-only.

The writer is the `aurelius-settings` command:

```sh
aurelius-settings show
aurelius-settings set bar.height 32
```

On 2026-12-16 the saved value 32 survived a rebuild and reboot in the
guest, 99 was rejected without changing it, and 34 was restored. The 24
to 64 bounds are provisional. No bar reads the value yet, so the visible
reload and logout test belongs to the design stage. There is no GUI and
no temporary override layer yet.
