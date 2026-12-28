import os
import re
import sys
import urllib.request

import numpy as np
import pathops
from PIL import Image, ImageDraw
from fontTools.ttLib import TTFont
from scipy import ndimage
from scipy.interpolate import PchipInterpolator
from sklearn.ensemble import ExtraTreesRegressor

import title_script

SOURCES = {
    "chs": "https://xivapi-v2.xivcdn.com/api/asset?path=ui/icon/120000/chs/%d_hr1.tex&format=png",
    "": "https://v2.xivapi.com/api/asset?path=ui/icon/120000/%s/%d_hr1.tex&format=png",
}
BANNERS = {"accept": 120001, "complete": 120002, "commenced": 120021, "dutyComplete": 120022, "dutyFailed": 120023,
           "levelUp": 120109}
LARGE = ("accept", "complete", "commenced", "dutyComplete", "dutyFailed")
LEVEL = ("levelUp",)
OFFICIAL = {"deDE": "de", "frFR": "fr", "zhCN": "chs"}
WORDS = {
    "esES": ("Misión aceptada", "Misión completada", "Incursión iniciada", "Incursión completada",
             "Incursión fallida", "¡Nuevo nivel!"),
    "ptBR": ("Missão aceita", "Missão cumprida", "Incursão iniciada", "Incursão concluída", "Incursão fracassada",
             "Passou de nível!"),
    "ruRU": ("Задание принято", "Задание выполнено", "Испытание начато", "Испытание пройдено",
             "Испытание провалено", "Новый уровень!"),
    "koKR": ("퀘스트 수락", "퀘스트 완료", "공략 시작", "공략 완료", "공략 실패", "레벨업!"),
    "zhTW": ("接受任務!", "任務完成!", "挑戰開始!", "挑戰成功!", "挑戰失敗……", "升級!"),
}
FACES = {
    "esES": {"font": "Jupiter Pro Regular.otf", "case": "jupiter"},
    "ptBR": {"font": "Jupiter Pro Regular.otf", "case": "jupiter"},
    "ruRU": {"font": "Forum-Regular.ttf", "case": "scaled"},
    "koKR": {"font": "NotoSansKR-Medium.ttf", "case": "none", "size": 170, "level": 146, "drop": 11},
    "zhTW": {"font": "NotoSansTC-Medium.ttf", "case": "none", "size": 160, "level": 150, "drop": 8},
}
LINES = {
    "large": {"size": (720, 2560), "baseline": 430, "cap": 120.7, "small": 98, "cap_bold": 5.0, "small_bold": 3.2,
              "track": 12},
    "level": {"size": (256, 2560), "baseline": 176, "cap": 113.6, "small": 93.7, "cap_bold": 2.0, "small_bold": 2.0,
              "track": 5},
}
JUPITER_CAP = 0.789
JUPITER_SMALL = 0.653
SMALL_CAP_A = "\ue09b"
RAISED = "¡"
MITER = 4
CURVE_STEPS = 12
FORUM_BOLD = {"large": (6.0, 5.6), "level": (3.4, 3.2)}
SUPERSAMPLE = 3
MIDDLE = 1280
WIDEST = 2440
OPAQUE = 254

BLURS = (1.2, 2.5, 5, 10, 20)
INSIDE = 30
REACH = 60
FEATHER = 20
SAMPLES = 260000
TREES = {"n_estimators": 48, "min_samples_leaf": 4, "max_features": 0.5, "n_jobs": 8, "random_state": 0}
BACKDROP_COLOR = (140, 105, 0)
BACKDROP_CENTER = (1275, 365.3)
BACKDROP_REACH = (699.4, 108)
BACKDROP_FALLOFF = ((0, 59), (0.45, 59), (0.65, 55), (0.75, 50), (0.85, 41), (0.95, 31), (1.05, 20), (1.15, 12),
                    (1.25, 7), (1.35, 3), (1.45, 1), (1.6, 0), (1.8, 0))

SHEET = (1024, 2048)
ROWS = {"accept": (234, 0, 182, 0.68), "complete": (234, 182, 182, 0.68), "commenced": (234, 364, 182, 0.68),
        "dutyComplete": (234, 546, 182, 0.68), "dutyFailed": (234, 728, 182, 0.68), "levelUp": (46.7, 910, 114, 0.75)}
