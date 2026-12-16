# QEMU console test · Aurelius boot pending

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
EFI and QEMU or KVM and only builds the system. The equivalent commands
are below. If the live installer runs short of temporary store space,
use a dedicated NixOS build guest with persistent storage.

```sh
export NIX_CONFIG='experimental-features = nix-command flakes'
nix flake check --no-update-lock-file
nix build --no-update-lock-file .#nixosConfigurations.qemu.config.system.build.toplevel
test -x result/init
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
the firewall enable setting failed as expected. Actual NixOS module
validation remains open. The flake check stopped fetching locked nixpkgs
because the disconnected guest could not resolve github.com. No build
or disk preparation ran. The source disc can be discarded after ejection.

## Later installation inside the guest only

After approval for disk preparation, confirm systemd-detect-virt reports
kvm or qemu, EFI is present and lsblk shows only the intended blank 40 GiB
virtual disk plus optical media. Stop on mismatch. The agreed test layout
for this scaffold is GPT with a 1 GiB FAT32 EFI system partition labeled
AUR_EFI and remaining ext4 labeled AUR_ROOT. These are new filesystem
labels, never identifiers inferred from the laptop. Once prepared, as
installer root inside that guest:

```sh
mount /dev/disk/by-label/AUR_ROOT /mnt
mount --mkdir /dev/disk/by-label/AUR_EFI /mnt/boot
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
pins 26.05. Before installing, verify the ISO against the publisher's
checksum. The isolated session could not fetch the pinned inputs.
Guest networking, KVM, the Aurelius build and installed boot remain open.
