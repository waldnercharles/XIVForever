import argparse
import concurrent.futures
import glob
import math
import os
import re
import shutil
import struct
import subprocess
import sys
import zlib

SHEETS = "ffxiv/0a0000.win32"
INDEX = "ffxiv/0c0000.win32.index2"
BGM_SHEET = "exd/bgm"
SILENCE = "Silence"
TRACK_SOURCE = "XIVForever/Music.lua"
TOC_SOURCE = "XIVForever/XIVForever.toc"
PACK = "XIVForever_Music"
UNCOMPRESSED = 32000
BINARY = 2
VORBIS = 0x06
HCA = 0x1A
HCA_BLOCK = 1024
LENGTH = 360
QUALITY = 4
TRACK_SIZE = 7 * 1000 * 1000
GB = 1000 * 1000 * 1000
WORKERS = 4
PART = ".part"
GAME_FOLDER = os.path.join("SquareEnix", "FINAL FANTASY XIV - A Realm Reborn")
PROGRAM_FOLDERS = ["Program Files (x86)", "Program Files", ""]
STEAM_GAMES = "FINAL FANTASY XIV*"
WINDOWS_INSTALLS = [
    r"SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{2B41E132-07DF-4925-A3D3-F2D1765CCDFE}",
    r"SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 39210",
    r"SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 312060",
]
HOME_STEAMS = [
    ".local/share/Steam",
    ".steam/steam",
    ".var/app/com.valvesoftware.Steam/.local/share/Steam",
    "Library/Application Support/Steam",
]
HOME_GAMES = [
    ".xlcore/ffxiv",
    ".wine/drive_c/Program Files (x86)/" + GAME_FOLDER,
    "Games/final-fantasy-xiv-online/drive_c/Program Files (x86)/" + GAME_FOLDER,
    "Library/Application Support/XIV on Mac/ffxiv",
    "Library/Application Support/FINAL FANTASY XIV ONLINE/Bottles/published_Final_Fantasy/drive_c/Program Files (x86)/"
    + GAME_FOLDER,
]
WOW_FOLDER = "World of Warcraft"
WOW_ADDONS = os.path.join("_forever_", "Interface", "AddOns")
WINDOWS_WOW_PARENTS = ["Program Files (x86)", "Program Files", "", "Games"]
PREFIX_WOW = os.path.join("drive_c", "Program Files (x86)", WOW_FOLDER)
HOME_PREFIXES = [
    ".wine",
    "Games/battlenet",
    "Games/battle-net",
    ".local/share/bottles/bottles/*",
    ".var/app/com.usebottles.bottles/data/bottles/bottles/*",
]
KEY = bytes.fromhex(
    "3a323232037e12f7b2e2a267323222323252161b3ca1547b1b97a6931a4baaa6"
    "7a7b1b97a6f702bbaaa6bbf72a51be03f42a51be03f42a51be12065627323236"
    "32b21a3bbc91d47b58fc0b552a15bc40920b5b7c0a951235b863d20b3bf0c714"
    "515c948694595cfc1b173a3f6b3732323032727a13b726607a13b72650ba13b4"
    "2a50ba13b52e40fa1395ae4038189a92b03800fa12b17e00db96a17c08db9a91"
    "bc08d81a86e270391f86e0787e03e764519c8f346f4e41fc0bd5ae41fc0bd5ae"
    "41fc3b70716433321232323670342b5622703a13b72660ba1b94aa403800fab2"
    "e2a26732321232b23232323275a3267b8326f9832effe3167dc01e632107e301")


def find_ffmpeg():
    bundled = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ffmpeg.exe" if os.name == "nt" else "ffmpeg")
    if os.path.exists(bundled):
        return bundled
    found = shutil.which("ffmpeg")
    if not found:
        sys.exit("ffmpeg isn't installed. Use the XIV Forever Music Importer download, which comes with it, "
                 "or install ffmpeg.")
    return found


def ask(question):
    if not sys.stdin.isatty():
        return ""
    return os.path.expanduser(input(question).strip().strip("\"'"))


def ask_folder(question, miss, find):
    while True:
        answer = ask(question)
        if not answer:
            return None
        found = find(answer)
        if found:
            return found
        print(miss)


