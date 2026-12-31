import sys
import urllib.request
from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import interpolate, ndimage, special

SOURCE = "https://v2.xivapi.com/api/asset?path=%s&format=png"
ULD = "ui/uld/%s.tex"
ICON = "ui/icon/060000/%s_hr1.tex"
COMMAND = "ui/icon/000000/%06d_hr1.tex"
COMMANDS = (7, 10, 47, 70, 29)
COMMAND_AT = (48, 466)
COMMAND_SIZE = 44
COMMAND_STEP = 48
JOURNAL = 5
JOURNAL_AT = (464, 462)
JOURNAL_HEIGHT = 23
JOURNAL_GOLD = (0.42, 0.2)
TOOL_SIZE = 48
TOOL_TILES = [(292, 4), (292, 60), (292, 116), (292, 228), (348, 4), (348, 60), (588, 172), (588, 116), (644, 116)]
TOOL_GLYPH = {"dark": 55, "rim": 3, "grow": 2}
TOOL_SHEEN = {"same": 3, "smooth": 0.05, "off": 2.5, "passes": 3}
ENGRAVED = {(1, 0): 2.02, (0, 1): 1.3, (0, -1): 0.82, (-1, 0): 0.7}
INK = (13, 2, 11)
FLOOR = {"size": 256, "disc": 224, "dim": (107, 148, 166), "reach": 110}
SIZE = (1024, 512)
PIECES = [
    ("NaviMap_hr1", (2, 0, 346, 347), (0, 0)),
    ("AreaMap_hr1", (6, 6, 282, 285), (348, 0)),
    ("NaviMap_hr1", (715, 6, 890, 183), (628, 0)),
    ("NaviMap_hr1", (850, 294, 894, 329), (856, 0)),
    ("NaviMap_hr1", (367, 356, 413, 413), (808, 40)),
    ("NaviMap_hr1", (435, 362, 480, 412), (858, 40)),
    ("NaviMap_hr1", (494, 367, 523, 411), (908, 40)),
    ("NaviMap_hr1", (533, 366, 562, 411), (942, 40)),
    ("NaviMap_hr1", (706, 356, 742, 392), (808, 100)),
    ("NaviMap_hr1", (762, 356, 798, 392), (848, 100)),
    ("060443", (0, 0, 64, 64), (808, 140)),
    ("DTR_hr1", (168, 0, 224, 48), (348, 290)),
    ("DTR_hr1", (56, 144, 112, 192), (404, 290)),
    ("DTR_hr1", (0, 0, 56, 48), (460, 290)),
    ("DTR_hr1", (0, 48, 56, 96), (516, 290)),
    ("DTR_hr1", (0, 96, 56, 144), (572, 290)),
    ("DTR_hr1", (0, 144, 56, 192), (628, 290)),
    ("DTR_hr1", (56, 48, 112, 96), (684, 290)),
    ("NaviMap_hr1", (7, 357, 65, 420), (744, 290)),
    ("AreaMap_hr1", (501, 0, 568, 58), (880, 140)),
    ("Journal_Separator_hr1", (2, 2, 846, 46), (0, 360)),
    ("ListItemB_hr1", (0, 48, 96, 104), (0, 408)),
    ("ListItemB_hr1", (48, 4, 96, 47), (100, 408)),
    ("AreaMap_hr1", (292, 228, 340, 276), (152, 408)),
    ("AreaMap_hr1", (292, 60, 340, 108), (204, 408)),
    ("AreaMap_hr1", (292, 4, 340, 52), (256, 408)),
    ("AreaMap_hr1", (348, 60, 396, 108), (308, 408)),
    ("AreaMap_hr1", (292, 116, 340, 164), (360, 408)),
    ("AreaMap_hr1", (588, 172, 636, 220), (412, 408)),
    ("AreaMap_hr1", (588, 116, 636, 164), (464, 408)),
    ("AreaMap_hr1", (644, 116, 692, 164), (516, 408)),
    ("AreaMap_hr1", (402, 171, 454, 223), (568, 408)),
    ("AreaMap_hr1", (348, 116, 396, 164), (624, 408)),
    ("AreaMap_hr1", (291, 180, 341, 216), (676, 408)),
    ("AreaMap_hr1", (404, 2, 476, 79), (730, 408)),
    ("NaviMap_hr1", (577, 357, 621, 403), (806, 408)),
    ("NaviMap_hr1", (709, 245, 761, 299), (880, 432)),
    ("NaviMap_hr1", (813, 354, 859, 404), (936, 432)),
    ("AreaMap_hr1", (346, 227, 492, 283), (312, 456)),
    ("AreaMap_hr1", (486, 6, 498, 179), (1010, 0)),
    ("AreaMap_hr1", (588, 8, 692, 106), (900, 200)),
    ("060561", (0, 6, 64, 60), (806, 457)),
    ("060446", (0, 0, 64, 64), (852, 304)),
    ("060447", (0, 0, 64, 64), (924, 304)),
    ("CircleButtons_hr1", (168, 56, 224, 112), (640, 200)),
    ("NaviMap_hr1", (708, 200, 748, 232), (712, 252)),
    ("NaviMap_hr1", (804, 200, 844, 232), (756, 252)),
    ("060421", (16, 16, 48, 48), (964, 104)),
    ("060403", (16, 16, 48, 48), (964, 144)),
    ("NaviMap_hr1", (852, 248, 892, 280), (804, 252)),
    ("060414", (8, 8, 56, 56), (856, 376)),
    ("060428", (8, 8, 56, 56), (912, 376)),
    ("060442", (20, 16, 48, 48), (968, 376)),
]
PALE = [
    ((964, 104, 996, 136), (860, 252)),
    ((964, 144, 996, 176), (640, 257)),
]
PALE_WEIGHTS = (0.299, 0.587, 0.114)
PALE_GAIN = 1.28
RING_BOX = (0, 0, 344, 347)
RING_BACK = ("NaviMap_hr1", (356, 0, 700, 347))
RING_SHIFT = (1.45, -0.6)
RIM_BOX = (348, 0, 624, 279)
RIM_CORNER = (44, 46)
RIM_CORNER_AT = (0, 464)
RIM_PLAIN_ROW = 100
RIM_GOLD = 25
NORTH_BOX = (808, 40, 854, 97)
NORTH_GAIN = (0.81, 0.85, 0.55)
NORTH_LIFT = (35, -58, -49)
SHADE_AT = (708, 206)
SHADE_SIZE = (152, 38)
SHADE_WIDE = 244.0
SHADE_REACH = (80.0, 10.5)
SHADE_BLUR = (14.0, 2.2)
SHADE_TAPER = (52.0, 110.0, 0.45)
SHADE_ALPHA = 0.55
BAND_BOX = (900, 200, 1004, 298)
BAND_COLOR = (65, 87, 142)
EDGE_SIZE = (8, 32)
EDGE_LINE = 18
EDGE_LINE_HALF = 1.6
EDGE_SHADE = (0.42, 9.0)
EDGE_GLOW = (0.5, 5.0)
SHINE = {"size": (128, 4), "base": (72, 146, 255, 92), "light": (240, 248, 255, 204)}


