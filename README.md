# pockie-ninja
Backup from Pockie Ninja's service

## Prototipe web native (Phaser + TypeScript)

Dari root repo, dengan Node.js 22+:

```sh
npm ci --prefix native
npm run dev --prefix native
```

Buka **http://127.0.0.1:18120**. Masuk Desa Api, bicara dengan Ketua Desa,
terima dan klaim quest pertama, lalu masuk Tambang Batu untuk pertarungan
Sunflower. Tombol pratinjau gerak menampilkan sprite asli karakter: diam,
lari, serang, dan terkena hit. Jatuh memakai transisi native; Sunflower
masih digambar secara prosedural.

Ini prototipe satu alur. Pertarungan adalah simulasi lokal deterministik;
rumus server Java belum dipindahkan. Progres memakai localStorage browser,
terpisah dari database legacy. Prototipe tidak membutuhkan Ruffle, Wine,
Docker, atau server game lama. Hentikan preview dengan Ctrl+C.

```sh
npm run build --prefix native
npm test --prefix native
npm run preview --prefix native
# Terminal lain, Chrome tersedia; CHROME_PATH dapat diatur:
npm run test:browser --prefix native
python3 -m unittest discover -s tools/porting -p 'test_*.py'
python3 tools/porting/verify_assets.py
```

Panduan agent: [flash-porting](skills/flash-porting/SKILL.md). Checkpoint
fitur ada di `porting/checkpoints/`; indeks SQLite dan hasil ekstraksi
adalah cache lokal yang diabaikan Git. Untuk pencarian terbatas:

```sh
python3 tools/porting/catalog.py index
python3 tools/porting/catalog.py search 'npc dialog' --limit 5
```

## Menjalankan lokal melalui Ruffle

Runtime Linux memakai Docker Compose, Wine, Java 8 Windows, MariaDB, dan Ruffle
0.8.0. Dari root proyek, dengan Python 3.9+ dan Docker Compose tersedia:

```sh
sh tools/local/local.sh start
```

Buka **http://127.0.0.1:18100**. Tunggu tulisan **Server siap** sebelum login.
Akun uji lokal: **localninja**, password **localninja**. Database pertama kali
dibuat dari struktur tabel backup, tanpa mengimpor akun atau karakter lama.
Unduhan dependensi awal diperiksa SHA-256; sesudah tersedia, player, SWF,
aset, dan koneksi game disajikan dari komputer lokal.

```sh
sh tools/local/local.sh status
sh tools/local/local.sh logs
sh tools/local/local.sh stop
```

Data karakter disimpan dalam volume Docker `pockie-local_database`. Runtime
dan log ada di `tools/local/state`; file asli tidak ditimpa. Perintah `stop`
meminta game menyimpan data sebelum backend dihentikan. Jangan menghapus volume
database jika ingin mempertahankan progres.

Konfigurasi lokal menjalankan satu game server, tiga pubdata, gamedb, dan
gateway 7001 di jaringan container. Browser memakai WebSocket 18101 untuk
menjangkau TCP gateway; hanya port HTTP 18100 dan WebSocket 18101 diterbitkan
ke loopback host. CAS dan layanan pembayaran lama tidak dibutuhkan untuk
login akun lokal.
Tombol **Daftar** pada client dan tautan **Daftar akun lokal** membuka
`http://127.0.0.1:18100/register`. Form ini membuat akun baru langsung dalam
database lokal; username 3–24 huruf/angka/garis bawah dan password 6–40
karakter ASCII tanpa spasi. Tidak memakai situs registrasi lama.
Setelah memperbarui repo, jalankan kembali `sh tools/local/local.sh start`
untuk membangun runtime dan overlay client terbaru, lalu muat ulang browser.
Menu **Top-up Gold** tersedia di header dan `http://127.0.0.1:18100/topup`.
Isi username akun lokal dan jumlah Gold, lalu klik **Tambah Gold**. Tidak ada
pembayaran, password, OTP, persetujuan admin, atau dialog konfirmasi. Akun
harus sudah ada; jumlah 1–1.000.000 Gold per pengiriman. Setelah top-up,
kembali ke game dan login ulang untuk mengambil Gold dari dompet akun bawaan
(`account.purse`). Kredit tidak langsung menimpa snapshot karakter yang
sedang online. Jika akun memiliki beberapa karakter, login memakai karakter
yang akan menerima Gold. Refresh formulir yang sudah terkirim tidak
menggandakan kredit; pengiriman baru tetap bisa menambah kredit lagi.

