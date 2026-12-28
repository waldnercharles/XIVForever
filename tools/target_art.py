import os
import sys
import urllib.request
from io import BytesIO

import numpy as np
from PIL import Image, ImageFilter, ImageChops, ImageDraw

SOURCE = "https://v2.xivapi.com/api/asset?path={}&format=png"
BUFF_ICON = "ui/icon/210000/210101_hr1.tex"
DEBUFF_ICON = "ui/icon/210000/210403_hr1.tex"
TARGET_INFO = "ui/uld/TargetInfo_hr1.tex"

SLOT = (48, 64)
SS = 16
OUTLINE = 2
SHADOW = 2
SHADOW_ALPHA = 0.35
BEVEL_TOP = (0.8, 0.66, 0.4)
BEVEL_SIDE = (0.13,)
BEVEL_BOTTOM = (0.33, 0.2)
SHEEN = 0.33
SHEEN_FADE = (0.27, 0.27, 0.2, 0.2, 0.2, 0.13, 0.07)
SHEEN_FADE_FROM = 1
EAVES_INSET = 2

ATLAS = (256, 128)
BUFF_CELL = (0, 0)
DEBUFF_CELL = (96, 0)
FRAME_CELL = (96, 128)
CHEVRON_CELL = (192, 0, 64, 48)
CHEVRON_HEIGHT = 46
RING_SIZE = (256, 64)
RING_CELL = 32
RING_COLUMNS = 8
RING_TEXEL = 0.5
RING_RADII = [3.5 + 0.25 * i for i in range(11)]
RING_LINE = 0.88
RING_CREAM = (255, 230, 192)
RING_ORANGE = (252, 102, 12)
RING_OUTER = (0.71, 5.5, 2.63)
RING_INNER = (0.6, 6.2, 1.2)
RING_END = (0.7, 8.8)
MASK_SIZE = 128

CLEANSE_SIZE = (64, 16)
CLEANSE_SPAN = (24, 6)
CLEANSE_BAR = (9.9, 1.65, 1.0)
CLEANSE_GLOW = 1.2
CLEANSE_WHITE = (248, 250, 254)
CLEANSE_PALE = (182, 207, 222)
CLEANSE_HALO = (86, 180, 249)
CLEANSE_HALO_ALPHA = 0.8

FILL_SIZE = (8, 16)
FILL_ROWS = [(255, 238, 131)] * 2 + [(255, 252, 255)] * 11 + [(206, 208, 200)] * 3


def fetch(path):
    request = urllib.request.Request(SOURCE.format(path), headers={"User-Agent": "Mozilla/5.0"})
    data = urllib.request.urlopen(request).read()
    return Image.open(BytesIO(data)).convert("RGBA")


def shape(icon):
    alpha = icon.split()[3].point(lambda v: 255 if v > 128 else 0)
    big = alpha.resize((SLOT[0] * SS, SLOT[1] * SS), Image.LANCZOS)
    big = big.filter(ImageFilter.GaussianBlur(SS * 0.6)).point(lambda v: 255 if v > 127 else 0)
    inner = big.filter(ImageFilter.MinFilter(OUTLINE * SS * 2 + 1))
    shadow = big.filter(ImageFilter.MaxFilter(SHADOW * SS * 2 + 1)).filter(ImageFilter.GaussianBlur(SS))
    return big, inner, shadow


def inner_box(inner):
    box = inner.getbbox()
    return tuple(v / SS for v in box)


def steps(table, depth):
    padded = np.append(np.asarray(table, dtype=float), 0.0)
    return padded[np.clip(np.floor(depth).astype(int), 0, len(table))]


def gloss(inner):
    inside = np.asarray(inner) > 127
    h, w = inside.shape
    ys = np.arange(h)[:, None]
    xs = np.arange(w)[None, :]

    columns, rows = inside.any(axis=0), inside.any(axis=1)
    top = np.where(columns, inside.argmax(axis=0), h)
    bottom = np.where(columns, h - 1 - inside[::-1].argmax(axis=0), -1)
    left = np.where(rows, inside.argmax(axis=1), w)
    right = np.where(rows, w - 1 - inside[:, ::-1].argmax(axis=1), -1)
    first, last = np.nonzero(columns)[0][[0, -1]]
    eaves = max(top[first + EAVES_INSET * SS], top[last - EAVES_INSET * SS])

    below_top = (ys - top[None, :]) / SS
    above_bottom = (bottom[None, :] - ys) / SS
    from_side = np.minimum(xs - left[:, None], right[:, None] - xs) / SS
    below_eaves = (ys - eaves) / SS - SHEEN_FADE_FROM

    sheen = np.where(below_eaves < 0, SHEEN, steps(SHEEN_FADE, below_eaves))
    bevel = np.maximum(np.maximum(steps(BEVEL_TOP, below_top), steps(BEVEL_BOTTOM, above_bottom)),
        steps(BEVEL_SIDE, from_side))
    alpha = np.maximum(bevel, sheen)
    return Image.fromarray(np.round(alpha * inside * 255).astype(np.uint8), "L")


