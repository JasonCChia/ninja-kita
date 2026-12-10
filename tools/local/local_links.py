"""Map legacy navigation to local services without changing AMF reference indices."""
import re
import struct
from urllib.parse import urlsplit

URLS = re.compile(r'https?://[^\s<>"\x27\\]+')
NAMESPACES = ('http://www.w3.org/', 'http://www.adobe.com/2006/',
              'http://adobe.com/AS3/', 'http://ns.adobe.com/', 'http://www.aswing.org/')


FIELD_ROUTES = {'RegistUrl': '/register', 'PayUrl': '/topup', 'PayHelpUrl': '/topup',
                'GameUrl': '/', 'HostUrl': '/services/home', 'TalkUrl': '/services/community',
                'HelpUrl': '/services/help', 'FAQUrl': '/services/help',
                'ActiveUrl': '/services/account', 'KeyFindUrl': '/services/account',
                'QQ_URL': '/services/support', 'FindFriendUrl': '/services/community'}


def local_url(url):
    if url.startswith(NAMESPACES):
        return url
    parsed = urlsplit(url)
    host, path = (parsed.hostname or '').lower(), parsed.path.lower()
    if host in ('127.0.0.1', 'localhost') and parsed.port == 18100:
        return url
    if host in ('127.0.0.1', 'localhost') and path.startswith('/fight/'):
        return parsed.path
    if any(word in host + path for word in ('billing', 'ecash', 'topup', 'deposit', 'charge')) or host.startswith('pay.'):
        return '/topup'
    if any(word in path for word in ('user/create', '/register', '/daftar')):
        return '/register'
    if any(word in path for word in ('secure-center', 'lupapass', 'password', 'certification')):
        return '/services/account'
    if any(word in host + path for word in ('faq', 'help', 'guide', 'getflashplayer', '/cs/')):
        return '/services/help'
    if any(word in host + path for word in ('forum', 'bbs.', 'friends')):
        return '/services/community'
    if any(word in path for word in ('news', 'notice', 'activity')):
        return '/services/news'
    if any(word in host for word in ('renren', 'qq.com', 'facebook')):
        return '/services/social'
    if host.startswith('s1.'):
        return '/'
    if path.endswith(('.jpg', '.png', '.gif')):
        return '/source/bitmap/npcbackphoto/n11001.s110.png'
    return '/services/home'


def rewrite_links(text):
    return URLS.sub(lambda match: local_url(match[0]), text)


def u29(value):
    if value < 128:
        return bytes([value])
    if value < 16384:
        return bytes([(value >> 7) | 128, value & 127])
    if value < 2097152:
        return bytes([(value >> 14) | 128, ((value >> 7) & 127) | 128, value & 127])
    return bytes([((value >> 22) & 127) | 128, ((value >> 15) & 127) | 128,
                  ((value >> 8) & 127) | 128, value & 255])


