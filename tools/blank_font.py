import struct
import sys

RANGES = [(0x0020, 0x007E), (0x00A0, 0x00FF), (0x0100, 0x024F), (0x0370, 0x03FF), (0x0400, 0x04FF), (0x2000, 0x206F)]
ADVANCE = 500


def checksum(data):
    data = data + b"\0" * (-len(data) % 4)
    return sum(struct.unpack(">%dI" % (len(data) // 4), data)) & 0xFFFFFFFF


def cmap(ranges):
    segments = []
    glyph = 1
    for first, last in ranges:
        segments.append((first, last, (glyph - first) & 0xFFFF))
        glyph += last - first + 1
    segments.append((0xFFFF, 0xFFFF, 1))
    count = len(segments)
    power = 1
    while power * 2 <= count:
        power *= 2
    search = 2 * power
    selector = power.bit_length() - 1
    body = struct.pack(">%dH" % count, *[s[1] for s in segments]) + b"\0\0"
    body += struct.pack(">%dH" % count, *[s[0] for s in segments])
    body += struct.pack(">%dH" % count, *[s[2] for s in segments])
    body += struct.pack(">%dH" % count, *([0] * count))
    sub = struct.pack(">HHHHHHH", 4, 14 + len(body), 0, count * 2, search, selector, count * 2 - search) + body
    return struct.pack(">HHHHI", 0, 1, 3, 1, 12) + sub, glyph


def name_table(family):
    names = {1: family, 2: "Regular", 3: family + " Regular", 4: family, 6: family.replace(" ", "")}
    records, strings = b"", b""
    for nid, text in sorted(names.items()):
        raw = text.encode("utf-16-be")
        records += struct.pack(">HHHHHH", 3, 1, 0x409, nid, len(raw), len(strings))
        strings += raw
    return struct.pack(">HHH", 0, len(names), 6 + len(records)) + records + strings


def build(path, family):
    cmap_data, glyphs = cmap(RANGES)
    tables = {
        b"OS/2": struct.pack(">HhHHHhhhhhhhhhhh10sIIII4sHHHhhhHHIIhhHHH",
            4, ADVANCE, 400, 5, 0, 650, 600, 0, 75, 650, 600, 0, 350, 50, 250, 0, b"\0" * 10, 0, 0, 0, 0,
            b"XIVF", 0x40, 0x20, 0xFFFF, 800, -200, 0, 800, 200, 1, 0, 500, 700, 0, 0x20, 0),
        b"cmap": cmap_data,
        b"glyf": b"\0\0\0\0",
        b"head": struct.pack(">HHIIIHHqqhhhhHHhhh", 1, 0, 0x00010000, 0, 0x5F0F3CF5, 0x000B, 1000, 0, 0,
            0, -200, ADVANCE, 800, 0, 8, 2, 0, 0),
        b"hhea": struct.pack(">HHhhhHhhhhhhhhhhhH", 1, 0, 800, -200, 0, ADVANCE, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0,
            glyphs),
        b"hmtx": struct.pack(">" + "Hh" * glyphs, *([ADVANCE, 0] * glyphs)),
        b"loca": struct.pack(">%dH" % (glyphs + 1), *([0] * (glyphs + 1))),
        b"maxp": struct.pack(">IHHHHHHHHHHHHHH", 0x00010000, glyphs, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0),
        b"name": name_table(family),
        b"post": struct.pack(">IIhhIIIII", 0x00030000, 0, -100, 50, 0, 0, 0, 0, 0),
    }
    tags = sorted(tables)
    count = len(tags)
    power = 1
    while power * 2 <= count:
        power *= 2
    header = struct.pack(">IHHHH", 0x00010000, count, power * 16, power.bit_length() - 1, count * 16 - power * 16)
    offset = 12 + 16 * count
    directory, body = b"", b""
    for tag in tags:
        data = tables[tag]
        directory += struct.pack(">4sIII", tag, checksum(data), offset, len(data))
        padded = data + b"\0" * (-len(data) % 4)
        body += padded
        offset += len(padded)
    font = bytearray(header + directory + body)
    adjust = (0xB1B0AFBA - checksum(bytes(font))) & 0xFFFFFFFF
    head_at = 12 + 16 * count + sum(len(tables[t]) + (-len(tables[t]) % 4) for t in tags[:tags.index(b"head")])
    font[head_at + 8:head_at + 12] = struct.pack(">I", adjust)
    open(path, "wb").write(bytes(font))
    print(path, len(font), "bytes,", glyphs, "glyphs")


build(sys.argv[1], "XIV Forever Blank")
