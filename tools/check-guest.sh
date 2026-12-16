#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ $(systemd-detect-virt) =~ ^(kvm|qemu)$ ]] || { echo 'Requires a QEMU guest' >&2; exit 1; }
[[ $(uname -m) == x86_64 && -d /sys/firmware/efi ]] ||
  { echo 'Requires x86_64 and EFI boot' >&2; exit 1; }
bash tests/guest.sh
nix_cmd=(nix --extra-experimental-features 'nix-command flakes')
"${nix_cmd[@]}" flake check --no-update-lock-file
system=$("${nix_cmd[@]}" build --no-update-lock-file --no-link --print-out-paths \
  '.#nixosConfigurations.qemu.config.system.build.toplevel')
[[ $system == /nix/store/* && -x "$system/init" ]] || { echo 'Missing system init' >&2; exit 1; }
for image in kernel initrd; do
  [[ -f "$system/$image" && -s "$system/$image" ]] ||
    { echo "Missing or empty $image" >&2; exit 1; }
done
echo 'System closure size (separate from installer size and idle RAM)'
"${nix_cmd[@]}" path-info -Sh "$system"
echo "Built $system. Boot and recovery are still untested."
