# QEMU console test · Installed KVM guest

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
and xorriso installed. It creates aurelius-source.iso using eight committed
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
fresh guest before marking reproducibility. No graphical components yet.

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
Next boot the verified snapshot's working disk, confirm the generation
with `readlink -f /run/current-system` and test Hyprland separately.
Fresh-guest reproduction and the graphical benchmark remain open.
