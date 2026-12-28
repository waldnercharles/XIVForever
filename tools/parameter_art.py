import sys
import urllib.request
from io import BytesIO

import numpy as np
from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path={}&format=png"
GAUGE = "ui/uld/Parameter_Gauge_hr1.tex"
EXP = "ui/uld/Exp_Gauge_hr1.tex"
ICONS = "common/font/fonticon_xinput.tex"

ATLAS = (512, 128)
FRAME = {"box": (2, 4, 318, 40), "at": (0, 0)}
TRACK = {"box": (10, 212, 310, 228), "at": (0, 40)}
GREY_BOX = (12, 92, 308, 108)
HP_AT = (0, 56)
MP_AT = (0, 72)
TP_AT = (0, 88)
GREY_AT = (0, 104)
STRIP = 32
EXP_TRACK = {"box": (18, 4, 46, 26), "at": (320, 0)}
EXP_FILL = {"box": (60, 6, 68, 12), "at": (320, 24)}
EXP_REST = {"box": (60, 30, 68, 36), "at": (320, 40)}
EXP_QUESTS = {"box": (60, 62, 68, 68), "at": (352, 0)}
EXP_GREY_AT = (352, 16)
BEVEL_AT = (320, 56)
BEVEL_COLUMN = 250
DRAWN = {"box": (400, 420, 440, 460), "at": (392, 0)}
SHEATHED = {"box": (440, 420, 480, 460), "at": (440, 0)}

HP_MUL = np.array([166.7, 173.8, 70.0])
HP_ADD = np.array([31.5, 80.5, 11.0])
MP_MUL = np.array([172.6, 160.3, 147.5])
MP_ADD = np.array([130.2, 3.6, 69.4])
TP_MUL = np.array([154.6, 162.4, 80.7])
TP_ADD = np.array([95.7, 48.4, 7.6])


def fetch(path):
    request = urllib.request.Request(SOURCE.format(path), headers={"User-Agent": "Mozilla/5.0"})
    data = urllib.request.urlopen(request).read()
    return np.array(Image.open(BytesIO(data)).convert("RGBA")).astype(np.float64)


def crop(pixels, box):
    x0, y0, x1, y1 = box
    return pixels[y0:y1, x0:x1].copy()


def tint(pixels, mul, add):
    v = pixels[:, :, :1] / 255
    pixels[:, :, :3] = np.clip(v * mul + add, 0, 255)
    return pixels


def strip(pixels):
    column = pixels[:, pixels.shape[1] // 2:pixels.shape[1] // 2 + 1]
    return np.repeat(column, STRIP, axis=1)


def luma(pixels):
    value = pixels[:, :, 0] * 0.299 + pixels[:, :, 1] * 0.587 + pixels[:, :, 2] * 0.114
    out = pixels.copy()
    out[:, :, :3] = (value / value.max() * 255)[:, :, None]
    return out


def bevel(grey):
    column = grey[:, BEVEL_COLUMN:BEVEL_COLUMN + 1].copy()
    top = column[:, :, :3].max()
    column[:, :, :3] = column[:, :, :3] / top * 255
    return np.repeat(column, STRIP, axis=1)


def place(atlas, pixels, at):
    x, y = at
    h, w = pixels.shape[:2]
    atlas[y:y + h, x:x + w] = pixels


def bake(out_path):
    gauge = fetch(GAUGE)
    exp = fetch(EXP)
    icons = fetch(ICONS)
    grey = crop(gauge, GREY_BOX)

    atlas = np.zeros((ATLAS[1], ATLAS[0], 4))
    place(atlas, crop(gauge, FRAME["box"]), FRAME["at"])
    place(atlas, crop(gauge, TRACK["box"]), TRACK["at"])
    place(atlas, tint(grey.copy(), HP_MUL, HP_ADD), HP_AT)
    place(atlas, tint(grey.copy(), MP_MUL, MP_ADD), MP_AT)
    place(atlas, tint(grey.copy(), TP_MUL, TP_ADD), TP_AT)
    place(atlas, grey, GREY_AT)
    place(atlas, crop(exp, EXP_TRACK["box"]), EXP_TRACK["at"])
    for piece in (EXP_FILL, EXP_REST, EXP_QUESTS):
        place(atlas, strip(crop(exp, piece["box"])), piece["at"])
    place(atlas, luma(strip(crop(exp, EXP_FILL["box"]))), EXP_GREY_AT)
    place(atlas, bevel(grey), BEVEL_AT)
    for piece in (DRAWN, SHEATHED):
        place(atlas, crop(icons, piece["box"]), piece["at"])

    pixels = np.clip(np.round(atlas), 0, 255).astype(np.uint8)
    Image.fromarray(pixels, "RGBA").save(out_path, compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
