import os
import sys
import urllib.request
from io import BytesIO

from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path={}&format=png"
ICON = "ui/icon/{:03d}000/{:06d}_hr1.tex"

SYMBOLS = [
    ("vendor", 60412),
    ("trainer", 60314),
    ("inn", 60436),
    ("flight", 60311),
    ("bank", 60425),
    ("battlemaster", 60459),
    ("spiritHealer", 60453),
    ("company", 60460),
]
CELL = 64
COLUMNS = 4
ATLAS = (256, 128)


def fetch(icon):
    path = ICON.format(icon // 1000, icon)
    request = urllib.request.Request(SOURCE.format(path), headers={"User-Agent": "Mozilla/5.0"})
    data = urllib.request.urlopen(request).read()
    return Image.open(BytesIO(data)).convert("RGBA")


def bake(media):
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    for index, (_, icon) in enumerate(SYMBOLS):
        image = fetch(icon)
        assert image.size == (CELL, CELL)
        atlas.alpha_composite(image, ((index % COLUMNS) * CELL, (index // COLUMNS) * CELL))
    assert len(SYMBOLS) <= COLUMNS * (ATLAS[1] // CELL)
    atlas.save(os.path.join(media, "Textures", "MapSymbols.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
