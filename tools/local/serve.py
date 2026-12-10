#!/usr/bin/env python3
"""Run the original Windows services and expose the local Ruffle player."""
import asyncio
import argparse
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
import html
import re
import secrets
from pathlib import Path
import signal
import subprocess
import threading
import zlib
from urllib.parse import parse_qs, unquote, urlsplit

REPO = Path('/repo') if Path('/repo').exists() else Path(__file__).resolve().parents[2]
STATE = Path('/runtime') if Path('/runtime').exists() else REPO / 'tools/local/state'
BIN = STATE / 'app/bin'
WINE = '/usr/lib/wine/wine64'
JAVA = r'Z:\opt\jre\bin\java.exe'
PROCESSES = {}
COMMANDS = {}
REGISTER_TOKEN = secrets.token_urlsafe(32)
PORTS = {'gamedb': 10800, 'pubdata01': 9001, 'pubdata02': 9002,
         'pubdata03': 9003, 'game01': 8001, 'gateway': 7001}


def spawn(name, command):
    target = STATE / 'logs' / f'{name}.log'
    if target.exists():
        target.replace(target.with_suffix('.previous.log'))
    log = open(target, 'wb', buffering=0)
    PROCESSES[name] = subprocess.Popen(command, cwd=BIN, stdin=subprocess.PIPE,
                                       stdout=log, stderr=subprocess.STDOUT)
    log.close()


def listening(port):
    # A probe connection is counted as a game server by these legacy services;
    # disconnecting it can trigger their automatic shutdown. Inspect listeners.
    for source in (Path('/proc/net/tcp'), Path('/proc/net/tcp6')):
        for line in source.read_text().splitlines()[1:]:
            fields = line.split()
            if fields[3] == '0A' and int(fields[1].split(':')[1], 16) == port:
                return True
    return False


def ready(name):
    if not listening(PORTS[name]):
        return False
    if name == 'gateway':
        log = STATE / 'logs/game01.log'
        return log.exists() and b'DmEnter connect success!!' in log.read_bytes()
    return True


async def wait_port(name, seconds=120):
    for _ in range(seconds * 2):
        if PROCESSES[name].poll() is not None:
            print(f'{name} exited; see /runtime/logs/{name}.log', flush=True)
            return False
        if listening(PORTS[name]):
            print(f'{name} ready on {PORTS[name]}', flush=True)
            return True
        await asyncio.sleep(0.5)
    print(f'{name} not ready after {seconds}s; see its log', flush=True)
    return False


