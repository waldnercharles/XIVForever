# XIV Forever

A small WoW Forever addon that brings in some Final Fantasy XIV feel without
WeakAuras:

- **Fonts.** FFXIV's AXIS, Miedinger and Eurostile fonts (plus Maven Pro),
  registered with LibSharedMedia so DaylightUI and any other LSM-aware addon
  lists them.
- **Sounds.** FFXIV sounds for 24 game moments, each picked from a dropdown.
  Where the game has its own sound for that moment, the game's file is muted
  while you use an FFXIV one.
- **Music (prototype).** FFXIV's music in place of WoW's: each zone plays an
  FFXIV place's day, night, battle and boss music. XIV Forever ships no
  music; you build the pack once from your own FFXIV install (the free trial
  is enough) with a download from the releases page. Steps for players:
  [MUSIC.md](MUSIC.md).
- **Target markers.** FFXIV's own target arrow, auto-attack circle, focus
  marker and soft-target ring, matched to FFXIV footage in color and motion.
- **Party list.** FFXIV's own blue box around the party member you target,
  and its yellow glow around your soft friendly target.
- **FFXIV party list (test).** `/xiv test party` shows FFXIV's party list
  with you in row 1 and four sample members cycling through shields, low
  health, dead, offline, out of range, casting, a dispellable debuff,
  leader, ready check, summon and incoming rez every 4 seconds. The D-pad
  targets the sample rows as well as you. It starts and stops only out of
  combat and stays up through a fight.
- **Banners.** FFXIV's gold Quest Accepted, Quest Complete, Level Up! and
  Duty Commenced, Complete and Failed banners, its location title when you
  enter a zone, and its pull countdown, in place of the game's own.
  DaylightUI's zone title, level-up banner and pull timer step aside for
  them.
- **Flying text.** FFXIV's damage numbers: ability name and FFXIV's damage-type icon, Jupiter's
  old-style figures with FFXIV's orange, red and green glows, crits with its
  `!`, rising over what you hit and drifting down at you.
- **Cast bar.** FFXIV's cast bar, with CASTING, the hundredths and
  INTERRUPTED, in place of the game's.
- **Target bar.** FFXIV's target and focus target bars across the top of the
  screen: level or HP percentage, name, the thin HP bar in FFXIV's colors,
  the target's and focus's cast bars (red and pulsing when you can interrupt
  them) and their targets after the arrows, and the target's buffs and debuffs
  in FFXIV's shapes, in place of the game's and DaylightUI's target frames.
- **Status effects.** Your buffs, debuffs and weapon enchants in FFXIV's
  status shapes in the top right corner, in place of the game's buff frames
  and DaylightUI's buff bars. Right-click cancels a buff.
- **Nameplates.** FFXIV's names over enemies, players and NPCs: rank icon,
  level and name in FFXIV's nameplate colors, a thin HP gauge once something
  is hurt, class icons and guild tags, in place of the game's nameplates. Each
  group of players, NPCs and enemies has its own name, gauge and color
  settings. Enemies' plates show what they're casting, so you can interrupt
  one you aren't targeting. An XIV+ option darkens the part of an enemy's HP
  that your DoTs will still take, on its plate and the target bar.
- **Obtained pop-ups.** FFXIV's item, money and EXP pop-ups beside your
  character.
- **Sleep to log out.** `/sleep` in an inn or a city plays a logout scene:
  the interface fades, the camera drifts in on your sleeping character over
  FFXIV's logout music, and the screen goes dark until you log out or wake.
- **Main menu.** FFXIV's gamepad Main Menu on Start, in place of the game's
  radial, with the game's windows grouped into FFXIV's categories and XIV
  Forever's settings window under System. The window has Try it: test a
  change in game and come straight back.
- **D-pad targeting.** FFXIV's party list cycling on the D-pad,
  with target circles that send your heals to a party member while your
  enemy stays targeted, a raid version on L1, and a frame-to-frame Healer
  D-pad. Works in combat and with any party or raid frames.
- **Cross hotbar (test).** FFXIV's cross hotbar on L2 and R2: 8 sets, the
  W cross hotbar on a double tap, expanded hold, R1 set change, Set Selection
  and a set per form, kept in the game's own action slots. Its settings
  mirror FFXIV's. On by default; `/xiv crossbar` turns it off and on.