Menu **Gold / Website / Bantuan / Forum / Support / tautan platform lama**
diarahkan ke `/topup`, `/register`, atau `/services/...`. URL pada enam tabel
aset dan string bytecode dilokalkan, popup browser juga dipetakan ke layanan
lokal. Halaman komunitas/sosial lokal menggantikan link lama dan tidak
menyimulasikan forum atau pembayaran eksternal. Namespace internal Flash/XML
tetap dipertahankan.

Runtime menghasilkan `local-wallet.jar` terpisah di `state/app/code/local-lib`.
Overlay ini menambah penguncian baris pada query dompet selama transaksi
bawaan backend, agar pengambilan Gold dan top-up bersamaan tidak menimpa
kredit. Ledger `local_topups` disimpan dalam database lokal untuk audit dan
pencegahan pengiriman ulang. JAR asli tidak diubah. Perubahan layanan/top-up
ini sudah diperiksa offline (SQL transaksi dengan SQLite, integritas tabel
AMF/SWF, serta pemetaan popup), belum diuji ulang di server MariaDB/game.

URL rekaman pertarungan yang semula menunjuk ke port HTTP 80 diarahkan oleh
konfigurasi Ruffle ke server lokal 18100 dan disajikan dari runtime fight.

Salinan skrip backend diberi pustaka kompatibilitas Rhino milik Nashorn agar
`importPackage` dari Java 6 berjalan pada Java 8. Overlay paket aset juga
menambahkan opsi `Jumpfight=1` yang hilang dari konfigurasi client: opsi bawaan
ini melewati tayangan pertarungan pengantar setelah membuat karakter.
Seluruh 534 record aset lain dalam paket dasar dipertahankan byte demi byte.
Client yang disajikan direkonstruksi dari tujuh bagian sesuai manifest
`apache/dm.dm`, dengan SHA-256 diperiksa. SWF mandiri dalam backup berbeda
build sehingga tidak dipakai sebagai client runtime.

Pengujian browser dapat dijalankan dengan Chrome yang sudah terpasang:

```sh
npm ci --prefix tools/local
node tools/local/check-player.cjs --login
node tools/local/check-registration.cjs

# Pemeriksaan offline layanan lokal (tanpa menjalankan game/database):
python3 -m unittest discover -s tools/local -p 'test_local_*.py' -v
node tools/local/test-local-links.cjs
```

Screenshot dan log pengujian disimpan di `tools/local/state`.
Alur yang sudah diuji melalui Ruffle: login, membuat karakter, masuk desa,
dialog NPC, menyelesaikan quest pertama, membuka paket pemula, serta
pertarungan Sunflower sampai animasi dan layar hasil selesai. Fitur level
lanjut dan event belum diuji menyeluruh.
Restart normal juga telah diuji: snapshot tersimpan dan karakter dimuat
kembali dengan lokasi serta HP terakhirnya.

Perbaikan terbaru tombol **Terima misi / Klaim hadiah** ada pada dialog
`GameUI.AsUILogic.Task._ok3453`. Dialog mendengarkan klik mouse langsung
sebagai fallback event AsWing, dengan pengaman satu pengiriman per pembukaan
dialog. Pada layar lebar, pengujian menemukan klik di dalam tombol justru
mengenai skin `Frame_activeBG`. Handler capture sekarang mengenali satu
rangkaian tekan/klik di area tombol milik dialog yang sama, lalu meneruskannya
ke handler misi normal. Klik di jendela lain, kontrol tersembunyi/nonaktif,
dan pengiriman ganda tetap ditolak. Jika NPC tujuan belum dimuat, client
memakai navigasi NPC yang sudah ada. Validasi dan pemberian hadiah tetap
berada di backend.

Perbaikan telah diuji di Ruffle pada 1280×900 dan 1844×916, termasuk setelah
resize: klaim **Panel Misi** memberi 15 EXP dan 10 Gift Coupon sekali, lalu
**Terima misi** pada **Latihan Bertarung [I]** berhasil dengan satu request
meskipun diklik ganda. Pemeriksaan integritas SWF offline juga lulus.
Setelah `git pull` dan `sh tools/local/local.sh start`, muat ulang browser
untuk mengambil client terbaru.

Tombol **Tutup** pada hasil pertarungan (`UI_FightResult`) juga memakai
fallback klik skin background yang sama. Penutupan dibatasi satu kali per
pembukaan dialog, dan listener dibersihkan ketika dialog ditutup. Perubahan
hasil pertarungan ini baru diperiksa lewat kompilasi/dekompilasi dan tes
integritas offline; belum diuji dalam pertarungan setelah patch ini.

