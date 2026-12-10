"""Apply the reviewed task-dialog bytecode patch to the exact production SWF."""
import base64
import hashlib
import json
from pathlib import Path
import struct
import zlib

HERE = Path(__file__).resolve().parent
SOURCES = {
    'GameUI.AsUILogic.Task._ok3453': HERE / 'as3/GameUI/AsUILogic/Task/_ok3453.as',
    'GameUI.AsUILogic.UI_FightResult.UI_FightResult': HERE / 'as3/GameUI/AsUILogic/UI_FightResult/UI_FightResult.as',
}


def source_hashes():
    # Normalize checkout line endings, including Git for Windows CRLF.
    return {name: hashlib.sha256(path.read_text(encoding='utf-8').encode('utf-8')).hexdigest()
            for name, path in SOURCES.items()}
PATCH = HERE / 'task-client-fix.json'


def unpack_swf(client):
    if client[:3] == b'CWS':
        raw = b'FWS' + client[3:8] + zlib.decompress(client[8:])
    elif client[:3] == b'FWS':
        raw = client
    else:
        raise ValueError('Unsupported client SWF')
    if len(raw) != struct.unpack_from('<I', raw, 4)[0]:
        raise ValueError('Invalid SWF length')
    return raw


def apply_task_fix(client):
    patch = json.loads(PATCH.read_text())
    original = unpack_swf(client)
    if hashlib.sha256(original).hexdigest() != patch['original_sha256']:
        raise ValueError('Task patch rejected an unknown client build')
    if source_hashes() != patch['as3_sha256']:
        raise ValueError('Client dialog source changed; rebuild task-client-fix.json')
    parts = []
    for operation in patch['operations']:
        if isinstance(operation, str):
            parts.append(base64.b64decode(operation, validate=True))
        else:
            offset, size = operation
            if offset < 0 or size < 0 or offset + size > len(original):
                raise ValueError('Invalid task patch copy range')
            parts.append(original[offset:offset + size])
    patched = b''.join(parts)
    if hashlib.sha256(patched).hexdigest() != patch['patched_sha256']:
        raise ValueError('Task patch checksum failed')
    unpack_swf(patched)
    return b'CWS' + patched[3:8] + zlib.compress(patched[8:])


def make_patch(original, patched):
    """Build copy/literal operations; only changed client bytes are distributed."""
    original, patched = unpack_swf(original), unpack_swf(patched)
    block = 32
    index = {original[i:i + block]: i for i in range(0, len(original) - block + 1, block)}
    operations = []
    position = literal = 0
    while position + block <= len(patched):
        match = index.get(patched[position:position + block])
        if match is None:
            position += 1
            continue
        if position > literal:
            operations.append(base64.b64encode(patched[literal:position]).decode())
        size = block
        while (position + size + block <= len(patched)
               and original[match + size:match + size + block] == patched[position + size:position + size + block]):
            size += block
        operations.append([match, size])
        position += size
        literal = position
    if literal < len(patched):
        operations.append(base64.b64encode(patched[literal:]).decode())
    return {'original_sha256': hashlib.sha256(original).hexdigest(),
            'patched_sha256': hashlib.sha256(patched).hexdigest(),
            'as3_sha256': source_hashes(),
            'operations': operations}
