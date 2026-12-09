import os
import sys
import urllib.request
from io import BytesIO

from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path=ui/uld/ToDoList.tex&format=png"
PARTS = [
    ("next", (48, 0, 24, 24), (0, 0)),
    ("done", (24, 0, 24, 24), (32, 0)),
    ("glow", (2, 67, 80, 40), (64, 0)),
    ("ring", (86, 67, 80, 40), (152, 0)),
]
ATLAS = (256, 64)


def fetch():
    request = urllib.request.Request(SOURCE, headers={"User-Agent": "Mozilla/5.0"})
    return Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")


def bake(media):
    sheet = fetch()
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    for _, (x, y, w, h), at in PARTS:
        atlas.alpha_composite(sheet.crop((x, y, x + w, y + h)), at)
    atlas.save(os.path.join(media, "Textures", "DutyList.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
