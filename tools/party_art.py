import os
import sys
import urllib.request
from io import BytesIO

import numpy as np
from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path={}&format=png"
FONT4 = "common/font/font4.tex"
FONT7 = "common/font/font7.tex"
JOB_ICON = "ui/icon/062000/{}_hr1.tex"

JOBS = [
    ("WARRIOR", "062121"), ("PALADIN", "062119"), ("HUNTER", "062105"), ("ROGUE", "062129"),
    ("PRIEST", "062124"), ("SHAMAN", "062140"), ("MAGE", "062125"), ("WARLOCK", "062127"),
    ("DRUID", "062106"), ("DEATHKNIGHT", "062132"), ("MONK", "062120"), ("DEMONHUNTER", "062130"),
    ("EVOKER", "062135"),
]
JOB_SIZE = 64
JOB_TOP = 288
JOBS_PER_ROW = 8

ATLAS = (512, 512)
BAND = 96
ROW_B = 48
PAD = 5
SS = 8
DIRS = [(1, 0), (-1, 0), (0, 1), (0, -1), (0.7071, 0.7071), (-0.7071, 0.7071), (0.7071, -0.7071), (-0.7071, -0.7071)]

NP_NAME = 13.7 * 1.29
F4 = 0.46 * 13.7 / NP_NAME
F7 = 0.49 * 13.7 / NP_NAME
SCALES = {"box": F4 * 1.13, "lv": F4 * 1.04, "digit": F7}
HALO = (1.055, 0.07)
EDGE = (0.502, 0.323)


def fetch(path):
    request = urllib.request.Request(SOURCE.format(path), headers={"User-Agent": "Mozilla/5.0"})
    data = urllib.request.urlopen(request).read()
    return Image.open(BytesIO(data)).convert("RGBA")


def red(path):
    return np.asarray(fetch(path).split()[0]).astype(np.uint8)


def runs(a, y0, y1, x0, x1, thr=40):
    sub = a[y0:y1, x0:x1]
    cols = (sub > thr).any(0)
    out = []
    x = 0
    while x < len(cols):
        if cols[x]:
            s = x
            while x < len(cols) and cols[x]:
                x += 1
            rows = np.nonzero((sub[:, s:x] > thr).any(1))[0]
            out.append((x0 + s, y0 + rows.min(), x0 + x, y0 + rows.max() + 1))
        x += 1
    return out


def cut(a, box):
    x0, y0, x1, y1 = box
    return a[y0 - 1:y1 + 1, x0 - 1:x1 + 1].astype(np.float32) / 255.0


def glyphs():
    f4 = red(FONT4)
    f7 = red(FONT7)
    out = []
    lv = runs(f4, 500, 540, 940, 1000)
    out.append(("lv", "lv", cut(f4, (min(r[0] for r in lv), min(r[1] for r in lv), max(r[2] for r in lv), max(r[3] for r in lv)))))
    row2 = runs(f4, 582, 619, 0, 1024)
    for box, n in zip(row2[6:14], range(1, 9)):
        out.append(("box%d" % n, "box", cut(f4, box)))
    for box, n in zip(runs(f7, 755, 800, 200, 485), range(10)):
        out.append(("d%d" % n, "digit", cut(f7, box)))
    return out


def ring(core, scale, radius, alpha):
    h, w = core.shape
    big = np.asarray(Image.fromarray(core).resize((w * SS, h * SS), Image.BILINEAR)).astype(np.float32)
    keep = np.ones_like(big)
    step = radius / scale * SS
    for dx, dy in DIRS:
        keep *= 1 - alpha * np.roll(np.roll(big, int(round(dy * step)), 0), int(round(dx * step)), 1)
    return (1 - keep).reshape(h, SS, w, SS).mean(axis=(1, 3))


def layer(a):
    a = np.clip(a * 255 + 0.5, 0, 255).astype(np.uint8)
    white = np.full_like(a, 255)
    return Image.fromarray(np.dstack([white, white, white, a]), "RGBA")


def bake(media):
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    cells = {}
    x_a, x_b = 0, 0
    for name, kind, core in glyphs():
        padded = np.pad(core, PAD)
        h, w = padded.shape
        if kind == "box":
            x, y = x_a, 0
            x_a += w
        else:
            x, y = x_b, ROW_B
            x_b += w
        assert x + w <= ATLAS[0] and y + h <= ROW_B * 2
        scale = SCALES[kind]
        atlas.alpha_composite(layer(padded), (x, y))
        atlas.alpha_composite(layer(ring(padded, scale, *EDGE)), (x, y + BAND))
        atlas.alpha_composite(layer(ring(padded, scale, *HALO)), (x, y + 2 * BAND))
        cells[name] = (x, y, w, h)
    for index, (cls, icon) in enumerate(JOBS):
        image = fetch(JOB_ICON.format(icon)).resize((JOB_SIZE, JOB_SIZE), Image.LANCZOS)
        x = (index % JOBS_PER_ROW) * JOB_SIZE
        y = JOB_TOP + (index // JOBS_PER_ROW) * JOB_SIZE
        atlas.alpha_composite(image, (x, y))
        cells[cls] = (x, y, JOB_SIZE, JOB_SIZE)
    atlas.save(os.path.join(media, "Textures", "PartyList.tga"), compression="tga_rle")
    print("partyList.CELLS = {")
    for name, (x, y, w, h) in cells.items():
        print("    %s = { %d, %d, %d, %d }," % (name, x, y, w, h))
    print("}")
    print("partyList.GLYPH_SCALE = { box = %.4f, lv = %.4f, digit = %.4f }" % (SCALES["box"], SCALES["lv"], SCALES["digit"]))


if __name__ == "__main__":
    bake(sys.argv[1])
