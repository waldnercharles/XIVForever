XIV Forever Music Importer

Builds the music pack for XIV Forever from your own copy of FINAL FANTASY XIV.
The free trial is enough. XIV Forever doesn't come with the music itself.

1. Install FFXIV (the free trial works) and let its launcher finish
   downloading. You don't need to play it.
2. Install XIV Forever in WoW Forever.
3. Run the importer:
   - Windows: double-click "Import XIV Music.bat".
   - Steam Deck and Linux: double-click import-xiv-music.sh and choose
     Execute, or run it from a terminal.
   It finds WoW Forever and FFXIV on its own, and asks for a folder only
   if it can't. Building takes a few minutes and about 2 GB.
4. Restart WoW Forever. A /reload isn't enough.

Then you can uninstall FFXIV: the pack doesn't need it. The pack holds
Square Enix's music, so keep it to yourself.

Full guide: https://github.com/waldnercharles/XIVForever/blob/main/MUSIC.md

The files folder holds the importer (music_import.py, under XIV Forever's
MIT License with the credits in files/licenses/NOTICE.md), FFmpeg (LGPL, see
files/licenses/FFmpeg.txt) and, in the Windows download, Python (PSF License,
see files/python/LICENSE.txt).
