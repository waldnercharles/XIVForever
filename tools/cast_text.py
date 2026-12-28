import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

SCALE = 2.4
SS = 4
ATLAS = (512, 256)
FILL = np.array([246.0, 242.0, 235.0])
EDGE = np.array([180.0, 151.0, 64.0])
GLOW_AT = [0.0, 0.125, 0.375, 0.625, 0.875, 1.125, 1.375, 1.625, 1.875]
GLOW = [0.9, 0.84, 0.62, 0.39, 0.23, 0.15, 0.09, 0.03, 0.0]

TIMER_FONT = "EurostileExtended.ttf"
LABEL_FONT = "MiedingerMedium.ttf"
DIGIT = {"y": 0, "w": 50, "h": 48, "size": 20}
DOT = {"x": 0, "y": 48, "w": 26, "h": 40, "size": 20}
CASTING = {"x": 32, "y": 48, "w": 476, "h": 40, "size": 12}
INTERRUPTED = {"x": 0, "y": 88, "w": 500, "h": 60, "size": 18}
PAD = 4
CASTING_ROOM = 1.03
ENGLISH = "enUS"
WORDS = {
    ENGLISH: (LABEL_FONT, "CASTING", "INTERRUPTED"),
    "deDE": (LABEL_FONT, "FORTSCHRITT", "ABBRUCH"),
    "frFR": (LABEL_FONT, "LANCEMENT", "INTERRUPTION"),
    "esES": (LABEL_FONT, "LANZANDO", "INTERRUMPIDO"),
    "ptBR": (LABEL_FONT, "LANÇANDO", "INTERROMPIDO"),
    "ruRU": ("NotoSans-Medium.ttf", "ПРИМЕНЕНИЕ", "ПРЕРВАНО"),
    "koKR": ("NotoSansKR-Medium.ttf", "시전 중", "취소"),
    "zhCN": ("NotoSansSC-Medium.ttf", "发动中", "中断"),
    "zhTW": ("NotoSansTC-Medium.ttf", "發動中", "中斷"),
}


def font(path, size):
    return ImageFont.truetype(path, round(size * SCALE * SS))


def piece(face, text, w, h, pad, level=None):
    canvas = Image.new("L", (w * SS, h * SS), 0)
    _, top, _, bottom = (level or face).getbbox("H", anchor="ls")
    baseline = h * SS / 2 - (top + bottom) / 2
    ImageDraw.Draw(canvas).text((pad * SS, baseline), text, font=face, fill=255, anchor="ls")
    cover = np.asarray(canvas).astype(np.float64) / 255

    distance = ndimage.distance_transform_edt(cover < 0.5) / (SS * SCALE)
    glow = np.interp(distance, GLOW_AT, GLOW)
    alpha = cover + (1 - cover) * glow
    color = cover[:, :, None] * FILL + ((1 - cover) * glow)[:, :, None] * EDGE

    alpha = alpha.reshape(h, SS, w, SS).mean((1, 3))
    color = color.reshape(h, SS, w, SS, 3).mean((1, 3))
    rgb = color / np.maximum(alpha, 1e-6)[:, :, None]
    return np.dstack([rgb, alpha * 255])


def place(atlas, x, y, pixels):
    h, w = pixels.shape[:2]
    atlas[y:y + h, x:x + w] = pixels


def bake(fonts, out_path, locale):
    atlas = np.zeros((ATLAS[1], ATLAS[0], 4))
    timer = font(fonts + TIMER_FONT, DIGIT["size"])
    advance = timer.getlength("0") / SS
    pad = (DIGIT["w"] - advance) / 2
    for digit in range(10):
        place(atlas, digit * DIGIT["w"], DIGIT["y"], piece(timer, str(digit), DIGIT["w"], DIGIT["h"], pad))
    dot_advance = timer.getlength(".") / SS
    dot_pad = (DOT["w"] - dot_advance) / 2
    place(atlas, DOT["x"], DOT["y"], piece(timer, ".", DOT["w"], DOT["h"], dot_pad))

    path, casting, interrupted = WORDS[locale]
    level = font(fonts + path, CASTING["size"])
    room = font(fonts + LABEL_FONT, CASTING["size"]).getlength(WORDS[ENGLISH][1]) * CASTING_ROOM
    small = CASTING["size"]
    face = level
    while face.getlength(casting) > room:
        small -= 0.25
        face = font(fonts + path, small)
    place(atlas, CASTING["x"], CASTING["y"], piece(face, casting, CASTING["w"], CASTING["h"], PAD, level))

    middle = font(fonts + LABEL_FONT, INTERRUPTED["size"]).getlength(WORDS[ENGLISH][2]) / SS / 2
    size = INTERRUPTED["size"]
    face = font(fonts + path, size)
    while middle - face.getlength(interrupted) / SS / 2 < 0:
        size -= 0.5
        face = font(fonts + path, size)
    start = PAD + middle - face.getlength(interrupted) / SS / 2
    place(atlas, INTERRUPTED["x"], INTERRUPTED["y"], piece(face, interrupted, INTERRUPTED["w"], INTERRUPTED["h"], start))
    print(locale, "label size", small, "shout size", size)

    pixels = np.clip(np.round(atlas), 0, 255).astype(np.uint8)
    Image.fromarray(pixels, "RGBA").save(out_path, compression="tga_rle")


if __name__ == "__main__":
    for locale in WORDS:
        name = "CastText" if locale == ENGLISH else "CastText_" + locale
        bake(sys.argv[1], f"{sys.argv[2]}/{name}.tga", locale)
