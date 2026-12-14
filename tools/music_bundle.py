import argparse
import hashlib
import io
import os
import shutil
import tarfile
import time
import urllib.request
import zipfile

TOOLS = os.path.dirname(os.path.abspath(__file__))
IMPORTER = os.path.join(TOOLS, "music_import.py")
LICENSE = os.path.join(TOOLS, "..", "LICENSE")
NOTICE = os.path.join(TOOLS, "..", "NOTICE.md")
BUNDLE_FILES = os.path.join(TOOLS, "music_bundle")
FOLDER = "XIV Forever Music Importer"
WINDOWS = "XIVForever-Music-Importer-Windows.zip"
LINUX = "XIVForever-Music-Importer-Linux.tar.gz"
PYTHON = ("https://www.python.org/ftp/python/3.15.3/python-3.15.3-embed-amd64.zip",
          "7a81e95e5d28752c0a22b3eb6511738ce22749c78d58785bcd41678477b1be50")
FFMPEG_RELEASE = "https://github.com/BtbN/FFmpeg-Builds/releases/download/autobuild-2026-11-30-12-45/"
FFMPEG_BUILD = "ffmpeg-n8.1.3-1018-g945159fc5b-%s-lgpl-8.1"
FFMPEG_WINDOWS = (FFMPEG_RELEASE + FFMPEG_BUILD % "win64" + ".zip",
                  "a38f0e8a61686838186ac51e7b81afe3e23a5950b5e9346b38114689da8e02bc")
FFMPEG_LINUX = (FFMPEG_RELEASE + FFMPEG_BUILD % "linux64" + ".tar.xz",
                "254dbd9798cfd2248168239121a3385f06c6d41919051ebe11a5317c2ac2af5e")
FFMPEG_NOTICE = """ffmpeg in this folder is FFmpeg n8.1.3-1018-g945159fc5b, the LGPL static build
from https://github.com/BtbN/FFmpeg-Builds (release autobuild-2026-11-30-12-45).
Source code: https://github.com/FFmpeg/FFmpeg/tree/945159fc5b
Build scripts and the libraries it includes: https://github.com/BtbN/FFmpeg-Builds

"""
CHUNK = 1 << 20


def fetch(cache, download):
    url, digest = download
    path = os.path.join(cache, url.rsplit("/", 1)[1])
    if not os.path.exists(path):
        print("Downloading " + url, flush=True)
        with urllib.request.urlopen(url) as response, open(path + ".part", "wb") as out:
            shutil.copyfileobj(response, out, CHUNK)
        os.replace(path + ".part", path)

    hashed = hashlib.sha256()
    with open(path, "rb") as source:
        for chunk in iter(lambda: source.read(CHUNK), b""):
            hashed.update(chunk)
    assert hashed.hexdigest() == digest, path
    return path


def bundle_file(name):
    return open(os.path.join(BUNDLE_FILES, name), "rb").read()


def crlf(data):
    return data.replace(b"\r\n", b"\n").replace(b"\n", b"\r\n")


def windows(cache, out):
    build = FFMPEG_BUILD % "win64"
    with zipfile.ZipFile(fetch(cache, PYTHON)) as python, zipfile.ZipFile(fetch(cache, FFMPEG_WINDOWS)) as ffmpeg, \
            zipfile.ZipFile(os.path.join(out, WINDOWS), "w", zipfile.ZIP_DEFLATED) as bundle:
        bundle.writestr(FOLDER + "/Import XIV Music.bat", crlf(bundle_file("Import XIV Music.bat")))
        bundle.writestr(FOLDER + "/README.txt", crlf(bundle_file("README.txt")))
        bundle.writestr(FOLDER + "/files/music_import.py", open(IMPORTER, "rb").read())
        bundle.writestr(FOLDER + "/files/licenses/LICENSE.txt", crlf(open(LICENSE, "rb").read()))
        bundle.writestr(FOLDER + "/files/licenses/NOTICE.md", crlf(open(NOTICE, "rb").read()))
        for item in python.infolist():
            bundle.writestr(FOLDER + "/files/python/" + item.filename, python.read(item))
        bundle.writestr(FOLDER + "/files/ffmpeg.exe", ffmpeg.read(build + "/bin/ffmpeg.exe"))
        notice = FFMPEG_NOTICE.encode() + ffmpeg.read(build + "/LICENSE.txt")
        bundle.writestr(FOLDER + "/files/licenses/FFmpeg.txt", crlf(notice))


def add(bundle, name, data, mode):
    info = tarfile.TarInfo(FOLDER + "/" + name)
    info.size = len(data)
    info.mode = mode
    info.mtime = int(time.time())
    bundle.addfile(info, io.BytesIO(data))


def linux(cache, out):
    build = FFMPEG_BUILD % "linux64"
    with tarfile.open(fetch(cache, FFMPEG_LINUX), "r:xz") as ffmpeg, \
            tarfile.open(os.path.join(out, LINUX), "w:gz") as bundle:
        add(bundle, "import-xiv-music.sh", bundle_file("import-xiv-music.sh"), 0o755)
        add(bundle, "README.txt", bundle_file("README.txt"), 0o644)
        add(bundle, "files/music_import.py", open(IMPORTER, "rb").read(), 0o644)
        add(bundle, "files/licenses/LICENSE.txt", open(LICENSE, "rb").read(), 0o644)
        add(bundle, "files/licenses/NOTICE.md", open(NOTICE, "rb").read(), 0o644)
        add(bundle, "files/ffmpeg", ffmpeg.extractfile(build + "/bin/ffmpeg").read(), 0o755)
        notice = FFMPEG_NOTICE.encode() + ffmpeg.extractfile(build + "/LICENSE.txt").read()
        add(bundle, "files/licenses/FFmpeg.txt", notice, 0o644)


def main():
    parser = argparse.ArgumentParser(description="Build the XIV Forever Music Importer downloads.")
    parser.add_argument("out", help="folder for the downloads")
    parser.add_argument("--cache", help="folder that keeps Python and FFmpeg between runs")
    args = parser.parse_args()

    cache = args.cache or os.path.join(args.out, "cache")
    os.makedirs(args.out, exist_ok=True)
    os.makedirs(cache, exist_ok=True)
    windows(cache, args.out)
    linux(cache, args.out)
    for name in (WINDOWS, LINUX):
        print("%s: %.0f MB" % (name, os.path.getsize(os.path.join(args.out, name)) / 1e6))


if __name__ == "__main__":
    main()
