import json
import sys
import urllib.request
from io import BytesIO

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from fontTools.ttLib import TTFont
from scipy import ndimage

DIAMOND_SOURCE = "https://v2.xivapi.com/api/asset?path=ui/icon/123000/en/123004_hr1.tex&format=png"
DIAMOND_BOX = (1036, 116, 1072, 166)
DIAMOND_CENTER = (18.0, 24.5)
DIAMOND_RADII = (13.0, 22.0)
DIAMOND_INK = 33.0
SMALL_CAP_SOURCE = 88.0

SUPERSAMPLE = 4
CAP = 0.768
INK_CAP = 0.811
TRACK = -0.03
SIZES = {"large": 96, "small": 32}
ATLAS_WIDTH = {"large": 2048, "small": 1024}
HEIGHTS = (128, 256, 512, 1024, 2048)
GLOW_SCALE = 2

BOLD = 0.004
BEVEL = 0.05
DEPTH = 1.6
SMOOTH = 0.06
FLOW = 0.3
HEIGHT = 0.9236
FACE_UP = 1.0
FACE_LEFT = 0.8076
RAMP = [
    (-0.9374, (71, 37, 1)),
    (-0.5917, (82, 53, 17)),
    (-0.3992, (103, 69, 15)),
    (-0.2703, (114, 83, 31)),
    (-0.135, (128, 98, 45)),
    (-0.0164, (140, 111, 58)),
    (0.1446, (152, 125, 71)),
    (0.3161, (167, 140, 86)),
    (0.5223, (182, 157, 102)),
    (0.7315, (198, 175, 114)),
    (0.8738, (212, 190, 127)),
    (0.9965, (228, 207, 144)),
    (1.1101, (250, 240, 164)),
    (1.2255, (254, 253, 196)),
    (1.4206, (255, 254, 231)),
    (1.7517, (255, 255, 251)),
]
GLOW = [
    (0.0, 1.0, (86, 57, 35)),
    (0.012, 1.0, (77, 50, 36)),
    (0.021, 0.977, (73, 49, 38)),
    (0.03, 0.944, (69, 48, 40)),
    (0.044, 0.858, (60, 46, 41)),
    (0.053, 0.807, (58, 45, 41)),
    (0.072, 0.689, (58, 45, 41)),
    (0.09, 0.548, (58, 45, 41)),
    (0.109, 0.414, (58, 45, 41)),
    (0.127, 0.289, (58, 45, 41)),
    (0.146, 0.174, (58, 45, 41)),
    (0.164, 0.097, (58, 45, 41)),
    (0.183, 0.045, (58, 45, 41)),
    (0.201, 0.015, (58, 45, 41)),
    (0.22, 0.0, (58, 45, 41)),
]
GLOW_MARGIN = 0.2

CAPITAL_A = ["A", "Á", "Â", "Ä", "À", "Å", "Ã"]
ALT_NAMES = {"A": "A.alt2", "Á": "Aacute.alt2", "Â": "Acircumflex.alt2", "Ä": "Adieresis.alt2",
             "À": "Agrave.alt2", "Å": "Aring.alt2", "Ã": "Atilde.alt2", "N": "N.alt2"}
PUNCTUATION = " '’-.,:;!?&()/\"0123456789"


def glyph_table(font_path):
    tt = TTFont(font_path)
    cmap = tt.getBestCmap()
    by_name = {}
    for code, name in cmap.items():
        by_name.setdefault(name, code)
    table = {}
    for code, name in sorted(cmap.items()):
        ch = chr(code)
        if code > 0xFF and ch not in "\u0152\u0153\u0160\u0161\u017d\u017e\u0178":
            continue
        if ch.isupper() and ch.isalpha():
            table[ch] = (ch, None)
        elif ch.islower() and ch.isalpha() and (name + ".001") in by_name:
            table[ch] = (chr(by_name[name + ".001"]), None)
    for ch, name in ALT_NAMES.items():
        table[ch] = (chr(by_name[name]), "cap" if ch in CAPITAL_A else None)
    table["a"] = (chr(by_name["lambda.001"]), "small")
    for ch in PUNCTUATION:
        if ord(ch) in cmap:
            table[ch] = (ch, None)
    return table


def load_diamond():
    request = urllib.request.Request(DIAMOND_SOURCE, headers={"User-Agent": "Mozilla/5.0"})
    data = urllib.request.urlopen(request).read()
    image = Image.open(BytesIO(data)).convert("RGBA").crop(DIAMOND_BOX)
    pixels = np.array(image).astype(np.float64)
    cx, cy = DIAMOND_CENTER
    rx, ry = DIAMOND_RADII
    for y in range(pixels.shape[0]):
        for x in range(pixels.shape[1]):
            d = abs(x - cx) / rx + abs(y - cy) / ry
            if d > 1:
                pixels[y, x, 3] = 0
            elif d > 0.8:
                pixels[y, x, 3] *= (1 - d) / 0.2
    return pixels


def embolden(mask, amount):
    inside = mask >= 0.5
    signed = ndimage.distance_transform_edt(~inside) - ndimage.distance_transform_edt(inside)
    return np.clip(0.5 + amount - signed, 0, 1)