def choose(options):
    for number, option in enumerate(options, 1):
        print("  %d. %s" % (number, option))
    while True:
        answer = ask("Type its number and press Enter: ")
        if not answer:
            return None
        if answer.isdigit() and 1 <= int(answer) <= len(options):
            return options[int(answer) - 1]


def sqpack_in(folder):
    for candidate in (os.path.join(folder, "game", "sqpack"), os.path.join(folder, "sqpack"), folder):
        if os.path.exists(os.path.join(candidate, INDEX)):
            return candidate
    return None


def registry(root, key, value):
    import winreg
    try:
        with winreg.OpenKey(root, key) as handle:
            return winreg.QueryValueEx(handle, value)[0]
    except OSError:
        return None


def steam_roots(home):
    roots = [os.path.join(home, folder) for folder in HOME_STEAMS]
    if os.name == "nt":
        import winreg
        roots.insert(0, registry(winreg.HKEY_CURRENT_USER, r"Software\Valve\Steam", "SteamPath"))
        roots.append(r"C:\Program Files (x86)\Steam")
    return [root for root in roots if root and os.path.isdir(root)]


def steam_libraries(root):
    libraries = [root]
    listing = os.path.join(root, "steamapps", "libraryfolders.vdf")
    if os.path.exists(listing):
        text = open(listing, encoding="utf-8", errors="replace").read()
        libraries += [path.replace("\\\\", "\\") for path in re.findall(r'"path"\s+"([^"]+)"', text)]
    return libraries


def game_folders():
    home = os.path.expanduser("~")
    folders = []
    if os.name == "nt":
        import winreg
        folders += [registry(winreg.HKEY_LOCAL_MACHINE, key, "InstallLocation") for key in WINDOWS_INSTALLS]
    for root in steam_roots(home):
        for library in steam_libraries(root):
            folders += sorted(glob.glob(os.path.join(library, "steamapps", "common", STEAM_GAMES)))
    if os.name == "nt":
        for letter in "CDEFGHIJKLMNOPQRSTUVWXYZ":
            folders += [os.path.join(letter + ":\\", program, GAME_FOLDER) for program in PROGRAM_FOLDERS]
    folders += [os.path.join(home, folder) for folder in HOME_GAMES]
    return [folder for folder in folders if folder]


def find_sqpack(game):
    if game:
        sqpack = sqpack_in(game)
        if not sqpack:
            sys.exit("No FFXIV music data under %s. Point --game at the folder that holds game/sqpack." % game)
        return sqpack
    for folder in game_folders():
        sqpack = sqpack_in(folder)
        if sqpack:
            return sqpack
    print("Couldn't find FFXIV.")
    sqpack = ask_folder("Paste FFXIV's install folder (the one with game in it) and press Enter, "
                        "or press Enter to stop: ", "No FFXIV game files there.", sqpack_in)
    if not sqpack:
        sys.exit("Run it again with --game and the folder that holds game/sqpack.")
    return sqpack


def wow_folders():
    home = os.path.expanduser("~")
    folders = []
    if os.name == "nt":
        for letter in "CDEFGHIJKLMNOPQRSTUVWXYZ":
            folders += [os.path.join(letter + ":\\", parent, WOW_FOLDER) for parent in WINDOWS_WOW_PARENTS]
    for root in steam_roots(home):
        for library in steam_libraries(root):
            folders += glob.glob(os.path.join(library, "steamapps", "compatdata", "*", "pfx", PREFIX_WOW))
    for prefix in HOME_PREFIXES:
        folders += glob.glob(os.path.join(home, prefix, PREFIX_WOW))
    folders.append(os.path.join("/Applications", WOW_FOLDER))
    return folders


def addons_in(folder):
    for candidate in (os.path.join(folder, WOW_ADDONS), os.path.join(folder, "Interface", "AddOns"), folder):
        if os.path.exists(os.path.join(candidate, TRACK_SOURCE)):
            return candidate
    return None


