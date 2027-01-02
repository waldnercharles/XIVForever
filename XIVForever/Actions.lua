local _, xiv = ...

local tr = xiv.text

local actions = {}
xiv.Actions = actions

actions.HEARTHSTONE = 6948

actions.TABS = {
    { key = "movement", label = tr("Movement") },
    { key = "targeting", label = tr("Targeting") },
    { key = "shortcuts", label = tr("Shortcuts") },
    { key = "system", label = tr("System") },
    { key = "hotbar", label = tr("Hotbar") },
}

actions.SHAPES = {
    any = "any",
    hold = "hold",
    button = "button",
    key = "key",
    trigger = "trigger",
    stick = "stick",
}

local function global(name)
    return function()
        return rawget(_G, name)
    end
end

local function minimap(key)
    return function()
        local cluster = rawget(_G, "MinimapCluster")
        return cluster and cluster[key]
    end
end

local function inGroup()
    return IsInGroup()
end

local function leading()
    return IsInGroup() and (UnitIsGroupLeader("player") or UnitIsGroupAssistant("player"))
end

local function hasHearthstone()
    return C_Item.GetItemCount(actions.HEARTHSTONE) > 0
end

local function editMode()
    return EditModeManagerFrame:CanEnterEditMode()
end

local function logOut()
    return xiv.Sleep.logOutText()
end

local function hasCurrency()
    return C_CurrencyInfo.GetCurrencyListSize() > 0
end

local function comparable()
    return xiv.Addons.comparable()
end

local function cycle(text)
    return function()
        return xiv.Keybinds.cycle(text)
    end
end

local function point(kind)
    return function()
        return xiv.Keybinds.POINT[kind]
    end
end

actions.GAME_MAP = minimap("ZoneTextButton")