def ramp_color(t):
    stops = [r[0] for r in RAMP]
    return [np.interp(t, stops, [r[1][i] for r in RAMP]) / 255.0 for i in range(3)]


def slopes(mask, size):
    inside = mask > 0.5
    distance, (near_y, near_x) = ndimage.distance_transform_edt(inside, return_indices=True)
    rows, cols = np.indices(mask.shape)
    length = np.maximum(distance, 1e-9)
    ux = (cols - near_x) / length
    uy = (rows - near_y) / length

    width = BEVEL * size
    cos2 = ndimage.gaussian_filter(ux * ux - uy * uy, FLOW * width)
    sin2 = ndimage.gaussian_filter(2 * ux * uy, FLOW * width)
    angle = 0.5 * np.arctan2(sin2, cos2)
    ox, oy = np.cos(angle), np.sin(angle)
    rise = np.where(distance < width, DEPTH, 0) * np.sign(ux * ox + uy * oy)

    gx = ndimage.gaussian_filter(ox * rise, SMOOTH * width)
    gy = ndimage.gaussian_filter(oy * rise, SMOOTH * width)
    norm = np.sqrt(gx * gx + gy * gy + 1)
    return -gx / norm, gy / norm


def shade(mask, size, cap, baseline):
    nx, ny = slopes(mask, size)
    rows = np.arange(mask.shape[0], dtype=np.float64)[:, None]
    above = (baseline - rows) / cap
    t = HEIGHT * above + FACE_UP * ny - FACE_LEFT * nx
    return np.stack(ramp_color(t), axis=-1)


def place_diamond(body, alpha, diamond, kind, size, center_x, baseline):
    cap = CAP * size
    glyph_height = cap if kind == "cap" else cap * SMALL_CAP_SOURCE / 108.0
    scale = (glyph_height * 0.375) / DIAMOND_INK
    h = int(round(diamond.shape[0] * scale))
    w = int(round(diamond.shape[1] * scale))
    image = Image.fromarray(diamond.astype(np.uint8)).resize((w, h), Image.LANCZOS)
    pixels = np.array(image).astype(np.float64) / 255.0
    cy = baseline - glyph_height * 0.245
    x0 = int(round(center_x - w / 2))
    y0 = int(round(cy - h * DIAMOND_CENTER[1] / diamond.shape[0]))
    a = pixels[:, :, 3:4]
    body[y0:y0 + h, x0:x0 + w] = body[y0:y0 + h, x0:x0 + w] * (1 - a) + pixels[:, :, :3] * a
    alpha[y0:y0 + h, x0:x0 + w] = alpha[y0:y0 + h, x0:x0 + w] * (1 - a[:, :, 0]) + a[:, :, 0]


def halo(alpha, cap):
    outside = ndimage.distance_transform_edt(alpha < 0.5) / cap
    stops = [g[0] for g in GLOW]
    glow = np.interp(outside, stops, [g[1] for g in GLOW])
    glow_rgb = np.stack([np.interp(outside, stops, [g[2][i] for g in GLOW]) / 255.0 for i in range(3)], axis=-1)
    return glow, glow_rgb


def render(font_path, cap_px, shown, kind, diamond):
    size = cap_px / CAP * SUPERSAMPLE
    font = ImageFont.truetype(font_path, size, layout_engine=ImageFont.Layout.BASIC)
    pad = int(size * max(0.35, GLOW_MARGIN * CAP * 1.2))
    left, top, right, bottom = font.getbbox(shown, anchor="ls")
    width = int(right - left) + 2 * pad
    height = int(bottom - top) + 2 * pad
    origin_x = pad - left
    baseline = pad - top
    mask_image = Image.new("L", (width, height), 0)
    ImageDraw.Draw(mask_image).text((origin_x, baseline), shown, font=font, fill=255, anchor="ls")
    mask = embolden(np.array(mask_image).astype(np.float64) / 255.0, BOLD * size)

    body = shade(mask, size, CAP * size, baseline)
    alpha = mask.copy()
    if kind:
        advance = font.getlength(shown)
        place_diamond(body, alpha, diamond, kind, size, origin_x + advance / 2, baseline)

    glow, glow_rgb = halo(alpha, CAP * size)
    return body, alpha, glow, glow_rgb, origin_x, baseline, font.getlength(shown)


