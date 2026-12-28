import sys

from fontTools import subset
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

WEIGHT = 500
NAME = "Noto Sans Medium"
POSTSCRIPT = "NotoSans-Medium"
LETTERS = [*range(0x20, 0x250), *range(0x400, 0x530), *range(0x2000, 0x2070)]
SIGNS = "×€№™←↑→↓−●★"
FEATURES = ["kern", "mark", "mkmk", "ccmp", "locl"]
NAME_IDS = [0, 1, 2, 3, 4, 5, 6, 13, 14]
FULL_NAME = 4
POSTSCRIPT_NAME = 6

ARROW = "→"
ARROW_GLYPH = "arrowright"
ARROW_POINTS = ((60, 318), (60, 396), (790, 396), (600, 586), (660, 640), (945, 357), (660, 74), (600, 128), (790, 318))
ARROW_ADVANCE = 1000


def add_arrow(font):
    pen = TTGlyphPen(None)
    pen.moveTo(ARROW_POINTS[0])
    for point in ARROW_POINTS[1:]:
        pen.lineTo(point)
    pen.closePath()

    font.setGlyphOrder([*font.getGlyphOrder(), ARROW_GLYPH])
    font["glyf"][ARROW_GLYPH] = pen.glyph()
    font["hmtx"][ARROW_GLYPH] = (ARROW_ADVANCE, ARROW_POINTS[0][0])
    font["maxp"].numGlyphs = len(font.getGlyphOrder())
    for table in font["cmap"].tables:
        if table.isUnicode():
            table.cmap[ord(ARROW)] = ARROW_GLYPH


def main(source, out):
    font = instancer.instantiateVariableFont(TTFont(source), {"wght": WEIGHT})

    options = subset.Options()
    options.layout_features = FEATURES
    options.name_IDs = NAME_IDS
    options.hinting = False
    cutter = subset.Subsetter(options)
    cutter.populate(unicodes=[*LETTERS, *map(ord, SIGNS)])
    cutter.subset(font)

    for record in font["name"].names:
        if record.nameID == FULL_NAME:
            record.string = NAME
        elif record.nameID == POSTSCRIPT_NAME:
            record.string = POSTSCRIPT

    assert ord(ARROW) not in font.getBestCmap()
    add_arrow(font)
    font.save(out)


if __name__ == "__main__":
    main(*sys.argv[1:])
