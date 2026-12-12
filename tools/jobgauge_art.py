import os
import sys
import urllib.request
from io import BytesIO

import numpy as np
from PIL import Image, ImageFilter

ASSET = "https://v2.xivapi.com/api/asset?path={}&format=png"
SHEETS = {
    "monk": "ui/uld/JobHudMNK1_hr1.tex",
    "fury": "ui/uld/JobHudMNK0_hr1.tex",
    "ninja": "ui/uld/JobHudNIN1_hr1.tex",
    "diamond": "ui/uld/JobHudSimple_StackA_hr1.tex",
    "chevron": "ui/uld/JobHudSimple_StackB_hr1.tex",
    "limit": "ui/uld/LimitBreak_hr1.tex",
}
PARTS = [
    ("monkFrame", "monk", (11, 9, 328, 249), (0, 0)),
    ("ninjaSwirl", "ninja", (8, 212, 259, 187), (336, 0)),
    ("ninjaDark", "ninja", (8, 8, 259, 187), (600, 0)),
    ("monkOrb", "monk", (430, 2, 73, 78), (0, 256)),
    ("monkGlow", "monk", (345, 2, 83, 79), (80, 256)),
    ("monkClasp", "monk", (40, 300, 100, 100), (168, 256)),
    ("kunai", "ninja", (10, 420, 72, 130), (272, 256)),
    ("kunaiDark", "ninja", (194, 421, 72, 130), (352, 256)),
    ("diamondFrame", "diamond", (0, 0, 64, 64), (528, 256)),
    ("diamondGlow", "diamond", (64, 0, 64, 64), (592, 256)),
    ("chevronFrame", "chevron", (0, 0, 64, 64), (656, 256)),
    ("chevronGlow", "chevron", (64, 0, 64, 64), (720, 256)),
    ("circleFrame", "fury", (284, 342, 51, 51), (791, 266)),
    ("circleGlow", "fury", (80, 400, 28, 28), (866, 274)),
    ("circleFlash", "fury", (283, 407, 38, 38), (925, 269)),
    ("lbFrame", "limit", (0, 0, 328, 40), (432, 336)),
    ("lbTrack", "limit", (36, 44, 256, 16), (432, 384)),
    ("lbFull", "limit", (36, 104, 256, 16), (432, 408)),
    ("monkStreak", "monk", (182, 399, 127, 7), (768, 340)),
    ("monkBloom", "monk", (184, 271, 162, 120), (768, 352)),
]
EXTRUDE = {"lbTrack": 2, "lbFull": 2}
CLASP_CORE = 153
CLASP_REACH = 5
LUMA = (0.299, 0.587, 0.114)
ORB_WHITE = 97
ATLAS = (1024, 1024)
SWEEP = {"sheet": "ninja", "rect": (8, 212, 259, 187), "pivot": (72, 156), "start": -70, "step": 10, "count": 18,
         "gamma": 1.45, "at": (0, 520), "pad": 2}


def fetch(path):
    request = urllib.request.Request(ASSET.format(path), headers={"User-Agent": "Mozilla/5.0"})
    return Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")


def clasp_only(part):
    alpha = part.getchannel("A")
    core = alpha.point(lambda a: 255 if a > CLASP_CORE else 0)
    keep = core.filter(ImageFilter.MaxFilter(CLASP_REACH)).filter(ImageFilter.GaussianBlur(1))
    pixels = np.asarray(part).astype(np.float64)
    pixels[:, :, 3] *= np.asarray(keep).astype(np.float64) / 255
    return Image.fromarray((pixels + 0.5).astype(np.uint8), "RGBA")


def grey_orb(part):
    pixels = np.asarray(part).astype(np.float64)
    luma = pixels[:, :, :3] @ np.array(LUMA)
    white = np.percentile(luma[pixels[:, :, 3] > 127], ORB_WHITE)
    grey = np.clip(luma / white * 255, 0, 255)
    pixels[:, :, 0] = pixels[:, :, 1] = pixels[:, :, 2] = grey
    return Image.fromarray((pixels + 0.5).astype(np.uint8), "RGBA")


def extrude(part, reach):
    pixels = np.pad(np.asarray(part), ((reach, reach), (reach, reach), (0, 0)), mode="edge")
    return Image.fromarray(pixels, "RGBA")


def sweep_slices(sheet):
    x, y, w, h = SWEEP["rect"]
    px, py = SWEEP["pivot"]
    swirl = np.asarray(sheet.crop((x, y, x + w, y + h))).astype(np.float64)
    alpha = (swirl[:, :, 3] / 255) ** SWEEP["gamma"]
    rows, cols = np.mgrid[0:h, 0:w]
    angle = np.degrees(np.arctan2(cols + 0.5 - px, -(rows + 0.5 - py)))
    index = np.floor((angle - SWEEP["start"]) / SWEEP["step"]).astype(int)
    near = (index >= -1) & (index <= SWEEP["count"])
    index = np.clip(index, 0, SWEEP["count"] - 1)
    slices = []
    for i in range(SWEEP["count"]):
        mask = (index == i) & near & (alpha > 0)
        ys, xs = np.nonzero(mask)
        top, left = ys.min(), xs.min()
        bottom, right = ys.max() + 1, xs.max() + 1
        pixels = np.zeros((bottom - top, right - left, 4))
        pixels[:, :, :3] = 255
        pixels[:, :, 3] = alpha[top:bottom, left:right] * mask[top:bottom, left:right] * 255
        slices.append((Image.fromarray((pixels + 0.5).astype(np.uint8), "RGBA"), left, top))
    return slices


def pack_sweep(atlas, slices):
    pad = SWEEP["pad"]
    x0, y = SWEEP["at"]
    x, shelf = x0, 0
    lines = []
    for image, left, top in slices:
        w, h = image.size
        if x + w + pad > ATLAS[0]:
            x, y, shelf = x0, y + shelf + pad, 0
        atlas.alpha_composite(image, (x, y))
        lines.append("    { x = %d, y = %d, w = %d, h = %d, at = { %.1f, %.1f } }," % (x, y, w, h, left + w / 2, top + h / 2))
        x += w + pad
        shelf = max(shelf, h)
    assert y + shelf <= ATLAS[1]
    print("jobGauge.SWEEP_SLICES = {\n" + "\n".join(lines) + "\n}")


def bake(media):
    sheets = {name: fetch(path) for name, path in SHEETS.items()}
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    for name, sheet, (x, y, w, h), at in PARTS:
        part = sheets[sheet].crop((x, y, x + w, y + h))
        if name == "monkClasp":
            part = clasp_only(part)
        if name == "circleGlow":
            part = grey_orb(part)
        reach = EXTRUDE.get(name, 0)
        if reach:
            part = extrude(part, reach)
            at = (at[0] - reach, at[1] - reach)
        atlas.alpha_composite(part, at)
    pack_sweep(atlas, sweep_slices(sheets[SWEEP["sheet"]]))
    atlas.save(os.path.join(media, "Textures", "JobGauge.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