- **Map and minimap.** FFXIV-style maps of every zone, city, dungeon and
  raid, in place of the game's map and minimap. The map is continuous across
  each continent and zooms out to a world map, with the Journal, quest areas
  and quest details on it (see [Map and minimap](#map-and-minimap)).<br>
  ![The map zooming from the world map to Elwynn Forest and back](docs/map-zoom.webp)<br>
  ![Picking quests in the Journal beside the map of Ashenvale](docs/map-quests.webp)
- **Languages.** Everything XIV Forever shows, the gold banners included,
  is in the game's language: English, German, French, Spanish, Brazilian
  Portuguese, Russian, Korean, and Simplified and Traditional Chinese (see
  [Languages](#languages)).

Settings: `/xiv` or the XIV Forever button in the Esc menu opens XIV
Forever's main menu, and XIV Forever Settings under System opens its
settings window, made for the controller (below). Options > AddOns > XIV Forever, or `/xiv options`, has
the same settings in the game's panel. `/xiv reset`, typed twice, puts every setting back
to its default (see [Saving and resetting](#saving-and-resetting)).

**Credits and license.** XIV Forever is a free, unofficial fan project;
Square Enix and Blizzard don't make or endorse it. Its code is under the
MIT License ([LICENSE](LICENSE)). Its fonts, sounds and art are a separate
addon, XIV Forever Media (`XIVForever_Media/`), kept in its own repository:
the art, sounds and music are © SQUARE ENIX, most of the fonts belong to
their foundries, and that addon's `NOTICE.md` lists each. The marker and
party-list art is FFXIV's own
`ui/uld/TargetCursor_hr1.tex` and `ui/uld/PartyListTargetBase_hr1.tex`, and
the settings window's frame and controls are its `WindowA_BgNormal`,
`WindowA_BgSelected`, `WindowA_Button`, `TabButtonA`, `ListItemA`, `CheckBoxA`,
`RadioButtonA`, `SliderGaugeHorizontalA`, `DropDownA`, `TextInputA`,
`ButtonA`, `WindowA_Line`, `Cursor`, `BgParts` and `ScrollBarA` textures
(`ui/uld/<name>_hr1.tex`) with its section icons from `ui/icon/000000/`, the cross hotbar's are `ActionCross`,
`IconA_Frame`, `IconA_Recast` and `ActionBar`, the cast bar's `Parameter_Gauge`, the target bar's arrows are `TargetInfo` and its status shapes are cut from the status icons `ui/icon/210000/210101_hr1.tex` and `210403`, and the button icons come from
`common/font/fonticon_xinput.tex` and `fonticon_ps5.tex`, and the banners are its screen images `ui/icon/120000/en/120001_hr1.tex`, `120002` and `120109` (with the diamond from the location title `ui/icon/123000/en/123004_hr1.tex`), all fetched through [XIVAPI](https://v2.xivapi.com)'s asset endpoint. Most
fonts and sounds come from
[MojiTheMonk/FFXIV_UI](https://github.com/MojiTheMonk/FFXIV_UI).

## Installing

Install XIV Forever from CurseForge. The CurseForge app installs XIV
Forever Media, which holds the fonts, sounds and art, and XIV Forever Maps
along with it. To install by hand, put `XIVForever`, `XIVForever_Media`,
`XIVForever_Maps` and `!XIVForever_Menus` in the game's `Interface/AddOns`
folder. XIV Forever doesn't load without the other two.

To work from this repository, put the `XIVForever_Media` folder from XIV
Forever Media's CurseForge download in the repository root (this repository
ignores it), and link `XIVForever/`, `XIVForever_Media/` and
`!XIVForever_Menus/` into `Interface/AddOns`. Install XIV Forever Maps from
CurseForge.

Either way, **restart the game** afterwards. A `/reload` isn't enough: the client only finds new files at
startup, and LibSharedMedia skips fonts the client doesn't know about.

## Main menu

Start [Menu] opens XIV Forever's main menu in place of the game's Start
radial. It is laid out like FFXIV's gamepad Main Menu, which is styled after
the PS3's XMB. The reference is a screenshot in Akh Morning's controller
guide, and the art is that menu's own texture (`ui/uld/MainCross_hr1.tex`).
The XIV Forever button in the game's Esc menu (under Options), `/xiv` and the
game's Key Bindings (AddOns > XIV Forever > Open main menu) open it too, and
Gamepad Settings > Main Menu rebinds it. Start or `/xiv` closes it from anywhere, and
○ [B] closes it from the main menu.

- **Look.** FFXIV's seven categories sit as pills on a blue band: Character,
  Duty, Logs, Travel, Party, Social and System. The selected one rises and
  turns gold. Its entries are listed under it. The entry you're on stays just
  below the band with the orange glow and pointing hand, and the entries
  before it turn grey and stack upward. A help line at the top says what the
  entry does. Text is cream with an amber glow (blue on the other pills),
  drawn as eight soft copies behind each label because WoW can't blur text.
  XIV Forever's own entries in System carry FFXIV's Aetheryte map symbol
  (`ui/icon/060000/060453_hr1.tex`) beside the label. It bobs 1.5 units up
  and down every 4 seconds while an additive copy of it pulses to 45%.
  FFXIV's own System list has no icons; this marks what XIV Forever adds.
  `tools/aetheryte_art.py` bakes it into `Textures/Menu/Aetheryte.tga`
  (`python3 tools/aetheryte_art.py XIVForever_Media`).
- **Moving.** D-pad ← → (or L1 / R1) picks a category, ↑ ↓ an entry, and ✕
  uses it. Each category remembers its entry; each starts on the one FFXIV
  starts on (Character, Quest Log, Map, Party Members, Friend List, and
  XIV Forever Settings in place of Character Configuration). Entries the game
  hasn't unlocked yet, such as Talents at low level, show greyed out.
- **Fights.** The menu can't run in a fight. During one, Start goes back to
  the game's own radial.
- **Start and the game's own binding.** The game binds Start to its radial
  (`OPENRADIAL`) in its gamepad binding context (`GamepadModeInGameCore`,
  with Back, R3, the triggers, L1 / R1, the D-pad and the face buttons).
  XIV Forever's priority override normally beats it. When a game window
  closes, the game rebuilds its bindings over several frames, so XIV Forever
  re-applies its own next frame and again 0.25 seconds after the game's last
  binding change (`settle` in the event log); without that, the first Start
  after closing a window opened the radial.
- **Start guard.** Once the spellbook and then the professions window had
  been open, the context's `OPENRADIAL` beat every addon override for Start
  for the rest of the session (D-pad and L3 overrides still won), and nothing
  addon code can do to the context's keys or override order changes that.
  The context has to stay on: its commands only run while it is, and L1's
  friendly targeting bar (`GAMEPADLEFTTARGETMODIFIER`), R1's hostile one,
  Back's window focus and R3's ping all live in it. So instead a secure
  frame (`XIVForeverStartGuard`) sits on the game's radial outside fights.
  When the radial opens while Start is held, Main menu is XIV Forever and
  Start belongs to XIV Forever (no game window has claimed it), its
  `_onshow` snippet hides the radial again in the same frame, and a hook on
  `GamepadMode.OpenRadial` then runs whatever Start is bound to: the main
  menu, or Close while it's open. The radial's close sound still plays.
  Hiding the radial from secure code keeps its `OnHide` untainted. During a
  fight the guard leaves the radial, so the radial isn't protected by a
  secure child and opens as usual. It also lets the radial be while L1 + R1
  is held, where [Shortcuts](#shortcuts) binds Start to the radial (the
  cross hotbar header's `xiv-layer-on`, read through a frame reference).
  `caught the game's radial` shows in the event log.
- **No taint.** Addon code that opens a Blizzard window taints it, and closing
  that window later gets blocked ("blocked from an action only available to
  the Blizzard UI"). So the menu never opens one itself. While an entry is
  selected, ✕ is bound to a secure button that does what you would do by
  hand. It clicks the game's own button (micro buttons, the backpack button,
  the minimap's zone and tracking buttons, the chat's friends button, the
  clock), runs the game's own binding for a character window tab
  (Reputation, Currency and PvP; the tabs are frames, not buttons, so a
  click reaches nothing), runs a game slash command (`/calendar`,
  `/editmode`, `/macro`, `/pvp`, `/readycheck`, `/countdown 10`, `/sleep`, `/logout`,
  `/quit`), or uses the Hearthstone. Game Menu runs the game's own Esc
  binding, since the micro menu's button ignores clicks the mouse isn't over.
  Sit runs the game's Sit/Stand binding, so it stands you back up too, and
  the menu closes when the game sits you. Log Out runs `/sleep` when the
  sleep scene below can start (Sleep to log out on, resting, standing still,
  out of a fight) and `/logout` otherwise, deciding again as ✕ goes down.
  Stance (sheathing) and Addons run from the addon: one opens nothing, and the
  addon list holds nothing a fight needs. The Esc menu's XIV Forever button
  closes the Esc menu the same way, by clicking its Return to Game button.
- **Left out for now.** The game's Options, the buffs cursor and the chat
  cursor have no button or slash command to reach securely. Options is in
  Game Menu. The mouse can select entries, but ✕ uses them.
- **What's listed.** The entries cover the game's Start radial, micro menu
  and Esc menu, apart from the three above. Tracking is left out: the
  minimap's tracking button only opens its menu on a mouse-down, which no
  secure click can send; the world map's filter menu has the same options.
  Currency is greyed out until you have a currency. Skills and Statistics have no
  binding and no button, and switching the character window's tab from addon
  code would taint it, so they're reached with L1 / R1 in the character
  window. Adventure Guide shows only when the client has the guide
  (`CanShowEncounterJournal`); without it the micro button errors. Entries missing from this client,
  such as Housing when it's off, aren't listed.
- **Other addons.** With Polestar, Guide starts its guide window's gamepad
  mode (its "Browse guide" binding: D-pad picks a line, ✕ points the arrow,
  ○ gives the controller back) and Choose Guide opens its guide list. With
  Achievements, Compare Achievements asks your target for theirs, as its
  player-menu entry did (see below). These three show only while their addon
  is loaded, and run from the addon: both addons are addon code already, so
  a secure button gains nothing. Achievements clicks the achievements micro
  button and shows whenever that button is there: Achievements adds it, and
  a realm with the game's own achievements has it too.

## Game windows and menus

### Dialogue

UI Settings > Dialogue > Text boxes (on) replaces the game's gossip, quest
and book windows with FFXIV's text box: the cream bubble from
`ui/uld/Talk_Basic_hr1.tex` centred near the bottom of the screen, the
speaker's name top left on a dark smudge, near-black Axis 14 text that types
out in about 0.3 s, and the gold gem that bobs once the page is done. The art
is drawn at 0.631 units per texel, measured from a PS5 walkthrough at 150%,
and HUD Layout > Text & Banners > Text box moves it (Move, Anchor, X, Y;
bottom centre, 27 units up by default) and sizes it (Element Size, 50 to
200%, which scales the choices and quest windows with it). Changing any of
them shows a sample box for 3 s while no NPC is talking. Text that runs past
four lines splits into pages at sentence ends, and a new paragraph starts a
new page. A, Space or a click finishes the typing or turns the page; B,
Escape or a right click leaves. Reading sets Text speed (XIV's pace, or XIV+
Fast, Normal, Slow and Instant), Fade-in (XIV+ Soft by default, each letter
fading in over 0.3 s; XIV's quick fade; or Off) and Auto-advance (off).

When an NPC has choices, the text box gives way to them once you read past
the last page, in FFXIV's field window: "What will you do?" over the options,
the pointing hand on the one picked and the dark band under it. Quests come
first, with the Duty List's quest marks: quests ready to turn in, then quests
to take (new and repeatable, grey low-level ones last), then quests you're on
that aren't done yet. Then come the NPC's options in the game's order, then
Cancel. An NPC with nothing else to offer shows no menu: reading past its
last page closes the box. The D-pad, the mouse wheel or 1 to 9 pick one. The Dialogue tab's
NPC menus section shapes these menus:

- **Choices:** Auto (XIV+, the default) uses the band FFXIV uses in
  cutscenes when the choices just lead on in the conversation, as with
  guards. An NPC with quests for you, or an option that opens goods,
  training, flights, the inn, the bank or another service, keeps the window.
  Window always uses the window, Cutscene (XIV+) always the band.
- **Icons:** WoW (default) shows the game's own option icons, at the size
  WoW draws them beside its text. XIV (XIV+) shows FFXIV's map symbols for
  the services instead (a bag for goods, a bed for the inn, a chocobo for
  flights, the summoning bell for the bank, the aetheryte for the spirit
  healer) and nothing on options that only talk. None shows no icons; quests
  keep their marks either way. A guard's directions are talk to the game,
  so XIV Forever reads the place's name: WoW gives them the minimap's
  tracking icons (banker, auctioneer, innkeeper, mailbox, stable master,
  flight master, class and profession trainers, barber), and XIV gives them
  map symbols: the summoning bell for the bank, the market board for the
  auction house, a moogle's letter for the mailbox, the airship for
  zeppelins, the ferry for boats and the tram, the company symbol for
  guild masters, and each class's and craft's guild for its trainer. XIV
  has no symbol for a stable or a barber, so those show none.
- **Low-level quests** (on): grey quests show after the others to take; off
  leaves them out.
- **Locked quests** (XIV+, need QuestieDB, all off by default): the NPC's
  quests you can't take yet show greyed after the quests you're on, with
  their red key marks and why: "(Lv. 14)", "(after Wanted: Hogger)" or
  both. Three independent settings pick which: Quests above your level (up
  to 10 levels, off at 0), Next in a chain (waiting on a quest in your log)
  and Needing other quests (waiting on one you haven't done or started). A
  quest locked for two reasons shows only when both are on. Quests closed to
  you for good (another race or class, a profession, reputation, a skipped
  breadcrumb) never show. Picking a greyed quest does nothing.

The band shows the options
centred low on the screen over a dark
shade, with a fading line under the question and a gold glow on the one
picked. The band shows four options and scrolls for more. Picking one there
plays FFXIV's pick: the hand goes, the chosen line turns cream with a gold
edge while the rest go grey, a faded copy of it stretches away, and the band
holds for about a second before it fades and the game hears the pick.
While the band shows, the HUD elements it covers (the HP and MP bar, the
EXP bar, the cast bar, the job gauge and the rested moon) hide, as FFXIV
hides its HUD in cutscenes, and come back when it closes.

Quests open FFXIV's quest windows once you read past the NPC's last page.
They use the gold frame from `ui/uld/Journal_Frame_hr1.tex`, drawn at
native size and measured against PS5 frames:

- **Offer (Accept or Decline):** on the right of the screen. The quest's
  type mark sits on the top edge, its level in the dark disc and its name
  under that. Below come Reward and Description. Reward has EXP and money in
  FFXIV's EXP and gil icons, then the items; when there are items to pick
  one of, they get their own Options panel under Base Reward. Description is
  the quest's objectives.
- **Result (Complete or Decline):** at the top of the screen with the same
  rewards. When there are items to pick, the hand starts on them and
  Complete stays grey until you pick one. The pick lights its slot and gets
  an orange bar; 1 to 9 pick too.
- **Item Request (Hand Over or Cancel):** the dark window with the items the
  quest needs (and its money, if it takes any). The slots stay ghosted and
  Hand Over refuses until you have everything. A quest that needs nothing
  goes straight on to its reward.
- **Books, letters and plaques:** the parchment box, titled with the item's
  name. Reading past the last line turns the book's page.

The D-pad moves the hand between the buttons and the item slots, and the
item under the hand shows its tooltip. A reward your class can't use carries
FFXIV's red cross in its slot's corner, from `ui/uld/IconA_Frame_hr1.tex`.
Under Quest rewards on the same tab:

- **Upgrade marks (on):** with Pawn or Cheap Upgrades loaded, a reward either
  of them calls an upgrade gets the blue arrow from
  `ui/uld/Journal_Detail_hr1.tex` in its top-left corner. Pawn answers through
  `PawnShouldItemLinkHaveUpgradeArrow`, Cheap Upgrades through
  `CheapUpgrades:WatchedInfo` for every spec you follow there. Their own
  tooltip lines still show under the hand.
- **Best sale (Off):** Coin puts FFXIV's gil icon on the choice a vendor pays
  the most for, the whole stack counted. Gil option adds one more choice
  after the items, the gil icon with that price; picking it takes the
  best-selling item, and its tooltip names the item with a line saying so.

A PvP quest and a quest that costs
money ask in FFXIV's Yes/No box over the quest window: the game's own pop-ups
for these can't be raised from addon code with a controller. The game's
other confirmations ask in the same box: making an inn your home, an NPC's
option that asks first (with its price, if it costs money), a party
member's escort quest, and unlearning your talents. Yes stays grey for a
second, or for four when the price is 500 gold or more than 5% of your
money. An option that wants you to type a code keeps the game's pop-up.

Quest banners (on) puts a picture under the offer's title, where FFXIV shows
a quest's image: 372 by 115 units, 11 below the title rule, with soft dark
edges, as measured on the PS5. XIV Forever builds it from your own game files
when the offer opens:

- **Most quests:** the quest giver on the left and the foe you're sent after
  on the right, turned to face each other, over a crop of the world map where
  that foe lives. The foe is the strongest kill target, or the one creature
  that drops the item you're asked for.
- **Elite and boss foes** stand alone in the middle.
- **Dungeon and raid quests** show the instance's loading screen behind them.
- With no foe, the quest giver stands alone over the map where you are.

The foe and the place come from QuestieDB; without it, every banner is the
quest giver over the map where you stand. The loading screens and zone maps
are looked up in `QuestScenes.lua`, which `tools/quest_scenes.py` builds from
the client's `Map`, `LoadingScreens`, `AreaTable` and `UiMapAssignment`
tables. A creature the game hasn't seen yet takes a moment to appear, while
the game asks the server for it.

A description longer than ten lines scrolls with the right stick or the mouse
wheel, and FFXIV's "R Scroll" hint shows under the window. Drag a quest window
by its frame to move it; each kind (offer, result, item request) opens where
you last left it.

Camera (on) does what FFXIV does when an NPC talks to you: the camera comes
in over your shoulder and turns to the NPC, and the cross hotbar steps
away. When the talk ends the camera goes back where it was. It uses the
game's experimental camera settings, so the game may ask once whether to
allow them; accept to keep the camera move.

Box styles (on) gives each kind of speaker FFXIV's box for it: the dark box
with no name for objects such as wanted posters, the Omicron box for
mechanical NPCs, the ghostly box for spirits and ghosts, and the
unknown-power box for demons and old gods. Off, every line uses the plain
box. Yells and whispers (on) shows an NPC's yell in the spiked shout box and
a whisper in the aetheric one, for a few seconds and without taking any keys.

Everything steps aside while DialogueUI is loaded: the game's windows keep
their events, and XIV Forever doesn't offer itself to Spoken.

**With Spoken:** XIV Forever registers as one of Spoken's narrator styles and
offers itself once. Picked, Spoken shows none of its own windows. The page
follows the voice, with FFXIV's auto-advance arrows in place of the gem while
it reads. As a box opens, XIV Forever asks Spoken to read it right away rather
than after Spoken's own short wait (unless NPC voice before reading is on),
and the words stay unseen until the voice starts; when Spoken has nothing to
read, they type at once. Spoken's place, book
and boss lines get a box of their own (dark, parchment and shout) when no NPC
is talking. A quest you hear again with Listen again on the Duty List's quest
menu shows in the aetheric box, as a line remembered. A Spoken new enough to hold a line at a sentence
(`HoldAfter`) waits at the end of each page until you turn it.

The Voice section on the same tab:

- Voiced typing: Letters (each word types out over the time the voice takes
  to say it), Words (each word appears whole as the voice reaches it), or Off
  (the words type at your Text speed).
- Highlight words (off) lights the word being said.
- NPC voice before reading (off) stands in for Spoken's NPC Voice Before
  Reading. On, an NPC says its own recorded hello first, and Spoken's line and
  the words wait for it to end. Off, Spoken cuts the hello whenever it has
  something to read. An NPC with nothing to read always says its hello.
- Greetings (Every time, Once, Once a session, Never) says how often Spoken
  reads the greeting in an NPC's window, standing in for Spoken's Read
  Greetings.
- Both stand in for Spoken's own settings only while Text boxes is on. XIV
  Forever never saves them into Spoken: turning Text boxes off, or removing
  XIV Forever, leaves Spoken as you set it.
- Voice stops (Close or accept, Close, Never; Close or accept by default):
  leaving a conversation or going on to its next part stops the line, and
  Close or accept also stops it when you accept a quest or take its reward.
  Never lets every line read to the end. XIV Forever does the stopping and
  turns Spoken's own Stop When Window Closes off while Text boxes is on,
  because Spoken looks for the game's quest window, which never shows under
  our boxes, and would cut a turn-in line after its first word.
- Listen again in a fight (Hide the box, Stop, Keep showing; Hide the box by
  default): what a quest you hear again from the Duty List does when a fight
  starts. Hide the box fades the box away over 0.3 seconds while the voice
  reads on, and fades it back if the voice is still reading when the fight
  ends; a quest you start in a fight plays with its box hidden. Stop fades
  the box away, then Spoken fades the voice out. Keep showing changes
  nothing.
- When the game cuts the voice (alt-tab with sound in the background off),
  Spoken pauses. The words type on at your Text speed, and A or a click on
  the box plays the voice again.
- In a conversation, □ [X] pauses the voice and resumes it, and △ [Y] plays
  the line again from its start, the box going back to its first page.
  While a voice reads the box, two of XIV's round buttons from
  `ui/uld/CircleButtons_hr1.tex` sit on its top right edge for the mouse: the
  speaker (crossed out while paused) and the replay arrow. Pause is Spoken's
  stop, so the voice picks up at the start of the words on screen (the game
  can't seek, so a line Spoken keeps whole starts over). A paused voice holds
  the page, even with Auto-advance on, and A reads on in silence rather than
  resuming it. Moving on to the next box, or leaving, takes the paused line
  off Spoken's queue and unpauses it, so later lines aren't stuck. Outside a
  conversation (places, books, bosses, quests you hear again), the box takes
  no buttons until HUD Select lands on it; see [Controller](#controller).

### Balloons

UI Settings > Dialogue > Balloons (on) redraws chat bubbles over heads,
players' and NPCs' alike, as FFXIV's speech balloons from
`ui/uld/MiniTalk_hr1.tex`, with dark Axis text. The balloon draws its own copy
of the words, wrapped at 300 units, because the game puts its own font and
line breaks back on its bubble text while a bubble is up. Inside dungeons and
raids the game's bubbles are off limits to addons and keep their own look.

### Other addons' menu entries

An entry another addon adds to a game menu through `Menu.ModifyMenu` breaks
that menu for the controller: the menu opens, but the game's window cursor
never appears, so the D-pad, ✕ and ○ do nothing, and the game logs
"Interface action failed because of an AddOn"
(`ADDON_ACTION_FORBIDDEN ... SetPreferredGamepadInteractTarget()`).
Achievements' "Compare Achievements" did this to every player menu, including
the one △ [Y] opens on your target. Polestar and ImprovedForever_Auction
already skip their entries with the gamepad interface on.

`!XIVForever_Menus` is a tiny addon that loads before every other addon (the
client loads addons in folder-name order, and `!` sorts first). It wraps
`Menu.ModifyMenu`, so each entry another addon registers is added only while
the keyboard and mouse interface is on. Nothing in the game's own code calls
`Menu.ModifyMenu`, so wrapping it taints nothing of the game's. Addon
Settings > XIV Forever Menus > Hide other addons' menu entries (on) switches
it; the row is greyed out when the companion addon isn't installed.

### Pop-ups

The game's controller interface doesn't give the release-spirit prompt
(`DEATH`) the controller in this client: Back has to focus it before ✕
works. While that prompt or the corpse's resurrect prompt
(`RECOVER_CORPSE`) is up, XIV Forever binds ✕ to its first button, so ✕
releases your spirit or resurrects you straight away, as Confirm does in
FFXIV. Once Back focuses the prompt, the game's own pop-up bindings take ✕
back. Invites, trades and other pop-ups the game keeps unfocused on purpose
are left alone.

### Window cursor

UI Settings > General > Window cursor (XIV Forever) puts FFXIV's pointing hand
(`ui/uld/Cursor_hr1.tex`, the same art as the main menu's) in place of the
game's arrow in every window and menu the D-pad moves through, and plays the
cursor sound (Sound Settings > General > Cursor sound, with Menu sounds on) each time
it moves within a window. Default keeps the game's arrow, without a sound.
The hand is a small frame of its own (`XIVForeverWindowCursor`, 32 units
tall, Fullscreen Dialog strata so it sits over pop-ups). Every frame it reads
where the game puts its cursor frame (`SmartNavigation`, the button's left
edge or the button's own cursor anchor), puts the fingertip there, and pokes
like the main menu's hand (below). It hides and dims with the
game's cursor. A texture drawn inside the game's cursor frame came out about
six times too big, so the hand never touches that frame beyond hiding the
arrow. Nothing is anchored to the game's buttons, so it still moves in a
fight. It turns the game's targeting colour while a spell waits for a target,
rotates to point up where the game's cursor sits under a button (tabs), and
steps aside for the merchant's repair hammer.

### Context menus

UI Settings > General > Context menus (XIV Forever) draws the game's own
menus (on a target, a party member, a name in chat, the minimap and drop-down
lists) as FFXIV's context menus, with the Duty List menu's measurements: rows
22 apart in Axis 14, warm white entries (grey when one can't be
used), gold titles, FFXIV's grey rounded frame in place of the game's border
and gold glow, a thin line for each divider, FFXIV's check boxes and radio
dots, its ▷ on entries that open another menu, and the dark band under the
row you're on, by D-pad or by mouse. With a controller the hand sits at the
row's left edge, where FFXIV puts it. Pointing at another row with the mouse
hides the hand, since FFXIV shows none for the mouse, and the D-pad brings it
back on the game's row. The game still builds and runs every
menu: XIV Forever only restyles its rows as they're made and follows the
selection, so every entry works in a fight as it did before. Default keeps
the game's look. A change shows the next time a menu opens.

## Settings window

XIV Forever Settings and HUD Layout, under System in the main menu, open XIV
Forever's settings window. It follows FFXIV's System Configuration and
Character Configuration windows: a column of sections down the left, the
section's tabs and settings beside it, and Default, Apply and Close along the
bottom. XIV Forever Settings opens on the section you last looked at other
than HUD Layout, and HUD Layout on HUD Layout. The window opens with the
column selected, and leaving it puts the main menu back on the entry that
opened it.

It is drawn with FFXIV's own art: the window frame with its title in Trump
Gothic (the side panel's Preview heading too), the × button, the section icons in their frames, the footer buttons,
the tabs, the gold highlight and pointing hand on the row you're on,
checkboxes, dropdowns, sliders, text fields and panels, with FFXIV's Axis and
Miedinger fonts. `tools/window_art.py` bakes the frame (`WindowA_BgNormal`
and `WindowA_BgSelected`), the × button (`WindowA_Button`), the footer
buttons (`ButtonA`), the icon frames (`IconA_Frame`) and the section icons
(`ui/icon/000000/000041_hr1.tex` and seven more) into `Textures/Window/`
(`python3 tools/window_art.py XIVForever_Media`). The rounded gold ring
around a selected button slot is XIV Forever's own: `tools/field_ring_art.py`
bends the square ring in `Textures/Menu/Input.tga` around the slot's shape
(`python3 tools/field_ring_art.py XIVForever_Media`). The button icons are
FFXIV's own, the Xbox set or the PlayStation set to match the controller
you're holding (other controllers get the game's icons). Opening, closing
and confirming play FFXIV's sounds.

The layout is drawn for 2560 × 1440, where every texture shows at its own
size, one texture pixel to one screen pixel, and scales to other screens.
The highlight glides between rows, the menu fades in and out, and the strip
slides in. The hand pokes toward its row as FFXIV's does, measured from
1080p footage of FFXIV's main menu. Every 0.633 s it moves 9% of its width
toward the row in 0.07 s, goes straight back over 0.31 s, then rests.

- **Column.** One icon per section, in FFXIV's order (below). While the
  column is selected, the name of the section you're on floats above its
  icon. UI Settings > General > Settings sections > Icons and names (XIV+)
  puts each section's name beside its icon instead. Moving through the
  column shows each section at once.
- **Page.** The section's tabs run along the top with white labels, as
  FFXIV's do. Each tab is at least FFXIV's width and grows to hold its label
  with room on both sides; a section with one tab has no tab row. A value
  too long for its dropdown steps its text down, to 18 at most, and an open
  dropdown widens to hold its longest choice. The help line at the bottom
  says what the row you're on does. A note after its first paragraph goes
  to the side panel, and help too long for the line moves there whole. The
  side panel's text steps down, to 18 at most, to end above the Preview; a
  row whose choices still don't fit describes only the chosen one.
- **Footer.** Default puts every setting on the tab back to its default,
  Apply keeps your changes, and Close goes back to the main menu. Apply is
  grey while there's nothing to apply.

| Button | In the window |
| --- | --- |
| L1 / R1 | Previous or next tab in this section; wraps around |
| L2 / R2 | Previous or next heading |
| D-pad ↑ ↓ | In the column, the previous or next section. On the page, move between settings. A fresh press past the last one goes to the footer, onto Apply when there are changes and Close when there aren't; a held one stops at the last setting |
| D-pad ← → | On the page, step a value or pick a slot; held, it repeats and speeds up. Only ✕ turns a setting on or off, so on those rows and on buttons, ← goes back to the column. In the column, → goes to the page. In the footer, ← → move between the buttons |
| ✕ [A] | What the bar along the bottom says: turn on or off, next value, open a dropdown, pick from it, set a button, or run. In the column it goes to the page, and in the footer it presses the button |
| ○ [B] | Close a dropdown. From the page or the footer, go back to the column; from the column, go back to the main menu |
| □ [X] | Reset this setting to its default |
| △ [Y] | Apply |
| R3 | Play the sound on a sound row, or the highlighted one in its dropdown |
| Back [View] | Try it in game; held, go straight to adjusting in the strip |
| Start [Menu] | Close |

The keyboard and mouse work too: arrow keys, Enter, Escape, Q and E for
tabs, Page Up and Page Down for headings, Delete to reset. Point at a row to
select it, click it again to change it, and click the arrows either side of
a value to step it down or up. Click or drag along a slider's bar to set it.
The wheel scrolls the list one row per notch and leaves the selection where
it is; over the section column it changes sections while the column has the
cursor. A row that scrolls under a still pointer doesn't take the selection.
Click a section's icon to show it, and click the footer buttons or the × in
the corner.

- **Apply.** A change shows at once, and Apply keeps it. A gold dot marks a
  setting that isn't at its default, and "was …" one you changed since the
  last Apply; the side panel names the default and the value before your
  change. The bar along the bottom names what each button does here, and
  dims Reset when the setting is at its default.
- **Leaving asks.** Leaving with changes you haven't applied (○ in the
  column, Close, the × or Start) asks "Apply the changes you've made?" in
  the window's own Yes/No box, drawn in FFXIV's window art, with Yes
  selected. Yes keeps the changes. No puts every setting
  back as it was at the last Apply. ○ or Start in the box goes back to the
  window. Default only changes the tab's settings; Apply keeps that too, and
  No undoes it.
- **Sounds.** Moving through a sound's dropdown plays each sound, and R3
  plays a sound row's sound again without changing it. On the Windows rows,
  R3 and each change play that group's opening sound through the game, so
  you hear what the choice gives, DaylightUI included.
- **Try it.** Press Back: the menu shrinks to a strip at the top showing
  that setting, and the controller goes back to the game. Tap Back to
  return to the window on that setting, or press Start to leave, which asks
  first when there are changes to apply. Hold Back to take the controller to
  the strip:

  | Button | In the strip |
  | --- | --- |
  | D-pad ← → | Step a value or pick a slot; ✕ turns a setting on or off |
  | D-pad ↑ ↓ | The previous or next setting in the tab |
  | ✕ [A] | As in the menu, with dropdowns opening under the strip |
  | □ [X] / △ [Y] | Reset / Apply |
  | ○ [B] | Hand the controller back to the game; the strip stays |
  | Back [View] | Back to the window, on the strip's setting |
  | Start [Menu] | Close |

  Only the bare buttons go to the strip, so L2 and R2 combinations still
  reach the cross hotbar while you adjust it.
- **Setting a button.** Keybind works like FFXIV's: each command has two
  slots. Pick a slot with D-pad ← →, press ✕, hold any of L1, R1, L2, R2,
  Back and Start, then press and let go of a button, or press a key. Escape
  cancels, and it gives up after 6 seconds. □ clears the slot. A chord
  belongs to one command, so setting it takes it from the other.
- **Presets.** Keybind > Movement > Preset sets every command at once.
  Each preset keeps the commands you change while it's chosen, so switching
  back brings them back. Reset to Preset, under it, drops your changes to
  the chosen preset only.
  - **XIV Forever** (the default): the cross hotbar on L2 and R2, sets and
    Next Enemy on R1, shortcuts on L1 + R1. The face buttons and L1 stay
    the game's.
  - **XIV**: FFXIV's default layout. A is Select Target/Confirm: with
    nothing targeted it targets what's under the cursor or your soft
    target, and with a target, or something to use in front of you, it
    acts on it (talk, loot, use or attack) through the game's Interact with
    Target. With nothing to target in front of you, or a mailbox, herb or
    other object to use out of a fight, A uses it. With a target circle up
    it confirms the circle. B cancels the circle or drops
    your target, X opens the map, Y jumps, L3 draws your weapon and R3
    toggles first person (zooming back out to where you were). R1 taps for
    the next set and holds to pick one; L2 or R2 + R1 or L1 cycle enemies.
  - L1 in the XIV preset: pressed while you move, or held while you push
    the left stick, it starts Auto-run. Held, it gives L1's shortcuts, also
    while you move: L1 + R1 draws your weapon or dismounts, L1 + right stick
    zooms, L1 + D-pad up or down steps through the enemies in your fight,
    L1 + Y, B, X or A picks what D-pad left and right cycle (friends and
    NPCs, enemies, party members or players), L1 + Back hides the interface
    and L1 + Start takes a screenshot. L1 + D-pad left or right still steps
    through the raid. Holding L1 claims it from the game, so its friendly
    targeting hold is gone in this preset.
  - **WoW**: the game's own controller layout beside the cross hotbar.
    L1 and R1 are the game's friendly and enemy targeting (tap for the
    nearest, hold for its targeting buttons) and L1 + R1 its shortcuts,
    except D-pad left and right, which change the cross hotbar's set in
    place of the hidden game bar's page. The face buttons and D-pad press
    the game's own bar (jump, interact, back, inspect and its D-pad slots),
    L3 starts Auto-run, R3 pings, Back puts the cursor on the Duty List and
    Start opens the game's radial menu.
  - L1 + R1 rows work whichever layer is up: with R1 left to the game
    (WoW, or Change sets with R1 off), they take their buttons in the
    game's L1 + R1 shortcuts, and its other shortcuts stay.
- **Live preview.** The side panel shows a sample of the element a setting
  changes, under its description, redrawn on every change. It is the
  element's true size times the largest whole number up to 3 that fits (the
  caption says 2X or 3X), so it stays on whole pixels; an element wider than
  the panel is shrunk instead. Every page whose settings change how
  something looks has one:
  - **Cross:** the bar with L2 held and R2 set back. Transparency adds the
    bar at rest above it. Custom's W cross hotbar section shows both
    halves.
  - **Display:** four recasts running.
  - **UI Settings' General, HP & EXP, Target, Party List, Status and
    Combat:** their elements, the window cursor and the rested moon among
    them. The target bar shows DoT damage left, and the party list shows
    the target highlight on two members.
  - **Banners:** each moment's own banner, the zone title, the countdown
    and the Obtained pop-ups.
  - **Duty List:** sample quests under Polestar's step. Duty information's
    rows show a run in The Deadmines, and Bosses in raids one in Molten
    Core.
  - **Nameplate Settings' General:** an enemy and a party member.
  - **Players and Enemies & NPCs:** each group out of combat, in combat,
    and in combat and targeted. Enemies get their four colors.
  - **Markers:** the arrow, the auto-attack ring, the focus marker and the
    soft target ring on two sample enemies.

  Control Settings, Sound Settings, Gamepad Settings and Other Settings
  change behaviour, so they have none. Rows on a settings page only redraw the panel. HUD
  Layout rows and the banners' Time shown also play the element on
  screen, where its place, size and timing show.
- **It remembers where you were**, section, tab and row, even after a reload.
- **Fights.** A fight closes the window, and it won't open during one.
  Changes you haven't applied wait: after the fight the window comes back
  with them the next time you open the menu, still waiting for Apply.
  Logging out or reloading while they wait keeps the last applied values.

The sections follow FFXIV's configuration categories in FFXIV's order:
Character Configuration's first, then System Configuration's, then HUD
Layout, which FFXIV's System menu lists after both. HUD Layout keeps its own
System entry as in FFXIV; XIV Forever Settings opens the rest.

| Category | Tabs |
| --- | --- |
| Control Settings | General (preset, movement and the camera, which FFXIV's General tab holds too), Target (auto-target, target type and enemy cycling, soft targeting, auto-attack, D-pad targeting, target circle) |
| UI Settings | General (Appearance, class icons, logging out, window cursor), HP & EXP (HP and MP bar, EXP bar, rested moon), Target (target and focus bars), Party List, Status (your bar and every status icon), Combat (cast bar, damage numbers), Banners (moments, zone titles, countdown, Obtained pop-ups), Duty List (the list and the quest progress line), Dialogue (text boxes, choices, box styles, yells and whispers, quest rewards, balloons) |
| Nameplate Settings | General (on or off, size, incoming heals, shields and DoT damage left), Players and Enemies & NPCs (name, HP gauge, class icon, guild and color per group), Markers (target arrow, focus marker, soft target ring, optionally on D-pad party picks) |
| Hotbar Settings | Display (recast timers, Lock hotbar, Masque), Cross, Custom |
| Sound Settings | General (on or off, menu sounds), Moments (targets and combat, group, quests and progress, items and sets, chat and other), Windows (window and button sounds, window groups) |
| Gamepad Settings | Gamepad (Button Configuration with HUD Select, shortcuts, the main menu's button) |
| Other Settings | Other (Merchants, Troubleshooting, XIV Forever Menus, Reset all settings, below). There's no DaylightUI section: each XIV Forever element takes over from DaylightUI's while it's on, and setting it to Default gives the job back |
| HUD Layout | Every element's position, size and transparency: Hotbars (the cross hotbars and their fine-tuning), Character (status bar, HP and MP bar, EXP bar, rested moon, cast bar), Target & Party (target and focus bars, party list), Duty (Duty List, quest progress), Text & Banners (text about you, banners, zone title, countdown, Obtained pop-ups, control guide, text box) |

FFXIV gives nameplates their own Character Configuration category, files
Button Configuration under System Configuration's Gamepad Settings, and
keeps positions in HUD Layout, so XIV Forever does too. The departures:
FFXIV calls the nameplate category Display Name Settings, where XIV Forever
uses WoW's word; FFXIV's Sound Settings is one page, and its HUD Layout
filters one element list by System, Hotbars and Duty, where XIV Forever
splits each into tabs; and Nameplate Settings opens on General, which FFXIV
lists last, because the switch the other tabs need is there. When a
section's tabs don't fit the row at FFXIV's width, the room beside the
shorter labels goes first, then the labels shrink.

### Saving and resetting

XIV Forever saves only the settings that differ from their defaults
(`xiv.store`), so a setting you never changed follows its default when the
default changes. The game's Options window (Options > AddOns > XIV Forever)
reads and writes through XIV Forever the same way, so it no longer saves
every default when it loads. The first load after this change cleans up once
(`xiv.dropDefaults`, `settingsVersion`): it removes each saved value that
equals its current default or the default it replaced, so earlier installs
pick up the new defaults. Values you chose away from both stay.

Other Settings > Reset > Reset all settings asks first in the settings
window's Yes/No box, with No selected. `/xiv reset` has to be typed twice
within 5 seconds, and the Reset button in the game's Options window pressed
twice. Going ahead takes XIV Forever's
controls, camera and targeting values off the game's temporary layer and
writes back any game values an earlier version saved (see [Controls, camera
and targeting](#controls-camera-and-targeting)), puts XIV Forever's buttons
back to their defaults the same way picking them does, so the game's Shift
and Ctrl emulation follows the triggers back, clears every saved setting
and reloads the interface. After the reload the default XIV Forever preset
applies again. Your cross hotbar slots (kept per character) and the
settings window's last section, tab and row stay. It won't run in a fight.

### Positions

Every movable element has three HUD Layout rows: Anchor, Horizontal and
Vertical. `Layout.lua` places it.
- **Anchor** is one of nine points of the screen: the corners, the middle of
  each edge, and the center. The element's own matching point sits that far
  from it: a bar anchored Bottom right keeps its bottom right corner that
  far from the screen's.
- **Horizontal and Vertical** are in the game's UI units, the same units
  WoW's own frames use. Right and up are positive.
- **Sizes follow the game's UI scale.** FFXIV draws its HUD at a fixed
  pixel size at any resolution, and so does WoW at a given UI scale. Every
  element is sized in the game's UI units, from FFXIV's 1080p pixel sizes,
  so it matches FFXIV and WoW's own frames on a 1080p screen and grows or
  shrinks with the game's UI scale like WoW's frames. Until 2026-12-19 every
  element was sized against the screen's height instead (1080 lines), which
  ignored the UI scale and drew everything a third larger than FFXIV on a
  1440p screen. Saved positions keep their numbers, so a moved element
  shifts toward its anchor by the same factor as its size.
  An element anchored to an edge or corner stays there; a centered one
  stays centered.
- **Ranges from the screen.** The sliders' ranges come from the actual
  screen and the element's anchor, so any element can reach any edge of an
  ultrawide.
- **Changing the anchor** keeps the element where it is and rewrites
  Horizontal and Vertical from the new point.
- **Move**, the first row of each element's section, hides the menu and
  outlines the element on screen with its sample showing.
  - The D-pad moves it by the rows' steps, and the strip at the top shows
    its anchor and position.
  - A mouse can drag the outline. When you let go, the element takes the
    anchor point it is nearest to, judged by which third of the screen its
    middle is in, so something dropped near a corner stays with that
    corner.
  - A keeps the new place, B puts it back, X moves it to its default, and
    closing the menu keeps it.

The cross hotbar uses the same units, so its Button size and gaps are in
the game's UI units too.

The first load after this change clears the old position settings (and the
hotbar's fine-tuning, whose units changed) once, so every element starts
from its default. Sizes, transparency and everything else stay.
Banners, the zone title and the countdown keep their height as a percent
of the screen, centered, and their size in the game's UI units. The
settings menu is drawn at the same size, shrunk only when the screen is too
small for it. Text about you is measured from the screen's
bottom middle, and the Obtained pop-ups from its center, with ranges from
the screen's size.

Profiles from the design doc come with their settings. Not in yet: a
blurred background (WoW gives addons no way to blur the world), and a
cursor-move sound (FFXIV's isn't among the sounds this addon
has).

## Controls, camera and targeting

XIV Forever runs the game's own gamepad movement, camera and targeting
settings, FFXIV-style. Control Settings > General > Preset picks how:

| Preset | Movement | Camera | Targeting |
| --- | --- | --- | --- |
| XIV Forever (default) | Auto: run where the stick points; in a fight tanks backpedal, and healers and ranged face forward | Stays where you put it (camera pivot disabled) | Soft target ahead, full auto-target, stays on enemies fighting you |
| Game Default | The game's gamepad mix | The game's gamepad camera | The game's gamepad soft targeting |
| Off | The game's, or Controller Forever's | The game's | The game's |

A preset is a starting point: every setting on the three tabs stays
adjustable, and changing one turns the preset to Custom. Each setting
defaults to the XIV Forever preset's value, so Disable camera pivot. starts
on and Stay on enemies in the fight starts at Enemies fighting you. A preset
sets all its values first and then writes the game's settings once, so the
game never gets a half-applied preset (such as camera auto-adjustment
written while the pivot setting still held its old value). A Standard preset
saved by an earlier version becomes Custom, keeping its settings, and an
install still on Off, the earlier default, moves to XIV Forever with the
one-time cleanup (see [Saving and resetting](#saving-and-resetting)).

XIV Forever never writes these settings into the game's settings file.
Every value it sets is a temporary one (`C_CVar.SetTempCVar`), on the same
layer the game's own gamepad mode uses, and lasts until the game closes.
Off and Reset all remove them (`RemoveTempCVar`), and with a controller in
use put back the game's own gamepad values for the eight settings that
layer shares (targeting and the pivot speed, `game.BLIZZARD`). Turning the
camera pivot back on removes camera auto-adjustment's value the same way. So
removing or disabling XIV Forever leaves the game's own settings as they
were: they return the next time the game starts. An earlier version wrote
its changes into the game's settings and kept your values (`gameSaved`);
XIV Forever writes those back once, out of a fight, and drops them.

Labels follow FFXIV's Character Configuration where FFXIV has the setting
(Movement Settings, Camera Speed (Stick), Disable camera pivot., Standard
Type Camera Auto-adjustment, Enable full auto-target., Auto-target Priority,
Target Type); the rest are additions (the menu no longer marks them; the
design doc does).

- **General, movement:** movement type (Tank, 360° Movement, 360° Movement (Face
  Forward), Auto, or your own strafe angles and turning), facing where you
  go on mounts, in water and in the air, and the run threshold.
- **General, camera:** horizontal and vertical stick speed, reversed axes, maximum
  zoom, the camera pivot with its return delay and speed, and Standard
  Type's auto-adjustment.
- **Target:** full auto-target, auto-target by priority, Type 1 or
  Type 2 next-enemy order, staying on enemies in the fight, enemy and
  friendly soft targeting, making the soft pick your target, keeping
  auto-attack on a new target, what Interact does to a new enemy, helpful
  actions on yourself, and ground target aiming. The cross hotbar's enemy cycling and auto-attack options
  sit here too, with D-pad targeting and the target circle.

Targeting and the pivot speed sit on the game's gamepad layer, which the
game resets whenever the controller takes over, so XIV Forever writes them
only while a controller is in use, and again right after it takes over.
Targeting changes made during a fight wait until it ends; movement and
camera changes apply at once. XIV Forever also swaps the movement settings
itself when a fight starts and ends, because the game keeps its in-fight
movement after your first fight until it restarts (Tank strafed and turned
with the camera out of combat). So "Moving, fighting or casting" turns
you while casting only in a fight. Not in yet: stick deadzones and the
trigger press point (the game allows those only out of combat through its
gamepad config), FFXIV's camera height and "Look at target when speaking."
(they use the game's experimental camera settings), the target ring, and
lock-on.

## Control guide

The game shows a list of controller hints in the top left
(`GamepadPersistentInputLegend`). Its list is fixed, so it goes wrong after a
rebind and never mentions combos. XIV Forever puts its own guide in that
spot, read from the live bindings, with the game's button art. It is on by
default with a controller. FFXIV has no such list; it teaches through Active
Help pop-ups, so this is XIV+. Final Fantasy games with an on-screen guide
were the references, and Crisis Core Reunion's blue back panel gave the
backgrounds.

The rows follow what you hold:

| Holding | Rows |
| --- | --- |
| Nothing | R1, L1, L1 + R1, the D-pad, L3, R3, Start (out of fights) and Back, as XIV Forever binds them (swap, healer mode and the raid nav included) |
| L1 | Friendly targeting: party members, mark, yourself, pet, assist |
| R1 | Hostile targeting: last enemy, ranged attack |
| R1, choosing a set | The face buttons and D-pad as Set 1 to 8 |
| L1 + R1 | The [Shortcuts](#shortcuts) layer |
| The game's HUD modifier | The game's own shortcuts |

Out of a fight with the game's window cursor on one of its windows, it lists
the window cursor and the previous and next window. With the Duty List
cursor up, it lists the cursor's keys, and the quest menu's when that is
open. In a conversation it lists Next and Leave, with Pause (Resume while
paused) and Replay while a voice reads the box; with HUD Select on the text
box, it lists Pause, Replay, Stop and Switch. It hides while a
menu, HUD Select or the game's radial is up, and while you hold L2 or R2
(the cross hotbar shows its own labels). It moves below the party list if the two
overlap.

| Setting | Values | Default |
| --- | --- | --- |
| Gamepad Settings > Control Guide > Control guide | XIV Forever, Default (the game's legend), Hidden | XIV Forever |
| Gamepad Settings > Control Guide > Background | None (bare text with the HUD's glow), Blue (a soft glow behind each line that runs into the next), Pills (FFXIV's hotbar-help pill behind each row), Duty List (the Duty List's blue text on a fainter glow) | Blue |
| Gamepad Settings > Button Hints > Button icons | Auto (letters or shapes, from the pad), Auto (Native) (as Auto, but the game draws its own interact icon), Letters, Shapes | Auto |
| HUD Layout > Text & Banners > Control Guide | Move, Anchor, X, Y, Element Size (50 to 200%), Transparency | Top left, 4 and -10 units |

Button icons sets the art of every button XIV Forever draws. Over the unit
or object you can use in front of you, XIV Forever draws the button that
uses it (Select Target's button, or else the game's interact button) in
place of the game's icon, in every preset. Auto (Native) leaves the game's
icon, which always shows the game's interact button. An object without a
nameplate keeps the game's icon, since the game draws it in the world.

The blue in Blue and Pills is FFXIV's hotbar-help blue (0, 73, 132). Pills
are cut from the cross hotbar's art. Blue and Duty List copy Crisis Core
Reunion's back glow: each line gets its own soft glow (a vertical Gaussian,
rising before the button art and fading out past the label, weaker toward
the right), and neighbouring lines overlap, so the stack reads as one cloud
that follows the label lengths. In two columns, each line's glow runs from
the first column through the second column's label, so the columns share
one background with no gap between them. One 64 by 64 texture holds the soft edge and
the flat middle; `tools/guide_art.py` bakes it
(`python3 tools/guide_art.py XIVForever_Media`). The game's legend hides through
`GamepadShowPersistentInputLegend`, set as a temporary value, so removing
XIV Forever brings it back. Default removes the temporary value, which
leaves your own saved one in charge.

## Shortcuts

WoW puts its windows on the Start radial, and XIV Forever's main menu takes
Start. To reach them without a menu, hold L1 and R1 together, in either
order, and press:

| Button | Does |
| --- | --- |
| Y | Character |
| B | Bags |
| X | Map and quest log |
| A | Spellbook |
| D-pad up / right / down / left | Talents / Professions / Group Finder / Friends |
| L3 | Auto-Run (the right stick steers it) |
| R3 (hold) | Look behind |
| Start | The game's radial |
| Back | Hide the interface |
| Right stick up / down | Zoom in / out, faster the further you push |

It runs from the cross hotbar's R1: when R1 goes down with L1 held, or L1
goes down while R1 is held, the buttons above get the game's own key binding
commands in place of the set picks, and letting go of R1 neither targets nor
changes sets. L1 stays with the game, so L1 on its own still opens the
friendly targeting bar. That bar is part of the game's gamepad bar, which the
cross hotbar keeps hidden, so it never shows while L1 + R1 is held.

Holding L1 also starts the game's ally targeting: the right stick picks the
ally it points at, and letting go of L1 targets the nearest ally if nothing
else was picked. The game stops both when R1 joins L1, but R1 belongs to the
cross hotbar, so XIV Forever does it instead:

- **L1 first:** R1's press clicks the game's shortcuts bar D-pad left button
  on its release edge. That only tells the game L1 was used, so letting go of
  L1 targets no one. R1's press then turns off the game's right-stick aiming
  (`C_GamepadTargeting.Disable`).
- **R1 first:** XIV Forever takes L1 while R1 is held, so the game never sees
  L1 and the layer comes up on L1's press. L1 goes back to the game when R1 is
  let go, and if L1 is still held then, its release reaches the game, which
  ignores it.

A 0.2 second check also watches L1 and R1 and puts the layer away if a
release goes missing. The layer needs the cross hotbar and Change sets with
R1. on, and goes away if Change Hotbar Set is moved to L1. A game window that
switches tabs with R1 takes R1 while it's open, so the layer can't open another
window until it closes, and R1's release goes to the window instead. Each 0.2
second check looks at R1 itself, and the first one after R1 comes up puts the
layer away. If R1 is let go without the layer and its release never arrives,
set picking ends one check later, without a tap. Gamepad Settings > Shortcuts > Open
windows with L1 + R1. turns it off.

With no shoulder held, L3 draws and sheathes your weapon (Auto-Run moved to
L1 + R1 + L3) and R3 targets what the cursor is over: anything, enemies only
or friends only (dead ones too, for resurrecting), falling back to the soft
target in front of you when the cursor isn't on a unit. Either can go back to
the game. L1 + L3 for Auto-Run isn't possible without taking L1 from the game:
auto-run has no slash command, so only a key binding can start it, and a key
binding can't check L1.

Cycling through enemies (R1, L2/R2 + R1 and L1, the D-pad, right stick
flicks) moves on to the next enemy whenever you have a live enemy targeted.
With none, it targets what you point at first: the live enemy under the
cursor (or under a crosshair addon's aim), then the soft target ring's enemy,
and only then the next enemy. When R1's game binding targets friends, it does
the same with friends. Control Settings > Target > Target what you point at
first. turns the pointing off.

## Appearance

UI Settings > General > Appearance holds the settings every XIV Forever element takes
its looks from, like DaylightUI's general page. Each defaults to XIV, the
original look, and changes nothing until you pick something else.

| Setting | Choices | What it changes |
| --- | --- | --- |
| Text font | XIV, any font below, the game's four fonts, LibSharedMedia fonts | Names, labels and other words on the target and focus bars, party list, nameplates, cast bar, damage numbers and loot pop-ups |
| Number font | the same list | Levels, HP and MP, percentages, cast and status timers, stack counts, damage numbers and EXP |
| Text size | 70 to 160% | The same text, and the nameplates' level and letter marks with it. Each line keeps its baseline, so labels stay on their bars and grow upward |
| Text outline | XIV, Thin, Thick, None | XIV keeps each element's own soft glow; the others swap it for the game's outline or nothing |
| Color softness | 0 to 80% (15%) | Mixes XIV+ colors toward grey (DaylightUI's range and default) |
| Color brightness | 40 to 100% (95%) | Dims XIV+ colors |
| Money | Gold, silver, copper; Gil (Gold, silver, copper) | How amounts read in quest windows, conversations and loot pop-ups. Gil counts one per copper, so 1g 23s 45c reads 12,345 gil, and loot money shows XIV's gil icon |

### Default UI Size

UI Settings > General > Default UI Size is FFXIV's Default UI Size from
System Configuration > Display Settings. FFXIV's help for it reads: "While
the size of individual HUD elements and windows can be freely adjusted, this
setting determines their initial display size. Selecting “Apply All” will
reflect these changes in all UI elements, including those already displayed
on the screen."

| Setting | Choices (default) | What it does |
| --- | --- | --- |
| Default Size | 60 to 140% in 5% steps (100%) | The size Default puts an element back to: every Element Size on HUD Layout (the hotbars, HP and MP, EXP, rested moon, cast bar, job gauge, status bars, target, focus, party list, Duty List, quest progress, control guide, banners, zone title, countdown, Obtained pop-ups, text box, which also sizes the choices and quest windows). Default on an element's Horizontal and Vertical puts it at its default place scaled the same way from its anchor. Changing it alone leaves sizes and places you've set |
| Apply Change to All UI Components | Apply All | After a Yes, sets every one of those to the Default Size, including the ones you've resized, and counts as applied at once with the Default Size; other changes still wait for Apply. Each element also moves from its anchor by the share its size changed: one in its default place goes to the default place for the new size, and one you've moved keeps its spot relative to its anchor. Elements that share an anchor (the bars at the bottom, the party list and control guide, the status bars and Duty List) keep their gaps, so they don't grow into each other. The rested moon on the EXP bar stays at 100%, since it already grows with the bar. Banners, the zone title and the countdown take theirs without a sample, as they read it when they next show |

FFXIV offers 60, 80, 90, 100, 110, 120 and 140%; XIV Forever uses 5% steps
over the same range, as Element Size does. Nameplates, damage numbers and
Text size keep their own sizes; FFXIV gives its flying text a size of its
own.

### Class icons

UI Settings > General > Class icons picks the icon left of each name on the
party list and on players' nameplates. XIV (the default) gives each class
the XIV job closest to it: Warrior, Paladin, Archer for hunters, Rogue,
White Mage for priests, Sage for shamans, Black Mage for mages, Summoner for
warlocks and Conjurer for druids. WoW uses the game's own class icons
(`UI-CharacterCreate-Classes` with the game's `CLASS_ICON_TCOORDS`). WoW
framed sets the same art, its own border cropped away, inside XIV's bronze
frame: XIV Forever draws the game's art 7/64 in from each edge and lays a
ring cut from a job icon over it, so it ships no Blizzard art.

Party list and Nameplates, in the same section, choose what each shows:
the class icon (the default) or a portrait. Portrait puts the player's face
(the game's `SetPortraitTexture`, unmasked) in the same ring. The party list
also offers 3D portrait, a live, animated head (a `PlayerModel` at portrait
zoom, with the ring on a frame above it); nameplates don't, since a live
model per plate costs too much for a 22-pixel icon. Anyone the game can't
draw (out of sight or offline, per `UnitIsVisible`) and the party test's
sample members show their class icon; the side panel shows your own
portrait. Rows redraw on `UNIT_PORTRAIT_UPDATE`, `UNIT_MODEL_CHANGED` and
`UNIT_CONNECTION`.

The flat portrait comes with its own opaque black background, so 3D
portrait background only reaches the 3D heads. Role (the default) puts the
XIV job tile's colour behind each head: blue for tanks, green for healers,
red for the rest. A member's role is the one the group finder assigned
(`UnitGroupRolesAssigned`); with none, your own comes from your talents
(`xiv.role`) and a member's from their class (warriors and paladins tank,
priests, shamans and druids heal). Class shades a grey tile in the class
colour, and Black is plain black. Custom
opens a row per class whose picker lists every XIV job and every WoW class,
plain and framed, each with its icon beside its name. Display class icons
under Party List and Class icon per player group under Nameplate Settings turn
them off.

`JobIcons.lua` holds the icons. `tools/job_art.py` bakes the 43 XIV job icons
from XIVAPI into `XIVForever_Media/Textures/Jobs.tga`, 64 px each, eight to a
row in job order, so a job's cell follows from its number. Cell 44 holds the
frame ring: White Mage's icon with everything inside a rounded square 8 px
in (5 px corners) made transparent. Cells 45 to 47 hold the tank, healer and
damage backgrounds, rebuilt from Warrior's, White Mage's and Black Mage's
icons without their symbols: each row's median colour outside the symbol,
fitted with a quadratic down the tile, so the top light stays and the
symbol's shadow goes. Cell 48 is Black Mage's background in grey, scaled to
the brightest role tile so a white class colour doesn't wash out the face.

`Appearance.lua` does the work. Each element gives its text a face
(`xiv.Appearance.face(fs, path, size, role)`, role being text or number)
and anchors it by its baseline (`xiv.Appearance.place(fs, point, relative,
relativePoint, x, y, cap)`, cap being the font's cap ratio for that point).
A change re-applies every face and anchor, then lets each element lay its
text out again; during a fight it waits, since the game locks the status
timers then. Elements whose text has edge copies (the soft glows) take their
alpha from `xiv.Appearance.glowAlpha`, so an outline choice hides them. The
party list and the HP, MP and EXP bars build those copies with
`GlowText.lua`: rings of eight FontStrings, each ring with its own radius,
alpha and palette color, repainted when Appearance changes. A
FontString's own alpha is its text color's alpha in this client, so
SetAlpha can't hide them. Zone titles, banners and the countdown keep their
display lettering and size, since their layout is measured from each title
font's own metrics.

Color settings (the XIV+ edge colors under Your status effects so far) are
lists like the others: left and right step through 24 named colors, A
opens the list, and each row shows a swatch. The four default edge colors
are on the list.

## Fonts

Pick them under UI Settings > General (Text font and Number font), or in
any addon's LibSharedMedia font list.

| Font | FFXIV uses it for |
| --- | --- |
| XIV Axis | body text, chat, tooltips |
| XIV Axis Medium | names, cast bars, headings (DaylightUI's general font) |
| XIV Miedinger | small all-caps labels such as HP and MP |
| XIV Eurostile Extended | big numbers: health values, the cast bar's time |
| XIV Eurostile Extended Black | levels, bold numbers |
| XIV Eurostile Bold, Oblique, EuroStyle | key binds, counts, accents |
| XIV Maven Pro (Regular, Medium, Bold, Black) | FFXIV_UI's target labels |
| XIV Jupiter | zone titles and the big gold banners (Canada Type's Jupiter Pro; bring your own `Jupiter Pro Regular.otf`) |
| XIV Jupiter Figures | flying text and EXP: Jupiter with its old-style figures and lowercase as small capitals, made from your Jupiter Pro by `tools/figures_font.py` (see Damage numbers) |
| XIV Cinzel | a free stand-in for Jupiter, with the same carved capitals (SIL Open Font License, `Cinzel-OFL.txt`) |
| XIV Noto Sans SC, TC, KR, JP | Chinese, Korean and Japanese text (see below) |
| XIV Noto Sans | Russian text (see below) |

FFXIV's Chinese and Korean clients draw words in their own cuts of AXIS
(ChnAXIS and KrnAXIS), which can't be shipped, so XIV Forever ships Noto
Sans Medium in their place (SIL Open Font License, `NotoSansCJK-OFL.txt`).
On a Simplified Chinese, Traditional Chinese or Korean client every word
that would be AXIS draws in Noto Sans SC, TC or KR, and zone titles use
gold letters made from it (see Title letters), unless you pick a font
yourself. Only your language's font and letters load. Noto Sans JP is there
for you to pick: WoW has no Japanese client, and AXIS already holds
Japanese. `tools/cjk_fonts.py` downloads Noto Sans
Medium and cuts each to Latin, punctuation and one character set: GB 2312,
Big5, every Hangul syllable and JIS X 0208 (`python3 tools/cjk_fonts.py
XIVForever_Media/Fonts`, needs fontTools).

A Russian client uses Noto Sans Medium (`NotoSans-OFL.txt`) the same way:
AXIS Regular's Cyrillic letters are full width, as Japanese text wants them,
and the other fonts have few or none. `tools/noto_font.py` cuts it to Latin,
Cyrillic and punctuation from the variable Noto Sans, and draws the → it
lacks:

```
python3 tools/noto_font.py "NotoSans[wght].ttf" XIVForever_Media/Fonts/NotoSans-Medium.ttf
```

AXIS Regular's own ‘ ’ “ ” … and ° are full width too, which left holes in
French and German lines, and it has no non-breaking space, which French puts
before a colon. `tools/quote_font.py` points those six marks at the narrow
ones the font also holds and the non-breaking space at the ordinary one, in
AXIS Regular and Medium, and changes nothing else. AXIS Oblique is cut from
the result:

```
python3 tools/quote_font.py XIVForever_Media/Fonts/AxisRegular.ttf XIVForever_Media/Fonts/AxisMedium.ttf
python3 tools/oblique_font.py XIVForever_Media/Fonts/AxisRegular.ttf XIVForever_Media/Fonts/AxisOblique.ttf
```

Maven Pro has no non-breaking space either, and its license doesn't allow a
changed copy under its name, so a French client may show a box where one
falls if you pick it.

## Languages

XIV Forever reads the game's language when it starts and shows its settings,
menus, windows, banners and messages in it. There is nothing to set. It has
words for every language the game ships: English, German, French, Spanish
(Spain and Latin America), Brazilian Portuguese, Russian, Korean, and
Simplified and Traditional Chinese. A line without a translation shows in
English.

Where FFXIV has the same feature in that language (German, French,
Simplified and Traditional Chinese, Korean), the words follow FFXIV's.
Names of WoW's own things follow WoW's. **No native speaker has checked
these yet**, so corrections are welcome.

Some text stays English: slash commands, the event log and other
diagnostics, and the names of FFXIV places and songs in Spanish, Portuguese
and Russian, which FFXIV itself was never translated into.

**Correcting a line.** Each language is one file in `XIVForever/Locales`,
with the English on the left and the translation on the right:

```
["Movement"] = "Bewegung",
```

`%1`, `%2` and so on stand for a name or number XIV Forever fills in; they
can move, but must stay. `["Default@button"]` is the word "Default" where it
labels a button, for languages that need another word there. Latin American
Spanish uses `esES.lua`, and `esMX.lua` holds only the lines that differ.

**Adding text.** New text in the code goes through `xiv.text("English")`,
with a line for it in each file. This lists lines that are missing, unused
or have lost a `%1` (`python3 tools/words.py list words.json` writes out
every English line and the files that use it):

```
python3 tools/words.py check
```

## Sounds

Every moment has a dropdown. "Default" leaves WoW alone, "Silent" mutes
WoW's sound and plays nothing, and anything else plays that FFXIV sound
(picking one plays a preview). Moments with no game sound file for XIV
Forever to mute, such as Chat opens, list Off in place of Default and
Silent: XIV Forever plays nothing and leaves the game alone. `/xiv sounds`
prints the current choices, `/xiv mute` turns them all off and back on, and
`/xiv play <sound>` plays one.

| Moment | Default | Game sound muted |
| --- | --- | --- |
| Target selected / cleared | Switch Target / Untarget | the select and deselect clicks |
| Combat starts | Aggro | none |
| Window opens / closes | Open / Close Window | only the window groups set to FFXIV or Silent (below) |
| Menu buttons and tabs | Confirm | game menu buttons, character tabs |
| Chat opens | Off (no sound) | none |
| Whisper received | Notification | the whisper chime |
| Group invite | Incoming Tell 1 (Master channel) | the invite chime |
| Ready check, dungeon ready | Incoming Tell 2 (Master channel) | the ready check chime (also the dungeon-ready one) |
| Error message | Error | the error voice lines (`Sound_EnableErrorSpeech` off as a temporary value for the session, removed when set back) |
| Loot window | Obtain Item | none |
| Equipment set, Screenshot | Change Gear Set, Screenshot | none |
| Cross hotbar set changes | Change Hotbar | none |
| Quest accepted / turned in | Quest Accepted / Quest Complete (each with all seven expansions' versions) | the turn-in chime |
| Level up | Level Up | the level-up sound |
| New spell learned | Feature Unlocked | the teaching spell's sounds (the trainer's cast and the chime on you), muted only while a trainer or quest reward window is open and for 3 seconds after it closes, since other spells use the same files |
| Achievement | Hunting Log Complete | none |
| Loot roll won | Win Lot | the loot toast's sound, which money and other loot toasts share |
| Entering a dungeon, Party full, Boss fight failed | Enter Instance, Full Party, Instance Failed | none |
| Logging out | Log Out (Master channel, with the game's music off and its other sound at a quarter while it plays) | none |

### XIV Forever's own windows

Sound Settings > General > Menu sounds (on) plays FFXIV's sounds in the main menu,
its settings window and Edit Hotbar: Open and Close Window as they open and
close, Open Window for the settings window's Yes/No box and Edit Hotbar's
delete question, Remove Item for Edit Hotbar's Yes,
and the cursor, accept, back and blocked sounds described under FFXIV's own
sound files below.

### FFXIV's own sound files

Eight sounds from FFXIV's UI sound bank, `sound/system/SE_UI.scd`, are in
the addon as `FFXIV_UI_<number>.ogg`, each 10 dB below the bank's level to
match FFXIV's in-game mix: Switch (103), which FFXIV plays on every HUD
Select press and tab change, and on the selections in its character
creator; Leave (110), as Cancel takes the HUD Select cursor away; three
cursor candidates (Cursor 1 to 3: 074, 122, 101) for Sound Settings > General >
Cursor sound; and two countdown candidates (Tick 1 and 2: 140, 088) for
Countdown tick; and Gauge Chime (153), the older job gauge chime, for the job
gauge's Sound at 5 points. It's rendered a semitone lower, the pitch FFXIV
plays it at as Monk's Chakra reaches 5 and Ninja's Ninki reaches 50. The pack's Gauge Full recording matches the
bank's 155. The menu shows only those names, not the file numbers.
FFXIV's Confirm sound, which plays as you pick a menu entry and as a
context menu opens, isn't in the benchmark's copy of the bank; the
Confirm recording matches it. Matching the bank's 75 sounds against FFXIV
footage found Switch and Leave clearly, but the
cursor tick and countdown tick only faintly (footage music drowns them), so
those two are pickers with a preview: choose the one that sounds right.
Cursor sound plays each time the selection moves in the main menu and
settings (rows, sections, categories, picker lists, hotbar boxes, value
steps and mouse hover) and in Edit Hotbar's Yes/No question. A sound picker
plays the sound being chosen instead. The countdown tick plays with each big
number from 5 to 1.

XIV Forever's menus use six sounds, each picked in Sound Settings > General:
Cursor sound (default Cursor 3, 101); Accept sound (default Confirm) for
choosing, opening the settings window or a page, Apply, Default, opening a
Duty List menu, ticking a setting, and picking or moving a command in Edit
Hotbar; Switch sound (default Switch,
103) for changing tabs and for each HUD Select press on the Duty List;
Leave sound (default Leave, 110) for B taking the cursor off the Duty List;
Back sound (default Cancel, which matches FFXIV's 114) for
going back, closing a list or the Yes/No box, and clearing a binding; and
Blocked sound (default Error, which matches FFXIV's 049) for a press that
does nothing: the end of a list, a value at its limit, Reset, Default or
Apply with nothing to change, an empty slot in Edit Hotbar, or an entry that can't be used. A
held direction plays the blocked sound once, not on every repeat. Menu
sounds off silences all six.

### Windows

Sound Settings > Windows > Window groups picks XIV Forever, Default or Silent
for each group of windows.
The game gives each group one shared sound file, and a mute works per file, so
the windows in a group change together:

| Group | Default |
| --- | --- |
| Character, spellbook and professions | Default |
| Map, quest log and quest givers | Default |
| Bags and loot | Default |
| Journals, books and mail | Default |
| Game menu and other windows | XIV Forever |
| Achievements | XIV Forever |

XIV Forever uses the sounds picked under Window opens and Window closes.

### Music (prototype)

XIV Forever ships no music. `tools/music_import.py` builds a separate
addon, XIV Forever Music, from your own FFXIV install. The free trial's
install has every track it uses: A Realm Reborn through Shadowbringers.
[MUSIC.md](MUSIC.md) has the steps for players.

Players don't need Python, FFmpeg or this repository. `tools/music_bundle.py
<folder>` builds two downloads, and the release workflow attaches them to
each GitHub release:

- `XIVForever-Music-Importer-Windows.zip`: `Import XIV Music.bat`, the
  importer, Python's embeddable package and `ffmpeg.exe`.
- `XIVForever-Music-Importer-Linux.tar.gz`: `import-xiv-music.sh`, the
  importer and a static `ffmpeg`. It uses the system's `python3`. A
  double-click with no terminal opens it again in Konsole, GNOME Terminal or
  xterm, which waits for Enter at the end.

Both downloads also hold a README and the licenses (`files/licenses/`).
Python 3.15.3 and FFmpeg n8.1.3 (BtbN's LGPL build) are pinned by URL and
SHA-256 in `music_bundle.py`. `--cache <folder>` keeps those files between
runs. The launchers and README live in `tools/music_bundle/`. From the
repository, run the importer directly:

```
python tools/music_import.py
```

It finds WoW Forever's AddOns folder on its own: `World of Warcraft` under
Program Files, a drive's root or `Games` on Windows; in Steam (Proton)
prefixes, Wine, Lutris and Bottles prefixes on Linux; and in
`/Applications` on macOS. It takes the one that has XIV Forever in it. It
finds FFXIV, the full game or the free trial, on its own in the usual
places: the official installer's and Steam's Windows install records (both
Steam apps), every Steam library (Windows, Linux, Flatpak and macOS Steam),
`SquareEnix\FINAL FANTASY XIV - A Realm Reborn` under Program Files on any
drive, XIVLauncher on Linux (`~/.xlcore/ffxiv`), Wine and Lutris prefixes,
and the macOS client and XIV on Mac. It prints both folders it used.

When it finds no WoW Forever, it asks for the folder: the one with
`_forever_` in it, `_forever_` itself or `Interface/AddOns`. When it finds
several, it lists them and asks for a number. When it finds no FFXIV, it
asks for the install folder, `game` or `game/sqpack`. It strips quotes from
a pasted path. When it doesn't run in a terminal, it asks nothing and stops
with the message instead. `--addons "<folder>"` and `--game "<folder>"`
name the folders and skip the search.

It uses `ffmpeg` (or `ffmpeg.exe`) next to the script when there is one,
otherwise the one on the PATH. It reads the track names from
`XIVForever/Music.lua` (about 290), finds each file through the game's own
BGM sheet, and checks that the drive has 7 MB free for each track still to
build. It unpacks each file from `game/sqpack` (`ffxiv` and `ex1` to `ex3`;
Ogg Vorbis, or CRI HCA for tracks a later patch re-encoded). It renders
the intro plus repeats of the game's own loop to about 6 minutes (Ogg
Vorbis q4, about 6 MB a track). A track with no loop points, which the game
plays through and starts again, is copied as it is.

It builds four tracks at a time and prints `[done/total]` as each one ends;
the full pack took 3 minutes on a 24-thread PC. Each track is written to
`<name>.ogg.part` and renamed when it's complete, so a build that's
stopped early leaves no broken track. The next run removes leftover
`.part` files and builds what's missing.

It adds a second of silence for Silent and writes `AddOns/XIVForever_Music`
with a `Tracks.lua` list. The full pack is about 1.6 GB. Run it again after
an update to add new tracks; `--force` rebuilds them all. Restart the game
after a new pack, since `/reload` doesn't find new files. The pack is a
full copy, so you can uninstall FFXIV afterwards.

Sound Settings > Music has:

- **XIV music** (on), **Battle music** (on) and **Mount music** (on). The
  first one's help says when the pack is missing tracks that `Music.lua`
  now uses, and to run the importer again.
- **Fade out** (2 s): how long the old track fades out when the music
  changes. The new one fades in over a second. A change back before the
  fade ends fades the same track back up without restarting it. Battle and
  boss music fade the old track out in half a second and start at full
  volume. Fades move the game's Music volume as a temporary value, which
  only XIV Forever sees and the game drops when it closes. They stay out of
  the way while the logout scene lowers the sound, and a fade cut off by a
  reload gives the volume back on the next load.
- **Night from** (18:00) and **Night until** (6:00), by the server's clock,
  for the night music of places that have it.
- **This zone**, under Where you are: the zone or dungeon you're in. It
  changes the same setting as that place's own row, so you can fix the
  music where you stand. A zone with no row of its own (one XIV Forever
  doesn't list) gets one here, keyed by its map, and keeps the usual music
  until you pick something.
- One row for each listed zone, dungeon and raid. Each picks Usual music
  (the game's own), Silent, or one of about 260 FFXIV places. A place brings
  its own day, night, battle and boss music, so a zone needs one pick. The
  places are towns, field areas, dungeons, trials and raids, grouped by
  region and by duty type and expansion. Up and down move through the list;
  left and right jump to the start of the group, then to the one before or
  the next. Moving through the picker plays the place under the cursor after
  a moment; the zone's music comes back when the picker or the menu closes.

These rows stay in XIV Forever's own settings window. The game's Options
window would put 260 places in one dropdown, so it shows only the rows
above them.

The places come from FFXIV's own data. Each field map has invisible music
ranges in its layout files (`planevent.lgb` for A Realm Reborn,
`planmap.lgb` and `planner.lgb` for the expansions), and each range names a
BGMSituation row: the day, night and battle tracks. A place is one distinct
set of tracks, named after the zone where it covers the most ground, or
"Zone: Area" when it isn't that zone's main music. Towns take the state
their music switch ends the story in (the Crystarium and Eulmore get their
night music). Dungeons take the track from InstanceContent or the
territory's BGMSituation, and their expansion's dungeon boss theme, since
FFXIV starts boss music from its duty scripts. Trials and raids play their
fight music throughout. Areas with event, festival, minigame and tavern
music are left out.

Without the pack nothing changes. With it, the music is picked in this
order, and a track missing from the pack falls through to the next:

1. In a dungeon or raid: the place's boss track from `ENCOUNTER_START` to
   `ENCOUNTER_END`, its battle track while in combat (both only with Battle
   music on), then its night or day track. Dungeons and raids not listed
   play a default place: the Tam-Tara Deepcroft for dungeons, the Binding
   Coil for raids.
2. Outside: the place's battle track in combat, the chocobo theme while
   mounted, the inn theme while resting unless the place is a town, then the
   place's night track at night and its day track otherwise.

A zone set to Usual music plays the game's music throughout, battle and
mount included. Each WoW zone's default place is a judgement call by look
and mood, spread across all four expansions, such as Elwynn Forest on
Middle La Noscea, Loch Modan on the Lochs, Silithus on Amh Araeng,
Scholomance on Akadaemia Anyder and Molten Core on the Bowl of Embers. WoW
Forever's own dungeons and raids (the Hall of Thanes, Demon Fall Canyon,
Karazhan Crypts, the Crystal Vale and the rest in its `Map.db2`) have
defaults picked by name.

Checked offline (`tests/music_test.lua`, `tests/menu_test.lua`): fades,
crossing back mid-fade, battle cutting in, each choice, night music, a pick
from an older version falling back to the default, unlisted zones and
dungeons, This zone following you, previews, group jumps in the picker, the
logout scene and reloads. The importer was run against the free trial:
a full build with the Linux download's `ffmpeg`, the Windows download under
Wine, and its folder prompts in a terminal.

### With DaylightUI

DaylightUI swaps some of the same sounds. XIV Forever takes those moments
over while its sounds are on. It mutes DaylightUI's window, click, error and
whisper files and plays the FFXIV sound in their place, including in DaylightUI's own windows (bags,
talents, the spellbook). It also holds DaylightUI > General > Sounds >
Windows on the game's own for as long as XIV Forever's sounds are on, so the window groups set to
Default play WoW's sound. Before that hold, DaylightUI muted the game's bag
and map sounds and XIV Forever muted DaylightUI's, so those windows went
quiet. The whisper sound is left alone while DaylightUI's
guild chat sound or chat alert uses the same file, since muting it would
silence those too. Turning Sounds off lifts those mutes. If you'd rather keep
DaylightUI's own, set the matching XIV Forever sound to the game's, or
change DaylightUI:

- Window opens / closes: DaylightUI > General > Sounds > Windows: the game's own.
- Menu buttons and tabs: DaylightUI > General > Sounds > Clicks: the game's own.
- Whisper received: DaylightUI > Chat > Whisper sound: the game's own (or none).
- Error message: DaylightUI > QoL > Error sound: off.

XIV Forever never lifts a mute DaylightUI still wants, and re-mutes its own
files if another addon lifts them.

## Cross hotbar (test)

The first piece of the all-in-one addon in the design doc. It is on by
default; Cross > Enable cross hotbar. or `/xiv crossbar` turns it
off, and it remembers that. Turn Controller Forever off while it's on: both
take the triggers.

- **Using it.** Hold L2 or R2, then press a D-pad direction or face button.
  Slots fire as you press, not when you let go.
- **W cross hotbar (WXHB).** Turn on Custom > Enable WXHB with L2 and R2
  double tap, then double tap L2 or R2 and hold the second press. It needs
  Hold controls. As in FFXIV, it brings up Cross Hotbar 8 on the face buttons
  by default; Custom > W Cross Hotbar picks the bars and adds the D-pad.
- **Expanded hold.** Hold one trigger, then the other (Custom > Enable
  expanded controls with L2+R2, on by default). L2 then R2 and R2 then L2
  each bring up a bar of 8 in the middle of the main row: both Extra bar 1
  by default, one of two extra bars WoW adds. Each can show any set's side,
  a side of the set after or before yours (FFXIV's Cycle Up and Cycle Down),
  or either extra bar. It doesn't work with Toggle controls.
- **Sets.** Hold R1: FFXIV's Change Set diagram shows which button picks each
  set (1 to 4 on the face buttons, 5 to 8 on the D-pad). A quick tap of R1 on
  its own does what R1 does in the game's key bindings, such as targeting the
  nearest enemy (target bindings and click bindings are run as a macro;
  anything else targets the nearest enemy). Hotbar Sets > Tap R1: Next set
  makes a tap step to the next set that has abilities instead. With Sets
  follow forms on (Hotbar Sets, off by default), the forms that switch the
  game's own action bar (its bonus bars 1 to 4, such as druid forms, rogue
  stealth and warrior stances) use sets 5 to 8. Paladin auras are on the stance bar but don't
  switch the game's bar, so they leave the set alone; following `[form:N]`
  instead put a paladin on set 5 whenever an aura was up.
- **Enemies.** While a trigger brings up a bar, R1 targets the next enemy,
  nearest first, and L1 goes the other way, FFXIV's L2/R2 + R1 and L1 from
  its manual. Control Settings > Target > Cycle enemies with L2/R2 + R1. turns it off,
  and then R1 changes sets there too.
- **Set Selection.** WoW has no drawn weapon, so a fight counts as drawn and
  the rest as sheathed. Under Custom > Set Selection, tick the hotbars a
  tap of R1 steps through (with Tap R1: Next set) while sheathed and while
  drawn. With auto switching
  on (off by default), a fight's start and end switch to the first ticked
  hotbar with abilities.
- **Duty actions.** While a trigger brings up a bar, R3 uses the extra action
  button. Blizzard's code for this client says Forever has no extra action
  bar (`Camelot/ExtraActionBarOverrides.lua`), so this probably does nothing
  until one turns up in game.
- **Edit mode.** Hold a trigger and press Back, FFXIV's Edit Hotbar. Back on
  its own works whether or not the game treats the triggers as Shift and
  Ctrl, and goes back to the game (Blizzard's Focus UI) when you let go.
  Press a slot's buttons to pick its command, then another slot to move it
  there or swap the two, or the same slot to delete it (Yes or No). B drops a
  pick, Back ends edit mode, and R1 still changes sets, so commands can move
  between sets. The screen dims except the side you hold. The picked
  command's icon sits in the slot's glossy frame, clipped to its rounded
  corners, the button hints sit in a rounded box, and the blue band fades
  out at its top and bottom edges as well as its sides. It stays closed in
  fights and while the padlock is locked; Cross > Enable edit mode.
  turns it off.
- **Auto-attack.** As in FFXIV, a harmful action used on an enemy from the
  cross hotbar starts your auto-attack too: the press runs `/startattack`
  and then clicks a separate cast button holding the action. (The earlier
  version clicked its own button again from that macro; the game never
  registered that click, so it started the swing and never cast.) Spells that break on damage (every rank of Sap,
  Gouge, Blind, Polymorph, Hibernate, Shackle Undead, Wyvern Sting, Scatter
  Shot, Fear, Mind Soothe, Soothe Animal, Banish, Seduction, Mind Control and
  Repentance, taken from Classic's spell data) and anything used from
  stealth are left alone. Attack and Shoot only ever start, so pressing them
  again never stops you. Control Settings > Target > Actions turns each off. Improved
  Forever's "Square attacks" and "Square shoots the wand" stay on Square with
  no trigger held, so the two don't overlap; switching to the wand by
  distance can't work in a fight, since no addon can read range there.
- **Interact on a new enemy.** The game's Interact both targets the enemy in
  front of you and starts your auto-attack, so a hunter's Auto Shot or a
  wand fires from afar and pulls it. Target only, when you'd shoot (with a
  bow, gun, crossbow, thrown weapon or wand in the ranged slot) and Target
  only (always) make the first press only target it; the next press attacks
  as before. While you have no live enemy targeted and a live enemy is your
  soft target, a state driver binds Select Target's button and the game's
  interact button to `/target [@softinteract,harm,nodead][@softenemy,harm,nodead]`.
  Talking, looting and objects are left to the game. Control Settings >
  Target > Actions; Target and attack (the game's way) is the default.
- **New ranks.** WoW Forever leaves your bars on the old rank. When you
  learn a new rank, slots holding the rank just below it switch to it, out
  of fights and never while you're holding something on the cursor. Lower
  ranks you keep on purpose (two or more below) stay. `/xiv ranks` upgrades
  everything at once. This follows Controller Forever's RankUp and UpRank.
- **New abilities.** With the gamepad UI on, the game already drops a new
  spell into set 1 (in its order: R2 + A, X, B, Y, then L2 + the D-pad...).
  A few seconds later XIV Forever places anything the game didn't put on a
  visible slot: the set you're on, then sets 1 to 4, in the same order.
  Passives, low ranks, Shoot and Throw, anything already on the cross
  hotbar in any rank, and spells re-taught by a spec change are skipped;
  nothing is placed when you log in.
- **Placing from windows.** When the spellbook, your bags, the macro window
  or a flyout offers to put something on the gamepad bar, edit mode opens
  with it picked up, as FFXIV places from Actions & Traits. Hold a trigger
  and press a slot's buttons to place it (whatever was there is replaced).
  It closes after one placement and hands the window back. Until a trigger
  is pressed, B cancels it and the game's editor together, and Back cancels
  only edit mode, leaving the game's editor open. After that, Back cancels
  (B too, unless the window uses B itself).
  Cross > Place from windows in edit mode. turns it off; the game's
  editor then reaches only sets 1 to 3, which share slots with its gamepad
  pages. In a fight the game's editor opens as usual, since edit mode can't.
  Y in the spellbook opens the game's own editor for moving what's on those
  sets, in or out of a fight. While the game's editor is open, XIV Forever
  lets go of L2 and R2, so holding one picks the editor's matching bar and
  the slot you press is the cross hotbar slot it shows. When the editor
  closes, the triggers go back to the cross hotbar.

  The game's editor still opens first, out of sight, and XIV Forever never
  calls its code: closing it from addon code (as Controller Forever does)
  taints the game's gamepad bindings until a reload, so the game blocks its
  friendly targeting and, in fights, its gamepad bar. Instead L2 and R2 are
  bound to the editor's own Back button until one is pressed. That press
  closes the editor through the game's own code, and as it closes XIV
  Forever takes the triggers back and raises that side, so the same press
  brings up the cross hotbar. The other buttons go to the editor's own
  bindings, so B closes both.
- **Display type.** Cross > Cross Hotbar Display Type picks D-pad +
  Action Buttons (each side's D-pad then face buttons) or D-pad + D-pad (both
  D-pads left of the divider, both face-button diamonds right of it, each lit
  diamond on its own small plate). No screenshot of FFXIV's Type 2 exists, so
  it follows the CrossUp plugin's copy of it.
- **Buttons.** Gamepad Settings > Button Configuration rebinds Highlight Left Hotbar
  (LT), Highlight Right Hotbar (RT) and Change Hotbar Set (RB), FFXIV's names
  for them, plus Duty Action (R3), which FFXIV keeps fixed. Taking a button
  another function uses swaps the two, as in FFXIV; the D-pad and face
  buttons stay with the slots. The game treats each Highlight button as a
  modifier (Shift, Ctrl), so that modifier moves with it. That move changes
  the game's own settings (`GamePadEmulateShift`, `GamePadEmulateCtrl`,
  `GamePadEmulateAlt`), and they stay changed after XIV Forever is gone.
- **The triggers and the game's own bar.** XIV Forever takes L2 and R2 over,
  because the game doesn't report its trigger emulation as Shift or Ctrl, so
  there's no other way to see them. The game's own (hidden) gamepad bar
  still checks whether a trigger is physically held whenever an action slot
  changes, and it never sees the release. So a slot change with R2 held (a
  Seal changing Judgement's slot, say) left it on its R2 page, and a plain
  face button cast set 1's R2 slot instead of interact. Its stance bar
  does the same when it switches on or off, and in Forever a Seal counts as
  a stance change. So, as Controller Forever does, XIV Forever binds the
  plain buttons too: each key the game has on its own gamepad bar (the
  D-pad and face buttons, but not jump or anything else) presses that bar's
  normal-page button directly, so whichever page the game's bar thinks it's
  on no longer matters. While L1 holds the game's friendly targeting bar up,
  they press that bar's buttons instead, so L1 + A still targets you. D-pad
  targeting and the menus still take their keys over, and a game window
  still gets them. The game's bar also no longer re-checks the triggers when
  a slot changes. A window that pages with L2/R2 gets the triggers out of
  fights; in a fight they're the cross hotbar's. A window opened mid-fight
  binds them again as it opens, so every 0.2 seconds of a fight XIV Forever
  takes L2, R2 and R1 back; only a press in that first moment pages the
  window. Edit mode keeps the triggers even with a window open.
- **Placing abilities.** Drag anything the game's action bars take (spells,
  items, macros, mounts, toys, flyouts, equipment sets) onto a slot. Drag a
  slot off to move it, right-click it to clear it. With the game's Lock
  Action Bars on, hold Shift for either, as on the game's own bars. Slots
  can't change during a fight.

**From the earlier test:** the double tap defaults to set 8, as in FFXIV.
Expanded hold defaults to Extra bar 1 for both orders, which holds the
abilities of the earlier L2 + R2 bar.

**The look** follows FFXIV's cross hotbar, measured from footage and FFXIV's
UI data, drawn with FFXIV's own textures (`ActionCross`, `IconA_Frame`,
`ActionBar`):

- the compact diamonds and spacing, with the WXHB halves up and out;
- FFXIV's recast sweep (Display > Recast sweep): the icon goes dark
  and lights back up clockwise inside a circle, with a white hand, and
  flashes when it's ready. It's drawn by the game's own cooldown timer with
  pieces of FFXIV's `IconA_Recast` cut by `tools/recast_art.py`
  (`python3 tools/recast_art.py XIVForever_Media/Textures/Crossbar`), so
  it keeps working in fights. Not checked in game yet: the white hand's
  length (it should stop at the circle);
- each icon is clipped to its frame's rounded corners, as in FFXIV, and
  the Default recast swipe is rounded to match (`tools/shape_art.py`
  draws the mask, the swipe, the Edit box and the edit window's soft band
  edges:
  `python3 tools/shape_art.py XIVForever_Media`). With Masque on, Masque's
  skin does the clipping instead;
- while you hold a side, FFXIV's Edit box sits over the divider: the Back
  button (FFXIV's Select) and "Edit" on a soft, rounded, 72% black box,
  measured from an FFXIV screenshot. It shows only while a trigger brings
  a bar up, and Cross > Enable edit mode. turns it off;
- while you hold a side, its diamonds grow to 110% and every other diamond
  shrinks to 85%, each around its own center: they ease in over 0.1 s and
  snap back when you let go;
- the pale plate behind the bar you hold fades in over 0.1 s and goes the
  moment you let go; the bar you hold draws above the others;
- expanded hold puts its 8 slots in the two inner diamonds' places on one
  plate and hides the divider and trigger labels;
- the 4-button WXHB shows only its face-button diamond, in the outer place;
- LT and RT (L2 and R2 on PlayStation) between each side's diamonds, the
  gold divider with the slot lock under it, and "SET 1" with the set-change
  button;
- Hotbar Help (action names above the bar you hold, on blue backings) and
  the control guide, both only on the bar you hold;
- slot frames, empty slots, a press that sinks and darkens the icon while
  the button is held and flashes the slot, the gold frame on the
  current action, FFXIV's moving dashed border on procs, and cooldown numbers.
  FFXIV's border loops through 8 frames of `IconA_Frame`, 12 a second.

**Settings** mirror FFXIV's Character Configuration and HUD Layout, with
FFXIV's names. Most defaults are FFXIV's; the table gives the others. The
menu marks settings FFXIV doesn't have.

| Tab | Section | Settings |
| --- | --- | --- |
| Cross | General Settings | Enable cross hotbar, Always display cross hotbar, Display hotbar help, Enable duty action input, Enable edit mode, Place from windows in edit mode, Display control guide |
| Cross | Cross Hotbar Transparency | Standard (75), Active Set, Inactive Set (50): 0 to 100, fading the buttons only, not the plate, divider, labels or help |
| Cross | Cross Hotbar Size | Active Set (110%) and Inactive Set (85%), each diamond around its own center. Not in FFXIV, where they're fixed |
| Cross | Cross Hotbar Controls | Hold, Toggle or Mixed |
| Cross | Cross Hotbar Display Type | D-pad + Action Buttons, or D-pad + D-pad |
| Cross | W Cross Hotbar Display Settings | Always display WXHB, Return to XHB after WXHB input, Position WXHB separately from XHB, WXHB input timer |
| Cross | Hotbar Sets | Change sets with R1, Tap R1, Sets follow forms (off) |
| Cross | Abilities | Upgrade spell ranks, Place new abilities |
| Custom | Expanded Hold Controls | Enable expanded controls with L2+R2 (on), Display with: L2→R2 and Display with: R2→L2 (both Extra bar 1) |
| Custom | W Cross Hotbar | Enable WXHB with L2 and R2 double tap, only action buttons or D-pad and action buttons, Display with each double tap |
| Custom | Set Selection | Auto switching (off), customization for sheathed and for drawn, each with Hotbar 1 to 8 boxes (left and right pick a box, A ticks it) |
| Display | Hotbar Display Settings | Display recast times, Recast Timer Position (Type 1 bottom left or Type 2 centered), Recast sweep (FFXIV's or the game's), Lock hotbar (FFXIV keeps its "Enable drag-and-drop repositioning." here) |
| Display | Hotbar Highlights | Proc highlight (FFXIV's orange dashed border, the game's gold proc glow, or Off), XIV+: Suggestions from (Off or Hekili), Hide Hekili (on), XIV+: Smart dispels (on), Flash blue highlights (on), XIV+: Red flash on refused presses (off) |
| Display | Hotbar Text | XIV+: font and size for recast seconds, stack counts, and the labels (trigger labels, SET and its number, the set box). XIV keeps the bar's own Eurostile and Miedinger at 100% |
| Display | Masque | Let Masque skin the slots (off, since a skin replaces FFXIV's frames) |
| Control Settings > Target | Target Type, Actions | Cycle enemies with L2/R2 + R1, Auto-attack with harmful actions, Attack never turns off: cross hotbar options that sit with the other targeting and auto-attack settings |
| HUD Layout > Hotbars | Cross Hotbar | Anchor, Horizontal, Vertical, Element Size (60 to 200%), Transparency. It starts anchored Bottom, 90 px up at 1080 lines. That puts its slots 32 px above the HP gauge's rim (FFXIV: 34) and SET 1 and its box about 14 px above it (FFXIV: 14.5), with the HP and MP bar and the EXP bar under it as in FFXIV's controller layout. An in-game shot scaled onto the official UI guide's screenshot lines the slots, both sides, the set label and both bars up to within a few pixels |
| HUD Layout > Hotbars | Left and Right W Cross Hotbar | The same five, used when Position WXHB separately from XHB is on |
| HUD Layout > Hotbars | Fine-Tuning | Button size, the gaps between buttons, diamonds and sides, and the WXHB's spread and height. Not in FFXIV. Button 40 and the diamond and side gaps (15 and 21) are measured from the official UI guide's controller screenshot at 1080 lines. Between buttons is 8, where FFXIV has 2 (top and bottom buttons 53.5 apart instead of 47.5), to give each diamond more room |

Adjust HUD Layout from the Try-it strip (hold Back on a row) to watch the bar
change: while the strip is on a layout setting, every bar shows.

**Where abilities live.** The cross hotbar keeps no list of its own; every
slot is one of the game's action slots, so the game saves them with your
character and other addons see ordinary action slots.

| Bar | Game action slots |
| --- | --- |
| Sets 1-3 | Forever's gamepad bar, pages 1-3: L2 on its LT bar, R2 on its RT bar |
| Extra bar 1 | Forever's gamepad bar, page 1's LT+RT bar |
| Extra bar 2 | Forever's gamepad bar, page 2's LT+RT bar |
| Sets 4-8 | Keyboard bar slots 13-72 and 145-164 |

So whatever Controller Forever or the game's gamepad bar had on page 1's LT,
RT and LT+RT bars shows up on set 1 and Extra bar 1, and the game's own
gamepad bar shows your changes if you turn the cross hotbar off. Sets 4-8
show anything still on those keyboard bars. On first start, abilities placed
in the first test (which kept its own list) move onto their slots; a slot
that already holds something is left alone.

**What the slots show** comes from the game: icon, cooldown, count or
charges, a gray icon when unusable, blue when out of mana, red when out of
range, procs, and the current action (auto attack, a channel).

**Procs** light a slot with FFXIV's orange dashed border and one flash as
it comes on. Each of these works in fights:

- the game's own proc alert;
- abilities that work only after a dodge, a parry or a kill, or on a
  target below 20% health (Overpower, Revenge, Execute, Victory Rush, Raging
  Blow, Riposte, Mongoose Bite, Counterattack, Hammer of Wrath), once the
  game says they can be used;
- spells a proc made instant (Shadow Trance's Shadow Bolt, Hot Streak's
  Pyroblast, Fireball!, Nature's Swiftness, Maelstrom Weapon at 5 stacks)
  or free (Missile Barrage, Sword and Board, Blood Surge, Lock and Load).
  Procs that boost more than 8 spells, like Clearcasting, light nothing.

A lit ability stays dark while it's on its own recast; the global cooldown
doesn't put it out. `tools/proc_spells.py` reads the test server's data
tables and writes `ProcSpells.lua`: reactive abilities from their aura
state requirements, instant and free spells from the cast time and cost
modifiers of auras that last a while. Rebuild it with `cd tools && python3
proc_spells.py <server>/data/dbc/enUS ../XIVForever/ProcSpells.lua`.
Display > Proc highlight swaps the border for the game's gold proc glow
(XIV+) or turns it off. `tools/ants_art.py` recolours the border blue into
`AntsBlue.tga` for the blue highlights below.

**Blue highlights** mean "press this": the same dashed border in blue. Blue
wins over a proc on the same slot, and a slot flashes once as it lights blue
(Display > Flash blue highlights turns that off).

**Refused presses** (XIV+, off): with Display > Red flash on refused presses
on, a press the game answers with an error or a failed cast within 0.4 s
(not enough energy, out of range, not ready yet) flashes red instead of
white.

- Suggestions from (XIV+, off) follows Hekili Forever's Primary display and
  lights its next suggestion in fights. While it does, Hide Hekili (on) hides
  Hekili's own displays, minimap button and pop-up messages; Hekili keeps
  working out its picks. These are borrowed, never saved into Hekili: turning
  Hide Hekili off, or removing XIV Forever, leaves Hekili as you set it.
- Smart dispels (XIV+, on) lights a dispel while you, your party, your
  target or your soft target has something it removes, and greys it out
  while nobody does. A press goes to your target first, then your soft
  target, then you, then party1 to party4, and uses normal targeting when
  nobody needs it. Purge and Dispel Magic also light for a buff on an enemy
  you target. A party member picked with the party list keeps the press.

Addons can't read auras in fights, so smart dispels use the game's own aura
containers: one per unit and dispel type, filtered to what you can remove,
each showing a protected frame as big as the screen while it holds such an
aura. The press's secure code asks each container's holder
`IsUnderMouse(true)`, which is true only while that frame shows, and a secure
state driver asks the same about five times a second to tell the bar which
dispels to light. The game forbids secure frame references to an aura
container itself, so each sits in a secure holder frame. A new target, soft
target or party refreshes those units' containers. `tools/dispel_spells.py`
writes `DispelSpells.lua` from the dispel effects in the game data, leaving
out Shield Slam and pet spells. Rebuild it with `cd tools && python3
dispel_spells.py <server>/data/dbc/enUS ../XIVForever/DispelSpells.lua`.

**Both triggers held** is noticed three ways: the second trigger's press,
the Shift and Ctrl the game sends for held triggers, and the controller's own
button state checked every 0.2 s. So expanded hold comes up even when the
game doesn't pass the second press on; which trigger came first is
remembered from its own press.

While a game window has the controller, the D-pad and face buttons stay with
the window; in a fight the cross hotbar takes the triggers back. The game's
own gamepad bar is hidden while the cross hotbar is on.

| Command | Does |
| --- | --- |
| `/xiv crossbar` | Turns it on or off |
| `/xiv crossbar hold`, `toggle`, `mixed` | How L2 and R2 bring up a side (Hold is the default) |
| `/xiv crossbar tap 2`-`5` | The WXHB input timer, in the game's 0.2 s checks (2 is up to 0.4 s) |
| `/xiv crossbar wx`, `both`, `sets`, `forms` | The WXHB double tap, expanded hold, R1 set change, sets per form: on or off |
| `/xiv crossbar top` | Always display WXHB: on or off |
| `/xiv crossbar lock` | Locks the slots, even with Shift |
| `/xiv crossbar scale 60`-`200` | Element Size, in percent (steps of 5) |
| `/xiv crossbar status` | What it's doing, which triggers the game sees held, where the slots are, and which keys a game window has |
| `/xiv crossbar debug` | Prints every trigger press and release and every change of side and set |
| `/xiv ranks` | Upgrades every cross hotbar slot to your best rank of its spell |
| `/xiv mark <note>`, `/xiv log [count]`, `/xiv log clear` | Marks the event log, prints its latest entries, or empties it |
| `/xiv ring` | Prints and logs your target's (or soft enemy's, or soft friend's) kind, distance and where it came from, camera zoom and the ring's nearness |
| `/xiv ring trace` | Turns on (or off) the same line in the event log twice a second for each soft target ring. `/reload` saves it |
| `/xiv reset` | Asks, then puts every XIV Forever setting back to its default and reloads; the cross hotbar slots stay ([Saving and resetting](#saving-and-resetting)) |

Not in this test yet: targeting on the bare D-pad, FFXIV's pet hotbar (pet
and mount actions), vehicle and possess bars (the game's bar doesn't come
back for them yet), and form bars for Forever's gamepad stance slots.

## Target markers

Settings: the target arrow, its size, its height above the nameplate (on
XIV Forever's nameplates, the default 4 px rests it on the name, and more
raises it), the slide-in, color, the auto-attack marker, the focus marker, and the soft-target
ring with its offset (30 px by default) and size (60%), both for a target 20
yards from the camera. `/xiv arrow` toggles the target arrow.

Everything uses FFXIV's own textures at FFXIV's own proportions to each other:
a white edge over a glow that takes the color. The look and the motion were
matched against FFXIV gameplay footage (frame-by-frame, 30 fps), not
guessed:

- **Glow**: drawn additively, the way FFXIV does; its falloff from the edge
  matches the footage to within a few hundredths at every pixel. Two stacked
  glow layers let the color run brighter than one WoW texture allows.
- **Color** (FFXIV mode, the default), measured from footage: pink-red
  while an enemy fights you or your group, sky blue for you, your group and
  other players, yellow-green for friendly NPCs and companions. The footage
  has no unclaimed enemy (its dummies draw white), so those use FFXIV's pale
  yellow name color; purple marks an enemy someone outside your group
  tagged. "By reaction" colors every enemy red instead.
- **Hard target**: the big downward arrow above the target. A new one
  appears almost fully bright and settles down about 6% of its height over
  0.15 s; the old one vanishes at once, as in FFXIV.
- **Auto-attack**: while you auto-attack (or auto-shoot), FFXIV's circle of
  two arrows sits on the arrow's crescent. It turns clockwise half a turn in
  0.48 s, then rests 0.98 s.
- **Focus target**: FFXIV's focus marker, an open V with a dot, over your
  focus. It hides while your focus is also your target.
- **Soft target**: FFXIV's thin three-arc ring around the body of your soft
  enemy or soft friend (what WoW's soft targeting picks before you select).
  It turns clockwise at FFXIV's speed (one turn in 1.69 s). When the soft
  target moves, the ring glides to the new one in 0.12 s and its color
  shifts on the way. A new ring fades in at full size, as FFXIV's does,
  flashing white as it lands and then fading to its color. When the soft
  target goes away or becomes your target, the ring grows to about 1.45x and
  fades in 0.18 s. After you clear your target, the ring waits 0.1 s for the
  game to pick the new soft target, so it lands once instead of hopping.
- **Distance**: the ring stays around the middle of the body as the unit
  gets nearer or farther. Its size and its drop below the nameplate both
  scale with 20 yards divided by the unit's distance from the camera:
  its distance from you plus the camera zoom. A unit 20 yards from the
  camera keeps the set size and offset; one 10 yards away gets a ring
  twice the size, twice as far down. The factor stops at 4x close up and
  0.25x far away. Where the distance comes from:
  - Enemies and party members: the game gives their exact position (or
    distance), in and out of fights.
  - Other players and friendly NPCs: the game gives neither, so the ring
    checks which range items reach them (10, 15, 20, 25, 30 and 35
    yards) five times a second and takes the middle of the step they're
    in. Each item reaches about 3 yards past its listed range, since the
    game counts both bodies. The ring eases to a new step over 0.3 s
    instead of jumping. In a fight the game stops answering, so the ring
    keeps its last reading until the fight ends.
  - Where nothing answers, the ring keeps its set size and offset.

  The nameplate can't stand in: the game draws your target's and soft
  target's plates at a fixed scale. `/xiv ring` prints the distance, where
  it came from (position, distance, range or none), the zoom and the
  nearness, and `/xiv ring trace` logs them twice a second until you run
  it again. Tall models still get the ring a little high: the game gives
  no model height.

Placing the ring: the game tells addons only where a nameplate is, so the
ring hangs below the nameplate by **Ring offset** (as Controller Forever's
target brackets do). Set the offset for your camera so it lands on the body.
If the game hides nameplate positions, the ring fades in on the new target
instead of gliding.

The markers keep one size on every plate. The game scales plates on its own:
it shrinks "simplified" ones (minor mobs, minions, friendly NPCs), grows your
target's, and can shrink far-off ones. The markers ignore all of that, as
DaylightUI's plates do, so a plate changing size never shrinks or moves them.

Seeing the soft-target ring: it needs WoW's soft targeting. The XIV Forever
preset turns enemy soft targeting on while you use a controller (Control
Settings > Target > Enemy soft target), and CombatMode's Reticle Targeting
turns it on too. Your
soft enemy is then the enemy straight in front of your character (not
always the one under the crosshair). While you have a target, the soft target stays on it, so the
ring hides. Clear your target while facing an enemy and the ring fades in;
turn to another and it glides over; turn away, or select the enemy, and it
grows and fades. The friendly ring needs friendly soft targeting
(`SoftTargetFriend`), which the XIV Forever preset and CombatMode's preset
leave off; Control Settings > Target > Friendly soft target, or CombatMode's
Support Mode or
its Reticle CVar editor, turns it on. XIV+: its Out of fights value picks
out the friend you face only while you're out of a fight with a controller,
and switches off at fight start, so your spells keep to your real target.

Notes:

- The markers hang from nameplates, so they only show while the unit has one.
  Turn nameplates on for the units you want them on.
- Turn off similar markers so they don't stack: DaylightUI > Nameplates >
  Target arrows: none, and Controller Forever Lock-On's marker
  (`/lockon marker off`).
- Not copied: FFXIV also flashes the soft target's model white. WoW gives
  addons no way to light up a model.
- No ground circle. WoW gives addons no way to draw in the world or to find
  where a unit's feet are on screen. The game's own selection circle is the
  only one, and the only setting for it is on or off (`ObjectSelectionCircle`,
  which CombatMode's Reticle Targeting > Selection Circle drives).

## Party list

FFXIV marks the party member you target with a blue box in the party list,
a soft target with a light yellow glow, and a member who is both with a
combined box. XIV Forever draws these (FFXIV's own tiles, stretched as nine
slices) behind the party member's frame, so they show as a frame around it. The soft glow
follows D-pad targeting's target circle (below) while one is up, and otherwise
WoW's soft friendly target (the `softfriend` unit), which only exists with
friendly soft targeting on.

It finds party frames three ways: DaylightUI's party and raid tiles (through
its API), any frame whose `unit` is `party1`-`party4`, `raid1`-`raid40` or one
of their pets, and your own row and pet when they sit in the same group as
those. That covers Blizzard's frames and most party frame addons. Setting:
Party List Target.

### XIV Forever's party list

UI Settings > Party List > Party list > XIV Forever (on by default) draws
FFXIV's party list in place of the game's party frames: you in row 1, then
each member's class icon, number, level, name, HP and MP bars, cast, and
statuses. The rest of the page and HUD Layout's party rows change it, each
defaulting to the original look except Hide the list while you're solo. The
side panel previews you and the four sample members as you change them: one
leading with a shield, one casting, one low with a heal coming and a debuff
you can remove, and one out of range.

Hits leave FFXIV's white trail on the member's HP bar, in FFXIV's own glow
piece from `PartyList_GaugeHP`: a solid core over the lost part with a soft
pale-blue haze reaching 20.5 above it, 18.5 below and 2 past its right end,
adding light as FFXIV's does. Its left end fades in over 2, with the fill's
colour kept under the fade. It holds for 0.25 s
and shrinks over 0.23 s, the HP bar's timing. Heals show the same glow over
the gain while the bar grows into it.

A member below full HP gets FFXIV's small white ▼ under the left end of
their HP bar, while the number stays at the right; a dead member keeps it.
It's FFXIV's own art from `PartyList_GaugeHP`, which `tools/party_art.py`
adds to `PartyList.tga`, drawn at its own size with its dark-blue edge over
the bar's bottom edge. The game hides HP from addons, so the ▼ takes its
alpha from the game's health percentage through a step curve: 1 below full,
0 at full.

Click a row to target that member and right-click it for their menu, with or
without Shift, Ctrl or Alt held. Pointing at a row shows the member's
tooltip and makes them your mouseover.

Pets (XIV+) join the list the way FFXIV lists your chocobo: after every
member, with their level, name, HP, casts and statuses. As FFXIV's chocobo
row has since patch 3.5, a pet row has no party number. Solo with Hide the
list while you're solo on, the pet's row shows alone, as FFXIV shows a lone
chocobo. Your pet replaces the game's pet frame. A pet row keeps the XIV
colours under XIV+ Colors. By default it also has an MP bar for the pet's
mana or focus, where FFXIV's chocobo shows its summon timer; Display pets'
MP. turns it off. Pet icons puts the pet's portrait in the class ring, or
FFXIV's chocobo companion icon on every pet.
Rows close up in fights too: a secure snippet re-places every shown row
whenever one appears or goes. Clicking, the D-pad and the target highlight
treat a listed pet as a member, unless Skip pets when selecting. is on:
then a left click on a pet's row does nothing (FFXIV's party list hasn't
let you select pets since patch 5.1), right-click still opens its menu, and
the D-pad passes over every pet whatever Include pets. says. FFXIV lists
only your own chocobo; All pets goes further.

| Setting | Choices (default) | What it does |
| --- | --- | --- |
| Hide the list while you're solo. | on | Your own row shows only once you're in a group (a state driver, so it works in fights) |
| Pets | None, Your pet, All pets (None) | XIV+: pets in the list after the members, with no number, as FFXIV lists your chocobo; All pets adds every member's, yours first |
| Pet icons | Portrait, Chocobo (Portrait) | What a pet shows in the class icon's place: its portrait in the class ring, or FFXIV's chocobo companion icon |
| Display pets' MP. | on | XIV+: an MP bar for each pet's mana or focus; MP still decides which pets get one |
| Display pets' casts. | on | The cast bar over a pet's name line, as on FFXIV's chocobo row |
| Skip pets when selecting. | off | A left click on a pet's row does nothing and the D-pad passes over every pet, as with FFXIV's party-list pets |
| Colors | XIV, XIV+ (XIV) | XIV+ gives each member's HP bar and words their class color, softened by Color softness and brightness |
| Display class icons. | on | The icon left of each name; Class icons under UI Settings > General picks which. Off, the rows move left into the icon's place, with the leader crown and target highlight beside them and clicks starting where the list does; the ready-check, summon and rez marks shrink to 14 and hang left of the bars under the crown |
| HP | Value, Percent (Value) | Percent reads the game's own health percentage, so it works while Forever hides HP |
| MP | All, Mana only, None (All) | Mana only hides the bar for rage and energy users, and follows shapeshifts |
| Display party members' casts. | on | The cast bar over the name line |
| Out-of-range transparency | 0 to 100 (55) | How far members out of range fade |
| Status effects | All, Debuffs only, Your buffs only, None (All) | Which statuses show after the bars |
| Display only debuffs you can remove. | off | Debuffs your class can dispel, cure or cleanse (the game's `RAID` filter) |
| Most statuses | 1 to 10 (5) | How many debuffs, and how many of your buffs, each member shows |
| Status size | 50 to 200% (100%) | The statuses against the rows; they refit to whole pixels at their own size |
| Row spacing (HUD Layout) | 36 to 80 px (40) | The step from one member to the next |
| Grow (HUD Layout) | Down, Up (Down) | Up puts you at the bottom and the others above you; Vertical still sets the top |

## Duty List

UI Settings > Duty List > Duty List > XIV Forever (on by default) draws
FFXIV's Duty List in place of the game's quest tracker: the quests you
track, top right under the minimap, each quest's name with its kind's icon
right of it, and under it what to do next. Each step ends in FFXIV's arrow
chip; a done step dims to 60% and takes FFXIV's check. The quests are the
game's watched quests, in the game's order (it sorts them by distance when
you change zones), so tracking and untracking in the quest log, and the
game's auto-track on accept, work as usual.

- **Kind and state** use the nameplates' quest icons (see
  [Quest markers](#quest-markers)): the flame ring for dungeon, raid, group
  and elite quests, the plus for class quests, the speech bubble for the
  rest. A quest in progress shows the !; a finished one the green check.
- **Steps** are the game's objective lines with the count moved to the end
  as FFXIV writes it ("Kobold Vermin slain 4/10"). A finished quest shows
  where to turn it in (its completion text, or the game's "Ready for
  turn-in"), a failed one "Failed", and a quest with no objectives its
  summary from the quest log. Long lines wrap, right-aligned.
- **Key items**: a quest's usable item sits between its name and its icon,
  as FFXIV shows key items. Clicking it uses the item (a secure button over
  the icon, moved only out of fights). No controller button uses it yet.
- **Size and place**, fitted to the official UI guide's 1080p screenshot,
  which shows the Duty List at 150%: its arrow chip is FFXIV's own art at
  1.5 times its size. At 100%, names are Axis at 13.9 px and steps 12 px
  (FFXIV's usual 14 and 12), both fitted across whole lines. Baselines are
  22.1 px from a name to its first step, 20.1 px between steps and 31.1 px
  from a quest's last step to the next name, and wrapped lines 1.31 lines
  apart. The icon (29.8 px) and the chip (23.6 px, FFXIV's
  standard-resolution `ToDoList` art at its own size) share a column 13.9
  px right of the text, centred on the name's capitals and the step's lower
  case. Lines wrap at 331 px. The colors were fitted on screenshots with
  plain backgrounds: names cream (248, 234, 202) with a dark gold glow (105,
  82, 18), steps pale cyan (205, 230, 240) with a teal glow (22, 86, 114).
  `tools/duty_art.py` builds the chip, the check, and the dungeon block's
  red icon and bar (`python3 tools/duty_art.py XIVForever_Media`).
- **Other trackers**: the game's tracker is stopped before it sets itself
  up (its three setup functions emptied while the addon loads), and what's
  left is see-through and takes no clicks. Questie's tracker is turned off
  in Questie's settings while the Duty List is on and turned back on when
  it isn't. DaylightUI's tracker is switched off through its plugin API. It
  only listens to that setting while Questie is loaded, so with DaylightUI
  Quests and no Questie the Duty List steps aside. Setting the Duty List to
  Default brings the game's and Questie's trackers back after a reload.

| Setting | Choices (default) | What it does |
| --- | --- | --- |
| Duty List | XIV Forever, Default (XIV Forever) | Default leaves the game's quest tracker |
| Quests shown | 1 to 10 (5) | How many quests show at most |
| Quests | Tracked, This zone, Whole log (Tracked) | Where the quests come from; Whole log lists every quest without tracking them |
| Order | Game, Recent, Nearest, Level, Ready first (Game) | Recent is the quest you last made progress on (kept per character); Nearest uses the game's distance to each quest |
| This zone first | off | Quests in your zone go to the top, whatever the order |
| Finished quests | In full, Name only, At the end (In full) | How quests ready to turn in show |
| Done steps | Dim, Hide (Dim) | Steps finished in a quest still in progress |
| In dungeons | Everything, This zone, Names only, Hide (Everything) | What shows inside a dungeon or raid |
| Duty information | on | Inside a dungeon or raid, the dungeon's name and its bosses at the top of the list (see Dungeons below) |
| Bosses in dungeons | Progress, By count, Every boss, Last defeated (Every boss) | How Duty information shows a dungeon's bosses (see Dungeons below); Last defeated is XIV+ |
| Bosses in raids | Progress, By count, Every boss, Last defeated (Progress) | The same for a raid's bosses |
| Elapsed time | off | XIV+: a clock under the dungeon's name, counting up from when you entered |
| In fights | Everything, Focused quest, Hide (Everything) | XIV+ for the last two; Focused quest keeps the quest you focus, or Polestar's |
| Key items | on | A quest's item beside its name, click to use |
| Quest tooltips | on | Pointing at a quest shows its details, with FFXIV's soft cream glow behind it |
| Clicks | on | Click focuses a quest (again to stop), Shift-click links it in the chat box when that's open and otherwise stops tracking it, Ctrl-click opens it in the quest log (not in fights, and not with the game's gamepad interface on, where A does it), right-click opens its menu (Escape, a click elsewhere or a fight closes it; the wheel moves through a long list); click Polestar's line to choose a guide |
| Controller cursor | on | HUD Select puts a cursor on the list (see Controller below) |
| HUD Select | a controller button (Back) | The button that starts the cursor, set in Gamepad Settings > Button Configuration |
| Name size, Step size | 50 to 200% (100%) | Each quest's name and icon, and each step and its arrow; the gaps follow |
| Width | 150 to 700 px (331) | Where long lines wrap |
| Zone names | off | XIV+: quests grouped under their zone's name |
| Quest levels, Quest tags, Party members | off | XIV+: "[12] " before a name, "(Dungeon)" after it, and "(+2)" for party members on it |
| Name color | XIV, Difficulty (XIV) | XIV+: the game's difficulty color, its glow a darker shade of it |
| Step color | XIV, Done green, By count (XIV) | XIV+: done steps green at full strength, or counts from red through yellow to green |
| Background | off | XIV+: FFXIV's soft highlight art, darkened, behind the list |
| HUD Layout | Move, anchor, position, Element Size, Transparency | Starts anchored top right, 24 px in and 300 down, mirroring the party list. Anchored at a bottom point, it grows upward |

A quest becoming ready to turn in can play a sound: Sound Settings >
Moments > Quest ready to turn in (None by default, since the game already sounds its
"completed" line).

### Dungeons

Inside a duty, FFXIV's Duty List opens with a block above the quests. XIV
Forever draws the same block inside a dungeon or raid, measured on 1080p
footage of The Aetherfont, top to bottom:
- **"Duty Information"**, in the names' cream, with FFXIV's red ! icon from
  `ToDoList` in the icon column.
- **The dungeon's name**, the game's own ("The Deadmines"), name-sized and
  cream, 27 px under it.
- **Elapsed time** (XIV+, off by default): a clock in FFXIV's timer blue
  with its teal dungeon and clock icons. FFXIV counts down a duty's time
  limit; WoW's dungeons have none, so this counts up from when you entered:
  from Polestar's start of the run, or XIV Forever's own without one. A
  reload or a corpse run keeps the time; the game's reset message or an hour
  away starts it again.
- **The bosses**, at the steps' size and pitch, as the Bosses settings say (below). Each
  line reads like "Defeat Gilnid: 0/1", then a dark bar 36 by 4 px that ends
  where text ends, and the arrow chip.
- **A faint cream line** about 12 px under the last line, running from 17 px
  left of the widest line to the right edge. The quests follow, the first
  name's capitals 18 px under the line.

Bosses in dungeons and Bosses in raids each pick between FFXIV's two
forms, with a default to match: dungeons list every boss, as FFXIV's
dungeons list their objectives, and raids count them, as FFXIV's alliance
raids do. Polestar's dungeon page says which kind a duty is. Nothing in
FFXIV's block animates: every change lands in a single frame.
- **Progress** (raids' default): "Duty Progress: 2/6", its bar filling from
  the left by the share defeated, then the next boss to defeat. Defeated
  bosses leave the list; with every boss down, only the full count stays,
  checked. FFXIV's alliance raid Jeuno: The First Walk shows its eight
  objectives this way.
- **Every boss** (dungeons' default): every boss in order, as FFXIV's
  dungeons list their objectives. A boss falling dims to 60%, its chip turns
  to the check and its bar fills pale white, and the first "???" turns into
  the next boss in place. Bosses you haven't reached read "???", with the chip and no bar. A
  boss killed out of order shows checked where it stands. At most eight
  lines show (Blackrock Depths has 21 bosses): the ??? rows go first, then
  the earliest bosses down.
- **By count**: Every boss where there are six bosses or fewer, Progress
  where there are more, as FFXIV splits its dungeons (about six objectives)
  from its longer duties.
- **Last defeated** (XIV+): the boss you last defeated stays checked off
  until the next one falls, then rises and fades over 0.35 s while the lines
  below move up.

The bosses come from Polestar's dungeon pages: `Polestar.Dungeons.Run.Key`
says which dungeon you're in, `Bosses` lists its bosses (rare, optional and
event bosses stay out), and Polestar's run state says which died this run,
so a reload or a corpse run keeps them checked. Polestar's
`DUNGEON_RUN_CHANGED` and the game's `ENCOUNTER_END` redraw the list. The
quests Polestar's dungeon tracker shows for the run (`Run.Model`) come first
in the list, tracked or not, and count as this zone's for This zone and This
zone first. Without Polestar, or in a dungeon it doesn't know, only Duty
Information and the dungeon's name show. Like the guide entries, these
functions aren't in Polestar's versioned API. Polestar's own floating
dungeon tracker steps aside while the block shows and comes back when it
goes. Duty information off leaves dungeons as they were; In dungeons > Hide
hides the block too.

### Controller

FFXIV reaches its Duty List with the HUD Select button (Back, or the
touchpad on a PlayStation pad): the pointing hand alone marks the focused
entry, with no glow, its fingertip a few pixels left of the first letter,
and it slides to the next entry in about 70 ms. It stops on each quest's
name and on each of its steps; Confirm on a name opens the quest in the
Journal, and on a step opens the map. XIV Forever does the same, with the
game's quest log and world map, and the D-pad also steps from a quest's
name onto its key item, which Confirm uses. HUD Select plays the Switch sound each press; B leaving the list
plays Leave:

| Button | On the Duty List |
| --- | --- |
| Back (HUD Select) | Put the cursor on the list; again to move on to the map or the game's windows when one is open, or to leave |
| D-pad ↑ ↓ | Move through Polestar's line, each quest's name and each of its steps, as FFXIV's cursor stops |
| D-pad ← → | Step from a quest's name onto its key item, and back |
| ✕ [A] | On a quest's name or a step, open the quest in the quest log, with the map at its zone; on the key item, use it; on Polestar's line, choose a guide. In a fight the quest log opens on its list |
| □ [X] | The quest's menu, with what the game's quest log offers: focus, set a waypoint (or remove the one you set), open in the quest log, stop tracking or track, listen again or stop listening (with XIV's headphones from the Orchestrion), share with your party (greyed out when you can't), link in chat, abandon (out of fights, asked in XIV Forever's Yes/No box, which names any quest items you'd lose); on Polestar's line: choose a guide, plan this zone, skip this step, postpone the focused quest, open Polestar |
| ○ [B] | Close the menu (one level at a time), or leave the list |

Menus are FFXIV's context menus, measured from its game files
(`ContextMenu.uld`) and footage: rows 22 apart in Axis 14, 17 units before
the text and 39 after it, so the menu is as wide as its longest entry, in
warm white (grey when an entry can't be used), in FFXIV's grey rounded
frame with its drop shadow, with FFXIV's dark band fading to the right
under the selected row, its ▷ on entries that open another menu, and the
hand at the menu's left edge. They're drawn at the Duty List's size and
open with the Accept sound (Confirm), as FFXIV's do. `tools/context_menu_art.py`
builds the frame and arrow from FFXIV's `WindowH_Bg` and `ListA` art
(`python3 tools/context_menu_art.py XIVForever_Media`). It all runs in the game's secure button handlers,
the way D-pad targeting does, so key items work in fights. In a fight the
list keeps its order, so the cursor stays on the same quests, the quest log
entry is left out of menus, and choosing a guide waits for the fight to
end. Edit Hotbar keeps Back while you hold a trigger, and the settings
menu, pop-ups and the cross hotbar's edit mode all take Back over the
cursor while they're open. The game's own windows and pop-ups, such as
"Resurrect now?", take Back too while the game's window cursor is on them:
Back is then the game's Focus UI, which moves the controller back to the
world, and HUD Select comes back when it does or when they close. Out of
fights only; in a fight HUD Select keeps Back.

HUD Select cycles like FFXIV's, one stop a press: the text box, while a
Spoken line shows in it outside a conversation; the Duty List; the paper
map; then the game's open windows, which it hands to the game's window cursor
(L2 and R2 move between them as before), and from there Back leaves. Stops that
aren't up are skipped, and B leaves from any of them. While the game's
window cursor is on, Back is the game's Focus UI; with a game window open
but the world in control, HUD Select reaches the window after the text box
and the Duty List. The window stop is set out of fights, and in a fight the
text box and the map are skipped. On the text box the pointing hand sits at its speaker
button:

| Button | On the text box |
| --- | --- |
| □ [X] | Pause the voice, or resume it |
| △ [Y] | Play the line again from its start |
| ○ [B] | Stop the line and close the box |
| Back (HUD Select) | On to the Duty List, the map or the game's windows |

**Choosing a guide** (Confirm on Polestar's line, or a click on it) lists:
the zone guide for where you are (Polestar Zone Guide, if loaded),
Polestar's suggested guides for your level and place, and All guides,
which opens Polestar's categories (Leveling first) and then each
category's guides for your side, lowest level first, and Dungeons. The
guide you're on is marked, and the cursor starts on it. Picking one
switches Polestar to it. With no guide, Polestar's line reads "Choose a
guide".

**Dungeons** follows Polestar's own Dungeons page, which builds a
dungeon's guides on demand rather than keeping them with the others: first
the dungeons for your level (from the level Polestar's route starts each
one at to its top, leaving out the other side's city dungeons), then All
dungeons and Raids, lowest level first. Each dungeon offers:
- **Hand in the quests**, while any of its quests is in your log (greyed
  until one is finished);
- **Pick up the quests**: Polestar's guide to the quests you can take
  before the run, ending at the entrance ("Nothing to pick up" when there
  are none);
- **Guide me to the entrance**: Polestar's arrow to the way in;
- **Open in Polestar**: the dungeon's page in Polestar.

The guides open in a new Polestar tab, and the dungeon whose guide you're
on is marked.

These use Polestar's own functions behind its guide window
(`Polestar.Guides.List`, `Suggestions`, `Get`, `GuideMatches`, `Levels`,
`Polestar.Engine.SetGuide`, `GetGuide`, `Skip`, `Polestar.UI.Category`,
and `Polestar.Dungeons`' `List`, `EnemyCapital`, `PickupPlan`,
`HandinPlan`, `PickUp`, `HandIn`, `GuideTo` and `Open`),
which aren't in its versioned API; if a Polestar update changes them, the
guide entries drop out and the rest keeps working.

### Polestar

With the Polestar addon loaded, the Duty List works with its arrow through
Polestar's public navigation API (`Polestar.Nav.API`, version 1, minor 1),
and with Polestar Quest Focus through the game's own quest focus:

- **Focusing a quest** (a click on it, or Focus in its menu) sets the
  game's focused quest, which Polestar Quest Focus follows: the quest
  becomes Polestar's current step and the arrow points to it. As in FFXIV,
  no quest keeps a highlight in the list.
- **Polestar's next step** (on): Polestar's current destination at the top
  of the list with the main story's arrow icon, like FFXIV's Main Scenario
  Guide.
- **Travel time** (on): how long Polestar's route planner says the trip
  takes, under that line, asked again every 10 seconds or when the target
  moves.

The Duty List follows the arrow (`Follow`, without taking over its pin or
arrow), so it redraws as soon as Polestar's target changes.

### Quest progress

Duty List > Quest progress (on by default) shows each objective's progress
in blue above the middle of the screen, as FFXIV does ("Slay ground
squirrels. 1/6"), in place of the game's yellow line. It takes the game's
quest progress messages (kills, items, things found, players slain, an
objective or the quest complete) off the game's error frame and plays
their sound itself. Measured on FFXIV footage captured at 1440p and shown at
1080p (its UI at 0.75 of 1080p size, from the Duty List step and the
nameplates in the same frames):

- **Size:** FFXIV draws Axis Regular at 18 px (13.4 in the clip). Its UI
  keeps that pixel size at any resolution, and so does WoW's yellow line
  (Friz Quadrata 16 in the game's UI units, which are pixels at the default
  UI scale). The line is sized like the game's own: Axis 14.5 in the game's
  UI units, which matches Friz 16 in capital height and line width, so it
  follows the game's UI scale like every other element. Element Size 125%
  is XIV's 18.
- **Text:** fill (165, 241, 252),
  with a pale (173, 199, 255) edge one unit out at 35%. The text and its
  edge copies sit on whole screen pixels, so they stay sharp at any size.
- **Band:** each line sits on a soft deep blue (17, 86, 128) band
  (`XIVForever_Media/Textures/ProgressBand.tga`, baked by
  `tools/progress_art.py` from `progress.BAND`). Its middle is 0.39 em above
  the baseline, solid for 0.17 em either side and fading over 0.59 em, and
  it reaches 0.1 em past the text before fading out over 0.52 em. It follows
  Text outline like the other glows.
- **Place:** centred, the baseline 82 px above the screen's middle (the
  band's middle 89 px up). The clip is a scaled capture, so this assumes
  FFXIV places the line by screen height rather than by fixed pixels.
- **Timing:** the band appears at once; the text waits 0.25 s, then fades in
  evenly over 0.2 s. The line holds 3.4 s, then text and band fade out
  together over 0.1 s (about 3.9 s in all in the clip, five lines measured).
- **Stacking:** a new line goes under the ones showing, 1.79 em apart. When
  the top line starts fading out, the lines under it move up over 0.1 s. A
  line that arrives under another can move up while its text is still
  waiting, so its text fades in at the top.

DaylightUI's progress lines are switched off through its plugin API.

| Setting | Choices (default) | What it does |
| --- | --- | --- |
| Time shown | 1 to 10 s (3.4) | How long each line stays before it fades |
| Color | XIV or any Appearance color (XIV) | A picked color sits on a darker band of itself, softened by Color softness |
| Sound | on | The game's sound for each line |
| Lines | All, Objectives (All) | Objectives leaves out "... completed." |
| New lines | Stack, Replace (Stack) | Stack puts new lines under the ones showing, three at most; XIV+ Replace takes their place |
| HUD Layout | Move, anchor, position, Element Size (100%) | The box is the first line's band, its middle 89 px above the screen's middle; 100% matches the game's yellow line, 125% is XIV's size |

Checked offline (`tests/dutylist_test.lua`) and against the clip offline. Seen in game once (2026-12-16) before these measurements, and again before the pixel snapping and the band-first timing.

## D-pad targeting

On by default, as in FFXIV: the D-pad targets with no trigger held, in place
of the game's own D-pad actions (such as food and drink). Control Settings >
Target > Enable D-pad targeting. turns it off. Every button below can be moved under
Gamepad Settings > Button Configuration, which swaps buttons the way FFXIV's Button
Configuration does. While a feature is off, its rows there are dimmed, and
the panel names the setting that turns it on.

| Button (default) | Targeting mode | Healer mode |
| --- | --- | --- |
| D-pad up / down | Cycle up / down through the party list | Move to the frame above / below |
| D-pad left / right | Cycle through the target filter | Move to the frame left / right |
| L1 + left / right | Cycle through the rest of the raid | The same |
| A (while circled) | Make the circled member your target | The same |
| B (while circled) | Drop the circle | The same |
| Right stick flick left / right | Nothing | Cycle through the target filter |

**Target filter.** What D-pad left and right go through depends on your
weapon, as in FFXIV: All while it's sheathed, Enemies while it's drawn. A
fight always counts as drawn. Control Settings > Target > Target Filter
Settings picks a filter for each (All, Friends, Enemies, Party, Players, or
No change). The Target Filter actions (L1 + Y, B, X or A in the XIV preset)
pick one by hand, which lasts until you next draw or sheathe.

- **All** goes through the enemies, then the friends, then starts over,
  nearest first. FFXIV scans the screen from left to right instead. WoW
  hides where nameplates are from addons, so that isn't possible here.
- The game's own cycles do the stepping, `/targetenemy` and `/targetfriend`,
  and they start over whenever you change sides. So All stays on one side
  until it runs out. Out of a fight XIV Forever notes who it has been to and
  turns when the next one repeats; in a fight a secure snippet counts the
  nameplates on that side. A friend without a nameplate can't be counted, so
  the last friend can come up twice before it turns.
- The current filter shows over the HP gauge (see
  [HP and MP bar](#hp-and-mp-bar)).

**Weapon.** Your weapon is drawn as a fight starts and put away 5 s after
one, or 5 s after you draw it yourself (Control Settings > Character
Settings: Auto-sheathe weapon when not in battle., Auto-sheathe Delay 1 to
30 s, Draw weapon when a fight starts.). FFXIV auto-sheathes by default too;
a patch 7.4 clip shows about 4.5 s. Casting, channeling and fishing hold it
off. Drawing waits 0.3 s, since the game draws by itself when you attack.
Hunters draw their ranged weapon. Druids in a form keep theirs away: the game
ignores the toggle there. `Weapon.lua` reads `GetSheathState()` ten times a
second and toggles with `ToggleSheath()`, which addons may call in a fight.
Checked in the test client on a druid; hunters only offline
(`tests/weapon_test.lua`).

**Party list.** As in FFXIV, the first press lands on you, and the list
wraps, so the last members are a press or two up. When a member already
shows a mark, the D-pad moves on from them instead: the friend you face
(Friendly soft target puts the soft glow on their frame) out of fights, or
a member you targeted another way. In a fight XIV Forever can't follow the
friend you face, so the press lands on you as before. Its order is the order of
your party frames on screen (top to bottom, or left to right), so it follows
DaylightUI's, Blizzard's or another addon's sorting. Pets come after the
members, the way FFXIV lists your chocobo last (Include pets.); a pet the
party list shows always counts, and no pet does while the party list skips
pets (Skip pets when selecting.). In a raid the
party list is your own group, and L1 + left or right cycles through the
other groups, like FFXIV's alliance list (Cycle through the raid with L1
and left or right.). In FFXIV that button is Auto-Run; here its Button
Configuration row is named Cycle through Alliance List, for what it does.
L1 is taken only while you're in a raid, where it does nothing by itself, so
the game's L1 targeting bar stays available everywhere else.

**Target circle or target select.** Picking a party member puts FFXIV's
target circle on them: the party list shows its soft glow, your helpful
actions from the cross hotbar go to them, and your target doesn't change.
Harmful actions still go to your enemy, and macros decide for themselves. A
makes the circled member your real target, B drops the circle. Unlike FFXIV,
this holds with nothing targeted too: the game's interact button (X) only
attacks the enemy in front of you while you have no friendly target, so the
D-pad never gives you one unless you ask. FFXIV's "Switch target circle to
target select." makes the D-pad always change your target. Keep the target
circle after an action. (on by default) keeps it up for every heal, as
Controller Forever's Healer D-pad does; with it off, the circle goes after
one helpful action. Circles need the cross hotbar; with it off the D-pad
always changes your target.

**Healer mode.** D-pad mode picks Targeting (FFXIV's layout), Healer, or Per
spec (Healer on a healing specialization, the default). In Healer mode each
direction moves to the party or raid frame that way, wrapping at the edges,
and the first press lands where you last were. Enemies move to quick flicks
of the right stick: the flick counts when the stick comes back within about
0.4 s, so holding it to turn the camera doesn't change targets.

**In combat.** The stepping, the circle and the heal routing run in secure
snippets on the `XIVForeverPartyNav` header, so they work in fights. Out of
combat XIV Forever writes the party list, the raid list and each frame's
position onto the header; in a fight the snippets read those and check who
still exists, so a member who leaves is skipped and one who joins an empty
slot can still be picked. A roster change in a fight rebuilds the lists when
it ends. Not possible: the target circle in the world (WoW has no way to
draw it on a friendly player), and the enmity list on L1 + up or down (WoW
gives addons no enmity list).

## Banners

FFXIV marks big moments with gold text across the screen. XIV Forever draws
them for WoW's:

| Moment | What shows | Choices |
| --- | --- | --- |
| Quest accepted | FFXIV's Quest Accepted | On, Off |
| Quest turned in | FFXIV's Quest Complete | On, Off |
| Level up | FFXIV's Level Up! | XIV Forever, Default, Hidden |
| New zone | FFXIV's location title: the continent in spaced capitals over a gold rule, the zone's name in carved gold under it | XIV Forever, Default, Hidden |
| New area | A smaller gold title for a named place inside the zone | XIV Forever, Default, Hidden |
| Duty commenced | FFXIV's Duty Commenced, 1.5 s after you load into a dungeon or raid | FFXIV, Off |
| Duty complete | FFXIV's Duty Complete, when the instance's last boss dies (the last one the game's dungeon journal lists) or the dungeon finder hands out its reward | FFXIV, Off |
| Duty failed | FFXIV's Duty Failed, when your group wipes on a boss in a dungeon or raid | FFXIV, Off |

"Default" leaves the game alone, and "Hidden" hides the game's version
and shows nothing. `/xiv banner quest`, `complete`, `level`, `zone`, `area`,
`duty`, `cleared` or `failed` plays one.

Duty Commenced shows once a run: dying and running back in doesn't show it
again, and neither does coming back within 15 minutes. FFXIV shows Duty
Failed only when a whole duty fails, which WoW has no match for, so here it
marks a boss wipe, the moment the Boss fight failed sound already marks.

- **The art is FFXIV's.** Quest Accepted, Quest Complete, the three Duty
  banners and Level Up! are the game's own gold images (its `ScreenImage`
  banners 1 to 5, and the Level Up! from icon 120109). German, French and
  Simplified Chinese clients show FFXIV's own images in those languages. For
  the languages FFXIV has none in, XIV Forever draws them to match (see
  Banner letters).
- **Zone names in FFXIV's lettering.** FFXIV's zone titles are images too,
  one per zone, so XIV Forever draws WoW's names from letters made ahead of
  time out of Jupiter, the font FFXIV's are set in (see Title letters
  below): capitals for first letters and Jupiter's small capitals for the
  rest, the λ-shaped A with FFXIV's gold diamond inside it, the hooked N,
  FFXIV's spacing, its chiseled gold and its dark halo. A name with a letter
  that wasn't made is drawn as text in Jupiter or,
  without it, Cinzel, with the gold in layered bands. Russian, Chinese and
  Korean have gold letters of their own (see Title letters).
  Any LibSharedMedia font works under Zone title > Font.
- **Timing.** A banner lands in 0.16 s from 112% with a flash, holds 3 s
  and fades in 0.25 s, measured from FFXIV footage. Banners that arrive
  together play in turn: duty commenced, duty complete or failed, quest
  turned in, level up, then quest accepted. At most 4 wait. The zone title fades in over 0.5 s, holds 3 s and fades
  over 1 s.
- **Which quests count.** Accepting any quest in your log except hidden ones
  and bonus objectives. Turning in a quest that was in your log, or one
  handed in at a quest giver's reward window, so the game's hidden tracking
  quests never show a banner.
- **New areas.** A named place inside the zone (a town, a camp) shows a
  smaller title for 2 seconds. While the zone's title is up, a new area
  doesn't interrupt it. A reload shows nothing until you move somewhere new.
- **Settings** (Banners tab): each moment; the quest and level banners'
  height, size, time shown and an optional quest name or level under them
  (FFXIV shows only the banner); the zone title's height, size, time shown,
  the continent line, the area under the name, the PvP line (Contested
  Territory and so on, in its color; off by default), gold or tinted by PvP
  status, and the font. The side panel shows the banner or title as you
  change them. Height, size and time shown also play it on screen, so hold
  Back on one of those rows to adjust it while you watch.

**The game's own.** XIV Forever hides the game's zone and subzone text when
they show (a hook on their OnShow, nothing replaced, so other addons can
still move or restyle them) and keeps the game's level-up banner invisible
and click-through while it shows, as DaylightUI does. Other toasts that
follow it, such as new spells, still show.

**With DaylightUI.** DaylightUI's QoL module has its own zone title and
level-up banner. XIV Forever
asks DaylightUI to switch them off through its plugin API while the matching
moment here isn't Default. That's never saved to your DaylightUI profile:
DaylightUI's options say XIV Forever holds the setting, logging out gives it
back, and turning it back on in DaylightUI wins until you change a banner
setting here. Until then XIV Forever steps aside wherever DaylightUI shows
its own, and the setting's description says so.

**With Horizon Suite.** Its Presence module draws zone, quest and level-up
banners of its own and offers no way to switch them off from outside, so XIV
Forever steps aside for each one Presence has on. Turn them off in Horizon
Suite > Presence to see these.

**Other addons.** ElvUI's and Leatrix Plus's Hide Zone Text, BigWigs and
DBM's boss-pull silencing, and movers for the zone text all keep working: XIV
Forever replaces no script and unregisters no event. The banners are
`XIVForeverBanner` and `XIVForeverZoneTitle`, in the HIGH strata, and fade
with the UI (Alt+Z, Immersion).

### Title letters

`XIVForever_Media/Textures/TitleLarge*.tga` and `TitleSmall*.tga` hold 147
letters, digits and marks, each drawn once from Jupiter Pro by
`tools/title_font.py`, and `XIVForever/TitleGlyphs.lua` holds where each
sits and how wide it is. WoW lays them out as pictures, so they look the
same at any size: the large set for titles, the small one for the
continent line and quest names.

The script was fitted pixel for pixel to FFXIV's own "Middle La Noscea",
each of our letters laid over FFXIV's to the quarter pixel, and checked
against "New Gridania" and "The Upper Decks". It matches the width to within
half a percent (Jupiter's spacing tightened by 0.03 em), puts the diamond at
FFXIV's size and height in each A, and draws a hard chisel bevel: the faces
toward the upper left bright and flat, the others dark orange-brown, with a
sharp ridge between them. The gold comes from the colors of FFXIV's own
letter pixels, and the dark brown halo follows FFXIV's measured falloff.
To draw them again (after changing a number in the script, or for
other letters), from the repository root, with Pillow, NumPy, SciPy and
fontTools installed:

```
python3 tools/title_font.py "XIVForever_Media/Fonts/Jupiter Pro Regular.otf" XIVForever_Media/Textures XIVForever/TitleGlyphs.lua
```

It fetches FFXIV's diamond from XIVAPI. The pictures take about 13 MB of
video memory.

**Russian.** Jupiter has no Cyrillic, so `Textures/Title*_ruRU.tga` hold 149
letters, digits and marks drawn from Forum (Denis Masharov, SIL Open Font
License), a carved Roman face like Jupiter that does. The same script gives
them the same bevel and halo, at Jupiter's capital and small-capital height
and stroke weight. `XIVForever/TitleCyrillic.lua` holds their places and
kerning, and only a Russian client loads either. To draw them again:

```
python3 tools/title_cyrillic.py Forum-Regular.ttf XIVForever_Media/Textures XIVForever/TitleCyrillic.lua
```

**Chinese and Korean.** `XIVForever_Media/Textures/Titles` holds the same
gold letters for Traditional Chinese, Simplified Chinese and Korean clients,
made from Noto Sans Medium by `tools/title_script.py`.
`XIVForever/TitleScripts.lua` lists each language's letters in the order
they sit on the sheets. Every letter has a cell of the same size, so its
place in the list is all the addon needs to find it.

- Size, height and spacing were measured from the Chinese client's title for
  the Central Shroud and its region line: letters 1.25 times a capital's
  height, set a little lower. Noto's letters are wider than FFXIV's, so they
  sit slightly further apart to keep from touching. Korean uses the same
  size; no Korean FFXIV title was at hand to measure.
- The large set covers every zone, area, dungeon and map name in the game.
  The small set adds the letters of the Classic quest names and the
  commonest ones in item and spell names. A name with a letter only the
  small set holds draws from that set, and one with a letter neither holds
  is drawn as text.
- Digits and Latin letters in a name come from the Jupiter sheets.
- The sheets are compressed (DXT5): 20 MB for each Chinese set and 12 MB for
  Korean. Only the sheets a title needs load.

To draw them again, from the repository root (about a minute; it downloads
the names from wago.tools and Questie):

```
python3 tools/title_script.py XIVForever_Media/Fonts XIVForever_Media/Textures XIVForever/TitleScripts.lua
```

Not checked in game yet: where WoW puts Jupiter's baseline, which only
matters for names drawn as text. If their light band sits too high or low,
`banner.FACES` in `Banner.lua` holds the numbers.

### Banner letters

`XIVForever_Media/Textures/Banners_<language>.blp` holds the five quest and
duty banners and Level Up! for every language but English, 2 MB each.
Only your language's sheet loads. German, French and Simplified Chinese are
FFXIV's own images, scaled to fit. Spanish, Portuguese, Russian, Korean and
Traditional Chinese are drawn by `tools/banner_art.py`:

- The gold and the glow are learned from FFXIV's own banners: for each pixel
  the script looks at the shape of the letter around it, and picks the color
  FFXIV gives a pixel in the same position.
- Spanish and Portuguese are set in Jupiter, with FFXIV's spacing, height
  and stroke weight, measured on the English, German and French banners.
  Setting FFXIV's German and French lines this way comes within about 1% of
  their width.
- Russian uses Forum, like the zone titles, at the same height and weight.
- Korean and Traditional Chinese use Noto Sans, sized like FFXIV's
  Simplified Chinese banners. FFXIV's own Korean and Traditional Chinese
  banners weren't at hand.
- The soft oval behind the letters follows FFXIV's measured falloff.

To draw them again, from the repository root, with Pillow, NumPy, SciPy,
scikit-learn, fontTools and skia-pathops installed. The first folder keeps
FFXIV's images, which it downloads from XIVAPI, and the second needs
`Forum-Regular.ttf`, `Jupiter Pro Regular.otf` and the Noto Sans fonts. Name
languages at the end to draw only those:

```
python3 tools/banner_art.py banner-cache fonts XIVForever/Banner.lua XIVForever_Media/Textures
```

### Countdown

When someone in your group starts a countdown (`/countdown`, a raid leader's
pull timer, or a boss mod that uses the game's), XIV Forever shows FFXIV's
in place of the game's numbers:

- "Battle commencing in 20 seconds!" on a dark bar under the middle of the
  screen at 20, 15, 10 and 5 seconds, the first with who started it.
- FFXIV's own gold 5, 4, 3, 2 and 1 (`ui/uld/ScreenInfo_CountDown_hr1.tex`),
  each appearing at 176% and settling to full size over 0.4 s, as FFXIV's
  do, then its START! (`ui/icon/121000/en/121841_hr1.tex`) popping in from
  150% over 0.3 s and fading after 2 s.

The game's countdown numbers go invisible only while a countdown runs; its
chat line and sound stay, and other game timers (a battleground's start)
are left alone. Inside instances the game can hide the countdown's seconds
from addons, and then the game's own countdown shows instead. Settings
(Banners > Countdown): XIV Forever, Default or Hidden; height; size; and the
notices. `/xiv countdown` plays a sample. DaylightUI's pull timer is
switched off like its zone title.

## Damage numbers

UI Settings > Combat > Damage numbers > FFXIV (on by default) draws XIV Forever's own
FFXIV flying text:

- over what you hit, at the top of its nameplate: your ability's name and
  FFXIV's damage-type icon (its blue sword for a physical hit, its purple
  wand for a magical one, from `ui/icon/060000/060011` and `060012`, baked by
  `python3 tools/flytext_types.py XIVForever_Media/Textures/FlyTextTypes.tga`),
  then the number in Jupiter's old-style figures (`Jupiter Pro
  Figures.otf`, below) with FFXIV's orange glow, rising about 70 px a second
  and fading out after 2 seconds; a new hit pushes older ones up;
- crits 30% larger, with FFXIV's italic `!`;
- damage you take in red and heals in green, drifting down at your
  character, and misses, dodges, parries and the like as FFXIV's words
  (Miss, Dodge, Invulnerable) in Jupiter's small capitals;
- auto-attacks show just the icon and number, as in FFXIV, and hits on you
  get the icon too; UI Settings > Combat > Icon can show the paired
  ability's own icon instead, or none.

How it gets around Forever's closed combat log, as NameplateSCT Reforged and
PlateSCT do on Forever: each hit on a nameplate arrives as `UNIT_COMBAT`
with its kind (hit, crit, miss, heal) and school readable but its amount
secret. An addon can't read a secret amount, but it can hand it to a text,
so the number shows as it is. What Forever doesn't say is who made the hit
or with which spell. So:

- the name comes from your own cast, paired with the next hit on your
  target within 1.2 seconds (a quarter second for physical hits, so swings
  stay unnamed); a damage-over-time cast can lend its name to the next spell
  hit;
- hits can't be merged or sized by amount, and a fully absorbed hit shows
  nothing;
- it needs enemy nameplates on (Forever's default is off); without them the
  game's own numbers show over what you hit, in Jupiter;
- other players' hits on an enemy you can see show too, your party's
  included. In groups > Default hands enemies to the game's own numbers
  (only yours, in Jupiter) while you're grouped; text about you stays
  FFXIV's.

The game's numbers over enemies are off while XIV Forever's draw, and so is
the game's own combat text over you (`enableFloatingCombatText`) while XIV
Forever's text about you shows; your own values come back when you switch
away (the switch waits out a fight).
Styled keeps the game's numbers instead, in Jupiter, rising straight up
(`floatingCombatTextCombatDamageDirectionalScale_v2` 0) with text about you
drifting down (`floatingCombatTextFloatMode_v2` 2); the font changes after
you log out and back in. XIV Forever and Styled change these game settings
only as temporary values for the session, so the game's saved ones never
change; copies of yours that an earlier version saved are written back once
and dropped. `/xiv damage` shows a sample on screen.

The rest of the page changes XIV Forever's numbers, each defaulting to the
original look, and the side panel previews them as you change them: a named
hit, a crit, a miss, and with text about you on, a hit on you and a heal.

| Setting | Choices (default) | What it does |
| --- | --- | --- |
| In groups | Default, XIV Forever (XIV Forever) | Default hands enemies to the game's numbers in Jupiter while you're grouped |
| Hide XP over kills | on | The game's purple XP number over a kill goes; the Obtained pop-ups show your experience. Takes effect from the next login (see below) |
| Ability names | on | Your ability's name before the number |
| Icon | Damage type, Ability icon, None (Damage type) | The icon before a hit's number |
| Text about you | on | Damage you take, heals you receive and attacks you avoid |
| Size | 50 to 200% in 5% steps (100%) | The size of everything. FFXIV's Flying Text Size has three sizes, named on the slider: Standard at 100%, Large at 115% and Maximum at 135%, measured from the official UI guide's three screenshots |
| Critical hit size | 100 to 200% (130%) | A crit against other hits |
| Critical hit mark | on | The `!` after a crit |
| Damage dealt glow, Damage taken glow, Healing glow | XIV or a color (XIV) | The glow around each kind of number; colors are softened by Color softness and brightness |
| Horizontal, Vertical (HUD Layout > Text about you) | the screen's width and height (40, 476) | Where text about you starts, from the screen's center and bottom; they show a sample on screen |

Every setting but the first is off unless Damage numbers is XIV Forever.

The Obtained pop-ups already show the experience you earn, and no game
setting removes WoW Forever's purple "XP: 15" over a kill (every world-text
setting was tried; `WorldTextScale_v2` 0 only shrinks it). It is drawn in
the game's number font, `DAMAGE_TEXT_FONT`, so Hide XP over kills sets that
font to `Blank.ttf`, a font whose every glyph is empty. The game reads the
font once, as you log in, so:
- the change takes effect the next time you log in (log out to character
  select and back; a `/reload` isn't enough);
- the font is set only when Damage numbers and In groups are XIV Forever and
  enemy nameplates are on, since every number the game floats over enemies
  goes blank with it;
- for the rest of that session, switching Damage numbers or In groups away
  from XIV Forever waits until you log out, and turning enemy nameplates off
  leaves no numbers over enemies until then.

While a change to Hide XP over kills, Damage numbers or In groups waits for
that logout, its row says "Log out to apply" in gold once applied, and the
side panel opens with the reason in gold. Applying such a change, or saying
Yes to keeping it as you leave the window, asks "Log out now?" in the
window's own box, with No chosen. Yes is the main menu's Log Out: the game
lets an addon log out only through a secure button, so while Yes is chosen
A and Enter press that button, and it lies over Yes for the mouse.

`Blank.ttf` comes from `tools/blank_font.py`, which writes the font from
scratch (Latin, Greek, Cyrillic and punctuation mapped to empty glyphs). To
make it again from the repository root:

```
python3 tools/blank_font.py XIVForever_Media/Fonts/Blank.ttf
```

With DaylightUI, its damage-number font and spread follow this, and its
combat text over you is off while FFXIV's text about you shows, all through
its plugin API.

`Jupiter Pro Figures.otf` is a copy of Jupiter Pro made by
`tools/figures_font.py` with its old-style figures as the default digits and
lowercase mapped to its small capitals, since WoW can't turn on font
features. To make it again from the repository root:

```
python3 tools/figures_font.py "XIVForever_Media/Fonts/Jupiter Pro Regular.otf" "XIVForever_Media/Fonts/Jupiter Pro Figures.otf"
```

Not checked in game yet: the glow, the `!` spacing, where text about you
lands next to your character, and the cast-to-hit timing.

## Target bar

UI Settings > Target > Target bar > FFXIV (on by default) puts FFXIV's target bar across
the top of the screen in place of the game's target frame:

- **Level and name** over a 434 by 7 HP bar, in FFXIV's colors: red for an
  enemy in a fight, yellow for one that isn't, blue for players and their
  pets, green for friendly NPCs. The bar is a 1-pixel outline with only its
  corner pixels cut, a dark track and a pale fill, with a soft dark shadow,
  as in FFXIV's own `TargetInfo` pieces. While you're in a fight, an enemy's
  HP percentage takes the level's place ("Display target's remaining HP
  percentage.", on by default, as in FFXIV and MojiTheMonk's FFXIV_UI). A
  raid marker on the target sits before its name, where FFXIV puts its enemy
  letter. A hit leaves a white trail on the bar that holds for 0.25 s and
  shrinks over 0.23 s, as FFXIV's does, in FFXIV's own glow piece from
  `TargetInfo`: a solid core over the lost part and a haze reaching 15.5
  above it, 10.5 below and 2 past its right end. Its left end fades in over
  2, at half then three-quarter strength, with the fill's pink kept under
  the fade, as FFXIV's does. Like FFXIV's, the glow adds
  light, so the bar's pink outline under it turns white too. The focus bar's
  trail is the same.
- **The cast bar**, 190 by 7, 2 in from the HP bar's right end and 17 above its
  top (read off a clip that shows it at 1 px to a unit), with the spell's
  name right-aligned over it in the player cast bar's cream with its gold
  glow. It has a thin gold outline with a soft glow, a dark track and a white
  fill driven by the game's own cast timer. When you can interrupt the cast,
  the outline and glow turn red and rings pulse out of it: every 0.8 seconds
  a cream ring with an orange glow starts tight on the outline, washing the
  whole bar orange, then grows 18 px a second sideways and 8 up and down
  while it fades over 1.15 seconds, so two overlap. The white fill stays
  above it. Its timing, shape and colors were measured from a 1440p clip of
  Void Fire II, and casts you can't interrupt don't pulse, as in FFXIV. FFXIV's
  ring sits 4 pixels further out on the right than on the left and 1 pixel
  higher than low; ours is centered and grows in whole pixels, the same on
  opposite sides. The
  bar's own colors come from FFXIV's `PartyList_GaugeCast` art, and the focus
  bar and nameplates use the same bar. Forever hides whether a cast can be
  interrupted, so the colors and the rings are switched by the game from that
  hidden value.
- **The target's target** after FFXIV's two arrows: its name and a 146 by 6
  bar, refreshed five times a second because the game sends no events for it.
- **The mouse.** Left-click the target bar, the focus bar or either one's
  target to target that unit, right-click for its menu (raid markers, Set
  Focus, inspect, trade, invite), and point at one for its tooltip, which
  also makes it your mouseover. The click areas are secure buttons the game
  shows and hides, so they work in fights. The menu opens to the right of
  the bar, past the target's target, and so does the one the controller's
  target button opens. It hangs down from a bar in the top half of the
  screen and grows up from one in the bottom half, so a long menu doesn't
  meet the screen's edge. The game's own target and focus frames stay at no
  opacity and shrink to a speck, so the game can still open their menus but
  nothing invisible catches the mouse at their old place.
- **Buffs and debuffs** below the bar through the game's secure aura
  container, so they work while Forever hides aura details. Each is FFXIV's
  status shape (buffs pointed at the top, debuffs at the bottom, sharing a
  23 by 31 slot at 1080p with debuffs 3 pixels lower), a thin black outline
  and soft shadow, and the sheen every FFXIV status icon has painted in: a
  bright bevel along the top edge, a light top third fading out above the
  middle, and a faint light line along the sides and bottom. The sheen was
  measured from FFXIV's plain black status icons (211004 and its siblings),
  which show it over nothing, and checked against the average of 317 of
  FFXIV's status icons. UI Settings > Status > Gloss sets its strength
  on every status icon (100% is the measured one, up to 200%, which stacks a
  second layer). It's a texture of its own, `StatusGloss.tga`. Only the WoW
  icon's own frame is cropped: every icon has a 4-texel bevel (a dark line,
  two grey and a dark line) inside its 64, measured in game, so 6.25% goes
  from each edge, down from the usual 8%. The tall shape crops the sides
  further, never stretching the art. The time left sits under each one in
  mint with a dark green edge, at 10 px so that "28m" (25 px wide in game)
  fits between neighbours, and stack counts at the top right. The timers use
  AxisTimerProportional, a cut of AXIS Medium with AXIS's own proportional
  figures (a "1" 404 units wide instead of 691). Timer digits > Fixed width
  switches to AxisTimer, which keeps every digit one width: FFXIV's AXIS
  centres "1" in its digit width, while the AXIS font files set it left,
  which at this size opened a 4-pixel gap in "13", so AxisTimer moves the
  "1" to the centre. Both copy AXIS
  Regular's line metrics so they sit where the old timers did, and
  `tools/timer_font.py` builds both (`python3 tools/timer_font.py
  XIVForever_Media/Fonts/AxisMedium.ttf
  XIVForever_Media/Fonts/AxisRegular.ttf XIVForever_Media/Fonts`). 28 pixels
  apart, debuffs straight after buffs at the same gap, 30 of each at most,
  wrapping at the bar's width. FFXIV's statuses sit 25 pixels apart, but its
  timers are mostly seconds, and WoW's buffs run for minutes. Debuffs with a
  dispel type carry FFXIV's cleanse bar (see [Cleanse bar](#cleanse-bar)).
  "Display only detrimental effects you inflict on target." (off by default)
  keeps only your own debuffs.
- **Whole pixels**: each holder (your status bar, the target bar, the party
  list) works out how many screen pixels one of its units covers at its
  Element Size and your UI scale, then rounds the slot size, the gaps, the
  icon box, the cleanse bar and its own position to whole pixels. At 1080p
  and 100% a slot is 23 by 31. Every icon comes out the same size and
  none falls between pixels. It refits when the size or UI scale changes,
  after a fight if the change comes during one, since the game locks its
  aura buttons then.

Focus target bar (on by default) is FFXIV's FOCUS TARGET in Miedinger with
the cast bar's cream and gold glow, your focus's level and name, and a 191 by
8 HP bar. Your focus's casts show above the label on a bar as long as the HP
bar, with the same red outline and pulsing ring when you can interrupt them.
FFXIV's focus bar does this too, and its place, size and spell name were
measured from a 1080p clip. Its target (XIV+, since FFXIV doesn't show it)
comes after the two arrows, in one of three places: under the bar and ending
where it ends (the default, which stays on a Steam Deck's screen and clear of
the minimap), under it and a step to the right, or after its right end with
the target bar's own spacing. Each bar has its own Horizontal, Vertical, Element
Size and Transparency under HUD Layout, as in FFXIV, and shows a sample while
you have no target or focus.

UI Settings > Target holds the rest, each defaulting to the original look
except the XIV+ DoT damage left.
The side panel previews both bars as you change them (shrunk when the target
bar is wider than the panel); so does Appearance.

| Setting | Choices (default) | What it does |
| --- | --- | --- |
| Colors | XIV, XIV+ (XIV) | XIV+ gives players, and the target's target, their class color, softened by Color softness and brightness |
| Display target's remaining HP percentage. | on | The percentage takes the level's place in fights |
| Display the target's raid marker. | on | The marker before the name |
| Display the target's casts. | on | The cast bar over the right end |
| Display the target's target. | on | The arrows, name and small bar after the right end |
| Display damage left on your DoTs. | on | XIV+: darkens the part of the target's and focus's HP bar your DoTs will still take ([DoT damage left](#dot-damage-left)) |
| Status effects | All, Debuffs only, None (All) | Which statuses show under the bar; None stops reading them |
| Display only detrimental effects you inflict on target. | off | Only your debuffs |
| Status size | 50 to 200% (100%) | The statuses against the bar; they refit to whole pixels at their own size |
| Bar length | 50 to 200% (100%) | The HP bar's length; the cast bar and target's target keep to its end, statuses wrap at it |
| Bar thickness | 4 to 16 px (7) | The HP bar's thickness; statuses move down with it |
| Display the FOCUS TARGET label. | on | The focus bar's label |
| Display the focus target's casts. | on | The cast bar above the focus bar |
| Display the focus target's target. | on | XIV+: the arrows, name and small bar |
| Focus target's target position | Below; Below, indented; Right (Below) | Where they sit against the focus bar. On the right they may meet the minimap until you move the focus bar left |
| Bar length (focus) | 50 to 200% (100%) | The focus bar's length, with its cast bar and its target's bar |

Names, the percentage and the spell name are AXIS Regular at 13.7 px, "Lv" is
Maven Pro Bold and the level's digits Miedinger, all with eight copies behind
for the edge, as on the player cast bar. The sizes, gaps and colors were
measured from 4K FFXIV footage (Aitiascope, UI at 80%), a 1080p fight
against Garuda, the FFXIV wiki's interrupt image and the official HUD guide's
screenshot. Masque_FFXIV's masks were the prior art for the status shapes;
these are cut from FFXIV's own icons instead. `tools/target_art.py` builds
`TargetBar.tga`, the two status masks, `CastFill.tga` (only older versions of
the addon use it) and `CastRing.tga`
(`python3 tools/target_art.py XIVForever_Media`).

Outlines, tracks and glow steps on these bars are whole screen pixels, worked
out from the pixels in a unit at your resolution, UI scale and Element Size, so
an outline is as thick on all four sides at any scale. The party list's bars and
the plain combo bar are drawn by the same code. The bars drawn from FFXIV's art
fit whole pixels too: the HP, MP and TP bars, the player cast bar and its icon,
the EXP bar's rails and end caps, the nameplates' HP gauge and its glow, and the
Limit Break combo bar. So do the Move outline, the color swatches' borders and
the rule over a zone's name. `Layout.snap`, `Layout.line`, `Layout.align` and
`Layout.fitStrip` do the rounding. FFXIV's windows aren't rounded: their frames
are shaded art drawn without snapping, so no side comes out thicker.

The game's target and focus frames are moved under an invisible parent while
the bars are on, never hidden, so the controller's target menu keeps working;
they come back with Default. With DaylightUI, XIV Forever stands in for
its target, target of target, focus, focus target and target cast bar frames through its
plugin API.

Not checked in game yet: where the text sits over the bars (the baselines are
estimated from the fonts), Edit Mode, and the focus's cast bar and target. Not
drawn: FFXIV's enemy letters and the ⟳››› mark under an engaged enemy's bar
(its meaning is unknown), the statuses FFXIV shows under the focus bar, and
FFXIV's purple for enemies another party has claimed. Buffs come before
debuffs; FFXIV's order is unconfirmed.

## Status effects

UI Settings > Status > Your status effects > XIV Forever (on by
default) shows your own statuses the way FFXIV's Status Info does. It sits in
the top right corner, 350 pixels from the right edge and 70 down at 1080p,
under the server info bar and left of the minimap's sun, near where the game
and DaylightUI put their buffs. FFXIV's guide doesn't say where Status Info
sits by default, and FFXIV's own layout keeps the top right for the minimap.

- **Buffs, then weapon enchants**, run leftward in lines of up to 30: 40
  buffs, the main hand, off hand and ranged enchants at most.
- **Debuffs start their own row** below the buffs, up to 16. FFXIV keeps
  enfeeblements apart from enhancements too. With no buffs, debuffs take the
  top row.
- **The game's secure aura container** supplies them, like the target bar's,
  so they keep working while Forever hides aura details in fights.
- **The target bar's look**: the same status shapes, mint timers, stack
  counts, 28-pixel spacing, running-out pulse and cleanse bar. The timers
  use the party list's smaller size, so "28m" stays within the icon's width.
  The debuff row sits a little lower to leave room for the cleanse bar.
- **Right-click cancels** a buff or an enchant, as on the game's own frame.
  The game's own button code handles the click. Hovering shows the game's
  tooltip below and to the left.
- **Horizontal, Vertical, Element Size and Transparency** (HUD Layout) move and size it.
  Horizontal is the distance from the right edge to the bar's right end.
  Each change shows samples for 5 seconds in place of your own (seven buffs,
  one with a stack count and one running out, and three debuffs, one
  cleansable), and the menu's side panel shows the same samples.
- **Split into 3 groups.** UI Settings > Status > Layout picks Single element
  (the default) or Split into 3 groups, FFXIV's own choice for Status Info.
  Split, enhancements stay on the status bar, enfeeblements get the
  Enfeeblements bar, and other effects (food, elixirs, flasks, world buffs and
  weapon enchants, from the XIV+ consumable, world and weapon groups) get the
  Other effects bar. HUD Layout > Character moves, sizes and fades each one,
  as FFXIV does; Icons per row, spacing, Fill from, Order and Edges stay
  shared. By default the Enfeeblements bar sits 50 px and the Other effects
  bar 100 px below the status bar. Samples and the side panel show each
  group on its own rows.
- **Icons per row** (1 to 40, 30 by default) sets the bar's width;
  Icon spacing (5) and Row spacing (7) are in 1080p pixels and snap to whole
  screen pixels. Fill from Right (the default) starts statuses at the bar's
  right end; Left starts them at its left end, with the bar left where it is.
  Order is Gained (the game's own: yours first, then oldest first), Time left
  (the default: shortest first, untimed last) or Name; with XIV+ edges each
  buff group keeps it.

UI Settings > Status > Status icons applies to every status icon, on this bar, the
target bar and the party list:

| Setting | Range (default) | What it does |
| --- | --- | --- |
| Icon zoom | 0 to 50% (0%) | Zooms the art; 0% trims only WoW's own frame |
| Gloss | 0 to 200% (100%) | The measured sheen; past 100% a second layer adds on |
| Stack count size | 50 to 200% (100%) | The count's size |
| Stack count position | Top right, Center, Bottom right (Top right) | Where the count sits on the art; Center overlaps a timer on the icon |
| Stack count edge | XIV, Shadow, Outline, Thick outline (Shadow) | XIV is the thin shadow and follows Text outline; the others are the count's own and win over it |
| Display time left | on | Off unbinds the timers from the game's aura buttons |
| Time left position | Below, On the icon (Below) | On the icon centres the timer on the art |
| Time left size | 50 to 200% (100%) | Scales the timers; Text size scales them too |
| Timer digits | Fixed width, Proportional (Proportional) | AxisTimer or AxisTimerProportional |
| Running-out warning | on | Orange, pulsing timers for the last 5 seconds |

The game's buff and debuff frames are moved under an invisible parent while
the bar is on, and their buttons stop taking the mouse, so nothing invisible
can be hovered or right-clicked. The controller's buff cursor (the game's
radial menu, which Start opens in fights) still works: while it's on the
game's buffs, they show, and they go out of sight again when it leaves.
Default puts them back; in a fight that waits for the fight to end. With
DaylightUI's Buffs & Debuffs on, XIV Forever stands in for its buff and debuff
bars through its plugin API, and DaylightUI keeps the game's frames hidden.

### Edges: XIV and XIV+

UI Settings > Status > Edges picks how each status on your bar is outlined.
XIV keeps the dark outline of the original shapes. XIV+, the default, colors
the outline the way DaylightUI colors its buff borders:

- **Buffs by where they came from**: the caster's class color for class
  buffs (Mark of the Wild in druid orange, Power Word: Fortitude in priest
  white), a teal edge on weapon enchants, green on consumables (food, Well
  Fed, elixirs, flasks), gold on world buffs, and grey for anything else.
  Within the bar, class buffs come first in class order, then consumables,
  world buffs, the rest and the enchants.
- **Debuffs by dispel type**, in the game's own dispel colors, including a
  color for debuffs with none. The cleanse bar stays.

UI Settings > General > Color softness (0 to 80%, 15% by default) mixes
every XIV+ color toward its own grey, and Color brightness (40 to 100%, 95%
by default) dims it, the way DaylightUI softens its colors, with the same
ranges and defaults. Weapon edge, Consumable edge, World buff edge and Other
edge pick those four colors from the palette. Live
debuff edges get their colors from a color curve keyed by dispel type
(`customDispelColorCurve`), which the game evaluates itself, so it works
while dispel types are hidden in fights; the curve's points come from the
game's dispel colors, softened. Changing either setting repaints the edges
after the fight if you're in one.

It follows DaylightUI's approach, one aura group per category filtered by
spell ID, so the game sorts and colors everything itself, in fights too.
The lists are our own, built from the game's data rather than by hand:
`tools/buff_categories.py` reads the test server's extracted data tables
(`tools/wdc5.py` decodes them) and writes `BuffCategories.lua`. A class's
buffs are the aura spells in its spell family plus the auras they trigger;
consumables are the use spells of consumable items and the potion family,
plus what they trigger; world buffs are matched by name. Rebuild it with
`python3 tools/buff_categories.py <server>/data/dbc/enUS
XIVForever/BuffCategories.lua`. Not checked in game yet.

### Cleanse bar

FFXIV marks a status ailment that Esuna can cure with a short white bar,
glowing pale blue, above its icon. XIV Forever draws the same bar over every
debuff with a dispel type (magic, curse, disease or poison) on your status
bar, the target bar and the party list. The game's aura container decides
when it shows, so it works in fights too. It means some class can remove the
debuff, not that you can. `tools/target_art.py` draws it
(`XIVForever_Media/Textures/StatusCleanse.tga`), measured from the guide's party list
image.

Checked in game: the bar, the shapes, the timers' widths, the game's frames
going out of sight, and the bar next to the target bar's statuses on
yourself, all at the old spot above the target bar. Not checked in game yet:
the top right spot, the debuff row, the cleanse bar, right-click cancelling
and the controller's buff cursor. Not drawn: FFXIV's split into Enhancements, Enfeeblements
and Other.

## Nameplates

Nameplate Settings > General > XIV Forever (on by default) draws FFXIV's names on
the nameplates the game shows, in place of the game's health bars. Each
piece is matched against FFXIV at 1080p: its own glyphs, gauge and icons
come from the game files, and its default colors
from FFXIV's Display Name Settings palette.

Plates up / down (XIV+, Nameplate Settings > General, -60 to 40 px, default
0) moves every plate from the centre of the game's plate, in screen pixels
whatever the Element Size. DaylightUI's plates sat 20 px lower by default.

Your own character has no nameplate in this game, and addons can't read
where the camera points, so Nameplate Settings > Players > You > Your name
offers two stand-ins (Off by default):

- **XIV Forever** draws your own plate with the nameplates' code (XIV
  Forever's own frame, not a game plate), set up like any other group: Name,
  HP gauge (your real HP, shields and heals), Class icon, Guild and Color, in
  the party members' colors by default. Its lowest edge sits where the game
  draws your name (the game's own name is kept off), and it hides in first
  person, on a flight path or in a vehicle. XIV+ rows: Height scales how far
  over your head it floats (100%, the game's spot, by default); HP gauge
  place puts the gauge under the name (default) or over it, both clear of the
  class icon and the tails of letters such as g and y; HP gauge up nudges it.

  The camera orbits a point on your character, so the spot is a projection
  measured on the test realm from your speech bubble, which the game anchors
  where it draws names: `GAP + size × RISE × (cos θ + AHEAD × sin θ) /
  ((zoom + NEAR) × 1.5 × tan(cameraFov / 2))`, as a share of the screen's
  height above its centre. `size` comes from a table by race and sex (morph
  models of each), cat form and mounts (the camera aims higher on a mount, so
  the name sits nearer the centre). Addons can't read the camera tilt θ, so
  it assumes the middle of the measured range (48° in the model's terms);
  looking down steeply puts the plate up to about 4% of the screen too high
  at close zoom, looking level as much too low. A camera mode that sets its
  own tilt can hand it over with `xiv.OwnPlate.aim(radians)` (`aim(nil)`
  hands back). A wall or floor that pushes the camera in, and jumps, aren't
  visible to addons. The game's ActionCam settings (over the shoulder,
  dynamic pitch) do nothing in this client, even with Keep Character
  Centered off, so the plate doesn't follow them.
- **Game's name** turns on the game's own name over your head (`UnitNameOwn`,
  as a temporary value). The game draws it, so its color, size and shadow
  stay the game's and it won't match the plates.

The game's world name font, `UNIT_NAME_FONT`, takes the nameplates'
lettering (Text font, or FFXIV's name font for XIV). The game reads it only
as you enter the world from character select, like `DAMAGE_TEXT_FONT`, so a
font change shows at the next login, not after /reload. Names the game draws
over anyone without a plate take the same font. Nameplates set to Default
gives the game its own font back.

- **Enemies**: FFXIV's rank icon hanging left of the text (blue for neutral
  mobs, the red triangle for hostile ones; rank from the mob's
  classification: normal 1, rare 2, elite 3, rare elite 4, boss 6), then
  "Lv" and the level in FFXIV's own glyphs, then the name. Pale yellow
  before a fight, pink once it's fighting you or your group, pale pink when
  someone else has tagged it, grey once defeated.
- **Enemy-list letters**: each enemy that joins your fight gets the next
  boxed letter, A to Z, right after its name, kept until the fight ends.
- **HP gauge**: FFXIV's nameplate gauge (a 120 by 6 fill in a dark frame)
  2 pixels under the text, centred under the text. By default party
  members, other players, NPCs and enemies show it once their HP drops
  below 100%, and hostile players always; FFXIV's defaults show it only on
  enemies, hostile players and party members, once hurt. It works in
  fights, where the game hides health from addons.
- **Cast bars** (on by default) on enemies and hostile players, targeted or
  not, as FFXIV has shown on bosses and powerful foes since patch 7.3. It is
  the target bar's cast bar, 190 by 7, centred 22 pixels under the HP
  gauge, with the spell's name over its right end and CASTING under its
  middle, laid over an official 7.3 screenshot. A cast you can interrupt has
  the red outline and pulsing ring, one you can't is gold. Combo points or a
  quest icon placed below the gauge push the bar down only when they would
  touch the spell's name, and a plate that comes into view mid-cast picks the
  cast up partway. Unlike FFXIV's, every enemy that casts gets one, so you can
  interrupt enemies you aren't targeting. They need the game's enemy
  nameplates turned on, and the enemy on screen.
- **Players**: the party list's class icon hanging left of the name, and the
  guild in «» after it. Party members are FFXIV's pale cyan, raid members
  outside your party green, friends orange, other players light blue.
- **Hostile players** (ones you can attack) are red, apart from the mobs'
  yellow and pink, with "Lv" and their level, their class icon left of the
  level and their guild. They get an enemy-list letter once they target you
  or your group.
- **Other faction**: players of the other faction you can't attack, such
  as those not flagged for PvP, have their own group. They are light blue
  like other players until you pick them a color.
- **NPCs**: the name in FFXIV's pale green, with their title (Innkeeper,
  Flight Master) on a line under it between FFXIV's chevron-and-diamond
  brackets, as FFXIV shows "‹◆Levemete◆›". The brackets are built from
  FFXIV's own font glyphs at the proportions measured on a 1080p clip. The
  title sits 1.67 capital heights under the name, at the name's size and
  color, as in that clip; an NPC's HP gauge goes under the title. Title size
  and Title color change it: a smaller title moves up to keep the same gap
  under the name.
  Titles come from QuestieDB, or from the second line of the NPC's tooltip
  for NPCs it doesn't know (level lines are told apart by the game's own
  "Level %d" wording, so this works in every language). FFXIV shows no
  icon for what an NPC sells or does, and neither does XIV Forever; those
  symbols are kept for the map and minimap.
- **Neutral townsfolk**, such as Booty Bay's merchants and quest givers, can
  be attacked, but they get an NPC's plate (title, quest marker, no level
  or gauge) until they fight you or your group, and an NPC's again once
  the fight is over. Townsfolk are neutral NPCs with a service or quest in
  QuestieDB, or with a title in their tooltip without it; neutral beasts
  stay enemies.
- **Quest markers** over NPCs, in FFXIV's art (see below).
- **Quest targets**: an enemy your quests still need gets the quest's empty
  frame over its name, as FFXIV draws over its quest monsters.
- **Raid markers** float above the name, where FFXIV puts its target signs,
  and above the quest frame when there is one. They show even when the name
  is hidden.
- **The target arrow** rests its tip on the name's capitals.
- **The text is centred** over the unit, icons left out, though Forever
  hides most enemy names from addons. Only the glyphs, letter and guild are
  measured, and they're measured again when a font finishes loading late.
- **Element Size** scales them. They stay the same size at every UI scale.

Nameplate Settings > Players and Enemies & NPCs set each group apart, as
FFXIV's own nameplate settings do: party members, raid members, friends,
other players, the other faction, hostile players, NPCs and enemies. Each
group picks:

| Setting | Choices | Default |
| --- | --- | --- |
| Name | Always, In combat, Out of combat, When targeted, Never | Always |
| HP gauge | Always, In a fight (enemies), When hurt, Never | Always for hostile players; In a fight for enemies; When hurt for party members, other players and NPCs; Never for raid members, friends and the other faction |
| Class icon (players) | On, Off | On |
| Guild (players) | On, Off | On |
| Color | XIV or any of the 24 Appearance colors | XIV |
| Title (NPCs) | On, Off | On |
| Title size (NPCs) | 50 to 150% | 100% (the name's size) |
| Title color (NPCs) | XIV or any of the 24 Appearance colors | XIV (the name's color) |
| Quest markers (NPCs) | On, Off | On |
| Quest targets (enemies) | On, Off | On |
| Quest progress (enemies, XIV+) | On, Off | Off |
| Cast bar (enemies and hostile players) | On, Off | On |

Name hides the name with everything beside it: rank icon, level, letter, job
icon and guild. In combat and Out of combat follow your own fight. Enemies
have four colors: before a fight, in a fight, claimed and defeated. A
picked color is softened by Appearance > Color softness and Color
brightness; its text edge is a quarter of its brightness and the gauge's
frame 70%. With the name hidden, clicks land on the gauge only. With both
hidden, the plate takes no clicks and doesn't push other plates apart.

When hurt shows the gauge once HP drops below full. In a fight, the
enemies' default, also shows it at full HP while the enemy fights you or
your group (while its name is pink) and on your target while you have
combo points on it, so an opener such as Cheap Shot or Pounce brings the
gauge up before any damage lands. Versions before In a fight used When
hurt for enemies; an install that saved When hurt then moves to In a fight
once.

### Quest markers

FFXIV marks quests over NPCs with an icon whose frame shows the kind of
quest and whose symbol shows the state. XIV Forever maps WoW's quests onto
three of FFXIV's frames: dungeon, raid, group and elite quests take the
main scenario's flame ring, class quests the feature quest's crest with a
plus, and every other quest the side quest's speech bubble. The symbols
are FFXIV's: ! for a quest to take, circling arrows for a repeatable one,
an arrow for the next step of a quest you're on, a green check for a quest
to turn in, and red with a key when you can't yet. The art is FFXIV's
EventIconType set from the game files (`python3 tools/npc_art.py
XIVForever_Media XIVForever/NpcArt.lua`). The icons are drawn three to five
times smaller than the art, so `QuestMarks.blp` carries smaller copies of
itself, slightly sharpened, for the game to pick from; WoW makes none for a
TGA, and the edges come out jagged.

- **Size and place**, measured on 1080p clips of FFXIV: the icon's canvas
  is 7.9 times the name's capital height, centred on the plate, its foot
  0.42 capitals above the baseline of the plate's last line. On an NPC with
  a title that line is the title, so the icon's tail crosses the name, as
  it does in FFXIV. The target arrow draws over it.
- **One icon per NPC**, the most important first: a quest to turn in, the
  next step, a quest to take, a repeatable one, a quest you're on that ends
  here but isn't done (red check), and a quest a few levels above you (red
  !). Within a state, the flame ring outranks the plus, which outranks the
  bubble.
- **Quest icon place** (Nameplate Settings > Players and Enemies & NPCs):
  above the name (XIV's place), left or right of the name, left or right of
  the HP gauge, or below it. The icon stays above the name when the name or
  the HP gauge is hidden. XIV+: Quest icon across and Quest icon up nudge it.
- **Which quests an NPC offers or takes in** comes from the QuestieDB addon
  (`GetLibQuestieDB`, contract 6, or the older `LibQuestieDB`, contract 5):
  each NPC's quest starters and enders, each
  quest's level, race and class masks, prerequisites, exclusive and chain
  quests and breadcrumbs, checked against your log and the game's
  completion flags. Quests that need a profession, reputation, spell or
  specialization, or that are more than 7 levels above you, or that are
  grey to you, aren't marked, so a marker never promises a quest the game
  won't give. The game's own ! and ? still float over the NPC; WoW gives
  addons no way to hide them or to ask which NPC has which.
- **Without QuestieDB**, only the next step shows: the game says whether an
  NPC is part of a quest you're on, and its tooltip names the quest. Class
  quests then show as side quests.
- **Quest targets** on enemies read the enemy's tooltip for your own
  unfinished objectives, as the game lists them under the quest's title,
  skipping party members' lines. The frame takes that quest's kind. The XIV+
  Quest progress adds your count ("4/10") beside it.
- Markers refresh 0.2 seconds after quest log changes, level-ups and quest
  data loading. With an empty quest log, enemies' tooltips aren't read.

Nameplate Settings > General > HP gauge has three XIV+ extras, on by
default: Incoming heals, a pale green stretch past the fill, and Shields,
a gold stretch past the fill, both in the party list's colors; and Damage
over time left on enemies (see [DoT damage left](#dot-damage-left)). Each is
clipped to the gauge, and none shows while the gauge is hidden at full HP.

The game's own plate is moved under an invisible parent. Its soft-target
icon (the controller's interact icon) and its widgets stay on the plate.
Clicks land on XIV Forever's name and gauge: the game lets an addon set
where a plate takes clicks on the frame it gets its unit, even in a fight,
and XIV Forever does it then and again whenever the hidden plate resets its
own. The game limits clicks to the plate's own box, so the ends of a long
name can fall outside it. Plates the game draws for widgets only stay the
game's. Inside dungeons and raids the game keeps friendly plates to itself:
addons can't see them, let alone draw over them. Players > Party members > In
dungeons and raids picks what the game shows there over your party and raid:
Hidden (the default; their pets' plates go too, and the party list shows
everyone), Names only (the game's plates with just the name, in the Text
font, through the game's own name-only setting), Plain names (no plates;
the game writes each player's name over their head through its own
`UnitNameFriendlyPlayerName`, in the world name font Your name sets, so a
font change waits for the next login), or Game's plates. These are
temporary game settings, set as you enter and dropped as you leave; a change
in a fight waits for it to end.

Not drawn yet: the party member flag (FFXIV
shows it only with class icons off), and FFXIV's distance scaling. Debuffs
stay off plates, as in FFXIV; your target's are on the target bar.
Your own plate stays the game's. Default gives every plate back, waiting for
the fight to end if you're in one. DaylightUI's nameplates are a separate
addon that can't be switched off from outside, so while DaylightUI
Nameplates is loaded, XIV Forever steps aside and the setting says to turn
it off in the AddOns list.

Checked offline (`tests/nameplates_test.lua`). In game (`nameplates.*`):
the name, level, icon, letter, gauge and arrow on a raised Young
Nightsaber, a bot's party plate, the per-group rules and colors, heals and
shields reading a real plate, and Default. Hostile and other-faction players
are checked offline only, and so are cast bars. Titles, quest markers,
quest targets and neutral townsfolk are checked offline against stand-ins
for QuestieDB, the quest log and tooltips; in game only their previews
have run so far.

## DoT damage left

An XIV+ extra, on by default, in two places: Nameplate Settings >
General > HP gauge > Damage over time left (enemy plates), and UI
Settings > Target > Display damage left on your DoTs. (the target and focus
bars). The part of the HP fill that your damage over time will still take
turns darker, measured back from the fill's moving end. When the dark part
covers the whole fill, your DoTs alone will kill it.

Forever hides mob auras and hit amounts from addons, so XIV Forever
estimates the damage left:

- **Spell data**: `tools/dot_spells.py` reads the test server's data tables
  and writes `DotSpells.lua`. Each DoT rank players can learn (199 of them)
  gets its tick interval and count, damage per tick, spell power share,
  combo-point growth, direct hit, stacks and whether it flies. Channels and
  ground areas are left out. Nothing is read from tooltips, so it works in
  every language. To rebuild it: `cd tools && python3 dot_spells.py
  <server>/data/dbc/enUS ../XIVForever/DotSpells.lua`.
- **Casts**: your own casts say which DoT you cast and at whom (the target,
  mouseover, focus or soft target). A tick is the data's damage plus its
  share of your spell power, and a finisher reads your combo points as it's
  sent. Curse of Agony ticks at half, then whole, then one and a half times
  its average, a third of its ticks each.
- **Ticks**: the game reports every hit on a mob with its school but not its
  amount, once for each unit (target, nameplate, soft target) showing it. A
  hit in the DoT's school within 0.45 s of its next tick counts as that
  tick, then within 0.3 s once a tick has set the beat. A projectile's first
  tick may come up to 1.5 s later, and a refreshed DoT may keep its old beat.
  Copies of one hit count once, and two DoTs of one school ticking together
  each take one.
- **Misses**: a miss, resist, immune, evade or reflect in the DoT's school
  right after the cast takes it back. The game reports a spell's miss as
  physical, in the same frame as the cast, so a physical one in that frame
  counts too; one a moment later is a swing's. A missed refresh puts the
  old DoT back. A bleed instead waits for its first tick, since a swing's
  dodge looks the same. Two ticks missed while the mob is in sight drop the
  DoT. Out of sight, ticks are taken as dealt.
- **Learning**: after each fight the game's damage meter reads plain. Each
  DoT's total there, over what XIV Forever expected, becomes a factor for
  later casts: talents, debuffs and partial resists, blended over up to 20
  ticks. A DoT that ticks past its expected end, or stops early in sight,
  teaches its real length. Where the game shows a tick's amount, that sets
  the size directly. What it learns is kept per character.
- Leaving combat clears every DoT. A mob dying, or its plate leaving with it
  dead, clears its own.

Checked offline (`tests/dots_test.lua`, and the shade in the nameplate and
target bar tests). In game: Moonfire on a Young
Nightsaber that only arcane damage can hurt. Its ticks landed 3.0 s apart
from the cast, each was matched once through three units, the damage left
went 12, 8, 4, 0 on the plate and the target bar, the length matched the
data, and the meter taught a factor after the fight. On a level 10
Nightsaber, a missed Moonfire refresh put the running one back. The test character is
a level 2 druid, so other classes' DoTs, combo points, refreshes,
projectiles and stacking are checked offline only.

## Cast bar

UI Settings > Combat > Cast bar > FFXIV (on by default) puts your casts on FFXIV's cast
bar: the spell's icon in FFXIV's frame, its name above, the bronze bar with
a pink fill that grows from the left (a channel drains from the right),
CASTING under it and the seconds left in hundredths, 02.27. At the end the
bar fills, holds a tenth of a second and fades. A cast that's cut off
freezes, dims to half, and INTERRUPTED slides in from the right and blinks
three times. The art is FFXIV's `Parameter_Gauge` and `IconA_Frame`, cut by
`tools/cast_art.py`, at the size FFXIV draws it at 1080 lines, and the
layout and pink were matched to FFXIV footage to within about a pixel. The
icon is clipped to the frame's rounded corners. The text is FFXIV's cream
with its golden-brown glow, fitted pixel for pixel to FFXIV screenshots.
CASTING, INTERRUPTED and the digits are drawn ahead of time with the glow
by `tools/cast_text.py`
(`python3 tools/cast_text.py XIVForever_Media/Fonts/ XIVForever_Media/Textures`),
one picture per language, and each digit has its own fixed place, so the
time never jitters. A label too long to fit beside the time is drawn
smaller. The
spell's name is ordinary text with eight copies behind it for the glow.
`/xiv cast` plays a sample (`/xiv cast interrupt` cuts it off).

The rest of the page and HUD Layout's cast bar rows change it, each
defaulting to the original look. The side panel previews a Fireball part
way through and, with INTERRUPTED on, one that was cut off; HUD Layout's
rows also play a sample cast on screen.

| Setting | Choices (default) | What it does |
| --- | --- | --- |
| Spell icon, Spell name, CASTING, Time left | on | Each part of the bar |
| INTERRUPTED | on | Off lets a cut-off cast just fade |
| Bar color | XIV, Class or a color (XIV) | The fill; Class and the colors tint a grey copy of FFXIV's fill (`CastBar.tga` below the pink one), softened by Color softness and brightness. Casts whose times the game hides fill with the flat color |
| Bar length | 100 to 250% (100%) | Stretches the bar's middle; the time left keeps to its right end and INTERRUPTED to its middle |
| Anchor, Horizontal, Vertical, Element Size, Transparency (HUD Layout) | (Bottom, 0, 290 px, 100%, 0) | Where it sits and how big and see-through it is; its bottom edge at 290 centers it at 300 |

The icon trims WoW's 4-texel border of 64 (4/64 a side), the same crop the
status icons, the loot pop-ups and the ability icons on damage numbers use
(`xiv.ICON_CROP`).

The game's own cast bar stays as it is underneath, only made invisible
while this one is on, and comes back the moment you pick Default (Edit
Mode still shows it so you can move it). DaylightUI's player cast bar is
switched off through its plugin API while this one is on.

Not checked in game yet: the text sizes, and casts whose times the game
hides (the bar then lets the game drive its fill, and the time falls back
to plain text without the full glow).

## Job gauge

FFXIV has no combo points. The nearest things are job gauges with five
stacks: Monk's Chakra and Ninja's Kazematoi. UI Settings > Combat > Job
gauge (on by default) shows your combo points as one of them. Rogues
always have it, and druids have it in cat form. It shows the points on
your current target, read with `GetComboPoints("player", "target")`, so it
follows target swaps at once.

- Monk: the tiger's-head frame with five sockets and the clasp in the
  middle. Orbs light from the top, clockwise.
- Ninja: five kunai over the purple swirl, from left to right, alternating
  high and low. The swirl is dark at 0 points and turns purple with the
  first.
- Simple mode (FFXIV's "Switch Job Gauge to Simple Mode"): a row of five
  pips 19 px apart. Monk's are gold chevrons lit yellow, and Ninja's are
  gold diamonds lit purple.
- Circles (XIV+): gold rings holding glass orbs, 21 px apart so the rings
  never overlap. FFXIV has no circle pips for these jobs. The ring, orb and
  glow are the Fury stacks' parts from Monk's Beast Chakra gauge. The orb
  is a grey copy of the purple Fury orb, so tinting it with Ninja's purple
  gives back the original.

Points move as they do in FFXIV, with timings measured frame by frame from
footage of FFXIV's gauges:
- Ninja: a new kunai slides in from up and right, fading in from 25% over
  0.09 s, and a lilac light sweeps clockwise round the swirl from its left
  end for about 0.45 s. A spent kunai slides down and left and fades in
  0.05 s while its dark kunai comes back by 0.22 s. Lit kunai pulse faintly
  together once a second.
- Monk: a new orb flashes white for 0.3 s with a streak through it, and the
  frame warms orange. At 5, a white five-lobed bloom covers the gauge for
  0.25 s, then all five orbs pulse together once a second. Spent orbs fade
  through orange to dark in 0.14 s behind a brief gold glint.
- Simple pips and the XIV+ rows: a new pip shrinks in from twice its size in
  0.1 s. A spent pip goes at once while its glow bursts outward behind the
  frame for 0.17 s. A full row pulses white every 1.17 s.

Points that show up because you changed target or form don't animate. Not
copied: the flash over the whole Ninja gauge as its first kunai lands, and
the ring that shows in a Monk socket just before its orb. Guesses: the point
the lilac sweep turns about was fitted to the footage. The orange of a spent
Monk orb is estimated. A full simple row pulsing comes from Black Mage's gauge;
there's no footage of Monk's or Ninja's simple gauge, and none of Ninja's at
5. The bloom is FFXIV's own bloom sprite drawn three times, as one copy is
half as bright as the footage. The art is FFXIV's own
`JobHudMNK0`, `JobHudMNK1`, `JobHudNIN1`, `JobHudSimple_StackA`/`StackB` and `LimitBreak` at hr1 size,
drawn at half a texel per pixel at 1080 lines, like the other HUD art.
`tools/jobgauge_art.py` fetches them from XIVAPI and bakes
`Textures/JobGauge.tga` (`python3 tools/jobgauge_art.py XIVForever_Media`).
FFXIV's layout files for these gauges aren't in the benchmark's game files.
The parts' places were fitted to the official job guide's gauge images to
within a texel instead.

Three XIV+ spots show the points somewhere else, each in its own section
under UI Settings > Combat: Target bar points, Nameplate points and TP
gauge points. They light along with the gauge, and each spot has its own
Look and Size, so they mix in any way: circles under the target bar and a
Limit Break bar on the nameplate, say. The target bar and nameplate spots
also have a Gap, the space between the HP gauge and the points. A Look of
Same as Pips (the default) draws the simple pips in the shape Pips picks;
any pip Look takes the color Style picks, and its Size of 100% is the
simple gauge's size. On the nameplate, the points fade and hide with the
HP gauge above them, whatever their Look. With the enemies' HP gauge on In
a fight, its default, that gauge shows whenever you have points on your
target. The Limit Break bar switch from v0.1.6 carries over as the Limit
Break bar Look on both spots.

The Limit Break bar Look (target bar and nameplate only) draws FFXIV's
Limit Break gauge, `LimitBreak_hr1`, split into five cells and as wide as
the HP gauge above it. FFXIV draws each Limit Break bar as a whole
frame side by side, and five of those don't fit under a 120 px nameplate,
so this is one frame: its slanted ends kept, its middle stretched, and five
cells in its window with dark seams between them. Size sets the bar's
height (100% is the Limit Break gauge's 20 px). The rest follows footage of
the Limit Break gauge:
- a gained point turns its cell from navy to the orange-yellow full art in one frame, with no flash;
- lit cells pulse together on one 1-second loop that starts with the first point: a pale yellow light added for 0.27 s rising, 0.13 s held, 0.4 s falling and 0.2 s resting, peaking at +64 on green and blue;
- spending points flashes the whole bar, frame included, white for 0.07 s, fading over 0.3 s, as using a Limit Break does.

The Plain bar Look (target bar and nameplate only) is the simplest: a bar
built like the HP gauge above it, split into five cells by 1 px seams.
Width sets how much of the gauge it spans (100%, the whole gauge, by
default): under the target bar it starts at the gauge's left end, and on
the nameplate Alignment picks the left end, the middle or the right end. Under the target bar it has the target HP gauge's two soft
shades, 1 px outline and track. On the nameplate it has the nameplate HP
gauge's glow art, its ends kept and its middle stretched, and the same
grey track. Size sets how thick it is (100% is the HP gauge's thickness)
and leaves the outline and seams at 1 px. Monk's takes FFXIV's own yellow
gauges: a passive enemy's on the target bar, an unengaged enemy's on the
nameplate. Ninja's fill is the Ninja pips' lilac and its deep purple is a
claimed enemy's nameplate glow; its outline, track and shade on the target
bar are our own. The seams take the deep color under both gauges, because
the outline color vanishes on lit cells. Lit cells pulse and spending
flashes the bar white, on the Limit Break bar's timings.

| Setting | Choices (default) | What it does |
| --- | --- | --- |
| Style | By class, Monk, Ninja (By class) | By class gives rogues Ninja and druids Monk. Also colors the pips: Monk yellow, Ninja purple |
| Display | Normal, Simple (Normal) | The full gauge or the row of pips |
| Pips | By style, Chevrons, Diamonds, Circles (By style) | The pips' shape in simple mode and wherever an XIV+ Look is Same as Pips. By style is chevrons for Monk and diamonds for Ninja; Circles is XIV+ |
| Sound at 5 points | By style, Silent, Gauge Chime, Gauge Full, Limit Break Charged, Limit Break Unlocked, Limit Break Activated (By style) | The sound as your points reach 5, not when a target already has 5. By style plays Gauge Chime for Monk and nothing for Ninja, as FFXIV does. Follows Sound Settings' Sounds switch |
| Sound per point | Silent and the same sounds (Silent) | XIV+: the sound for each point gained. At 5, Sound at 5 points plays instead unless it's Silent. Limit Break Charged is what FFXIV plays as each Limit Break bar fills |
| Anchor, Horizontal, Vertical, Element Size, Transparency (HUD Layout > Character) | (Center, 500, 200, 100%, 0) | Where it sits. The default is measured from the official UI guide's controller screenshot |

| Setting (section) | Choices (default) | What it does |
| --- | --- | --- |
| On the target bar, Look, Size, Gap, Width (Target bar points) | off; Same as Pips, Chevrons, Diamonds, Circles, Limit Break bar, Plain bar (Same as Pips); 25 to 150% (60%); 0 to 20 px (3 px); 20 to 100% (100%) | XIV+: points under the target bar's HP gauge. Pips and a narrowed Plain bar start at its left end; the Limit Break bar spans it. Width is for the Plain bar. The target's statuses move down to make room |
| On the nameplate, Look, Size, Gap, Width, Alignment (Nameplate points) | off; the same Looks (Same as Pips); 25 to 150% (50%); 0 to 20 px (3 px); 20 to 100% (100%); Left, Center, Right (Center) | XIV+: points under the HP gauge on your target's nameplate, scaled with the plate and fading and hiding with its HP gauge. Width is for the Plain bar. Alignment is for pips and the Plain bar: Left and Right line the first or last pip's drawn edge, or the bar's end, up with the gauge's end; Center centers the drawn pips, not their cells, or the bar. Needs XIV Forever's nameplates |
| By the TP gauge, Look, Size (TP gauge points) | Off, Under, Right (Off); Same as Pips, Chevrons, Diamonds, Circles (Same as Pips); 25 to 150% (60%) | XIV+: pips beside the TP gauge, the way a dancer's feathers sit beside the Esprit gauge. Under puts them after the TP label and moves the TP number to the gauge's right end. Right puts them past the gauge's right end. At 75% the Under pips grow taller than the label and touch the gauge's rim, so the default is 60% |

Changing a Job gauge setting shows the gauge for 3 seconds with three
points lit, even on a class or form without points. The side panel shows
the same sample. Other classes see all these settings greyed out with
"Only rogues and druids have combo points."

Checked offline (`tests/jobgauge_test.lua`) and in game on a druid in Cat
Form on a test realm: the Limit Break bar, Plain bar and pips on the
nameplate hiding with its HP gauge before a fight and showing once the
enemy fights you, mixed Looks, Gap, Width and Alignment. Ninja's dark swirl and dark kunai at 0 points match FFXIV footage: dark at
0, with the swirl turning purple at the first point and empty slots staying
dark. The animations follow FFXIV footage but haven't been seen in game yet.

The XIV+ pips' sizes and gaps were checked against an in-game shot. The
rows were drawn from the same atlas at the code's anchors and scales over
the shot's target bar, nameplate and HP/MP bar. The Plain bar was drawn in
an offline mock-up at 1080 and 1440 lines first.

## HP and MP bar

UI Settings > HP & EXP > HP and MP bar > XIV Forever (on by default) shows
FFXIV's Parameter Bar: your HP and MP as two bronze gauges, the same
`Parameter_Gauge` art as the cast bar, with HP or MP under each gauge's left
end and the number centred under it. The gauges are 160 px at 1080 lines and
sit side by side, 160 px apart; the numbers are Eurostile Extended at 21.2
and the labels Miedinger at 11.8. These were fitted by drawing the bar
offline from the same art and numbers over the official UI guide's
controller screenshot (a 1080p screen scaled to 1040 lines) until the gauge
rims matched to the pixel and the text to within one. A 720p FATE clip
gives the same spacing. By default the bar sits under the cross hotbar,
where FFXIV's controller layout puts it, with the EXP bar below.

The text is FFXIV's off-white (246, 242, 235), the cast bar's, with a creamy
tan glow (192, 169, 124). The glow is two rings of eight copies drawn
behind it: 0.4 px out at 41% and 1.4 px out at 20%. The ring radii follow
the cast bar's glow falloff, which was measured on lossless screenshots.
The color and strength were fitted the same offline way to the guide
screenshot and the FATE clip, with the model blurred to match each image.
The numbers can be hidden from addons, so they can't be cut from a baked
digit sheet like the cast bar's timer. The EXP bar's text uses the same
glow. In the FATE clip the EXP line looks yellow while the HP numbers stay
white, which looks like a game state such as level sync; the guide shows
it white, so it stays white here.
The fills are FFXIV's grey gradient tinted the way FFXIV tints it: the green
fitted to two FFXIV screenshots (multiply and add per channel), the pink the
cast bar's, and TP's orange fitted to a FATE clip and corrected by that
clip's own green. `tools/parameter_art.py` cuts and tints them
(`python3 tools/parameter_art.py XIVForever_Media/Textures/Parameter.tga`,
needs numpy and Pillow). A fill squeezes FFXIV's gradient into its length,
as FFXIV and the cast bar do; it follows an invisible status bar, so HP the
game hides from addons still drives it and the number.

Over the HP gauge's left end sits the target filter, FFXIV's gamepad
indicator: what D-pad left and right go through, in capitals, after an icon.
The icon is a sheathed or a drawn sword when your weapon picked the filter,
and the button you pressed when you did. It changes in one frame, without a
fade. Its size and place come from a 4K patch 7.4 clip and are measured from
the gauge's rim: letters 8.4 units high on a baseline 4.7 above the rim's
centre. Target filter turns it off; it needs D-pad targeting.

Hits and heals move the HP gauge the way FFXIV's do, measured from 60 fps
footage. The fill and the number change on the frame. On a hit the lost
part stays in FFXIV's orange-to-yellow for 0.25 s, then shrinks evenly into
the fill over 0.23 s; hits during the hold add to it, and a hit while it
shrinks joins the shrink. A heal shows FFXIV's cyan over the gain, and the
green grows into it over 0.25 s. MP and TP do the same, as FFXIV's MP gauge
does: spent mana, rage or energy holds in orange and drains, and each regen
tick shows cyan that the fill grows into. Each gauge follows only its own
power, so combo points or the other gauge's power never start a trail. The game hides HP from addons, so the
trail never reads the numbers: an invisible status bar keeps the last
value, the trail spans from the fill's end to it, and a clip hides the
span whenever it would run backwards. `tools/trail_art.py` cuts the orange
and cyan from `Parameter_Gauge`, and the target and party glow pieces from
`TargetInfo` and `PartyList_GaugeHP`, drawn at their own size, with the
core stretched over the bar. The glow's middle column stretches over the
span from 2 past its start, in a clip that starts there; the piece's 2-wide
left edge sits at the start in a clip that ends with the span, so a short
span never shows the whole edge. It reads where each piece goes from
`Trails.lua`, so the art and the code can't disagree
(`python3 tools/trail_art.py XIVForever_Media/Textures/Trails.tga`, needs
Pillow).

Mana users see HP and MP. Rage and energy show as TP, FFXIV's old resource
for physical jobs, so a warrior or rogue sees HP and TP. A druid in cat or
bear form sees a third gauge, TP beside MP, the way FFXIV adds a third
gauge for gatherers and crafters; the bar keeps the first two gauges where
they are and grows to the right.

While it's on, the default player frame is moved under a hidden parent
(after the fight, if you're in one) and DaylightUI's player frame stands
aside through its plugin API. Your pet's frame, which the game hangs off
the player frame, is lifted back out so it stays. Default puts them all
back.

| Setting | Choices (default) | What it does |
| --- | --- | --- |
| HP shown as | Value, Percent (Value) | The number under the HP gauge |
| Labels, Numbers | on | HP, MP and TP, and the numbers |
| Mana in forms | on | Off shows a shapeshifted druid only the form's power |
| TP out of forms | Keep | What a druid's TP gauge does outside cat and bear form: Keep (the last form's energy or rage, nothing moves), Fade (its space stays empty) or Fade and center (HP and MP slide over). Gauges fade and slide rather than jump |
| HP color | XIV, Class or a color (XIV) | Class and the colors tint the grey fill, softened by Color softness and brightness |
| MP and TP colors | XIV, Game (XIV) | Game uses the game's blue mana, red rage and yellow energy |
| Shields | on | XIV+: absorbs as a gold stretch past the HP fill, and a gold line along its top for any part past your max HP, as on the party list |
| Gold HP with a shield | off | XIV+: the HP number turns gold while a shield is up. A gold copy of the number sits in a clip whose width comes from an invisible 0-to-1 bar fed the shield, and the cream one in the clip's complement, since the game hides both numbers and won't add them |
| Incoming heals | on | XIV+: a pale green stretch past the shield |
| Spell cost | on | XIV+: while you cast, what the spell will spend is shaded dark over the end of the MP or TP fill, from the game's spell cost (a hidden cost still draws). Another cast landing meanwhile (Auto Shot) leaves it |
| Mana regen | on | XIV+: after a spell that costs mana, a soft light runs across the MP fill over the 5 seconds until Spirit regen comes back; another spell starts it over. The game animates it, and it never reads your mana, so it works in fights while mana is hidden |
| Gauge length | 100 to 200% (100%) | Stretches each gauge; the numbers stay centred |
| Gauge gap | 0 to 80 px (0) | XIV+: space between the gauges; the pair stays centred |
| Fade out of fights | Off, Out of fights, At full HP and MP (Off) | XIV+: Out of fights fades the bar over 0.3 seconds once you leave a fight. At full HP and MP fades it once your HP and mana are both full (full HP without mana) and brings it back when either drops. The game hides your HP even out of fights, so the HP half goes through its percent curve (a step from your Transparency to the faded value, redrawn each frame of the fade); mana is read as a number when the game shows it. When the game hides it, mana counts as full once it has stopped rising for 1.5 seconds, and a spell that costs mana keeps the bar through the five-second rule. Both come back at once when a fight starts |
| Faded transparency | 5 to 100 (70) | How see-through the faded bar is; it multiplies with Transparency |
| Anchor, Horizontal, Vertical, Element Size, Transparency (HUD Layout) | (Bottom, 0, 70 px, 100%, 0) | The bar's bottom edge from the screen's bottom middle; 70 centers the gauges at 80 |

The side panel previews all three gauges with sample numbers, and with
shields, heals, a spell cost and the regen light partway across when they're
on. Spell cost and Mana regen follow DaylightUI's player frame, which has
both; neither is in FFXIV.

Not in yet: damage over time left on your own HP. The DoT estimate works
from your own casts; for DoTs on you it would have to read your debuffs'
tick amounts, which needs a check in game first.

### EXP bar

UI Settings > HP & EXP > EXP bar > XIV Forever (on by default) shows FFXIV's
experience bar: a thin bar 472 px long, FFXIV's orange fill and teal rested
bonus from `Exp_Gauge`, and under it your class in three letters, your
level and "EXP 1,234/5,000". The track is `Exp_Gauge`'s own: a dark brown
line 3 px tall with a soft shadow and a gold cap at each end, cut into
ends and a middle that stretches. At max level it reads "EXP -/-" over an
empty bar, as in FFXIV. The width, text sizes and gaps were fitted the same
way as the HP and MP bar's. While it's on, the default XP and reputation
bars' manager (`StatusTrackingBarManager`) goes under a hidden parent. The
bars stay inside it, because the game's code calls its methods from them.
DaylightUI's XP bar also stands aside.

| Setting | Choices (default) | What it does |
| --- | --- | --- |
| Class, level and EXP | on | The line under the bar |
| Rested bonus | on | The teal stretch, up to the end of the level |
| EXP gains | off | XIV+: a gain lights up in the white of XIV's fill and holds 0.25 seconds, then the fill grows into it over 0.25 seconds, the HP bar's heal timing. A gain while it grows joins the growth; a new level or a loss snaps |
| Finished quests | off | XIV+: the EXP of quests ready to hand in, as a gold stretch past your EXP, in the translucent gold `Exp_Gauge` carries beside the teal; the rested bonus starts after it. Counted from the quest log as it changes |
| Reputation gains | off | XIV+: a reputation gain turns the bar to that faction for 4 seconds: its name, your standing and "1,500/6,000" into it, the fill in the game's color for the standing on a grey copy of XIV's fill. Exalted shows a full bar. EXP from the same kill waits; a hidden bar at max level shows for the gain |
| At max level | Show, Hide (Show) | Hide takes the bar away once you can't earn EXP |
| Bar length | 50 to 200% (100%) | How long the bar is |
| Anchor, Horizontal, Vertical, Element Size, Transparency (HUD Layout) | (Bottom, 0, 48.5 px, 100%, 0) | The bar's bottom edge from the screen's bottom middle; 48.5 centers the 3 px bar at 50 |

Not checked in game yet: both bars against the offline drawing they were
fitted with.

## Obtained pop-ups

UI Settings > Banners > Obtained pop-ups > FFXIV (on by default) shows what you loot,
the money you get and the experience you earn beside your character in
FFXIV's style: an icon, count and name for each item, the coins for money,
and "1234 EXP (+49%)" for experience, with the rested bonus when the game's
chat line has it. A block drifts down for 2.5 seconds and fades. Things you
get together, like a corpse's loot or a quest reward, share one block of up
to six lines. Items, money, experience, the lowest item quality, size and
position each have their own setting, and `/xiv obtained` shows a sample.

The look follows FFXIV's official UI guide ("Item Found") and gameplay
footage. Each icon sits in FFXIV's glossy `IconA_Frame`, clipped to its
rounded corners, the same art and mask as the cross hotbar's slots: in
FFXIV's bags a filled slot is the icon in this frame, and the bag's empty
slot (`DragTargetA`) is the icon's own size, so it never shows behind one.
Text is Axis Medium, which matches FFXIV's in-game Axis more closely than
Axis Regular, white with FFXIV's faint dark edge (about 10% darker one pixel
out at 1080p and nothing beyond, measured on its loot lines), and counts
have its blue glow. There's no backdrop, so like FFXIV's, the text is hard
to read over bright snow. Names stay white and the icon has no quality
color, as in FFXIV; the lowest quality setting still filters.

It reads your own loot and money lines through the game's own wording, so
it works in every language, and experience from the change in your XP bar.
DaylightUI's loot feed (and its skill-up lines) steps aside while this
shows your items. If you turn the feed back on in DaylightUI, what it shows
stays there and experience still shows here, until you change a setting
here.

Not checked in game yet: Forever's exact loot and experience wording, and
the sizes against FFXIV's.

## Rested marker

UI Settings > HP & EXP > Rested moon (on by default) shows FFXIV's
crescent moon from its experience bar (`ui/uld/Exp_Gauge.tex`, the standard-resolution art FFXIV draws at 1080p, whose halo is bolder than the `_hr1` art shrunk to the same size; cut by
`python3 tools/rested_art.py XIVForever_Media/Textures/Rested.tga`) while
you're resting, in an inn or a city, as FFXIV shows it in a sanctuary.
It is 24 px tall at 1080 lines, the art's own size. While the EXP bar is
on, the moon sits just past the bar's right end, 16 px right and 8 px
below its middle, as in the official UI guide's screenshot. It grows and
fades with the bar there. With the EXP bar set to Default, Horizontal and
Height place it on its own. Changing any of these settings shows it for a
few seconds. The settings menu's side panel previews it too.

## Map and minimap

The maps come from a separate addon, XIV Forever Maps, baked offline from the
game's terrain and walkability. XIV Forever requires it. Both take the place
of the game's own, each with its own switch under UI Settings > General > Map
Settings:

- **Map** (on by default). The key you have for the game's map opens XIV
  Forever's, and so do Main menu > Travel > Map, Map on the Keybind tabs and
  Map in the minimap's menu. Off gives all four back to the game's map; `/xiv
  map` still opens this one. The game's own buttons and links to its map or
  its quest log, such as the Quests button, still open the game's: closing its
  map from an addon would taint the game's controller keys. If you change the
  switch in a fight, the map key follows when the fight ends.
- **Minimap** (on by default). Off brings the game's minimap back.

- **The minimap** shows the map around you in FFXIV's gold ring
  (`ui/uld/NaviMap_hr1.tex`) at the top right, 206 UI units across, as large
  as the game's own minimap. North is up. FFXIV's cyan player marker (icon
  060443, on both its maps) turns with your facing, under a pale view cone.
  The letters sit on the ring, N in red. The zoom buttons on either side of
  E, the cog and the coordinates each have FFXIV's soft dark shade behind
  them, and the coordinates' decimals are smaller, as in FFXIV. FFXIV also
  shows a height (Z) and a weather icon: WoW gives addons neither. FFXIV's
  sun travels round the ring with the time of day: here it follows the
  realm's clock, rising at E at 6:00, over N at noon and setting at W at
  18:00, half hidden behind the ring. The mouse
  wheel or the buttons change Zoom (50–300%; 100% is 1.15 yards to a UI
  unit in every zone, and 0.6 in cities, easing from one to the other as you
  walk in or out), and Minimap size (50–150%) scales the ring, letters,
  buttons and coordinates together, keeping its top and right side in place.
  The Duty List starts under the coordinates, as in FFXIV's own layout. The
  game's minimap goes see-through and lies under this one at the ring's
  size, because its golden quest arrow ignores transparency and other addons
  hang their buttons and notes from it.
- **Minimap in dungeons.** Where the zone's map can't follow you, such as
  in dungeons, the game tells addons neither where you stand nor which way you face. There
  the ring shows the game's own minimap, which always draws the floor you're
  on, tinted so its floors come out as pale as the drawn dungeon maps, with
  the paper's grain on top. Each dungeon has its own tint, worked out from
  the game's own overhead pictures of it. The way you face is always up, so the map's own marker
  and view cone stand in the middle, over the game's arrow. The ring's letters
  are away, because the game doesn't tell addons where north is there. It sets
  the game's Rotate Minimap for as long as you're inside, without saving it.
  The dots for your party are the game's, in the paper's tint. The zoom
  buttons pick the nearest of the game's six steps. Coordinates, quest markers
  and other addons' buttons are away until you're back outside. Map Settings >
  Minimap in dungeons off brings the game's minimap back there as it is.
- **Caves.** While you're in a cave, both maps lay its floor over the ground,
  with FFXIV's hatching around it, and the ground above fades to plain paper.
  Its other levels show faintly.
- **Rooms in buildings (XIV+).** Zoom in to about half a yard to a UI unit
  and buildings show their rooms in place of their roofs, walls outlined and
  other floors in tan. The building you're in shows the floor you're on,
  others their ground floor, and the minimap moves in closer while you're
  inside. Map Settings > Rooms in buildings turns it off.
- **Which floor you're on.** The game gives addons no height, so XIV Forever
  follows your steps: you start on the level of the door you came in by, and
  each step goes to the nearest level there. Simulated walks through the 273
  buildings and caves with several floors were on the right level 98.8% of
  the time. It remembers your floor over a /reload. An elevator or a teleport
  inside a building can fool it until you reach a spot with only one floor.
- **Quests on the minimap.** Map Settings > Quests on the minimap (on by
  default) marks the zone's quests with FFXIV's ▶ icons (a green tick once
  they're done). A quest on your Duty List that's out of range
  waits at the ring with FFXIV's orange chevron pointing its way; one in
  another zone points to the way there, where the game knows it. Your
  waypoint does the same. The list is read again at most four times a second.
  With QuestieDB, Map Settings > New quests on the minimap (on by default)
  marks people near you with a quest you can take, smaller than your own
  quests and without a chevron to the far ones.
- **Your party on the maps.** Both maps mark your party with FFXIV's blue
  diamond (icon 060421), measured from a four-player dungeon at the same scale
  as your own marker. On the minimap, one who's out of range waits at the ring
  with FFXIV's blue chevron pointing their way, from another zone of the same
  continent too. In a raid, your own group keeps the diamond; the other groups
  get the green dot (060403, taken from the same set of icons as FFXIV's
  alliance marker, not checked against footage) and no chevron. Point at a
  mark on the map, or put the controller's crosshair on it, for the names of
  everyone standing there; a quest or a service next to them takes the
  crosshair first, until you zoom in. Someone offline isn't marked. Map
  Settings > Party in class colors (XIV+, off by default) gives each mark, its
  chevron and its name WoW's color for that member's class, on a pale copy of
  the same art. In dungeons the game tells addons no one's position, so the
  map marks no one there, and the minimap shows the game's own dots.
- **Minimap menu.** The cog on the ring's lower right drops a menu for what
  the game's minimap held: Map, Tracking, Calendar, Clock and Addons
  (the addon compartment and LibDBIcon buttons). With a controller, open it
  from Main menu > Travel > Minimap Menu, or put Minimap Menu on a button in
  Keybind. Things that are on or off, such as tracking, have FFXIV's check
  box. Map Settings > Cog menu icons (XIV+, off by default) adds FFXIV's
  main command icons.
- **Map window.** The game's map key, Main menu > Travel > Map or
  `/xiv map` opens the zone's map in
  FFXIV's area map window (`ui/uld/AreaMap_hr1.tex`), measured from Xbox,
  PS5 and PC captures up to patch 7.4. One FFXIV pixel is one WoW UI unit, so
  the window follows the game's UI scale. It shrinks to fit when the screen
  has no room; Map Settings > Map size (50–150%) or the gold corner
  sizes it. The corner stays under the pointer and the window's top left
  stays put. The strip along the map's top, and the Journal's title, drag the
  window anywhere on the screen, and Map Settings > Map position puts
  it back in the middle. The paper runs under the frame, the title strip and the frame's
  inner shadow. Under the strip come FFXIV's four header lines (continent,
  zone, area, and a building or smaller place, `--` without one); the ▷ discs
  list the continents and the zones. The zone's name is on the map's title
  banner in Eorzean letters (Map Settings > Title letters: Eorzean or Plain,
  which is Jupiter Pro), shrunk to fit the ribbon. Your coordinates are at
  the bottom centre and the pointer's (or the map centre's) at the top right.
  Eorzean swaps each Latin letter for its own; languages whose names aren't
  in Latin letters get Plain. FFXIV's blue band above the window names the
  picked quest. The wheel zooms around the pointer. Drag to pan; click a zone's name or exit arrow to
  open its map; right-click goes up one level; Ctrl+click sets the game's
  waypoint, or takes it away. While you move, the
  buttons and header go away and the map turns see-through (Map Settings >
  Fade while moving, 0–100%, 50% by default). The same button, Escape or the
  round corner button closes it.
- **One continuous map.** Each continent is one drawing, cut into square
  tiles that meet without a break, so nothing stops at a zone's edge and the
  minimap crosses zone lines unnoticed. The map draws the tiles in view,
  finer ones as you zoom in, always with coarser ones beneath, so there is
  never a gap while one loads. Small zones and cities have finer tiles than
  the big ones; all of them share one grid and still join up. The zone in the
  middle of the window is the one the map is about: its title is on the
  ribbon at the top, with its border and exits. Scroll into another zone and
  that one takes over after a moment, ribbon, border, coordinates and all,
  while the ground stays where it is. Map Settings > Neighboring zones: Fade
  in (the default; the zones around are faint while you look at a whole zone,
  and drawn in full, with their names, quests and icons, once you're about
  twice as close), Always drawn, or Blank paper (one zone on its page, as in
  FFXIV). The ribbon steps aside when you zoom in and comes back for two
  seconds in each new zone. Ironforge and Undercity lie under their
  mountain and their ruins, and fade in over them as you zoom in.
- **World map.** One level up from any zone is Azeroth, painted after FFXIV's
  own world map: both continents from the game's terrain and ground colours,
  on FFXIV's parchment with its frame, compass, ships and clouds, and the
  names in Eorzean letters. Zooming runs straight through from Azeroth to a
  zone and back: the zone's map lies exactly over the painting, and one fades
  into the other. Zooming in opens the zone under the crosshair or the
  pointer. From afar the map names the two continents; closer in it names
  the zones, in your language. The place under the crosshair or the
  pointer lights up. Opening a continent brings it closer, opening a zone
  shows its map. Your marker, your quests and your waypoint show on it,
  and a waypoint set here belongs to the zone you set it in. Where no zone has a map, it opens here.
- **Dungeon maps.** Inside a dungeon we have drawn, the map window opens on
  its sheet: FFXIV's paper and border, the floors with their soft brown edge,
  water, lava, ledges and the names of the places the game has names for. The
  drawn maps are every dungeon and raid of the original game, the Hall of
  Thanes, the Ruins of Lordaeron, City of Dalaran and Excavation Site:
  Wetlands, and the newer instances in the game's files, whether or not WoW
  Forever lets you in: Burning of Andorhal, the Crystal Vale, Deadwind Pass,
  Demon Fall Canyon, Karazhan Crypts, Nightmare Grove, the Scarab Dais,
  Scarlet Enclave, Shadow Hold, Starfall Barrow Den, Storm Cliffs and the
  Tainted Scar. Manor Mistmantle has no map in the files. The region list has
  them under Dungeons, to look at from anywhere. The game
  doesn't tell addons where you are in there, so the sheet shows neither you
  nor coordinates, quests or waypoints; the header still names the room you're
  in where the game has a name for it. In a dungeon without a drawing the
  world map opens.
- **Dungeon floors.** Fifteen of them have a sheet for each floor or wing, as
  XIV's do: Shadowfang Keep, Gnomeregan, Sunken Temple, Blackrock Spire,
  Blackrock Depths, Scholomance, Dire Maul, Blackwing Lair, Scarlet
  Monastery, Uldaman, Temple of Ahn'Qiraj, Naxxramas, Karazhan Crypts, City
  of Dalaran and Nightmare Grove (its four groves). The other floors
  show as faint shapes. XIV's stair icons stand where one floor leads to
  another, with that floor's name: choose one to go there. The third list in
  the header (Y on a controller) has them all. The map turns to the floor
  you're on when the game names a room that's only on that one; where it
  doesn't (Shadowfang Keep, Dire Maul and Temple of Ahn'Qiraj name none), it
  stays on the floor you last chose.
- **Land colors** (Map Settings). Full (the default) colours the ground as
  XIV's maps do, with colours measured from 40 of them: yellow-green grass,
  greyer forest, warm sand, tan heath, and lavender-grey snow, ash and rock.
  Roads are lavender on grass and pale on grey ground. Soft shows about half
  of that, and Even colours all of it the same pale yellow. It works on the
  map window and the minimap. Rivers, ponds and coves narrower than 180 yards
  are XIV's pale aqua, and lakes and the sea its darker green.
- **Map buttons.** FFXIV's column down the left: the world map, up one level,
  centre on you (lit while you are), fade while moving, quest markers, place
  names, keep the map open (the padlock), then zoom in, the slider and zoom
  out. With the padlock shut, Escape leaves the map open.
- **Map on a controller.** With the gamepad style on, the map takes the
  controller as soon as it opens and whenever you stand still for a third of
  a second. FFXIV's crosshair marks the centre, and its hint bar under the
  window names the buttons:

  | Button | Does |
  | --- | --- |
  | Left stick | Scrolls |
  | Right stick | Zooms, from a building to the whole world |
  | A | Opens what's under the crosshair: a quest, a zone or a button down the left. A quest turns to its details. On someone with a quest or a service it shows the way there, and on empty ground it zooms in |
  | B | Leaves the quest's details, then closes the map |
  | X | The picked quest's menu |
  | Y | Lists the region's zones, or a dungeon's floors |
  | L3, or LB + RB | Sets a waypoint under the crosshair, or takes it away |
  | R3 | Goes back to you |
  | D-pad up / down | Steps through your quests |
  | D-pad left | To the buttons down the left; right comes back |
  | D-pad right | Into the picked quest's details: the D-pad picks a reward or button, the right stick scrolls, left or B comes back |
  | LB, held | Names every button under the map |
  | Back | Lets go of the map |

  The bar under the map names only the buttons that matter for what's under
  the crosshair (XIV+). Map Settings > Button hints > All names every button
  all the time, as XIV's own map does.

  The crosshair snaps to a quest pin when it passes near one and shows its
  tooltip. While the map holds the controller, nothing you press reaches your
  character: it takes every button it uses (LB included) and both sticks. The
  map is a stop in HUD Select's cycle (see [Controller](#controller)): Back
  moves on to an open game window or gives your character the controller, with
  the map still open, and pressing Back again comes round to the map. With the
  padlock shut, B lets go too instead of closing. A game window that opens
  takes the controller from the map. A fight gives everything back at once,
  and the map waits for Back afterwards. Map Settings > Hide during fights
  (off by default) puts the map away when a fight starts and brings it back
  when it ends.
- **Where it opens.** Map Settings > Opens on: You (the default; you in the
  middle, twice as close as the whole zone), Last view (where you left it,
  until you change zones) or Whole zone.
- **Quests on the map.** Each quest the game places on the zone's map gets
  its icon (main scenario, feature or side, with FFXIV's ▶ for a quest you're
  on; finished quests show the report icon) at 32 lines. Click one, or a quest in the list, to centre
  the map on it two and a half times closer than the whole zone; a quest in
  another zone with a map opens that zone's map, and the header's
  area lines read `--` until you go back. The map flies there (Map Settings >
  Fly to places, XIV+, on by default): one zoom-and-pan arc after van Wijk and
  Nuij's smooth and efficient zooming and panning (2003), with MapLibre's
  curve of 1.42, 1.2 screens a second, CSS `ease` timing and 0.35–2.4
  seconds a flight. Opening another zone is one flight too, up over the
  painted world and down again. Flight speed (50–200%) scales it, and the wheel or a
  drag stops it.
- **Quest areas.** The ground where a quest is done is shaded in blue while
  your cursor is on that quest: its line in the Journal or its marker, with
  the mouse, the D-pad or the crosshair. With the cursor on none, the quest
  you picked last keeps its shading. Picking one sends a streak of light
  across its area for half a second, at once or as soon as the map has flown
  to it. Map Settings > Quest areas adds the quests on your Duty List (Tracked quests
  too) or every quest (All quests too) in FFXIV's orange, or turns the
  shading off. Map Settings > Quest areas on the minimap shades them in the
  ring as well (off by default); its blue one is the quest you last picked on
  the map or focused on the Duty List.
- **Area shapes.** With QuestieDB, an area follows every spot where what's
  left to do can be found: the spots are gathered 70 map texels wide, trimmed
  back to 24 around them, and smoothed, so empty lakes and hills stay out.
  Map Settings > Area shapes > The game's shows the areas the game's own map
  draws instead, which is also what you get without QuestieDB. The game
  gives addons no points for them, only an answer to "is this spot inside?",
  so `Outline.lua` asks along a grid, traces the edge, and rounds the
  corners with many more points than the game has. Both are drawn with our
  own pieces, whose edge (`AreaEdge.tga`) keeps its width at every zoom.
  Everything is made ready before you look, from the moment you log in: the
  areas of every unfinished quest in your log, first for the zone you're in,
  then for the other zones they lead to, and the zone's are drawn and kept
  hidden, so pointing at a quest only has to show one. That work
  (`Background.lua`) takes at most 5% of each frame, or a larger share
  behind a loading screen, and waits while you fight. Only an area you're
  already looking at may take more, up to 20% of a frame and never over
  about 4 ms. Areas outside the map or the ring aren't drawn, and a quest
  whose objectives changed keeps its old area until the new one is ready.
- **Journal (XIV+).** Map Settings > Journal beside the map puts a copy of
  FFXIV's Journal list inside the map's frame: one gold edge around both, a
  gold line between them, and the round button and the resizing corner on the
  pair's outer corners. The map's light strip stops at that line, and the
  Journal keeps its own dark top and title, placed as in its own window: the
  grey Quests bar with the log's count against its limit, each zone on
  FFXIV's band (`Journal_Separator_hr1`), and each quest with its icon,
  `Lv.` and a check box that tracks it on the Duty List. Your zone comes
  first. The picked quest gets FFXIV's gold list band and its objectives
  beneath it, finished ones dimmed. Right-click a quest for the Duty List's
  quest menu; the wheel scrolls the list, with a scroll bar when it's
  longer than the window. Journal side puts it on the map's Right (the
  default) or Left. It's on by default, though FFXIV opens its Journal as a
  separate window.
- **Quest details (XIV+).** The picked quest's objectives, rewards, story and
  place in its chain, with buttons to show the way and to abandon it. Map
  Settings > Quest details picks the layout:
  - Over the list (the default): FFXIV's cream Journal page in the list's
    place. Moving through the quests with the D-pad only shows where they
    are. Click a quest, in the list or on the map, or press A on it to turn
    to its page; Back or B returns.
  - Under the list: below the Journal's quests, in its dark style, following
    the quest you move to. The list keeps up to 45% of the height and scrolls.
  - Next to the list: the same page over the map, next to the Journal, as
    FFXIV's two windows sit. It follows the quest you move to.
  - Off.

  With Journal beside the map off, the page opens over the map instead.

  QuestieDB adds who drops, holds or sells each item with their levels, who
  takes the quest and where, its part in the chain and the next quest's name,
  and the reputation it gives. Without QuestieDB, the game's own objectives,
  rewards and story still show.
- **Quests you can take, and services.** With QuestieDB, the zone's map marks
  everyone with a quest for you, under the same rules as nameplates (Map
  Settings > Quests you can take), and your faction's flight masters, inns,
  banks, auctioneers, battlemasters and repairs in FFXIV's map symbols (Map
  Settings > Services). Marks closer than 15 units fold into one whose tip
  names them all, until you zoom in. QuestieDB is read once a session, 2 ms a
  frame, when the minimap or the map first needs it.
- **Showing the way.** The details' button and the Duty List's quest menu send
  you to the quest: where the game says, else to whoever takes it once it's
  done, else to the middle of its spawns in your zone. With the PathLab addon
  installed (`PathlabAPI` 3 or later), PathLab finds the way, the details say
  how far it is, and the map and the minimap draw the route in cyan, fainter
  where you ride (Map Settings > PathLab's route). PathLab's own buttons and
  notes beside the minimap are hidden (Map Settings > PathLab's buttons brings
  them back); its settings are in the game's Options, under AddOns. XIV
  Forever uses only PathLab's documented API. Without PathLab, the button
  sets the game's waypoint.
- **Place names.** The window names the zone's areas in near-white Axis
  slanted 14° (FFXIV slants Axis for place names; `AxisOblique.ttf`, made
  by `tools/oblique_font.py`) with a crisp dark edge, and the zone each exit
  arrow leads to in smaller upright cyan Axis. Names come from the game, so
  they follow its language. Like FFXIV, which names 3 to 5 broad regions on
  a field map, the whole-zone view names the zone's five largest areas; each
  zoom step adds more, towns first, keeping about the same number on screen.
  A name that would overlap one placed before it waits until zooming in
  makes room. Map Settings > Name every area shows them all at every zoom,
  and Place names and Exit names (50–200%) size them; the open map follows
  at once. The minimap shows no names, as in FFXIV.
- **Textures.** Each zone has one 2048 texture of a square around the zone
  (the zone's extent fills 1700 px of it, below the title banner), and a
  detail level at twice the
  resolution in 16 tiles of 1024. All are DXT1 BLPs with mipmaps. The ground
  tiles hold flat colours; one `grain.blp` lays the paper over all of them,
  which cuts the zipped download from 408 MB to 140 MB (about 230 MB with
  floors, rooms, dungeons and land colors). Floors and rooms are
  77 DXT5 pages in `Floors/`, indexed by `Floors.lua`.
  `XIVForeverMaps[uiMapID]` holds each zone's continent, the world position
  of its top-left corner, the yards it spans, the tile count and the game's
  map rectangle for coordinates. `XIVForeverMapLabels[uiMapID]` holds each
  named area's AreaTable ID and texture position, and each exit's
  neighbouring zone, arrow tip and direction. The world map is one sheet of
  4096×2886 in 12 tiles, painted by `dev/map/paint.py`; `XIVForeverMapWorld`
  holds each continent's place on it and where each zone is named.
  `<uiMapID>_land.tga` is each zone's outline, the mask its sheet melts
  along.

- **Server info bar.** FFXIV's bar along the top right, measured from the
  same 4K frame: the home icon and your ruleset (Normal, PvP,
  Roleplay, Roleplay PvP or Hardcore; WoW Forever has no realm names), a
  letter while you have unread mail, the connection bars (all three under 150 ms, two under 300,
  one under 600) and the clock in a white LT badge, in 20-line Axis with
  the HUD's tan glow, centred above the minimap. Above the game's own
  minimap it moves to the left of it. UI
  Settings > General > Server Info Bar has Server info bar, Time shown
  (Local time as LT, Server time as ST, or both), 24-hour clock and Latency
  in numbers (XIV+), and Size (50–150%) scales the bar. Hovering over
  each part names it, lists the mail's senders or gives home and world
  latency. FFXIV's Eorzea time and weather have no WoW equivalent.

The ring, rim, player marker, cone, letters, zoom buttons, sun, crosshair,
the server info bar's icons (`ui/uld/DTR_hr1.tex`) and the Journal's bars
(`ui/uld/ListItemB_hr1.tex`, `ui/uld/Journal_Separator_hr1.tex`) are cut, and
the quest areas' edge and shine drawn (`AreaEdge.tga` and `AreaShine.tga`
beside it), by
`python3 tools/map_art.py XIVForever_Media/Textures/Map.tga` (needs numpy).

## Logging out

UI Settings > General > Sleep to log out (on by default) turns `/sleep`
in an inn or a city into a logout scene after FFXIV's. Your character lies
down, the interface fades and hides (nameplates too), and over 9 seconds the
camera pushes in to 5 yards and turns 40 degrees as the Logging out sound
plays. The last 3 seconds fade to black, then a prompt shows: ✕ [A]
(or Enter) logs out, ○ [B] (or Esc) wakes you up. ✕ [A] during the scene
skips to the prompt. Moving, a fight, or the game bringing the interface
back (Alt-Z) wakes you too. Waking puts the camera back where it was,
lifts the dark and brings the game's sound back up.

The game lets an addon log out only from a button press (`/logout` is a
secure command), so the scene can't end in a logout by itself: the prompt
waits for that press. `/logout` still leaves at once while you rest, as
the game does. The main menu's Log Out goes to sleep first wherever `/sleep`
would start the scene, and so does XIV Forever's Log Out binding (Key
Bindings > AddOns > XIV Forever), a secure button that picks `/sleep` or
`/logout` as it's pressed. In a fight the button can't change, so it logs out.

While the Logging out sound plays, here or during the game's 20-second
camp outside a rested area, the game's music fades out and its ambience,
effects and dialog drop to a quarter. The sound plays on the Master channel,
so it isn't quieted with them. The quieter volumes are temporary values
(`C_CVar.SetTempCVar`) the game never saves; cancelling the camp or waking
fades them back, and leaving the world or logging back in removes them. The
Log Out file sits 8 dB above MojiTheMonk's recording (−19 LUFS, near Level
Up and Enter Instance), which was about 9 dB quieter than the other fanfares.

## Merchants

Two XIV+ settings in Other Settings > Merchants, both off by default:

| Setting | Default | What it does |
| --- | --- | --- |
| Sell grey items to merchants. | off | Talking to a merchant sells the grey items in your bags, six every 0.2 seconds, reading each slot again just before selling it. Chat then says how many went and what they brought. A bag set to ignore Sell Junk in its bag menu keeps its items, and so does an item Polestar says a quest still needs (`Polestar.API.IsItemNeeded`). Walking away stops the sale |
| Repair gear at merchants. | off | Talking to a merchant who repairs fixes all your gear with your own money, once the grey items have left your bags, so their money counts. Chat shows the cost, or says the repair costs more than you have |

Both follow UI Settings > General > Money in chat. Polestar has its own
Sell grey items and Repair, on by default; with both addons' settings on, each
sells part of the greys and both print a line, so keep one of each pair on.

## Event log

Other Settings > Troubleshooting > Keep an event log. (on by default) notes what the
controller code does, keeping the last 4,000 events:
- every trigger press and release, with the pad buttons actually held and the
  Shift/Ctrl/Alt state;
- which bar is up, each set, form and lock change, and the form's spell;
- buttons the game's own windows take over;
- edit mode, fights, and each time the cross hotbar is set up (which button
  numbers the triggers are, and how the game treats them).

When a bar stays up a moment after its trigger is let go, the log says so,
with who owns L2 and R2 at that moment. Out of a fight it then puts the bar
away. `/xiv mark something went wrong` adds a note at that moment, `/xiv log
30` prints the latest 30 entries, and `/xiv log clear` empties it. The log is
saved with the settings when you reload or log out;
`luajit tools/event_log.lua <SavedVariables/XIVForever.lua> [count]` prints it
in order. Lua errors themselves are in the game's `Logs/General.log`.

## Tests

The tests run outside the game with stand-ins for the game's functions. From the repository root:

```
luajit tests/sounds_test.lua XIVForever
luajit tests/music_test.lua XIVForever
luajit tests/crossbar_state_test.lua XIVForever
luajit tests/crossbar_load_test.lua XIVForever
luajit tests/menu_test.lua XIVForever
luajit tests/settings_test.lua XIVForever
luajit tests/banner_test.lua XIVForever
luajit tests/words_test.lua XIVForever
luajit tests/game_settings_test.lua XIVForever
luajit tests/obtained_test.lua XIVForever
luajit tests/castbar_test.lua XIVForever
luajit tests/placement_test.lua XIVForever
luajit tests/rested_test.lua XIVForever
luajit tests/sleep_test.lua XIVForever
luajit tests/flytext_test.lua XIVForever
luajit tests/party_nav_test.lua XIVForever
luajit tests/targetbar_test.lua XIVForever
luajit tests/partylist_test.lua XIVForever
luajit tests/nameplates_test.lua XIVForever
luajit tests/dots_test.lua XIVForever
luajit tests/parameterbar_test.lua XIVForever
luajit tests/trails_test.lua XIVForever
luajit tests/windowcursor_test.lua XIVForever
luajit tests/layout_test.lua XIVForever
luajit tests/dutylist_test.lua XIVForever
luajit tests/instanceplates_test.lua XIVForever
luajit tests/worldnames_test.lua XIVForever
luajit tests/ownplate_test.lua XIVForever
luajit tests/jobgauge_test.lua XIVForever
luajit tests/merchant_test.lua XIVForever
luajit tests/papermap_test.lua XIVForever
luajit tests/outline_test.lua XIVForever
```

`sounds_test.lua` plays and mutes against stand-ins for the game: the error voice muted for this session only and Default giving it back, the loot toast and trainer files muted and unmuted at the right moments (a trainer or quest reward window, the 3-second linger, another addon lifting a mute), the window groups' defaults and their FFXIV, Default and Silent choices, the menu sounds (Confirm, Switch and Leave) and Menu sounds off, the logout music with the game's sound lowered as temporary values and brought back on cancelling, leaving the world or logging in, and handing window sounds between XIV Forever and DaylightUI. `crossbar_state_test.lua` runs the cross hotbar's secure snippets through every trigger sequence: hold, double tap, both triggers in either order (including a lost second-trigger press), toggle, mixed, R1 set change, the L1 + R1 window layer in either order (R1 telling the game L1 was used, and R1 taking L1 from the game while it's held) and a window swallowing R1's release, Set Selection and auto switching, Cycle Up and Down routes, the 4-button WXHB, Return to XHB, form sets, and the guard taking L2, R2 and R1 back in fights from windows opened mid-fight, letting go of L2 and R2 while the game's hotbar editor is open in a fight, and taking them back as it closes. `crossbar_load_test.lua` loads the addon against stand-ins for the game: slot layout, expanded hold routing and display, the 110% and 85% scaling, transparency, the separate WXHB, moving the first test's abilities, drag and drop, game windows, fights, the commands, pointed-at targeting, the window layer's setup, the L3 and R3 shortcuts, placing from windows through the game editor's own Back, the edit window's glossy icon and rounded footer, the guard's keys, L2 and R2 left to the game's hotbar editor while it's open, Back left to the game's Focus UI while a game window or pop-up is up for claims that yield it, and the side panel's bar (a side held, the bar at rest, both WXHB halves, and four recasts restarting) without touching the live bar. `menu_test.lua` drives the main menu and the settings window: the two System entries and where each opens, the column with icons or with names, the page and the footer (with the hand drawn above its buttons, and a help note after the first paragraph moving to the side panel, and the side panel stepping its text down and then describing only the chosen value to clear the Preview), moving, changing values, the dropdown picker (values stepping down to fit, the list widening to its longest choice, class icons beside their names), Set Selection's hotbar boxes, reset, Default and Apply, Default UI Size (Default putting elements and their places back to it, Apply All asking first, setting every element, moving each from its anchor by the same share and counting as applied at once, the moon on the EXP bar, the cross hotbar, banners without samples), the Yes/No box on leaving (Yes, No putting every setting back exactly, cancelling) and for Reset all, the logout question after applying a change that waits for a login (the gold row tag and note, No chosen first, A, Enter and the mouse reaching the secure Log Out only on Yes, and leaving after No), changes waiting through a fight and logging out with them waiting, tabs (each wide enough for its label, the spare room going first and then the text shrinking when a row is full) and sections, Try it and adjusting from the strip, setting the open button, the Esc-menu button, its bindings, remembering the row, Sit closing the menu once the game sits you, Log Out deciding again as ✕ goes down, the Main menu switch giving the open button back, HUD Layout's Move (the outline and samples, D-pad steps, B putting it back, A keeping it, X to the default, closing from it, coming back to the same Move row, and keeping its buttons through a binding change or a fight), repairing a menu stuck open with nothing on screen, closing when the whole interface hides and staying shut until it's back, Start closing it from Try it, a hotbar setting changed with a side locked leaving the buttons with the menu, the Start guard catching the game's radial, and fights. `settings_test.lua` saves and resets against stand-ins for the game's Options window: the Options window registering every setting without writing a default, a change saved and a default dropped from the Options window, the menu and commands saving the same way, the cleanup (old and current defaults dropped, chosen values and other saved state kept, running once per settings version, and a newer version dropping only the defaults changed since), and Reset all (waiting out a fight, the window's row asking in its Yes/No box and the Options window's button wanting a second press, clearing every setting, taking the game's settings off the temporary layer and writing back a value an earlier version saved, keeping the cross hotbar slots and the menu's place, reloading, and `/xiv reset` asking too). `game_settings_test.lua` checks the controls, camera and targeting settings against a stand-in for the game's settings: the XIV Forever preset on by default on the temporary layer only, Off clearing it, the game's saved values never changing, Game Default, Custom, the movement settings swapped as fights start and end, Auto movement from talent points and a dungeon role, Auto waiting out fights, auto-adjustment leaving the temporary layer when the pivot comes back on, the gamepad layer and switching back to it, fights (including Off and on again mid-fight), Off putting the game's own gamepad values back, a saved Standard preset becoming Custom, and values an earlier version saved going back once. `banner_test.lua` plays the banners against stand-ins for the game: the queue and its order, quests that count and quests that don't, duty commenced, complete and failed, zone and area titles, the drawn letters and their text fallback, hiding the game's zone text and level-up banner, Jupiter's small capitals and diamonds, taking over from DaylightUI and stepping aside for Horizon Suite, previews, the side panel's moments, quest banner and zone title (matching the live title's layout, with fonts that load or measure late), and reloads; then the countdown (notices, the 5 to 1 and START!, cancelling, secret seconds, hiding the game's numbers and leaving other timers alone, the side panel's digit and notice) and damage numbers (fonts, motion, putting the game's back, waiting out fights, DaylightUI). `obtained_test.lua` loots, earns and turns in against stand-ins for the game: the game's wording in other word orders, grouping into blocks, the six-line and four-block limits, the drift and fade, quality and the toggles, experience across a level-up and while it's hidden, the rested bonus, money from loot and quests, DaylightUI's loot feed, and the side panel's block dropping rows as the lowest quality rises. `castbar_test.lua` casts against stand-ins for the game: the fill, timer and labels, the icon's 4/64 crop, pushback, channels, completion, interrupts and their blink, a new spell mid-cast, casts whose times are hidden, keeping the game's bar invisible through its own alpha changes, Edit Mode, the settings (the parts, CASTING alone, XIV, palette and class colors and Color softness, a longer bar with the time and INTERRUPTED following, transparency through the fade), previews, the side panel's two bars and their zoom, DaylightUI and reloads. `flytext_test.lua` hits and gets hit against stand-ins for the game: one report per hit from nameplates only, secret amounts passed straight through, crits, words, the rise, stacking and fade, the 48-text limit, nameplates going away, pairing your casts with hits, groups and nameplates handing over to the game's numbers, waiting out fights, changing the game's settings for this session only and putting every one back, a value an earlier version saved going back once, Hide XP over kills (the blank font set for the next login only with XIV Forever's numbers, In groups and enemy nameplates, a login, a reload and a loading screen keeping the session's font and the settings it logged in with, Damage numbers and In groups waiting until you log out, enemy nameplates off, and the notes), the font fallbacks, DaylightUI, previews, sizes above and below Standard, critical hit size and mark, the glow colors, where text about you starts, and the side panel's sample lines and their zoom. `party_nav_test.lua` loads D-pad targeting against stand-ins for the game and runs its secure snippets the way the game nests them: the party list in frame order with pets last, landing on you first, moving on from the friend you face or a member targeted another way (and not trusting the faced friend in a fight), wrapping, target circles and Confirm and Cancel (kept on top through binding changes), helpful, harmful, macro and item actions on the cross hotbar, Keep the target circle, no target and target select, the cross hotbar turned off, enemy cycling (moving on from a live enemy target before taking the one pointed at), a member leaving or joining mid-fight and roster changes waiting for the fight to end, raid stepping on L1, Per spec read from talent points and the Healer D-pad's frame-to-frame moves and wrapping, right-stick flicks, rebinding and Button Configuration swaps, and keeping the cross hotbar's slot keys on top. `placement_test.lua` learns spells against stand-ins for the game: a new rank replacing the one just below, a kept lower rank staying, new spells in the game's gamepad order, passives and Shoot skipped, no doubles, spell data that loads late, fights, the cursor, spec changes, the two toggles and `/xiv ranks`. `rested_test.lua` rests and leaves against stand-ins for the game: the moon showing and hiding, its place and size on its own and at the EXP bar's end, the preview, the side panel's moon, and turning it off. `windowcursor_test.lua` checks the hand's horizontal and vertical forms, the hand hiding while the mouse points at a context menu row and coming back with the D-pad, and the side panel's hand on a sample button, or the game's arrow for Default. `sleep_test.lua` sleeps at an inn against stand-ins for the game: only /sleep and only while resting, out of a fight and standing still, the interface fading and hiding, the camera's push and turn, the dark and the prompt, skipping, the Log Out binding choosing `/sleep` or `/logout`, logging out with the game's sound put back first, waking by B, moving, a fight or the interface coming back, the camera and sound returning, leaving the world, XIV Forever's own bindings changing mid-scene, a close camera, and the setting and a Silent sound. `targetbar_test.lua` targets against stand-ins for the game: colors by reaction and fight, the percentage taking the level's place and its hidden values, raid markers, casts and channels with hidden interruptibility, friendly casts, the target's target and its tick, the aura container's slots, shapes, crops, timers, cleanse bar and only-your-debuffs filter, the running-out pulse and turning it off after combat, the focus bar, size and transparency, previews, Default, waiting out fights to move the game's frames, DaylightUI's stand-ins, the focus's cast bar and target (their places, their own settings, an interrupt, its tick, its click area and the side panel), DoT damage left on the bar and in the side panel, and a chosen font that is still loading (the element keeps its own font until it loads, and gives up on one that never does); then the status bar: its groups and their order, the top right corner and the debuff row, the enchant slots, shapes, timers and cleanse bar, right-click cancelling, hiding the game's buff frames and their mouse, the controller's buff cursor, placement and samples, XIV+ edges (category groups from game data, class and category colors softened and dimmed, the dispel color curve, repainting after a fight, switching back and forth), the gloss layers and their strength, stack count position and edge (their own edge winning over Text outline), fixed and proportional timer digits, refitting slots, gaps and rows to whole pixels at 150%, Split into 3 groups (enhancements, enfeeblements and other effects on bars of their own, each with its own place, size, transparency and samples, with XIV and XIV+ edges, and back), Default in a fight, and DaylightUI's buff bars. `partylist_test.lua` runs the party list test against stand-ins for the game: waiting out a fight to start, your own row's hidden health, shields, power, casts, level and ready check, the ▼ below full HP (through the missing-HP curve while HP is hidden, and on the sample rows), the sample rows' states and their order, status timers and spacing, the cleanse bar on samples and real debuffs, and stopping again; then your real party: units and joining mid-fight, a member whose class arrives after their row is read, putting the default party frames away and back, transparency, the test taking over and handing back, switching waiting out a fight, and the 5-second sample preview when you're solo; then each setting: row spacing and growing up, hiding while solo, pets (your pet or all of them, placed under the members in fights too, their MP and casts and turning each off, the chocobo icon, and skipping them for clicks and the D-pad), XIV+ colors with their darker foot and Color softness, HP as a percent, MP for mana users only and after a shapeshift, casts off, the range fade, the status filters, cap and size, Display class icons and each Class icons style (XIV, WoW, Custom, and a saved icon that no longer exists), the portrait and 3D portrait with their fallback, and each 3D portrait background (role from a group role, your talents or a member's class; class colour; black), and the side panel's samples, including its target highlight and shrinking a list too tall for it. `party_nav_test.lua` also steps the D-pad through the test's sample rows, with target circles and Confirm on them. `nameplates_test.lua` adds and removes plates against stand-ins for the game: taking over after the game's driver, the game's plate moved out of sight with its soft-target icon and widgets kept, names hidden from addons, FFXIV's glyphs and rank icons, each category's default colors, enemy-list letters handed out and handed back after the fight, the HP gauge below 100%, In a fight showing an enemy's gauge at full HP while it fights you and on your target while you have combo points (and giving it back to its HP when the fight ends, the points are spent or you look away), When hurt going by HP alone, the target arrow's anchor, raid markers, players' class icons and guilds, hostile players and the other faction, NPCs, each group's Name, HP gauge, class icon, guild and color settings (combat, target, and where clicks land with the name or gauge hidden), incoming heals and shields, DoT damage left, enemies' and hostile players' cast bars (made on the first cast, casts and channels, an interrupt, hidden interruptibility, plates coming back and arriving mid-cast, room for combo points and a quest icon below the gauge, their settings, and none on other groups), centring the text, where clicks land and keeping them, plates that only show widgets, plates arriving mid-fight, a plate leaving, Element Size, Default waiting for the fight to end and giving every plate back, DaylightUI's nameplates, NPC titles between their brackets (under the name with the gauge below them, Title size and Title color), quest markers from a stand-in QuestieDB (quests to take, a few levels short, too high or grey, class quests, prerequisites, turn-ins waiting and ready, dungeon quests, quests not loaded yet) or without it from the tooltip, neutral townsfolk taking an NPC's plate until they fight you (from QuestieDB, or from a title in the tooltip without it) while neutral beasts and hostile merchants stay enemies, quest frames and your own counts on enemies, no tooltip reads with an empty log, and the side panel's plates (each group in three states, titles and quest marks, Element Size, the gauge's extras) and markers. `dots_test.lua` casts DoTs against stand-ins for the game: the damage left from spell data and spell power, one hit reported by three units counted once, two DoTs of one school ticking together, casts at the mouseover, resists right after or just before a cast, dodges never taking a spell DoT and making a bleed wait, ticks missed in sight and out of sight, a DoT lasting longer or shorter than its data, combo points, Agony's ramp, stacking, a refresh keeping its old beat, a projectile's late first tick, readable tick amounts, learning from the damage meter, dead mobs, and the shade. `parameterbar_test.lua` fills the HP and MP bar and the EXP bar against stand-ins for the game: which gauges a mana user, a warrior and a shapeshifted druid see and in which slots, TP out of forms (Keep with the last form's power, Fade, Fade and center, a quick shift turning around, the crossfade with Mana in forms off), hidden health and a hidden power type, the fills following an invisible status bar, shields, the overflow line and incoming heals, HP as a percent, palette, class and the game's power colors, spell costs (own cast, another cast landing, hidden costs and casts, an aura the cost needs, a warrior's Slam on TP) and the regen light (starting over, timing out, free spells), longer gauges, labels and numbers off, size and place, the side panel's three sample gauges, Default waiting out a fight to give the player frame and your pet's frame back, DaylightUI's stand-ins; the gap between gauges, Gold HP with a shield (the clip's bar, a hidden shield, a percentage), fading out of fights (the whole bar Out of fights, stacking on Transparency; At full HP and MP waiting for both, coming back when either drops, hidden HP through the curve, hidden mana counted full once it stops rising, each tick restarting the wait, other power ignored, a mana spell holding the bar through the five-second rule, without mana, fights); then the EXP bar's track and its end caps, text, fill and rested bonus up to the level's end, EXP gains (the hold, the growth, a gain joining it, a new level and a loss snapping), finished quests' EXP before the rested bonus and at the level's end, reputation gains (the watched faction, any faction the game names, no change or a loss, Exalted, EXP waiting, a hidden bar), a level-up, max level shown or hidden, length and text, its sample, and hiding and giving back the XP bars' manager with its bars still inside. `layout_test.lua` places elements against a stand-in screen: clearing the old positions once, each anchor's ranges on an ultrawide and a Steam Deck, placing by anchor and scale, keeping an element in place when its anchor changes, the anchor a dropped element takes, and the cutscene band hiding the elements it covers (measured through each element's own size, hidden ones left alone) and bringing them back when it closes. `dutylist_test.lua` tracks quests against stand-ins for the game: stopping the game's tracker and keeping what's left see-through and click-through, turning Questie's tracker off and back on, names, kind icons and steps placed at the fitted pitches, the count moved to the end, done steps dimmed with a check, wrapping pushing the next quest down, width and text sizes, finished quests in full, by name or at the end, the quest-ready sound, hiding done steps, each order and this zone first, tracked, zone and whole-log quests, the quest cap, zone names, levels, tags and party counts, difficulty and count colors, dungeon and fight modes, the dungeon block (Duty Information, the game's name for the dungeon with or without Polestar, Polestar's own tracker stepping aside, each Bosses style: Progress's count with its bar filling from the left and changing at once, Every boss in order with ??? for the ones not reached and eight lines at most, By count switching between them, Last defeated's slide and switching away mid-slide, kills out of order, its geometry and rule, the dungeon's quests first whether tracked or not, Elapsed time from Polestar's start or its own with its ticker, leaving and coming back within the hour, the reset message and an hour away, Hide and Duty information off), no lasting highlight, tooltips, clicks to focus, untrack and open, Polestar's next step and the travel time asked only now and then, the background, key items and their secure buttons waiting out fights, samples while placing and in the side panel, centred in it (with and without Polestar, and the dungeon block's own sample), stepping aside for DaylightUI Quests without Questie, and Default; the controller cursor through its secure snippets (claiming HUD Select, the D-pad, A, X and B, the hand alone and its slide, the Switch and Leave sounds, letting the game's Focus UI have Back while a game window is up, stopping on each quest's name and each step, the quest's page in the quest log from a name or a step through the game's own buttons (the log's list in a fight, or when the log doesn't show the quest), stepping onto key items and using them, the quest menu, the context menu's size and dark band, Polestar's guide picker with its zone guide, suggestions, categories and guides, its dungeons (your level, all of them and raids, pick up, hand in, the way in, and Polestar's six-tab limit), one level back at a time, fights holding the order, leaving out the quest log and refusing guides, and giving the buttons back); then the quest progress line: claiming only the game's quest messages, the sound, the fade, time shown, replacing and stacking, objectives only, sound off, a picked color, the game's suppressed moments, and giving the lines back. `ownplate_test.lua` checks XIV Forever's own name over your head against stand-ins for the game: drawn by the plates' own code in the You group with your real HP, shields and heals (kept up by your own health events), at the nameplates' size, Height scaling the lift by the same share at every zoom, redrawn when you target yourself, lifted above the screen's centre by the zoom and the nameplates' Y offset, hidden in first person, on a flight path and in your own vehicle, redrawn for fights, and stepping aside for Game's name, Off and Default nameplates. `merchant_test.lua` visits merchants against stand-ins for the game: both settings off, greys sold a few at a time with each slot read again, non-grey items, greys with no value or no price yet, a bag set to ignore Sell Junk and greys Polestar says a quest needs left alone, waiting for the sales before the count, the repair paid from the sale, too little money, a merchant who doesn't repair, walking away mid-sale, and a merchant opening mid-sale. `papermap_test.lua` draws the paper maps against stand-ins for the game: the game's minimap kept without XIV Forever Maps, the paper minimap taking over where a zone has a map (the game's minimap see-through and off the screen, back in its place afterwards, the ring's place and size, quest icons and chevrons, the zoom running through from zone to world without a jump, only the detail tiles near you shown and placed one texel a line, the arrow, coordinates, Zoom and its limits), turning it off, and the game's minimap coming back with no position; then the map window: the painted world above the zones (going up a level, continents from afar and zones closer in, the place under the crosshair, waypoints and quests on it), opening on your zone at the whole-zone view, the header and its fourth line, both coordinates, the zone's name on the banner and a long name shrinking to fit, the detail tiles taking over as you zoom in, the zoom and pan limits, turning see-through while you move, closing with the same button, a zone without a map, and place and exit names (where the bake put them, their colours and two-ring edge, a nameless area skipped, an overlapping name hidden until zooming in makes room, above an upward arrow, under a sideways one and kept inside the map, five names at the whole-zone view and more on zooming in, Name every area, and the sizes), the sun's place by the clock, the letters' place, the Eorzean and Plain titles, quest pins and picking one (centred closer, its pin larger, another zone's map opening without your marker and staying, a quest without a paper map leaving it be, right-click home), the flight path's ends and rise, Fly to places settling on the quest and the wheel stopping it, quest areas from a stand-in QuestieDB (nearby spawns joined into one area, item drops through their creatures, finished objectives dropped), the Journal (docked right in its own window with the pair centred, your zone first, the Quests count and footer, zone bands, levels, the picked quest's gold band and objectives, the check box tracking and untracking, hovering, clicking, the quest menu, the left side, the wheel and scroll bar, scrolling the picked quest into view and turning it off), the buttons down the left (their settings and rings, the zoom slider and its limits, the padlock), the ▷ lists, the gold corner, fitting the screen, the minimap's cog menu, the controller (the mouse leaving the pad alone, every button and both sticks taken, the crosshair and hints, scrolling and LB zooming with the sticks, LB + RB setting and removing the map pin, the tools by D-pad, a fight giving everything back, aiming at a pin and settling onto it, A, the D-pad, the Journal's hand, moving handing everything back, Fade while moving, the wait after stopping and B closing), the Duty List clearing the minimap, Minimap size, and the server info bar (realm, a realm-less bar, LT clock and its place, the connection bars, both clocks on 24 hours, latency in numbers, the letter, Size and turning it off). `worldnames_test.lua` checks the game's world name font and your own name: the nameplates' lettering on load, a new Text font, Your name off handing the choice back, and Default nameplates restoring the game's font. `instanceplates_test.lua` enters and leaves dungeons and raids against stand-ins for the game: nothing changed in the open world, the group's and their pets' plates hidden by default and back on leaving, Names only with the Text font at the game's size and outline (waiting for a font that's still loading), Plain names hiding the plates for the game's own names and giving both back on leaving, Game's plates giving everything back, a change in a fight waiting, and XIV Forever's nameplates turned off. `jobgauge_test.lua` gains and loses combo points against stand-ins for the game. It checks:

- a rogue's Ninja gauge: dark at 0, lit left to right, and energy ticks leaving it alone;
- Ninja's kunai sliding in and out, the lilac sweep's slices, and the kunai pulse;
- Monk's white flash, streak and frame wash, the bloom at 5, the orbs' pulse at 5, and spent orbs fading orange;
- simple pips shrinking in, bursting out behind the frame, and pulsing at 5;
- no animation on a target swap, a form change or a new look;
- Monk's orbs filling clockwise;
- simple chevrons and diamonds with their tints and pitch, and circles in either color with their wider pitch;
- Pips taking the style's color in any shape, on the main gauge and the rows;
- Element Size and Transparency;
- the target bar row and the statuses' drop, at the default and a chosen Size and Gap;
- the nameplate row following the target's plate as a child of its HP gauge, its Size, its Gap from the drawn pips' edge, Left, Center and Right on the drawn pips' edges, and moving the plate's cast bar below it and back;
- the TP rows Under and Right, with the TP number moving, and the gap staying 3 px at any Size;
- each spot's own Look, and the v0.1.6 Limit Break bar switch carried over without overwriting a Look already picked;
- a druid's forms;
- the Limit Break bar: on the target bar and nameplate, on the nameplate as a child of the HP gauge, its stretched frame, cells and seams, the statuses' drop and Gap, the shared pulse, the spend flash, no flash on a target swap, and the pulse stopping when hidden;
- the Plain bar: under the target bar like its HP gauge and on the nameplate like its HP gauge (as a child of it), its cells, seams and colors for Ninja and Monk, Size setting its thickness, Gap, Width (from the target bar's left end, following the target bar's Length, and on the nameplate centered or at Alignment's end), the statuses' drop never going negative, and the pulse and spend flash;
- the sound at 5 points: By style, a chosen sound, Silent and Sounds off, and no sound staying at 5 or on a target already at 5;
- Sound per point, and Sound at 5 points taking over at 5;
- the preview;
- the side panel's sample;
- turning it off, and a warrior seeing nothing.
