#!/usr/bin/env bash
# Package only committed build inputs and tests, without the Git directory.
set -euo pipefail
cd "$(dirname "$0")/.."
output=${1:-aurelius-source.iso}
[[ $output == *.iso && ! -e $output && ! -L $output ]] ||
  { echo 'Choose a new .iso output path' >&2; exit 1; }
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
files=(flake.nix flake.lock hosts/qemu/default.nix home/default.nix modules/base.nix
       tests/guest.sh tests/guest.nix tools/check-guest.sh
       desktop/quickshell/{shell,Desktop,Theme,Glass,Motion,Symbol,Bar,Chip,ControlCentre,DepthClock,Dock,Landscape,Modules,StatusPanel}.qml
       desktop/quickshell/{Palette,Network,Style}.js desktop/quickshell/icons tools/settings.py tests/desktop.sh)
git diff --quiet HEAD -- "${files[@]}" || { echo 'Commit build inputs first' >&2; exit 1; }
mkdir "$scratch/files"
git archive HEAD -- "${files[@]}" | tar -xf - -C "$scratch/files"
xorriso -as mkisofs -quiet -R -V AURELIUS_SRC -o "$scratch/source.iso" "$scratch/files"
# Avoid replacing an existing image even if another run finished first.
mv -n -- "$scratch/source.iso" "$output"
[[ ! -e $scratch/source.iso ]]
