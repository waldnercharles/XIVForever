import math
import os
import sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

from window_art import ULD, crop, fetch, icon

SHEET = (512, 512)
PARTS = [
    ("ToggleButton", (0, 0, 50, 64), (0, 0)),
    ("ToggleButton", (50, 0, 50, 64), (52, 0)),
    ("ToggleButton", (0, 64, 50, 64), (104, 0)),
    ("ToggleButton", (50, 64, 50, 64), (156, 0)),
    ("ToggleButton", (324, 80, 20, 64), (208, 0)),
    ("ToggleButton", (300, 80, 20, 64), (230, 0)),
    ("ToggleButton", (248, 80, 48, 52), (252, 0)),
    ("ButtonB", (0, 0, 160, 72), (304, 0)),
    ("RecipeNoteBook", (104, 0, 16, 72), (466, 0)),
    ("ToggleButton", (160, 152, 40, 40), (0, 74)),
    ("ToggleButton", (200, 152, 40, 40), (42, 74)),
    ("ToggleButton", (80, 192, 40, 40), (84, 74)),
    ("ToggleButton", (120, 192, 40, 40), (126, 74)),
    ("ToggleButton", (320, 192, 40, 40), (168, 74)),
    ("ToggleButton", (360, 192, 40, 40), (210, 74)),
    ("RecipeNoteBook", (84, 224, 36, 36), (252, 74)),
    ("RecipeNoteBook", (48, 224, 36, 36), (290, 74)),
    ("ListItemA", (0, 0, 128, 44), (328, 74)),
    ("Synthesis", (0, 64, 128, 32), (232, 120)),
    ("Synthesis", (0, 96, 128, 24), (232, 154)),
    ("Synthesis", (0, 120, 128, 24), (232, 180)),
    ("Synthesis", (0, 144, 128, 24), (362, 120)),
    ("Synthesis2", (0, 64, 20, 24), (362, 148)),
    ("Synthesis2", (20, 64, 20, 24), (384, 148)),
    ("Synthesis2", (40, 64, 40, 40), (406, 148)),
]
CHEVRON = (("RecipeNoteBook", (6, 222, 18, 28)), (486, 0), 200, 0.7)
ACTIONS = ((1551, 0), (1552, 82), (1952, 164), (1954, 246))
ACTIONS_Y = 208
GLYPHS = (0, 120)
GLYPH_PITCH = 58
SCALE, CELL = 16, 56
ROOM = (28, 24, 41, 40)
STEEL, LIGHT, SHADE, EDGE = (177, 187, 192), (255, 255, 255), (104, 112, 109), (20, 23, 24)

COG = [(57, 14), (64, 8), (73, 3.5), (77, 9.5), (91, 10.5), (97, 3), (102, 1), (110, 10), (100.5, 18), (98.5, 34), (107, 36), (101, 48.5),
       (91, 48.5), (79, 64), (85, 72), (73, 83), (67, 77), (50, 86), (49, 97.5), (33, 102.5), (32.5, 92), (19, 91), (11, 99), (2, 88), (11, 82),
       (17, 61), (6, 59), (16, 46.5), (27, 48), (36, 38), (28, 34), (37, 25), (44, 21.5), (47, 28)]
COG_HUB = [(36, 60), (40, 49), (51, 38), (64, 31), (71, 33), (71.5, 42), (64, 54), (52, 63.5), (41, 66.5)]
COG_EDGES = (7, 9, 11, 14, 15, 18, 19, 22)
COG_SIZE, COG_DEPTH = 0.335, (16, 22)

SLAB = [(-8.6, -19), (-5.2, -22.6), (8.6, -22.6), (10.4, -19.8), (9.4, -3.5), (10.4, 1), (10.4, 18.6), (6.4, 22.2), (-8.2, 22.2), (-10.2, 19),
        (-10.2, 3.6), (-8.2, 0.4), (-10.2, -3)]
SLAB_TURN, SLAB_AT, SLAB_SIZE = -19, (28, 23.2), 0.88
RUNE_LOW = [(72, 57), (119, 57), (115, 73), (112, 86), (118, 99), (127, 113), (122, 126), (110, 97), (98, 99), (87, 107)]
RUNE_EYE = [(85, 66), (99, 74), (105, 86), (94, 95)]
RUNE_TOP = [(52, 2), (79, 2), (77, 11), (70, 20), (72, 27), (84, 32), (95, 22), (109, 41), (72, 43), (65, 32), (58, 15)]

DROP_CUT = [(23.2, 30.5), (24.2, 34), (28, 35.6), (31.8, 34), (32.8, 30.5), (30.6, 32.3), (28, 32.9), (25.4, 32.3)]
RING = (28, 23.5, 20.8, 17.3)
DROP = (28, 7.8, 37.8, 7.6)

