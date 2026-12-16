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
- [VirtualBox procedure](docs/virtualbox.md) covers the only flake output.
  The console is the first test so graphics problems can be isolated later.
  No laptop installation target exists.

Run `bash tests/check.sh` for offline structure and sampler checks.
Nix, /nix and VBoxManage were absent in the initial session. Shell DNS
could not reach GitHub. Pins have not been fetched or verified by Nix.
Next run `nix flake check --no-update-lock-file` in the disposable guest
as documented, then build the system. No evaluation, installation or boot
has passed yet.

Milestone one stays open through console boot, previous-generation
recovery, Hyprland, terminal shortcut, minimal Quickshell bar, persistent
height changes, three cold-boot memory runs and fresh-guest reproduction.
