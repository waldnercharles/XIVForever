import sys

from PIL import Image

ANTS = {"left": 144, "top": 96, "cell": 96, "columns": 3, "frames": 8}
COLUMNS = 4
SIZE = (512, 256)
HUE = round(210 / 360 * 255)


def cells(sheet):
    out = []
    for frame in range(ANTS["frames"]):
        row, column = divmod(frame, ANTS["columns"])
        x = ANTS["left"] + column * ANTS["cell"]
        y = ANTS["top"] + row * ANTS["cell"]
        out.append(sheet.crop((x, y, x + ANTS["cell"], y + ANTS["cell"])))
    return out


def recolour(cell):
    _, s, v = cell.convert("RGB").convert("HSV").split()
    hue = Image.new("L", cell.size, HUE)
    out = Image.merge("HSV", (hue, s, v)).convert("RGBA")
    out.putalpha(cell.getchannel("A"))
    return out


def sheet_of(frames):
    out = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    cell = ANTS["cell"]
    for frame, image in enumerate(frames):
        row, column = divmod(frame, COLUMNS)
        out.paste(image, (column * cell, row * cell))
    return out


if __name__ == "__main__":
    frame_sheet, out = sys.argv[1], sys.argv[2]
    frames = [recolour(cell) for cell in cells(Image.open(frame_sheet).convert("RGBA"))]
    sheet_of(frames).save(out, compression="tga_rle")
    print("blue ants written to", out)