def find_addons(addons):
    if addons:
        found = addons_in(addons)
        if not found:
            sys.exit("No XIV Forever in %s. Point --addons at WoW Forever's folder or its Interface/AddOns folder."
                     % addons)
        return found
    found = {}
    for folder in wow_folders():
        candidate = os.path.join(folder, WOW_ADDONS)
        if os.path.exists(os.path.join(candidate, TRACK_SOURCE)):
            found.setdefault(os.path.realpath(candidate), candidate)
    if len(found) == 1:
        return next(iter(found.values()))
    if found:
        print("Found more than one WoW Forever. Which one gets the music?")
        chosen = choose(list(found.values()))
        if not chosen:
            sys.exit("Run it again with --addons and one of those folders.")
        return chosen
    print("Couldn't find WoW Forever with XIV Forever installed.")
    chosen = ask_folder("Paste WoW Forever's folder (the one with _forever_ in it) and press Enter, "
                        "or press Enter to stop: ", "No XIV Forever there.", addons_in)
    if not chosen:
        sys.exit("Run it again with --addons and WoW Forever's Interface/AddOns folder.")
    return chosen


def wanted(addons):
    source = open(os.path.join(addons, TRACK_SOURCE), encoding="utf-8").read()
    return sorted(set(re.findall(r'"(BGM_[A-Za-z0-9_]+)"', source)))


def interface_line(addons):
    for line in open(os.path.join(addons, TOC_SOURCE), encoding="utf-8"):
        if line.startswith("## Interface:"):
            return line.strip()
    sys.exit("No interface line in %s" % TOC_SOURCE)


def read_index(sqpack, archive):
    index = open(os.path.join(sqpack, archive + ".index2"), "rb").read()
    header_size = struct.unpack("<I", index[0x0C:0x10])[0]
    offset, length = struct.unpack("<II", index[header_size + 8:header_size + 16])
    entries = {}
    for p in range(offset, offset + length, 8):
        hashed, data = struct.unpack("<II", index[p:p + 8])
        entries[hashed] = data
    return entries


def path_hash(path):
    return ~zlib.crc32(path.lower().encode()) & 0xFFFFFFFF


def read_file(sqpack, archive, data):
    dat = open(os.path.join(sqpack, "%s.dat%d" % (archive, (data & 0xE) >> 1)), "rb")
    offset = (data & ~0xF) * 8
    dat.seek(offset)
    header_size, kind, raw_size, _, _, blocks = struct.unpack("<IIIIII", dat.read(24))
    assert kind == BINARY
    table = dat.read(blocks * 8)

    out = bytearray()
    for i in range(blocks):
        block_offset = struct.unpack("<I", table[i * 8:i * 8 + 4])[0]
        dat.seek(offset + header_size + block_offset)
        _, _, compressed, uncompressed = struct.unpack("<IIII", dat.read(16))
        if compressed == UNCOMPRESSED:
            out += dat.read(uncompressed)
        else:
            out += zlib.decompress(dat.read(compressed), -15)
    assert len(out) == raw_size
    return bytes(out)


def sheet_pages(sqpack, entries, name):
    exh = read_file(sqpack, SHEETS, entries[path_hash(name + ".exh")])
    assert exh[:4] == b"EXHF"
    fixed, columns, pages = struct.unpack(">HHH", exh[6:12])
    at = 0x20 + columns * 4
    return fixed, [struct.unpack(">I", exh[at + i * 8:at + i * 8 + 4])[0] for i in range(pages)]


def track_paths(sqpack):
    entries = read_index(sqpack, SHEETS)
    fixed, pages = sheet_pages(sqpack, entries, BGM_SHEET)
    paths = {}
    for start in pages:
        exd = read_file(sqpack, SHEETS, entries[path_hash("%s_%d.exd" % (BGM_SHEET, start))])
        assert exd[:4] == b"EXDF"
        index_size = struct.unpack(">I", exd[8:12])[0]
        for at in range(0x20, 0x20 + index_size, 8):
            offset = struct.unpack(">I", exd[at + 4:at + 8])[0]
            size = struct.unpack(">I", exd[offset:offset + 4])[0]
            data = exd[offset + 6:offset + 6 + size]
            text = fixed + struct.unpack(">I", data[:4])[0]
            path = data[text:data.index(b"\0", text)].decode("utf-8")
            if path.endswith(".scd"):
                paths[os.path.basename(path)[:-4]] = path
    return paths


def music_archive(path):
    folder = path.split("/")[1]
    if folder == "ffxiv":
        return "ffxiv/0c0000.win32"
    return "%s/0c%02d00.win32" % (folder, int(folder[2:]))


