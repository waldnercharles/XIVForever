import sys

from fontTools.ttLib import TTFont

DIGITS = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
SMALL = ".001"
FAMILY = "Jupiter Pro Figures"
POSTSCRIPT = "JupiterPro-Figures"


def remap(font):
    glyphs = set(font.getGlyphOrder())
    best = font.getBestCmap()
    targets = {}
    for i, name in enumerate(DIGITS):
        targets[ord("0") + i] = name + ".osf"
    for code, name in best.items():
        ch = chr(code)
        if ch.isalpha() and ch.islower() and name + SMALL in glyphs:
            targets[code] = name + SMALL
    for table in font["cmap"].tables:
        if not table.isUnicode():
            continue
        for code, glyph in targets.items():
            if code in table.cmap:
                table.cmap[code] = glyph
    return len(targets)


def rename(font):
    for record in font["name"].names:
        if record.nameID in (1, 3, 4, 16, 18):
            record.string = FAMILY
        elif record.nameID == 6:
            record.string = POSTSCRIPT
    if "CFF " in font:
        cff = font["CFF "].cff
        cff.fontNames = [POSTSCRIPT]
        top = cff.topDictIndex[0]
        top.FullName = FAMILY
        top.FamilyName = FAMILY


if __name__ == "__main__":
    source, target = sys.argv[1], sys.argv[2]
    font = TTFont(source)
    count = remap(font)
    rename(font)
    font.save(target)
    print(count, "characters remapped to", target)
