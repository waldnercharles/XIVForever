import sys
import urllib.request
from io import BytesIO

from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path=ui/icon/060000/{}_hr1.tex&format=png"
ICONS = ["060011", "060012"]
CELL = 128
ATLAS = (256, 128)


def fetch(name):
    request = urllib.request.Request(SOURCE.format(name), headers={"User-Agent": "Mozilla/5.0"})
    return Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")


def bake(out_path):
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    for index, name in enumerate(ICONS):
        atlas.paste(fetch(name), (index * CELL, 0))
    atlas.save(out_path, compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
