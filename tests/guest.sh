#!/usr/bin/env bash
# Run in a Nix-equipped guest, including an offline live installer.
set -euo pipefail
cd "$(dirname "$0")/.."
for file in flake.nix hosts/qemu/default.nix modules/base.nix home/default.nix tests/guest.nix; do
  nix-instantiate --parse "$file" >/dev/null
done
nix-instantiate --eval --strict tests/guest.nix