actions.LIST = {
    { key = "autoRun", tab = "movement", label = tr("Auto-run"), command = "TOGGLEAUTORUN",
        help = tr("Run forward until you press it again or move. On L1 alone, push the left stick while you hold L1 to start it. Out of combat, L1 also stops it once you let go of the stick.") },
    { key = "stance", tab = "movement", label = tr("Draw/Sheathe Weapon"), menu = tr("Stance"), run = function() ToggleSheath() end, command = "TOGGLESHEATH",
        help = tr("Sheathe or draw your weapon.") },
    { key = "stanceMount", tab = "movement", label = tr("Draw/Sheathe Weapon or Dismount"),
        macro = "/dismount [mounted]\n/stopmacro [mounted]\n/run ToggleSheath()",
        help = tr("Sheathe or draw your weapon. While mounted, get off your mount instead.") },
    { key = "sit", tab = "movement", label = tr("Sit"), binding = "SITORSTAND", mouse = "/sit", closes = "SitStandOrDescendStart",
        help = tr("Sit down, or stand back up.") },
    { key = "jump", tab = "movement", label = tr("Jump"), command = "JUMP",
        help = tr("Jump. Hold it to rise while you swim or fly.") },
    { key = "dismount", tab = "movement", label = tr("Dismount"), macro = "/dismount",
        help = tr("Get off your mount.") },
    { key = "follow", tab = "movement", label = tr("Follow Target"), command = "FOLLOWTARGET",
        help = tr("Follow the player you have targeted.") },
    { key = "zoom", tab = "movement", label = tr("Zoom Camera"), shape = actions.SHAPES.stick,
        help = tr("Push the stick up to zoom in and down to zoom out.") },
    { key = "lookBehind", tab = "movement", label = tr("Look Behind"), click = "XIVForeverLookBehind",
        help = tr("Turn the camera around while you hold it.") },
    { key = "centerCamera", tab = "movement", label = tr("Reset Camera Position"), command = "CENTERCAMERA",
        help = tr("Swing the camera back behind you.") },
    { key = "flipCamera", tab = "movement", label = tr("Flip Camera"), command = "FLIPCAMERAYAW",
        help = tr("Turn the camera around to face you.") },
    { key = "saveView", tab = "movement", label = tr("Save Camera Position"), command = "SAVEVIEW2",
        help = tr("Save the camera's current position.") },
    { key = "loadView", tab = "movement", label = tr("Return Camera to Saved Position"), command = "SETVIEW2",
        help = tr("Move the camera back to the position you saved.") },
    { key = "firstPerson", tab = "movement", label = tr("Toggle between 1st/3rd Person"), run = function() xiv.Keybinds.firstPerson() end,
        help = tr("Move the camera to your eyes, or back out to where it was.") },

    { key = "selectTarget", tab = "targeting", label = tr("Select Target/Confirm"), macro = point("both"),
        help = tr("Target the unit under the cursor, or your soft target. With a target, or something to use in front of you, talk, loot, use or attack.") },
    { key = "clearTarget", tab = "targeting", label = tr("Cancel Target"), macro = "/cleartarget",
        help = tr("Clear your target.") },
    { key = "point", tab = "targeting", label = tr("Target Under Cursor"), macro = point("both"),
        help = tr("Target the unit under the cursor, or your soft target.") },
    { key = "pointEnemy", tab = "targeting", label = tr("Target Enemy Under Cursor"), macro = point("enemy"),
        help = tr("Target the live enemy under the cursor, or your soft enemy.") },
    { key = "pointFriend", tab = "targeting", label = tr("Target Friend Under Cursor"), macro = point("friend"),
        help = tr("Target the friend under the cursor, or your soft friend. This includes dead friends, so you can resurrect them.") },
    { key = "nextEnemy", tab = "targeting", label = tr("Next Enemy"), macro = cycle("/targetenemy"),
        help = tr("Cycle through enemies, nearest first.") },
    { key = "prevEnemy", tab = "targeting", label = tr("Previous Enemy"), macro = cycle("/targetenemy 1"),
        help = tr("Cycle back through enemies, farthest first.") },
    { key = "enmityUp", tab = "targeting", label = tr("Cycle Up through Enmity List"), macro = "/targetenemy [combat] 1",
        help = tr("Step back through the enemies in the fight. Stay on enemies in the fight, under Control Settings, decides which ones count.") },
    { key = "enmityDown", tab = "targeting", label = tr("Cycle Down through Enmity List"), macro = "/targetenemy [combat]",
        help = tr("Step forward through the enemies in the fight. Stay on enemies in the fight, under Control Settings, decides which ones count.") },
    { key = "filterFriends", tab = "targeting", label = tr("Target Filter: Friends and NPCs"), click = "XIVForeverFilter_friends",
        help = tr("Cycle through friendly players and NPCs with D-pad left and right until you choose another filter.") },
    { key = "filterEnemies", tab = "targeting", label = tr("Target Filter: Enemies"), click = "XIVForeverFilter_enemies",
        help = tr("Cycle through enemies with D-pad left and right until you choose another filter.") },
    { key = "filterParty", tab = "targeting", label = tr("Target Filter: Party Members"), click = "XIVForeverFilter_party",
        help = tr("Cycle through your party members with D-pad left and right until you choose another filter.") },
    { key = "filterPlayers", tab = "targeting", label = tr("Target Filter: Players"), click = "XIVForeverFilter_players",
        help = tr("Cycle through friendly players with D-pad left and right until you choose another filter.") },
    { key = "filterAll", tab = "targeting", label = tr("Target Filter: All"), click = "XIVForeverFilter_all",
        help = tr("Cycle through the enemies, then the friends, with D-pad left and right until you choose another filter.") },
    { key = "navUp", tab = "targeting", label = tr("Party List Up"), pad = "NAV_UP", shape = actions.SHAPES.button,
        help = tr("Cycle up through the party list. With the Healer D-pad, move to the frame above.") },
    { key = "navDown", tab = "targeting", label = tr("Party List Down"), pad = "NAV_DOWN", shape = actions.SHAPES.button,
        help = tr("Cycle down through the party list. With the Healer D-pad, move to the frame below.") },
    { key = "navLeft", tab = "targeting", label = tr("Target Cursor Left"), pad = "NAV_LEFT", shape = actions.SHAPES.button,
        help = tr("Cycle back through enemies. With the Healer D-pad, move to the frame on the left.") },
    { key = "navRight", tab = "targeting", label = tr("Target Cursor Right"), pad = "NAV_RIGHT", shape = actions.SHAPES.button,
        help = tr("Cycle forward through enemies. With the Healer D-pad, move to the frame on the right.") },
    { key = "navMod", tab = "targeting", label = tr("Cycle through Alliance List"), pad = "NAV_MOD", shape = actions.SHAPES.hold,
        help = tr("Hold it in a raid and press Target Cursor Left or Right to cycle through the other groups.") },
    { key = "navConfirm", tab = "targeting", label = tr("Confirm Target Circle"), pad = "NAV_CONFIRM", shape = actions.SHAPES.button,
        help = tr("Target the party member in the target circle. Without a target circle, the button keeps its usual function.") },
    { key = "navCancel", tab = "targeting", label = tr("Clear Target Circle"), pad = "NAV_CANCEL", shape = actions.SHAPES.button,
        help = tr("Clear the target circle. Without a target circle, the button keeps its usual function.") },
    { key = "navNext", tab = "targeting", label = tr("Flick to Next Enemy"), pad = "NAV_NEXT", shape = actions.SHAPES.button,
        help = tr("Flick the stick to cycle forward through enemies with the Healer D-pad.") },
    { key = "navPrev", tab = "targeting", label = tr("Flick to Previous Enemy"), pad = "NAV_PREV", shape = actions.SHAPES.button,
        help = tr("Flick the stick to cycle back through enemies with the Healer D-pad.") },
    { key = "assist", tab = "targeting", label = tr("Assist Target"), command = "ASSISTTARGET", tap = "/assist",
        help = tr("Target your target's target.") },
    { key = "setFocus", tab = "targeting", label = tr("Set Focus Target"), macro = "/focus",
        help = tr("Make your target your focus target.") },
    { key = "targetFocus", tab = "targeting", label = tr("Target Focus Target"), macro = "/target focus",
        help = tr("Target your focus target.") },
    { key = "targetSelf", tab = "targeting", label = tr("Target Self"), macro = "/target player",
        help = tr("Target yourself.") },
    { key = "targetPet", tab = "targeting", label = tr("Target Pet"), macro = "/target pet",
        help = tr("Target your pet.") },
    { key = "lastTarget", tab = "targeting", label = tr("Target Last Target"), macro = "/targetlasttarget",
        help = tr("Target what you had targeted before.") },
    { key = "lastEnemy", tab = "targeting", label = tr("Target Last Enemy"), macro = "/targetlastenemy",
        help = tr("Target the last enemy you had targeted.") },
    { key = "nearestFriend", tab = "targeting", label = tr("Target Nearest Friend"), macro = "/targetfriend",
        help = tr("Target the nearest friendly unit.") },
    { key = "interact", tab = "targeting", label = tr("Interact with Target"), command = "INTERACTTARGET",
        help = tr("Talk to, loot or use what you have targeted.") },
    { key = "ping", tab = "targeting", label = tr("Ping"), command = "TOGGLEPINGSYSTEM",
        help = tr("Mark a unit or a spot for your group, as WoW's ping button does.") },

    { key = "character", tab = "shortcuts", label = tr("Character"), button = "CharacterMicroButton", command = "TOGGLECHARACTER0",
        help = tr("View your attributes, equipped gear, titles and more.") },
    { key = "bags", tab = "shortcuts", label = tr("Bags"), target = global("MainMenuBarBackpackButton"), command = "OPENALLBAGS",
        help = tr("View the items in your bags. Use, equip, sell or destroy them from here.") },
    { key = "currency", tab = "shortcuts", label = tr("Currency"), binding = "TOGGLECURRENCY", closes = "ToggleCharacter", can = hasCurrency,
        help = tr("View all the currencies you have.") },
    { key = "reputation", tab = "shortcuts", label = tr("Reputation"), binding = "TOGGLECHARACTER2", closes = "ToggleCharacter",
        help = tr("View your standing with each faction.") },
    { key = "pvpRank", tab = "shortcuts", label = tr("PvP"), binding = "TOGGLECHARACTER4", closes = "ToggleCharacter",
        help = tr("View your PvP rank and honor.") },
    { key = "collections", tab = "shortcuts", label = tr("Collections"), button = "CollectionsMicroButton",
        help = tr("View the mounts, pets, toys and appearances you have collected.") },
    { key = "pvpFlag", tab = "shortcuts", label = tr("Toggle PvP"), macro = "/pvp",
        help = tr("Turn your PvP flag on or off.") },
    { key = "spellbook", tab = "shortcuts", label = tr("Spellbook"), button = "SpellbookMicroButton", command = "TOGGLESPELLBOOK",
        help = tr("View the spells and abilities you know, and place them on your hotbars.") },
    { key = "talents", tab = "shortcuts", label = tr("Talents"), button = "TalentMicroButton", command = "TOGGLETALENTS",
        help = tr("Choose your specialization and spend your talent points.") },
    { key = "quests", tab = "shortcuts", label = tr("Quest Log"), button = "QuestLogMicroButton",
        help = tr("View your current quests. Track or abandon them from here.") },
    { key = "groupFinder", tab = "shortcuts", label = tr("Group Finder"), button = "LFDMicroButton", command = "TOGGLEGROUPFINDER",
        help = tr("Find a group for dungeons and other group content without having to gather one yourself.") },
    { key = "adventureGuide", tab = "shortcuts", label = tr("Adventure Guide"), button = "EJMicroButton", needs = "CanShowEncounterJournal",
        help = tr("View the dungeons and raids, their bosses and the loot they drop.") },
    { key = "calendar", tab = "shortcuts", label = tr("Calendar"), macro = "/calendar",
        help = tr("View holidays, events and your scheduled raids.") },
    { key = "guide", tab = "shortcuts", label = tr("Guide"), needs = "Polestar", run = function() xiv.Addons.browseGuide() end,
        help = tr("Move through your Polestar guide with the controller. B gives the controller back.") },
    { key = "chooseGuide", tab = "shortcuts", label = tr("Choose Guide"), needs = "Polestar", run = function() xiv.Addons.chooseGuide() end,
        help = tr("Pick the Polestar guide to follow.") },
    { key = "professions", tab = "shortcuts", label = tr("Professions"), button = "ProfessionMicroButton", command = "TOGGLEPROFESSIONBOOK",
        help = tr("View your professions, craft items and review your gathering skills.") },
    { key = "legacy", tab = "shortcuts", label = tr("Legacy"), button = "LegacyMicroButton",
        help = tr("View your Legacy challenges, reward track and Legacy tree.") },
    { key = "achievements", tab = "shortcuts", label = tr("Achievements"), button = "AchievementMicroButton",
        help = tr("View your achievements and statistics.") },
    { key = "compareAchievements", tab = "shortcuts", label = tr("Compare Achievements"), needs = "Achievements", can = comparable,
        run = function() xiv.Addons.compareAchievements() end,
        help = tr("Compare your achievements with your target's. Target another player first.") },
    { key = "map", tab = "shortcuts", label = tr("Map"), target = actions.GAME_MAP, command = "TOGGLEWORLDMAP",
        help = tr("Open the map of your current location.") },
    { key = "minimapMenu", tab = "shortcuts", label = tr("Minimap Menu"), needs = "XIVForeverMaps", can = function() return xiv.Minimap.canOpenMenu() end,
        run = function() xiv.Minimap.openMenu(true) end,
        help = tr("Open the minimap's menu, with tracking, the calendar, the clock and your addons' minimap buttons.") },
    { key = "hearthstone", tab = "shortcuts", label = tr("Hearthstone"), item = actions.HEARTHSTONE, can = hasHearthstone,
        help = tr("Return to the inn you have set as your home.") },
    { key = "partyMembers", tab = "shortcuts", label = tr("Party Members"), binding = "TOGGLERAIDTAB", mouse = "/raidinfo", closes = "ToggleRaidFrame",
        help = tr("View your party and raid members.") },
    { key = "readyCheck", tab = "shortcuts", label = tr("Ready Check"), macro = "/readycheck", can = leading,
        help = tr("Check whether your party or raid members are ready.") },
    { key = "countdown", tab = "shortcuts", label = tr("Countdown"), macro = "/countdown 10", can = inGroup,
        help = tr("Start a ten-second countdown visible to your party or raid members.") },
    { key = "friends", tab = "shortcuts", label = tr("Friend List"), target = global("QuickJoinToastButton"), command = "TOGGLEFRIENDSTAB",
        help = tr("View your friends. Whisper them or invite them to your group from here.") },
    { key = "playerSearch", tab = "shortcuts", label = tr("Player Search"), binding = "TOGGLEWHOTAB", mouse = "/who", closes = "LFGVanilla_ToggleFrame",
        addon = "Blizzard_GroupFinder_VanillaStyle", needs = "LFGVanilla_ToggleFrame",
        help = tr("Look for other players by name, level, class or zone.") },
    { key = "guild", tab = "shortcuts", label = tr("Guild & Communities"), button = "GuildMicroButton",
        help = tr("Open your guild and communities to read news and chat with members.") },
    { key = "housing", tab = "shortcuts", label = tr("Housing"), button = "HousingMicroButton",
        help = tr("View and manage your home.") },
    { key = "mainMenu", tab = "shortcuts", label = tr("Open Main Menu"), pad = "MENU", shape = actions.SHAPES.key,
        help = tr("Open the main menu. In combat, WoW's menu opens instead.") },
    { key = "hudSelect", tab = "shortcuts", label = tr("HUD Select"), pad = "HUD", shape = actions.SHAPES.button,
        help = tr("Put the cursor on the Duty List.") },
    { key = "radialMenu", tab = "shortcuts", label = tr("Radial Menu"), command = "OPENRADIAL",
        help = tr("Open WoW's radial menu.") },

    { key = "support", tab = "system", label = tr("Support"), button = "HelpMicroButton",
        help = tr("Search for answers to frequently asked questions, report issues and contact customer support.") },
    { key = "shop", tab = "system", label = tr("Shop"), button = "StoreMicroButton",
        help = tr("Open the in-game shop.") },
    { key = "settings", tab = "system", label = tr("XIV Forever Settings"), settings = true,
        help = tr("Adjust the controls, the interface, nameplates, hotbars, sounds and gamepad buttons.") },
    { key = "keybind", tab = "system", label = tr("Keybind"), settings = tr("Keybind"),
        help = tr("Choose the buttons and keys for each action.") },
    { key = "hudLayout", tab = "system", label = tr("HUD Layout"), settings = tr("HUD Layout"),
        help = tr("Move, resize and fade the cross hotbar, the bars, the party list and every other element.") },
    { key = "editMode", tab = "system", label = tr("Edit Mode"), macro = "/editmode", can = editMode,
        help = tr("Move and resize interface elements, and save them as layouts.") },
    { key = "macros", tab = "system", label = tr("Macros"), macro = "/macro",
        help = tr("Create and save macros to run several commands with a single button press.") },
    { key = "clock", tab = "system", label = tr("Clock"), target = global("TimeManagerClockButton"),
        help = tr("View the time, and set an alarm or a stopwatch.") },
    { key = "addons", tab = "system", label = tr("Addons"), run = function() ShowUIPanel(AddonList) end,
        help = tr("Turn addons on or off for this character or all characters.") },
    { key = "gameMenu", tab = "system", label = tr("Game Menu"), binding = "TOGGLEGAMEMENU",
        help = tr("Open the system menu, with options, addons and more.") },
    { key = "logout", tab = "system", label = tr("Log Out"), macro = logOut,
        help = tr("Log out and return to character selection. In an inn or city, you lie down for the night first.") },
    { key = "quit", tab = "system", label = tr("Exit Game"), macro = "/quit",
        help = tr("Log out and exit the game.") },
    { key = "hideUI", tab = "system", label = tr("Hide Interface"), command = "TOGGLEUI",
        help = tr("Hide or show the whole interface.") },
    { key = "screenshot", tab = "system", label = tr("Take Screenshot"), command = "SCREENSHOT",
        help = tr("Save a picture of the screen.") },
    { key = "chat", tab = "system", label = tr("Open Chat"), command = "OPENCHAT",
        help = tr("Start typing in chat.") },
    { key = "reply", tab = "system", label = tr("Reply"), command = "REPLY",
        help = tr("Answer the last whisper.") },
    { key = "mute", tab = "system", label = tr("Toggle Sound"), command = "TOGGLESOUND",
        help = tr("Turn the game's sound off or on.") },

    { key = "xhbLeft", tab = "hotbar", required = true, label = tr("Highlight Left Hotbar"), pad = "LEFT_TRIGGER", shape = actions.SHAPES.hold,
        help = tr("Show the left side of the cross hotbar.") },
    { key = "xhbRight", tab = "hotbar", required = true, label = tr("Highlight Right Hotbar"), pad = "RIGHT_TRIGGER", shape = actions.SHAPES.hold,
        help = tr("Show the right side of the cross hotbar.") },
    { key = "setPick", tab = "hotbar", label = tr("Change Hotbar Set"), pad = "SET_KEY", shape = actions.SHAPES.hold,
        help = tr("Hold it and press a button to choose a set.") },
    { key = "setNext", tab = "hotbar", label = tr("Next Hotbar Set"), click = "XIVForeverSetNext",
        help = tr("Switch to your next set. On the Change Hotbar Set button, tap for the next set, or hold to choose one.") },
    { key = "setPrev", tab = "hotbar", label = tr("Previous Hotbar Set"), click = "XIVForeverSetPrev",
        help = tr("Switch to your previous set.") },
    { key = "dutyAction", tab = "hotbar", label = tr("Duty Action"), pad = "DUTY_KEY", shape = actions.SHAPES.trigger,
        help = tr("Use the extra action while you hold a trigger.") },
    { key = "editHotbar", tab = "hotbar", label = tr("Edit Hotbar"), pad = "EDIT_KEY", shape = actions.SHAPES.trigger,
        help = tr("Start or end edit mode while you hold a trigger.") },
}

actions.byKey = {}
for _, action in ipairs(actions.LIST) do
    assert(actions.byKey[action.key] == nil, action.key)
    actions.byKey[action.key] = action
end

function actions.get(key)
    local action = actions.byKey[key]
    assert(action, key)
    return action
end

function actions.macroText(action)
    if type(action.macro) == "function" then
        return action.macro()
    end
    return action.macro
end