PELT = [(0, 5.4), (1.6, 4.6), (4.0, 1.6), (5.6, 6.2), (5.4, 9.4), (6.6, 11.6), (10, 10.9), (13.6, 8.8), (17.2, 7.2), (21.4, 7.4), (22.8, 10.4),
        (20.8, 13.6), (17.2, 14.0), (14.2, 16.0), (12.4, 18.6), (13.9, 20.2), (11.7, 21.9), (12.7, 24.4), (10.4, 25.9), (10.2, 28.6), (13.2, 29.4),
        (17.2, 31.0), (20.6, 34.0), (20.4, 37.6), (17.4, 39.6), (13.8, 38.6), (10.6, 37.2), (7.6, 39.2), (5.6, 37.6), (3.2, 39.0), (2.5, 42.2), (0, 46)]
CLAWS = [[(20.4, 33.4), (23.6, 34.6), (24.6, 37.4)], [(20.2, 36.4), (22.6, 38.4), (22.8, 41.0)], [(17.8, 38.6), (19.2, 41.0), (18.6, 43.2)]]
PELT_FOLD = [(28, 12.5), (28, 36.5)]


def raster(draw):
    image = Image.new("L", (CELL * SCALE, CELL * SCALE), 0)
    draw(ImageDraw.Draw(image))
    return np.asarray(image) > 127


def poly(points):
    return raster(lambda d: d.polygon([(x * SCALE, y * SCALE) for x, y in points], fill=255))


def disc(x, y, r):
    return raster(lambda d: d.ellipse(((x - r) * SCALE, (y - r) * SCALE, (x + r) * SCALE, (y + r) * SCALE), fill=255))


def smooth(points, closed=True, steps=24):
    out, count = [], len(points)
    for index in range(count if closed else count - 1):
        near = [(index + step) % count if closed else min(max(index + step, 0), count - 1) for step in (-1, 0, 1, 2)]
        a, b, c, d = (np.array(points[at], np.float64) for at in near)
        for t in np.arange(steps) / steps:
            out.append(tuple((2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3) / 2))
    return out if closed else out + [points[-1]]


def stroke(points, start, end):
    def draw(d):
        for index, ((ax, ay), (bx, by)) in enumerate(zip(points, points[1:])):
            steps = max(2, int(math.hypot(bx - ax, by - ay) * 6))
            for step in range(steps + 1):
                r = (start + (end - start) * (index + step / steps) / (len(points) - 1)) / 2
                x, y = ax + (bx - ax) * step / steps, ay + (by - ay) * step / steps
                d.ellipse(((x - r) * SCALE, (y - r) * SCALE, (x + r) * SCALE, (y + r) * SCALE), fill=255)
    return raster(draw)


def turned(points, degrees, x, y, size):
    c, s = math.cos(math.radians(degrees)), math.sin(math.radians(degrees))
    return [(x + (px * c - py * s) * size, y + (px * s + py * c) * size) for px, py in points]


def grown(mask, by):
    return ndimage.distance_transform_edt(~mask) <= by * SCALE


def shaded(mask):
    solid = mask.astype(float)
    down, across = np.gradient(ndimage.gaussian_filter(solid, 0.62 * SCALE))
    lit = np.clip((down * 0.95 + across * 0.32) * 1.05 * SCALE * 2.3, -1, 1)
    lit = np.where(lit > 0, np.minimum(1, lit * 1.5), lit)
    steel, light, shade = (np.array(color, np.float64) for color in (STEEL, LIGHT, SHADE))
    color = steel + (light - steel) * np.where(lit > 0, lit, 0)[..., None] ** 1.15 + (shade - steel) * np.where(lit < 0, -lit, 0)[..., None] ** 1.3

    edge = np.clip(1.95 - ndimage.distance_transform_edt(~mask) / SCALE, 0, 1) * 0.86
    drop, fall = np.zeros_like(solid), int(5.5 * SCALE)
    drop[fall:] = solid[:-fall]
    shadow = ndimage.gaussian_filter(drop, 3.4 * SCALE) * 0.62
    back = 1 - (1 - edge) * (1 - shadow)
    dark = np.array(EDGE, np.float64) * (edge / np.maximum(back, 1e-6))[..., None]

    alpha = np.where(mask, 1.0, back)
    whole = np.dstack([np.where(mask[..., None], color, dark) * alpha[..., None], alpha])
    small = whole.reshape(CELL, SCALE, CELL, SCALE, 4).mean((1, 3))
    out = np.dstack([small[..., :3] / np.maximum(small[..., 3:], 1e-6), small[..., 3] * 255])
    return Image.fromarray(np.clip(out, 0, 255).round().astype(np.uint8))