def downsample(rgb, alpha, factor):
    h = rgb.shape[0] // factor * factor
    w = rgb.shape[1] // factor * factor
    premul = rgb[:h, :w] * alpha[:h, :w, None]
    premul = premul.reshape(h // factor, factor, w // factor, factor, 3).mean(axis=(1, 3))
    a = alpha[:h, :w].reshape(h // factor, factor, w // factor, factor).mean(axis=(1, 3))
    safe = np.where(a > 0, a, 1)
    return premul / safe[:, :, None], a


def trim(rgb, alpha):
    ys, xs = np.where(alpha > 1 / 255)
    if len(xs) == 0:
        return None
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    return rgb[y0:y1, x0:x1], alpha[y0:y1, x0:x1], x0, y0


def pack(width, pieces):
    x = y = row = 0
    spots = []
    for rgb, alpha in pieces:
        h, w = alpha.shape
        if x + w + 1 > width:
            x, y, row = 0, y + row + 1, 0
        spots.append((x, y, w, h))
        x += w + 1
        row = max(row, h)
    used = y + row
    height = next(size for size in HEIGHTS if size >= used)
    image = np.zeros((height, width, 4), dtype=np.float64)
    for (rgb, alpha), (x, y, w, h) in zip(pieces, spots):
        image[y:y + h, x:x + w, :3] = rgb
        image[y:y + h, x:x + w, 3] = alpha
    return image, spots


def bake(font_path, table, out_dir, ending=""):
    diamond = load_diamond()
    glyphs = {}
    atlases = {}
    for name, cap_px in SIZES.items():
        width = ATLAS_WIDTH[name]
        items = []
        for ch, (shown, kind) in table.items():
            if ch.strip() == "":
                continue
            body, alpha, glow, glow_rgb, ox, base, advance = render(font_path, cap_px, shown, kind, diamond)
            rgb, a = downsample(body, alpha, SUPERSAMPLE)
            g_rgb, g_a = downsample(glow_rgb, glow, SUPERSAMPLE * GLOW_SCALE)
            items.append((ch, rgb, a, g_rgb, g_a, ox / SUPERSAMPLE, base / SUPERSAMPLE))
        for suffix, rgb_at, alpha_at, scale in (("", 1, 2, 1), ("Glow", 3, 4, GLOW_SCALE)):
            cuts = []
            for item in items:
                cut = trim(item[rgb_at], item[alpha_at])
                if cut:
                    cuts.append((item[0], cut, item[5], item[6]))
            cuts.sort(key=lambda c: -c[1][1].shape[0])
            image, spots = pack(width, [(c[1][0], c[1][1]) for c in cuts])
            for (ch, (_, _, x0, y0), ox, base), (x, y, w, h) in zip(cuts, spots):
                glyphs.setdefault(ch, {})[name + suffix] = [x, y, w, h, round(x0 * scale - ox, 2),
                                                            round(base - y0 * scale, 2)]
            pixels = (np.clip(image, 0, 1) * 255 + 0.5).astype(np.uint8)
            Image.fromarray(pixels, "RGBA").save(f"{out_dir}/Title{name.capitalize()}{suffix}{ending}.tga",
                                                 compression="tga_rle")
            atlases[name + suffix] = (width, image.shape[0])

    font = ImageFont.truetype(font_path, 1000, layout_engine=ImageFont.Layout.BASIC)
    advances = {}
    for ch, (shown, _) in table.items():
        advances[ch] = font.getlength(shown) / 1000 / CAP + TRACK / CAP
    kern = {}
    chars = list(table)
    for a in chars:
        for b in chars:
            pair = table[a][0] + table[b][0]
            delta = (font.getlength(pair) - font.getlength(table[a][0]) - font.getlength(table[b][0])) / 1000 / CAP
            if abs(delta) > 0.002:
                kern[a + b] = round(delta, 4)
    return glyphs, advances, kern, atlases


def lua_string(text):
    return '"' + "".join("\\%d" % byte for byte in text.encode("utf-8")) + '"'


def write_lua(path, glyphs, advances, kern, atlases, ending="", locale=None):
    lines = ["local _, xiv = ...", ""]
    if locale:
        lines += [f'if GetLocale() ~= "{locale}" then', "    return", "end", ""]
    lines += ["xiv.TITLE_GLYPHS = {", f'    ending = "{ending}",']
    lines.append(f"    glowScale = {GLOW_SCALE},")
    lines.append("    sizes = {")
    for name, cap_px in SIZES.items():
        width, height = atlases[name]
        glow_width, glow_height = atlases[name + "Glow"]
        lines.append(f"        {name} = {{ cap = {cap_px}, width = {width}, height = {height}, "
                     f"glowWidth = {glow_width}, glowHeight = {glow_height} }},")
    lines.append("    },")
    lines.append("    glyphs = {")
    for ch in sorted(advances):
        entry = glyphs.get(ch, {})
        parts = [f"advance = {round(advances[ch], 4)}"]
        for key in ("large", "largeGlow", "small", "smallGlow"):
            if key in entry:
                parts.append(f"{key} = {{ {', '.join(str(v) for v in entry[key])} }}")
        lines.append(f"        [{lua_string(ch)}] = {{ {', '.join(parts)} }},")
    lines.append("    },")
    lines.append("    kern = {")
    for pair in sorted(kern):
        lines.append(f"        [{lua_string(pair)}] = {kern[pair]},")
    lines.append("    },")
    lines.append("}")
    with open(path, "w") as out:
        out.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    font_path, texture_dir, lua_path = sys.argv[1], sys.argv[2], sys.argv[3]
    glyphs, advances, kern, atlases = bake(font_path, glyph_table(font_path), texture_dir)
    write_lua(lua_path, glyphs, advances, kern, atlases)
    print(len(advances), "glyphs,", len(kern), "kerning pairs")
