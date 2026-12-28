import collections
import csv
import io
import os
import re
import struct
import sys
import time
import urllib.error
import urllib.request
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from fontTools.ttLib import TTFont
from scipy import ndimage

import title_font

BUILD = "1.60.2.71567"
TABLE_SOURCE = "https://wago.tools/db2/%s/csv?build=" + BUILD + "&locale=%s"
QUEST_SOURCE = ("https://raw.githubusercontent.com/Questie/Questie/v11.12.0"
                "/Localization/lookups/Classic/lookupQuests/%s.lua")
QUEST_TITLE = re.compile(r'^\[\d+\] = \{"((?:[^"\\]|\\.)*)"', re.M)
PLACES = (("AreaTable", "AreaName_lang"), ("Map", "MapName_lang"), ("UiMap", "Name_lang"))
NAMES = (("SpellName", "Name_lang"), ("ItemSparse", "Display_lang"))
FETCHES = 4
TRIES = 4
WAIT = 3

SCRIPTS = {
    "zhTW": {"font": "NotoSansTC-Medium.ttf", "track": -0.05, "center": (0.495, 0.372),
             "extra": "\u4e00\u4f60\u88e1\u9ebc\u7246\u93fd\u6046\u6de8"},
    "zhCN": {"font": "NotoSansSC-Medium.ttf", "track": -0.05, "center": (0.495, 0.372), "extra": ""},
    "koKR": {"font": "NotoSansKR-Medium.ttf", "track": -0.07, "center": (0.4615, 0.376), "extra": ""},
}
EM = 1.25
DROP = 0.055
SPREAD = 1.81
SHEET = 2048
HEIGHTS = (128, 256, 512, 1024, 2048)
SIZES = {
    "large": {"cap": 96, "body": 120, "glow": 40, "glow_scale": 4},
    "small": {"cap": 32, "body": 44, "glow": 28, "glow_scale": 2},
}
KINDS = (("body", ""), ("glow", "Glow"))
WORKERS = 8
CHUNK = 16

BLP_HEADER = 148
BLP_PALETTE = 1024
BLP_LEVELS = 16
STEPS = np.array([0, 1, 1 / 3, 2 / 3], np.float32)
FIVE_SIX_FIVE = np.array([31, 63, 31], np.float32)
PASSES = 4
CLEAR_WEIGHT = 0.02
ALPHA_CODES = np.array([1, 7, 6, 5, 4, 3, 2, 0], np.uint64)


def fetch(url):
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    for left in reversed(range(TRIES)):
        try:
            return urllib.request.urlopen(request).read().decode("utf-8")
        except urllib.error.HTTPError:
            if left == 0:
                raise
            time.sleep(WAIT)


def column(table, locale, name):
    return [row[name] for row in csv.DictReader(io.StringIO(fetch(TABLE_SOURCE % (table, locale))))]


def ranked(texts, allowed, taken):
    counts = collections.Counter(letter for text in texts for letter in text)
    fresh = [letter for letter in counts if letter in allowed and letter not in taken]
    return sorted(fresh, key=lambda letter: (-counts[letter], letter))


