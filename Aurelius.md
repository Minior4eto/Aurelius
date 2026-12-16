# Aurelius | Codex project handoff

**Decision made. Aurelius is a personal NixOS distribution for a 2024 ASUS ROG Zephyrus G16.** Start in VirtualBox. Keep Ryoku working until the replacement passes real hardware tests. Publication, a custom ISO and support for other machines can wait.

**Status at handoff:** Planning only. No inventory, repository, builds, benchmarks or installation have been confirmed. Inspect the actual workspace before assuming it is empty.

## Start here, Codex

The owner directs the project in everyday language and wants to learn through working examples. Take responsibility for implementation and verification. Explain each change briefly, including which file owns the setting, why it works, how to test it and how to undo it. ChatGPT can help with architecture and design. Claude can independently review diffs. Keep decisions in the repository so the next agent can continue without chat history.

**First session:** Complete steps 1 and 2 below where possible. If this is a cloud workspace or a VM, record that fact and prepare the local inventory procedure instead of reporting its hardware as the laptop's. Continue with the VM scaffold if possible. Finish with a short summary of files changed, checks actually run, unknowns and the next runnable step.

Do not repartition disks, modify Ryoku, change firmware, publish a repository or grant agents permanent root access as part of this handoff. Keep work local and private. Get explicit approval for destructive actions or changes to the live host. Verify the target machine and disk before any installation.

## What success looks like

- Keep Hyprland's keyboard-driven tiling, workspaces, scratchpads, floating windows and shortcuts. Borrow Apple's glass, motion and visual consistency while keeping the desktop useful with many windows open.
- Recreate what the owner loves about their customised Ryoku bar. Keep it minimal and informative. Reveal details on interaction. Ask for screenshots before settling the design.
- Prevent settings from silently reverting. A user, a settings panel and an AI agent must agree on where to make a change.
- **No more than 1 GB of RAM at idle** with the usable graphical desktop running. This supersedes the earlier 2 GB target.
- Prioritise battery life, privacy, a hardened kernel, reliable hibernation and a LUKS passphrase at every boot, including resume from disk. No Windows dual boot.
- Keep routine desktop use and local diagnostics functional offline. No Aurelius telemetry, mandatory account or automatic uploads.

## Reference laptop and workloads

| Item | Known or expected |
|---|---|
| Hardware reported by owner | 2024 Zephyrus G16, AMD Ryzen 9 HX, RTX 4060, 16 GB RAM, 1 TB SSD, internal display only |
| Verify locally | Likely GA605WV, Ryzen AI 9 HX 370 and Radeon 890M. Confirm exact model, panel modes, GPU drivers, firmware and storage layout. A second SSD slot exists. Its occupancy is unknown. |
| Current system | Ryoku with Hyprland and Quickshell. AI edits and Ryoku settings appear to conflict. Identify the actual writers before drawing conclusions. |
| Development | Python, Rust and web development. Offer project-specific Nix development shells. Docker, virtual machines and local AI should start on demand. |
| Occasional gaming | Steam, Counter-Strike, Rocket League, Roblox and Rainbow Six Siege. Verify current compatibility before migration. Flag unsupported titles and avoid promising multiplayer access. |

## Architecture and ownership

Use stable NixOS, pinned flake inputs, a committed flake.lock and Home Manager integrated into NixOS. Separate shared modules from machine-specific settings. Use Hyprland for window management and custom Qt 6/QML Quickshell components for the desktop.

| Proposed repository path | Responsibility |
|---|---|
| flake.nix | Expose separate VirtualBox and G16 configurations as they become available |
| hosts/virtualbox/ | Guest devices, graphics and guest integration |
| hosts/g16/ | Verified laptop hardware, storage, power and graphics |
| modules/ | Shared boot, kernel, privacy, networking, audio and optional workloads |
| home/ | User packages, Hyprland, keybindings and application configuration |
| desktop/ | Quickshell, reusable controls, themes and settings UI |
| tools/ | Diagnostics, memory measurement and future aurelius CLI |
| docs/ and tests/ | Ownership map, decisions, recovery, benchmark records and checks |

Give each setting **one authoritative writer**. Keep system policy in Nix. Use a validated, versioned user preferences file for frequently changed choices such as bar height, wallpaper and animation speed. The GUI and CLI should update that same file atomically. Keep temporary overrides in memory. Document precedence and identify generated files. Avoid having Home Manager replace a writable preferences file on activation.

**First end-to-end feature:** Change bar height from 34 to 32 through one supported interface. Reload Quickshell, log out, rebuild and reboot. Confirm the value persists. Restore 34 and verify again. Reject invalid input without losing the previous value. This directly tests the frustration that started Aurelius.

## Implementation order

### 1. Inventory Ryoku without changing it

- [ ] Identify the execution environment. On the laptop, inspect hardware, GPU drivers, boot mode, encryption status, swap, sleep modes, battery health, power services and display modes.
- [ ] Trace Hyprland includes, Quickshell entry points, symlinks, autostart, user services and Ryoku generators. Record evidence of who writes which setting. Separate suspected conflicts from confirmed ones.
- [ ] Record essential apps, shortcuts and workflows. Measure current idle memory and unplugged discharge under documented brightness, refresh rate and workload.
- [ ] Save a sanitised SYSTEM-INVENTORY.md. Exclude credentials, keys, serial numbers, UUIDs, addresses, account identifiers and raw private logs. Keep machine-specific sensitive material out of Git.

### 2. Establish the project

