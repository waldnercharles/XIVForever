import os
import sys
import urllib.request
from io import BytesIO

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from npc_art import premultiplied, sharpen, shrink, straight, write_blp
from shape_art import FRAME_CELL, FRAME_RADIUS, FRAME_RECT, MASK_SIZE, rounded

ULD = "https://v2.xivapi.com/api/asset?path=ui/uld/%s_hr1.tex&format=png"
FONT = "https://v2.xivapi.com/api/asset?path=common/font/font%d.tex&format=png"
ICON = "https://v2.xivapi.com/api/asset?path=ui/icon/%03d000/%06d_hr1.tex&format=png"
WOW = "https://wago.tools/api/casc/%d"
PIECES = ("Corner", "H", "V", "HV")
TILES = [
    ("WindowTop", "H", (0, 0, 64, 128)),
    ("WindowBottom", "H", (0, 128, 64, 64)),
    ("WindowLeft", "V", (0, 0, 32, 64)),
    ("WindowRight", "V", (32, 0, 32, 64)),
    ("WindowFill", "HV", (0, 0, 64, 64)),
]
CORNERS = [
    ((0, 0, 32, 128), (0, 0)),
    ((32, 0, 32, 128), (32, 0)),
    ((0, 128, 32, 64), (64, 0)),
    ((32, 128, 32, 64), (96, 0)),
]
PARTS = [
    ("WindowA_Button", (0, 0, 56, 56), (64, 64)),
    ("IconA_Frame", (0, 0, 96, 96), (128, 0)),
    ("IconA_Frame", (480, 0, 144, 144), (224, 0)),
    ("BgParts", (68, 76, 52, 48), (368, 0)),
    ("WindowA_Line", (0, 0, 64, 8), (368, 48)),
    ("ButtonA", (0, 0, 200, 56), (0, 144)),
    ("WindowA_Button", (90, 0, 28, 28), (440, 0)),
    ("Inventory", (0, 436, 44, 44), (440, 52)),
    ("Inventory", (44, 436, 44, 44), (440, 98)),
    ("NumericStepperB", (0, 0, 56, 56), (0, 200)),
    ("NumericStepperB", (56, 0, 56, 56), (60, 200)),
    ("NumericStepperB", (112, 0, 48, 48), (120, 200)),
]
ATLAS = (512, 256)
SYMBOLS = [60105, 60172, 60151, 60143, 60147, 60121, 60157, 60148, 60152, 60139, 60138, 60146]
SYMBOL = 32
SYMBOL_AT = (344, 144)
SYMBOL_COLUMNS = 5
SYMBOL_EDGE = 5
SYMBOL_DARK = 50
SYMBOL_LIGHT = 120
SYMBOL_SHADE = 0.8
ITEM_PARTS = [
    ("DragTargetA", (0, 0, 88, 88), (0, 0)),
    ("CircleButtons", (112, 0, 56, 56), (192, 0)),
    ("Inventory", (248, 176, 32, 32), (192, 60)),
    ("TextInputA", (48, 0, 48, 48), (0, 92)),
    ("TextInputA", (0, 0, 48, 48), (52, 92)),
    ("Inventory", (0, 384, 102, 52), (0, 142)),
    ("OperationGuide", (0, 0, 120, 56), (0, 198)),
    ("CircleButtons", (0, 0, 56, 56), (124, 112)),
    ("ToolTipS", (0, 0, 64, 48), (184, 112)),
    ("CircleButtons", (168, 56, 56, 56), (124, 172)),
    ("Repair", (96, 0, 24, 24), (184, 164)),
    ("ListB", (0, 0, 64, 64), (188, 190)),
]
ITEM_ATLAS = (256, 256)
RING_AT = (92, 0)
RING_WIDTH = 4
RING_RADIUS = 9
GIL = (7, (134, 754, 22, 48), (228, 60))
BACKDROP = (208, 144, 128, 48)
BACKDROP_PAD = 6
BACKDROP_BLUR = 5
SECTIONS = [41, 42, 43, 44, 36, 39, 51, 31, 28]
SECTION = 80
SECTION_ATLAS = (256, 256)
TOOLS = [106, 1621, 64210, 64207]
TOOL = 64
TOOL_SHARPEN = 1.0
ROW_SHEET = 128
PAPER = (976, 512)
PAPER_CAPS = (88, 88, 48, 56)
PAPER_SHEET = (1024, 512)
STAMP = 96
STAMP_PITCH = 100
STAMPS = [(0, 0), (96, 0), (192, 0), (0, 96), (192, 96)]
LETTER = 64
LETTER_PITCH = 66
LETTERS = [(0, 0), (64, 0), (128, 0), (192, 0), (64, 64), (128, 64), (192, 64)]
MAIL_SHEET = (512, 256)
POST_SHEET = (512, 128)
POST_BAND = ("Journal_Separator", 48, 384, 32)
POST_PARTS = [
    ("CircleButtons", (0, 56, 56, 56), (0, 50)),
    ("CircleButtons", (56, 112, 56, 56), (58, 50)),
    ("CircleButtons", (56, 0, 56, 56), (116, 50)),
    ("CircleButtons", (56, 168, 56, 56), (174, 50)),
    ("LetterList2", (16, 0, 32, 32), (232, 50)),
    ("LetterList2", (48, 0, 32, 32), (266, 50)),
    ("LetterList2", (80, 0, 32, 32), (300, 50)),
    ("LetterList2", (16, 32, 40, 40), (334, 50)),
    ("LetterHistory", (0, 0, 56, 40), (376, 50)),
    ("LetterHistory", (56, 0, 56, 40), (434, 50)),
    ("LetterHistory", (112, 0, 40, 40), (232, 86)),
    ("LetterHistory", (152, 0, 40, 40), (274, 86)),
]
DEAL_SHEET = (512, 256)
DEAL_PARTS = [
    ("NeedGreed", (0, 64, 128, 128), (0, 0)),
    ("NeedGreed", (128, 64, 128, 128), (128, 0)),
    ("NeedGreed", (256, 128, 80, 80), (256, 0)),
    ("NeedGreed", (0, 192, 128, 64), (336, 0)),
    ("NeedGreed", (256, 64, 128, 32), (336, 64)),
    ("NeedGreed", (256, 96, 128, 32), (336, 96)),
    ("NeedGreed", (256, 208, 44, 36), (256, 82)),
    ("Trade", (64, 0, 72, 64), (0, 128)),
]
NEVER = ("ToggleButtonSwitchIcon", (56, 0, 56, 48), (80, 128))
CROSS = ("ContentsFinder", (1, 96, 62, 62), (144, 128), 44)
DASH = (0, 14, 12, 16)
DASH_SIZE = 16
CHARACTER_SHEET = (512, 512)
CHARACTER_PARTS = [
    ("Character", (48, 48, 48, 48), (0, 0)),
    ("Character", (96, 48, 48, 48), (48, 0)),
    ("Character", (144, 48, 48, 48), (96, 0)),
    ("Character", (192, 48, 48, 48), (144, 0)),
    ("Character", (240, 48, 48, 48), (192, 0)),
    ("Character", (192, 96, 48, 48), (240, 0)),
    ("Character", (352, 272, 48, 48), (288, 0)),
    ("Character", (0, 144, 448, 64), (0, 48)),
    ("Character", (0, 208, 320, 64), (0, 112)),
    ("Character", (384, 208, 64, 64), (320, 112)),
    ("Character", (288, 0, 192, 24), (0, 176)),
    ("Character", (296, 24, 176, 80), (0, 204)),
    ("Character", (480, 0, 32, 192), (448, 48)),
    ("BgParts", (122, 74, 32, 32), (192, 176)),
    ("BgParts", (2, 66, 64, 64), (228, 176)),
    ("BgParts", (2, 2, 64, 64), (296, 176)),
    ("PreviewA", (0, 0, 72, 72), (364, 176)),
    ("CircleButtons", (96, 272, 48, 48), (336, 0)),
    ("CharacterGearSet", (0, 0, 64, 64), (0, 288)),
    ("CharacterGearSet", (64, 0, 64, 64), (64, 288)),
    ("CharacterGearSet", (0, 64, 64, 64), (128, 288)),
    ("GearSetList", (6, 56, 50, 56), (320, 288)),
    ("GearSetList", (56, 56, 56, 56), (376, 288)),
    ("CircleButtons", (48, 224, 48, 48), (432, 288)),
    ("CircleButtons", (192, 272, 48, 48), (0, 352)),
    ("CharacterTitle", (96, 56, 40, 32), (48, 352)),
    ("Character", (480, 192, 32, 16), (96, 352)),
    ("Character", (256, 320, 24, 24), (132, 352)),
    ("Character", (288, 104, 168, 16), (160, 352)),
    ("Character", (288, 120, 168, 16), (160, 368)),
    ("ListItemB", (0, 48, 96, 56), (0, 400)),
    ("ListItemB", (0, 0, 48, 48), (96, 400)),
    ("ListItemB", (48, 0, 48, 48), (144, 400)),
    ("CharacterGearSet", (128, 0, 64, 64), (192, 400)),
    ("CharacterBestEquipment", (0, 0, 72, 48), (260, 400)),
]
KINDS = {"size": 40, "pitch": 42, "row": 12, "at": ((0, 466), (336, 400)),
         "icons": (60102, 60110, 60105, 60124, 60132, None, 60125, 60126, 60134, 60129, 60131, 60128, 60130, 60135, 60133)}
