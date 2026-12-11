import math
import os
import sys

from PIL import Image

RING_AT = (160, 0)
HEIGHT = 64
MARGIN_X = 8
MARGIN_TOP = 10
CAP = 22
MIDDLE = 4
FIELD_RIGHT_CAP = 64
FIELD_MIDDLE = 43
LEFT, TOP, RIGHT, BOTTOM = 3.75, 1.5, 81.75, 42.0
RADIUS = 18
GLOW_ROW = 24
GLOW_EDGE = 12
SAMPLES = 4


def premultiplied(pixel):
    r, g, b, a = (v / 255 for v in pixel)
    return (r * a, g * a, b * a, a)


def glow_at(curve, outside):
    p = GLOW_EDGE - 0.5 - outside
    if p < 0 or p > len(curve) - 1:
        return (0.0, 0.0, 0.0, 0.0)
    i = int(p)
    j = min(i + 1, len(curve) - 1)
    t = p - i
    return tuple(curve[i][k] * (1 - t) + curve[j][k] * t for k in range(4))


def field_x(x):
    if x < CAP + MARGIN_X:
        return x - MARGIN_X
    if x < CAP + MARGIN_X + MIDDLE:
        return FIELD_MIDDLE
    return FIELD_RIGHT_CAP + x - (CAP + MARGIN_X + MIDDLE)


def outside_pill(x, y):
    qx = abs(x - (LEFT + RIGHT) / 2) - ((RIGHT - LEFT) / 2 - RADIUS)
    qy = abs(y - (TOP + BOTTOM) / 2) - ((BOTTOM - TOP) / 2 - RADIUS)
    return math.hypot(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - RADIUS


def bake(media):
    path = os.path.join(media, "Textures", "Menu", "Input.tga")
    atlas = Image.open(path).convert("RGBA")
    curve = [premultiplied(atlas.getpixel((x, GLOW_ROW))) for x in range(2 * GLOW_EDGE + 1)]

    width = 2 * (CAP + MARGIN_X) + MIDDLE
    count = SAMPLES * SAMPLES
    pixels = []
    for y in range(HEIGHT):
        for x in range(width):
            total = [0.0, 0.0, 0.0, 0.0]
            for sy in range(SAMPLES):
                for sx in range(SAMPLES):
                    fx = field_x(x + (sx + 0.5) / SAMPLES)
                    fy = y + (sy + 0.5) / SAMPLES - MARGIN_TOP
                    value = glow_at(curve, outside_pill(fx, fy))
                    for k in range(4):
                        total[k] += value[k]
            if total[3] <= 0:
                pixels.append((0, 0, 0, 0))
                continue
            pixels.append(tuple(round(255 * total[k] / total[3]) for k in range(3)) + (round(255 * total[3] / count),))

    ring = Image.new("RGBA", (width, HEIGHT))
    ring.putdata(pixels)
    atlas.paste(ring, RING_AT)
    atlas.save(path, compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
