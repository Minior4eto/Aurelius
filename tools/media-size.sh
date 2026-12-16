#!/usr/bin/env bash
# Measure the complete image file, including its boot partitions.
set -euo pipefail
if [[ $# != 1 || ! -f $1 || ! -s $1 ]]; then
  echo 'Usage: bash tools/media-size.sh <nonempty ISO file>' >&2
  exit 2
fi
bytes=$(stat -Lc %s -- "$1")
printf '%d bytes (%d.%03d GB) — ' "$bytes" "$((bytes / 1000000000))" "$((bytes / 1000000 % 1000))"
if (( bytes < 3000000000 )); then
  echo 'below target, check feature coverage without padding'
elif (( bytes <= 3500000000 )); then
  echo 'preferred range'
elif (( bytes <= 4000000000 )); then
  echo 'above preferred range, review contents'
else
  echo 'over 4 GB ceiling'
  exit 1
fi
