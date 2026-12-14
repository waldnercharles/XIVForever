# XIV music

XIV Forever can play FINAL FANTASY XIV's music in place of WoW's. Each zone,
dungeon and raid plays the music of an FFXIV place, with that place's own
night, battle and boss music. The chocobo theme plays while you ride and the
inn theme plays in inns.

XIV Forever doesn't come with the music. You build a music pack once, from
your own copy of FFXIV. The free trial is enough, and you can uninstall FFXIV
afterwards.

## What you need

- XIV Forever, installed in WoW Forever.
- FFXIV, the full game or the free trial, fully downloaded. It needs a free
  Square Enix account and about 90 GB of space until you uninstall it.
- About 2 GB of space for the music pack, on the drive with WoW Forever.

## 1. Install FFXIV

Skip this step if FFXIV is already installed.

- **Steam (Windows, Steam Deck and Linux):** install **FINAL FANTASY XIV
  Online Free Trial** and start it. Steam installs only the launcher. Log in
  to the launcher with your Square Enix account, or make one there, and let
  it download the game, about 90 GB. When the launcher offers to play, the
  download is done. Close it; you don't need to play.
- **Windows without Steam:** download the free trial from
  https://freetrial.finalfantasyxiv.com, install it, then log in and let the
  launcher download the game in the same way.

## 2. Download the importer

On https://github.com/waldnercharles/XIVForever/releases, open the newest
release and download one file:

- Windows: `XIVForever-Music-Importer-Windows.zip`
- Steam Deck and Linux: `XIVForever-Music-Importer-Linux.tar.gz`

Extract it. On Windows, right-click it and choose Extract All. On the Steam
Deck, in Desktop Mode, right-click it and choose Extract, then Extract archive
here.

You don't need to install anything else. The Windows download includes
Python and FFmpeg. The Linux download includes FFmpeg and uses the Python 3
that comes with the system.

## 3. Build the music pack

Close WoW Forever first, or restart it afterwards.

- **Windows:** open the extracted folder and double-click **Import XIV
  Music.bat**. If Windows warns about the file, choose Run, or More info and
  then Run anyway.
- **Steam Deck and Linux:** double-click **import-xiv-music.sh** and choose
  Execute. It opens in a terminal window. You can also run
  `./import-xiv-music.sh` in a terminal.

The importer finds WoW Forever and FFXIV on its own. If it can't find one,
it asks for the folder:

- For WoW Forever, paste the folder that has `_forever_` in it.
- For FFXIV, paste the folder that has `game` in it.

Press Enter after you paste. If you have more than one WoW Forever, it lists
them and you type the number of the one you want.

The importer builds about 290 tracks and ends with **Done**. This takes about
3 minutes on a fast PC and longer on a slower one or a Steam Deck. If you
close the window early, run the importer again: it continues where it
stopped.

## 4. Restart WoW Forever

Restart the game; `/reload` doesn't find new files. The music starts on its
own, at the game's Music volume.

To change the music, open XIV Forever's settings (type `/xiv`, then choose
System and XIV Forever Settings) and go to Sound Settings, then Music:

- **XIV music** turns all the XIV music on or off. **Battle music** and
  **Mount music** turn those parts off.
- Each zone, dungeon and raid has a row that picks its FFXIV place. **This
  zone** changes the place for where you are now.
- In the list of places, the music for each place plays as you move to it.
  Left and right jump between regions and duty types.

## 5. Uninstall FFXIV (optional)

The pack is a full copy of the music it uses, so it doesn't need FFXIV.
Uninstall FFXIV to get the space back.

A later XIV Forever update can add tracks. When the pack is missing some,
the help for XIV music says so. To add them, install FFXIV again and run the
importer again.

## Another computer or a Steam Deck

The pack is the `XIVForever_Music` folder in WoW Forever's
`_forever_/Interface/AddOns` folder. The importer prints where it is when it
finishes. To use the music on another computer without installing FFXIV
there, copy that folder into the same place on that computer.

The pack holds Square Enix's music. Keep it to yourself: don't share or
upload it.

## Problems

- **"Couldn't find WoW Forever":** install XIV Forever in WoW Forever first.
  Then paste the folder that has `_forever_` in it.
- **"Couldn't find FFXIV":** paste FFXIV's install folder. Steam puts it in
  `steamapps/common/FINAL FANTASY XIV Online`. The Windows installer puts it
  in `C:\Program Files (x86)\SquareEnix\FINAL FANTASY XIV - A Realm Reborn`.
- **"… tracks aren't in your game files":** FFXIV's launcher hasn't
  finished downloading. Start the launcher, let it finish, then run the
  importer again.
- **"The music needs about … GB free":** make space on the drive with WoW
  Forever, then run the importer again.
- **No XIV music in the game:**
  - Check that XIV Forever Music is turned on in the game's AddOns list.
  - Check that the game's music is on.
  - Check that XIV music is on in Sound Settings, then Music.
  - If WoW Forever was running while the importer built the pack, restart
    it.
- **macOS, or another system:** install Python 3 and FFmpeg (on macOS:
  `brew install python ffmpeg`). Then run `python3 tools/music_import.py`
  from a copy of this repository.