def frame(big, inner, shadow):
    w, h = big.size
    black = Image.new("RGBA", (w, h), (0, 0, 0, 255))
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    out.paste(black, (0, 0), shadow.point(lambda v: round(v * SHADOW_ALPHA)))
    out.paste(Image.new("RGBA", (w, h), (6, 6, 8, 255)), (0, 0), ImageChops.subtract(big, inner))
    out.paste(Image.new("RGBA", (w, h), (0, 0, 0, 0)), (0, 0), inner)
    return out.resize(FRAME_CELL, Image.LANCZOS)


def sheen(inner):
    white = Image.new("L", inner.size, 255)
    return Image.merge("RGBA", (white, white, white, gloss(inner))).resize(FRAME_CELL, Image.LANCZOS)


def edge(big, inner):
    w, h = big.size
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    out.paste(Image.new("RGBA", (w, h), (255, 255, 255, 255)), (0, 0), ImageChops.subtract(big, inner))
    return out.resize(FRAME_CELL, Image.LANCZOS)


def mask(inner):
    alpha = inner.resize((MASK_SIZE, MASK_SIZE), Image.LANCZOS)
    white = Image.new("L", alpha.size, 255)
    return Image.merge("RGBA", (white, white, white, alpha))


def chevrons(info):
    big = info.crop(info.crop((0, 0, 50, 52)).getbbox()).transpose(Image.FLIP_LEFT_RIGHT)
    box = info.crop((0, 52, 50, 90)).getbbox()
    small = info.crop((box[0], 52 + box[1], box[2], 52 + box[3])).transpose(Image.FLIP_LEFT_RIGHT)
    scale = CHEVRON_HEIGHT / big.height
    big = big.resize((round(big.width * scale), CHEVRON_HEIGHT), Image.LANCZOS)
    small = small.resize((round(small.width * scale), round(small.height * scale)), Image.LANCZOS)
    cell = Image.new("RGBA", CHEVRON_CELL[2:], (0, 0, 0, 0))
    cy = CHEVRON_CELL[3] // 2
    cell.alpha_composite(small, (0, cy - small.height // 2))
    cell.alpha_composite(big, (round(small.width * 0.6), cy - big.height // 2))
    return cell


def ring_layers(s, end):
    away = np.maximum(np.abs(s) - RING_LINE / 2, 0)
    amount, reach, power = RING_OUTER
    outer = amount * np.clip(1 - away / reach, 0, 1) ** power
    amount, reach, power = RING_INNER
    inner = amount * np.clip(1 - away / reach, 0, 1) ** power
    amount, reach = RING_END
    inner = np.maximum(inner, amount * np.clip(1 - np.maximum(end - RING_LINE / 2, 0) / reach, 0, 1))
    glow = np.where(s > 0, outer, inner)
    line = (np.abs(s) <= RING_LINE / 2).astype(float)
    return line, glow


def ring_cell(shape):
    ys, xs = (np.mgrid[0:RING_CELL * SS, 0:RING_CELL * SS] + 0.5) / SS * RING_TEXEL
    line, glow = ring_layers(*shape(xs, ys))
    alpha = line + glow * (1 - line)
    color = np.array(RING_CREAM) * line[..., None] + np.array(RING_ORANGE) * (glow * (1 - line))[..., None]
    pool = lambda v: v.reshape(RING_CELL, SS, RING_CELL, SS, -1).mean(axis=(1, 3))
    alpha, color = pool(alpha), pool(color)
    rgb = np.where(alpha > 0, color / np.maximum(alpha, 1e-6), np.array(RING_ORANGE, dtype=float))
    pixels = np.dstack([rgb, alpha * 255]).round().clip(0, 255).astype(np.uint8)
    pixels[-1:], pixels[:, -1:] = 0, 0
    return Image.fromarray(pixels, "RGBA")


def ring_corner(radius):
    def shape(xs, ys):
        center = RING_OUTER[1] + radius
        dx, dy = np.maximum(center - xs, 0), np.maximum(center - ys, 0)
        deep = (xs >= center) & (ys >= center)
        s = np.where(deep, np.maximum(center - xs, center - ys), np.hypot(dx, dy)) - radius
        end = xs - center + np.sqrt(np.maximum(radius ** 2 - dy ** 2, 0))
        return s, end
    return shape


def ring_top(xs, ys):
    return RING_OUTER[1] - ys, np.full_like(xs, np.inf)


def ring_side(xs, ys):
    return RING_OUTER[1] - xs, xs - RING_OUTER[1]


def cast_ring():
    out = Image.new("RGBA", RING_SIZE, (0, 0, 0, 0))
    shapes = [ring_corner(radius) for radius in RING_RADII] + [ring_top, ring_side]
    for i, shape in enumerate(shapes):
        out.paste(ring_cell(shape), (i % RING_COLUMNS * RING_CELL, i // RING_COLUMNS * RING_CELL))
    return out


def fill():
    out = Image.new("RGBA", FILL_SIZE, (0, 0, 0, 0))
    for row, color in enumerate(FILL_ROWS):
        for x in range(FILL_SIZE[0]):
            out.putpixel((x, row), color + (255,))
    return out


def cleanse():
    w, h = CLEANSE_SIZE
    unit = CLEANSE_SPAN[0] / w
    ys, xs = np.mgrid[0:h * SS, 0:w * SS]
    px = (xs + 0.5) / SS * unit - CLEANSE_SPAN[0] / 2
    py = (ys + 0.5) / SS * unit - CLEANSE_SPAN[1] / 2
    hw, hh, radius = CLEANSE_BAR
    qx = np.abs(px) - (hw - radius)
    qy = np.abs(py) - (hh - radius)
    d = np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - radius

    depth = np.clip(-d / CLEANSE_GLOW, 0, 1)[..., None]
    core = np.array(CLEANSE_PALE) * (1 - depth) + np.array(CLEANSE_WHITE) * depth
    reach = np.clip(d / CLEANSE_GLOW, 0, 1)
    halo = CLEANSE_HALO_ALPHA * (1 - reach ** 2)
    inside = d <= 0
    alpha = np.where(inside, 1.0, halo)
    color = np.where(inside[..., None], core, np.array(CLEANSE_HALO, dtype=float))

    premul = (color * alpha[..., None]).reshape(h, SS, w, SS, 3).mean(axis=(1, 3))
    alpha = alpha.reshape(h, SS, w, SS).mean(axis=(1, 3))
    rgb = np.where(alpha[..., None] > 0, premul / np.maximum(alpha, 1e-6)[..., None], 0)
    pixels = np.dstack([rgb, alpha * 255]).round().clip(0, 255).astype(np.uint8)
    return Image.fromarray(pixels, "RGBA")


def bake(media):
    textures = os.path.join(media, "Textures")
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    edges = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    glosses = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    boxes = {}
    for name, path, cell in (("buff", BUFF_ICON, BUFF_CELL), ("debuff", DEBUFF_ICON, DEBUFF_CELL)):
        big, inner, shadow = shape(fetch(path))
        atlas.alpha_composite(frame(big, inner, shadow), cell)
        edges.alpha_composite(edge(big, inner), cell)
        glosses.alpha_composite(sheen(inner), cell)
        mask(inner).save(os.path.join(textures, "Status" + name.capitalize() + "Mask.tga"), compression="tga_rle")
        boxes[name] = inner_box(inner)
    atlas.alpha_composite(chevrons(fetch(TARGET_INFO)), CHEVRON_CELL[:2])
    atlas.save(os.path.join(textures, "TargetBar.tga"), compression="tga_rle")
    edges.save(os.path.join(textures, "StatusEdge.tga"), compression="tga_rle")
    glosses.save(os.path.join(textures, "StatusGloss.tga"), compression="tga_rle")
    fill().save(os.path.join(textures, "CastFill.tga"), compression="tga_rle")
    cast_ring().save(os.path.join(textures, "CastRing.tga"), compression="tga_rle")
    cleanse().save(os.path.join(textures, "StatusCleanse.tga"), compression="tga_rle")
    for name, box in boxes.items():
        print(name, "inner box (hr1 px of 48x64):", ", ".join("%.2f" % v for v in box))


if __name__ == "__main__":
    bake(sys.argv[1])
