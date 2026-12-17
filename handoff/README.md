# Aurelius · Agent handoff

**16 December 2026 · Hyprland works in KVM. Milestone one is open.**

The next agent owns setup through a working, measured Qt 6/QML
Quickshell session. **Stop before visual design.** The owner wants
to return to the original assistant for the bar, layout, theme and
motion. Use the [checklist](CHECKLIST.md) to track the work.

## Update: setup finished, VM shut down

The [setup checklist](CHECKLIST.md) is done. **Next is design with the
owner.** The guest is powered off. Generation 6 is the default and
powered-off snapshot `end-setup-gen6` is the recovery point.

Start it and open its screen on the host:

```sh
virsh -c qemu:///session start Aurelius-Console
virt-manager --connect qemu:///session --show-domain-console Aurelius-Console
```

Log in as operator and run `exec start-hyprland`. Super+Enter opens a
terminal and Super+L locks. Ask for the owner's bar screenshots before
deciding layout, style or motion. A bar that controls Wi-Fi will also need
a network service. Open items are listed in the checklist.

### What changed in the last session

Before the connection dropped: the Quickshell config and Home Manager
wiring, the settings writer with its tests, and a first build (generation
5). None of it was committed then.

After resuming: audio, UPower, swaylock and the settings command
(generation 6), lifecycle and persistence checks, three cold-boot memory
readings, an internet check, docs, and issues 12 to 14. The libvirt domain
became persistent and gained a virtual sound card.

## Where we left off

The [tested build](https://github.com/Minior4eto/Aurelius/commit/ff65b151926915740c5d2823d351038fb800248b)
boots pinned NixOS 26.05 with integrated Home Manager. The 26.11 ISO
was only the installer. Generation 4 passed password login, manual
Hyprland launch, Foot shortcuts and reboot. Generation 2 is the known
console fallback. We tested recovery from 2 to 1 and back to 2.

The Hyprland-only guest peaked at **574,074,880 bytes** in one session.
The full desktop must stay at or below **1,000,000,000 bytes** on every
sample. The 4.1 GiB system closure measures dependencies on disk.
The future installer has a separate 3–3.5 GB target and 4 GB ceiling.

## Resume safely

1. Read [AGENTS.md](../AGENTS.md), [Aurelius.md](../Aurelius.md),
   [README.md](../README.md), [SYSTEM-INVENTORY.md](../SYSTEM-INVENTORY.md)
   and all of [docs](../docs/). Run `git status -sb`. Preserve unrelated
   files, including untracked screenshots. Follow [issue 10](https://github.com/Minior4eto/Aurelius/issues/10).
2. The owner wants to watch. In Virtual Machine Manager look under
   **QEMU/KVM User session → Aurelius-Console**. The guest was left
   running with a process monitor. Check its current state first.
   A transient listing disappears on shutdown. The local guest XML
   and disk are under ignored `private/kvm1/`. Verify the XML, disk
   and exclusive access before restarting. Never run two copies.
3. At the guest display, if logged out, sign in as operator on tty1
   and run `exec start-hyprland`. Press Super+Enter for Foot. Inside
   the guest, check the following before a rebuild.

```sh
systemd-detect-virt
readlink -f /run/current-system
hyprctl configerrors
systemctl --failed
systemctl --user --failed
```

Expect KVM, no Hyprland errors and no failed units. Compare the guest
source in /etc/aurelius as root with the reviewed revision. The host
checkout and guest copy are separate. See [QEMU instructions](../docs/qemu.md)
for transfer, build and recovery. Keep the screen visible during tests.

Use only the dedicated guest and disposable virtual storage. No Ryoku
changes, existing VM changes, physical disks, shared home, forwarded
ports or persistent agent privileges. Keep credentials, raw diagnostics
and personal images out of public Git. Report unexpected state before
risking user data. To undo this documentation handoff, revert its commit.
