import os
import sys
import urllib.request
from io import BytesIO

from PIL import Image

ASSET = "https://v2.xivapi.com/api/asset?path=ui/uld/%s.tex&format=png"
ATLAS = (2048, 2048)
RIGHT = 1096
PARTS = [
    ("normal", "Talk_Basic_hr1", (15, 28, 1071, 259), (0, 0)),
    ("aetheric", "Talk_Basic_hr1", (0, 317, 1088, 548), (0, 233)),
    ("omicron", "Talk_Other_hr1", (42, 28, 1046, 248), (0, 466)),
    ("shout", "Talk_Other_hr1", (4, 291, 1084, 571), (0, 688)),
    ("parchment", "Talk_Other_hr1", (18, 594, 1066, 851), (0, 970)),
    ("unknown", "Talk_Other_hr1", (26, 874, 1060, 1145), (0, 1229)),
    ("ghostly", "Talk_Other_hr1", (3, 1165, 1080, 1434), (0, 1502)),
    ("dark", "Talk_Other_hr1", (8, 1466, 1078, 1690), (0, 1773)),
    ("smudge", "Talk_hr1", (0, 0, 570, 72), (RIGHT, 0)),
    ("gem", "Talk_hr1", (576, 2, 608, 50), (RIGHT, 80)),
    ("auto", "Talk_hr1", (608, 2, 648, 46), (RIGHT + 40, 80)),
    ("balloon", "MiniTalk_hr1", (2, 0, 122, 68), (RIGHT, 140)),
    ("tail", "MiniTalk_hr1", (120, 2, 152, 24), (RIGHT + 124, 140)),
    ("thought", "MiniTalk_hr1", (0, 70, 120, 142), (RIGHT + 160, 140)),
    ("voice", "CircleButtons_hr1", (114, 116, 166, 169), (RIGHT, 270)),
    ("muted", "CircleButtons_hr1", (170, 116, 222, 169), (RIGHT + 56, 270)),
    ("replay", "CircleButtons_hr1", (114, 170, 166, 223), (RIGHT + 112, 270)),
]
TAIL_AT = (RIGHT, 220)
SEAM = 60
CAP = 30
RISE = 16
APRON = 2


def fetch(name, cache):
    if name not in cache:
        request = urllib.request.Request(ASSET % name, headers={"User-Agent": "Mozilla/5.0"})
        cache[name] = Image.open(BytesIO(urllib.request.urlopen(request).read())).convert("RGBA")
    return cache[name]


def tail_piece(balloon, tail):
    width = tail.width + 2 * APRON
    edge = balloon.crop((SEAM, balloon.height - CAP - 1, SEAM + 1, balloon.height)).resize((width, CAP + 1), Image.NEAREST)
    piece = Image.new("RGBA", (width, CAP + 1 + tail.height - RISE), (0, 0, 0, 0))
    piece.paste(edge, (0, 0))
    piece.alpha_composite(tail, (APRON, 1 + CAP - RISE))
    return piece


def bake(media):
    cache = {}
    parts = {}
    atlas = Image.new("RGBA", ATLAS, (0, 0, 0, 0))
    for key, name, box, at in PARTS:
        part = fetch(name, cache).crop(box)
        parts[key] = part
        atlas.alpha_composite(part, at)
        print("%s = { %d, %d, %d, %d }" % (key, at[0], at[0] + part.width, at[1], at[1] + part.height))

    piece = tail_piece(parts["balloon"], parts["tail"])
    atlas.alpha_composite(piece, TAIL_AT)
    x, y = TAIL_AT
    print("balloonTail = { %d, %d, %d, %d }" % (x + APRON, x + piece.width - APRON, y + 1, y + piece.height))

    atlas.save(os.path.join(media, "Textures", "Talk.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
