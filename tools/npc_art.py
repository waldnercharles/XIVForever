import os
import sys
import urllib.request
from io import BytesIO

from PIL import Image

SOURCE = "https://v2.xivapi.com/api/asset?path={}&format=png"
ICON = "ui/icon/{:03d}000/{:06d}_hr1.tex"

KINDS = [("main", 71200), ("side", 71220), ("feature", 71340)]
STATES = [("offer", 1), ("again", 2), ("next", 3), ("target", 4), ("report", 5)]
LOCKED = [("offer", 11), ("again", 12), ("next", 13), ("report", 15)]
QUEST_CELL = 128
QUEST_ATLAS = (1024, 512)


def fetch(icon):
    path = ICON.format(icon // 1000, icon)
    request = urllib.request.Request(SOURCE.format(path), headers={"User-Agent": "Mozilla/5.0"})
    data = urllib.request.urlopen(request).read()
    return Image.open(BytesIO(data)).convert("RGBA")


def place(index, cell, width):
    per_row = width // cell
    return (index % per_row) * cell, (index // per_row) * cell


def bake_quests(media):
    atlas = Image.new("RGBA", QUEST_ATLAS, (0, 0, 0, 0))
    cells = []
    index = 0
    for kind, base in KINDS:
        for group, states in (("", STATES), ("Locked", LOCKED)):
            for state, offset in states:
                image = fetch(base + offset).resize((QUEST_CELL, QUEST_CELL), Image.LANCZOS)
                x, y = place(index, QUEST_CELL, QUEST_ATLAS[0])
                atlas.alpha_composite(image, (x, y))
                box = image.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
                cells.append((kind, state + group, x, y) + tuple(v / QUEST_CELL for v in (box[1], box[0], box[2], box[3])))
                index += 1
    assert index * QUEST_CELL * QUEST_CELL <= QUEST_ATLAS[0] * QUEST_ATLAS[1]
    atlas.save(os.path.join(media, "Textures", "QuestMarks.tga"), compression="tga_rle")
    return cells


def write_lua(path, quests):
    lines = ["local _, xiv = ...", "", "xiv.NPC_ART = {"]
    lines.append("    quest = { cell = %d, width = %d, height = %d, cells = {" % ((QUEST_CELL,) + QUEST_ATLAS))
    for kind, _ in KINDS:
        lines.append("        %s = {" % kind)
        for k, state, x, y, top, left, right, bottom in quests:
            if k == kind:
                lines.append("            %s = { %d, %d, %.3f, %.3f, %.3f, %.3f }," % (state, x, y, top, left, right, bottom))
        lines.append("        },")
    lines.append("    } },")
    lines += ["}", ""]
    with open(path, "w") as out:
        out.write("\n".join(lines))


if __name__ == "__main__":
    write_lua(sys.argv[2], bake_quests(sys.argv[1]))
