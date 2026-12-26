# QEMU tests · Installed KVM guest

The owner selected QEMU/KVM with Virtual Machine Manager (virt-manager)
in place of VirtualBox. The original plan remains archived unchanged.
Use [NixOS Minimal ISO for Intel/AMD](https://nixos.org/download/#nixos-iso)
as guest optical media. Verify the download against its official checksum.
Never boot the laptop from this ISO.

1. In Virtual Machine Manager use the QEMU/KVM connection and create
   a new VM from local install media. Select the ISO, generic Linux if
   needed, 4096 MiB RAM and 2 CPUs. Create a fresh 40 GiB sparse qcow2
   disk. Name it Aurelius-Console and customize before starting.
2. Select Q35, UEFI without Secure Boot, VirtIO disk and video, 3D off,
   and a VirtIO NIC on an existing NAT network. Check the QEMU guest
   agent channel is present. Disable USB redirection, host shares and
   clipboard integration. Follow [safety and recovery](security-recovery.md).
3. Confirm only the new virtual disk and installer are attached. Boot
   the ISO. Record versions, acceleration, resolution and renderer.
   Transfer the reviewed project archive or fetch the reviewed GitHub
   commit inside the guest. Keep the host home directory private.

Run `bash tools/check-guest.sh` from the guest copy. It requires x86_64,
EFI and QEMU or KVM and only builds the system. The core commands
are below. If the live installer runs short of temporary store space,
use a dedicated NixOS build guest with persistent storage.

```sh
export NIX_CONFIG='experimental-features = nix-command flakes'
nix flake check --no-update-lock-file
nix build --no-update-lock-file .#nixosConfigurations.qemu.config.system.build.toplevel
test -x result/init && test -s result/kernel && test -s result/initrd
nix path-info -Sh ./result
```

Stop on any error. The initial lock uses the
[Home Manager release lock](https://raw.githubusercontent.com/nix-community/home-manager/release-26.05/flake.lock)
for nixpkgs and [published release pin metadata](https://git.jonsantmyer.com/nix-config/tree/flake.lock)
for Home Manager. These were transcribed offline from web results.
Verify upstream revision provenance and hashes before installation. If
validation fails, investigate and review a new lock in the guest.

## Offline configuration checks

From the repository root, run `bash tools/source-iso.sh` with Git, tar
and xorriso installed. It creates aurelius-source.iso using committed
files only. It refuses to overwrite an existing image. For a new revision
pass a fresh filename such as `bash tools/source-iso.sh source-v2.iso`.
This optional data disc carries source files only. It is not bootable.

Attach it read-only as a second CD in the disposable guest. Boot the
NixOS installer and use a separate mount point so /mnt stays available
for the installation target. Run inside the guest:

```sh
sudo mkdir -p /run/aurelius-src
sudo mount -o ro /dev/disk/by-label/AURELIUS_SRC /run/aurelius-src
cd /run/aurelius-src
bash tests/guest.sh
```

With networking, run `bash tools/check-guest.sh` there to repeat the
local checks and continue through the locked flake check and build.
Keep the source mounted while using it. Afterwards change to your home
directory, run `sudo umount /run/aurelius-src` and eject the data disc.

On 2026-12-16 Nix 2.35.6 parsed all five Nix files in the live QEMU guest.
The test captures the arguments passed to nixosSystem with stand-ins
for external inputs. It checked the local guest, account, Home Manager
wiring, boot, disk labels and network policy. A scratch copy missing
the firewall enable setting failed as expected. In that offline run the flake check stopped fetching locked nixpkgs
because the disconnected guest could not resolve github.com. No build
or disk preparation ran. The source disc can be discarded after ejection.

## Installation inside the guest only

After approval for disk preparation, confirm systemd-detect-virt reports
kvm or qemu, EFI is present and lsblk shows only the intended blank 40 GiB
virtual disk plus optical media. Stop on mismatch. The agreed test layout
for this scaffold is GPT with a 1 GiB FAT32 EFI system partition labeled
AUR_EFI and remaining ext4 labeled AUR_ROOT. These are new filesystem
labels, never identifiers inferred from the laptop. Once prepared, as
installer root inside that guest:

```sh
mount /dev/disk/by-label/AUR_ROOT /mnt
mount --mkdir -o umask=0077 /dev/disk/by-label/AUR_EFI /mnt/boot
findmnt -R /mnt
```

Verify both mounts against the guest disk before continuing.

```sh
nixos-install --flake .#qemu
nixos-enter --root /mnt -c 'passwd operator'
```

Set private passwords interactively. Detach installer, boot, log in as
operator, check ip route and getent hosts nixos.org, then reboot and
verify login again. Snapshot before the next change. In a writable copy
inside the installed guest use sudo nixos-rebuild switch --flake .#qemu
after a reviewed change and test the previous generation. Repeat on a
fresh guest before marking reproducibility. The original console-only
stage is recorded below.

## 2026-12-16 · Stock live boot passed

The [reference ISO](installation-media.md) booted read-only under QEMU
11.1.4 with TCG software emulation, Q35, UEFI, 2 CPUs, 4096 MiB RAM,
VirtIO VGA at 1280×800 and no network or shares. At the live shell,
systemd-detect-virt returned qemu, lsblk showed the optical installer
and a blank 40 GiB VirtIO disk, and nix --version reported 2.35.6.
The temporary VM was stopped without partitioning or installing.

This verifies the stock 26.11 live environment only. The project still
pins 26.05.
## 2026-12-16 · First locked build passed

The installer SHA-256 matched the [published digest](installation-media.md).
With one-time permission outside the restricted sandbox, the host could
access KVM, GitHub and the Nix cache. Read-only libvirt 12.10.0 reported
QEMU 11.1.4. This run used standalone QEMU/KVM, Q35, UEFI, 2 CPUs,
4096 MiB, VirtIO VGA, serial console and user-mode NAT without forwarding.
The kernel and initrd came from the verified installer. Both optical
discs were read-only. The sole disk was a new blank 40 GiB VirtIO disk.
No graphical renderer or desktop memory measurement was taken.

Inside the live guest, HTTPS reached GitHub and the Nix cache. GitHub
comparisons showed both locked commits were ancestors of the respective
26.05 release branches. Running `nix hash path` on each input reported
by `nix flake archive --no-update-lock-file --json` matched both hashes
in flake.lock. No pin changes were needed.

The dry run estimated 512.2 MiB to fetch and 1.3 GiB unpacked. During
the build the temporary store approached its 2 GiB limit. In this live
guest only, after confirming /nix/.rw-store was tmpfs, we ran
`mount -o remount,size=2400M /nix/.rw-store` as root. Powering off
discards that limit and the temporary build.

`bash tools/check-guest.sh` passed the local assertions, locked flake
check and full build. The script now checks the executable init and
both boot images because a missing kernel or initrd prevents startup.
The updated script also passed in a writable guest copy. Revert the
script change to restore the previous init-only check.

The result was `qwp402gg38wqhnic5ybjrvssmzp51rz6-nixos-system-aurelius-vm-26.05.20261116.f684076`
under /nix/store. Its 1.2 GiB closure includes dependencies. It measures
neither ISO size nor idle RAM. Recursive content verification with
`nix store verify --recursive --no-trust "$sys"` on the result path
passed for 626 paths. This checks stored contents separately from trust.
Repeating the build with `--offline` reused the same output.

## Installed console test

The first install used the verified closure inside the live guest.
After verifying the mounts above, we used
`nixos-install --system "$sys" --no-channel-copy --no-root-password`
with the complete build path in sys. Root remained locked. We set a
private operator password interactively and copied the reviewed source
to /etc/aurelius in the guest. The initial system lacked serial output,
so we temporarily appended `console=tty0 console=ttyS0,115200` to its
systemd-boot options for headless testing. The powered-off snapshot
preceded the first disk boot. Both optical discs were detached.

The installer warned about readable EFI random seed data. Generation 1
mounted /boot with mode 0755. In hosts/qemu/default.nix the new FAT
mask removes group and other access. Use the same mask on the installer
mount above. The guest kernel parameters keep the display console and
add a password-protected serial console. Keep the serial endpoint private.
No port forwarding or SSH is needed.

From the installed guest with the updated source, run as root:

```sh
cd /etc/aurelius
bash tools/check-guest.sh && nixos-rebuild switch --flake .#qemu
```

Check for success before rebooting. The switch updated fstab but the
existing mount stayed at 0755. After reboot, as operator run
`stat -c %a /boot` and `test ! -r /boot/loader/random-seed`.
Expect 700 and exit status zero. Both passed on generation 2.

### Recovery evidence · 2026-12-16

The installed guest booted generation 1, then generation 2 after the
rebuild. We selected generation 1 once via systemd-boot, logged in
and verified the original system path. The next reboot returned to 2.
The following commands reproduce the checks. Use the actual entry IDs
shown by bootctl. Generation 1 predates serial support, so use the
virtual display for that entry. In the headless test we temporarily
restored its serial options and removed them after recovery.

```sh
readlink -f /run/current-system
systemctl --failed
systemctl is-active firewall home-manager-operator
systemctl is-active sshd  # expect inactive
ip route
getent hosts nixos.org
curl -fsS https://cache.nixos.org/nix-cache-info
sudo bootctl list
# Only after checking the ID of the previous generation
sudo bootctl set-oneshot nixos-generation-1.conf
sudo reboot
```

Compare the system path after each login. Generation 1 matched the
first build above. Generation 2 matched
`qh81q4kpk67if91sqjvjyf5yhiqk0z26-nixos-system-aurelius-vm-26.05.20261116.f684076`
under /nix/store. Both passed password login, routing, DNS and HTTPS
with active firewall and Home Manager, inactive SSH and no failed units.
Root was locked. Shutdown logged watchdog warnings during reboot, but
all requested boots completed. The cause remains unverified.

Back on generation 2, `nix flake check --offline --no-update-lock-file`
passed in /etc/aurelius. A single console MemTotal minus MemAvailable
reading was 396,763,136 bytes. This was an early diagnostic without
the five-minute wait or desktop. The powered-off image passed
`qemu-img check` after the second snapshot.

To undo the configuration change, revert the guest module and matching
test, rebuild and reboot using the virtual display. This also restores
the wider EFI permissions. Prefer keeping the mask when only removing
serial access. See [recovery](security-recovery.md) for snapshot limits.

## Hyprland and Foot

Use the powered-off working console snapshot before changing the guest.
The visible test used Virtual Machine Manager on the QEMU/KVM user
session, a transient libvirt domain, local SPICE, Q35, UEFI, VirtIO
video with 3D off, user-mode NAT, two CPUs and 4096 MiB RAM. Keep the
display local and disable clipboard, file transfer and host shares.
Never open the same disk in two running VMs. Shutting down a transient
domain removes its listing. The disk still contains the installation.

In the guest, use a writable copy of the reviewed source. As root:

```sh
cd /etc/aurelius
bash tools/check-guest.sh && nixos-rebuild switch --flake .#qemu
```

Check the output for success and reboot. At the VM display, log in as
operator on tty1 and run `exec start-hyprland`. This keeps password login
and returns to the login prompt on exit. The serial console is for
diagnostics. Inside Foot use `hyprctl configerrors`, `hyprctl monitors`
and `hyprctl clients` to verify the result. For a separate serial login
as operator use `hyprctl -i 0` with the same subcommands after confirming
the instance with `hyprctl instances`.

| Guest keys | Expected result |
|---|---|
| Super+Enter twice | Two tiled native Wayland Foot terminals |
| Super+arrow | Focus the neighboring window |
| Super+A | Toggle floating |
| Super+H then Alt+H | Hide the window, then show the scratchpad |
| Super+Shift+2, Super+1, Super+2 | Move to workspace 2, leave and return |
| Super+Q | Close the focused window |
| Super+Shift+E | Exit the session |

The host can intercept Super keys. The tests sent keys directly to the
guest through libvirt. This avoids changing Ryoku shortcuts.

Generation 3 booted the locked 26.05 system. Hyprland 0.55.4 reported
Lua configuration, DRM and a 1280×800 display at 74.994 Hz. Two Foot
windows tiled at 619×772 each. The initial scratchpad move followed the
window. Setting `follow = false` in home/default.nix fixed that.
Generation 4 passed the locked check, build, switch and live reload.
The generated Lua matched the updated binding and reported no config
errors. The virtual keyboard verified Super+A, Super+H, Alt+H, moving
to workspace 2, switching between workspaces and closing a terminal.
No failed system or operator units were reported.

The 4.1 GiB system closure includes uncompressed dependencies. A separate
ISO build is needed for the [media budget](installation-media.md).
To return to the console, select the saved console generation at boot
(generation 2 here), or revert the desktop change and rebuild. The
console path remains available without launching the compositor.

Generation 4 also booted from disk. Login and manual launch passed.
After reboot we repeated tiling, Super+Left focus, scratchpad hide and
recall, and window close. Super+Shift+E had ended the earlier session.
A scratch copy with the terminal shortcut changed failed the guest
assertion as expected. The reboot again printed a watchdog warning.
The guest reported iTCO_wdt inactive after boot and a ten-minute
systemd reboot watchdog. We left those settings unchanged. The cause
of the shutdown message remains open.

## 2026-12-16 · Quickshell, audio and lock

Generation 6 passed the locked check, build and switch. The guest XML
gained an ich9 virtual sound card with no host audio output. With the
guest network link down, a cold boot and Hyprland login showed one
Quickshell instance that answered `ping`, and PipeWire listed a sink and
source. Restarting the service left one instance. Super+Shift+E stopped
it, and the next login started exactly one. Super+L showed the stock
swaylock screen. A wrong password kept it locked and the right one
unlocked it. UPower reported no battery without errors.

Run the ping inside the session. From another shell also set
XDG_RUNTIME_DIR and WAYLAND_DISPLAY, or no instance is found.

```sh
quickshell ipc -c aurelius call aurelius ping
```

swaylock is wrapped, so look for it with `pgrep -f bin/swaylock`.
This guest keeps no EFI variables across power-off. Use
`bootctl set-oneshot` followed by a guest reboot, never a shutdown.

Shutdown prints `watchdog0: watchdog did not stop!` and the reboot then
completes. systemd keeping the iTCO watchdog armed during reboot is the
likely reason, not yet proven. The watchdog settings are unchanged.

To undo, revert the commit and rebuild, or boot generation 4. Powered-off
snapshot `setup-gen6` was taken after the build and before these tests.

## Native shell · 17 December 2026

On the installed guest log in at tty1 and run `exec start-hyprland`.
No manual Quickshell command or preview is needed. The existing
Home Manager session service launches desktop/quickshell/shell.qml.
Its shared Desktop.qml uses the primary guest screen. The wallpaper
ignores reserved space and mouse input. Only the bar reserves space.
The dock limits input to a bottom handle while hidden. The editor and
calendar use a temporary overlay with on-demand keyboard focus.
Click the gear again to dismiss the editor or use Cancel. Changes
belong to [the preferences writer](ownership.md).

From Foot in the guest checkout, with the preview closed, run

```sh
quickshell ipc -c aurelius call aurelius ping
hyprctl layers
bash tests/desktop.sh
```

Expect aurelius-desktop, one wallpaper, one bar and a dock unless
disabled. The editor adds aurelius-sheet. With the default floating
margin the top reservation is saved height plus nine logical pixels.
Full width reserves only the saved height. Open Foot twice with
Super+Enter. Both terminals should tile below the bar and stay in
place when opening the gear. Click the bottom handle to recall the
dock over a terminal. The preview-only Ctrl+D is not a global shortcut.

Generation 7 passed the locked guest build, switch, repeat rebuild
and reboot. The GUI saved 89% glass opacity and 10 px corners.
At 1280×800 the two Foot windows each measured 619×731 at 32 px
bar height, then 619×729 at 34 px. Returning to 32 restored both.
The VM adopted the tested Moonrise and Islands preferences through
the writer once. New profiles use shipped defaults. The old 34 px
preferences.json remains intact.

The first staging attempt used a reserved QML name. Moving the
windowed entry to desktop/preview.qml fixed a separate import error.
After the first reboot, undoing dock Off failed to remap the layer.
Generation 8 binds the layer to the requested mode directly. The
locked check and build passed with a 4.2 GiB closure. Switching among
Off, Always and Smart and undoing Off passed the layer check. The VM
reported EGL, portal registration and input warnings. Rendering and
settings worked. Portal functions remain unverified.

To undo, choose generation 6 for the prior session at boot. Its source
was backed up under /etc/aurelius-gen6 in this guest. Use the matching
source for future rebuilds or revert the native change and rebuild.
Generation 7 is the first layered fallback with the known dock issue.
No laptop tests or new controlled memory runs are included. Next repeat
the [idle procedure](measurements.md) with the native shell and prove
a fresh guest can reproduce the desktop.

After rebooting generation 8 and starting Hyprland normally, the
desktop service passed tests/desktop.sh with 41 px reserved, no tiled
shell window and no failed units. The installed QML and settings
writer matched the reviewed files by SHA-256. Opacity, radius and
height survived. Launching the isolated preview caused the expected
window check failure. Stopping only the preview restored the pass.
All 13 settings tests passed on the host and in the guest.

## Local wallpaper · 21 December 2026

The generation 8 source matched the previous revision for all three
changed files. The backup is /etc/aurelius-gen8. The first test switch
exposed a problem at 1280×800. The overlay covered the Qt file dialog
buttons. Hiding the entire parent surface also hid its dialog. Desktop.qml
now keeps a one-pixel parent alive and hides the editor while picking.
The staged shell showed both buttons and saved a PNG whose name contained
a space and a number sign. The locked guest check and rebuild passed.

To roll back, choose Moonrise and save before selecting generation 8 in
the boot menu. Its writer accepts only the built-in scenes. Use the
matching backup for any generation 8 rebuild.

Generation 9 booted and loaded the saved image. All 15 settings tests
passed both locally and inside KVM. Moving the PNG away and restarting
Quickshell showed Daybreak and an unavailable label. Cancel in the picker
restored the editor and retained the path. Changing height to 34 and back
to 32 passed tests/desktop.sh with 43 and 41 px reserved respectively.
Restoring the file and restarting brought the photo back. The guest still
logs DRI2 warnings and a portal registration warning appeared after boot.
Portal integration and the three cold-boot measurements remain open.

## Status tab · 25 December 2026

The installed generation 15 guest was snapshotted while powered off.
The previous guest sources are in /etc/aurelius-gen15. The locked flake
check, 4.2 GiB system build and switch to generation 16 passed. All 17
settings tests passed on the host and in KVM. The host also passed
the network, palette and media checks.

At 1280×800, the gear → Status and the Wired reading opened the panel.
Four test pings to the guest's virtual gateway produced both graph traces.
Hiding Network removed the reading immediately. Cancel restored it and
the saved configuration remained byte-for-byte unchanged. KVM displayed
the no-battery message. Physical battery and Wi-Fi behaviour remain open.
The guest logged EGL, portal registration and Wayland text input warnings.

After reboot, the running system matched generation 16, the settings file
still matched its pre-upgrade copy and one ip monitor process was active.
The native shell passed with 41 px reserved and no failed units. The first
serial reconnect found the previous test session still attached. Closing
that session allowed the check to run. The separate firmware smoke test
also passed with its expected disconnected network warning.

To repeat, run `bash tests/desktop.sh` after login and open Status during
local network activity. Follow [rollback instructions](ownership.md) before
selecting generation 15. Repeat the [three cold boots](measurements.md)
before claiming an idle result for this change. Fresh installation remains open.

## Visual refinement · 26 December 2026

The generation 16 guest was snapshotted while powered off. The source
backup is /etc/aurelius-gen16. Preview testing exposed an unavailable
easing enum in a shared script and a Canvas font parsing warning. Moving
the curve to Motion.qml and using single-word FreeFont family names
for the clock resolved both. The largest monospaced time initially
overlapped the sun. The clock now accounts for the focal point and
limits how far the skyline can cover the digits.

The locked flake check, 4.2 GiB closure build and switch to generation 17
passed. Installed QML matched the staged directory. The host and guest
passed 20 Python tests. Native layer checks reported 41 px reserved.
Selecting Sans, Bold, Left and Satin in Appearance, saving and restarting
Quickshell retained all four choices. CLI undo and cancelling a second
draft returned the original configuration byte for byte. The original
undo backup was restored after the tests.

The [visual comparison](preview.md) covers two built-in scenes and one
local photo. To repeat, run `bash tests/desktop.sh` after login, use
Appearance to switch scenes, check the desktop and cancel the draft.
See [ownership](ownership.md) before reverting. Host Qt lint still
reports incomplete Quickshell imports and unqualified QML access.
The VM reported EGL, portal and Wayland text input warnings. Physical
hardware and fresh installation remain unverified.