Source AS3 tersedia di `tools/local/as3`. Delta bytecode terverifikasi
`task-client-fix.json` otomatis diterapkan oleh persiapan client; pengguna
Windows tidak perlu memasang compiler Flash. Untuk membangun ulang delta
dengan Java dan JPEXS 26.6.0 (tanpa menjalankan server):

```sh
python3 tools/local/build_task_fix.py --ffdec /path/to/ffdec.jar
python3 -m unittest discover -s tools/local -p 'test_task_client_fix.py' -v
```

Konsol server memakai `LocalLauncher` agar perintah simpan/tutup tetap bekerja
melalui Wine. Bytecode Java 8 disertakan; untuk membangunnya kembali:

```sh
javac --release 8 -d tools/local/java tools/local/java/LocalLauncher.java
```

## Gateway lokal (Windows x64)

Varian `app/bin/DmEnter-local.exe` melewati validasi `.lic` dan mengikat listener
ke **127.0.0.1**. Jalankan `tools\local\start-gateway.cmd` dari Windows untuk
membuka gateway 7001, 7002, dan 7003. Masing-masing meneruskan koneksi ke game
server 127.0.0.1 pada port 8001, 8002, dan 8003. INI khusus lokal mengaktifkan
`canlogin=1` untuk ketiga gateway. Binary, INI, dan lisensi asli tetap tersedia.

Untuk membuat ulang binary, jalankan dari root repo dengan Python 3:

```sh
python tools/local/patch_dmenter.py
python -m unittest discover -s tools/local -p 'test_*.py' -v
```

Patcher hanya menerima SHA-256 binary yang telah dianalisis:
`89bc9cc69e03a6b6db0372fcfe929837f0af97f39957ffcc7ccb440fac75601b`.
Output yang dihasilkan:
`766da52cfd8ac099150b80be3db3fec611c1036159e0f3e8e5c3de26e39d569c`.
Untuk kembali ke gateway asli, tutup proses lokal lalu gunakan `proxy01.bat`
sampai `proxy03.bat` seperti sebelumnya.

### Hasil reverse engineering

Simbol dari `app/bin/DmEnter.map` cocok dengan executable PE32+ x64 ini:

| Lokasi VA | Temuan |
| --- | --- |
| `0x140009690` | `DmLic::IsCanStart(char*, int, int)`: membuat nama IP.port.lic, membaca lisensi, memeriksa masa berlaku, izin jaringan luar, port, MAC, dan volume |
| `0x14002ECE0` | `DmEnterServer::IsCanStart`: status 0 mencoba IP berikutnya, 1 gagal, 2 atau 3 diterima |
| `0x140036890` | Slot pertama vtable DmLic mengarah ke IsCanStart |
| `0x14000A130`, `0x14000A140`, `0x14000A150` | Getter PCU, jumlah role, dan nama target dari objek lisensi |
| `0x14001B347` | Penulisan sin_addr untuk bind, semula INADDR_ANY |

Patch mengalihkan slot vtable ke fungsi leaf baru di padding `.text`, RVA
`0x32240`. Fungsi itu mengisi PCU=6500, jumlah role=6500, target=`local`, lalu
mengembalikan status 2. Ukuran virtual `.text` diperluas dalam raw section yang
sudah ada dan checksum PE dihitung ulang. Fungsi lisensi asli dan metadata
unwind tetap utuh. Immediate alamat bind diubah menjadi 127.0.0.1.
Tidak perlu memasang atau memalsukan IP publik 202.93.17.53.

### Validasi gateway

Tiga pengujian lulus: struktur/artifact patch, penolakan binary tak dikenal,
dan eksekusi native instruksi stub x64 dengan jembatan ABI untuk memeriksa
status dan isi objek. Executable juga telah dijalankan melalui Wine bersama
DLL jaringan asli dan backend Java; koneksi WebSocket Ruffle berhasil menerima
handshake gateway, login akun lokal, dan respons pembuatan karakter.

Untuk penggunaan Windows di luar Docker, konfigurasi asli `app/bin/config`
masih memuat IP lama dan batch lama masih memakai `D:\app\bin` serta JDK 6.
Sesuaikan alamat dan path jika memakai batch tersebut. Runtime Docker di atas
menghasilkan konfigurasi terpisah yang sudah menunjuk ke layanan lokal.
Protokol dan kunci encode/decode tetap memakai nilai asli game.

Saat menguji di Windows, setelah backend siap, jalankan launcher lalu cek
`Get-NetTCPConnection -State Listen -LocalPort 7001,7002,7003` di PowerShell.
Listener harus beralamat 127.0.0.1. Periksa jendela/log gateway jika proses
langsung berhenti; koneksi ke backend 8001–8003 tetap harus berhasil.
