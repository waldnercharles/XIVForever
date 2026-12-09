import sys
import urllib.request
from io import BytesIO

from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path=ui/uld/Exp_Gauge.tex&format=png"
MOON = (0, 16, 23, 40)
CELL = 32


def bake(out_path):
    request = urllib.request.Request(SOURCE, headers={"User-Agent": "Mozilla/5.0"})
    sheet = Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")
    canvas = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    canvas.paste(sheet.crop(MOON), (0, 0))
    canvas.save(out_path, compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
