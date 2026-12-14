import os
import sys
import urllib.request
from io import BytesIO

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ULD = "https://v2.xivapi.com/api/asset?path=ui/uld/%s_hr1.tex&format=png"
ICON = "https://v2.xivapi.com/api/asset?path=ui/icon/000000/%06d_hr1.tex&format=png"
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
]
ATLAS = (512, 256)
BACKDROP = (208, 144, 128, 48)
BACKDROP_PAD = 6
BACKDROP_BLUR = 5
SECTIONS = [41, 42, 43, 44, 36, 39, 51, 31, 28]
SECTION = 80
SECTION_ATLAS = (256, 256)


def fetch(url):
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    return Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")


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


def bake(media):
    out = os.path.join(media, "Textures", "Window")
    os.makedirs(out, exist_ok=True)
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
    atlas.save(os.path.join(out, "Parts.tga"), compression="tga_rle")
    sheet = Image.new("RGBA", SECTION_ATLAS, (0, 0, 0, 0))
    for index, number in enumerate(SECTIONS):
        icon = fetch(ICON % number)
        assert icon.size == (SECTION, SECTION), (number, icon.size)
        sheet.alpha_composite(icon, ((index % 3) * SECTION, (index // 3) * SECTION))
    sheet.save(os.path.join(out, "Sections.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