NARROWEST = 850
GLOW_ROOM = 75
HEADROOM = 4


def fetch(folder, language, name):
    path = os.path.join(folder, f"{language}_{BANNERS[name]}.png")
    if not os.path.exists(path):
        source = SOURCES.get(language, SOURCES[""])
        url = source % BANNERS[name] if language in SOURCES else source % (language, BANNERS[name])
        request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(request, timeout=60) as reply, open(path, "wb") as out:
            out.write(reply.read())
    return np.asarray(Image.open(path).convert("RGBA")).astype(np.float32)


def letters_of(pixels):
    return ndimage.binary_opening(pixels[..., 3] >= OPAQUE)


def draw_backdrop(size):
    rows, cols = np.mgrid[:size[0], :size[1]]
    away = np.hypot((cols - BACKDROP_CENTER[0]) / BACKDROP_REACH[0], (rows - BACKDROP_CENTER[1]) / BACKDROP_REACH[1])
    return PchipInterpolator(*zip(*BACKDROP_FALLOFF))(np.minimum(away, BACKDROP_FALLOFF[-1][0])).astype(np.float32)


def describe(mask):
    mask = mask.astype(np.float32)
    depth = ndimage.distance_transform_edt(mask > 0.5) - ndimage.distance_transform_edt(mask <= 0.5)
    layers = [np.clip(depth, -REACH, INSIDE)]
    for blur in BLURS:
        layers.append(ndimage.gaussian_filter(mask, blur))
        layers.append(ndimage.gaussian_filter(mask, blur, order=(0, 1)) * blur)
        layers.append(ndimage.gaussian_filter(mask, blur, order=(1, 0)) * blur)
    rows = np.repeat(np.arange(mask.shape[0], dtype=np.float32)[:, None], mask.shape[1], 1)
    layers.append(rows)
    return np.stack(layers, -1).astype(np.float32).reshape(mask.size, -1), depth


def learn(pictures, backdrop):
    rng = np.random.default_rng(0)
    share = SAMPLES // len(pictures)
    inside, body, outside, glow = [], [], [], []
    for picture in pictures:
        looks, depth = describe(letters_of(picture))
        flat = picture.reshape(-1, 4)

        spots = np.flatnonzero(depth >= 1)
        spots = rng.choice(spots, min(len(spots), share), False)
        inside.append(looks[spots])
        body.append(flat[spots, :3])

        shine = 1 - (1 - picture[..., 3] / 255) / np.maximum(1 - backdrop / 255, 1e-3)
        spots = np.flatnonzero((depth <= -1.5) & (depth > -REACH))
        spots = rng.choice(spots, min(len(spots), share), False)
        outside.append(looks[spots])
        glow.append(np.c_[np.clip(shine, 0, 1).ravel()[spots] * 255, flat[spots, :3]])
    return (ExtraTreesRegressor(**TREES).fit(np.concatenate(inside), np.concatenate(body)),
            ExtraTreesRegressor(**TREES).fit(np.concatenate(outside), np.concatenate(glow)))


def spread(values, known):
    rows, cols = ndimage.distance_transform_edt(~known, return_distances=False, return_indices=True)
    return values[rows, cols]


def paint(model, cover, backdrop):
    looks, depth = describe(cover)
    shape = cover.shape

    body = np.zeros((cover.size, 3), np.float32)
    known = depth >= 1
    body[known.ravel()] = model[0].predict(looks[known.ravel()])
    body = spread(body.reshape(*shape, 3), known)

    glow = np.zeros((cover.size, 4), np.float32)
    known = (depth <= -1.5) & (depth > -REACH)
    glow[known.ravel()] = model[1].predict(looks[known.ravel()])
    glow = glow.reshape(*shape, 4)
    glow = np.where(known[..., None], glow, spread(glow, known))

    near = np.clip((depth + REACH) / FEATHER, 0, 1)
    shine = glow[..., 0] / 255 * near
    under = 1 - (1 - shine) * (1 - backdrop / 255)
    share = (shine / np.maximum(under, 1e-4))[..., None]
    share = np.clip(share, 0, 1)
    color = glow[..., 1:] * share + np.array(BACKDROP_COLOR) * (1 - share)

    alpha = cover + (1 - cover) * under
    mixed = body * cover[..., None] + color * ((1 - cover) * under)[..., None]
    return np.dstack([mixed / np.maximum(alpha, 1e-4)[..., None], alpha * 255]).clip(0, 255)