def gather(locale, font_path):
    with ThreadPoolExecutor(FETCHES) as pool:
        areas = pool.submit(fetch, TABLE_SOURCE % ("AreaTable", locale))
        places = [pool.submit(column, table, locale, name) for table, name in PLACES]
        quests = pool.submit(fetch, QUEST_SOURCE % locale)
        names = [pool.submit(column, table, locale, name) for table, name in NAMES]
    zones = [row["AreaName_lang"] for row in csv.DictReader(io.StringIO(areas.result())) if row["ParentAreaID"] == "0"]
    places = [text for job in places for text in job.result()]
    names = [text for job in names for text in job.result()]

    allowed = {chr(code) for code in TTFont(font_path).getBestCmap() if code > 0x7F and chr(code).isprintable()}
    letters = ranked(zones, allowed, set())
    letters += ranked(places, allowed, set(letters))
    large = len(letters)
    letters += ranked(QUEST_TITLE.findall(quests.result()), allowed, set(letters))
    letters += ranked([SCRIPTS[locale]["extra"]], allowed, set(letters))

    cell = SIZES["small"]["body"]
    across = SHEET // cell
    used = -(-len(letters) // across) * cell
    room = next(height for height in HEIGHTS if height >= used) // cell * across
    letters += ranked(names, allowed, set(letters))[:room - len(letters)]
    return letters, large


def fill_clear(rgb, alpha):
    clear = alpha <= 0
    if clear.all():
        return rgb
    rows, cols = ndimage.distance_transform_edt(clear, return_distances=False, return_indices=True)
    return rgb[rows, cols]


def cut(rgb, alpha, factor, side):
    rgb, alpha = title_font.downsample(rgb, alpha, factor)
    edge = (alpha.shape[0] - side) // 2
    window = slice(edge, edge + side)
    rgb, alpha = rgb[window, window], alpha[window, window]
    pixels = np.dstack([fill_clear(rgb, alpha), alpha])
    return (np.clip(pixels, 0, 1) * 255 + 0.5).astype(np.uint8)


def draw(font_path, center, size_name, letter):
    size = SIZES[size_name]
    scale = title_font.SUPERSAMPLE
    cap = size["cap"] * scale
    em = cap * EM
    side = size["glow"] * size["glow_scale"] * scale
    pen = side / 2 - center[0] * em
    baseline = side / 2 + center[1] * em

    font = ImageFont.truetype(font_path, em, layout_engine=ImageFont.Layout.BASIC)
    image = Image.new("L", (side, side), 0)
    ImageDraw.Draw(image).text((pen, baseline), letter, font=font, fill=255, anchor="ls")
    mask = title_font.embolden(np.array(image).astype(np.float64) / 255.0, title_font.BOLD * em)
    body = title_font.shade(mask, em, cap, baseline - DROP * cap)
    glow, glow_rgb = title_font.halo(mask, cap)
    return (cut(body, mask, scale, size["body"]),
            cut(glow_rgb, glow, scale * size["glow_scale"], size["glow"]))


def draw_job(job):
    return draw(*job)


def lay_sheets(cells, side):
    across = SHEET // side
    per_sheet = across * across
    sheets = []
    for first in range(0, len(cells), per_sheet):
        part = cells[first:first + per_sheet]
        used = -(-len(part) // across) * side
        sheet = np.zeros((next(height for height in HEIGHTS if height >= used), SHEET, 4), np.uint8)
        for index, pixels in enumerate(part):
            y, x = index // across * side, index % across * side
            sheet[y:y + side, x:x + side] = pixels
        sheets.append(sheet)
    return sheets


def to_blocks(plane):
    height, width, depth = plane.shape
    rows, cols = height // 4, width // 4
    return plane.reshape(rows, 4, cols, 4, depth).transpose(0, 2, 1, 3, 4).reshape(rows * cols, 16, depth)


def quantize(color):
    codes = np.clip(np.rint(color / 255 * FIVE_SIX_FIVE), 0, FIVE_SIX_FIVE)
    return codes.astype(np.uint16), codes * 255 / FIVE_SIX_FIVE


def nearest(pixels, first, second):
    palette = first[:, None] + STEPS[None, :, None] * (second - first)[:, None]
    return np.argmin(((pixels[:, :, None] - palette[:, None]) ** 2).sum(3), axis=2)


def pack_color(pixels, weight):
    total = weight.sum(1, keepdims=True)
    mean = (pixels * weight[..., None]).sum(1) / total
    centered = pixels - mean[:, None]
    spread = np.einsum("np,npi,npj->nij", weight, centered, centered)
    axis = np.linalg.eigh(spread)[1][:, :, 2]
    along = np.einsum("npi,ni->np", centered, axis)
    first, second = mean + along.min(1)[:, None] * axis, mean + along.max(1)[:, None] * axis

    for _ in range(PASSES):
        index = nearest(pixels, quantize(first)[1], quantize(second)[1])
        b = STEPS[index]
        a = 1 - b
        aa, bb, ab = (weight * a * a).sum(1), (weight * b * b).sum(1), (weight * a * b).sum(1)
        ax = ((weight * a)[..., None] * pixels).sum(1)
        bx = ((weight * b)[..., None] * pixels).sum(1)
        det = aa * bb - ab * ab
        solved = det > 1e-4
        safe = np.where(solved, det, 1)[:, None]
        first = np.where(solved[:, None], (ax * bb[:, None] - bx * ab[:, None]) / safe, first)
        second = np.where(solved[:, None], (bx * aa[:, None] - ax * ab[:, None]) / safe, second)

    codes, shown = quantize(np.stack([first, second]))
    packed = codes[..., 0] << 11 | codes[..., 1] << 5 | codes[..., 2]
    swap = packed[0] < packed[1]
    low, high = np.where(swap[:, None], shown[1], shown[0]), np.where(swap[:, None], shown[0], shown[1])
    index = nearest(pixels, low, high).astype(np.uint32)
    return packed.max(0), packed.min(0), (index << 2 * np.arange(16, dtype=np.uint32)).sum(1, dtype=np.uint32)


def pack_alpha(alpha):
    high, low = alpha.max(1), alpha.min(1)
    level = np.rint((alpha - low[:, None]) * 7 / np.maximum(high - low, 1)[:, None]).astype(np.uint8)
    codes = ALPHA_CODES[level]
    codes[high == low] = 0
    bits = (codes << 3 * np.arange(16, dtype=np.uint64)).sum(1, dtype=np.uint64)
    return high.astype(np.uint64) | low.astype(np.uint64) << np.uint64(8) | bits << np.uint64(16)


def dxt5(pixels):
    blocks = to_blocks(pixels).astype(np.float32)
    drawn = np.flatnonzero(blocks[..., 3].any(1))
    out = np.zeros(len(blocks), [("alpha", "<u8"), ("first", "<u2"), ("second", "<u2"), ("index", "<u4")])
    out["alpha"][drawn] = pack_alpha(blocks[drawn, :, 3])
    weight = np.maximum(blocks[drawn, :, 3] / 255, CLEAR_WEIGHT)
    out["first"][drawn], out["second"][drawn], out["index"][drawn] = pack_color(blocks[drawn, :, :3], weight)
    return out.tobytes()


def write_blp(path, pixels):
    height, width = pixels.shape[:2]
    data = dxt5(pixels)
    spare = [0] * (BLP_LEVELS - 1)
    header = struct.pack("<4sIBBBBII", b"BLP2", 1, 2, 8, 7, 0, width, height)
    header += struct.pack("<16I", BLP_HEADER + BLP_PALETTE, *spare)
    header += struct.pack("<16I", len(data), *spare)
    with open(path, "wb") as out:
        out.write(header + bytes(BLP_PALETTE) + data)


def bake(pool, locale, fonts, textures):
    script = SCRIPTS[locale]
    font_path = os.path.join(fonts, script["font"])
    letters, large = gather(locale, font_path)
    folder = os.path.join(textures, "Titles", locale)
    os.makedirs(folder, exist_ok=True)

    spec = {"letters": letters}
    paths, images = [], []
    for name, size in SIZES.items():
        count = large if name == "large" else len(letters)
        cells = list(pool.map(draw_job, [(font_path, script["center"], name, letter) for letter in letters[:count]],
                              chunksize=CHUNK))
        spec[name] = {"cap": size["cap"], "count": count}
        for index, (kind, suffix) in enumerate(KINDS):
            side = size[kind]
            scale = size["glow_scale"] if kind == "glow" else 1
            sheets = lay_sheets([cell[index] for cell in cells], side)
            for number, sheet in enumerate(sheets):
                paths.append(os.path.join(folder, f"{name.capitalize()}{suffix}{number + 1}.blp"))
                images.append(sheet)
            left = script["track"] / 2 * EM * size["cap"] + script["center"][0] * EM * size["cap"] - side * scale / 2
            top = side * scale / 2 + (script["center"][1] * EM - DROP) * size["cap"]
            spec[name][kind] = {"cell": side, "scale": scale, "x": round(left, 2), "y": round(top, 2),
                                "heights": [sheet.shape[0] for sheet in sheets]}
    list(pool.map(write_blp, paths, images))

    advance = ImageFont.truetype(font_path, 1000, layout_engine=ImageFont.Layout.BASIC).getlength(letters[0]) / 1000
    spec["advance"] = round((advance + script["track"]) * EM, 4)
    spec["spread"] = round(SPREAD - spec["advance"], 4)
    return spec


def write_lua(path, specs):
    lines = ["local _, xiv = ...", "", "xiv.TITLE_SCRIPTS = {"]
    for locale, spec in specs.items():
        lines.append(f"    {locale} = {{")
        lines.append(f"        advance = {spec['advance']}, spread = {spec['spread']},")
        for name in SIZES:
            size = spec[name]
            lines.append(f"        {name} = {{ cap = {size['cap']}, count = {size['count']},")
            for kind, suffix in KINDS:
                sheet = size[kind]
                heights = ", ".join(str(height) for height in sheet["heights"])
                lines.append(f"            {kind} = {{ file = \"{name.capitalize()}{suffix}\", cell = {sheet['cell']}, "
                             f"scale = {sheet['scale']}, x = {sheet['x']}, y = {sheet['y']}, "
                             f"heights = {{ {heights} }} }},")
            lines.append("        },")
        lines.append(f"        letters = \"{''.join(spec['letters'])}\",")
        lines.append("    },")
    lines.append("}")
    with open(path, "w", encoding="utf-8") as out:
        out.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    fonts, textures, lua_path = sys.argv[1], sys.argv[2], sys.argv[3]
    csv.field_size_limit(sys.maxsize)
    specs = {}
    with ProcessPoolExecutor(WORKERS) as pool:
        for locale in SCRIPTS:
            specs[locale] = bake(pool, locale, fonts, textures)
            print(locale, specs[locale]["large"]["count"], "large,", len(specs[locale]["letters"]), "small letters")
    write_lua(lua_path, specs)
