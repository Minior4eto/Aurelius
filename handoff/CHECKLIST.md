# Aurelius progress checklist

[Start here](README.md) · 16 December 2026

## Verified so far

- [x] Record a [sanitized G16 inventory](../SYSTEM-INVENTORY.md) and identify Ryoku settings writers. Native measurements remain open.
- [x] Pin NixOS 26.05 and Home Manager, verify hashes and upstream revisions, and keep laptop hardware out of the guest.
- [x] Verify installer checksum, KVM, libvirt and network access. Boot the stock installer with UEFI.
- [x] Pass offline tests, locked flake checks, full console build and offline repeat.
- [x] Install on a new 40 GiB virtual disk. Detach both discs. Verify login, networking, firewall, inactive SSH and reboot.
- [x] Restrict EFI access, test generation recovery and retain powered-off console snapshots.
- [x] Boot Hyprland 0.55.4 in the visible VM. Test Super+Enter, tiling, focus, floating, scratchpad, workspaces, logout and reboot.
- [x] Record [Hyprland-only memory](../docs/measurements.md) with no graphical windows open.

## Next agent · setup before design

- [x] Verify generation 4 or identify a newer working generation. Save a powered-off snapshot before major changes. The existing snapshots cover the console stage.
- [x] Check the recurring shutdown watchdog warning without disabling safeguards. Record whether reboot finishes and note any unresolved cause. Keep llvmpipe and DRI2 findings scoped to the guest.
- [x] Add pinned Qt 6/QML Quickshell support via Home Manager. Test a minimal nonvisual QML configuration in Hyprland. Verify launch, reload, logout, login, reboot and offline startup with one running instance.
- [x] Measure the incremental memory cost of Quickshell before adding other services. Keep the baseline comparable and record the renderer.
- [x] Prepare normal audio and session locking. Verify authentication, network and audio status, and that absent battery hardware is handled gracefully. Keep hardware claims separate.
- [x] Prepare the shared preference writer and tests per [ownership](../docs/ownership.md). Validate schema and range, serialize writes, replace atomically and preserve the last valid file on error. Keep mutable preferences outside Home Manager.
- [x] Test 34 → 32 → 34 and invalid input at the storage layer. Leave visible bar behavior for the design stage.
- [x] Verify all new files reach the guest. If adding separate QML or module files, extend the explicit list in [source-iso.sh](../tools/source-iso.sh) and update its docs and tests.
- [x] Run `bash tests/check.sh` in the checkout and `bash tools/check-guest.sh` inside the guest. Rebuild and boot. Record exact checks, failures, next command and undo in README and the relevant docs.
- [x] Follow the [public workflow](../AGENTS.md). Compare remote main, publish only reviewed changes through the connector when histories differ, verify links and open a fresh issue per distinct change. Never push private history.

Results are in [QEMU](../docs/qemu.md) and [measurements](../docs/measurements.md).
Still open: the shutdown watchdog cause is unproven, the GTK desktop portal
showed as failed once after the first logout and was not seen again, and
there is no network status service beyond DHCP.

**Hand back here.** Leave a working visible guest, a recovery point,
measurements and any blockers. Keep visual choices open.

## Original assistant and owner · design and milestone one

- [ ] Review the owner's Ryoku screenshots before deciding bar layout, style or motion. Keep reference images private.
- [ ] Build the minimal Quickshell bar with workspaces, clock, battery, network and audio. Show details on interaction.
- [ ] Verify actual height changes after reload, logout, rebuild and reboot. Reject invalid input and verify restoration to 34.
- [ ] Reproduce on a fresh VM. Retest keyboard navigation, terminal launch and previous-generation recovery.
- [x] Run the [full benchmark](../docs/measurements.md) on three cold boots. Wait five minutes, sample every five seconds for one minute and check all 36 values. Keep milestone one open until every criterion passes.

## Later milestones

- [ ] On separate disposable storage, test manual LUKS2 unlock, encrypted persistent swap, hibernation, kernel hardening, backup restore and [recovery](../docs/security-recovery.md).
- [ ] Complete the desktop and optional workload profiles. Build and verify the [installation media](../docs/installation-media.md).
- [ ] Complete native inventory and matched battery and RAM tests. Qualify graphics, sleep, peripherals, apps and games separately. Preserve Ryoku until explicit migration approval.
