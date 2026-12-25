#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
echo '3128d8bce6a10d09ff2e0931d1fcc3bfa643a5568617a81263f478b4d8cea821  Aurelius.md' | sha256sum -c -
python3 -B - <<'PY'
import base64, json, re
from pathlib import Path
from tools.sample import memory
assert memory('MemTotal: 500 kB\nMemAvailable: 100 kB\nSwapTotal: 20 kB\nSwapFree: 10 kB') == (409600,10240)
nodes=json.loads(Path('flake.lock').read_text())['nodes']
assert nodes['home-manager']['inputs']['nixpkgs']==['nixpkgs']
for name in ('home-manager','nixpkgs'):
    node=nodes[name]
    assert node['original']['ref'] in Path('flake.nix').read_text()
    assert re.fullmatch('[0-9a-f]{40}',node['locked']['rev'])
    assert len(base64.b64decode(node['locked']['narHash'].removeprefix('sha256-'),validate=True))==32
for f in Path('.').rglob('*.nix'):
    assert not re.search('by-uuid|/dev/nvme|hosts/g16',f.read_text()), f
for f in [*Path('.').glob('*.md'), *Path('docs').glob('*.md')]:
    for link in re.findall(r'\]\(([^)]+)\)', f.read_text()):
        assert link.startswith('https://') or (f.parent/link).exists(), link
print('Offline checks passed. Nix evaluation and boot are separate.')
PY
python3 -B -m unittest discover -s tests -p 'test_*.py'
bash tests/media-size.sh
if command -v node >/dev/null; then
    node tests/palette.cjs
    node tests/network.cjs
else
    echo 'Palette and network unit tests skipped (node unavailable)'
fi
