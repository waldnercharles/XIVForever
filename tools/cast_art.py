import sys
import urllib.request
from io import BytesIO

import numpy as np
from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path={}&format=png"
GAUGE = "ui/uld/Parameter_Gauge_hr1.tex"
ICON_FRAME = "ui/uld/icona_frame_hr1.tex"

ATLAS = (512, 128)
FRAME = {"box": (2, 4, 318, 40), "at": (0, 0)}
TRACK = {"box": (10, 212, 310, 228), "at": (0, 40)}
FILL = {"box": (12, 92, 308, 108), "at": (0, 60)}
ICON = {"box": (0, 0, 96, 96), "at": (320, 0)}

FILL_MUL = np.array([172.6, 160.3, 147.5])
FILL_ADD = np.array([130.2, 3.6, 69.4])


def fetch(path):
    request = urllib.request.Request(SOURCE.format(path), headers={"User-Agent": "Mozilla/5.0"})
    data = urllib.request.urlopen(request).read()
    return np.array(Image.open(BytesIO(data)).convert("RGBA")).astype(np.float64)


def crop(pixels, piece):
    x0, y0, x1, y1 = piece["box"]
    return pixels[y0:y1, x0:x1].copy()


def tint(pixels):
    v = pixels[:, :, :1] / 255
    pixels[:, :, :3] = np.clip(v * FILL_MUL + FILL_ADD, 0, 255)
    return pixels


def place(atlas, pixels, piece):
    x, y = piece["at"]
    h, w = pixels.shape[:2]
    atlas[y:y + h, x:x + w] = pixels


def bake(out_path):
    gauge = fetch(GAUGE)
    icon = fetch(ICON_FRAME)

    atlas = np.zeros((ATLAS[1], ATLAS[0], 4))
    place(atlas, crop(gauge, FRAME), FRAME)
    place(atlas, crop(gauge, TRACK), TRACK)
    place(atlas, tint(crop(gauge, FILL)), FILL)
    place(atlas, crop(icon, ICON), ICON)

    pixels = np.clip(np.round(atlas), 0, 255).astype(np.uint8)
    Image.fromarray(pixels, "RGBA").save(out_path, compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
