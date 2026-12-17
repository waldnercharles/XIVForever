import os
import re
import sys

from PIL import Image

LUA = os.path.join(os.path.dirname(__file__), "..", "XIVForever", "QuestProgress.lua")


def table(source, name):
    body = re.search(r"progress\." + name + r" = \{([^}]*)\}", source).group(1)
    return {key: float(value) for key, value in re.findall(r"(\w+) = ([\d.]+)", body)}


def ramp(distance, solid, fade):
    return min(1.0, max(0.0, (solid + fade - distance) / fade))


def bake(out_path):
    with open(LUA) as f:
        source = f.read()
    band = table(source, "BAND")
    art = table(source, "BAND_ART")
    w, h, cap = int(art["w"]), int(art["h"]), int(art["cap"])
    half = band["solid"] + band["fade"]

    image = Image.new("RGBA", (w, h))
    for y in range(h):
        v = abs((y + 0.5) / h * 2 - 1) * half
        down = ramp(v, band["solid"], band["fade"])
        for x in range(w):
            edge = min(x, w - 1 - x)
            across = min(1.0, (edge + 0.5) / cap)
            image.putpixel((x, y), (255, 255, 255, round(255 * down * across)))
    image.save(out_path, compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
