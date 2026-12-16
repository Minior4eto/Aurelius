# First console test · pending

Use a new isolated VirtualBox guest, 2 vCPUs, 4096 MiB RAM, EFI, SATA
and one dynamic 40 GiB virtual disk. Start with VMSVGA and 3D off.
Record VirtualBox version, graphics settings, resolution and renderer.
Follow [safety and recovery](security-recovery.md). Boot a trusted
x86_64 NixOS minimal installer. Transfer a reviewed Git archive as
read-only media, copy into guest scratch space and disconnect the media.
Do not expose the host home directory.

From the copied project root in the guest, run:

```sh
export NIX_CONFIG='experimental-features = nix-command flakes'
nix flake check --no-update-lock-file
nix build --no-update-lock-file .#nixosConfigurations.virtualbox.config.system.build.toplevel
test -x result/init
```

Stop on any error. The initial lock uses the
[Home Manager release lock](https://raw.githubusercontent.com/nix-community/home-manager/release-26.05/flake.lock)
for nixpkgs and [published release pin metadata](https://git.jonsantmyer.com/nix-config/tree/flake.lock)
for Home Manager. These were transcribed offline from web results.
Verify upstream revision provenance and hashes before installation. If
validation fails, investigate and review a new lock in the guest.

## Later installation inside the guest only

After approval for disk preparation, confirm systemd-detect-virt reports
oracle, EFI is present and lsblk shows only the intended blank 40 GiB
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
nixos-install --flake .#virtualbox
nixos-enter --root /mnt -c 'passwd operator'
```

Set private passwords interactively. Detach installer, boot, log in as
operator, check ip route and getent hosts nixos.org, then reboot and
verify login again. Snapshot before the next change. In a writable copy
inside the installed guest use sudo nixos-rebuild switch --flake .#virtualbox
after a reviewed change and test the previous generation. Repeat on a
fresh guest before marking reproducibility. No graphical components yet.
