import os
import sys
from concurrent.futures import ThreadPoolExecutor
from io import BytesIO
import struct

import numpy as np
from PIL import Image

import npc_art

EMOTES = {
    "wave": 246216, "hello": 246336, "goodbye": 246215, "welcome": 246241, "bow": 246205, "salute": 246231, "thanks": 246413,
    "cheer": 246206, "applaud": 246207, "congratulate": 246229, "commend": 246243, "toast": 246361, "victory": 246286,
    "huzzah": 246275, "nod": 246242, "no": 246224, "point": 246227, "shrug": 246233, "ponder": 246239, "confused": 246217,
    "beckon": 246208, "laugh": 246221, "chuckle": 246220, "cry": 246210, "angry": 246202, "blush": 246204,
    "surprised": 246201, "scared": 246108, "pray": 246264, "dance": 246211, "kiss": 246249, "flirt": 246118, "flex": 246303,
    "taunt": 246105, "roar": 246440, "cackle": 246473, "joke": 246125, "grovel": 246251, "kneel": 246219, "hug": 246277,
    "boop": 246228, "beg": 246305, "sleep": 246213, "sit": 246256, "highfive": 246372, "facepalm": 246301, "help": 246226,
    "incoming": 246112, "wait": 246428,
}
COMMANDS = {
    "character": 1, "bags": 2, "keyitems": 3, "spellbook": 4, "quests": 5, "achievements": 6, "map": 7, "guild": 8, "emotes": 9,
    "signs": 10, "stance": 16, "friends": 18, "professions": 22, "logout": 27, "keybind": 28,
    "macros": 30, "hudLayout": 31, "groupFinder": 46, "calendar": 47, "settings": 48, "pvpFlag": 53, "readyCheck": 56,
    "collections": 58, "countdown": 70, "nextEnemy": 113, "prevEnemy": 114, "mount": 118, "assist": 133, "clearTarget": 135,
}
SIZE = 128
CROP = 0.06
FETCHES = 6


def framed(icon):
    filled = Image.fromarray(npc_art.straight(npc_art.premultiplied(icon))[..., :3])
    inner = round(SIZE * (1 - 2 * CROP))
    edge = (SIZE - inner) // 2
    art = np.asarray(filled.resize((inner, inner), Image.LANCZOS))
    return np.pad(art, ((edge, SIZE - inner - edge), (edge, SIZE - inner - edge), (0, 0)), mode="edge")


def compressed(level):
    file = BytesIO()
    Image.fromarray(level).convert("RGB").save(file, "DDS", pixel_format="DXT1")
    return file.getvalue()[128:]


def write_blp(path, art):
    levels, size = [], SIZE
    while size >= 1:
        shrunk = np.asarray(Image.fromarray(art).resize((size, size), Image.LANCZOS))
        whole = max(4, size)
        levels.append(compressed(np.pad(shrunk, ((0, whole - size), (0, whole - size), (0, 0)), mode="edge")))
        size //= 2

    offsets, position = [], npc_art.BLP_HEADER + npc_art.BLP_PALETTE
    for level in levels:
        offsets.append(position)
        position += len(level)
    spare = [0] * (npc_art.BLP_LEVELS - len(levels))
    header = struct.pack("<4sIBBBBII", b"BLP2", 1, 2, 0, 0, 1, SIZE, SIZE)
    header += struct.pack("<16I", *(offsets + spare))
    header += struct.pack("<16I", *([len(level) for level in levels] + spare))
    with open(path, "wb") as out:
        out.write(header + bytes(npc_art.BLP_PALETTE) + b"".join(levels))


if __name__ == "__main__":
    folder = os.path.join(sys.argv[1], "Textures", "Actions")
    os.makedirs(folder, exist_ok=True)
    wanted = {**EMOTES, **COMMANDS}
    with ThreadPoolExecutor(FETCHES) as pool:
        for name, icon in zip(wanted, pool.map(npc_art.fetch, wanted.values())):
            write_blp(os.path.join(folder, name + ".blp"), framed(icon))
    print(len(wanted), "icons")