def download(path):
    request = urllib.request.Request(SOURCE % path, headers={"User-Agent": "Mozilla/5.0"})
    return Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")


def fetch(name):
    return download(ICON % name if name.isdigit() else ULD % name)


def area_edge():
    width, height = EDGE_SIZE
    row = np.arange(height) + 0.5 - EDGE_LINE
    line = np.clip(EDGE_LINE_HALF + 0.5 - np.abs(row), 0, 1)
    shade = EDGE_SHADE[0] * np.exp(-((row / EDGE_SHADE[1]) ** 2)) * np.clip((row + EDGE_LINE - 0.5) / 4, 0, 1)
    glow = EDGE_GLOW[0] * np.exp(-((row / EDGE_GLOW[1]) ** 2)) * np.clip((height - EDGE_LINE - 0.5 - row) / 4, 0, 1)
    alpha = np.maximum(line, np.where(row < 0, shade, glow))
    out = np.full((height, width, 4), 255.0)
    out[..., 3] = alpha[:, None] * 255
    return Image.fromarray(np.round(out).astype(np.uint8), "RGBA")


def area_shine():
    width, height = SHINE["size"]
    u = np.arange(width) / (width - 1)
    level = ((4 * u * (1 - u)) ** 2)[:, None]
    row = np.array(SHINE["base"]) * (1 - level) + np.array(SHINE["light"]) * level
    return Image.fromarray(np.tile(np.round(row).astype(np.uint8), (height, 1, 1)), "RGBA")