def polygons(outline):
    outline.convertConicsToQuads()
    contours = []
    for verb, points in outline:
        if verb == pathops.PathVerb.MOVE:
            contours.append([points[0]])
        elif verb == pathops.PathVerb.LINE:
            contours[-1].append(points[0])
        elif verb != pathops.PathVerb.CLOSE:
            hull = np.array([contours[-1][-1], *points])
            for step in range(1, CURVE_STEPS + 1):
                level = hull
                while len(level) > 1:
                    level = level[:-1] + (level[1:] - level[:-1]) * step / CURVE_STEPS
                contours[-1].append(tuple(level[0]))
    return contours


def stroke(font, letter, size, bold):
    scale = size * SUPERSAMPLE / font["unitsPerEm"]
    outline = pathops.Path()
    font["glyphs"][font["letters"][ord(letter)]].draw(outline.getPen(glyphSet=font["glyphs"]))
    outline.simplify()
    if bold > 0:
        edge = pathops.Path(outline)
        edge.stroke(2 * bold * SUPERSAMPLE / scale, pathops.LineCap.BUTT_CAP, pathops.LineJoin.MITER_JOIN, MITER)
        outline = pathops.op(outline, edge, pathops.PathOp.UNION)

    left, low, right, high = (side * scale for side in outline.bounds)
    shift = -low if letter in RAISED else 0
    pad = 2 * SUPERSAMPLE
    size = (int(right - left) + 2 * pad, int(high - low) + 2 * pad)
    origin = (pad - int(left), pad + int(high + shift))

    even = np.zeros((size[1], size[0]), bool)
    for contour in polygons(outline):
        points = [(origin[0] + x * scale, origin[1] - (y * scale + shift)) for x, y in contour]
        layer = Image.new("1", size)
        ImageDraw.Draw(layer).polygon(points, fill=1)
        even ^= np.asarray(layer)
    return even, origin


def style(face, line, letter):
    if face["case"] == "none":
        size = face["level"] if line is LINES["level"] else face["size"]
        return letter, size, 0, size
    large = letter.isupper()
    if face["case"] == "jupiter":
        shown = {"a": SMALL_CAP_A}.get(letter, face["map"].get(letter, letter)) if letter.islower() else letter
        if large or not letter.islower():
            return shown, line["cap"] / JUPITER_CAP, line["cap_bold"], line["small"] / JUPITER_SMALL
        return shown, line["small"] / JUPITER_SMALL, line["small_bold"], line["small"] / JUPITER_SMALL
    bold = FORUM_BOLD["level" if line is LINES["level"] else "large"]
    if large or not letter.islower():
        size = (line["cap"] + 2 * line["cap_bold"] - 2 * bold[0]) / face["height"]
        return letter, size, bold[0], size
    size = (line["small"] + 2 * line["small_bold"] - 2 * bold[1]) / face["height"]
    return letter.upper(), size, bold[1], size


def set_line(face, line, words):
    height, width = line["size"]
    placed, pen = [], 0
    for letter in words:
        shown, size, bold, pitch = style(face, line, letter)
        shape, origin = stroke(face["face"], shown, size, bold)
        placed.append((shape, origin, pen))
        advance = face["face"]["advances"][face["face"]["letters"][ord(shown)]][0] / face["face"]["unitsPerEm"]
        pen += advance * pitch + (line["track"] if face["case"] != "none" else 0)
    baseline = line["baseline"] + face.get("drop", 0)

    canvas = np.zeros((height * SUPERSAMPLE, width * 2 * SUPERSAMPLE), bool)
    for shape, origin, at in placed:
        rows, cols = np.nonzero(shape)
        x = int(round((at + 200) * SUPERSAMPLE)) - origin[0]
        y = baseline * SUPERSAMPLE - origin[1]
        canvas[rows + y, cols + x] = True
    filled = np.flatnonzero(canvas.any(0))
    span = (filled[-1] - filled[0] + 1) / SUPERSAMPLE
    start = filled[0] - int(round((MIDDLE - span / 2) * SUPERSAMPLE))
    canvas = np.roll(canvas, -start, 1)[:, :width * SUPERSAMPLE]
    cover = canvas.reshape(height, SUPERSAMPLE, width, SUPERSAMPLE).mean((1, 3))
    return cover.astype(np.float32), span


