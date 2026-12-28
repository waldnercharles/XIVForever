import struct

HEADER = struct.Struct("<4sI128s9IHH7I")
SECTION = struct.Struct("<Q8I")
STORAGE = struct.Struct("<HHIIIII")
HAS_OFFSET_MAP = 0x1
HAS_ID_LIST = 0x4
NONE, BITPACKED, COMMON, PALLET, PALLET_ARRAY, BITPACKED_SIGNED = range(6)


def bits(data, start_bit, width):
    first = start_bit >> 3
    last = (start_bit + width + 7) >> 3
    value = int.from_bytes(data[first:last], "little") >> (start_bit & 7)
    return value & ((1 << width) - 1)


def signed(value, width):
    if value & (1 << (width - 1)):
        return value - (1 << width)
    return value


def text_at(table, at):
    return table[at:table.index(b"\0", at)].decode("utf-8")


def read(path, widths=None, strings=()):
    data = open(path, "rb").read()
    (magic, _, _, record_count, field_count, record_size, _, _, _, _, _, _, flags, id_index,
     _, _, _, storage_size, common_size, pallet_size, section_count) = HEADER.unpack_from(data, 0)
    assert magic == b"WDC5"
    assert not flags & HAS_OFFSET_MAP
    at = HEADER.size
    sections = [SECTION.unpack_from(data, at + i * SECTION.size) for i in range(section_count)]
    at += section_count * SECTION.size + field_count * 4
    storage = [STORAGE.unpack_from(data, at + i * STORAGE.size) for i in range(storage_size // STORAGE.size)]
    at += storage_size

    pallets, commons = [], []
    for offset_bits, size_bits, extra, kind, a, b, c in storage:
        if kind in (PALLET, PALLET_ARRAY):
            pallets.append(struct.unpack_from("<%dI" % (extra // 4), data, at))
            at += extra
        else:
            pallets.append(None)
    for offset_bits, size_bits, extra, kind, a, b, c in storage:
        if kind == COMMON:
            pairs = struct.unpack_from("<%dI" % (extra // 4), data, at)
            commons.append(dict(zip(pairs[0::2], pairs[1::2])))
            at += extra
        else:
            commons.append(None)

    table = b"".join(data[offset + count * record_size:offset + count * record_size + string_size]
                     for _, offset, count, string_size, *_ in sections)
    total = sum(section[2] for section in sections) * record_size
    rows = {}
    before = 0
    for tact, offset, count, string_size, _, id_size, relation_size, map_count, copy_count in sections:
        first = before
        before += count
        if tact != 0 or count == 0:
            continue
        records = offset
        after = offset + count * record_size + string_size
        ids = struct.unpack_from("<%dI" % (id_size // 4), data, after)
        after += id_size
        copies = struct.unpack_from("<%dI" % (copy_count * 2), data, after)
        after += copy_count * 8 + map_count * 6
        parents = {}
        if relation_size:
            entries = struct.unpack_from("<I", data, after)[0]
            pairs = struct.unpack_from("<%dI" % (entries * 2), data, after + 12)
            parents = {index: foreign for foreign, index in zip(pairs[0::2], pairs[1::2])}

        for r in range(count):
            start = records + r * record_size
            record = data[start:start + record_size]
            values = []
            for f, (offset_bits, size_bits, extra, kind, a, b, c) in enumerate(storage):
                if kind == NONE and f in strings:
                    ahead = bits(record, offset_bits, 32)
                    virtual = (first + r) * record_size + offset_bits // 8 + ahead
                    values.append(text_at(table, virtual - total) if ahead else "")
                elif kind == NONE:
                    width = (widths or {}).get(f, min(size_bits, 32))
                    n = size_bits // width
                    items = [bits(record, offset_bits + i * width, width) for i in range(n)]
                    values.append(items[0] if n == 1 else items)
                elif kind == BITPACKED:
                    values.append(bits(record, offset_bits, size_bits))
                elif kind == BITPACKED_SIGNED:
                    values.append(signed(bits(record, offset_bits, size_bits), size_bits))
                elif kind == PALLET:
                    values.append(pallets[f][bits(record, offset_bits, size_bits)])
                elif kind == PALLET_ARRAY:
                    index = bits(record, offset_bits, size_bits)
                    values.append(list(pallets[f][index * c:(index + 1) * c]))
                else:
                    values.append(None)
            row_id = ids[r] if flags & HAS_ID_LIST else values[id_index]
            for f, common in enumerate(commons):
                if common is not None:
                    values[f] = common.get(row_id, storage[f][4])
            rows[row_id] = dict(values=values, parent=parents.get(r))
        for new, old in zip(copies[0::2], copies[1::2]):
            if old in rows:
                rows[new] = rows[old]
    return rows
