import os
import sys

from PIL import Image

from npc_art import premultiplied, shrink, straight
from window_art import ULD, crop, fetch, icon

SHEET = (256, 128)
ICON_SIZE = 40
ICONS = [
    (61505, (0, 0)),
    (61504, (42, 0)),
    (61509, (84, 0)),
    (61511, (126, 0)),
    (61521, (168, 0)),
    (61522, (210, 0)),
]
FOLD = ("Social", (208, 204, 32, 32), (0, 42))
PARTS = [
    ("CircleButtons", (56, 0, 56, 56), (34, 42)),
    ("BgParts", (122, 74, 32, 32), (92, 42)),
]


def bake(media):
    sheet = Image.new("RGBA", SHEET, (0, 0, 0, 0))
    for number, at in ICONS:
        sheet.paste(Image.fromarray(straight(shrink(premultiplied(icon(number)), ICON_SIZE))), at)
    name, box, at = FOLD
    sheet.paste(crop(fetch(ULD % name), box).transpose(Image.Transpose.ROTATE_270), at)
    for name, box, at in PARTS:
        sheet.paste(crop(fetch(ULD % name), box), at)
    sheet.save(os.path.join(media, "Textures", "Window", "Social.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
