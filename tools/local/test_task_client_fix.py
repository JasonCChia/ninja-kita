import struct
import unittest
from unittest.mock import patch
from pathlib import Path
import tempfile
import task_client_fix
from patch_client import reconstruct_client
from task_client_fix import apply_task_fix, unpack_swf


def tags(raw):
    position = 8 + (5 + 4 * (raw[8] >> 3) + 7) // 8 + 4
    result = []
    while position < len(raw):
        header = struct.unpack_from('<H', raw, position)[0]
        position += 2
        code, size = header >> 6, header & 63
        if size == 63:
            size = struct.unpack_from('<I', raw, position)[0]
            position += 4
        if position + size > len(raw):
            raise ValueError('SWF tag exceeds file bounds')
        result.append((code, raw[position:position + size]))
        position += size
        if code == 0:
            break
    if position != len(raw):
        raise ValueError('Invalid SWF tag boundary')
    return result


class TaskClientPatchTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.original = reconstruct_client()

    def test_preserves_non_code_assets_and_movie_header(self):
        original = unpack_swf(self.original)
        patched = unpack_swf(apply_task_fix(self.original))
        before, after = tags(original), tags(patched)
        self.assertEqual(len(before), len(after))
        changed = [(a[0], b[0]) for a, b in zip(before, after) if a != b]
        self.assertEqual(changed, [(82, 82)])  # Only the DoABC bytecode tag.
        first_tag = 8 + (5 + 4 * (original[8] >> 3) + 7) // 8 + 4
        self.assertEqual(original[8:first_tag], patched[8:first_tag])
        self.assertIn(b'localTaskPending', patched)
        self.assertIn(b'Menuju NPC misi.', patched)

    def test_rejects_different_client(self):
        raw = bytearray(unpack_swf(self.original))
        raw[-3] ^= 1
        with self.assertRaisesRegex(ValueError, 'unknown client'):
            apply_task_fix(bytes(raw))

    def test_rejects_changed_battle_source(self):
        name = 'GameUI.AsUILogic.UI_FightResult.UI_FightResult'
        with tempfile.TemporaryDirectory() as directory:
            modified = Path(directory) / 'UI_FightResult.as'
            modified.write_text('changed battle dialog source', encoding='utf-8')
            with patch.dict(task_client_fix.SOURCES, {name: modified}):
                with self.assertRaisesRegex(ValueError, 'source changed'):
                    apply_task_fix(self.original)

    def test_rejects_truncated_swf(self):
        with self.assertRaises(ValueError):
            unpack_swf(unpack_swf(self.original)[:-1])


if __name__ == '__main__':
    unittest.main()
