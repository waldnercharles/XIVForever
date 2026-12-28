import collections
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
CODE = ROOT / "XIVForever"
LOCALES = ("deDE", "frFR", "esES", "esMX", "ptBR", "ruRU", "koKR", "zhCN", "zhTW")
BASE = {"esMX": "esES"}
WITHOUT_XIV = ("esES", "esMX", "ptBR", "ruRU")
SECTION_NAMES = ("XHB_TEXT", "STATUS_SECTION", "ICON_SECTION")
ESCAPES = {"n": "\n", "t": "\t"}
TOKEN = re.compile(
    r'--\[\[.*?\]\]|--[^\n]*|\[\[.*?\]\]|"(?:\\.|[^"\\\n])*"|\.\.\.?|[A-Za-z_]\w*|\d[\w.]*|\s+|.', re.S)
PLACE = re.compile(r'\bname = "([^"]+)"|\bgroup = "([^"]+)"|^        \{ "\w+", "([^"]+)"', re.M)
PRINTED = re.compile(r"%(?:\d|[-+#0]*\d*(?:\.\d+)?[a-zA-Z%])")
FULL_WIDTH = "、，。：（）"
MARKUP = re.compile(r"\|c[0-9a-fA-F]{8}|\|r|\|T.*?\|t|/xiv")


def unquote(token):
    def plain(match):
        code = match.group(1)
        return ESCAPES.get(code) or (chr(int(code)) if code.isdigit() else code)

    return re.sub(r"\\(\d{1,3}|.)", plain, token[1:-1])


def literal(tokens, at):
    words = unquote(tokens[at])
    while tokens[at + 1] == ".." and tokens[at + 2][0] == '"':
        at += 2
        words += unquote(tokens[at])
    return words


def spoken():
    found = collections.OrderedDict()
    for path in sorted(CODE.glob("*.lua")):
        source = path.read_text(encoding="utf-8")
        tokens = [t for t in TOKEN.findall(source) if not t.isspace() and not t.startswith("--")]
        for i in range(len(tokens) - 4):
            token, after, value = tokens[i], tokens[i + 1], tokens[i + 2]
            if value[0] != '"':
                continue
            if after == "(" and (token == "tr" or token == "text" and tokens[i - 2:i] == ["xiv", "."]):
                found.setdefault(literal(tokens, i + 2), []).append(path.stem)
            elif after == "(" and token == "sense":
                found.setdefault(unquote(value) + "@" + unquote(tokens[i + 4]), []).append(path.stem)
            elif path.stem == "Schema" and (
                token == "section" and after in ("=", "or")
                or token in SECTION_NAMES and after == "="
                or token == "addPlaces" and after == "("
            ):
                found.setdefault(unquote(value), []).append("Section")
        if path.stem == "Music":
            for names in PLACE.findall(source):
                found.setdefault("".join(names), []).append("Place")
    return found


def written(locale):
    path = CODE / "Locales" / f"{locale}.lua"
    pairs = re.findall(r'^    \["((?:\\.|[^"\\])*)"\] = "((?:\\.|[^"\\])*)",$', path.read_text(encoding="utf-8").split("xiv.phrases")[0], re.M)
    return {unquote(f'"{key}"'): unquote(f'"{value}"') for key, value in pairs}


def faults(english, words):
    source = english.split("@")[0]
    found = []
    if not words.strip():
        found.append("empty")
    numbered = sorted(re.findall(r"%\d", source)), sorted(re.findall(r"%\d", words))
    if set(numbered[0]) != set(numbered[1]):
        found.append("numbers")
    ordered = [p for p in PRINTED.findall(source) if not re.fullmatch(r"%\d", p)]
    if ordered != [p for p in PRINTED.findall(words) if not re.fullmatch(r"%\d", p)]:
        found.append("order")
    if sorted(MARKUP.findall(source)) != sorted(MARKUP.findall(words)):
        found.append("markup")
    if source[-1].isspace() != words[-1:].isspace() and words[-1:] not in FULL_WIDTH:
        found.append("end")
    if source[0].isspace() != words[:1].isspace() and words[:1] not in FULL_WIDTH:
        found.append("start")
    if source.count("\n") != words.count("\n"):
        found.append("lines")
    return found


def check():
    english = spoken()
    failed = 0
    for locale in LOCALES:
        words = written(locale)
        known = dict(written(BASE[locale])) if locale in BASE else {}
        known.update(words)
        missing = [key for key, uses in english.items() if key not in known and key.split("@")[0] not in known
                   and not (uses[0] == "Place" and locale in WITHOUT_XIV)]
        unused = [key for key in words if key not in english
                  and not (key.endswith("@section") and "Section" in english.get(key.split("@")[0], ()))]
        broken = [(key, faults(key, value)) for key, value in words.items() if faults(key, value)]
        print(f"{locale}: {len(known)} of {len(english)}, {len(missing)} missing, {len(unused)} unused, {len(broken)} broken")
        for key in missing[:20]:
            print("   missing", repr(key))
        for key in unused[:20]:
            print("   unused", repr(key))
        for key, why in broken[:40]:
            print("   broken", ",".join(why), repr(key), "->", repr(words[key]))
        failed += len(missing) + len(unused) + len(broken)
    return failed


def main():
    if len(sys.argv) > 2 and sys.argv[1] == "list":
        found = spoken()
        pathlib.Path(sys.argv[2]).write_text(json.dumps(found, ensure_ascii=False, indent=0), encoding="utf-8")
        print(len(found), "strings,", sum(len(key.split()) for key in found), "words")
        return
    sys.exit(1 if check() else 0)


main()
