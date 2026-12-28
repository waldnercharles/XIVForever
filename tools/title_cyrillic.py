import os
import sys
import tempfile

import pathops
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from PIL import ImageFont

import title_font

LOCALE = "ruRU"
CAPITALS = "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯABCDEFGHIJKLMNOPQRSTUVWXYZ"
SIGNS = " '’-.,:;!?&()/\"«»—–…№0123456789"
SMALL = 0.8276
CAPITAL_BOLD = 6
SMALL_BOLD = 11
SPACING = 28
MITER = 4
EM = 1000
KERN_LEAST = 0.01


def shape(font, letter, scale, bold):
    glyphs = font.getGlyphSet()
    name = font.getBestCmap()[ord(letter)]
    outline = pathops.Path()
    glyphs[name].draw(outline.getPen(glyphSet=glyphs))
    outline.simplify()
    edge = pathops.Path(outline)
    edge.stroke(2 * bold, pathops.LineCap.BUTT_CAP, pathops.LineJoin.MITER_JOIN, MITER)
    outline = pathops.op(outline, edge, pathops.PathOp.UNION)
    outline.convertConicsToQuads()
    outline = outline.transform(scale, 0, 0, scale, 0, bold * scale)

    pen = TTGlyphPen(None)
    outline.draw(pen)
    return pen.glyph(), round((font["hmtx"][name][0] + 2 * bold + SPACING) * scale)


def build(source, path):
    font = TTFont(source)
    height = font["OS/2"].sCapHeight
    shapes = {".notdef": (TTGlyphPen(None).glyph(), EM)}
    scales = {}
    for letter in CAPITALS + SIGNS:
        scales[letter] = title_font.CAP * EM / (height + 2 * CAPITAL_BOLD)
        shapes[f"u{ord(letter):04X}"] = shape(font, letter, scales[letter], CAPITAL_BOLD)
    for letter in CAPITALS:
        small = letter.lower()
        scales[small] = SMALL * title_font.CAP * EM / (height + 2 * SMALL_BOLD)
        shapes[f"u{ord(small):04X}"] = shape(font, letter, scales[small], SMALL_BOLD)

    built = FontBuilder(EM, isTTF=True)
    built.setupGlyphOrder(list(shapes))
    built.setupCharacterMap({ord(letter): f"u{ord(letter):04X}" for letter in scales})
    built.setupGlyf({name: glyph for name, (glyph, _) in shapes.items()})
    built.setupHorizontalMetrics({name: (advance, 0) for name, (_, advance) in shapes.items()})
    built.setupHorizontalHeader(ascent=1000, descent=-300)
    built.setupNameTable({"familyName": "Titles", "styleName": "Regular"})
    built.setupOS2()
    built.setupPost()
    built.save(path)
    return scales


def pair_gaps(source, scales):
    font = ImageFont.truetype(source, EM)
    units = TTFont(source)["head"].unitsPerEm / EM
    length = {letter: font.getlength(letter.upper()) for letter in scales}
    gaps = {}
    for first in scales:
        for second in scales:
            gap = font.getlength(first.upper() + second.upper()) - length[first] - length[second]
            gap = gap * units * min(scales[first], scales[second]) / EM / title_font.CAP
            if abs(gap) >= KERN_LEAST:
                gaps[first + second] = round(gap, 4)
    return gaps


if __name__ == "__main__":
    source, texture_dir, lua_path = sys.argv[1], sys.argv[2], sys.argv[3]
    with tempfile.TemporaryDirectory() as folder:
        path = os.path.join(folder, "titles.ttf")
        scales = build(source, path)
        table = {letter: (letter, None) for letter in scales}
        glyphs, advances, _, atlases = title_font.bake(path, table, texture_dir, "_" + LOCALE)
    kern = pair_gaps(source, scales)
    title_font.write_lua(lua_path, glyphs, advances, kern, atlases, "_" + LOCALE, LOCALE)
    print(len(advances), "glyphs,", len(kern), "kerning pairs")
