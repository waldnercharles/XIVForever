<p align="center">
  <img src="docs/readme/hero.webp" alt="XIV Forever, a HUD and controller interface for WoW Forever" width="100%">
</p>

<p align="center">
  <a href="https://www.curseforge.com/wow/addons/xiv-forever"><img src="docs/readme/pill-download.svg" alt="Download" width="124"></a>
  <a href="#hud"><img src="docs/readme/pill-hud.svg" alt="HUD" width="124"></a>
  <a href="#controller"><img src="docs/readme/pill-controller.svg" alt="Controller" width="124"></a>
  <a href="#map"><img src="docs/readme/pill-map.svg" alt="Map" width="124"></a>
  <a href="#quests"><img src="docs/readme/pill-quests.svg" alt="Quests" width="124"></a>
  <a href="#settings"><img src="docs/readme/pill-settings.svg" alt="Settings" width="124"></a>
</p>

XIV Forever is a WoW Forever addon that replaces the HUD, menus, map and sounds with ones modeled on Final Fantasy XIV. It's made for a controller, and works with a mouse and keyboard.

<h3 align="center"><a id="hud" href="#hud"><img src="docs/readme/header-hud.svg" alt="HUD" width="100%"></a></h3>

<table>
  <tr>
    <td width="50%" align="center"><img src="docs/readme/target.webp" alt="Target bar, nameplates and damage numbers in a fight"><br>Target bar and nameplates</td>
    <td width="50%" align="center"><img src="docs/readme/party.webp" alt="Party list with five members"><br>Party list</td>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="docs/readme/cast.webp" alt="Casting Healing Touch"><br>Cast bar</td>
    <td width="50%" align="center"><img src="docs/readme/gauge.webp" alt="Job gauge with five combo points"><br>Job gauge for combo points</td>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="docs/readme/duty.webp" alt="Five tracked quests in the Duty List"><br>Duty List</td>
    <td width="50%" align="center"><img src="docs/readme/zone.webp" alt="The zone title for Ashenvale"><br>Zone titles and quest banners</td>
  </tr>
</table>

HP, MP, TP and EXP bars, status effects, damage numbers, loot pop-ups and context menus are restyled to match. HUD elements can be moved, resized or turned off.

<h3 align="center"><a id="controller" href="#controller"><img src="docs/readme/header-controller.svg" alt="Controller" width="100%"></a></h3>

<table>
  <tr>
    <td width="50%" align="center"><img src="docs/readme/hotbar.webp" alt="Cross hotbar with L2 held"><br>Cross hotbar</td>
    <td width="50%" align="center"><img src="docs/readme/menu.webp" alt="Main menu open on System"><br>Main menu</td>
  </tr>
</table>

| Button | Default |
|---|---|
| L2 or R2 (hold) | Cross hotbar |
| R1 | Next enemy. Hold to pick a hotbar set |
| D-pad up / down | Go through the party |
| D-pad left / right | Go through enemies, or everyone nearby while the weapon is sheathed |
| L1 + R1 (hold) | Shortcuts to bags, map, spellbook and other windows |
| Start | Main menu |
| Back | Duty List cursor |

Buttons are set in Main Menu > System > Keybind, with presets for XIV's layout and WoW's.

<h3 align="center"><a id="map" href="#map"><img src="docs/readme/header-map.svg" alt="Map" width="100%"></a></h3>

<p align="center">
  <img src="docs/map-zoom.webp" alt="The map zooming from the world map to Elwynn Forest and back">
</p>

Every zone, city, dungeon and raid has been redrawn in the style of XIV's maps.

<table>
  <tr>
    <td width="50%" align="center"><img src="docs/map-quests.webp" alt="Picking quests in the Journal beside the map of Ashenvale"><br>Quest areas</td>
    <td width="50%" align="center"><img src="docs/readme/minimap.webp" alt="The minimap in Stormwind"><br>Minimap</td>
  </tr>
</table>

