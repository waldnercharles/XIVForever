import sys
import urllib.request
from io import BytesIO
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont

SOURCE = "https://fonts.gstatic.com/s/"
FONTS = [
    {"file": "NotoSansSC-Medium.ttf", "set": "gb2312",
     "url": "notosanssc/v41/k3kCo84MPvpLmixcA63oeAL7Iqp5IZJF9bmaG-3FnYxNbPzS5HE.ttf"},
    {"file": "NotoSansTC-Medium.ttf", "set": "big5",
     "url": "notosanstc/v40/-nFuOG829Oofr2wohFbTp9ifNAn722rq0MXz75Ky_CpOtma3uNQ.ttf"},
    {"file": "NotoSansKR-Medium.ttf", "set": "hangul",
     "url": "notosanskr/v40/PbyxFmXiEBPT4ITbgNA5Cgms3VYcOA-vvnIzztgyeLTq8H4hfeE.ttf"},
    {"file": "NotoSansJP-Medium.ttf", "set": "jis0208",
     "url": "notosansjp/v57/-F6jfjtqLzI2JPCgQBnw7HFyzSD-AsregP8VFCMj75vY0rw-oME.ttf"},
]


def double_bytes(codec, leads, trails):
    out = set()
    for a in leads:
        for b in trails:
            try:
                out.add(bytes([a, b]).decode(codec))
            except UnicodeDecodeError:
                pass
    return out


def span(first, last):
    return {chr(c) for c in range(first, last)}


def charsets():
    base = span(0x20, 0x7F) | span(0xA0, 0x100) | span(0x2000, 0x2070) | span(0x3000, 0x3040) | span(0xFF00, 0xFFF0)
    sets = {
        "gb2312": double_bytes("gb2312", range(0xA1, 0xF8), range(0xA1, 0xFF)),
        "big5": double_bytes("big5", range(0xA1, 0xFA), list(range(0x40, 0x7F)) + list(range(0xA1, 0xFF))),
        "hangul": span(0xAC00, 0xD7A4) | span(0x3131, 0x318F) | double_bytes("euc_kr", range(0xA1, 0xAD), range(0xA1, 0xFF)),
        "jis0208": double_bytes("euc_jp", range(0xA1, 0xFF), range(0xA1, 0xFF)),
    }
    return {name: chars | base for name, chars in sets.items()}


def fetch(url):
    request = urllib.request.Request(SOURCE + url, headers={"User-Agent": "Mozilla/5.0"})
    return TTFont(BytesIO(urllib.request.urlopen(request).read()))


def build(out_dir):
    sets = charsets()
    options = subset.Options()
    options.name_IDs = ["*"]
    options.name_languages = ["*"]

    for font in FONTS:
        source = fetch(font["url"])

        cutter = subset.Subsetter(options)
        cutter.populate(unicodes=[ord(c) for c in sets[font["set"]]])
        cutter.subset(source)

        source.save(Path(out_dir) / font["file"])
        print(font["file"], len(source.getBestCmap()))


if __name__ == "__main__":
    build(sys.argv[1])