async def start_backend():
    # Initialize Wine once, before starting concurrent Java processes.
    await asyncio.to_thread(subprocess.run, [WINE, 'wineboot', '-u'],
                            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=120)
    mains = [('gamedb', 'com.d2.serv.gamedb.Main'),
             ('pubdata01', 'com.d2.serv.pubdata.Domain.Main'),
             ('pubdata02', 'com.d2.serv.pubdata.Domain.Main'),
             ('pubdata03', 'com.d2.serv.pubdata.Domain.Main'),
             ('game01', 'com.d2.serv.game.Kernel.Kernel.Main')]
    for name, main in mains:
        control = STATE / 'control' / f'{name}.commands'
        control.parent.mkdir(exist_ok=True)
        control.write_bytes(b'')
        COMMANDS[name] = control
        spawn(name, [WINE, JAVA, '-Xms64m', '-Xmx768m', '-Dfile.encoding=UTF-8',
                     '-Djava.net.preferIPv4Stack=true', f'-Dcom.d2.props=/{name}.properties',
                     '-Dcom.d2.service.instance=game01', '-cp',
                     r'Z:\repo\tools\local\java;..\code\local-lib\*;config;..\code;..\code\lib\*',
                     'LocalLauncher', rf'Z:\runtime\control\{name}.commands', main])
        await wait_port(name)
    spawn('gateway', [WINE, 'DmEnter-local.exe', 'DmEnter-local01.ini'])
    await wait_port('gateway')


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(REPO / 'apache'), **kwargs)

    def do_GET(self):
        path = urlsplit(self.path).path
        if path == '/local-links.js':
            self.send_content((REPO / 'tools/local/local-links.js').read_bytes(), 'application/javascript')
            return
        if path == '/topup':
            query = parse_qs(urlsplit(self.path).query)
            username = next((query[key][0] for key in ('username', 'account', 'userName', 'loginName') if query.get(key)), '')
            self.topup_page(username=username)
            return
        if path == '/services' or path.startswith('/services/'):
            from local_services import PAGES, shell
            title, content = PAGES.get(path.rsplit('/', 1)[-1], PAGES['link'])
            self.send_content(shell(title, content).encode(), 'text/html; charset=utf-8')
            return
        if path == '/register':
            self.registration_page()
            return
        if path in ('/', '/index.html'):
            self.send_content((REPO / 'tools/local/player.html').read_bytes(), 'text/html; charset=utf-8')
            return
        if path == '/LittleNinjasClient.swf':
            self.send_content((STATE / 'client/latest-client.swf').read_bytes(), 'application/x-shockwave-flash')
            return
        if path == '/health':
            status = {name: {'pid': p.pid, 'exit_code': p.poll(),
                             'ready': p.poll() is None and ready(name)}
                      for name, p in PROCESSES.items()}
            self.send_content(json.dumps(status).encode(), 'application/json')
            return
        if path == '/sever':
            self.send_content(b'1 127.0.0.1 7001 local 0', 'text/plain')
            return
        if path.casefold() == '/bugreportaddressconfig':
            self.send_content(b'0|/bugreport-disabled', 'text/plain')
            return
        if path == '/favicon.ico':
            self.send_response(204)
            self.end_headers()
            return
        if path == '/sourceversion':
            version = (REPO / 'apache/sourceversion').read_text(encoding='utf-8-sig').strip()
            self.send_content(version.encode(), 'text/plain')
            return
        if path.startswith('/fight/'):
            root = (STATE / 'fight').resolve()
            target = (root / unquote(path).lstrip('/')).resolve()
            if target.is_relative_to(root) and target.is_file():
                self.send_content(target.read_bytes(), 'application/octet-stream')
            else:
                self.send_error(404)
            return
        if path.casefold().startswith('/source/basesource/'):
            target = STATE / 'client' / Path(unquote(path)).name.replace('BaseSource_', 'baseSource_')
            if target.is_file():
                self.send_content(target.read_bytes(), 'application/octet-stream')
                return
        scripts = {'/JS_Fight.js': 'fight.s33747.j',
                   '/JS_HomeNpcAction.js': 'homenpcaction.s14453.j'}
        if path in scripts:
            data = (REPO / 'apache/source/script' / scripts[path]).read_bytes()
            self.send_content(zlib.decompress(data), 'application/javascript; charset=utf-8')
            return
        if path.startswith('/ruffle/'):
            target = STATE / 'ruffle' / Path(unquote(path)).name
            if target.is_file():
                mime = 'application/wasm' if target.suffix == '.wasm' else 'application/javascript'
                self.send_content(target.read_bytes(), mime)
            else:
                self.send_error(404)
            return
        super().do_GET()

    def registration_page(self, message='', status=200):
        page = (REPO / 'tools/local/register.html').read_text()
        page = page.replace('{{MESSAGE}}', html.escape(message)).replace('{{TOKEN}}', REGISTER_TOKEN)
        self.send_content(page.encode(), 'text/html; charset=utf-8', status)

    def topup_page(self, message='', username='', status=200):
        from local_services import connect_db, topup_page
        accounts = []
        try:
            connection = connect_db()
            try:
                with connection.cursor() as cursor:
                    cursor.execute('SELECT account FROM account ORDER BY account LIMIT 500')
                    accounts = [row[0] for row in cursor.fetchall()]
            finally:
                connection.close()
        except Exception:
            message = message or 'Database belum siap. Tunggu layanan lokal siap sebelum top-up.'
        page = topup_page(REGISTER_TOKEN, message, username, accounts)
        self.send_content(page.encode(), 'text/html; charset=utf-8', status)

    def post_topup(self):
        from local_services import connect_db, credit_wallet, SCHEMA
        origin = self.headers.get('Origin')
        if origin and origin not in ('http://127.0.0.1:18100', 'http://localhost:18100'):
            self.send_error(403)
            return
        username = ''
        try:
            size = int(self.headers.get('Content-Length', '0'))
            if not 0 < size <= 4096 or self.headers.get_content_type() != 'application/x-www-form-urlencoded':
                raise ValueError('Form tidak valid.')
            fields = parse_qs(self.rfile.read(size).decode('utf-8'), max_num_fields=8)
            value = lambda key: fields.get(key, [''])[0]
            if not secrets.compare_digest(value('token').encode(), REGISTER_TOKEN.encode()):
                self.topup_page('Form kedaluwarsa. Muat ulang halaman lalu coba lagi.', status=403)
                return
            username = value('username')
            amount = int(value('amount'))
            request_id = value('request_id')
            connection = connect_db()
            try:
                with connection.cursor() as cursor:
                    cursor.execute(SCHEMA)
                account, added = credit_wallet(connection, username, amount, request_id)
            finally:
                connection.close()
        except (ValueError, UnicodeError) as error:
            self.topup_page(str(error) or 'Form tidak valid.', username, 400)
            return
        except Exception:
            self.topup_page('Database belum tersedia. Coba lagi dengan form yang sama; permintaan tidak digandakan.', username, 503)
            return
        message = (f'{amount:,} Gold ditambahkan ke dompet akun {account}. '
                   if added else f'Top-up ini sudah diproses untuk akun {account}; tidak ditambahkan dua kali. ')
        self.topup_page(message + 'Kembali ke game dan login ulang untuk mengambil Gold.', account)

    def do_POST(self):
        if urlsplit(self.path).path == '/topup':
            self.post_topup()
            return
        if urlsplit(self.path).path != '/register':
            self.send_error(404)
            return
        origin = self.headers.get('Origin')
        if origin and origin not in ('http://127.0.0.1:18100', 'http://localhost:18100'):
            self.send_error(403)
            return
        try:
            size = int(self.headers.get('Content-Length', '0'))
            if not 0 < size <= 4096 or self.headers.get_content_type() != 'application/x-www-form-urlencoded':
                raise ValueError()
            fields = parse_qs(self.rfile.read(size).decode('utf-8'), max_num_fields=8)
            value = lambda key: fields.get(key, [''])[0]
            if not secrets.compare_digest(value('token').encode(), REGISTER_TOKEN.encode()):
                self.registration_page('Form kedaluwarsa. Muat ulang halaman lalu coba lagi.', 403)
                return
            username, password = value('username'), value('password')
            if not re.fullmatch(r'[A-Za-z0-9_]{3,24}', username):
                raise ValueError('Username harus 3–24 huruf, angka, atau garis bawah.')
            if not re.fullmatch(r'[\x21-\x7e]{6,40}', password):
                raise ValueError('Password harus 6–40 karakter ASCII tanpa spasi.')
            if password != value('confirm'):
                raise ValueError('Konfirmasi password tidak sama.')
        except (ValueError, UnicodeError) as error:
            self.registration_page(str(error) or 'Form tidak valid.', 400)
            return
        import pymysql
        try:
            connection = pymysql.connect(host='db', user='pockie', password='pockie-local-only',
                                         database='webgamedb', charset='utf8', connect_timeout=5,
                                         read_timeout=5, write_timeout=5, autocommit=True)
            try:
                with connection.cursor() as cursor:
                    # Legacy login compares the stored password directly.
                    cursor.execute('INSERT INTO account (account,psw,adult) VALUES (%s,%s,1)',
                                   (username, password))
            finally:
                connection.close()
        except pymysql.err.IntegrityError:
            self.registration_page('Username sudah dipakai. Pilih username lain.', 409)
            return
        except pymysql.MySQLError:
            self.registration_page('Database belum siap. Tunggu sebentar lalu coba lagi.', 503)
            return
        self.registration_page('Akun berhasil dibuat. Kembali ke game dan login dengan akun baru.')

    def translate_path(self, path):
        # Original hosting was Windows: Flash requests mixed-case asset paths.
        current = REPO / 'apache'
        for part in unquote(urlsplit(path).path).split('/'):
            if not part or part in ('.', '..'):
                continue
            exact = current / part
            if exact.exists():
                current = exact
            elif current.is_dir():
                current = next((p for p in current.iterdir() if p.name.casefold() == part.casefold()), exact)
            else:
                current = exact
        return str(current)

    def send_content(self, content, mime, status=200):
        self.send_response(status)
        self.send_header('Content-Type', mime)
        self.send_header('Content-Length', str(len(content)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(content)


async def proxy(ws, path):
    # Fixed target: this is only a bridge to the game gateway, not an open proxy.
    if path != '/gateway':
        await ws.close(1008, 'Unknown local endpoint')
        return
    try:
        reader, writer = await asyncio.open_connection('127.0.0.1', 7001)
    except OSError:
        await ws.close(1011, 'Game gateway is not ready')
        return

    async def upstream():
        async for message in ws:
            if not isinstance(message, bytes):
                await ws.close(1003, 'Binary frames required')
                return
            writer.write(message)
            await writer.drain()

    async def downstream():
        while data := await reader.read(65536):
            await ws.send(data)

    tasks = [asyncio.create_task(upstream()), asyncio.create_task(downstream())]
    try:
        done, pending = await asyncio.wait(tasks, return_when=asyncio.FIRST_COMPLETED)
        for task in done:
            task.result()
    except (OSError, websockets.ConnectionClosed):
        pass
    finally:
        for task in tasks:
            task.cancel()
        await asyncio.gather(*tasks, return_exceptions=True)
        writer.close()
        try:
            await writer.wait_closed()
        except OSError:
            pass
        await ws.close()


async def main():
    import websockets
    globals()['websockets'] = websockets
    threading.Thread(target=ThreadingHTTPServer(('0.0.0.0', 18100), Handler).serve_forever,
                     daemon=True).start()
    stop = asyncio.Event()
    loop = asyncio.get_running_loop()
    for sig in (signal.SIGINT, signal.SIGTERM):
        loop.add_signal_handler(sig, stop.set)
    async with websockets.serve(proxy, '0.0.0.0', 18101, subprotocols=['binary'],
                               origins=['http://127.0.0.1:18100', 'http://localhost:18100']):
        backend = asyncio.create_task(start_backend())
        print('Local player: http://127.0.0.1:18100', flush=True)
        await stop.wait()
        print('Saving local game before shutdown...', flush=True)
        backend.cancel()
        await asyncio.gather(backend, return_exceptions=True)
        # Let the game flush its characters while gamedb and pubdata still run.
        for name in ('game01', 'pubdata01', 'pubdata02', 'pubdata03', 'gamedb'):
            process = PROCESSES.get(name)
            if process is None or process.poll() is not None:
                continue
            try:
                print(f'Closing {name}...', flush=True)
                with COMMANDS[name].open('ab') as command:
                    command.write(b'close\n')
                await asyncio.to_thread(process.wait, timeout=90 if name == 'game01' else 25)
            except (BrokenPipeError, subprocess.TimeoutExpired):
                print(f'{name} did not exit after its close command', flush=True)
                process.terminate()
        gateway = PROCESSES.get('gateway')
        if gateway is not None and gateway.poll() is None:
            gateway.terminate()


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--web-only', action='store_true')
    args = parser.parse_args()
    if args.web_only:
        ThreadingHTTPServer(('127.0.0.1', 18100), Handler).serve_forever()
    else:
        asyncio.run(main())
