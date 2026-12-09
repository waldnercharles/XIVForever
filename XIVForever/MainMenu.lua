local _, xiv = ...

local main = {}
xiv.MainMenu = main

main.HEARTHSTONE = 6948

local function shown(name)
    local frame = rawget(_G, name)
    return type(frame) == "table" and frame:IsShown()
end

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
    return C_Item.GetItemCount(main.HEARTHSTONE) > 0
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

main.CATEGORIES = {
    { label = "Character", items = {
        { key = "stance", label = "Stance", run = function() ToggleSheath() end,
            help = "Sheathe or draw your weapon." },
        { key = "sit", label = "Sit", binding = "SITORSTAND", closes = "SitStandOrDescendStart",
            help = "Sit down, or stand back up." },
        { key = "spellbook", label = "Spellbook", button = "SpellbookMicroButton",
            help = "View the spells and abilities you know, and place them on your hotbars." },
        { key = "talents", label = "Talents", button = "TalentMicroButton",
            help = "Choose your specialization and spend your talent points." },
        { key = "currency", label = "Currency", binding = "TOGGLECURRENCY", closes = "ToggleCharacter", can = hasCurrency,
            help = "Displays information on all currencies in your possession." },
        { key = "character", label = "Character", button = "CharacterMicroButton", home = true,
            help = "Displays vital information about your character, including attributes, equipped gear, titles and more." },
        { key = "bags", label = "Bags", target = global("MainMenuBarBackpackButton"),
            help = "Displays the items in your bags. From here, items can be used, equipped, sold or destroyed." },
        { key = "reputation", label = "Reputation", binding = "TOGGLECHARACTER2", closes = "ToggleCharacter",
            help = "Displays your standing with each faction." },
        { key = "pvpRank", label = "PvP", binding = "TOGGLECHARACTER4", closes = "ToggleCharacter",
            help = "Displays your PvP rank and honor." },
        { key = "collections", label = "Collections", button = "CollectionsMicroButton",
            help = "Displays the mounts, pets, toys and appearances you have collected." },
        { key = "pvpFlag", label = "Toggle PvP", macro = "/pvp",
            help = "Turn your PvP flag on or off." },
    } },
    { label = "Duty", items = {
        { key = "quests", label = "Quest Log", button = "QuestLogMicroButton", home = true,
            help = "Displays your current quests. From here, objectives can be tracked and quests abandoned." },
        { key = "groupFinder", label = "Group Finder", button = "LFDMicroButton",
            help = "Find a group for dungeons and other group content without having to gather one yourself." },
        { key = "adventureGuide", label = "Adventure Guide", button = "EJMicroButton", needs = "CanShowEncounterJournal",
            help = "Displays information on dungeons and raids, their bosses and the loot they drop." },
        { key = "calendar", label = "Calendar", macro = "/calendar",
            help = "Displays holidays, events and your scheduled raids." },
        { key = "guide", label = "Guide", needs = "Polestar", run = function() xiv.Addons.browseGuide() end,
            help = "Move through your Polestar guide with the controller. B gives the controller back." },
        { key = "chooseGuide", label = "Choose Guide", needs = "Polestar", run = function() xiv.Addons.chooseGuide() end,
            help = "Pick the Polestar guide to follow." },
    } },
    { label = "Logs", items = {
        { key = "professions", label = "Professions", button = "ProfessionMicroButton", home = true,
            help = "Displays your professions. From here, you can craft items and review your gathering skills." },
        { key = "legacy", label = "Legacy", button = "LegacyMicroButton",
            help = "Displays your Legacy challenges, reward track and Legacy tree." },
        { key = "achievements", label = "Achievements", button = "AchievementMicroButton",
            help = "Displays your achievements and statistics." },
        { key = "compareAchievements", label = "Compare Achievements", needs = "Achievements", can = comparable,
            run = function() xiv.Addons.compareAchievements() end,
            help = "Compare your achievements with your target's. Target another player first." },
    } },
    { label = "Travel", items = {
        { key = "map", label = "Map", target = minimap("ZoneTextButton"), home = true,
            help = "Opens the map of your current location." },
        { key = "hearthstone", label = "Hearthstone", item = main.HEARTHSTONE, can = hasHearthstone,
            help = "Instantly return to the inn you have set as your home." },
    } },
    { label = "Party", items = {
        { key = "partyMembers", label = "Party Members", macro = partyMembers, needs = "QuickJoinToastButton", home = true,
            help = "Displays a list of your party and raid members." },
        { key = "readyCheck", label = "Ready Check", macro = "/readycheck", can = leading,
            help = "Confirm the readiness of your party or raid members." },
        { key = "countdown", label = "Countdown", macro = "/countdown 10", can = inGroup,
            help = "Start a ten-second countdown visible to your party or raid members." },
    } },
    { label = "Social", items = {
        { key = "friends", label = "Friend List", target = global("QuickJoinToastButton"), home = true,
            help = "Displays a list of your friends. From here, you can whisper them or invite them to your group." },
        { key = "guild", label = "Guild & Communities", button = "GuildMicroButton",
            help = "Opens your guild and communities, where you can read news and chat with members." },
        { key = "housing", label = "Housing", button = "HousingMicroButton",
            help = "Opens the Housing interface, where you can view and manage your home." },
    } },
    { label = "System", items = {
        { key = "support", label = "Support", button = "HelpMicroButton",
            help = "Search for answers to frequently asked questions, report issues and contact customer support." },
        { key = "shop", label = "Shop", button = "StoreMicroButton",
            help = "Opens the in-game shop." },
        { key = "hotbarSettings", settings = 1, home = true,
            help = "Adjust the cross hotbar: how the triggers bring it up, its sets and how recast timers show." },
        { key = "controlSettings", settings = 2,
            help = "Adjust movement, camera, targeting and button configuration." },
        { key = "uiSettings", settings = 3,
            help = "Adjust fonts and colors, the target bars, party list, status effects, cast bar, damage numbers and banners." },
        { key = "nameplateSettings", settings = 4,
            help = "Adjust the names over units, the target arrow, the focus marker and the soft target ring." },
        { key = "hudLayout", settings = 5,
            help = "Move, resize and fade the cross hotbar, the bars, the party list and every other element." },
        { key = "soundSettings", settings = 6,
            help = "Choose the sounds for menus, alerts and big moments." },
        { key = "addonSettings", settings = 7,
            help = "Choose how XIV Forever works alongside DaylightUI, Masque and XIV Forever Menus." },
        { key = "editMode", label = "Edit Mode", macro = "/editmode", can = editMode,
            help = "Move and resize interface elements, and save them as layouts." },
        { key = "macros", label = "Macros", macro = "/macro",
            help = "Create and save macros to run several commands with a single button press." },
        { key = "clock", label = "Clock", target = global("TimeManagerClockButton"),
            help = "Displays the time, with an alarm and a stopwatch." },
        { key = "addons", label = "Addons", run = function() ShowUIPanel(AddonList) end,
            help = "Turn addons on or off for this character or all characters." },
        { key = "gameMenu", label = "Game Menu", binding = "TOGGLEGAMEMENU",
            help = "Opens the system menu, with options, addons and more." },
        { key = "logout", label = "Log Out", macro = logOut,
            help = "Log out and return to character selection. In an inn or city, you settle in for the night first." },
        { key = "quit", label = "Exit Game", macro = "/quit",
            help = "Log out and exit the game." },
    } },
}

function main.available(item)
    if item.needs and rawget(_G, item.needs) == nil then
        return false
    end
    if item.button then
        return shown(item.button)
    end
    if item.target then
        return item.target() ~= nil
    end
    return true
end

function main.enabled(item)
    if item.button then
        return rawget(_G, item.button):IsEnabled()
    end
    if item.can then
        return item.can() and true or false
    end
    return true
end

function main.secure(item)
    return item.button ~= nil or item.target ~= nil or item.macro ~= nil or item.item ~= nil or item.binding ~= nil
end

function main.clickTarget(item)
    if item.button then
        return rawget(_G, item.button)
    end
    return item.target and item.target()
end

function main.macroText(item)
    if type(item.macro) == "function" then
        return item.macro()
    end
    return item.macro
end

function main.home(category)
    for index, item in ipairs(category.items) do
        if item.home then
            return index
        end
    end
    return 1
end