[QuestieDB](https://www.curseforge.com/wow/addons/questiedb) adds available quests, services and item drops to the map.

<h3 align="center"><a id="quests" href="#quests"><img src="docs/readme/header-quests.svg" alt="Quests and Dialogue" width="100%"></a></h3>

<table>
  <tr>
    <td width="50%" align="center"><img src="docs/readme/choices.webp" alt="An NPC asking which quest to talk about"><br>NPC choices</td>
    <td width="50%" align="center"><img src="docs/readme/offer.webp" alt="A quest offer with its reward"><br>Quest offer</td>
  </tr>
</table>

NPCs talk in XIV's text box, and the camera moves in on them.

[Spoken](https://github.com/rusty-key/spoken-wow) is fully supported. Pick XIV Forever as its narrator, and the text box types along with the voice. X pauses the voice and Y replays the line.

<h3 align="center"><a id="sound" href="#sound"><img src="docs/readme/header-sound.svg" alt="Sound and Music" width="100%"></a></h3>

Targeting, menus, chat, loot, quests and level-ups play XIV's sounds. Any of them can be changed or silenced.

To play XIV's music in WoW, import it from Final Fantasy XIV:

1. Install Final Fantasy XIV (the free trial works) and let its launcher finish downloading the game.
2. Download the Music Importer from the newest [release](https://github.com/waldnercharles/XIVForever/releases) and extract it. There is one for Windows and one for Linux and Steam Deck.
3. Run `Import XIV Music.bat` on Windows, or `import-xiv-music.sh` on Linux and Steam Deck. It finds both games and builds the music pack in a few minutes.
4. Restart WoW. Final Fantasy XIV can be uninstalled.

<h3 align="center"><a id="settings" href="#settings"><img src="docs/readme/header-settings.svg" alt="Settings" width="100%"></a></h3>

<p align="center">
  <img src="docs/readme/settings.webp" alt="The settings window" width="640">
</p>

Press Start or type `/xiv`, then go to System > XIV Forever Settings. HUD Layout is in the same list. Options marked XIV+ are additions to the Final Fantasy XIV originals.

```
/xiv                 open the main menu
/xiv options         open the settings in WoW's Options window
/xiv map             open the map
/xiv map journal     show or hide the Journal beside the map
/xiv crossbar        turn the cross hotbar on or off
/xiv test party      show a sample party list
/xiv banner level    show a sample banner
/xiv reset           restore every default (type it twice)
/xiv help            list the other commands
/sleep               play the logout scene (in an inn or a city)
```

<h3 align="center"><a id="install" href="#install"><img src="docs/readme/header-install.svg" alt="Install" width="100%"></a></h3>

Install [XIV Forever](https://www.curseforge.com/wow/addons/xiv-forever) with the CurseForge app. It also installs [XIV Forever Media](https://www.curseforge.com/wow/addons/xiv-forever-media) and [XIV Forever Maps](https://www.curseforge.com/wow/addons/xiv-forever-maps), which are both required.

To install by hand, download all three and put these folders in `Interface/AddOns`:

```
!XIVForever_Menus
XIVForever
XIVForever_Maps
XIVForever_Media
```

> [!IMPORTANT]
> Restart the game after installing or updating. `/reload` isn't enough.

For XIV's music, run the [Music Importer](#sound) once XIV Forever is installed.

<h3 align="center"><a id="questions" href="#questions"><img src="docs/readme/header-questions.svg" alt="Questions" width="100%"></a></h3>

**Can I use it without a controller?**<br>
Yes. Type `/xiv crossbar` to turn the cross hotbar off.

**Does it work with X addon?**<br>
Try it! XIV Forever has toggles for each feature.

<h3 align="center"><a id="contributing" href="#contributing"><img src="docs/readme/header-contributing.svg" alt="Contributing" width="100%"></a></h3>

Report bugs in [Issues](https://github.com/waldnercharles/XIVForever/issues). Include the steps that led to it and any Lua error.

To run it from a clone, link `XIVForever` and `!XIVForever_Menus` into `Interface/AddOns` and get the Media and Maps addons from CurseForge. The tests run outside the game with LuaJIT:

```sh
for t in tests/*_test.lua; do luajit "$t" XIVForever; done
```

<h3 align="center"><a id="credits" href="#credits"><img src="docs/readme/header-credits.svg" alt="Credits" width="100%"></a></h3>

Most of the sounds and fonts come from [MojiTheMonk/FFXIV_UI](https://github.com/MojiTheMonk/FFXIV_UI), and the game art from [XIVAPI](https://v2.xivapi.com). The combo lists and the gear score's stat weights and item data are adapted from [WoWSims Forever](https://github.com/wowsims/forever).

XIV Forever is available in English, German, French, Spanish, Brazilian Portuguese, Russian, Korean and Chinese. AI was used to assist in translating.

XIV Forever is an unofficial fan project. Square Enix and Blizzard don't make or endorse it. The code is under the [MIT License](LICENSE). The art, sounds and music are © SQUARE ENIX, and most of the fonts belong to their foundries. [NOTICE.md](NOTICE.md) has the details.
