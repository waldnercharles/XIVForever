import os
import sys
import urllib.request
from io import BytesIO

from PIL import Image

ASSET = "https://v2.xivapi.com/api/asset?path={}&format=png"
SHEETS = {
    "todo": "ui/uld/ToDoList.tex",
    "dungeon": "ui/icon/061000/061801.tex",
}
PARTS = [
    ("next", "todo", (48, 0, 24, 24), (0, 0)),
    ("done", "todo", (24, 0, 24, 24), (32, 0)),
    ("glow", "todo", (2, 67, 80, 40), (64, 0)),
    ("duty", "todo", (124, 112, 24, 24), (152, 0)),
    ("track", "todo", (109, 9, 42, 10), (184, 0)),
    ("fill", "todo", (114, 2, 36, 4), (184, 16)),
    ("clock", "todo", (0, 0, 24, 24), (0, 32)),
    ("dungeon", "dungeon", (0, 0, 32, 32), (32, 32)),
]
ATLAS = (256, 64)


def fetch(path):
    request = urllib.request.Request(ASSET.format(path), headers={"User-Agent": "Mozilla/5.0"})
    return Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")


def bake(media):
    sheets = {name: fetch(path) for name, path in SHEETS.items()}
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    for _, sheet, (x, y, w, h), at in PARTS:
        atlas.alpha_composite(sheets[sheet].crop((x, y, x + w, y + h)), at)
    atlas.save(os.path.join(media, "Textures", "DutyList.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
