"""Small deterministic retrieval checks; no repository-wide extraction."""
import contextlib
import io
import json
from pathlib import Path
import sqlite3
import tempfile
import unittest
from unittest.mock import patch
import catalog


class RetrievalTests(unittest.TestCase):
    def test_method_ignores_braces_in_comments_and_strings(self):
        source = '''class A {
function target():void { var text:String = "}"; /* } */
if (true) { work(); } // }
}
function other():void { next(); }
}'''
        start, end = catalog.method_span(source, 'target')
        self.assertIn('work()', source[start:end])
        self.assertNotIn('other', source[start:end])
        with self.assertRaises(ValueError):
            catalog.method_span(source, 'missing')

    def test_search_is_bounded_and_reports_dependencies(self):
        with tempfile.TemporaryDirectory() as directory:
            dbpath = Path(directory) / 'assets.sqlite'
            with sqlite3.connect(dbpath) as db:
                db.executescript('CREATE TABLE assets(path TEXT,git_blob TEXT,size INTEGER,extension TEXT); CREATE VIRTUAL TABLE search USING fts5(path,hints); CREATE TABLE dependencies(source TEXT,target TEXT,kind TEXT);')
                for i in range(4):
                    name = f'native/npc{i}.png'
                    db.execute('INSERT INTO assets VALUES(?,?,?,?)', (name, 'abc', 20, '.png'))
                    db.execute('INSERT INTO search VALUES(?,?)', (name, 'npc dialog'))
                    db.execute('INSERT INTO dependencies VALUES(?,?,?)', (name, 'source.swf', 'curated-source'))
            output = io.StringIO()
            with patch.object(catalog, 'DB', dbpath), contextlib.redirect_stdout(output):
                catalog.search('npc dialog', 2, 'native/')
            result = json.loads(output.getvalue())
            self.assertEqual((result['total'], result['returned']), (4, 2))
            self.assertEqual(result['results'][0]['known_dependencies'][0]['target'], 'source.swf')

    def test_working_content_hash_invalidates_after_edit(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / 'asset'
            source.write_bytes(b'one')
            first = catalog.digest(source)
            source.write_bytes(b'two')
            self.assertNotEqual(first, catalog.digest(source))


if __name__ == '__main__':
    unittest.main()
