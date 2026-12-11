import math
import os
import sys

from PIL import Image

SIZE = 64
RAMP = 48
SPREAD = SIZE / 6
RISE = RAMP / 6


def ncdf(t):
    return 0.5 * (1 + math.erf(t / math.sqrt(2)))


def gauss(t):
    return math.exp(-0.5 * t * t)


def bake(media):
    edge = gauss((SIZE / 2) / SPREAD)
    low = ncdf(-RAMP / 2 / RISE)
    high = ncdf(RAMP / 2 / RISE)
    column = [(gauss((y + 0.5 - SIZE / 2) / SPREAD) - edge) / (1 - edge) for y in range(SIZE)]
    row = [(ncdf((min(x + 0.5, RAMP) - RAMP / 2) / RISE) - low) / (high - low) for x in range(SIZE)]

    image = Image.new("RGBA", (SIZE, SIZE))
    image.putdata([(255, 255, 255, round(255 * max(0.0, column[y]) * row[x])) for y in range(SIZE) for x in range(SIZE)])

    image.save(os.path.join(media, "Textures", "GuideGlow.tga"), compression="tga_rle")


if __name__ == "__main__":
    bake(sys.argv[1])
