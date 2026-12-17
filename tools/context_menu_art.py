import os
import sys
import urllib.request
from io import BytesIO

from PIL import Image

ASSET = "https://v2.xivapi.com/api/asset?path=ui/uld/%s.tex&format=png"
PARTS = [
    ("WindowH_Bg_Corner_hr1", (0, 0, 64, 64), (0, 0)),
    ("WindowH_Bg_H_hr1", (0, 0, 32, 64), (64, 0)),
    ("WindowH_Bg_V_hr1", (0, 0, 64, 16), (0, 64)),
    ("WindowH_Bg_HV_hr1", (0, 0, 32, 16), (64, 64)),
    ("ListA_hr1", (32, 0, 32, 32), (96, 0)),
    ("Orchestrion_hr1", (952, 1310, 40, 40), (0, 84)),
]
ATLAS = (128, 128)


def fetch(name):
    request = urllib.request.Request(ASSET % name, headers={"User-Agent": "Mozilla/5.0"})
    return Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")


def bake(media):
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    for name, (x, y, w, h), at in PARTS:
        atlas.alpha_composite(fetch(name).crop((x, y, x + w, y + h)), at)
    atlas.save(os.path.join(media, "Textures", "Menu", "ContextMenu.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
