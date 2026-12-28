import sys

from fontTools.ttLib import TTFont

SIGNS = "‘’“”…°"
FULL_WIDTH = 1000
SPACE = " "
HARD_SPACE = "\u00a0"
SINGLE = 1


def proportional(font):
    pairs = {}
    table = font["GSUB"].table
    for record in table.FeatureList.FeatureRecord:
        if record.FeatureTag == "pwid":
            for index in record.Feature.LookupListIndex:
                for part in table.LookupList.Lookup[index].SubTable:
                    part = getattr(part, "ExtSubTable", part)
                    if part.LookupType == SINGLE:
                        pairs.update(part.mapping)
    return pairs


def main(path):
    font = TTFont(path)
    names = font.getBestCmap()
    widths = font["hmtx"]
    narrow = {ord(HARD_SPACE): names[ord(SPACE)]}
    if any(widths[names[ord(sign)]][0] == FULL_WIDTH for sign in SIGNS if ord(sign) in names):
        pairs = proportional(font)
        narrow.update({ord(sign): pairs[names[ord(sign)]] for sign in SIGNS if names[ord(sign)] in pairs})
    for table in font["cmap"].tables:
        if table.isUnicode():
            table.cmap.update(narrow)
    font.save(path)


if __name__ == "__main__":
    for path in sys.argv[1:]:
        main(path)
