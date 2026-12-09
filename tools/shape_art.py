import os
import sys

import numpy as np
from PIL import Image

SS = 8
FRAME_CELL = 96
FRAME_RECT = (6.5, 5.5, 89.5, 86.5)
FRAME_RADIUS = 10.0
SLOT_ICON = (8.0, 6.0, 88.0, 86.0)
MASK_SIZE = 128
BOX_SIZE = 64
BOX_INSET = 4.0
BOX_RADIUS = 16.0
BOX_FEATHER = 3.5
BAND_SIZE = (16, 64)
BAND_FEATHER = 5.0


def rounded(size, span, rect, radius, feather):
    scale = size / span
    n = size * SS
    centers = (np.arange(n) + 0.5) / SS / scale
    x, y = np.meshgrid(centers, centers)
    left, top, right, bottom = rect
    cx, cy = (left + right) / 2, (top + bottom) / 2
    hx, hy = (right - left) / 2 - radius, (bottom - top) / 2 - radius
    qx = np.abs(x - cx) - hx
    qy = np.abs(y - cy) - hy
    outside = np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - radius
    cover = np.clip(0.5 - outside * scale / feather, 0, 1)
    return cover.reshape(size, SS, size, SS).mean((1, 3))


def band(size, feather):
    width, height = size
    rows = (np.arange(height) + 0.5)
    edge = np.clip(np.minimum(rows, height - rows) / feather, 0, 1)
    ramp = edge * edge * (3 - 2 * edge)
    return np.tile(ramp[:, None], (1, width))


def save(path, alpha):
    a = np.round(alpha * 255).astype(np.uint8)
    white = np.full_like(a, 255)
    Image.fromarray(np.dstack([white, white, white, a]), "RGBA").save(path, compression="tga_rle")


def icon_rect():
    left, top, right, bottom = SLOT_ICON
    x0, y0, x1, y1 = FRAME_RECT
    return (x0 - left, y0 - top, x1 - left, y1 - top)


def bake(media):
    textures = os.path.join(media, "Textures")
    save(os.path.join(textures, "IconMask.tga"), rounded(MASK_SIZE, FRAME_CELL, FRAME_RECT, FRAME_RADIUS, 1.0))
    span = SLOT_ICON[2] - SLOT_ICON[0]
    save(os.path.join(textures, "Crossbar", "IconSwipe.tga"), rounded(MASK_SIZE, span, icon_rect(), FRAME_RADIUS, 1.0))
    box = (BOX_INSET, BOX_INSET, BOX_SIZE - BOX_INSET, BOX_SIZE - BOX_INSET)
    save(os.path.join(textures, "Menu", "Box.tga"), rounded(BOX_SIZE, BOX_SIZE, box, BOX_RADIUS, BOX_FEATHER))
    save(os.path.join(textures, "Menu", "BandMask.tga"), band(BAND_SIZE, BAND_FEATHER))


if __name__ == "__main__":
    bake(sys.argv[1])