def cog():
    x, y = 28 - 64 * COG_SIZE, 24 - 64 * COG_SIZE
    deep, low = COG_DEPTH

    def at(points):
        return [(px * COG_SIZE + x, py * COG_SIZE + y) for px, py in points]

    face = poly(at(COG))
    side = face.copy()
    for step in range(1, 41):
        side |= poly(at([(px + deep * step / 40, py + low * step / 40) for px, py in COG]))
    for index in COG_EDGES:
        px, py = COG[index]
        side &= ~stroke(at([(px, py), (px + deep * 1.1, py + low * 1.1)]), 1.0, 1.0)
    return (side & ~grown(face, 1.05)) | (face & ~poly(smooth(at(COG_HUB))))


def rune():
    k, (cx, cy) = SLAB_SIZE, SLAB_AT

    def put(points, around, x, y, size):
        mx, my = (sum(point[axis] for point in around) / len(around) for axis in (0, 1))
        return poly([((px - mx) * size * k + cx + (x - 28) * k, (py - my) * size * k + cy + (y - 23.5) * k) for px, py in points])

    slab = poly(turned(SLAB, SLAB_TURN, cx, cy, k))
    low = put(RUNE_LOW, RUNE_LOW, 31.4, 31, 0.288)
    return (slab & ~put(RUNE_TOP, RUNE_TOP, 24.6, 13.2, 0.276) & ~low) | put(RUNE_EYE, RUNE_LOW, 31.4, 31, 0.288)


def seal():
    x, y, outer, inner = RING
    cx, top, low, r = DROP
    cy = low - r
    half = [(cx + r * side, top + (cy - top) * down) for side, down in ((0.34, 0.36), (0.82, 0.74))]
    half += [(cx + r, cy + r * 0.1), (cx + r * 0.72, cy + r * 0.72)]
    outline = [(cx, top)] + half + [(cx, low)] + [(2 * cx - px, py) for px, py in reversed(half)] + [(cx, top)]
    return (disc(x, y, outer) & ~disc(x, y, inner)) | (poly(smooth(outline, False)) & ~poly(smooth(DROP_CUT)))


def pelt():
    hide = poly([(28 + x, y) for x, y in PELT] + [(28 - x, y) for x, y in reversed(PELT)])
    for claw in CLAWS:
        for side in (1, -1):
            nail = stroke([(28 + x * side, y) for x, y in claw], 2.2, 0.7)
            hide = (hide & ~grown(nail, 0.7)) | nail
    return hide & ~stroke(PELT_FOLD, 1.5, 0.5)


def fitted(mask):
    x, y, width, height = ROOM
    down, across = np.where(mask)
    left, right, top, bottom = across.min(), across.max() + 1, down.min(), down.max() + 1
    size = max((right - left) / (width * SCALE), (bottom - top) / (height * SCALE))
    shift = ((left + right) / 2 - x * SCALE * size, (top + bottom) / 2 - y * SCALE * size)
    image = Image.fromarray(mask.astype(np.uint8) * 255)
    return np.asarray(image.transform(image.size, Image.Transform.AFFINE, (size, 0, shift[0], 0, size, shift[1]), Image.Resampling.BILINEAR)) > 127


def glyph(shape):
    return shaded(fitted(shape()))


def chevron():
    (source, box), _, floor, strength = CHEVRON
    art = crop(fetch(ULD % source), box)
    alpha = np.asarray(art.getchannel("A")).astype(np.float64)
    core = np.asarray(art.convert("L")) > floor
    out = np.zeros(alpha.shape + (4,), np.uint8)
    out[..., :3] = np.where(core, 255, 0)[..., None]
    out[..., 3] = np.round(np.where(core, alpha, alpha * strength))
    return Image.fromarray(out)


def bake(media):
    sheet = Image.new("RGBA", SHEET, (0, 0, 0, 0))
    sources = {name: fetch(ULD % name) for name in {part[0] for part in PARTS}}
    for source, box, at in PARTS:
        sheet.paste(crop(sources[source], box), at)
    sheet.paste(chevron(), CHEVRON[1])
    for number, x in ACTIONS:
        sheet.paste(icon(number), (x, ACTIONS_Y))
    with ProcessPoolExecutor(4) as pool:
        for index, art in enumerate(pool.map(glyph, (cog, rune, seal, pelt))):
            sheet.paste(art, (GLYPHS[0] + index * GLYPH_PITCH, GLYPHS[1]))
    sheet.save(os.path.join(media, "Textures", "Window", "Craft.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
