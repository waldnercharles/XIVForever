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
CASTING = {"x": 32, "y": 48, "w": 208, "h": 40, "size": 12, "text": "CASTING"}
INTERRUPTED = {"x": 0, "y": 88, "w": 500, "h": 60, "size": 18, "text": "INTERRUPTED"}


def font(path, size):
    return ImageFont.truetype(path, round(size * SCALE * SS))


def piece(face, text, w, h, pad):
    canvas = Image.new("L", (w * SS, h * SS), 0)
    _, top, _, bottom = face.getbbox("H", anchor="ls")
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


def bake(fonts, out_path):
    atlas = np.zeros((ATLAS[1], ATLAS[0], 4))
    timer = font(fonts + TIMER_FONT, DIGIT["size"])
    advance = timer.getlength("0") / SS
    pad = (DIGIT["w"] - advance) / 2
    for digit in range(10):
        place(atlas, digit * DIGIT["w"], DIGIT["y"], piece(timer, str(digit), DIGIT["w"], DIGIT["h"], pad))
    print("digit advance", advance / SCALE, "pad", pad)

    dot_advance = timer.getlength(".") / SS
    dot_pad = (DOT["w"] - dot_advance) / 2
    place(atlas, DOT["x"], DOT["y"], piece(timer, ".", DOT["w"], DOT["h"], dot_pad))
    print("dot advance", dot_advance / SCALE, "pad", dot_pad)

    for word in (CASTING, INTERRUPTED):
        face = font(fonts + LABEL_FONT, word["size"])
        width = face.getlength(word["text"]) / SS
        assert width + 8 <= word["w"]
        place(atlas, word["x"], word["y"], piece(face, word["text"], word["w"], word["h"], 4))
        print(word["text"], "width", width / SCALE)

    pixels = np.clip(np.round(atlas), 0, 255).astype(np.uint8)
    Image.fromarray(pixels, "RGBA").save(out_path, compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1], sys.argv[2])
