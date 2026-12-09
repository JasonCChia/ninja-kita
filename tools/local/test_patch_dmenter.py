"""Check PE changes and execute the actual patched leaf function on Linux x86-64."""
import ctypes
import hashlib
import mmap
import platform
import struct
import unittest

from patch_dmenter import ROOT, SOURCE_SHA256, STUB_RVA, build, local_stub


class PatchTest(unittest.TestCase):
    def test_artifact(self):
        source = (ROOT / 'app/bin/DmEnter.exe').read_bytes()
        patched = build(source)
        self.assertEqual(hashlib.sha256(source).hexdigest(), SOURCE_SHA256)
        self.assertEqual(patched, (ROOT / 'app/bin/DmEnter-local.exe').read_bytes())
        self.assertEqual(len(source), len(patched))
        self.assertEqual(struct.unpack_from('<Q', patched, 0x35090)[0], 0x140000000 + STUB_RVA)
        self.assertEqual(patched[0x1a74e:0x1a752], bytes([127, 0, 0, 1]))
        # Original license code and its unwind metadata remain byte-for-byte intact.
        self.assertEqual(source[0x8a90:0x9560], patched[0x8a90:0x9560])
        self.assertEqual(source[0x3b600:0x3e39c], patched[0x3b600:0x3e39c])

    def test_reject_unknown_build(self):
        with self.assertRaises(ValueError):
            build(b'unknown executable')

    @unittest.skipUnless(platform.system() == 'Linux' and platform.machine() == 'x86_64',
                         'native ABI bridge requires Linux x86-64')
    def test_native_stub(self):
        patched = build((ROOT / 'app/bin/DmEnter.exe').read_bytes())
        offset = STUB_RVA - 0x1000 + 0x400
        stub = patched[offset:offset + len(local_stub())]
        # SysV RDI -> Windows RCX, then tail-call the stack-free leaf stub.
        code = bytes.fromhex('48 89 f9') + stub
        with mmap.mmap(-1, len(code), prot=mmap.PROT_READ | mmap.PROT_WRITE | mmap.PROT_EXEC) as page:
            page.write(code)
            address = ctypes.addressof(ctypes.c_char.from_buffer(page))
            call = ctypes.CFUNCTYPE(ctypes.c_int, ctypes.c_void_p)(address)
            obj = ctypes.create_string_buffer(b'\xa5' * 128, 128)
            self.assertEqual(call(ctypes.addressof(obj)), 2)
            self.assertEqual(struct.unpack_from('<II', obj.raw, 8), (6500, 6500))
            self.assertEqual(obj.raw[16:24], b'local\0\0\0')
            self.assertEqual(obj.raw[:8], b'\xa5' * 8)
            self.assertEqual(obj.raw[24:], b'\xa5' * 104)


if __name__ == '__main__':
    unittest.main()
