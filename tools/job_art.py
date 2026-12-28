import os
import sys
import urllib.request
from io import BytesIO

import numpy as np
from PIL import Image, ImageDraw

SOURCE = "https://v2.xivapi.com/api/asset?path={}&format=png"
JOB_ICON = "ui/icon/062000/{:06d}_hr1.tex"
FIRST_ICON = 62100
JOBS = 43
CELL = 64
PER_ROW = 8
ATLAS = (512, 512)
RING_FROM = 24
RING_INSET = 8
RING_RADIUS = 5
SS = 8
BACKS_FROM = (21, 24, 25)
TINT_FROM = 25
CHOCOBO_ICON = 62144
LIGHT_DEGREE = 2


def fetch(path):
    request = urllib.request.Request(SOURCE.format(path), headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(request) as response:
        return Image.open(BytesIO(response.read())).convert("RGBA")


def cell(index):
    return (index % PER_ROW) * CELL, (index // PER_ROW) * CELL


def ring(icon):
    size = CELL * SS
    inner = Image.new("L", (size, size), 0)
    box = (RING_INSET * SS, RING_INSET * SS, size - RING_INSET * SS - 1, size - RING_INSET * SS - 1)
    ImageDraw.Draw(inner).rounded_rectangle(box, RING_RADIUS * SS, fill=255)
    hole = np.asarray(inner.resize((CELL, CELL), Image.LANCZOS), dtype=np.float64) / 255
    a = np.asarray(icon, dtype=np.float64).copy()
    a[..., 3] *= 1 - hole
    return Image.fromarray(np.clip(a + 0.5, 0, 255).astype(np.uint8), "RGBA")


def dilate(mask, steps):
    for _ in range(steps):
        grown = mask.copy()
        grown[1:] |= mask[:-1]
        grown[:-1] |= mask[1:]
        grown[:, 1:] |= mask[:, :-1]
        grown[:, :-1] |= mask[:, 1:]
        mask = grown
    return mask


def background(icon):
    a = np.asarray(icon, dtype=np.float64)
    rgb = a[..., :3]
    lum = rgb.mean(2)
    glyph = dilate((lum > 70) & (rgb[..., 0] > rgb[..., 2] + 25), 3)

    yy, xx = np.indices(lum.shape)
    inside = np.minimum(np.minimum(xx, yy), np.minimum(CELL - 1 - xx, CELL - 1 - yy)) >= RING_INSET + 1
    good = inside & ~glyph

    rows = np.arange(CELL)
    known = good.any(1)
    out = np.empty_like(rgb)
    for ch in range(3):
        medians = np.array([np.median(rgb[y, good[y], ch]) for y in rows[known]])
        fit = np.polyfit(rows[known], medians, LIGHT_DEGREE, w=np.sqrt(good[known].sum(1)))
        out[..., ch] = np.polyval(fit, rows)[:, None]
    return out


def tile(rgb):
    alpha = np.full(rgb.shape[:2] + (1,), 255.0)
    return Image.fromarray(np.clip(np.concatenate([rgb, alpha], 2) + 0.5, 0, 255).astype(np.uint8), "RGBA")


def tint(rgb, peak):
    lum = rgb.mean(2)
    lum = lum / lum.max() * peak
    return np.stack([lum, lum, lum], 2)


def bake(media):
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    icons = {}
    for job in range(1, JOBS + 1):
        icons[job] = fetch(JOB_ICON.format(FIRST_ICON + job)).resize((CELL, CELL), Image.LANCZOS)
        atlas.alpha_composite(icons[job], cell(job - 1))
    atlas.alpha_composite(ring(icons[RING_FROM]), cell(JOBS))
    backs = [background(icons[job]) for job in BACKS_FROM]
    for i, back in enumerate(backs):
        atlas.alpha_composite(tile(back), cell(JOBS + 1 + i))
    peak = max(back.max() for back in backs)
    atlas.alpha_composite(tile(tint(background(icons[TINT_FROM]), peak)), cell(JOBS + 1 + len(BACKS_FROM)))
    chocobo = fetch(JOB_ICON.format(CHOCOBO_ICON)).resize((CELL, CELL), Image.LANCZOS)
    atlas.alpha_composite(chocobo, cell(JOBS + 2 + len(BACKS_FROM)))
    atlas.save(os.path.join(media, "Textures", "Jobs.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
