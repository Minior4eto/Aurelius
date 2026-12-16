# G16 inventory · 2026-12-16

Public summary of a read-only inspection from a restricted session.
Detailed host diagnostics stay local. Firmware and CPU match the target
ASUS Zephyrus G16 GA605WV with Ryzen AI 9 HX 370 and Radeon 890M.
The AMD driver is amdgpu. NVIDIA software was present but the reported
RTX 4060 was absent from the exposed PCI list. Verify its binding and
power state in a native session. The internal panel advertises 2560×1600
at 60 and 240 Hz. MediaTek MT7925 uses mt7925e.

EFI, LUKS storage and swap were observed. Confirm the storage mapping,
second SSD slot, active power services and actual display mode locally.
The kernel advertises s2idle and hibernation. Resume remains untested.

## Desktop evidence

Ryoku reports Hyprland live. Installed Hyprland 0.57.2 and Quickshell 0.3.2.
Paths below start in ~/.config. No symlinks found inside hypr or quickshell.
Ryoku ownership queries distinguish files that look equally editable.

- hypr/hyprland.lua is an overlay fork from ryoku/user_edits/hypr/.
  It loads environment, keyboard, generated GPU and monitor files, monitor
  overrides, base modules including binds and autostart, Hub settings,
  performance overrides, private and hotkey modules, user.lua, then
  hyprland-gui.lua (HyprMod marker). The comment calling user.lua last
  is stale. The separate hyprland.conf sources quicklook.conf twice.
  Live entry selection and successful execution need native confirmation.
- keyboard.lua sets US. settings.lua and hyprland-gui.lua set US plus
  Bulgarian phonetic. modules/env.lua selects Bibata-Modern-Ice while
  hyprland-gui.lua selects Adwaita. Autostart also requests Bibata.
  Conflicting definitions confirmed. No observed overwrite or evidence
  identifying an AI edit as the cause. Compare effective settings and
  file timestamps across a normal login before attributing changes.
- ryoku-gpu and ryoku-monitor regenerate gpu.lua and monitors.lua.
  Hub/provider regenerates rebinds.lua. user.lua is seeded once.
  modules/autostart.lua starts the Ryoku session and reapplies power.
  systemd/user/ryoku-shell.service starts ryoku-shell daemon.
  ryogami is linked under the session target. These files establish intent, not running state.
- ryoku-desktop materializes quickshell/shell/shell.qml. ryoku-shell
  owns ryoku/shell.json. QS Bar layout has launcher, workspaces, CPU,
  volume, memory and AI at left, clock centered, media, quick controls,
  connectivity, power, brightness, sensors, storage, GPU, layout and
  status at right. No current height inferred. Request screenshots later.

## Workflows to preserve

Base binds use Super with Enter for terminal, Space for launcher, Tab for
overview, digits for workspaces, A for floating, H to hide a window,
Alt+H for scratchpad and Alt+E for Yazi in Kitty. Check live overrides.
Kitty, Yazi, Neovim, Zen, Docker and QEMU packages observed. Confirm daily
choices before migration. Preserve Python, Rust and web work, optional
containers, VMs, local AI and the gaming checklist in Aurelius.md.

## Native checks still needed

In a normal laptop session, review locally with no redirection to Git.
Use systemd-detect-virt, lspci -k, lsblk -o TYPE,SIZE,FSTYPE,MOUNTPOINTS,
findmnt -no FSTYPE /, swapon --show=TYPE,SIZE and powerprofilesctl get.
Check systemctl is-active asusd power-profiles-daemon and systemctl --user
is-active ryoku-shell ryogami. Compare hyprctl monitors, hyprctl binds
and hyprctl getoption input:kb_layout with the files above. Record only
sanitized conclusions. Never switch GPU modes to complete this inventory.

Idle RAM and sustained unplugged discharge remain unmeasured. Use the
[measurement procedure](docs/measurements.md) when a clean session is available.
