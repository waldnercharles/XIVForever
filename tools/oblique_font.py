import math
import sys

from fontTools import subset
from fontTools.pens.recordingPen import RecordingPen
from fontTools.pens.t2CharStringPen import T2CharStringPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

SLANT = 14.0
FAMILY = "XIV Axis Oblique"
STYLE = "Oblique"
POSTSCRIPT = "XIVAxis-Oblique"
KEEP = [
    (0x0020, 0x007E),
    (0x00A0, 0x024F),
    (0x0370, 0x03FF),
    (0x0400, 0x04FF),
    (0x2000, 0x206F),
    (0x20AC, 0x20AC),
    (0x2122, 0x2122),
]
ITALIC_BIT = 1 << 0
REGULAR_BIT = 1 << 6
MAC_ITALIC = 1 << 1


def keep_scripts(font):
    options = subset.Options()
    options.name_IDs = ["*"]
    options.notdef_outline = True
    options.hinting = False
    options.desubroutinize = True
    options.layout_features = []
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=[code for first, last in KEEP for code in range(first, last + 1)])
    subsetter.subset(font)


def slant(font, angle):
    lean = math.tan(math.radians(angle))
    top = font["CFF "].cff.topDictIndex[0]
    glyphs = font.getGlyphSet()
    widths = font["hmtx"].metrics
    for name in font.getGlyphOrder():
        charstring = top.CharStrings[name]
        private = charstring.private
        width = widths[name][0]
        operand = None if width == private.defaultWidthX else width - private.nominalWidthX
        recording = RecordingPen()
        glyphs[name].draw(recording)
        pen = T2CharStringPen(operand, None)
        recording.replay(TransformPen(pen, (1, 0, lean, 1, 0, 0)))
        charstring.setProgram(pen.getCharString(private, top.GlobalSubrs).program)


def mark_oblique(font, angle):
    font["post"].italicAngle = -angle
    font["hhea"].caretSlopeRise = 1000
    font["hhea"].caretSlopeRun = round(1000 * math.tan(math.radians(angle)))
    font["OS/2"].fsSelection = (font["OS/2"].fsSelection | ITALIC_BIT) & ~REGULAR_BIT
    font["head"].macStyle |= MAC_ITALIC


def rename(font):
    for record in font["name"].names:
        if record.nameID in (1, 16):
            record.string = FAMILY
        elif record.nameID in (2, 17):
            record.string = STYLE
        elif record.nameID in (3, 4):
            record.string = FAMILY + " " + STYLE
        elif record.nameID == 6:
            record.string = POSTSCRIPT
    cff = font["CFF "].cff
    cff.fontNames = [POSTSCRIPT]
    top = cff.topDictIndex[0]
    top.FullName = FAMILY + " " + STYLE
    top.FamilyName = FAMILY
    top.ItalicAngle = -SLANT


def main():
    source, target = sys.argv[1], sys.argv[2]
    font = TTFont(source)
    keep_scripts(font)
    slant(font, SLANT)
    mark_oblique(font, SLANT)
    rename(font)
    font.save(target)
    print(target, len(font.getGlyphOrder()), "glyphs")


if __name__ == "__main__":
    main()
