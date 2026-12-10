#!/usr/bin/env python3
"""Bounded Flash-porting retrieval: metadata index, targeted extraction, and snippets."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import sqlite3
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
STATE = ROOT / 'tools/porting/state'
DB = STATE / 'assets.sqlite'
VERSION = 'porting-catalog-1'


def report(value):
    print(json.dumps(value, ensure_ascii=False, indent=2))


def relative(path):
    return str(path.resolve().relative_to(ROOT))


def resolve(value):
    path = (ROOT / value).resolve()
    if not path.is_relative_to(ROOT):
        raise ValueError('Path must stay inside this repository')
    return path


def digest(path):
    sha = hashlib.sha256()
    with path.open('rb') as stream:
        for data in iter(lambda: stream.read(1024 * 1024), b''):
            sha.update(data)
    return sha.hexdigest()


def database():
    if not DB.exists():
        raise ValueError('Index missing: run python3 tools/porting/catalog.py index')
    db = sqlite3.connect(DB)
    db.row_factory = sqlite3.Row
    return db


def index():
    STATE.mkdir(parents=True, exist_ok=True)
    tracked = subprocess.check_output(['git', 'ls-files', '-s', '-z'], cwd=ROOT)
    paths = {}
    for record in tracked.split(b'\0'):
        if not record:
            continue
        metadata, path = record.split(b'\t', 1)
        mode, blob, stage = metadata.split()
        if stage == b'0':
            paths[path.decode()] = blob.decode()
    untracked = subprocess.check_output(['git', 'ls-files', '--others', '--exclude-standard', '-z'], cwd=ROOT)
    for value in untracked.split(b'\0'):
        if value:
            paths.setdefault(value.decode(), None)
    temporary = DB.with_suffix('.next.sqlite')
    temporary.unlink(missing_ok=True)
    with sqlite3.connect(temporary) as db:
        db.executescript('''CREATE TABLE assets(path TEXT PRIMARY KEY,git_blob TEXT,size INTEGER,extension TEXT);
            CREATE VIRTUAL TABLE search USING fts5(path,hints);
            CREATE TABLE dependencies(source TEXT,target TEXT,kind TEXT,PRIMARY KEY(source,target,kind));
            CREATE TABLE metadata(key TEXT PRIMARY KEY,value TEXT);''')
        rows, search_rows = [], []
        for path, blob in paths.items():
            file = ROOT / path
            if not file.is_file():
                continue
            rows.append((path, blob, file.stat().st_size, file.suffix.lower()))
            hints = []
            if 'npc' in path.lower(): hints += ['npc', 'dialog', 'portrait', 'talk']
            if 'task' in path.lower(): hints += ['quest', 'mission']
            if 'fight' in path.lower() or 'battle' in path.lower(): hints += ['combat', 'battle']
            search_rows.append((path, ' '.join(hints)))
        db.executemany('INSERT INTO assets VALUES(?,?,?,?)', rows)
        db.executemany('INSERT INTO search VALUES(?,?)', search_rows)
        # Dependency facts come from the curated asset manifest, never guesses.
        manifest = ROOT / 'porting/assets.json'
        if manifest.exists():
            for asset in json.loads(manifest.read_text())['assets']:
                for source in asset['sources']:
                    db.execute('INSERT OR IGNORE INTO dependencies VALUES(?,?,?)',
                               (asset['output'], source, 'curated-source'))
        db.execute('INSERT INTO metadata VALUES(?,?)', ('version', VERSION))
        db.execute('INSERT INTO metadata VALUES(?,?)', ('head', subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT).decode().strip()))
    temporary.replace(DB)
    report({'indexed': len(rows), 'database': relative(DB), 'git_blob': 'Git index object ID; inspect SHA-256 checks the working file separately.'})


def search(query, limit, under=""):
    terms = re.findall(r'[\w]+', query)
    if not terms:
        raise ValueError('Supply at least one search term')
    expression = ' AND '.join('"' + term + '"*' for term in terms)
    with database() as db:
        total = db.execute('SELECT COUNT(*) FROM search s JOIN assets a ON a.path=s.path WHERE search MATCH ? AND substr(a.path,1,length(?))=?', (expression,under,under)).fetchone()[0]
        rows = db.execute('''SELECT a.* FROM search s JOIN assets a ON a.path=s.path
                            WHERE search MATCH ? AND substr(a.path,1,length(?))=? ORDER BY rank,length(a.path) LIMIT ?''', (expression,under,under,limit)).fetchall()
        results = []
        for row in rows:
            item = dict(row)
            item['known_dependencies'] = [dict(value) for value in db.execute('SELECT target,kind FROM dependencies WHERE source=?', (row['path'],))]
            results.append(item)
    report({'query': query, 'total': total, 'returned': len(results), 'results': results})


def method_span(text, method):
    match = re.search(r'\bfunction\s+(?:(?:get|set)\s+)?' + re.escape(method) + r'\s*\(', text)
    if not match:
        raise ValueError(f'Method not found: {method}')
    start = text.rfind('\n', 0, match.start()) + 1
    opening = text.find('{', match.end())
    if opening < 0:
        raise ValueError('Method has no body')
    depth, quote, comment, index = 0, None, None, opening
    while index < len(text):
        char, pair = text[index], text[index:index + 2]
        if comment == 'line':
            if char == '\n': comment = None
        elif comment == 'block':
            if pair == '*/': comment = None; index += 1
        elif quote:
            if char == '\\': index += 1
            elif char == quote: quote = None
        elif pair == '//': comment = 'line'; index += 1
        elif pair == '/*': comment = 'block'; index += 1
        elif char in ('"', "'"): quote = char
        elif char == '{': depth += 1
        elif char == '}':
            depth -= 1
            if depth == 0: return start, index + 1
        index += 1
    raise ValueError('Unbalanced method body')


def snippet(source, method, limit):
    path = resolve(source)
    text = path.read_text(encoding='utf-8-sig')
    key = digest(path)
    output = STATE / 'snippets' / f'{key}-{VERSION}'
    output.mkdir(parents=True, exist_ok=True)
    start, end = method_span(text, method) if method else (0, len(text))
    excerpt = text[start:end]
    full = output / ((method or 'class') + '.as')
    cached = full.exists()
    if not cached:
        full.write_text(excerpt)
    dependencies = re.findall(r'^\s*import\s+([^;]+);', text, re.M)
    report({'source': relative(path), 'sha256': key, 'extractor': VERSION, 'method': method,
            'first_line': text.count('\n', 0, start) + 1, 'total_lines': len(excerpt.splitlines()),
            'full_output': relative(full), 'cache_hit': cached, 'known_imports': dependencies[:20],
            'snippet': '\n'.join(excerpt.splitlines()[:limit]), 'truncated': len(excerpt.splitlines()) > limit})


def extract(swf, class_name, kind, ffdec, symbol=None, frames=None):
    source, tool = resolve(swf), resolve(ffdec)
    if not tool.is_file():
        raise ValueError('JPEXS missing; supply --ffdec path/to/ffdec.jar. Do not decompile the whole repo.')
    source_hash = digest(source)
    key = hashlib.sha256((source_hash + digest(tool) + str(class_name) + kind + ('timeline-v2' + str(symbol) + str(frames) if kind == 'sprite' else '')).encode()).hexdigest()
    output = STATE / 'extractions' / key
    marker = output / 'complete.json'
    cached = marker.exists()
    version = (json.loads(marker.read_text())['tool_version'] if cached else
               subprocess.check_output(['java','-XX:-UsePerfData','-Djava.awt.headless=true','-Xmx384m','-XX:ActiveProcessorCount=2','-jar',str(tool),'-help'],cwd=STATE).decode(errors='replace'))
    if not cached:
        version = next(line for line in version.splitlines() if line.startswith('JPEXS Free Flash Decompiler'))
    if not cached:
        output.mkdir(parents=True, exist_ok=True)
        command = ['java','-XX:-UsePerfData','-Djava.awt.headless=true','-Xmx384m','-XX:ActiveProcessorCount=2','-jar',str(tool)]
        if kind == 'script':
            if not class_name: raise ValueError('--class is required for script extraction')
            command += ['-selectclass', class_name]
        if kind == 'sprite':
            if symbol is None or frames is None or not 1 <= frames <= 120:
                raise ValueError('Sprite extraction needs --symbol ID and --frames 1..120')
            command += ['-format','sprite:png','-selectid',str(symbol),'-select',str(symbol)+':1-'+str(frames),'-sublength','1']
        command += ['-export', kind, str(output), str(source)]
        with (output / 'tool.log').open('w') as log:
            result = subprocess.run(command, cwd=output, stdout=log, stderr=subprocess.STDOUT, timeout=120)
        if result.returncode:
            raise ValueError(f'Extraction failed: {relative(output / "tool.log")}')
        marker.write_text(json.dumps({'source':swf,'sha256':source_hash,'tool_version':version,'tool_sha256':digest(tool),'class':class_name,'kind':kind,'symbol':symbol,'frames':frames}))
    files = [relative(path) for path in output.rglob('*') if path.is_file() and path.suffix in ('.as','.png','.jpg')]
    report({'cache_hit': cached, 'source_sha256': source_hash, 'tool_version': version,
            'directory': relative(output), 'file_count': len(files), 'files': files[:8], 'full_log': relative(output / 'tool.log')})


def log_summary(path, limit):
    source = resolve(path)
    # Stream the file and retain only the final relevant lines, not megabytes of logs.
    from collections import deque
    errors, events, total = deque(maxlen=limit), deque(maxlen=limit), 0
    with source.open(errors='replace') as stream:
        for line in stream:
            total += 1
            if re.search(r'error|exception|failed|HTTP [45]', line, re.I): errors.append(line.rstrip()[:400])
            if re.search(r'LOCAL_TASK_|login success|TaskAccepted|TaskCompleted|FightResult', line): events.append(line.rstrip()[:400])
    report({'source': path, 'lines': total, 'error_tail': list(errors), 'event_tail': list(events), 'full_output': path})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest='command', required=True)
    commands.add_parser('index')
    query = commands.add_parser('search'); query.add_argument('query'); query.add_argument('--limit', type=int, default=8); query.add_argument('--under', default='')
    logic = commands.add_parser('logic'); logic.add_argument('source'); logic.add_argument('--method'); logic.add_argument('--limit', type=int, default=80)
    extraction = commands.add_parser('extract'); extraction.add_argument('swf'); extraction.add_argument('--class', dest='class_name'); extraction.add_argument('--kind', choices=['script','image','sprite'], default='script'); extraction.add_argument('--symbol',type=int); extraction.add_argument('--frames',type=int); extraction.add_argument('--ffdec', default='tools/local/vendor/ffdec/ffdec.jar')
    logs = commands.add_parser('logs'); logs.add_argument('path'); logs.add_argument('--limit', type=int, default=8)
    args = parser.parse_args()
    STATE.mkdir(parents=True, exist_ok=True)
    if args.command == 'index': index()
    elif args.command == 'search': search(args.query, min(30, max(1,args.limit)),args.under)
    elif args.command == 'logic': snippet(args.source, args.method, min(160,max(1,args.limit)))
    elif args.command == 'extract': extract(args.swf,args.class_name,args.kind,args.ffdec,args.symbol,args.frames)
    elif args.command == 'logs': log_summary(args.path,min(20,max(1,args.limit)))


if __name__ == '__main__':
    try: main()
    except (ValueError, OSError, subprocess.SubprocessError) as error:
        report({'error':str(error)});sys.exit(1)
