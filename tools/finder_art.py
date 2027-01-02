import os
import sys

from PIL import Image

from window_art import ULD, crop, fetch, icon

SHEET = (512, 256)
ICONS = [
    (61801, (0, 0)),
    (61802, (66, 0)),
    (61805, (132, 0)),
    (61806, (198, 0)),
    (61834, (264, 0)),
    (62581, (330, 0)),
    (62582, (396, 0)),
    (62583, (0, 66)),
    (61523, (66, 66)),
]
PARTS = [
    ("LFG2", (0, 0, 128, 120), (132, 66)),
    ("PartyFinder", (0, 0, 72, 72), (264, 66)),
    ("LFG", (224, 100, 32, 32), (338, 66)),
    ("CircleButtons", (224, 0, 56, 56), (0, 190)),
    ("CircleButtons", (112, 56, 56, 56), (58, 190)),
    ("CircleButtons", (56, 56, 56, 56), (116, 190)),
    ("CircleButtons", (0, 56, 56, 56), (174, 190)),
]


def bake(media):
    sheet = Image.new("RGBA", SHEET, (0, 0, 0, 0))
    for number, at in ICONS:
        sheet.paste(icon(number), at)
    for name, box, at in PARTS:
        sheet.paste(crop(fetch(ULD % name), box), at)
    sheet.save(os.path.join(media, "Textures", "Window", "Finder.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