def unxor(data, key_start, stream_size):
    key_xor = stream_size & 0x7F
    pad = bytes(KEY[(key_start + i) & 0xFF] ^ key_xor for i in range(256))
    stream = (pad * (len(data) // 256 + 1))[:len(data)]
    mixed = int.from_bytes(data, "little") ^ int.from_bytes(stream, "little")
    return mixed.to_bytes(len(data), "little")


def vorbis(scd, extra, stream_size):
    version, _, xor = struct.unpack("<BBB", scd[extra:extra + 3])
    seek_size, header_size = struct.unpack("<II", scd[extra + 0x10:extra + 0x18])
    start = extra + 0x20 + seek_size
    ogg = bytearray(scd[start:start + header_size + stream_size])

    if version == 2:
        for i in range(header_size):
            ogg[i] ^= xor
    elif version == 3:
        ogg = unxor(ogg, stream_size & 0x3F, stream_size)
    assert ogg[:4] == b"OggS"

    loop_start = re.search(rb"LoopStart=(\d+)", ogg[:header_size])
    loop_end = re.search(rb"LoopEnd=(\d+)", ogg[:header_size])
    loop = None
    if loop_start and loop_end:
        loop = (int(loop_start.group(1)), int(loop_end.group(1)))
    return bytes(ogg), loop


def hca(scd, extra, stream_size):
    start = extra + scd[extra + 1]
    header_size = struct.unpack("<H", scd[extra + 2:extra + 4])[0]
    header = scd[start:start + header_size]
    assert header[:4] == b"HCA\0"
    audio = header + unxor(scd[start + header_size:start + header_size + stream_size],
                           (stream_size & 0x3F) + header_size, stream_size)

    chunk = header.find(b"loop")
    loop = None
    if chunk >= 0:
        first, last, delay, padding = struct.unpack(">IIHH", header[chunk + 4:chunk + 16])
        loop = (first * HCA_BLOCK + delay, (last + 1) * HCA_BLOCK - padding)
    return audio, loop


def scd_audio(scd):
    assert scd[:8] == b"SEDBSSCF"
    tables = struct.unpack("<H", scd[0x0E:0x10])[0]
    offsets = struct.unpack("<I", scd[tables + 0x0C:tables + 0x10])[0]
    meta = struct.unpack("<I", scd[offsets:offsets + 4])[0]
    stream_size, channels, rate, codec, _, _, _, aux = struct.unpack("<IIIIIIIH", scd[meta:meta + 30])

    extra = meta + 0x20
    for _ in range(aux):
        extra += struct.unpack("<I", scd[extra + 4:extra + 8])[0]

    if codec == VORBIS:
        audio, loop = vorbis(scd, extra, stream_size)
    else:
        assert codec == HCA
        audio, loop = hca(scd, extra, stream_size)
    if loop and loop[1] <= loop[0]:
        loop = None
    return audio, channels, rate, loop


def render(ffmpeg, audio, channels, rate, loop, target):
    part = target + PART
    if not loop and audio[:4] == b"OggS":
        with open(part, "wb") as out:
            out.write(audio)
        os.replace(part, target)
        return

    raw = ["-f", "s16le", "-ac", str(channels), "-ar", str(rate)]
    pcm = subprocess.run([ffmpeg, "-v", "error", "-i", "pipe:0"] + raw + ["pipe:1"], input=audio,
                         stdout=subprocess.PIPE, check=True).stdout

    looped = pcm
    if loop:
        frame = channels * 2
        start, end = loop[0] * frame, min(loop[1] * frame, len(pcm))
        repeats = max(1, math.ceil((LENGTH * rate * frame - end) / (end - start)))
        looped = pcm[:end] + pcm[start:end] * repeats

    subprocess.run([ffmpeg, "-v", "error", "-y"] + raw + ["-i", "pipe:0", "-c:a", "libvorbis", "-q:a", str(QUALITY),
                    "-f", "ogg", part], input=looped, check=True)
    os.replace(part, target)


def check_space(pack, count):
    need = count * TRACK_SIZE
    free = shutil.disk_usage(pack).free
    if free < need:
        sys.exit("The music needs about %.1f GB free on the drive with WoW Forever, and it has %.1f GB. "
                 "Free some space and run it again." % (need / GB, free / GB))


def build(sqpack, ffmpeg, archive, data, target):
    audio, channels, rate, loop = scd_audio(read_file(sqpack, archive, data))
    render(ffmpeg, audio, channels, rate, loop, target)


def build_all(sqpack, ffmpeg, jobs):
    pool = concurrent.futures.ThreadPoolExecutor(WORKERS)
    try:
        names = {pool.submit(build, sqpack, ffmpeg, archive, data, target): name
                 for name, archive, data, target in jobs}
        for done, future in enumerate(concurrent.futures.as_completed(names), 1):
            future.result()
            print("[%d/%d] %s" % (done, len(jobs), names[future]), flush=True)
    finally:
        pool.shutdown(cancel_futures=True)


def silence(ffmpeg, target):
    subprocess.run([ffmpeg, "-v", "error", "-y", "-f", "lavfi", "-i", "anullsrc=r=44100:cl=stereo", "-t", "1",
                    "-c:a", "libvorbis", "-q:a", str(QUALITY), "-f", "ogg", target + PART], check=True)
    os.replace(target + PART, target)


def write_pack(pack, interface):
    tracks = sorted(name[:-4] for name in os.listdir(os.path.join(pack, "Music")) if name.endswith(".ogg"))
    with open(os.path.join(pack, PACK + ".toc"), "w", encoding="utf-8", newline="\n") as toc:
        toc.write(interface + "\n## Title: XIV Forever Music\n## Notes: Music you imported from your own game files.\n\nTracks.lua\n")
    with open(os.path.join(pack, "Tracks.lua"), "w", encoding="utf-8", newline="\n") as lua:
        lua.write("XIVForeverMusicTracks = {\n")
        for name in tracks:
            lua.write("    %s = true,\n" % name)
        lua.write("}\n")
    return tracks


def main():
    parser = argparse.ArgumentParser(description="Build the XIV Forever Music addon from your own FFXIV install.")
    parser.add_argument("--addons",
                        help="WoW Forever's folder or its Interface/AddOns folder, if it isn't found on its own")
    parser.add_argument("--game", help="FFXIV install folder, if it isn't found on its own")
    parser.add_argument("--force", action="store_true", help="rebuild tracks that already exist")
    args = parser.parse_args()
    ffmpeg = find_ffmpeg()

    addons = find_addons(args.addons)
    print("WoW Forever addons: " + addons, flush=True)
    sqpack = find_sqpack(args.game)
    print("FFXIV game files: " + sqpack, flush=True)

    pack = os.path.join(addons, PACK)
    music = os.path.join(pack, "Music")
    os.makedirs(music, exist_ok=True)
    for part in glob.glob(os.path.join(glob.escape(music), "*" + PART)):
        os.remove(part)

    paths = track_paths(sqpack)
    archives = {}
    jobs = []
    fresh = 0
    missing = []
    for name in wanted(addons):
        target = os.path.join(music, name + ".ogg")
        exists = os.path.exists(target)
        if exists and not args.force:
            continue
        path = paths.get(name)
        archive = path and music_archive(path)
        if archive and archive not in archives:
            index = os.path.join(sqpack, archive + ".index2")
            archives[archive] = read_index(sqpack, archive) if os.path.exists(index) else {}
        data = archive and archives[archive].get(path_hash(path))
        if data is None:
            missing.append(name)
            continue
        jobs.append((name, archive, data, target))
        fresh += not exists
    check_space(pack, fresh)

    if jobs:
        print("Building %d tracks. This takes a while; leave this window open." % len(jobs), flush=True)
    build_all(sqpack, ffmpeg, jobs)
    quiet = os.path.join(music, SILENCE + ".ogg")
    if not os.path.exists(quiet):
        silence(ffmpeg, quiet)

    built = write_pack(pack, interface_line(addons))
    print("\nDone: %d tracks in %s" % (len(built), pack))
    if missing:
        print("%d tracks aren't in your game files, such as %s. If FFXIV's launcher hasn't finished downloading, "
              "let it finish and run this again." % (len(missing), ", ".join(missing[:3])))
    print("Restart WoW Forever to hear the music. A /reload isn't enough.")
    if not missing:
        print("The music no longer needs FFXIV, so you can uninstall it. "
              "Tracks a later XIV Forever update adds need it again.")


if __name__ == "__main__":
    main()