- [ ] Inspect existing files and Git status. Preserve unrelated work. Create a local Git repository if needed.
- [ ] Add README.md, AGENTS.md and a short CLAUDE.md pointing to the same instructions. Document configuration ownership, security decisions and recovery under docs/.
- [ ] Pin compatible inputs. Build the smallest bootable VirtualBox profile first. Keep laptop disk definitions out of the VM. Never invent device identifiers.
- [ ] Provide exact build and test commands for the implemented outputs. Run nix flake check and build the VM system closure when Nix is available. Record failures honestly. A successful evaluation does not prove the guest boots.

### 3. Establish the VirtualBox baseline

- [ ] Suggested starting guest on the 16 GB laptop: 2 virtual CPUs, 4 GB RAM, EFI and a dynamically allocated 40 GB virtual disk. Use a disposable virtual disk only. Record VirtualBox version, graphics settings, resolution and renderer.
- [ ] Boot a minimal console system. Check login, networking, reboot and recovery to a previous generation. Take a VM snapshot before major experiments.
- [ ] Add Hyprland, then Quickshell, then the minimal bar. Measure after each addition. If rendering fails, investigate guest graphics and record any software-rendering workaround. Keep it scoped to the guest.
- [ ] Verify keyboard navigation, terminal launch, settings persistence and rollback. Repeat from a fresh VM with the documented steps.

### 4. Prove encryption, recovery and hibernation

- [ ] Prototype on a fresh VM disk. Proposed layout is an EFI partition plus LUKS2 containing LVM volumes for Btrfs and persistent encrypted swap. Start with 24 GB swap on the 16 GB laptop, adjust from testing and size the VM separately.
- [ ] Require manual unlock. Ensure resume can access swap after unlocking. Never use a fresh random swap key on each boot for a hibernation image.
- [ ] Verify that the exact kernel and security policy allow hibernation. Check kernel configuration, lockdown, early boot resume and driver compatibility. Establish a working baseline, then add hardening incrementally. Record every compromise and keep a working fallback generation.
- [ ] Test recovery from a bad generation and restore a sample file from an encrypted independent backup. Document offline LUKS header backup and recovery. System rollback does not restore personal data.
- [ ] Evaluate signed boot and Secure Boot separately. Recheck hibernation after any change. Never silently drop either security or resume requirements.

### 5. Build the desktop within budget

- [ ] Start with workspaces, clock, battery, network and audio. Add launcher, notifications, media controls, control centre, screen lock and settings in small increments.
- [ ] Use a consistent theme, translucent surfaces, soft highlights and responsive motion. Reduce expensive blur on battery. Avoid continuous animation or polling when nothing changes.
- [ ] Add searchable shortcuts and a local diagnostics view. Grow the aurelius CLI around status, doctor, settings, test, diff and rollback. Support redacted JSON for agents. These commands are proposed, not installed.
- [ ] Add optional development, gaming, container, virtualisation and AI profiles individually. Keep unused services dormant.

### 6. Qualify the physical laptop before migration

- [ ] Verify backups by restoring data. Prefer a separate SSD if available. Preserve Ryoku until the owner approves migration.
- [ ] Run the desktop on AMD graphics and use NVIDIA on demand. Verify the RTX actually sleeps when unused. Check ASUS controls, charging limits, function keys, audio, Wi-Fi, Bluetooth, brightness, fans and display refresh.
- [ ] Compare battery discharge with Ryoku under matched conditions. Test endurance, balanced and performance modes. Earlier aspirations of under 10 W idle and 7+ hours light use are provisional, unmeasured goals.
- [ ] Repeat cold boots, lid suspend, overnight sleep and hibernation on AC and battery. Test after using the RTX and under memory pressure. Verify passphrase prompt, locked session, restored apps, graphics, network and audio.
- [ ] Re-run the memory test on the laptop. Confirm daily applications and record gaming limitations. Document recovery from a failed update before approving daily use.

## Idle memory acceptance test

Use this proposed convention consistently so results are comparable. Interpret 1 GB strictly as **1,000,000,000 bytes**. Estimate Linux memory in use as MemTotal minus MemAvailable from /proc/meminfo. This measures system-wide pressure approximately and accounts for reclaimable cache. It differs from summing application memory.

1. Cold boot and log into the default desktop. Leave Hyprland, Quickshell, the normal bar, networking, audio, lock service and intended background services running. Close user applications. Do not drop caches or disable required features.
2. Wait five minutes after login. Use a background sampler with no terminal window open. Sample every five seconds for one minute. The following command produces one sample in bytes.

```sh
awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2} END {if (t && a) print (t-a)*1024; else exit 1}' /proc/meminfo
```

3. Record median, maximum, swap usage, commit, enabled services, renderer and test environment. Repeat across three cold boots. Pass only if every sampled value is at or below the cap. Investigate swapping and memory growth separately.
4. Report guest and laptop results separately. Measure inside the guest, excluding the host VirtualBox process. VM results cannot certify battery life, physical GPU behaviour, firmware, hibernation or final laptop RAM usage.
5. If over budget, identify the largest contributors and compare against the previous stage. Report the excess and propose a measured fix. Never quietly redefine idle or relax the cap.

## Definition of the first milestone

A fresh VirtualBox guest boots a pinned Aurelius configuration into Hyprland with a minimal Quickshell bar. A keyboard shortcut opens a terminal. A bar preference survives a rebuild. A previous generation is recoverable. The benchmark report shows whether the 1 GB ceiling was met. Record any unmet criteria and keep the milestone open until they pass.

The owner should be able to ask “Where do I change this?” and get one clear answer, a test and an undo procedure.
