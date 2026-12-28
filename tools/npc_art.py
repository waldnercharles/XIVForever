import os
import struct
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from io import BytesIO

import numpy as np
from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path={}&format=png"
ICON = "ui/icon/{:03d}000/{:06d}_hr1.tex"

KINDS = [("main", 71200), ("side", 71220), ("feature", 71340)]
STATES = [("offer", 1), ("again", 2), ("next", 3), ("target", 4), ("report", 5)]
LOCKED = [("offer", 11), ("again", 12), ("next", 13), ("report", 15)]
QUEST_CELL = 128
QUEST_ATLAS = (1024, 512)
QUEST_SHARPEN = 1.0
FETCHES = 6
BLP_HEADER = 148
BLP_PALETTE = 1024
BLP_LEVELS = 16


def fetch(icon):
    path = ICON.format(icon // 1000, icon)
    request = urllib.request.Request(SOURCE.format(path), headers={"User-Agent": "Mozilla/5.0"})
    data = urllib.request.urlopen(request).read()
    return Image.open(BytesIO(data)).convert("RGBA")


def place(index, cell, width):
    per_row = width // cell
    return (index % per_row) * cell, (index // per_row) * cell


def premultiplied(image):
    pixels = np.asarray(image, np.float32).copy()
    pixels[..., :3] *= pixels[..., 3:] / 255
    return pixels


def shrink(pixels, size):
    planes = [Image.fromarray(pixels[..., k]).resize((size, size), Image.LANCZOS) for k in range(4)]
    return np.stack([np.asarray(plane) for plane in planes], axis=-1).clip(0, 255)


def soften(pixels):
    p = np.pad(pixels, ((1, 1), (1, 1), (0, 0)), mode="edge")
    return (p[:-2, 1:-1] + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:] + 4 * p[1:-1, 1:-1]) / 8


def sharpen(pixels, amount):
    out = pixels + amount * (pixels - soften(pixels))
    out[..., 3] = out[..., 3].clip(0, 255)
    out[..., :3] = np.minimum(out[..., :3].clip(0, 255), out[..., 3:])
    return out


def straight(pixels):
    alpha = pixels[..., 3:]
    filled = alpha > 1
    color = np.where(filled, pixels[..., :3] / np.maximum(alpha, 1) * 255, 0)
    while filled.any() and not filled.all():
        near = soften(np.concatenate([color * filled, filled.astype(np.float32)], axis=-1))
        fresh = ~filled & (near[..., 3:] > 0)
        color = np.where(fresh, near[..., :3] / np.maximum(near[..., 3:], 1e-6), color)
        filled |= fresh
    return np.concatenate([color, alpha], axis=-1).round().clip(0, 255).astype(np.uint8)


def write_blp(path, levels):
    height, width = levels[0].shape[:2]
    data = [level[..., [2, 1, 0, 3]].tobytes() for level in levels]
    offsets = []
    position = BLP_HEADER + BLP_PALETTE
    for level in data:
        offsets.append(position)
        position += len(level)

    spare = [0] * (BLP_LEVELS - len(data))
    header = struct.pack("<4sIBBBBII", b"BLP2", 1, 3, 8, 8, 1, width, height)
    header += struct.pack("<16I", *(offsets + spare))
    header += struct.pack("<16I", *([len(level) for level in data] + spare))
    with open(path, "wb") as out:
        out.write(header + bytes(BLP_PALETTE) + b"".join(data))


def bake_quests(media):
    names = []
    for kind, base in KINDS:
        for group, states in (("", STATES), ("Locked", LOCKED)):
            for state, offset in states:
                names.append((kind, state + group, base + offset))
    assert len(names) * QUEST_CELL * QUEST_CELL <= QUEST_ATLAS[0] * QUEST_ATLAS[1]
    with ThreadPoolExecutor(FETCHES) as pool:
        icons = [premultiplied(image) for image in pool.map(fetch, [icon for _, _, icon in names])]

    levels = []
    cell = QUEST_CELL
    while cell > 0:
        level = np.zeros((QUEST_ATLAS[1] * cell // QUEST_CELL, QUEST_ATLAS[0] * cell // QUEST_CELL, 4), np.uint8)
        for index, icon in enumerate(icons):
            x, y = place(index, cell, level.shape[1])
            art = shrink(icon, cell)
            if cell < QUEST_CELL:
                art = sharpen(art, QUEST_SHARPEN)
            level[y:y + cell, x:x + cell] = straight(art)
        levels.append(level)
        cell //= 2
    while max(levels[-1].shape[:2]) > 1:
        height, width = (max(1, side // 2) for side in levels[-1].shape[:2])
        levels.append(np.zeros((height, width, 4), np.uint8))
    write_blp(os.path.join(media, "Textures", "QuestMarks.blp"), levels)

    cells = []
    for index, (kind, state, _) in enumerate(names):
        x, y = place(index, QUEST_CELL, QUEST_ATLAS[0])
        solid = levels[0][y:y + QUEST_CELL, x:x + QUEST_CELL, 3] > 24
        rows, cols = np.flatnonzero(solid.any(1)), np.flatnonzero(solid.any(0))
        box = (rows[0], cols[0], cols[-1] + 1, rows[-1] + 1)
        cells.append((kind, state, x, y) + tuple(v / QUEST_CELL for v in box))
    return cells


def write_lua(path, quests):
    lines = ["local _, xiv = ...", "", "xiv.NPC_ART = {"]
    lines.append("    quest = { cell = %d, width = %d, height = %d, cells = {" % ((QUEST_CELL,) + QUEST_ATLAS))
    for kind, _ in KINDS:
        lines.append("        %s = {" % kind)
        for k, state, x, y, top, left, right, bottom in quests:
            if k == kind:
                lines.append("            %s = { %d, %d, %.3f, %.3f, %.3f, %.3f }," % (state, x, y, top, left, right, bottom))
        lines.append("        },")
    lines.append("    } },")
    lines += ["}", ""]
    with open(path, "w") as out:
        out.write("\n".join(lines))


if __name__ == "__main__":
    write_lua(sys.argv[2], bake_quests(sys.argv[1]))
