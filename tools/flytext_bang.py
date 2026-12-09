import math
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

CELL = 64
EM = 52
SUPER = 8
SLANT = math.radians(14)
GLOW_SIGMA = 0.08
GLOW_GAIN = 2.5


def coverage(font_path):
    size = CELL * SUPER
    em = EM * SUPER
    img = Image.new("L", (size * 2, size * 2), 0)
    font = ImageFont.truetype(font_path, em)
    ImageDraw.Draw(img).text((size, size), "!", font=font, fill=255, anchor="ls")
    shear = math.tan(SLANT)
    img = img.transform(img.size, Image.AFFINE, (1, shear, -shear * size, 0, 1, 0), resample=Image.BICUBIC)
    left, top, right, bottom = img.getbbox()
    cx, cy = (left + right) / 2, (top + bottom) / 2
    box = (int(round(cx - size / 2)), int(round(cy - size / 2)))
    img = img.crop((box[0], box[1], box[0] + size, box[1] + size))
    return img.resize((CELL, CELL), Image.BOX)


def glow(core):
    blurred = core.filter(ImageFilter.GaussianBlur(GLOW_SIGMA * EM))
    alpha = np.clip(np.asarray(blurred).astype(float) * GLOW_GAIN, 0, 255)
    return Image.fromarray(alpha.astype(np.uint8))


def atlas(core, halo):
    out = Image.new("RGBA", (CELL * 2, CELL), (255, 255, 255, 0))
    white = Image.new("L", (CELL, CELL), 255)
    out.paste(Image.merge("RGBA", (white, white, white, core)), (0, 0))
    out.paste(Image.merge("RGBA", (white, white, white, halo)), (CELL, 0))
    return out


if __name__ == "__main__":
    source, target = sys.argv[1], sys.argv[2]
    core = coverage(source)
    atlas(core, glow(core)).save(target, compression="tga_rle")
    print("wrote", target)