ROLES = {"size": 40, "icons": ((62581, (332, 355)), (62582, (374, 355)), (62584, (416, 355)), (62586, (458, 355)), (62587, (462, 400)))}
PADS = {"from": 60126, "clear": (60110, 60124, 60132, 60126, 60134, 60129, 60131, 60128, 60130, 60135, 60133), "ink": (32, 33, 35), "grow": 1.5,
        "rows": (9, 22), "body": 14, "sides": (((4, 14), (4, 11), 4), ((25, 35), (28, 35), 21)), "top": 10}
PALE = (("Character", (480, 192, 32, 16)), (96, 372))
BLANK = ("CharacterGearSet", (0, 0, 64, 64), 12, (16, 48))
GLYPH_INK = (216, 198, 168)
PERSON = (("Character", (48, 48, 48, 48)), (192, 288), (8, 6))
GLYPHS = {"first": 62001, "count": 43, "size": 56, "across": 9, "sheet": (512, 512)}
SPELL_SHEET = (128, 128)
SPELL_TILE = ("ActionMenu2", (0, 0, 56, 56), (0, 0))
SPELL_ARROW = ("ActionMenu", (56, 80, 26, 48), (12, 60))
SPELL_WALL = ("WindowA_Line", (0, 0, 64, 8), (0, 60))
SPELL_BAR = ("BgParts", (2, 130, 64, 64), 12, 100, (60, 0))
TALENT_SHEET = (128, 64)
TALENT_SPARK = ((56, 120, 48, 48), (8, 10))
TALENT_LINE = (4636998, (16, 128), (0, 55, 16, 16))
TALENT_HEAD = (4556093, (2048, 1024), (953, 148, 28, 24))
TALENT_LINK = {"head": (60, 0), "shaft": (60, 34), "head across": (94, 2), "shaft across": (100, 34)}
TALENT_FADE = {"size": 256, "width": 882, "height": 460, "left": 16, "right": 16, "top": 34, "bottom": 26}
CHOCOBO = (62144, 0.13, 46, (256, 288), (9, 7))


