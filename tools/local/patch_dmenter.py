#!/usr/bin/env python3
"""Build a reproducible, loopback-only DmEnter variant; keep the original intact."""
import argparse
import hashlib
import json
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[2]
SOURCE_SHA256 = '89bc9cc69e03a6b6db0372fcfe929837f0af97f39957ffcc7ccb440fac75601b'
STUB_RVA = 0x32240


def local_stub():
    # Windows x64: RCX=this. Leaf function, no stack or nonvolatile registers.
    return (bytes.fromhex('c7 41 08') + struct.pack('<I', 6500)
            + bytes.fromhex('c7 41 0c') + struct.pack('<I', 6500)
            + bytes.fromhex('48 b8') + b'local\0\0\0'
            + bytes.fromhex('48 89 41 10 b8 02 00 00 00 c3'))


def build(source):
    if hashlib.sha256(source).hexdigest() != SOURCE_SHA256:
        raise ValueError('DmEnter.exe does not match the analyzed build; refusing to patch')
    data = bytearray(source)
    pe = struct.unpack_from('<I', data, 0x3c)[0]
    optional = pe + 24
    sections = optional + struct.unpack_from('<H', data, pe + 20)[0]
    assert data[sections:sections + 8] == b'.text\0\0\0'
    virtual_size, text_rva, raw_size, raw_offset = struct.unpack_from('<IIII', data, sections + 8)
    assert (virtual_size, text_rva, raw_size, raw_offset) == (0x31235, 0x1000, 0x31400, 0x400)
    stub = local_stub()
    cave = STUB_RVA - text_rva + raw_offset
    assert cave + len(stub) <= raw_offset + raw_size
    assert not any(data[cave:cave + len(stub)])
    data[cave:cave + len(stub)] = stub
    struct.pack_into('<I', data, sections + 8, STUB_RVA + len(stub) - text_rva)
    # DmLic vtable slot 0, proven by the accompanying MAP and caller.
    vtable = 0x36890 - 0x33000 + 0x31800
    assert struct.unpack_from('<Q', data, vtable)[0] == 0x140009690
    struct.pack_into('<Q', data, vtable, 0x140000000 + STUB_RVA)
    # NetServer::OpenListen sockaddr_in.sin_addr: INADDR_ANY -> 127.0.0.1.
    bind = 0x1b347 - text_rva + raw_offset
    assert data[bind:bind + 11] == bytes.fromhex('c7 84 24 ec 01 00 00 00 00 00 00')
    data[bind + 7:bind + 11] = bytes([127, 0, 0, 1])
    # Recompute the PE checksum with the checksum field cleared.
    checksum = optional + 64
    struct.pack_into('<I', data, checksum, 0)
    total = 0
    padded = data + b'\0' * (len(data) % 2)
    for (word,) in struct.iter_unpack('<H', padded):
        total += word
        total = (total & 0xffff) + (total >> 16)
    total = (total & 0xffff) + (total >> 16)
    struct.pack_into('<I', data, checksum, total + len(data))
    return bytes(data)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=ROOT / 'app/bin/DmEnter.exe')
    parser.add_argument('--output', type=Path, default=ROOT / 'app/bin/DmEnter-local.exe')
    args = parser.parse_args()
    if args.source.resolve() == args.output.resolve():
        parser.error('output must be different from source')
    patched = build(args.source.read_bytes())
    if args.output.exists() and args.output.read_bytes() != patched:
        parser.error('output already exists with different content')
    args.output.write_bytes(patched)
    print(json.dumps({'output': str(args.output), 'sha256': hashlib.sha256(patched).hexdigest(),
                      'bind': '127.0.0.1', 'license_status': 2, 'pcu': 6500}))


if __name__ == '__main__':
    main()
