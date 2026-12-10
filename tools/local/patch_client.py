#!/usr/bin/env python3
"""Prepare local client compatibility patches and redirect legacy service links."""
from pathlib import Path
import hashlib
import struct
import zlib
from local_links import AMFLinks, URLS, rewrite_client_links

ROOT = Path(__file__).resolve().parents[2]
VERSION = 'v0.3.21.0.2_'


def records(data):
    offset = 0
    while offset < len(data):
        size = struct.unpack_from('>I', data, offset)[0]
        payload = data[offset + 4:offset + 4 + size]
        if len(payload) != size or len(payload) < 2:
            raise ValueError('Invalid base-resource record')
        length = struct.unpack_from('>H', payload)[0]
        yield payload[2:2 + length].decode('utf-8'), payload
        offset += 4 + size
    if offset != len(data):
        raise ValueError('Invalid base-resource boundary')


def reconstruct_client():
    # Reconstruct the actual production client selected by dm.dm. The loose
    # LittleNinjasClient.swf is a different build from the multipart client.
    manifest = (ROOT / 'apache/dm.dm').read_text(encoding='utf-8-sig').strip().split('|')
    base, sizes, sequence = manifest
    sizes = list(map(int, sizes.split(',')))
    sequence = list(map(int, sequence.split(',')))
    assert sorted(sequence) == list(range(1, len(sizes) + 1))
    content = zlib.decompress(b''.join(
        (ROOT / 'apache' / f'{base.lower()}_{i}').read_bytes() for i in range(7)))
    parts = []
    offset = 0
    for size, index in zip(sizes, sequence):
        parts.append((index, content[offset:offset + size]))
        offset += size
    client = b''.join(part for _, part in sorted(parts)) + content[offset:]
    assert client[:3] == b'CWS'
    assert len(zlib.decompress(client[8:])) + 8 == struct.unpack_from('<I', client, 4)[0]
    assert hashlib.sha256(client).hexdigest() == 'ae5f45e23b97ba6e5c4d8536b08ae4c37be4fcefb8435447797f28c056b155f6'
    return client


def patch_client(output):
    source = ROOT / 'apache/source/BaseSource'
    combined = b''.join((source / f'{VERSION}baseSource_{i}').read_bytes() for i in range(7))
    original = list(records(zlib.decompress(combined)))
    assert len(original) == 540
    patched = []
    changed = 0
    for name, payload in original:
        if name == 'Binary_GameDataConfig.kv':
            name_length = 2 + len(name.encode())
            config = zlib.decompress(payload[name_length:])
            assert config.startswith(b'\x0a\x0b\x01') and config.endswith(b'\x01')
            assert b'Jumpfight' not in config
            # AMF3 dynamic object: append an inline string property before the
            # final empty-name marker. Existing reference indices stay intact.
            # 1 selects the client's built-in path that skips the intro replay.
            config = config[:-1] + b'\x13Jumpfight\x06\x031\x01'
            payload = payload[:name_length] + zlib.compress(config)
            changed += 1
        if name.startswith('Binary_'):
            name_length = 2 + len(name.encode())
            data = zlib.decompress(payload[name_length:])
            if URLS.search(data.decode('utf-8', errors='replace')):
                data = AMFLinks(data).rewrite()
                payload = payload[:name_length] + zlib.compress(data)
        patched.append((name, payload))
    assert changed == 1
    packed = b''.join(struct.pack('>I', len(payload)) + payload for _, payload in patched)
    assert list(records(packed)) == patched
    for (name, before), (other_name, after) in zip(original, patched):
        assert name == other_name
        if name not in ('Binary_GameDataConfig.kv', 'Binary_GameFeature.kv', 'Binary_PlatConfigLocal.kv',
                        'Binary_News.tab', 'Binary_strategy.kv', 'Binary_LanguageLimit_LianYun.kv'):
            assert before == after
    compressed = zlib.compress(packed)
    output.mkdir(parents=True, exist_ok=True)
    chunk_size = len(compressed) // 7
    for i in range(7):
        end = (i + 1) * chunk_size if i < 6 else len(compressed)
        (output / f'{VERSION}baseSource_{i}').write_bytes(compressed[i * chunk_size:end])
    from task_client_fix import apply_task_fix
    client = rewrite_client_links(apply_task_fix(reconstruct_client()))
    (output / 'latest-client.swf').write_bytes(client)
    print('Prepared client overlay: local service links, task/battle fixes, Jumpfight = 1')


if __name__ == '__main__':
    patch_client(ROOT / 'tools/local/state/client')
