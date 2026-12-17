local _, xiv = ...

local actions = {}
xiv.Actions = actions

actions.HEARTHSTONE = 6948

actions.TABS = {
    { key = "movement", label = "Movement" },
    { key = "targeting", label = "Targeting" },
    { key = "shortcuts", label = "Shortcuts" },
    { key = "system", label = "System" },
    { key = "hotbar", label = "Hotbar" },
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

local function partyMembers()
    if FriendsFrame:IsShown() then
        return "/click FriendsFrameTab3"
    end
    return "/click QuickJoinToastButton\n/click FriendsFrameTab3"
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

actions.LIST = {
    { key = "autoRun", tab = "movement", label = "Auto-run", command = "TOGGLEAUTORUN",
        help = "Run forward until you press it again or move. On L1 alone, L1 starts it while you push the left stick, and so does pushing the stick while you hold L1; standing still, L1 keeps its other uses. Out of a fight, L1 also stops it." },
    { key = "stance", tab = "movement", label = "Draw/Sheathe Weapon", menu = "Stance", run = function() ToggleSheath() end, command = "TOGGLESHEATH",
        help = "Sheathe or draw your weapon." },
    { key = "stanceMount", tab = "movement", label = "Draw/Sheathe Weapon or Dismount",
        macro = "/dismount [mounted]\n/stopmacro [mounted]\n/run ToggleSheath()",
        help = "Sheathe or draw your weapon. While mounted, get off your mount instead." },
    { key = "sit", tab = "movement", label = "Sit", binding = "SITORSTAND", mouse = "/sit", closes = "SitStandOrDescendStart",
        help = "Sit down, or stand back up." },
    { key = "jump", tab = "movement", label = "Jump", command = "JUMP",
        help = "Jump. Swimming or flying, rise while you hold it." },
    { key = "dismount", tab = "movement", label = "Dismount", macro = "/dismount",
        help = "Get off your mount." },
    { key = "follow", tab = "movement", label = "Follow Target", command = "FOLLOWTARGET",
        help = "Follow the player you have targeted." },
    { key = "zoom", tab = "movement", label = "Zoom Camera", shape = actions.SHAPES.stick,
        help = "Push the stick up to zoom in and down to zoom out." },
    { key = "lookBehind", tab = "movement", label = "Look Behind", click = "XIVForeverLookBehind",
        help = "Turn the camera around while you hold it." },
    { key = "centerCamera", tab = "movement", label = "Reset Camera Position", command = "CENTERCAMERA",
        help = "Swing the camera back behind you." },
    { key = "flipCamera", tab = "movement", label = "Flip Camera", command = "FLIPCAMERAYAW",
        help = "Turn the camera around to face you." },
    { key = "saveView", tab = "movement", label = "Save Camera Position", command = "SAVEVIEW2",
        help = "Remember where the camera is." },
    { key = "loadView", tab = "movement", label = "Return Camera to Saved Position", command = "SETVIEW2",
        help = "Move the camera back to the position you saved." },
    { key = "firstPerson", tab = "movement", label = "Toggle between 1st/3rd Person", run = function() xiv.Keybinds.firstPerson() end,
        help = "Move the camera into your eyes, or back out to where it was." },

    { key = "selectTarget", tab = "targeting", label = "Select Target/Confirm", macro = point("both"),
        help = "With nothing targeted, targets the unit under the cursor or your soft target. With a target, or something to use in front of you, acts on it: talk, loot, use or attack." },
    { key = "clearTarget", tab = "targeting", label = "Cancel Target", macro = "/cleartarget",
        help = "Drops your target." },
    { key = "point", tab = "targeting", label = "Target Under Cursor", macro = point("both"),
        help = "Target the unit under the cursor, or your soft target." },
    { key = "pointEnemy", tab = "targeting", label = "Target Enemy Under Cursor", macro = point("enemy"),
        help = "Target the live enemy under the cursor, or your soft enemy." },
    { key = "pointFriend", tab = "targeting", label = "Target Friend Under Cursor", macro = point("friend"),
        help = "Target the friend under the cursor, or your soft friend. Dead friends too, so you can resurrect them." },
    { key = "nextEnemy", tab = "targeting", label = "Next Enemy", macro = cycle("/targetenemy"),
        help = "Cycle through enemies, nearest first." },
    { key = "prevEnemy", tab = "targeting", label = "Previous Enemy", macro = cycle("/targetenemy 1"),
        help = "Cycle back through enemies, farthest first." },
    { key = "enmityUp", tab = "targeting", label = "Cycle Up through Enmity List", macro = "/targetenemy [combat] 1",
        help = "In a fight, steps back through the enemies in it. Stay on enemies in the fight, under Control Settings, decides which count. Out of a fight, does nothing." },
    { key = "enmityDown", tab = "targeting", label = "Cycle Down through Enmity List", macro = "/targetenemy [combat]",
        help = "In a fight, steps on through the enemies in it. Stay on enemies in the fight, under Control Settings, decides which count. Out of a fight, does nothing." },
    { key = "filterFriends", tab = "targeting", label = "Target Filter: Friends and NPCs", click = "XIVForeverFilter_friends",
        help = "D-pad left and right cycle friendly players and NPCs until you choose another filter." },
    { key = "filterEnemies", tab = "targeting", label = "Target Filter: Enemies", click = "XIVForeverFilter_enemies",
        help = "D-pad left and right cycle enemies, as they do to begin with." },
    { key = "filterParty", tab = "targeting", label = "Target Filter: Party Members", click = "XIVForeverFilter_party",
        help = "D-pad left and right cycle your party members until you choose another filter." },
    { key = "filterPlayers", tab = "targeting", label = "Target Filter: Players", click = "XIVForeverFilter_players",
        help = "D-pad left and right cycle friendly players until you choose another filter." },
    { key = "navUp", tab = "targeting", label = "Party List Up", pad = "NAV_UP", shape = actions.SHAPES.button,
        help = "Cycles up through the party list. With the Healer D-pad, moves to the frame above." },
    { key = "navDown", tab = "targeting", label = "Party List Down", pad = "NAV_DOWN", shape = actions.SHAPES.button,
        help = "Cycles down through the party list. With the Healer D-pad, moves to the frame below." },
    { key = "navLeft", tab = "targeting", label = "Target Cursor Left", pad = "NAV_LEFT", shape = actions.SHAPES.button,
        help = "Cycles back through enemies. With the Healer D-pad, moves to the frame on the left." },
    { key = "navRight", tab = "targeting", label = "Target Cursor Right", pad = "NAV_RIGHT", shape = actions.SHAPES.button,
        help = "Cycles forward through enemies. With the Healer D-pad, moves to the frame on the right." },
    { key = "navMod", tab = "targeting", label = "Cycle through Alliance List", pad = "NAV_MOD", shape = actions.SHAPES.hold,
        help = "In a raid, hold it and press Target Cursor Left or Right to cycle through the other groups." },
    { key = "navConfirm", tab = "targeting", label = "Confirm Target Circle", pad = "NAV_CONFIRM", shape = actions.SHAPES.button,
        help = "Makes the party member in the target circle your target. Otherwise the button does its usual job." },
    { key = "navCancel", tab = "targeting", label = "Clear Target Circle", pad = "NAV_CANCEL", shape = actions.SHAPES.button,
        help = "Clears the target circle. Otherwise the button does its usual job." },
    { key = "navNext", tab = "targeting", label = "Flick to Next Enemy", pad = "NAV_NEXT", shape = actions.SHAPES.button,
        help = "With the Healer D-pad, a quick flick cycles forward through enemies." },
    { key = "navPrev", tab = "targeting", label = "Flick to Previous Enemy", pad = "NAV_PREV", shape = actions.SHAPES.button,
        help = "With the Healer D-pad, a quick flick cycles back through enemies." },
    { key = "assist", tab = "targeting", label = "Assist Target", command = "ASSISTTARGET", tap = "/assist",
        help = "Target your target's target." },
    { key = "setFocus", tab = "targeting", label = "Set Focus Target", macro = "/focus",
        help = "Make your target your focus target." },
    { key = "targetFocus", tab = "targeting", label = "Target Focus Target", macro = "/target focus",
        help = "Target your focus target." },
    { key = "targetSelf", tab = "targeting", label = "Target Self", macro = "/target player",
        help = "Target yourself." },
    { key = "targetPet", tab = "targeting", label = "Target Pet", macro = "/target pet",
        help = "Target your pet." },
    { key = "lastTarget", tab = "targeting", label = "Target Last Target", macro = "/targetlasttarget",
        help = "Target what you had targeted before." },
    { key = "lastEnemy", tab = "targeting", label = "Target Last Enemy", macro = "/targetlastenemy",
        help = "Target the last enemy you had targeted." },
    { key = "nearestFriend", tab = "targeting", label = "Target Nearest Friend", macro = "/targetfriend",
        help = "Target the nearest friendly unit." },
    { key = "interact", tab = "targeting", label = "Interact with Target", command = "INTERACTTARGET",
        help = "Talk to, loot or use what you have targeted." },
    { key = "ping", tab = "targeting", label = "Ping", command = "TOGGLEPINGSYSTEM",
        help = "Mark a unit or a spot for your group, as the game's own ping button does." },

    { key = "character", tab = "shortcuts", label = "Character", button = "CharacterMicroButton", command = "TOGGLECHARACTER0",
        help = "Displays vital information about your character, including attributes, equipped gear, titles and more." },
    { key = "bags", tab = "shortcuts", label = "Bags", target = global("MainMenuBarBackpackButton"), command = "OPENALLBAGS",
        help = "Displays the items in your bags. From here, items can be used, equipped, sold or destroyed." },
    { key = "currency", tab = "shortcuts", label = "Currency", binding = "TOGGLECURRENCY", closes = "ToggleCharacter", can = hasCurrency,
        help = "Displays information on all currencies in your possession." },
    { key = "reputation", tab = "shortcuts", label = "Reputation", binding = "TOGGLECHARACTER2", closes = "ToggleCharacter",
        help = "Displays your standing with each faction." },
    { key = "pvpRank", tab = "shortcuts", label = "PvP", binding = "TOGGLECHARACTER4", closes = "ToggleCharacter",
        help = "Displays your PvP rank and honor." },
    { key = "collections", tab = "shortcuts", label = "Collections", button = "CollectionsMicroButton",
        help = "Displays the mounts, pets, toys and appearances you have collected." },
    { key = "pvpFlag", tab = "shortcuts", label = "Toggle PvP", macro = "/pvp",
        help = "Turn your PvP flag on or off." },
    { key = "spellbook", tab = "shortcuts", label = "Spellbook", button = "SpellbookMicroButton", command = "TOGGLESPELLBOOK",
        help = "View the spells and abilities you know, and place them on your hotbars." },
    { key = "talents", tab = "shortcuts", label = "Talents", button = "TalentMicroButton", command = "TOGGLETALENTS",
        help = "Choose your specialization and spend your talent points." },
    { key = "quests", tab = "shortcuts", label = "Quest Log", button = "QuestLogMicroButton",
        help = "Displays your current quests. From here, objectives can be tracked and quests abandoned." },
    { key = "groupFinder", tab = "shortcuts", label = "Group Finder", button = "LFDMicroButton", command = "TOGGLEGROUPFINDER",
        help = "Find a group for dungeons and other group content without having to gather one yourself." },
    { key = "adventureGuide", tab = "shortcuts", label = "Adventure Guide", button = "EJMicroButton", needs = "CanShowEncounterJournal",
        help = "Displays information on dungeons and raids, their bosses and the loot they drop." },
    { key = "calendar", tab = "shortcuts", label = "Calendar", macro = "/calendar",
        help = "Displays holidays, events and your scheduled raids." },
    { key = "guide", tab = "shortcuts", label = "Guide", needs = "Polestar", run = function() xiv.Addons.browseGuide() end,
        help = "Move through your Polestar guide with the controller. B gives the controller back." },
    { key = "chooseGuide", tab = "shortcuts", label = "Choose Guide", needs = "Polestar", run = function() xiv.Addons.chooseGuide() end,
        help = "Pick the Polestar guide to follow." },
    { key = "professions", tab = "shortcuts", label = "Professions", button = "ProfessionMicroButton", command = "TOGGLEPROFESSIONBOOK",
        help = "Displays your professions. From here, you can craft items and review your gathering skills." },
    { key = "legacy", tab = "shortcuts", label = "Legacy", button = "LegacyMicroButton",
        help = "Displays your Legacy challenges, reward track and Legacy tree." },
    { key = "achievements", tab = "shortcuts", label = "Achievements", button = "AchievementMicroButton",
        help = "Displays your achievements and statistics." },
    { key = "compareAchievements", tab = "shortcuts", label = "Compare Achievements", needs = "Achievements", can = comparable,
        run = function() xiv.Addons.compareAchievements() end,
        help = "Compare your achievements with your target's. Target another player first." },
    { key = "map", tab = "shortcuts", label = "Map", target = minimap("ZoneTextButton"), command = "TOGGLEWORLDMAP",
        help = "Opens the map of your current location." },
    { key = "hearthstone", tab = "shortcuts", label = "Hearthstone", item = actions.HEARTHSTONE, can = hasHearthstone,
        help = "Instantly return to the inn you have set as your home." },
    { key = "partyMembers", tab = "shortcuts", label = "Party Members", macro = partyMembers, needs = "QuickJoinToastButton",
        help = "Displays a list of your party and raid members." },
    { key = "readyCheck", tab = "shortcuts", label = "Ready Check", macro = "/readycheck", can = leading,
        help = "Confirm the readiness of your party or raid members." },
    { key = "countdown", tab = "shortcuts", label = "Countdown", macro = "/countdown 10", can = inGroup,
        help = "Start a ten-second countdown visible to your party or raid members." },
    { key = "friends", tab = "shortcuts", label = "Friend List", target = global("QuickJoinToastButton"), command = "TOGGLEFRIENDSTAB",
        help = "Displays a list of your friends. From here, you can whisper them or invite them to your group." },
    { key = "guild", tab = "shortcuts", label = "Guild & Communities", button = "GuildMicroButton",
        help = "Opens your guild and communities, where you can read news and chat with members." },
    { key = "housing", tab = "shortcuts", label = "Housing", button = "HousingMicroButton",
        help = "Opens the Housing interface, where you can view and manage your home." },
    { key = "mainMenu", tab = "shortcuts", label = "Open Main Menu", pad = "MENU", shape = actions.SHAPES.key,
        help = "Opens the main menu. In a fight, the game's own menu opens instead." },
    { key = "hudSelect", tab = "shortcuts", label = "HUD Select", pad = "HUD", shape = actions.SHAPES.button,
        help = "Puts the cursor on the Duty List." },
    { key = "radialMenu", tab = "shortcuts", label = "Radial Menu", command = "OPENRADIAL",
        help = "Opens the game's radial menu." },

    { key = "support", tab = "system", label = "Support", button = "HelpMicroButton",
        help = "Search for answers to frequently asked questions, report issues and contact customer support." },
    { key = "shop", tab = "system", label = "Shop", button = "StoreMicroButton",
        help = "Opens the in-game shop." },
    { key = "settings", tab = "system", label = "XIV Forever Settings", settings = true,
        help = "Adjust the controls, the interface, nameplates, hotbars, sounds and gamepad buttons." },
    { key = "keybind", tab = "system", label = "Keybind", settings = "Keybind",
        help = "Choose the buttons and keys for each action." },
    { key = "hudLayout", tab = "system", label = "HUD Layout", settings = "HUD Layout",
        help = "Move, resize and fade the cross hotbar, the bars, the party list and every other element." },
    { key = "editMode", tab = "system", label = "Edit Mode", macro = "/editmode", can = editMode,
        help = "Move and resize interface elements, and save them as layouts." },
    { key = "macros", tab = "system", label = "Macros", macro = "/macro",
        help = "Create and save macros to run several commands with a single button press." },
    { key = "clock", tab = "system", label = "Clock", target = global("TimeManagerClockButton"),
        help = "Displays the time, with an alarm and a stopwatch." },
    { key = "addons", tab = "system", label = "Addons", run = function() ShowUIPanel(AddonList) end,
        help = "Turn addons on or off for this character or all characters." },
    { key = "gameMenu", tab = "system", label = "Game Menu", binding = "TOGGLEGAMEMENU",
        help = "Opens the system menu, with options, addons and more." },
    { key = "logout", tab = "system", label = "Log Out", macro = logOut,
        help = "Log out and return to character selection. In an inn or city, you settle in for the night first." },
    { key = "quit", tab = "system", label = "Exit Game", macro = "/quit",
        help = "Log out and exit the game." },
    { key = "hideUI", tab = "system", label = "Hide Interface", command = "TOGGLEUI",
        help = "Hide or show the whole interface." },
    { key = "screenshot", tab = "system", label = "Take Screenshot", command = "SCREENSHOT",
        help = "Save a picture of the screen." },
    { key = "chat", tab = "system", label = "Open Chat", command = "OPENCHAT",
        help = "Start typing in chat." },
    { key = "reply", tab = "system", label = "Reply", command = "REPLY",
        help = "Answer the last whisper." },
    { key = "mute", tab = "system", label = "Toggle Sound", command = "TOGGLESOUND",
        help = "Turn the game's sound off or on." },

    { key = "xhbLeft", tab = "hotbar", required = true, label = "Highlight Left Hotbar", pad = "LEFT_TRIGGER", shape = actions.SHAPES.hold,
        help = "Brings up the left side of the cross hotbar." },
    { key = "xhbRight", tab = "hotbar", required = true, label = "Highlight Right Hotbar", pad = "RIGHT_TRIGGER", shape = actions.SHAPES.hold,
        help = "Brings up the right side of the cross hotbar." },
    { key = "setPick", tab = "hotbar", label = "Change Hotbar Set", pad = "SET_KEY", shape = actions.SHAPES.hold,
        help = "Hold and press a button to pick a set." },
    { key = "setNext", tab = "hotbar", label = "Next Hotbar Set", click = "XIVForeverSetNext",
        help = "Step to your next set. On the Change Hotbar Set button, a tap does it and a hold still picks a set." },
    { key = "setPrev", tab = "hotbar", label = "Previous Hotbar Set", click = "XIVForeverSetPrev",
        help = "Step back to your previous set." },
    { key = "dutyAction", tab = "hotbar", label = "Duty Action", pad = "DUTY_KEY", shape = actions.SHAPES.trigger,
        help = "While you hold a trigger, uses the extra action." },
    { key = "editHotbar", tab = "hotbar", label = "Edit Hotbar", pad = "EDIT_KEY", shape = actions.SHAPES.trigger,
        help = "While you hold a trigger, starts or ends edit mode." },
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
