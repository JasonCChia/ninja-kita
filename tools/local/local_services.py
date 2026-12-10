"""Local service pages and direct credits to the game's existing platform wallet."""
import html
import re
import secrets
from urllib.parse import parse_qs

MAX_CREDIT = 1_000_000
MAX_PENDING = 1_000_000_000
SCHEMA = '''CREATE TABLE IF NOT EXISTS local_topups (
 request_id VARCHAR(64) PRIMARY KEY,
 account VARCHAR(50) NOT NULL,
 amount INT NOT NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8'''


def connect_db():
    import pymysql
    return pymysql.connect(host='db', user='pockie', password='pockie-local-only',
                           database='webgamedb', charset='utf8', autocommit=True,
                           connect_timeout=5, read_timeout=5, write_timeout=5)


def credit_wallet(connection, username, amount, request_id):
    if not re.fullmatch(r'[A-Za-z0-9_]{3,24}', username):
        raise ValueError('Isi username akun lokal yang akan menerima Gold.')
    if not 1 <= amount <= MAX_CREDIT:
        raise ValueError(f'Jumlah Gold harus 1–{MAX_CREDIT:,}.')
    if not re.fullmatch(r'[a-f0-9]{32}', request_id):
        raise ValueError('Muat ulang halaman top-up lalu coba lagi.')
    connection.begin()
    try:
        with connection.cursor() as cursor:
            cursor.execute('SELECT account,purse FROM account WHERE account=%s FOR UPDATE', (username,))
            row = cursor.fetchone()
            if row is None:
                raise ValueError('Akun lokal tidak ditemukan. Buat akun terlebih dahulu.')
            account, pending = row
            cursor.execute('SELECT account,amount FROM local_topups WHERE request_id=%s', (request_id,))
            previous = cursor.fetchone()
            if previous:
                if previous != (account, amount):
                    raise ValueError('Form ini sudah digunakan. Muat ulang untuk top-up baru.')
                connection.commit()
                return account, False
            if pending + amount > MAX_PENDING:
                raise ValueError('Dompet menunggu klaim terlalu besar. Login ulang untuk mengambil Gold dahulu.')
            cursor.execute('UPDATE account SET purse=purse+%s WHERE account=%s', (amount, account))
            cursor.execute('INSERT INTO local_topups (request_id,account,amount) VALUES (%s,%s,%s)',
                           (request_id, account, amount))
        connection.commit()
        return account, True
    except Exception:
        connection.rollback()
        raise


def shell(title, content):
    return f'''<!doctype html><html lang="id"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>{html.escape(title)} · Pockie Ninja Lokal</title>
<style>body{{background:#151923;color:#f3ead9;font:16px system-ui;max-width:760px;margin:35px auto;padding:20px;line-height:1.6}}
a{{color:#f2c77c}}nav{{display:flex;gap:20px;flex-wrap:wrap}}label{{display:block;margin:16px 0}}input,button{{font:inherit;padding:10px;box-sizing:border-box}}input{{display:block;width:100%}}button{{cursor:pointer}}.message{{padding:12px;background:#242c39}}form{{max-width:440px}}</style>
<nav><a href="/">Main game</a><a href="/register">Daftar</a><a href="/topup">Top-up Gold</a><a href="/services/help">Bantuan</a><a href="/services/home">Menu lokal</a></nav>
<h1>{html.escape(title)}</h1>{content}</html>'''


PAGES = {
    'home': ('Layanan lokal', '<p>Semua layanan di halaman ini berada di komputer lokal.</p><ul><li><a href="/topup">Tambah Gold langsung</a></li><li><a href="/register">Buat akun</a></li><li><a href="/services/account">Informasi akun</a></li><li><a href="/services/help">Panduan bermain</a></li><li><a href="/services/news">Catatan versi lokal</a></li><li><a href="/services/community">Komunitas lokal</a></li><li><a href="/services/support">Support lokal</a></li></ul>'),
    'help': ('Bantuan lokal', '<p>Tunggu “Server siap”, lalu login. Ikuti misi dari NPC, buka Ransel untuk memakai item, dan gunakan penunjuk misi untuk berpindah lokasi.</p><p>Untuk top-up, isi username dan jumlah Gold di menu lokal. Tidak ada pembayaran, OTP, atau persetujuan admin. Kembali ke game dan login ulang untuk memuat Gold.</p>'),
    'account': ('Akun lokal', '<p>Akun hanya berlaku di database lokal. Akun uji awal: <strong>localninja / localninja</strong>.</p><p><a href="/register">Daftar akun baru</a>. Layanan aktivasi, sertifikasi, dan pemulihan akun platform lama tidak dipakai.</p>'),
    'community': ('Komunitas lokal', '<p>Forum eksternal lama sudah digantikan halaman lokal ini. Gunakan chat di dalam game untuk percakapan antar pemain lokal.</p>'),
    'support': ('Support lokal', '<p>Gunakan panduan lokal dan catat masalah yang terjadi. Log layanan tersedia di folder tools/local/state/logs pada instalasi lokal.</p>'),
    'news': ('Catatan versi lokal', '<p>Game menggunakan Ruffle dan backend lokal. Pendaftaran akun dan top-up Gold tersedia dari menu lokal. Berita dan promosi platform lama tidak dimuat.</p>'),
    'social': ('Fitur sosial lokal', '<p>Berbagi dan undangan jaringan sosial lama diarahkan ke halaman lokal ini. Tidak ada login pihak ketiga.</p>'),
    'bookmark': ('Bookmark lokal', '<p>Simpan alamat http://127.0.0.1:18100 sebagai bookmark browser untuk membuka game.</p>'),
    'link': ('Tautan lokal', '<p>Tautan platform lama diarahkan ke layanan lokal. Pilih menu di atas untuk melanjutkan.</p>'),
}


def topup_page(token, message='', username='', accounts=()):
    options = ''.join(f'<option value="{html.escape(account, quote=True)}">' for account in accounts)
    content = f'''<p>Tambahkan Gold ke akun lokal langsung. Tanpa pembayaran, password, OTP, atau dialog konfirmasi.</p>
<p class="message" role="status">{html.escape(message or 'Isi akun dan jumlah, lalu klik Tambah Gold.')}</p>
<form method="post" action="/topup">
<input type="hidden" name="token" value="{html.escape(token, quote=True)}">
<input type="hidden" name="request_id" value="{secrets.token_hex(16)}">
<label>Username akun lokal<input name="username" list="accounts" value="{html.escape(username, quote=True)}" required autocomplete="username" maxlength="24"></label>
<datalist id="accounts">{options}</datalist>
<label>Jumlah Gold<input name="amount" type="number" min="1" max="{MAX_CREDIT}" value="10000" required></label>
<button type="submit">Tambah Gold</button>
</form><p>Setelah ditambahkan, kembali ke game dan login ulang. Gold memakai dompet bawaan game dan tidak menimpa saldo yang sudah dimiliki.</p>'''
    return shell('Top-up Gold lokal', content)
