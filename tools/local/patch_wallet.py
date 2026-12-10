"""Lock the legacy wallet row during its existing read/subtract transaction."""
import hashlib
from pathlib import Path
import struct
import zipfile

ROOT = Path(__file__).resolve().parents[2]
CLASS = 'com/d2/db/serv/gamedb/GameAccessor.class'
SHA256 = '45900252352df2df866dee56a708a5ccb116d56a64c940b5d179d567c32d09b7'


def patch_wallet(output):
    with zipfile.ZipFile(ROOT / 'app/code/lib/service.jar') as archive:
        original = archive.read(CLASS)
    if hashlib.sha256(original).hexdigest() != SHA256:
        raise ValueError('Unknown wallet accessor build')
    before = b'SELECT purse FROM account WHERE account = ?'
    after = before + b' FOR UPDATE'
    old = struct.pack('>H', len(before)) + before
    if original.count(old) != 1:
        raise ValueError('Wallet SQL constant is not unique')
    patched = original.replace(old, struct.pack('>H', len(after)) + after)
    output.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output / 'local-wallet.jar', 'w', zipfile.ZIP_DEFLATED) as archive:
        archive.writestr(CLASS, patched)