def floor_tone():
    size, disc = FLOOR["size"], FLOOR["disc"]
    y, x = np.mgrid[0:size, 0:size]
    away = np.hypot(x - (size - 1) / 2, y - (size - 1) / 2) * disc / size
    edge = np.clip(FLOOR["reach"] - away, 0, 1)[..., None]
    return Image.fromarray(np.round(255 + (np.array(FLOOR["dim"]) - 255) * edge).astype(np.uint8), "RGB")


def ring_back(sheet):
    pixels = np.asarray(sheet.crop(RING_BACK[1])).astype(np.float64) / 255
    solid = pixels[..., :3] * pixels[..., 3:]
    moved = np.dstack([solid, pixels[..., 3]])
    moved = np.stack([ndimage.shift(moved[..., c], (RING_SHIFT[1], RING_SHIFT[0]), order=1) for c in range(4)], axis=-1)
    moved[..., :3] /= np.maximum(moved[..., 3:], 1e-9)
    return Image.fromarray(np.round(np.clip(moved, 0, 1) * 255).astype(np.uint8), "RGBA")


def rim_corner(rim):
    pixels = np.asarray(rim).astype(np.float64)
    width, height = RIM_CORNER
    corner = pixels[:height, :width]
    gold = (corner[..., 0] - corner[..., 2] > RIM_GOLD) & (corner[..., 3] > 200)
    regions, _ = ndimage.label(~gold)
    inside = regions == regions[-1, -1]
    row = pixels[RIM_PLAIN_ROW]
    edge = np.nonzero((row[:width, 0] - row[:width, 2] > RIM_GOLD) & (row[:width, 3] > 200))[0][-1]
    reach = np.minimum(edge + np.round(ndimage.distance_transform_edt(inside)).astype(int), width - 1)
    return Image.fromarray(np.where(inside[..., None], row[reach], corner).astype(np.uint8), "RGBA")


def north(letter):
    pixels = np.asarray(letter).astype(np.float64)
    pixels[..., :3] = np.clip(pixels[..., :3] * NORTH_GAIN + NORTH_LIFT, 0, 255)
    return Image.fromarray(np.round(pixels).astype(np.uint8), "RGBA")


def pale(icon):
    pixels = np.asarray(icon).astype(np.float64)
    light = np.clip(pixels[..., :3] @ np.array(PALE_WEIGHTS) * PALE_GAIN, 0, 255)
    return Image.fromarray(np.round(np.dstack([light, light, light, pixels[..., 3]])).astype(np.uint8), "RGBA")


def text_shade():
    width, height = SHADE_SIZE
    x = np.abs((np.arange(width) + 0.5) * SHADE_WIDE / width - SHADE_WIDE / 2)
    y = np.abs(np.arange(height) + 0.5 - height / 2)[:, None]
    first, last, drop = SHADE_TAPER
    t = np.clip((x - first) / (last - first), 0.0, 1.0)
    reach = SHADE_REACH[1] * (1.0 - drop * t * t * (3.0 - 2.0 * t))
    alpha = SHADE_ALPHA * special.ndtr((reach - y) / SHADE_BLUR[1]) * special.ndtr((SHADE_REACH[0] - x) / SHADE_BLUR[0])
    out = np.zeros((height, width, 4))
    out[..., 3] = np.round(alpha * 255)
    return Image.fromarray(out.astype(np.uint8), "RGBA")


def smooth_gold(colors, votes, wanted):
    seen = votes > 0
    at, trusted = np.argwhere(seen), votes[seen] > 1
    for _ in range(TOOL_SHEEN["passes"]):
        surface = interpolate.RBFInterpolator(at[trusted], colors[seen][trusted], smoothing=TOOL_SHEEN["smooth"])
        trusted = np.abs(surface(at) - colors[seen]).max(axis=-1) < TOOL_SHEEN["off"]
    out = np.zeros(colors.shape)
    out[wanted] = surface(np.argwhere(wanted))
    return out


