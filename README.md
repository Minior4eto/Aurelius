# Aurelius

A personal NixOS distribution for one Zephyrus G16. Read the
[original plan](Aurelius.md) first. It governs the architecture.
The owner has since opened development on [GitHub](https://github.com/Minior4eto/Aurelius).
See [session issues](https://github.com/Minior4eto/Aurelius/issues) for changes
and [AGENTS.md](AGENTS.md) for the updated publication instructions.

## 2026-12-16 · Phase 1 in progress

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

Next, start from the powered-off console snapshot and test Hyprland
before adding Quickshell. Milestone one stays open through terminal
shortcuts, the minimal bar, persistent height changes, three cold-boot
memory runs and fresh-guest reproduction.
