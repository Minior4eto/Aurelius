# Aurelius

A personal NixOS distribution for one Zephyrus G16. Read the
[original plan](Aurelius.md) first. It governs the architecture.
The owner has since opened development on [GitHub](https://github.com/Minior4eto/Aurelius).
See [session issues](https://github.com/Minior4eto/Aurelius/issues) for changes
and [AGENTS.md](AGENTS.md) for the updated publication instructions.

## 2026-12-26 · Visual refinement

Open the sliders → Appearance to preview clock type, weight, size,
placement, surface finish and corners. See [before and after](docs/preview.md),
[settings and rollback](docs/ownership.md) and [guest checks](docs/qemu.md).
[All 36 idle readings](docs/measurements.md) passed across three cold boots,
peaking at 892,387,328 bytes in KVM. Milestone one remains open.

## 2026-12-25 · Network and battery status

Click Wired or open the gear → Status for local traffic rates and
battery information. See [settings and undo](docs/ownership.md) and
[generation 16 checks](docs/qemu.md). The three-boot memory result below
applies to generation 15.

## 2026-12-21 · Native desktop memory in KVM

Generation 15 passed the 1,000,000,000-byte idle limit on all 36
readings across three cold boots. Peak use was 879,902,720 bytes
with zero swap. See [measurements](docs/measurements.md) for the
configuration, repeat procedure and limits of this result.

## 2026-12-21 · Startup contrast

Moonrise opens directly on its night sky. Later scene changes retain
the [crossfade](docs/preview.md) and reveal the clock near the end.

## 2026-12-21 · Desktop clock

The time sits behind the ridges on Moonrise and Daybreak. Right-click
the bar for Appearance → Desktop clock. See [settings and rollback](docs/ownership.md).

## 2026-12-21 · Photo colours and compact controls

Select a local image in Controls to tint the shell. See the
[palette and portrait checks](docs/preview.md) for testing and undo.

## 2026-12-21 · Control centre

Open the gear for wallpaper previews, desktop controls and live output
volume. Right-click the bar for Appearance. See [controls and undo](docs/preview.md).

## 2026-12-21 · Calendar and glass

Click the clock for a larger time display and month navigation.
See [desktop design notes](docs/preview.md) for controls and rollback.

## 2026-12-21 · Local wallpaper selection

Appearance now offers a local PNG or JPEG with a Daybreak fallback.
See [settings and rollback](docs/ownership.md).
Generation 9 passed the [KVM picker, reboot and fallback checks](docs/qemu.md).

## 2026-12-17 · Native Quickshell desktop in KVM

Log in as operator on tty1 and run `exec start-hyprland`. Home Manager
starts the [desktop](docs/qemu.md) with the session. Super+Enter opens
Foot below the bar. The wallpaper, bar, dock and settings use separate
Wayland layers. Click the gear to change scene, layout, height, glass
opacity and corners. Click a reading to move modules across the clock.
Save applies to the guest. Escape cancels a focused edit.

Use [aurelius-settings](docs/ownership.md) for the same preferences.
The [windowed preview](docs/preview.md) remains available for isolated
experiments. Milestone one stays open pending fresh-guest reproduction
and remaining bar and recovery checks.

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

Generation 6 included a windowless Quickshell service, audio and
Super+L. Its [716,152,832 byte peak](docs/measurements.md) predates the
visible shell. Measure the new desktop separately.