def lay_sheet(pictures):
    sheet = np.zeros((*SHEET, 4), np.float32)
    widths = {}
    for name, picture in pictures.items():
        mask = letters_of(picture)
        reach = np.abs(np.flatnonzero(mask.any(0)) - MIDDLE).max() + GLOW_ROOM
        half = min(max(reach, NARROWEST if name in LARGE else 0), MIDDLE)
        top, row, height, scale = ROWS[name]
        top = min(top, np.flatnonzero(mask.any(1))[0] - HEADROOM)
        box = (MIDDLE - half, top, MIDDLE + half, top + height / scale)
        width = int(round(2 * half * scale))

        loose = picture.copy()
        loose[..., :3] *= picture[..., 3:] / 255
        planes = [Image.fromarray(loose[..., i]).resize((width, height), Image.LANCZOS, box=box) for i in range(4)]
        small = np.dstack([np.asarray(plane) for plane in planes])
        alpha = np.clip(small[..., 3:], 0, 255)
        color = np.clip(small[..., :3] / np.maximum(alpha / 255, 1e-3), 0, 255)
        sheet[row:row + height, :width] = np.dstack([color, alpha])
        widths[name] = width
    pixels = np.rint(sheet).astype(np.uint8)
    pixels[..., :3] = title_script.fill_clear(pixels[..., :3], pixels[..., 3])
    return pixels, widths


def jupiter_map(banner_lua):
    source = open(banner_lua, encoding="utf-8").read()
    source = source[source.index("map = {"):source.index("diamonds = {")]

    def plain(text):
        return bytes(int(code) for code in re.findall(r"\\(\d+)", text)).decode("utf-8")

    pairs = re.findall(r'\["((?:\\\d+)+)"\] = "((?:\\\d+)+)"', source)
    return {plain(key): plain(value) for key, value in pairs}


def main(art, fonts, banner_lua, textures, picked):
    os.makedirs(textures, exist_ok=True)
    names = list(BANNERS)
    pictures = {language: {name: fetch(art, language, name) for name in names} for language in ("en", "de", "fr", "chs")}
    backdrop = draw_backdrop(LINES["large"]["size"])
    bare = np.zeros(LINES["level"]["size"], np.float32)
    models = {}

    def model(script, kind):
        if (script, kind) not in models:
            languages = ("chs",) if script == "none" and kind == "large" else ("en", "de", "fr")
            moments = LARGE if kind == "large" else LEVEL
            chosen = [pictures[language][name] for language in languages for name in moments]
            models[script, kind] = learn(chosen, backdrop if kind == "large" else bare)
        return models[script, kind]

    for locale in picked or [*OFFICIAL, *WORDS]:
        if locale in OFFICIAL:
            drawn = pictures[OFFICIAL[locale]]
        else:
            face = dict(FACES[locale])
            font = TTFont(os.path.join(fonts, face["font"]))
            face["face"] = {"glyphs": font.getGlyphSet(), "letters": font.getBestCmap(), "advances": font["hmtx"],
                            "unitsPerEm": font["head"].unitsPerEm}
            face["map"] = jupiter_map(banner_lua)
            face["height"] = getattr(font["OS/2"], "sCapHeight", 0) / font["head"].unitsPerEm
            drawn = {}
            for name, words in zip(names, WORDS[locale]):
                kind = "level" if name in LEVEL else "large"
                cover, span = set_line(face, LINES[kind], words)
                assert span <= WIDEST, (locale, words, span)
                drawn[name] = paint(model(face["case"], kind), cover, backdrop if kind == "large" else bare)
        sheet, widths = lay_sheet(drawn)
        title_script.write_blp(os.path.join(textures, f"Banners_{locale}.blp"), sheet)
        Image.fromarray(sheet).save(os.path.join(art, f"sheet_{locale}.png"))
        print(locale, widths, flush=True)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5:])
