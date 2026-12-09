#!/usr/bin/env python3
"""Fetch the pinned official runtime assets and verify their SHA-256 hashes."""
import hashlib
from pathlib import Path
import urllib.request

VENDOR = Path(__file__).resolve().parent / 'vendor'
ASSETS = [
    ('jre8-windows.zip',
     'https://github.com/adoptium/temurin8-binaries/releases/download/jdk8u514-b01/OpenJDK8U-jre_x64_windows_hotspot_8u514b01.zip',
     '24c1162da5716dc261a57544a9a97ab302f5b3bd425ebea68769a39a29af3efe'),
    ('ruffle-0.8.0.tgz',
     'https://registry.npmjs.org/@ruffle-rs/ruffle/-/ruffle-0.8.0.tgz',
     '33e36db218a69723bf9263ccaddcabf2a8cf59d4634e28fa89a60d6969357363'),
]


def fetch():
    VENDOR.mkdir(exist_ok=True)
    for name, url, digest in ASSETS:
        target = VENDOR / name
        if target.exists() and hashlib.sha256(target.read_bytes()).hexdigest() == digest:
            print(f'Verified {name}', flush=True)
            continue
        partial = target.with_suffix(target.suffix + '.part')
        print(f'Downloading {name}', flush=True)
        with urllib.request.urlopen(url, timeout=300) as response, partial.open('wb') as out:
            while chunk := response.read(1024 * 1024):
                out.write(chunk)
        if hashlib.sha256(partial.read_bytes()).hexdigest() != digest:
            raise ValueError(f'Checksum mismatch for {name}; keeping the .part file for inspection')
        partial.replace(target)


if __name__ == '__main__':
    fetch()
