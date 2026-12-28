import os
import sys
import urllib.request
from collections import deque
from io import BytesIO

import numpy as np
from PIL import Image

ASSET = "https://v2.xivapi.com/api/asset?path=%s.tex&format=png"
FRAME = "ui/uld/Journal_Frame_hr1"
DETAIL = "ui/uld/Journal_Detail_hr1"
ICON_FRAME = "ui/uld/IconA_Frame_hr1"
JOURNAL = "ui/uld/Journal_hr1"
EXP = "ui/icon/065000/065001_hr1"
GIL = "ui/icon/065000/065002_hr1"
SACK = "ui/icon/026000/026001_hr1"
ATLAS = (1024, 512)
CORNERS = [
    ("topLeft", (20, 20), (8, 10, 322, 178), (0, 0)),
    ("bottomLeft", (20, 360), (8, 190, 386, 371), (0, 184)),
]
PARTS = [
    ("top", FRAME, (172, 173, 180, 201), (336, 0)),
    ("bottom", FRAME, (236, 228, 244, 272), (352, 0)),
    ("side", FRAME, (347, 148, 385, 156), (368, 0)),
    ("disc", DETAIL, (842, 250, 918, 326), (416, 0)),
    ("reward", DETAIL, (102, 5, 139, 42), (500, 0)),
    ("description", DETAIL, (150, 5, 187, 42), (544, 0)),
    ("underline", DETAIL, (506, 4, 630, 18), (592, 0)),
    ("exp", EXP, (0, 0, 72, 72), (736, 0)),
    ("gil", GIL, (0, 0, 72, 72), (816, 0)),
    ("panel", DETAIL, (3, 58, 749, 157), (0, 372)),
    ("line", DETAIL, (2, 50, 782, 54), (0, 480)),
    ("vine", FRAME, (408, 18, 478, 210), (400, 96)),
    ("crest", FRAME, (126, 100, 290, 156), (480, 96)),
    ("upgrade", DETAIL, (892, 3, 940, 54), (656, 96)),
    ("sack", SACK, (0, 0, 80, 80), (808, 96)),
    ("objectives", DETAIL, (6, 5, 43, 42), (940, 0)),
    ("chain", DETAIL, (54, 5, 91, 42), (980, 0)),
]
TINTED = [
    ("picked", JOURNAL, (0, 0, 72, 72), (1.24, 1.15, 0.9), (720, 96)),
]
MARKS = [
    ("cross", ICON_FRAME, (0, 0), (96, 96), (0, 60, 37, 96), (896, 0)),
]


def fetch(path, cache):
    if path not in cache:
        request = urllib.request.Request(ASSET % path, headers={"User-Agent": "Mozilla/5.0"})
        cache[path] = Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")
    return cache[path]


def component(image, seed, box):
    pixels = np.asarray(image)
    solid = pixels[:, :, 3] > 0
    seen = np.zeros_like(solid)
    queue = deque([seed])
    seen[seed[1], seed[0]] = True
    height, width = solid.shape
    while queue:
        x, y = queue.popleft()
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                nx, ny = x + dx, y + dy
                if 0 <= nx < width and 0 <= ny < height and solid[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    queue.append((nx, ny))
    out = pixels.copy()
    out[:, :, 3] = np.where(seen, pixels[:, :, 3], 0)
    ys, xs = np.where(seen)
    assert (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1) == box, (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
    return Image.fromarray(out).crop(box)


def tint(image, scale):
    pixels = np.asarray(image).astype(np.float32)
    pixels[:, :, :3] = np.clip(pixels[:, :, :3] * np.float32(scale), 0, 255)
    return Image.fromarray(np.rint(pixels).astype(np.uint8))


def mark(image, plain_at, marked_at, box):
    def cell(at):
        return np.asarray(image.crop((at[0] + box[0], at[1] + box[1], at[0] + box[2], at[1] + box[3]))).astype(int)

    plain, marked = cell(plain_at), cell(marked_at)
    height, width = plain.shape[:2]
    changed = np.zeros((height + 2, width + 2), bool)
    changed[1:-1, 1:-1] = np.abs(plain - marked).sum(axis=2) > 4
    grown = changed.copy()
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            grown[1:-1, 1:-1] |= changed[1 + dy:height + 1 + dy, 1 + dx:width + 1 + dx]
    outside = np.zeros_like(grown)
    outside[0, 0] = True
    queue = deque([(0, 0)])
    while queue:
        x, y = queue.popleft()
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < width + 2 and 0 <= ny < height + 2 and not grown[ny, nx] and not outside[ny, nx]:
                outside[ny, nx] = True
                queue.append((nx, ny))
    out = marked.copy()
    out[:, :, 3] = np.where(outside[1:-1, 1:-1], 0, marked[:, :, 3])
    return Image.fromarray(out.astype(np.uint8))


def bake(media):
    cache = {}
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    frame = fetch(FRAME, cache)
    for key, seed, box, at in CORNERS:
        part = component(frame, seed, box)
        atlas.alpha_composite(part, at)
        print("%s = { %d, %d, %d, %d }" % (key, at[0], at[0] + part.width, at[1], at[1] + part.height))
    for key, path, box, at in PARTS:
        part = fetch(path, cache).crop(box)
        atlas.alpha_composite(part, at)
        print("%s = { %d, %d, %d, %d }" % (key, at[0], at[0] + part.width, at[1], at[1] + part.height))
    for key, path, box, scale, at in TINTED:
        part = tint(fetch(path, cache).crop(box), scale)
        atlas.alpha_composite(part, at)
        print("%s = { %d, %d, %d, %d }" % (key, at[0], at[0] + part.width, at[1], at[1] + part.height))
    for key, path, plain_at, marked_at, box, at in MARKS:
        part = mark(fetch(path, cache), plain_at, marked_at, box)
        atlas.alpha_composite(part, at)
        print("%s = { %d, %d, %d, %d }" % (key, at[0], at[0] + part.width, at[1], at[1] + part.height))

    atlas.save(os.path.join(media, "Textures", "Journal.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
