#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sample=$(mktemp)
trap 'rm -f "$sample"' EXIT
check() {
  truncate -s "$1" "$sample"
  status=0
  result=$(bash tools/media-size.sh "$sample" 2>&1) || status=$?
  [[ $status == "$2" && $result == *"$3"* ]] || { echo "Failed at $1 bytes: $result"; exit 1; }
}
check 0 2 'Usage'
check 2999999999 0 'below target'
check 3000000000 0 'preferred range'
check 3500000000 0 '— preferred range'
check 3500000001 0 'above preferred'
check 4000000000 0 'above preferred'
check 4000000001 1 'over 4 GB'
echo 'Media size boundaries passed.'
