import hashlib
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import zipfile
import zlib
from patch_client import records, VERSION, ROOT, reconstruct_client
from local_links import AMFLinks, FIELD_ROUTES, URLS, rewrite_links, rewrite_client_links
from task_client_fix import unpack_swf
from patch_wallet import patch_wallet, CLASS
from test_task_client_fix import tags


class LinksTest(unittest.TestCase):
    def test_service_routes(self):
        for url, expected in [('http://pay.haohaowan.com/billing/guide', '/topup'),
                              ('https://register.haohaowan.com/user/create?', '/register'),
                              ('http://forum.gameweb.co.id/', '/services/community'),
                              ('http://www.ninjakita.com/guide', '/services/help')]:
            self.assertEqual(rewrite_links(url), expected)
        namespace = 'http://www.adobe.com/2006/actionscript/flash/proxy'
        self.assertEqual(rewrite_links(namespace), namespace)

    def test_original_amf_tables_round_trip_and_localized_links(self):
        directory = ROOT / 'apache/source/BaseSource'
        original = zlib.decompress(b''.join((directory / f'{VERSION}baseSource_{i}').read_bytes() for i in range(7)))
        changed = []
        for name, payload in records(original):
            if not name.startswith('Binary_'):
                continue
            data = zlib.decompress(payload[2 + len(name.encode()):])
            if not URLS.search(data.decode('utf-8', errors='replace')):
                continue
            with patch('local_links.rewrite_links', side_effect=lambda text: text), patch.dict(FIELD_ROUTES, {}, clear=True):
                self.assertEqual(AMFLinks(data).rewrite(), data, name)
            result = AMFLinks(data).rewrite()
            self.assertEqual(AMFLinks(result).rewrite(), result)
            self.assertNotRegex(result, rb'https?://(?:register|pay|bbs)[.]')
            changed.append(name)
        self.assertEqual(len(changed), 6)

    def test_client_keeps_non_code_assets(self):
        client = reconstruct_client()
        before = tags(unpack_swf(client))
        after = tags(unpack_swf(rewrite_client_links(client)))
        self.assertEqual(len(before), len(after))
        self.assertTrue(all(a == b or (a[0] == b[0] == 82) for a, b in zip(before, after)))
        self.assertEqual(rewrite_client_links(rewrite_client_links(client)), rewrite_client_links(client))

    def test_wallet_lock_overlay_preserves_original_jar(self):
        source = ROOT / 'app/code/lib/service.jar'
        before = hashlib.sha256(source.read_bytes()).digest()
        with tempfile.TemporaryDirectory() as directory:
            patch_wallet(Path(directory))
            with zipfile.ZipFile(Path(directory) / 'local-wallet.jar') as archive:
                self.assertEqual(archive.namelist(), [CLASS])
                self.assertIn(b'SELECT purse FROM account WHERE account = ? FOR UPDATE', archive.read(CLASS))
        self.assertEqual(hashlib.sha256(source.read_bytes()).digest(), before)


if __name__ == '__main__':
    unittest.main()
