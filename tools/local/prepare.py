#!/usr/bin/env python3
"""Prepare isolated local configuration and a fresh database schema."""
from pathlib import Path
import re
import shutil
import tarfile
from patch_client import patch_client
from patch_wallet import patch_wallet

ROOT = Path(__file__).resolve().parents[2]
STATE = ROOT / 'tools/local/state'


def prepare():
    bins = STATE / 'app/bin'
    config = bins / 'config'
    config.mkdir(parents=True, exist_ok=True)
    (bins / 'log').mkdir(exist_ok=True)
    (STATE / 'logs').mkdir(exist_ok=True)
    for name in ['DmNetClient.dll', 'DmNetServer.dll', 'DmEnter-local.exe']:
        shutil.copy2(ROOT / 'app/bin' / name, bins / name)
    code = STATE / 'app/code'
    if code.is_symlink():
        code.unlink()
    code.mkdir(exist_ok=True)
    patch_wallet(code / 'local-lib')
    # Runtime resources may be updated by the game; preserve the source backup.
    if not (code / 'props').exists():
        temporary = code / 'props-copy'
        shutil.copytree(ROOT / 'app/code/props', temporary, dirs_exist_ok=True)
        temporary.rename(code / 'props')
    if not (code / 'lib').is_symlink():
        (code / 'lib').symlink_to('/repo/app/code/lib', target_is_directory=True)
    # Java 6 used Rhino. Java 8's Nashorn provides its Java-import compatibility
    # through this built-in library; inject it only into the writable copies.
    compat = b'load("nashorn:mozilla_compat.js");\n'
    for script in (code / 'props').rglob('*.js'):
        content = script.read_bytes()
        if not content.startswith(compat):
            script.write_bytes(compat + content.removeprefix(b'\xef\xbb\xbf'))
    for source in (ROOT / 'app/bin/config').glob('*'):
        if not source.is_file():
            continue
        raw = source.read_bytes()
        if source.suffix == '.properties':
            text = raw.decode('latin1').replace('192.168.17.53', '127.0.0.1')
            text = re.sub(r'(?m)^(\w+\.DBHOST\s*=).*', r'\g<1>db', text)
            text = text.replace('jdbc:mysql://127.0.0.1/', 'jdbc:mysql://db/')
            text = re.sub(r'(?m)^(\w+\.DBUSERNAME\s*=).*', r'\g<1>pockie', text)
            text = re.sub(r'(?m)^(\w+\.DBPASSWORD\s*=).*', r'\g<1>pockie-local-only', text)
            text = re.sub(r'(?m)^(\w+\.ENCODE\s*=).*', r'\g<1>0', text)
            text = re.sub(r'(?m)^(gameservercount\s*=).*', r'\g<1>1', text)
            text = re.sub(r'(?m)^(platformlogin\s*=).*', r'\g<1>0', text)
            if source.name.startswith('game0'):
                text = re.sub(r'(?m)^(interiorip\s*=).*', r'\g<1>', text)
            if source.name.startswith('pubdata0'):
                text = re.sub(r'(?m)^(pubdata\.alldomains=.*)$', r'\1,cardHome', text)
                enabled = '1' if source.name == 'pubdata03.properties' else '0'
                text = re.sub(r'(?m)^(pubdata\.domains=.*)$', lambda m: m[1] + ',' + enabled, text)
                text += '\ncardHome.dbtable=cardhome\ncardHome=com.d2.serv.pubdata.CardHome.CardHomeServer\n'
            raw = text.encode('latin1')
        (config / source.name).write_bytes(raw)
    (config / 'apache.ini').write_text('[path]\npath=Z:\\runtime\\fight\\\n')
    shutil.copy2(config / 'log4j.properties', config / 'gamedbConnLog.properties')
    for n in range(1, 4):
        shutil.copy2(ROOT / f'app/bin/DmEnter-local{n:02}.ini', bins)
    init = STATE / 'initdb'
    init.mkdir(exist_ok=True)
    dump = (ROOT / 'backupdb/2012-02-26 01-00-00_webgamedb.sql').read_bytes()
    # Copy only DDL; do not import historical accounts, passwords, or player data.
    tables = re.findall(rb'CREATE TABLE `[^`]+` \(.*?;', dump, re.S)
    assert len(tables) == 19
    sql = (b'CREATE DATABASE IF NOT EXISTS webgamedb;\nUSE webgamedb;\n'
           + b'\n'.join(tables)
           + b"\nINSERT INTO config VALUES ('roleserial','1');\n"
           + b"INSERT INTO account (account,psw,adult) VALUES ('localninja','localninja',1);\n"
           + b'CREATE DATABASE IF NOT EXISTS logdb;\n'
           + b"GRANT ALL ON logdb.* TO 'pockie'@'%';\n"
           + b'USE logdb;\nCREATE TABLE IF NOT EXISTS other '
             b'(_key VARCHAR(100) PRIMARY KEY, value VARCHAR(100));\n')
    (init / '01-schema.sql').write_bytes(sql)
    shutil.copy2(ROOT / 'tools/local/log-schema.sql', init / '02-log-schema.sql')
    ruffle = STATE / 'ruffle'
    ruffle.mkdir(exist_ok=True)
    with tarfile.open(ROOT / 'tools/local/vendor/ruffle-0.8.0.tgz') as archive:
        for member in archive.getmembers():
            if member.isfile() and member.name.startswith('package/'):
                target = ruffle / Path(member.name).name
                target.write_bytes(archive.extractfile(member).read())
    (STATE / 'fight').mkdir(exist_ok=True)
    patch_client(STATE / 'client')
    print(f'Prepared {STATE}')


if __name__ == '__main__':
    prepare()