def plain_tool(sheet):
    tiles = np.stack([np.asarray(sheet.crop((x, y, x + TOOL_SIZE, y + TOOL_SIZE))).astype(np.float64) for x, y in TOOL_TILES])
    colors, alpha = tiles[..., :3], tiles[-1, ..., 3]
    solid = alpha == 255
    square = np.ones((3, 3))
    core = ndimage.binary_erosion(solid, square, iterations=TOOL_GLYPH["rim"])
    glyphs = (colors.mean(axis=-1) < TOOL_GLYPH["dark"]) & core
    clear = np.stack([~ndimage.binary_dilation(glyph, square, iterations=TOOL_GLYPH["grow"]) for glyph in glyphs]) & core

    turned = np.concatenate([colors, colors[:, ::-1, ::-1]])
    clear = np.concatenate([clear, clear[:, ::-1, ::-1]])
    same = np.abs(turned[:, None] - turned[None]).max(axis=-1) <= TOOL_SHEEN["same"]
    votes = (same & clear[None] & clear[:, None]).sum(axis=1)
    agreed = np.take_along_axis(turned, votes.argmax(axis=0)[None, ..., None], axis=0)[0]
    gold = smooth_gold(agreed, votes.max(axis=0), solid)

    rim = TOOL_GLYPH["rim"]
    inner = np.clip(ndimage.distance_transform_edt(solid) - rim, 0, rim)[..., None] / rim
    return np.dstack([np.median(colors, axis=0) * (1 - inner) + gold * inner, alpha])


def journal_mark(icon):
    pixels = np.asarray(icon).astype(np.float64)
    first, width = JOURNAL_GOLD
    gold = np.clip((pixels[..., 1] / np.maximum(pixels[..., 0], 1) - first) / width, 0, 1)
    parts, count = ndimage.label(gold > 0.5)
    largest = np.argsort(ndimage.sum(gold > 0.5, parts, range(1, count + 1)))[-2:] + 1
    gold *= ndimage.binary_dilation(np.isin(parts, largest), iterations=2)

    mark = Image.fromarray(np.round(gold * 255).astype(np.uint8))
    mark = mark.crop(mark.point(lambda value: 255 if value > 127 else 0).getbbox())
    mark = mark.resize((round(mark.width * JOURNAL_HEIGHT / mark.height), JOURNAL_HEIGHT), Image.LANCZOS)
    cell = Image.new("L", (TOOL_SIZE, TOOL_SIZE))
    cell.paste(mark, ((TOOL_SIZE - mark.width) // 2, (TOOL_SIZE - mark.height) // 2))
    return np.asarray(cell).astype(np.float64) / 255


def engraved(tile, mark):
    face = tile[..., :3].copy()
    for shift, gain in ENGRAVED.items():
        face *= (gain ** np.roll(mark, shift, (0, 1)))[..., None]
    deepest, fall, edge = INK
    ink = np.clip(deepest - fall * ndimage.distance_transform_edt(mark > 0.5), 0, edge)[..., None]
    face = face * (1 - mark[..., None]) + ink * mark[..., None]
    return Image.fromarray(np.round(np.clip(np.dstack([face, tile[..., 3]]), 0, 255)).astype(np.uint8), "RGBA")


def bake(out_path):
    sheets = {}
    atlas = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    for name, box, at in PIECES:
        if name not in sheets:
            sheets[name] = fetch(name)
        atlas.paste(sheets[name].crop(box), at)
    rings = ring_back(sheets[RING_BACK[0]])
    rings.alpha_composite(atlas.crop(RING_BOX))
    atlas.paste(rings, RING_BOX)
    atlas.paste(rim_corner(atlas.crop(RIM_BOX)), RIM_CORNER_AT)
    atlas.paste(north(atlas.crop(NORTH_BOX)), NORTH_BOX)
    atlas.paste(text_shade(), SHADE_AT)
    for box, at in PALE:
        atlas.paste(pale(atlas.crop(box)), at)
    for index, number in enumerate(COMMANDS):
        icon = download(COMMAND % number).resize((COMMAND_SIZE, COMMAND_SIZE), Image.LANCZOS)
        atlas.paste(icon, (COMMAND_AT[0] + index * COMMAND_STEP, COMMAND_AT[1]))
    atlas.paste(engraved(plain_tool(sheets["AreaMap_hr1"]), journal_mark(download(COMMAND % JOURNAL))), JOURNAL_AT)
    band = Image.new("RGBA", (BAND_BOX[2] - BAND_BOX[0], BAND_BOX[3] - BAND_BOX[1]), BAND_COLOR)
    band.putalpha(atlas.crop(BAND_BOX).getchannel("A"))
    atlas.paste(band, BAND_BOX)
    atlas.save(out_path, compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
    area_edge().save(Path(sys.argv[1]).parent / "AreaEdge.tga")
    area_shine().save(Path(sys.argv[1]).parent / "AreaShine.tga")
    folder = Path(sys.argv[1]).parent
    floor_tone().save(folder / "MapFloor.tga", compression="tga_rle")
