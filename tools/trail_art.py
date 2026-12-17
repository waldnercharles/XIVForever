import re
import sys
import urllib.request
from io import BytesIO
from pathlib import Path

from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path={}&format=png"
GAUGE = "ui/uld/Parameter_Gauge_hr1.tex"
TARGET = "ui/uld/TargetInfo_hr1.tex"
PARTY = "ui/uld/PartyList_GaugeHP_hr1.tex"
TRAILS = Path(__file__).resolve().parent.parent / "XIVForever" / "Trails.lua"

PIECES = {
    "ORANGE": (GAUGE, (12, 172, 308, 188)),
    "CYAN": (GAUGE, (12, 132, 308, 148)),
    "TARGET_GLOW": (TARGET, (60, 9, 76, 71)),
    "PARTY_GLOW": (PARTY, (6, 3, 26, 91)),
}


def fetch(path):
    request = urllib.request.Request(SOURCE.format(path), headers={"User-Agent": "Mozilla/5.0"})
    data = urllib.request.urlopen(request).read()
    return Image.open(BytesIO(data)).convert("RGBA")


def layout():
    text = TRAILS.read_text()
    width = int(re.search(r"trails\.ART_WIDTH = (\d+)", text).group(1))
    height = int(re.search(r"trails\.ART_HEIGHT = (\d+)", text).group(1))
    places = {}
    for name, x, y, w, h in re.findall(r"trails\.(\w+) = \{ x = (\d+), y = (\d+), w = (\d+), h = (\d+)", text):
        places[name] = (int(x), int(y), int(w), int(h))
    return (width, height), places


def bake(out_path):
    sources = {path: fetch(path) for path in (GAUGE, TARGET, PARTY)}
    size, places = layout()

    atlas = Image.new("RGBA", size, (0, 0, 0, 0))
    for name, (source, box) in PIECES.items():
        x, y, w, h = places[name]
        assert (box[2] - box[0], box[3] - box[1]) == (w, h), f"{name} in Trails.lua is {w}x{h}, its box isn't"
        atlas.paste(sources[source].crop(box), (x, y))

    atlas.save(out_path, compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