def fetch(url):
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    return Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")


def icon(number):
    return fetch(ICON % (number // 1000, number))


def wow(file, size, box):
    request = urllib.request.Request(WOW % file, headers={"User-Agent": "Mozilla/5.0"})
    pixels = urllib.request.urlopen(request).read()[-size[0] * size[1] * 4:]
    return crop(Image.frombytes("RGBA", size, pixels, "raw", "BGRA"), box)


def over(below, above):
    b = np.asarray(below).astype(np.float64) / 255
    a = np.asarray(above).astype(np.float64) / 255
    alpha = a[:, :, 3:4] + b[:, :, 3:4] * (1 - a[:, :, 3:4])
    rgb = a[:, :, :3] * a[:, :, 3:4] + b[:, :, :3] * b[:, :, 3:4] * (1 - a[:, :, 3:4])
    rgb = rgb / np.where(alpha > 0, alpha, 1)
    out = np.concatenate([rgb, alpha], axis=2)
    return Image.fromarray((np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")


def crop(image, box):
    x, y, w, h = box
    return image.crop((x, y, x + w, y + h))


def backdrop():
    x, y, w, h = BACKDROP
    mask = Image.new("L", (w * 4, h * 4), 0)
    pad = BACKDROP_PAD * 4
    ImageDraw.Draw(mask).rounded_rectangle((pad, pad, w * 4 - pad, h * 4 - pad), radius=(h * 4 - 2 * pad) / 2, fill=255)
    mask = mask.resize((w, h), Image.LANCZOS).filter(ImageFilter.GaussianBlur(BACKDROP_BLUR / 2))
    pill = Image.new("RGBA", (w, h), (255, 255, 255, 0))
    pill.putalpha(mask)
    return pill


def symbol(tile):
    pixels = np.asarray(tile).astype(np.float64)
    ink = np.clip((SYMBOL_LIGHT - pixels[:, :, :3].max(axis=2)) / (SYMBOL_LIGHT - SYMBOL_DARK), 0, 1)
    ink[pixels[:, :, 3] < 250] = 0
    e = SYMBOL_EDGE
    inner = np.zeros_like(ink)
    inner[e:-e, e:-e] = ink[e:-e, e:-e]

    mask = Image.fromarray((inner * 255 + 0.5).astype(np.uint8), "L")
    shade = Image.new("L", tile.size, 0)
    shade.paste(mask, (1, 1))
    shade = shade.filter(ImageFilter.GaussianBlur(0.7)).point(lambda a: round(a * SYMBOL_SHADE))

    below = Image.new("RGBA", tile.size, (0, 0, 0, 0))
    below.putalpha(shade)
    above = Image.new("RGBA", tile.size, (255, 255, 255, 0))
    above.putalpha(mask)
    trim = (tile.width - SYMBOL) // 2
    return crop(over(below, above), (trim, trim, SYMBOL, SYMBOL))


def ring(tile):
    scale = 8
    shape = tile.getchannel("A").point(lambda a: 255 if a > 200 else 0)
    left, top, right, bottom = shape.getbbox()
    mask = Image.new("L", (tile.width * scale, tile.height * scale), 0)
    draw = ImageDraw.Draw(mask)
    for inset, fill in ((0, 255), (RING_WIDTH, 0)):
        box = [(left + inset) * scale, (top + inset) * scale, (right - inset) * scale - 1, (bottom - inset) * scale - 1]
        draw.rounded_rectangle(box, radius=(RING_RADIUS - inset) * scale, fill=fill)
    out = Image.new("RGBA", tile.size, (255, 255, 255, 0))
    out.putalpha(mask.resize(tile.size, Image.LANCZOS))
    return out


def gil():
    index, box, _ = GIL
    red = crop(fetch(FONT % index), box).getchannel("R")
    out = Image.new("RGBA", red.size, (255, 255, 255, 0))
    out.putalpha(red)
    return out


def items(out):
    atlas = Image.new("RGBA", ITEM_ATLAS, (0, 0, 0, 0))
    for name, box, at in ITEM_PARTS:
        atlas.alpha_composite(crop(fetch(ULD % name), box), at)
    atlas.alpha_composite(ring(crop(fetch(ULD % "IconA_Frame"), (0, 0, 96, 96))), RING_AT)
    atlas.alpha_composite(gil(), GIL[2])
    atlas.save(os.path.join(out, "Items.tga"), compression="tga_rle")


def tools(out):
    icons = [premultiplied(icon(number)) for number in TOOLS]
    levels = []
    cell = TOOL
    while cell > 0:
        arts = [shrink(pixels, cell) for pixels in icons]
        if cell < TOOL:
            arts = [sharpen(art, TOOL_SHARPEN) for art in arts]
        levels.append(np.concatenate([straight(art) for art in arts], axis=1))
        cell //= 2
    while levels[-1].shape[1] > 1:
        levels.append(np.zeros((1, levels[-1].shape[1] // 2, 4), np.uint8))
    write_blp(os.path.join(out, "Tools.blp"), levels)


def halved(pixels):
    size = pixels.shape[0]
    levels = []
    while size > 0:
        levels.append(straight(shrink(pixels, size)))
        size //= 2
    return levels


def rows(out):
    sheet = Image.new("RGBA", (ROW_SHEET, ROW_SHEET), (0, 0, 0, 0))
    sheet.alpha_composite(crop(fetch(ULD % "IconA_Frame"), (0, 0, FRAME_CELL, FRAME_CELL)), (0, 0))
    write_blp(os.path.join(out, "RowFrame.blp"), halved(premultiplied(sheet)))

    cover = np.zeros((MASK_SIZE, MASK_SIZE, 4), np.float32)
    cover[...] = rounded(MASK_SIZE, FRAME_CELL, FRAME_RECT, FRAME_RADIUS, 1.0)[..., None] * 255
    write_blp(os.path.join(out, "RowMask.blp"), halved(cover))


def tile(sheet, piece, box):
    x, y, width, height = box
    for down in range(0, height, piece.height):
        for across in range(0, width, piece.width):
            sheet.paste(piece.crop((0, 0, min(piece.width, width - across), min(piece.height, height - down))), (x + across, y + down))


def paper(out):
    sheet = Image.new("RGBA", PAPER_SHEET, (0, 0, 0, 0))
    left, right, top, bottom = PAPER_CAPS
    columns = [("L", 0, left), ("C", left, PAPER[0] - left - right), ("R", PAPER[0] - right, right)]
    rows = [("T", 0, top), ("C", top, PAPER[1] - top - bottom), ("B", PAPER[1] - bottom, bottom)]
    names = {"TC": "CT"}
    for down, y, height in rows:
        for across, x, width in columns:
            name = names.get(down + across, down + across)
            tile(sheet, fetch(ULD % ("LetterViewer_BgTiling_" + name)), (x, y, width, height))
    sheet.save(os.path.join(out, "Paper.tga"), compression="tga_rle")


def mail(out):
    sheet = Image.new("RGBA", MAIL_SHEET, (0, 0, 0, 0))
    stamps, letters = fetch(ULD % "LetterViewer"), fetch(ULD % "LetterList3")
    for index, at in enumerate(STAMPS):
        sheet.alpha_composite(crop(stamps, at + (STAMP, STAMP)), (index * STAMP_PITCH, 0))
    for index, at in enumerate(LETTERS):
        sheet.alpha_composite(crop(letters, at + (LETTER, LETTER)), (index * LETTER_PITCH, STAMP_PITCH))
    sheet.save(os.path.join(out, "Mail.tga"), compression="tga_rle")


def post(out):
    sheet = Image.new("RGBA", POST_SHEET, (0, 0, 0, 0))
    name, left, middle, right = POST_BAND
    band = fetch(ULD % name)
    room = band.width - left - right
    sheet.paste(crop(band, (0, 0, left, band.height)), (0, 0))
    sheet.paste(crop(band, (left, 0, room, band.height)).resize((middle, band.height), Image.BOX), (left, 0))
    sheet.paste(crop(band, (band.width - right, 0, right, band.height)), (left + middle, 0))
    for source, box, at in POST_PARTS:
        sheet.alpha_composite(crop(fetch(ULD % source), box), at)
    sheet.save(os.path.join(out, "MailList.tga"), compression="tga_rle")


def whitened(art):
    white = Image.new("RGBA", art.size, (255, 255, 255, 0))
    white.putalpha(art.getchannel("A"))
    return white


def shrunk(art, size):
    pixels = np.asarray(art).astype(np.float32)
    pixels[..., :3] *= pixels[..., 3:] / 255
    layers = [Image.fromarray(pixels[..., index]).resize((size, size), Image.LANCZOS) for index in range(4)]
    small = np.clip(np.stack([np.asarray(layer) for layer in layers], axis=-1), 0, 255)
    return Image.fromarray(straight(small))


def deals(out):
    sheet = Image.new("RGBA", DEAL_SHEET, (0, 0, 0, 0))
    for source, box, at in DEAL_PARTS:
        sheet.alpha_composite(crop(fetch(ULD % source), box), at)
    source, box, at = NEVER
    sheet.alpha_composite(whitened(crop(fetch(ULD % source), box)), at)
    source, box, at, size = CROSS
    sheet.alpha_composite(shrunk(crop(fetch(ULD % source), box), size), at)
    sheet.save(os.path.join(out, "Deals.tga"), compression="tga_rle")


def blank():
    source, box, column, (left, right) = BLANK
    pixels = np.asarray(crop(fetch(ULD % source), box)).copy()
    pixels[:, left - 4:right + 4] = pixels[:, column:column + 1]
    return Image.fromarray(pixels)


def inked(alpha):
    glyph = np.zeros(alpha.shape + (4,), np.float32)
    glyph[..., :3] = GLYPH_INK
    glyph[..., 3] = np.clip(alpha, 0, 1) * 255
    return Image.fromarray(glyph.astype(np.uint8))


def chocobo():
    number, margin, size, _, _ = CHOCOBO
    whole = icon(number)
    edge = round(whole.width * margin)
    art = np.asarray(crop(whole, (edge, edge, whole.width - 2 * edge, whole.height - 2 * edge))).astype(np.float32)
    red, green, blue = art[..., 0], art[..., 1], art[..., 2]
    alpha = np.maximum((blue - 80) / 40, (red - green - 14) / 14)
    return shrunk(inked(alpha), size)


def person():
    (source, box), _, _ = PERSON
    art = np.asarray(crop(fetch(ULD % source), box)).astype(np.float32)
    return inked((art[..., :3].max(axis=-1) - 24) / 40 * art[..., 3] / 255)


def pale():
    (source, box), _ = PALE
    art = np.asarray(crop(fetch(ULD % source), box)).astype(np.float32)
    light = art[..., :3].max(axis=-1)
    art[..., :3] = np.repeat((light / light[art[..., 3] > 0].max() * 255)[..., None], 3, axis=-1)
    return Image.fromarray(np.clip(art, 0, 255).astype(np.uint8), "RGBA")


def lettered(glyph, offset):
    tile = blank()
    tile.alpha_composite(glyph, offset)
    return tile


def bare_tile(icons):
    size = KINDS["size"]
    y, x = np.mgrid[0:size, 0:size]
    u, v = (x - 19.5) / 20, (y - 19.5) / 20
    basis = np.stack([np.ones_like(u), u, v, u * u, u * v, v * v, v ** 3], -1)
    inside = (x >= 5) & (x <= 34) & (y >= 5) & (y <= 33)
    light = (icons[..., 0] > 120) & (icons[..., 0] < 215) & inside
    points = np.concatenate([basis[part] for part in light])
    tile = np.sort(icons, axis=0)[len(icons) // 2]
    for channel in range(3):
        values = np.concatenate([icon[..., channel][part] for icon, part in zip(icons, light)])
        tile[..., channel] = np.where(inside, basis @ np.linalg.lstsq(points, values, rcond=None)[0], tile[..., channel])
    return Image.fromarray(np.clip(tile, 0, 255).astype(np.uint8), "RGBA")


def shoulders():
    tile = bare_tile(np.stack([np.asarray(icon(number)).astype(np.float64) for number in PADS["clear"]]))
    dark = np.clip((150 - np.asarray(icon(PADS["from"])).astype(np.float64)[..., 0]) / 110, 0, 1)
    top, bottom = PADS["rows"]
    for whole, below, at in PADS["sides"]:
        part = np.zeros((bottom - top, whole[1] - whole[0], 4))
        part[..., :3] = PADS["ink"]
        for row in range(top, bottom):
            left, right = below if row >= PADS["body"] else whole
            part[row - top, left - whole[0]:right - whole[0], 3] = dark[row, left:right] * 255
        size = [round(side * PADS["grow"]) for side in (whole[1] - whole[0], bottom - top)]
        tile.alpha_composite(Image.fromarray(part.astype(np.uint8), "RGBA").resize(size, Image.BICUBIC), (at, PADS["top"]))
    return tile


def kinds(sheet):
    for index, number in enumerate(KINDS["icons"]):
        x, y = KINDS["at"][index // KINDS["row"]]
        sheet.alpha_composite(icon(number) if number else shoulders(), (x + index % KINDS["row"] * KINDS["pitch"], y))
    for number, at in ROLES["icons"]:
        sheet.alpha_composite(icon(number).resize((ROLES["size"], ROLES["size"]), Image.LANCZOS), at)


def character(out):
    sheet = Image.new("RGBA", CHARACTER_SHEET, (0, 0, 0, 0))
    for source, box, at in CHARACTER_PARTS:
        sheet.alpha_composite(crop(fetch(ULD % source), box), at)
    sheet.alpha_composite(pale(), PALE[1])
    sheet.alpha_composite(lettered(person(), PERSON[2]), PERSON[1])
    sheet.alpha_composite(lettered(chocobo(), CHOCOBO[4]), CHOCOBO[3])
    kinds(sheet)
    sheet.save(os.path.join(out, "Character.tga"), compression="tga_rle")


def glyphs(out):
    sheet = Image.new("RGBA", GLYPHS["sheet"], (0, 0, 0, 0))
    size, across = GLYPHS["size"], GLYPHS["across"]
    for index in range(GLYPHS["count"]):
        glyph = icon(GLYPHS["first"] + index)
        assert glyph.size == (size, size), index
        sheet.alpha_composite(glyph, (index % across * size, index // across * size))
    sheet.save(os.path.join(out, "Glyphs.tga"), compression="tga_rle")


def spells(out):
    sheet = Image.new("RGBA", SPELL_SHEET, (0, 0, 0, 0))
    for source, box, at in (SPELL_TILE, SPELL_ARROW):
        sheet.paste(crop(fetch(ULD % source), box), at)
    source, box, at = SPELL_WALL
    sheet.paste(crop(fetch(ULD % source), box).transpose(Image.ROTATE_90), at)
    source, box, cap, height, (x, y) = SPELL_BAR
    bar = crop(fetch(ULD % source), box)
    sheet.paste(crop(bar, (0, 0, bar.width, cap)), (x, y))
    sheet.paste(crop(bar, (0, cap, bar.width, bar.height - cap)).resize((bar.width, height - cap), Image.BILINEAR), (x, y + cap))
    sheet.save(os.path.join(out, "Spells.tga"), compression="tga_rle")


def white(image):
    art = np.asarray(image).astype(np.float64)
    art[..., :3] = art[..., :3].max(axis=2, keepdims=True) / art[art[..., 3] == 255][:, :3].max() * 255
    art[art[..., 3] == 0] = 0
    return Image.fromarray(np.round(art).astype(np.uint8))


def arrow():
    line, head = white(wow(*TALENT_LINE)), white(wow(*TALENT_HEAD))
    shaft = Image.new("RGBA", (head.width, line.width), (0, 0, 0, 0))
    shaft.paste(line.transpose(Image.ROTATE_90), ((head.width - line.height) // 2, 0))
    stem = Image.new("RGBA", head.size, (0, 0, 0, 0))
    stem.paste(shaft.crop((0, 0, head.width, head.height // 2)), (0, 0))
    return over(stem, head), shaft


def talents(out):
    sheet, art = Image.new("RGBA", TALENT_SHEET, (0, 0, 0, 0)), fetch(ULD % "Buddy")
    box, at = TALENT_SPARK
    sheet.paste(crop(art, box).transpose(Image.FLIP_TOP_BOTTOM), at)
    head, shaft = arrow()
    long = Image.new("RGBA", (head.width, head.height + 2), (0, 0, 0, 0))
    long.paste(shaft.crop((0, 0, head.width, 2)), (0, 0))
    long.paste(head, (0, 2))
    sheet.paste(long, TALENT_LINK["head"])
    sheet.paste(shaft, TALENT_LINK["shaft"])
    sheet.paste(long.transpose(Image.ROTATE_90), TALENT_LINK["head across"])
    sheet.paste(shaft.transpose(Image.ROTATE_90), TALENT_LINK["shaft across"])
    sheet.save(os.path.join(out, "Talents.tga"), compression="tga_rle")


def ramp(length, near, far):
    at = (np.arange(TALENT_FADE["size"]) + 0.5) / TALENT_FADE["size"] * length
    edge = np.clip(np.minimum(at / near, (length - at) / far), 0, 1)
    return edge * edge * (3 - 2 * edge)


def fade(out):
    F = TALENT_FADE
    alpha = np.outer(ramp(F["height"], F["top"], F["bottom"]), ramp(F["width"], F["left"], F["right"]))
    mask = np.full((F["size"], F["size"], 4), 255, np.uint8)
    mask[..., 3] = np.round(alpha * 255)
    Image.fromarray(mask).save(os.path.join(out, "TalentFade.tga"), compression="tga_rle")


def dashes(out):
    x, y, width, height = DASH
    dash = np.asarray(crop(fetch(ULD % "Lines"), (x, y, width, height))).astype(np.float32)
    dash[..., :3] *= dash[..., 3:] / 255
    row = np.concatenate([dash, dash, dash], axis=1)
    layers = [Image.fromarray(row[..., index]).resize((3 * DASH_SIZE, DASH_SIZE), Image.BICUBIC) for index in range(4)]
    wide = np.clip(np.stack([np.asarray(layer) for layer in layers], axis=-1), 0, 255)
    Image.fromarray(straight(wide[:, DASH_SIZE:2 * DASH_SIZE])).save(os.path.join(out, "Dashes.tga"))


def bake(media):
    out = os.path.join(media, "Textures", "Window")
    os.makedirs(out, exist_ok=True)
    items(out)
    tools(out)
    rows(out)
    paper(out)
    mail(out)
    post(out)
    deals(out)
    character(out)
    glyphs(out)
    spells(out)
    talents(out)
    fade(out)
    dashes(out)
    window = {}
    for piece in PIECES:
        normal = fetch(ULD % ("WindowA_BgNormal_" + piece))
        selected = fetch(ULD % ("WindowA_BgSelected_" + piece))
        assert normal.size == selected.size, piece
        window[piece] = over(normal, selected)
    for name, piece, box in TILES:
        crop(window[piece], box).save(os.path.join(out, name + ".tga"), compression="tga_rle")
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    for box, at in CORNERS:
        atlas.alpha_composite(crop(window["Corner"], box), at)
    sources = {}
    for name, box, at in PARTS:
        if name not in sources:
            sources[name] = fetch(ULD % name)
        atlas.alpha_composite(crop(sources[name], box), at)
    atlas.alpha_composite(backdrop(), BACKDROP[:2])
    for index, number in enumerate(SYMBOLS):
        x = SYMBOL_AT[0] + index % SYMBOL_COLUMNS * SYMBOL
        y = SYMBOL_AT[1] + index // SYMBOL_COLUMNS * SYMBOL
        atlas.alpha_composite(symbol(icon(number)), (x, y))
    atlas.save(os.path.join(out, "Parts.tga"), compression="tga_rle")
    sheet = Image.new("RGBA", SECTION_ATLAS, (0, 0, 0, 0))
    for index, number in enumerate(SECTIONS):
        tile = icon(number)
        assert tile.size == (SECTION, SECTION), (number, tile.size)
        sheet.alpha_composite(tile, ((index % 3) * SECTION, (index // 3) * SECTION))
    sheet.save(os.path.join(out, "Sections.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
