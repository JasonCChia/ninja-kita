#!/usr/bin/env python3
"""Verify only the curated native asset subset, with bounded output."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def verify():
    manifest = json.loads((ROOT / 'porting/assets.json').read_text())
    checked = []
    for asset in manifest['assets']:
        output = ROOT / asset['output']
        if hashlib.sha256(output.read_bytes()).hexdigest() != asset['sha256']:
            raise ValueError(f'Native asset changed: {asset["output"]}')
        for source in asset['sources']:
            if hashlib.sha256((ROOT / source).read_bytes()).hexdigest() != asset.get('source_hashes', {}).get(source, asset.get('source_sha256')):
                raise ValueError(f'Legacy source changed: {source}')
        checked.append(asset['output'])
    print(json.dumps({'verified':len(checked),'outputs':checked},indent=2))


if __name__ == '__main__':
    verify()