class AMFLinks:
    def __init__(self, data):
        self.data, self.position, self.strings, self.traits = data, 0, [], []
        self.changed = 0

    def take(self, size):
        data = self.data[self.position:self.position + size]
        if len(data) != size:
            raise ValueError('Truncated AMF3')
        self.position += size
        return data

    def integer(self):
        value = 0
        for index in range(4):
            byte = self.take(1)[0]
            value = (value << (8 if index == 3 else 7)) | (byte if index == 3 else byte & 127)
            if index == 3 or byte < 128:
                return value

    def string(self, override=None):
        header = self.integer()
        if not header & 1:
            return u29(header), self.strings[header >> 1]
        original = self.take(header >> 1).decode('utf-8')
        replacement = override if override is not None and original else rewrite_links(original)
        self.changed += replacement != original
        if original:
            self.strings.append(original)
        encoded = replacement.encode('utf-8')
        return u29(len(encoded) * 2 + 1) + encoded, original

    def value(self, field=None):
        kind = self.take(1)
        tag = kind[0]
        if tag in (0, 1, 2, 3):
            return kind
        if tag == 4:
            return kind + u29(self.integer())
        if tag == 5:
            return kind + self.take(8)
        if tag == 6:
            return kind + self.string(FIELD_ROUTES.get(field))[0]
        if tag in (7, 11, 12):
            header = self.integer()
            return kind + u29(header) + (self.take(header >> 1) if header & 1 else b'')
        if tag == 8:
            header = self.integer()
            return kind + u29(header) + (self.take(8) if header & 1 else b'')
        if tag == 9:
            header = self.integer()
            result = kind + u29(header)
            if not header & 1:
                return result
            while True:
                encoded, key = self.string()
                result += encoded
                if not key:
                    break
                result += self.value()
            for _ in range(header >> 1):
                result += self.value()
            return result
        if tag == 10:
            header = self.integer()
            result = kind + u29(header)
            if not header & 1:
                return result
            if not header & 2:
                count, dynamic, external = self.traits[header >> 2]
            else:
                count, dynamic, external = header >> 4, bool(header & 8), bool(header & 4)
                self.traits.append((count, dynamic, external))
                result += self.string()[0]
                for _ in range(count):
                    result += self.string()[0]
            if external:
                raise ValueError('Externalizable AMF3 is not a local link table')
            for _ in range(count):
                result += self.value()
            if dynamic:
                while True:
                    encoded, key = self.string()
                    result += encoded
                    if not key:
                        break
                    result += self.value(key)
            return result
        if tag in (13, 14, 15, 16, 17):
            header = self.integer()
            result = kind + u29(header)
            if not header & 1:
                return result
            result += self.take(1)  # Fixed vector / weak dictionary keys.
            count = header >> 1
            if tag in (13, 14, 15):
                return result + self.take(count * (8 if tag == 15 else 4))
            if tag == 16:
                result += self.string()[0]
            for _ in range(count * (2 if tag == 17 else 1)):
                result += self.value()
            return result
        raise ValueError(f'Unsupported AMF3 marker {tag}')

    def rewrite(self):
        result = self.value()
        if self.position != len(self.data):
            raise ValueError('Trailing AMF3 bytes')
        return result


def abc_uint(value):
    result = bytearray()
    while value >= 128:
        result.append((value & 127) | 128)
        value >>= 7
    result.append(value)
    return bytes(result)


def rewrite_abc(data):
    # DoABC header: flags + NUL-terminated name; pool indices remain unchanged.
    position = data.index(b'\0', 4) + 1 + 4

    def integer():
        nonlocal position
        value = shift = 0
        for _ in range(5):
            byte = data[position]
            position += 1
            value |= (byte & 127) << shift
            if byte < 128:
                return value
            shift += 7
        return value

    for _ in range(2):  # int / uint pools
        count = integer()
        for _ in range(max(0, count - 1)):
            integer()
    count = integer()  # double pool
    position += max(0, count - 1) * 8
    count = integer()
    result = bytearray(data[:position])
    for _ in range(max(0, count - 1)):
        length = integer()
        text = data[position:position + length].decode('utf-8')
        position += length
        encoded = rewrite_links(text).encode('utf-8')
        result.extend(abc_uint(len(encoded)))
        result.extend(encoded)
    result.extend(data[position:])
    return bytes(result)


def rewrite_client_links(client):
    import zlib
    from task_client_fix import unpack_swf
    raw = unpack_swf(client)
    position = 8 + (5 + 4 * (raw[8] >> 3) + 7) // 8 + 4
    result = bytearray(raw[:position])
    while position < len(raw):
        header = struct.unpack_from('<H', raw, position)[0]
        position += 2
        code, length = header >> 6, header & 63
        if length == 63:
            length = struct.unpack_from('<I', raw, position)[0]
            position += 4
        payload = raw[position:position + length]
        position += length
        if code == 82:
            payload = rewrite_abc(payload)
        if len(payload) < 63:
            result.extend(struct.pack('<H', (code << 6) | len(payload)))
        else:
            result.extend(struct.pack('<HI', (code << 6) | 63, len(payload)))
        result.extend(payload)
    struct.pack_into('<I', result, 4, len(result))
    return b'CWS' + bytes(result[3:8]) + zlib.compress(result[8:])
