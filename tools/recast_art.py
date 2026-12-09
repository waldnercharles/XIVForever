import math
import sys
import urllib.request
from io import BytesIO

import numpy as np
from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path=ui/uld/IconA_Recast_hr1.tex&format=png"
CELL = (88, 96)
COLUMNS = 9
SQUARE = (1, 0, 87, 86)
DARK = 0
LIGHT = 79
READY = 80
CENTER = (43.0, 43.0)
SLIVER = 25
SIZE = 128
EDGE_CORE = 1.2
EDGE_GLOW = 4.0


def fetch():
    request = urllib.request.Request(SOURCE, headers={"User-Agent": "Mozilla/5.0"})
    return Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")


def cell(sheet, index):
    row, column = divmod(index, COLUMNS)
    x, y = column * CELL[0], row * CELL[1]
    return np.array(sheet.crop((x + SQUARE[0], y + SQUARE[1], x + SQUARE[2], y + SQUARE[3]))).astype(np.float64)


def close_sliver(pixels):
    out = pixels.copy()
    cx, cy = CENTER
    h, w = pixels.shape[:2]
    for y in range(h):
        for x in range(w):
            if x >= cx:
                continue
            angle = math.degrees(math.atan2(x - cx, cy - y)) % 360
            if angle >= 360 - SLIVER:
                mirror = int(round(2 * cx - x))
                if 0 <= mirror < w:
                    out[y, x] = pixels[y, mirror]
    return out


def edge():
    pixels = np.zeros((SIZE, SIZE, 4))
    center = (SIZE - 1) / 2
    for x in range(SIZE):
        d = abs(x - center)
        core = np.clip(EDGE_CORE + 0.5 - d, 0, 1)
        glow = math.exp(-(d / EDGE_GLOW) ** 2) * 0.55
        pixels[:, x, :3] = 255
        pixels[:, x, 3] = max(core, glow) * 255
    return pixels


def save(pixels, path):
    image = Image.fromarray(np.clip(pixels + 0.5, 0, 255).astype(np.uint8), "RGBA")
    if image.size != (SIZE, SIZE):
        image = image.resize((SIZE, SIZE), Image.LANCZOS)
    image.save(path, compression="tga_rle")


if __name__ == "__main__":
    out_dir = sys.argv[1]
    sheet = fetch()
    save(cell(sheet, DARK), f"{out_dir}/RecastDark.tga")
    save(close_sliver(cell(sheet, LIGHT)), f"{out_dir}/RecastLight.tga")
    save(cell(sheet, READY), f"{out_dir}/RecastReady.tga")
    save(edge(), f"{out_dir}/RecastEdge.tga")
    print("recast textures written to", out_dir)
