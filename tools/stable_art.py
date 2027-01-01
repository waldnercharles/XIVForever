import os
import sys

from PIL import Image

from window_art import ULD, crop, fetch

SHEET = (512, 128)
PARTS = [
    ((0, 0, 232, 24), (0, 0)),
    ((0, 24, 232, 16), (0, 26)),
    ((0, 40, 232, 16), (0, 44)),
    ((232, 0, 64, 20), (0, 64)),
    ((232, 20, 64, 20), (68, 64)),
    ((120, 56, 56, 56), (256, 0)),
    ((120, 112, 56, 56), (314, 0)),
    ((56, 168, 56, 56), (372, 0)),
    ((56, 120, 48, 48), (430, 0)),
]


def bake(media):
    sheet, art = Image.new("RGBA", SHEET, (0, 0, 0, 0)), fetch(ULD % "Buddy")
    for box, at in PARTS:
        sheet.paste(crop(art, box), at)
    sheet.save(os.path.join(media, "Textures", "Window", "Stable.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
