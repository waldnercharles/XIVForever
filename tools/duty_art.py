import os
import sys
import urllib.request
from io import BytesIO

from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path=ui/uld/ToDoList.tex&format=png"
CELL = 24
PARTS = [("next", 48), ("done", 24)]
PITCH = 32
ATLAS = (64, 32)


def fetch():
    request = urllib.request.Request(SOURCE, headers={"User-Agent": "Mozilla/5.0"})
    return Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")


def bake(media):
    sheet = fetch()
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    for i, (_, x) in enumerate(PARTS):
        atlas.alpha_composite(sheet.crop((x, 0, x + CELL, CELL)), (i * PITCH, 0))
    atlas.save(os.path.join(media, "Textures", "DutyList.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
