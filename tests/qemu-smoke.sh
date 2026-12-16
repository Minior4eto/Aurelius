#!/usr/bin/env bash
# Start firmware on an isolated disposable disk. No network backend.
set -euo pipefail
firmware=${1:-/usr/share/edk2/x64/OVMF.4m.fd}
[[ -r $firmware ]] || { echo 'Pass the path to a combined OVMF firmware image' >&2; exit 1; }
scratch=$(mktemp -d)
trap 'rm -f "$scratch/test.qcow2" "$scratch/console.log"; rmdir "$scratch"' EXIT
qemu-img create -q -f qcow2 "$scratch/test.qcow2" 40G
{
  sleep 6
  echo 'info status'
  echo 'quit'
} | timeout 20 qemu-system-x86_64 -no-user-config -nodefaults -machine q35 -accel tcg \
  -m 4096 -smp 2 -bios "$firmware" -display none -monitor stdio \
  -serial "file:$scratch/console.log" -device virtio-vga -nic none -device virtio-net-pci \
  -drive "file=$scratch/test.qcow2,format=qcow2,if=virtio" | grep 'VM status: running'
grep -aq 'BdsDxe' "$scratch/console.log"
echo 'Firmware smoke test passed. No OS installed.'
