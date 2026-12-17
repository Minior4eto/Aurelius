# Aurelius

A personal NixOS distribution for one Zephyrus G16. Read the
[original plan](Aurelius.md) first. It governs the architecture.
The owner has since opened development on [GitHub](https://github.com/Minior4eto/Aurelius).
See [session issues](https://github.com/Minior4eto/Aurelius/issues) for changes
and [AGENTS.md](AGENTS.md) for the updated publication instructions.

## 2026-12-17 · Appearance preview

In the Aurelius guest, run `bash tools/preview.sh` from the reviewed
checkout. Open the gear to try two gradient landscapes, adjust bar height
and lock an accent. Switch among five layouts, hide modules and arrange
the four preview dock actions. Click the clock for a calendar. Click a live RAM,
storage or volume reading to open Modules and drag rows across the clock.
Appearance offers three dock sizes. [Preview instructions and results](docs/preview.md)
cover the isolated settings, keyboard controls, stop and undo commands.
The installed session remains windowless. Milestone one stays open.

## 2026-12-16 · Hyprland guest testing

See the [agent handoff](handoff/README.md) and [progress checklist](handoff/CHECKLIST.md) to see what is done and where setup ends.

- [Inventory](SYSTEM-INVENTORY.md) records the public hardware summary and Ryoku settings
  writers visible from the restricted session. Native checks and
  [controlled measurements](docs/measurements.md) remain open.
- [Ownership](docs/ownership.md) and [recovery](docs/security-recovery.md)
  explain where changes belong and how to undo them.
- [QEMU procedure](docs/qemu.md) covers the only flake output.
  The stock NixOS 26.11 live installer reached a working shell under QEMU.
  No laptop installation target exists.

- [Installation media](docs/installation-media.md) targets a 3–3.5 GB ISO with a 4 GB ceiling.

Run `bash tests/check.sh` for offline structure and sampler checks.
The guest target is QEMU/KVM with virt-manager. Run
`bash tests/qemu-smoke.sh` to check the virtual hardware in software
emulation without an ISO or access to existing VMs.
The [installed KVM console](docs/qemu.md) passed the locked 26.05 build,
password login, networking, reboot and previous-generation recovery.
The 26.11 installer was detached before booting the new disk. Both system
closures measured 1.2 GiB. One console sample measured 396,763,136 bytes
in use. The graphical idle limit remains 1,000,000,000 bytes.

[Hyprland and Foot](docs/qemu.md) ran in the visible
KVM guest. At the guest display, log in as operator and run
`exec start-hyprland`. Press Super+Enter to open a terminal. The
[interim memory check](docs/measurements.md) covers Hyprland alone.

The setup desktop now runs a [Quickshell session](docs/qemu.md) with no
visible windows, audio, a stock lock screen (Super+L) and the
[`aurelius-settings`](docs/ownership.md) command. Three cold boots peaked
at [716,152,832 bytes](docs/measurements.md). Milestone one stays open through the minimal
bar, visible preference behaviour, repeat measurements and fresh-guest
reproduction.
