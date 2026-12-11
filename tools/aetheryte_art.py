import os
import sys
import urllib.request
from io import BytesIO

from PIL import Image

ASSET = "https://v2.xivapi.com/api/asset?path=ui/icon/060000/060453_hr1.tex&format=png"
SIZE = (64, 64)


def fetch():
    request = urllib.request.Request(ASSET, headers={"User-Agent": "Mozilla/5.0"})
    return Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")


def bake(media):
    art = fetch()
    assert art.size == SIZE, art.size
    art.save(os.path.join(media, "Textures", "Menu", "Aetheryte.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
