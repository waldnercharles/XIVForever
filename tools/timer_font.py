import os
import sys

from fontTools import subset
from fontTools.pens.boundsPen import BoundsPen
from fontTools.ttLib import TTFont

KEEP = "".join(chr(c) for c in range(32, 127))
DIGITS = "023456789"
ONE = "1"
TOP_OF = "0"
PROPORTIONAL = "pnum"
FIXED_NAME = "AxisTimer.ttf"
PROPORTIONAL_NAME = "AxisTimerProportional.ttf"


def ink(font, char):
    glyphs = font.getGlyphSet()
    pen = BoundsPen(glyphs)
    glyphs[font.getBestCmap()[ord(char)]].draw(pen)
    return pen.bounds


def substitutions(font, tag):
    gsub = font["GSUB"].table
    mapping = {}
    for record in gsub.FeatureList.FeatureRecord:
        if record.FeatureTag != tag:
            continue
        for index in record.Feature.LookupListIndex:
            for table in gsub.LookupList.Lookup[index].SubTable:
                mapping.update(table.mapping)
    assert mapping
    return mapping


def use_feature(font, tag):
    mapping = substitutions(font, tag)
    for table in font["cmap"].tables:
        for code, name in list(table.cmap.items()):
            if chr(code) in DIGITS + ONE and name in mapping:
                table.cmap[code] = mapping[name]


def keep_text(font):
    options = subset.Options()
    options.name_IDs = ["*"]
    options.notdef_outline = True
    subsetter = subset.Subsetter(options)
    subsetter.populate(text=KEEP)
    subsetter.subset(font)


def centre_one(font):
    centres = [(ink(font, c)[0] + ink(font, c)[2]) / 2 for c in DIGITS]
    x0, _, x1, _ = ink(font, ONE)
    shift = round(sum(centres) / len(centres) - (x0 + x1) / 2)

    name = font.getBestCmap()[ord(ONE)]
    glyph = font["glyf"][name]
    assert not glyph.isComposite()
    glyph.coordinates.translate((shift, 0))
    glyph.recalcBounds(font["glyf"])
    advance, _ = font["hmtx"][name]
    font["hmtx"][name] = (advance, glyph.xMin)
    return shift


def match_lines(font, reference):
    scale = font["head"].unitsPerEm / reference["head"].unitsPerEm
    top, reference_top = ink(font, TOP_OF)[3], ink(reference, TOP_OF)[3]
    above = lambda value: round(top + (value - reference_top) * scale)
    below = lambda value: round(value * scale)

    hhea, os2 = font["hhea"], font["OS/2"]
    source_hhea, source_os2 = reference["hhea"], reference["OS/2"]
    hhea.ascent, hhea.descent = above(source_hhea.ascent), below(source_hhea.descent)
    hhea.lineGap = below(source_hhea.lineGap)
    os2.sTypoAscender, os2.sTypoDescender = above(source_os2.sTypoAscender), below(source_os2.sTypoDescender)
    os2.sTypoLineGap = below(source_os2.sTypoLineGap)
    os2.usWinAscent, os2.usWinDescent = above(source_os2.usWinAscent), below(source_os2.usWinDescent)


def bake_fixed(source, reference, out):
    font = TTFont(source)
    keep_text(font)
    shift = centre_one(font)
    match_lines(font, reference)
    font.save(out)
    print(os.path.basename(out) + ": moved", ONE, "right by", shift, "of", font["head"].unitsPerEm, "units")


def bake_proportional(source, reference, out):
    font = TTFont(source)
    use_feature(font, PROPORTIONAL)
    keep_text(font)
    match_lines(font, reference)
    font.save(out)
    advances = [font["hmtx"][font.getBestCmap()[ord(c)]][0] for c in ONE + DIGITS]
    print(os.path.basename(out) + ": digit advances", advances)


def bake(source, reference_path, folder):
    reference = TTFont(reference_path)
    bake_fixed(source, reference, os.path.join(folder, FIXED_NAME))
    bake_proportional(source, reference, os.path.join(folder, PROPORTIONAL_NAME))


if __name__ == "__main__":
    bake(sys.argv[1], sys.argv[2], sys.argv[3])
