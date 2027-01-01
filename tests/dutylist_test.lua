local dir = arg[1]
local failed = false
local now = 100
local timers = {}
local combat = false
local fighting = false
local inInstance = false
local zoneText = "Elwynn Forest"
local shift, ctrl = false, false
local padUI = false
InputUtil = { IsGamepadUIEnabled = function() return padUI end }

GetTime = function() return now end
time = function() return now end
securecallfunction = function(fn, ...) return fn(...) end
InCombatLockdown = function() return combat end
UnitAffectingCombat = function() return fighting end
local instance = { kind = "party", title = "Deadmines", map = 36, difficulty = 1 }
IsInInstance = function() return inInstance, inInstance and instance.kind or "none" end
GetInstanceInfo = function()
    if not inInstance or instance.loading then
        return "Eastern Kingdoms", "none", 0, "", 0, 0, false, 0
    end
    return instance.title, instance.kind, instance.difficulty, "Normal", 5, 0, false, instance.map
end
local raidLock = { asked = 0 }
RequestRaidInfo = function() raidLock.asked = raidLock.asked + 1 end
C_RaidLocks = { IsEncounterComplete = function(map, id, difficulty)
    assert(map == 409 and difficulty == 9)
    return raidLock[id] == true
end }
GetRealZoneText = function() return zoneText end
IsShiftKeyDown = function() return shift end
local chatOpen, linked = false, nil
local chatStarted = nil
ChatFrameUtil = { TryInsertQuestLinkForQuestID = function(id) if chatOpen then linked = id end return chatOpen end,
    InsertLink = function(link) if chatOpen then linked = link end return chatOpen end,
    OpenChat = function(text) chatStarted = text end }
local selectedQuest, abandonMarked, trackingPin, userPin = 7, nil, nil, nil
local questPois, nextWaypoints, questMaps, keptQuests, abandonItems, itemNames = {}, {}, {}, {}, {}, {}
local abandoned = {}
IsControlKeyDown = function() return ctrl end
local server = 50000
GetServerTime = function() return server end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
INSTANCE_RESET_SUCCESS = "%s has been reset."
local tickers, ticking = 0, {}
C_Timer = {
    After = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end,
    NewTicker = function(every, fn)
        tickers = tickers + 1
        local ticker = { every = every, fn = fn, cancelled = false }
        function ticker:Cancel() self.cancelled = true end
        ticking[#ticking + 1] = ticker
        return ticker
    end,
}

local runBody
local function newObject(kind)
    local o = { kind = kind, shown = true, points = {}, scripts = {}, scale = 1, alpha = 1, mouse = true, children = {},
        attributes = {}, bindings = {}, rect = { 1500, 700, 200, 14 } }
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:SetShown(v) self.shown = v and true or false end
    function o:IsShown() return self.shown end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:SetWidth(w) self.width = w end
    function o:SetHeight(h) self.height = h end
    function o:GetWidth() return self.width or 0 end
    function o:GetHeight() return self.height or 0 end
    function o:SetScale(v) self.scale = v end
    function o:GetEffectiveScale() return self.scale end
    function o:ClearAllPoints() self.points = {} end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel = rel, relPoint = relPoint, x = x, y = y } end
    function o:SetAllPoints() end
    function o:SetFrameStrata() end
    function o:SetFrameLevel() end
    function o:EnableMouse(v) self.mouse = v and true or false end
    function o:EnableMouseWheel(v) self.wheel = v and true or false end
    function o:IsMouseOver() return self.over == true end
    function o:IsMouseEnabled() return self.mouse end
    function o:GetChildren() return table.unpack(self.children) end
    function o:SetAlpha(v) self.alpha = v end
    function o:GetAlpha() return self.alpha end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:SetVertexColor(r, g, b, a) self.vertex = { r, g, b, a } end
    function o:SetColorTexture(r, g, b, a) self.color = { r, g, b, a } end
    function o:RegisterEvent() end
    function o:RegisterForClicks(...) self.clicks = { ... } end
    function o:SetAttribute(k, v)
        self.attributes[k] = v
        local hook = self.scripts.OnAttributeChanged
        if hook then hook(self, k, v) end
    end
    function o:GetAttribute(k) return self.attributes[k] end
    function o:ClearBindings() self.bindings = {} end
    function o:SetBindingClick(_, key, target) assert(key, "binding a nil key") self.bindings[key] = target end
    function o:SetBinding(_, key, command) assert(key, "binding a nil key") self.bindings[key] = "command:" .. command end
    function o:ClearBinding(key) self.bindings[key] = nil end
    function o:Run(body) return runBody(body, "self", self) end
    function o:SetFrameRef(label, ref) self.refs = self.refs or {} self.refs[label] = ref end
    function o:GetFrameRef(label) return self.refs and self.refs[label] end
    function o:CallMethod(name, ...) return self[name](self, ...) end
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:HookScript(k, fn) self.scripts[k] = fn end
    function o:SetParent(p) self.parent = p end
    function o:GetLeft() return self.rect[1] end
    function o:GetTop() return self.rect[2] + self.rect[4] end
    function o:GetFrameLevel() return 1 end
    function o:GetRect() return self.rect[1], self.rect[2], self.rect[3], self.rect[4] end
    function o:GetCenter() return self.rect[1] + self.rect[3] / 2, self.rect[2] + self.rect[4] / 2 end
    function o:CreateTexture() local t = newObject("Texture") t.rect = { 10, 20, 24, 24 } return t end
    function o:CreateFontString()
        local fs = newObject("FontString")
        fs.text = ""
        function fs:SetFont(path, size) self.font, self.size = path, size return true end
        function fs:SetShadowOffset() end
        function fs:SetDrawLayer(layer, sublevel) self.layer, self.sublevel = layer, sublevel end
        function fs:SetWordWrap(v) self.wrap = v end
        function fs:SetSpacing(v) self.spacing = v end
        function fs:SetJustifyH(v) self.justifyH = v end
        function fs:SetJustifyV(v) self.justifyV = v end
        function fs:SetText(v) self.text = v end
        function fs:SetTextColor(r, g, b, a) self.color = { r, g, b, a or 1 } end
        function fs:GetStringWidth() return #self.text * self.size * 0.5 end
        function fs:GetNumLines()
            if not self.wrap or not self.width then return 1 end
            return math.max(1, math.ceil(self:GetStringWidth() / self.width))
        end
        return fs
    end
    return o
end

local overrides = {}
SetOverrideBindingClick = function(owner, _, key, target)
    overrides[owner] = overrides[owner] or {}
    overrides[owner][key] = target
end
ClearOverrideBindings = function(owner) overrides[owner] = nil end

local frames = {}
CreateFrame = function(kind, name, parent, template)
    local o = newObject(kind)
    o.template = template
    if name then _G[name] = o end
    if parent then parent.children[#parent.children + 1] = o end
    frames[#frames + 1] = o
    return o
end
GetPhysicalScreenSize = function() return 1920, 1440 end
UIParent = newObject()
function UIParent:GetHeight() return 1080 end
function UIParent:GetWidth() return 1920 end
MinimapCluster = newObject()
MinimapCluster.rect = { 1700, 820, 198, 198 }
function MinimapCluster:IsVisible() return self.shown end

local env = { PlayerInCombat = function() return combat end }
runBody = function(body, args, ...)
    local fn = assert(loadstring("local " .. args .. " = ...\n" .. body))
    setfenv(fn, env)
    return fn(...)
end
SecureHandlerWrapScript = function(frame, _, header, pre)
    frame.wraps = frame.wraps or {}
    frame.wraps[#frame.wraps + 1] = { header = header, pre = pre }
end
SecureHandlerSetFrameRef = function(frame, label, ref) frame:SetFrameRef(label, ref) end
SecureHandlerExecute = function(frame, body) return runBody(body, "self", frame) end
local function press(name)
    local button = _G[name]
    assert(button, "no button " .. tostring(name))
    if not button.wraps then
        button.clicked = (button.clicked or 0) + 1
        return
    end
    for _, wrap in ipairs(button.wraps) do
        env.owner = wrap.header
        runBody(wrap.pre, "self, button, down", button, "LeftButton", true)
    end
end

local tip = { owner = nil, link = nil, shown = false }
GameTooltip = {
    SetOwner = function(_, owner) tip.owner = owner end,
    SetHyperlink = function(_, link) tip.link = link end,
    Show = function() tip.shown = true end,
    Hide = function() tip.shown = false end,
    IsOwned = function(_, owner) return tip.owner == owner end,
}

hooksecurefunc = function(target, name, fn)
    local old = target[name]
    target[name] = function(...)
        old(...)
        fn(...)
    end
end

local setups = { AddContainer = function() end, AssignModulesOrder = function() end, SetModuleContainer = function() end }
ObjectiveTrackerManager = { AddContainer = setups.AddContainer, AssignModulesOrder = setups.AssignModulesOrder,
    SetModuleContainer = setups.SetModuleContainer }
ObjectiveTrackerFrame = CreateFrame("Frame")
ObjectiveTrackerFrame.NineSlice = CreateFrame("Frame", nil, ObjectiveTrackerFrame)
ObjectiveTrackerFrame.Header = CreateFrame("Frame", nil, ObjectiveTrackerFrame)
ObjectiveTrackerFrame.Header.MinimizeButton = CreateFrame("Button", nil, ObjectiveTrackerFrame.Header)
ObjectiveTrackerFrame.NineSlice.mouse = false

local loaded = { Questie = true }
C_AddOns = { IsAddOnLoaded = function(name) return loaded[name] == true end }
Questie = { db = { profile = { trackerEnabled = true } } }
Questie_BaseFrame = CreateFrame("Frame")

UnitLevel = function() return 20 end
UnitRace = function() return "Human", "Human", 1 end
UnitClass = function() return "Warrior", "WARRIOR", 1 end
UnitName = function() return "Xivtest" end
local party = {}
UnitExists = function(unit) return party[unit] ~= nil end
UnitQuestTrivialLevelRange = function() return 5 end
QUEST_WATCH_QUEST_READY = "Ready for turn-in"
FAILED = "Failed"
ELITE = "Elite"
UNIT_LEVEL_TEMPLATE = "Level %d"
GetQuestDifficultyColor = function(level) return { r = level / 100, g = 0.5, b = 0.25 } end
GetQuestLink = function(id) return "|Hquest:" .. id .. "|h" end
local opened = nil
QuestMapFrame_OpenToQuestDetails = function(id) opened = id end
GetQuestUiMapID = function(id) return id + 1000 end
local titleButtons = {}
QuestLogQuests_GetQuestButton = function(id) return titleButtons[id] end

local quests = {}
local watched = {}
local log = {}
local focused = 0
local function questOf(index) for _, q in pairs(quests) do if q.index == index then return q end end end
local function buildLog()
    for i = #log, 1, -1 do log[i] = nil end
    local zones, byZone = {}, {}
    for id, q in pairs(quests) do
        if not byZone[q.zone] then
            byZone[q.zone] = {}
            zones[#zones + 1] = q.zone
        end
        table.insert(byZone[q.zone], id)
    end
    table.sort(zones)
    for _, zone in ipairs(zones) do
        log[#log + 1] = { isHeader = true, title = zone }
        table.sort(byZone[zone])
        for _, id in ipairs(byZone[zone]) do
            log[#log + 1] = { isHeader = false, questID = id, title = quests[id].title, level = quests[id].level,
                isHidden = false }
        end
    end
end
C_QuestLog = {
    GetNumQuestWatches = function() return #watched end,
    GetQuestIDForQuestWatchIndex = function(i) return watched[i] end,
    GetLogIndexForQuestID = function(id) return quests[id] and quests[id].index end,
    IsComplete = function(id) return quests[id].complete == true end,
    IsFailed = function(id) return quests[id].failed == true end,
    GetTitleForQuestID = function(id) return quests[id].title end,
    GetQuestTagInfo = function(id) return quests[id] and quests[id].tag end,
    RequestLoadQuestByID = function() end,
    GetNumQuestLogEntries = function() buildLog() return #log end,
    GetInfo = function(i) return log[i] end,
    IsQuestFlaggedCompleted = function() return false end,
    ReadyForTurnIn = function() return false end,
    UnitIsRelatedToActiveQuest = function() return false end,
    GetDistanceSqToQuest = function(id) return quests[id].distance end,
    IsUnitOnQuest = function(unit, id) return party[unit] and party[unit][id] == true end,
    AddQuestWatch = function(id) table.insert(watched, id) return true end,
    IsPushableQuest = function() return true end,
    SetSelectedQuest = function(id) selectedQuest = id end,
    GetSelectedQuest = function() return selectedQuest end,
    GetQuestsOnMap = function(map) return questPois[map] end,
    GetNextWaypoint = function(id) local w = nextWaypoints[id] if w then return w[1], w[2], w[3] end end,
    CanAbandonQuest = function(id) return not keptQuests[id] end,
    SetAbandonQuest = function() abandonMarked = selectedQuest end,
    GetAbandonQuestItems = function() return abandonItems[abandonMarked] end,
    AbandonQuest = function() abandoned[#abandoned + 1] = abandonMarked end,
    RemoveQuestWatch = function(id)
        for i, w in ipairs(watched) do if w == id then table.remove(watched, i) return true end end
        return false
    end,
}
C_SuperTrack = {
    GetSuperTrackedQuestID = function() return focused end,
    SetSuperTrackedQuestID = function(id) focused = id end,
    SetSuperTrackedUserWaypoint = function(on) trackingPin = on end,
}
C_Map = {
    GetBestMapForUnit = function() return nil end,
    HasUserWaypoint = function() return userPin ~= nil end,
    CanSetUserWaypointOnMap = function(map) return map ~= 947 end,
    SetUserWaypoint = function(point) userPin = point end,
    ClearUserWaypoint = function() userPin = nil end,
}
UiMapPoint = { CreateFromCoordinates = function(map, x, y) return { map = map, x = x, y = y } end }
GetQuestUiMapID = function(id, ignoreWaypoints) assert(ignoreWaypoints == true) return questMaps[id] or 0 end
GetQuestLink = function(id) return "|Hquest:" .. id .. "|h" end
C_Item = { GetItemNameByID = function(id) return itemNames[id] end }
GetNumQuestLeaderBoards = function(index) return #(questOf(index).steps or {}) end
GetQuestLogLeaderBoard = function(j, index, suppress)
    assert(suppress == true)
    local step = questOf(index).steps[j]
    return step[1], "monster", step[2]
end
GetQuestLogQuestText = function(index) return "A long description.", questOf(index).summary end
GetQuestLogCompletionText = function(index) return questOf(index).completion end
GetQuestLogSpecialItemInfo = function(index)
    local item = questOf(index).item
    if not item then return nil end
    return item.link, item.texture, 1, item.whenDone
end

local target = nil
local estimates = 0
local followed = nil
local guides = {
    { id = "elwynn", title = "Elwynn Forest", category = nil, minLevel = 1, maxLevel = 10 },
    { id = "westfall", title = "Westfall", category = nil, minLevel = 10, maxLevel = 20 },
    { id = "mining", title = "Mining", category = "Professions", minLevel = 1, maxLevel = 60 },
    { id = "horde", title = "Durotar", category = nil, minLevel = 1, maxLevel = 10, faction = "Horde" },
}
local byId = {}
for _, g in ipairs(guides) do byId[g.id] = g end
local current = nil
local skipped, toggled, zoneOpened, focusToggled, pushed = 0, 0, 0, 0, 0
Polestar = { Nav = { API = { version = 1, minor = 1,
    Target = function() return target end,
    Estimate = function(fromMap, _, _, map) assert(fromMap == nil and map ~= nil) estimates = estimates + 1 return 150 end,
    Follow = function(owner, fn, options) followed = { owner = owner, fn = fn, options = options } return true end,
} },
    Guides = {
        List = function() return guides end,
        Suggestions = function() return { "westfall", "elwynn" } end,
        Get = function(id) return byId[id] end,
        GuideMatches = function(g) return g.faction ~= "Horde" end,
        Levels = function(g) return g.minLevel, g.maxLevel end,
    },
    Engine = {
        SetGuide = function(id) current = byId[id] return true end,
        GetGuide = function() return current end,
        Skip = function() skipped = skipped + 1 end,
    },
    UI = { Category = function(g) return g.category or "Leveling" end },
    Compat = { GetPlayerInfo = function() return { faction = "Alliance" } end },
    Bindings = { Toggle = function() toggled = toggled + 1 end },
}
local dungeonCalls = {}
local tabsFull = false
local dungeonList = {
    { key = "ragefire", name = "Ragefire Chasm", kind = "dungeon", minLevel = 13, maxLevel = 22, floor = 13 },
    { key = "deadmines", name = "The Deadmines", kind = "dungeon", minLevel = 17, maxLevel = 26, floor = 18,
        entrance = { map = 1436, x = 42, y = 71 } },
    { key = "wailing", name = "Wailing Caverns", kind = "dungeon", minLevel = 17, maxLevel = 24, floor = 17,
        entrance = { map = 1413, x = 46, y = 36 } },
    { key = "uldaman", name = "Uldaman", kind = "dungeon", minLevel = 35, maxLevel = 47, floor = 35 },
    { key = "molten", name = "Molten Core", kind = "raid", minLevel = 60, maxLevel = 60 },
}
local function planned(kind)
    return function(key)
        if tabsFull then return nil, "tabs" end
        dungeonCalls[#dungeonCalls + 1] = kind .. " " .. key
        return "lookup/" .. kind .. "/" .. key
    end
end
Polestar.Dungeons = {
    IsEnabled = function() return true end,
    Load = function() return true end,
    List = function() return dungeonList end,
    EnemyCapital = function(key, side) return key == "ragefire" and side == "A" end,
    PickupPlan = function(key) return { take = key == "deadmines" and { 1, 2 } or {}, fetch = {} } end,
    HandinPlan = function(key) return { hand = {}, unfinished = key == "deadmines" and { 1 } or {}, inside = {}, unplaced = {} } end,
    PickUp = planned("pickup"),
    HandIn = planned("handin"),
    GuideTo = function(key) dungeonCalls[#dungeonCalls + 1] = "goto " .. key return true end,
    Open = function(key) dungeonCalls[#dungeonCalls + 1] = "open " .. key return true end,
}
local runQuests = {}
local runListeners = {}
Polestar.Dungeons.Run = { Model = function() return #runQuests > 0 and { quests = runQuests } or nil end }
CreateFrame("Frame", "PolestarDungeonTracker")
Polestar.UI.DungeonTracker = { Refresh = function() PolestarDungeonTracker:Show() end }
Polestar.On = function(event, fn) runListeners[event] = fn end
UnitFactionGroup = function() return "Alliance", "Alliance" end
PolestarZoneGuide = { Open = function() zoneOpened = zoneOpened + 1 return true end }
PolestarQuestFocus = { state = { quest = 101, postponed = false }, Toggle = function() focusToggled = focusToggled + 1 end }
IsInGroup = function() return true end
QuestLogPushQuest = function() pushed = pushed + 1 end

LE_GAME_ERR_QUEST_ADD_KILL_SII = 301
LE_GAME_ERR_QUEST_ADD_ITEM_SII = 302
LE_GAME_ERR_QUEST_ADD_FOUND_SII = 303
LE_GAME_ERR_QUEST_ADD_PLAYER_KILL_SII = 304
LE_GAME_ERR_QUEST_OBJECTIVE_COMPLETE_S = 305
LE_GAME_ERR_QUEST_UNKNOWN_COMPLETE = 306
LE_GAME_ERR_QUEST_COMPLETE_S = 307
BLACK_LISTED_MESSAGE_TYPES = { [306] = true, [50] = true }
local sounds = {}
GetGameMessageInfo = function(id) return "ERR_" .. id, 800 + id, nil end
PlaySound = function(kit) sounds[#sounds + 1] = kit end
C_Sound = { PlayVocalErrorSound = function() end }
local suppressed = false
UIErrorsFrame = { GetMessagesSuppressed = function() return suppressed end }

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end
GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
ns.loadFont = function() return true end
ns.watchFonts = function() end
load("Appearance.lua")
load("GlowText.lua")
load("Layout.lua")
local fired = {}
ns.Sounds = { byKey = { questReady = { key = "questReady" } }, fire = function(event) fired[#fired + 1] = event.key end,
    cursor = function() fired[#fired + 1] = "cursor" end, accept = function() fired[#fired + 1] = "accept" end,
    back = function() fired[#fired + 1] = "back" end, blocked = function() fired[#fired + 1] = "blocked" end,
    switch = function() fired[#fired + 1] = "switch" end, leaveHud = function() fired[#fired + 1] = "leaveHud" end,
    menu = function() fired[#fired + 1] = "menu" end }
local claims = {}
local commitListeners = {}
local yielding = {}
local windowsUp, uiFocused = false, false
ns.Binds = { FOCUS = "TOGGLEUIFOCUS", FOCUS_KEY = "PADBACK", GAME = "game", owner = newObject(),
    claim = function(name, keys) claims[name] = keys end, release = function(name) claims[name] = nil end,
    onCommit = function(fn) commitListeners[#commitListeners + 1] = fn end, stepped = {},
    yieldFocus = function(name) yielding[name] = true end, windowsUp = function() return windowsUp end,
    uiFocused = function() return uiFocused end }
local function commit(game) for _, fn in ipairs(commitListeners) do fn(game or {}) end end
ns.Pad = { HUD = "PADBACK", baseKey = function(key) return (string.gsub(key, "^.*%-", "")) end,
    allVariants = function(key) return { key, "SHIFT-" .. key } end }
ns.Minimap = { obstacle = function() return MinimapCluster end }
local voices, listened = {}, {}
ns.Narrator = {
    questVoice = function(id) return voices[id] end,
    listen = function(id) listened[#listened + 1] = id end,
    stopListening = function(id) listened[#listened + 1] = -id end,
}
local voiceKeys = {}
ns.Narrator.pauseVoice = function() voiceKeys[#voiceKeys + 1] = "pause" end
ns.Narrator.replayVoice = function() voiceKeys[#voiceKeys + 1] = "replay" end
ns.Narrator.stopVoice = function() voiceKeys[#voiceKeys + 1] = "stop" end
local talkFocus = false
ns.Talk = { focus = function(on) talkFocus = on end }
local function place(region, parent, x, y) region:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y) end
ns.MenuView = {
    PARTS = { cursor = { file = "Cursor", w = 128, h = 128, rect = { 20, 108, 30, 104 } }, frame = {}, list = { gold = {} },
        radio = { on = {} }, check = { box = {}, on = {} }, scroll = { rect = { 2, 12, 2, 30 }, cap = 5 } },
    TEXTURES = "Menu\\", POKE = { reach = 0.088 }, poke = function() return 0 end, FONT_BODY = "Axis", TEXT = { 1, 1, 1 },
    TEXT_LIFT = 1,
    draw = {
        image = function(parent) return parent:CreateTexture() end,
        text = function(parent, _, size) local fs = parent:CreateFontString() fs.size = size return fs end,
        place = place, placeLeft = place, placeCenter = place,
        verticalThree = function(parent) return { top = parent:CreateTexture() } end, layoutVertical = function() end,
        showVertical = function(slice, on) slice.top:SetShown(on) end,
        nineSlice = function() return { pieces = {} } end, layoutNine = function() end, tintNine = function() end,
    },
}
load("NpcArt.lua")
load("Holidays.lua")
load("QuestMarks.lua")
ns.BOSSES = { [36] = { 101, 102, 103, 104, 105 }, [409] = { 201, 202, 203, 204, 205, 206, 207, 208, 209, 210 } }
ns.BOSS_NAMES = { [101] = "Rhahk'Zor", [102] = "Sneed's Shredder", [103] = "Gilnid", [104] = "Mr. Smite",
    [105] = "Edwin VanCleef", [201] = "Lucifron", [202] = "Magmadar", [203] = "Gehennas", [204] = "Garr",
    [205] = "Shazzrah", [206] = "Baron Geddon", [207] = "Golemagg the Incinerator", [208] = "Sulfuron Harbinger",
    [209] = "Majordomo Executus", [210] = "Ragnaros" }
load("DutyList.lua")
load("Background.lua")
load("QuestFacts.lua")
load("Route.lua")
load("Window.lua")
load("HudMenu.lua")
local mapUp = false
ns.MapWindow = { waiting = function() return mapUp end, openLog = function(id) ns.logged = id end }
ns.MapCommand = { ours = function() return ns.oursUp == true end }
load("DutyNav.lua")
load("QuestProgress.lua")

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function near(a, b) return math.abs(a - b) < 1e-6 end
local function fire(event, ...) for _, fn in ipairs(ns.handlers[event] or {}) do fn(event, ...) end end
local function run(seconds)
    now = now + seconds
    local keep = {}
    local due = timers
    timers = {}
    for _, t in ipairs(due) do
        if t.at <= now then t.fn() else keep[#keep + 1] = t end
    end
    for _, t in ipairs(timers) do keep[#keep + 1] = t end
    timers = keep
end
local function settle()
    fire("QUEST_LOG_UPDATE")
    run(0.2)
end

local duty = ns.DutyList
local frame = _G.XIVForeverDutyList
local T = ObjectiveTrackerFrame
local A = ns.Appearance
local art = ns.NPC_ART.quest

XIVForeverDB = {}
XIVForeverCharDB = {}
local polestarApi = Polestar.Nav.API
Polestar.Nav.API = nil
fire("ADDON_LOADED", "XIVForever")
check("the game's tracker never gets its sections", ObjectiveTrackerManager.AddContainer ~= setups.AddContainer
    and ObjectiveTrackerManager.AssignModulesOrder ~= setups.AssignModulesOrder
    and ObjectiveTrackerManager.SetModuleContainer ~= setups.SetModuleContainer)
check("what's left of it is see-through and takes no clicks", T.alpha == 0 and T.NineSlice.alpha == 0 and not T.mouse
    and not T.Header.mouse and not T.Header.MinimizeButton.mouse)
T:SetAlpha(1)
check("and stays see-through when the game sets it back", T.alpha == 0)
check("Questie's tracker is turned off and remembered", Questie.db.profile.trackerEnabled == false
    and XIVForeverDB.dutyQuestie == true and not Questie_BaseFrame.shown)
check("with nothing tracked, the list hides", not frame.shown)

quests[101] = { index = 3, title = "Kobold Camp Cleanup", zone = "Elwynn Forest", level = 7, distance = 400,
    steps = { { "4/10 Kobold Vermin slain", false } } }
quests[102] = { index = 5, title = "The Defias Brotherhood", zone = "Westfall", level = 22, tag = { tagID = 81, tagName = "Dungeon" },
    distance = 100, steps = { { "Defias Hideout found", true }, { "0/1 Edwin VanCleef slain", false } } }
watched = { 101, 102 }
settle()
local rows = duty.live.rows
local titleSize, stepSize = A.scaled(duty.TITLE.size), A.scaled(duty.STEP.size)
local textRight = -(duty.COLUMN + duty.ICON / 2)
local column = -duty.ICON / 2
local base = -duty.ASCENT * titleSize
check("tracked quests show, top right, at FFXIV's 100% sizes", frame.shown and frame.points.TOPRIGHT.relPoint == "TOPRIGHT"
    and frame.points.TOPRIGHT.x == -24 and frame.points.TOPRIGHT.y == -300 and rows[1].title.fs.size == 13.9
    and rows[1].steps[1].text.fs.size == 12)
local listTop = frame.rect[2] + frame.rect[4]
MinimapCluster.rect = { frame.rect[1] + frame.rect[3] - 100, listTop - 30, 198, 198 }
fire("EDIT_MODE_LAYOUTS_UPDATED")
check("moving the minimap over the list in Edit Mode drops the list just below it",
    frame.points.TOPRIGHT.y == -300 - 30 - ns.Layout.CLEAR_GAP)
MinimapCluster.rect = { 1700, 820, 198, 198 }
fire("EDIT_MODE_LAYOUTS_UPDATED")
check("and moving it away puts the list back", frame.points.TOPRIGHT.y == -300)
local staticRect = frame.GetRect
function frame:GetRect()
    local p = self.points.TOPRIGHT
    local right, top = 1920 + p.x, 1080 + p.y
    return right - self.width, top - self.height, self.width, self.height
end
frame:SetSize(1, 1)
MinimapCluster.rect = { 1600, 1080 - 300 - 30, 198, 198 }
duty.refresh()
check("a list that only reaches the minimap once its rows are drawn still drops below it",
    frame.width > 100 and frame.points.TOPRIGHT.y == -300 - 30 - ns.Layout.CLEAR_GAP)
frame.GetRect = staticRect
MinimapCluster.rect = { 1700, 820, 198, 198 }
duty.refresh()
check("the first quest's name tops the list, right-aligned in its cream", rows[1].title.fs.text == "Kobold Camp Cleanup"
    and rows[1].title.fs.justifyH == "RIGHT" and near(rows[1].title.fs.points.TOPRIGHT.x, textRight)
    and near(rows[1].title.fs.points.TOPRIGHT.y, 0) and near(rows[1].title.fs.color[1], 248 / 255))
local side = art.cells.side.offer
check("its kind's icon right of the name, centred on its capitals", rows[1].mark.shown
    and near(rows[1].mark.coords[1], side[1] / art.width) and near(rows[1].mark.coords[3], side[2] / art.height)
    and near(rows[1].mark.points.CENTER.x, column) and near(rows[1].mark.points.CENTER.y, base + duty.CAP * titleSize / 2))
local step = rows[1].steps[1]
local stepBase = base - A.scaled(duty.PITCH.first)
check("the objective under it reads like FFXIV's, count last", step.text.fs.text == "Kobold Vermin slain 4/10"
    and near(step.text.fs.points.TOPRIGHT.y, stepBase + duty.ASCENT * stepSize)
    and near(step.text.fs.color[1], 205 / 255) and step.text.fs.color[4] == 1)
check("with the arrow chip beside it", step.chip.shown and near(step.chip.coords[1], 0)
    and near(step.chip.points.CENTER.x, column) and near(step.chip.points.CENTER.y, stepBase + duty.X_HEIGHT * stepSize / 2))
local main = art.cells.main.offer
local base2 = stepBase - A.scaled(duty.PITCH.quest)
check("a dungeon quest takes the main scenario icon, a quest's gap below", near(rows[2].mark.coords[1], main[1] / art.width)
    and near(rows[2].title.fs.points.TOPRIGHT.y, base2 + duty.ASCENT * titleSize))
local done = rows[2].steps[1]
check("a done step dims with a check", done.text.fs.color[4] == duty.DONE and near(done.chip.coords[1], 32 / 256)
    and done.chip.alpha == duty.DONE)
local after = base2 - A.scaled(duty.PITCH.first) - A.scaled(duty.PITCH.step)
check("the next step follows at its own pitch", near(rows[2].steps[2].text.fs.points.TOPRIGHT.y, after + duty.ASCENT * stepSize))
check("the list's box covers its lines", near(frame.height, -after + (1 - duty.ASCENT) * stepSize))

quests[101].steps[1] = { "4/10 Kobold Vermin slain in the depths of the Fargodeep Mine and the Jasperlode Mine near Goldshire", false }
settle()
local lines = rows[1].steps[1].text.fs:GetNumLines()
check("a long objective wraps, right-aligned", lines > 1 and rows[1].steps[1].text.fs.wrap
    and rows[1].steps[1].text.fs.width == 331)
local wrapped = stepBase - (lines - 1) * duty.PITCH.line * stepSize - A.scaled(duty.PITCH.quest)
check("and pushes the next quest down by its extra lines", near(rows[2].title.fs.points.TOPRIGHT.y, wrapped + duty.ASCENT * titleSize))
XIVForeverDB.dutyWidth = 600
settle()
check("Width moves where lines wrap", rows[1].steps[1].text.fs.width == 600)
XIVForeverDB.dutyWidth = nil
quests[101].steps[1] = { "4/10 Kobold Vermin slain", false }

XIVForeverDB.dutyNameSize = 150
XIVForeverDB.dutyStepSize = 50
settle()
check("Name size and Step size scale the text and icons", rows[1].title.fs.size == 13.9 * 1.5
    and rows[1].steps[1].text.fs.size == 6 and near(rows[1].mark.width, duty.ICON * 1.5)
    and near(rows[1].steps[1].chip.width, duty.CHIP * 0.5))
XIVForeverDB.dutyNameSize = nil
XIVForeverDB.dutyStepSize = nil

quests[101].complete = true
quests[101].completion = "Return to Marshal Dughan in Goldshire."
settle()
local report = art.cells.side.report
check("a finished quest shows the green check and where to turn it in", near(rows[1].mark.coords[1], report[1] / art.width)
    and rows[1].steps[1].text.fs.text == "Return to Marshal Dughan in Goldshire." and rows[1].used == 1)
XIVForeverDB.dutyReady = "name"
settle()
check("Finished quests: Name only drops its step", rows[1].used == 0)
XIVForeverDB.dutyReady = "last"
settle()
check("At the end moves it after the rest", rows[1].title.fs.text == "The Defias Brotherhood"
    and rows[2].title.fs.text == "Kobold Camp Cleanup")
XIVForeverDB.dutyReady = nil
quests[101].completion = nil
settle()
check("or the game's ready line", rows[1].steps[1].text.fs.text == "Ready for turn-in")
quests[101].complete = false
settle()
quests[101].complete = true
settle()
check("a quest turning ready fires the quest-ready sound", fired[#fired] == "questReady")
quests[101].complete = false

XIVForeverDB.dutyDone = "hide"
settle()
check("Done steps: Hide leaves only what's left", rows[2].used == 1 and rows[2].steps[1].text.fs.text == "Edwin VanCleef slain 0/1")
XIVForeverDB.dutyDone = nil

XIVForeverDB.dutySort = "near"
settle()
check("Nearest puts the closer quest first", rows[1].title.fs.text == "The Defias Brotherhood")
XIVForeverDB.dutySort = "level"
settle()
check("Level puts the lower one first", rows[1].title.fs.text == "Kobold Camp Cleanup")
fire("QUEST_WATCH_UPDATE", 102)
XIVForeverDB.dutySort = "recent"
settle()
check("Recent puts the last quest you moved first", rows[1].title.fs.text == "The Defias Brotherhood")
XIVForeverDB.dutySort = "near"
XIVForeverDB.dutyHereFirst = true
settle()
check("This zone first wins over the order", rows[1].title.fs.text == "Kobold Camp Cleanup")
XIVForeverDB.dutySort = nil
XIVForeverDB.dutyHereFirst = nil

quests[103] = { index = 7, title = "Report to Goldshire", zone = "Elwynn Forest", level = 5, distance = 1, steps = {},
    summary = "Speak with Marshal Dughan." }
settle()
check("an untracked quest stays out", duty.live.rowsUsed == 2)
XIVForeverDB.dutyFilter = "log"
settle()
check("Whole log takes every quest, in log order", duty.live.rowsUsed == 3 and rows[1].title.fs.text == "Kobold Camp Cleanup"
    and rows[2].title.fs.text == "Report to Goldshire" and rows[2].steps[1].text.fs.text == "Speak with Marshal Dughan.")
XIVForeverDB.dutyFilter = "zone"
settle()
check("This zone keeps tracked quests here", duty.live.rowsUsed == 1 and rows[1].title.fs.text == "Kobold Camp Cleanup")
XIVForeverDB.dutyFilter = nil
watched = { 103, 101, 102 }
XIVForeverDB.dutyCount = 2
settle()
check("Quests shown caps the list", duty.live.rowsUsed == 2 and not rows[3].title.fs.shown)
XIVForeverDB.dutyCount = nil

XIVForeverDB.dutyZones = true
settle()
local headers = duty.live.headers
check("Zone names head each run of quests", duty.live.headersUsed == 2 and headers[1].text.fs.text == "Elwynn Forest"
    and headers[2].text.fs.text == "Westfall" and headers[1].text.fs.shown)
check("the first quest sits a step's pitch under its zone", near(rows[1].title.fs.points.TOPRIGHT.y,
    -duty.ASCENT * stepSize - A.scaled(duty.PITCH.first) + duty.ASCENT * titleSize))
XIVForeverDB.dutyZones = nil

party.party1 = { [101] = true }
party.party2 = { [101] = true }
XIVForeverDB.dutyLevels = true
XIVForeverDB.dutyTags = true
XIVForeverDB.dutyParty = true
settle()
check("XIV+ extras: level, tag and party count", rows[2].title.fs.text == "[7] Kobold Camp Cleanup (+2)"
    and rows[3].title.fs.text == "[22] The Defias Brotherhood (Dungeon)")
XIVForeverDB.dutyLevels = nil
XIVForeverDB.dutyTags = nil
XIVForeverDB.dutyParty = nil
party.party1, party.party2 = nil, nil

XIVForeverDB.dutyNameColor = "difficulty"
XIVForeverDB.dutyStepColor = "count"
settle()
check("XIV+ difficulty names", near(rows[2].title.fs.color[1], 0.07))
check("and counts going red to green (4/10 is most of the way to yellow)",
    near(rows[2].steps[1].text.fs.color[2], (110 + (214 - 110) * 0.8) / 255))
check("done steps green at full strength", near(rows[3].steps[1].text.fs.color[2], 226 / 255)
    and rows[3].steps[1].text.fs.color[4] == 1)
XIVForeverDB.dutyNameColor = nil
XIVForeverDB.dutyStepColor = nil

inInstance = true
zoneText = "The Deadmines"
quests[102].zone = "The Deadmines"
XIVForeverDB.dutyInstance = "zone"
settle()
check("In dungeons: This zone keeps the dungeon's quests", duty.live.rowsUsed == 1
    and rows[1].title.fs.text == "The Defias Brotherhood")
XIVForeverDB.dutyInstance = "names"
settle()
check("Names only drops the steps", duty.live.rowsUsed == 3 and rows[1].used == 0)
XIVForeverDB.dutyInstance = "hide"
settle()
check("Hide hides it", not frame.shown)
XIVForeverDB.dutyInstance = nil
inInstance = false
zoneText = "Elwynn Forest"
quests[102].zone = "Westfall"

focused = 102
fighting = true
XIVForeverDB.dutyFight = "focus"
settle()
check("In fights: Focused quest keeps only that one", duty.live.rowsUsed == 1 and rows[1].title.fs.text == "The Defias Brotherhood")
XIVForeverDB.dutyFight = "hide"
settle()
check("Hide clears the list in a fight", not frame.shown)
XIVForeverDB.dutyFight = nil
fighting = false
settle()
check("no quest wears a lasting highlight, as in FFXIV", rows[3].ring == nil and not rows[3].glow[1].shown)

local hit = rows[2].hit
check("each quest takes the mouse", hit.shown and hit.clicks[1] == "LeftButtonUp")
hit.scripts.OnEnter(hit)
check("pointing at it shows its tooltip and a soft glow", tip.shown and tip.link == "|Hquest:101|h" and rows[2].glow[1].shown)
hit.scripts.OnLeave(hit)
check("which go when the pointer leaves", not tip.shown and not rows[2].glow[1].shown)
hit.scripts.OnClick(hit, "LeftButton")
check("a click focuses the quest", focused == 101)
hit.scripts.OnClick(hit, "LeftButton")
check("another click lets it go", focused == 0)
ctrl = true
hit.scripts.OnClick(hit, "LeftButton")
ctrl = false
check("Ctrl-click opens it in the quest log", opened == 101)
opened = nil
padUI = true
ctrl = true
hit.scripts.OnClick(hit, "LeftButton")
ctrl = false
padUI = false
check("but not with the game's gamepad UI on, where opening the log from addon code blocks the game's own buttons",
    opened == nil)
shift = true
chatOpen = true
hit.scripts.OnClick(hit, "LeftButton")
check("Shift-click with the chat box open links the quest there", linked == 101 and watched[2] == 101)
chatOpen = false
hit.scripts.OnClick(hit, "LeftButton")
shift = false
check("Shift-click otherwise stops tracking it", watched[2] == 102)
hit.scripts.OnClick(hit, "RightButton")
settle()
check("a right-click opens the quest's menu, and the list's next refresh leaves it open", ns.HudMenu.isOpen()
    and ns.HudMenu.stack[1].items[1].label == "Focus")
local function labels()
    local list = {}
    for i, item in ipairs(ns.HudMenu.stack[1].items) do
        list[i] = item.label
    end
    return table.concat(list, ", ")
end
local function itemLabeled(label)
    for _, item in ipairs(ns.HudMenu.stack[1].items) do
        if item.label == label then
            return item
        end
    end
    return nil
end
check("with no voice for the quest there's nothing to listen to", itemLabeled("Listen again") == nil)
check("the rest follows the quest log's menu", labels()
    == "Focus, Open in the quest log, Track, Share with your party, Link in chat, Abandon")
ns.HudMenu.close()
local menuQuest = hit.row.id
voices[menuQuest] = "ready"
hit.scripts.OnClick(hit, "RightButton")
check("a quest Spoken can read offers Listen again after tracking, with XIV's headphones",
    ns.HudMenu.stack[1].items[4].label == "Listen again" and ns.HudMenu.stack[1].items[5].label == "Share with your party"
    and itemLabeled("Listen again").icon == ns.HudMenu.LISTEN)
check("its row shows the headphones in the arrow's slot", ns.HudMenu.frame.rows[4].icon:IsShown()
    and not ns.HudMenu.frame.rows[3].icon:IsShown())
itemLabeled("Listen again").run()
check("which plays it", listened[1] == menuQuest)
ns.HudMenu.close()
voices[menuQuest] = "playing"
hit.scripts.OnClick(hit, "RightButton")
check("while it plays the menu offers to stop it", itemLabeled("Stop listening") ~= nil
    and itemLabeled("Stop listening").icon == ns.HudMenu.LISTEN)
itemLabeled("Stop listening").run()
check("which stops it", listened[2] == -menuQuest)
ns.HudMenu.close()
voices[menuQuest] = nil

check("Share is there but greyed out when you can't share", (function()
    local inGroup = IsInGroup
    IsInGroup = function() return false end
    hit.scripts.OnClick(hit, "RightButton")
    local share = itemLabeled("Share with your party")
    IsInGroup = inGroup
    ns.HudMenu.close()
    return share and share.disabled
end)())
hit.scripts.OnClick(hit, "RightButton")
check("and lit in a group", not itemLabeled("Share with your party").disabled)
itemLabeled("Link in chat").run()
check("Link in chat opens the chat box with the quest when it's closed", chatStarted == "|Hquest:" .. menuQuest .. "|h")
ns.HudMenu.close()
chatOpen = true
hit.scripts.OnClick(hit, "RightButton")
itemLabeled("Link in chat").run()
chatOpen = false
check("and adds it to the open chat box", linked == "|Hquest:" .. menuQuest .. "|h")
ns.HudMenu.close()

questMaps[menuQuest] = 1429
questPois[1429] = { { questID = 999, x = 0.1, y = 0.1 }, { questID = menuQuest, x = 0.4, y = 0.7 } }
hit.scripts.OnClick(hit, "RightButton")
check("a quest with a place on the map offers a waypoint after Focus", ns.HudMenu.stack[1].items[2].label == "Set a waypoint")
ns.HudMenu.stack[1].items[2].run()
check("which pins the quest's spot on its map and leads you there", userPin and userPin.map == 1429 and userPin.x == 0.4
    and userPin.y == 0.7 and trackingPin == true)
hit.scripts.OnClick(hit, "RightButton")
check("then offers to remove it", ns.HudMenu.stack[1].items[2].label == "Remove the waypoint")
ns.HudMenu.stack[1].items[2].run()
check("which clears the pin", userPin == nil and trackingPin == false)
questPois[1429] = {}
nextWaypoints[menuQuest] = { 1436, 0.5, 0.2 }
hit.scripts.OnClick(hit, "RightButton")
ns.HudMenu.stack[1].items[2].run()
check("with no spot on its map it pins the game's next waypoint toward it", userPin and userPin.map == 1436)
ns.HudMenu.close()
userPin = nil
nextWaypoints[menuQuest] = { 947, 0.5, 0.5 }
hit.scripts.OnClick(hit, "RightButton")
check("and offers none where the map takes no pins", itemLabeled("Set a waypoint") == nil)
ns.HudMenu.close()
nextWaypoints[menuQuest] = nil
questMaps[menuQuest] = nil

local dropAnchor = newObject("Button")
dropAnchor.rect = { 900, 600, 20, 30 }
local kept, ran = 0, 0
local topItems = { { label = "Paper Map", run = function() ran = ran + 1 end }, { label = "Calendar", macro = "/calendar" },
    { label = "Mailbox", keep = true, run = function() kept = kept + 1 end } }
ns.HudMenu.open(dropAnchor, topItems, nil, { drop = true, pad = true })
local dropFrame = ns.HudMenu.frame
local hung = dropFrame.points.TOPLEFT or dropFrame.points.TOPRIGHT
check("a dropdown hangs from the middle of its button", near(hung.x * dropFrame.scale, 910) and near(hung.y * dropFrame.scale, 615))
check("and takes A, B and the D-pad while it's open", claims["top-menu"].PAD1 == ns.HudMenu.CONFIRM
    and claims["top-menu"].PAD2 == ns.HudMenu.BACK and claims["top-menu"].PADDUP and claims["top-menu"]["SHIFT-PADDDOWN"])
_G.XIVForeverHudMenuDown.scripts.OnClick()
local secure = _G[ns.HudMenu.SECURE]
check("a row the game must run itself puts a secure button over it, and A clicks that", secure.shown
    and secure:GetAttribute("macrotext") == "/calendar" and claims["top-menu"].PAD1 == ns.HudMenu.SECURE)
_G.XIVForeverHudMenuDown.scripts.OnClick()
check("leaving the row takes it away again", not secure.shown and claims["top-menu"].PAD1 == ns.HudMenu.CONFIRM)
_G[ns.HudMenu.CONFIRM].scripts.OnClick()
check("a row that stays runs and leaves the menu open", kept == 1 and ns.HudMenu.isOpen())
_G.XIVForeverHudMenuUp.scripts.OnClick()
secure.scripts.PostClick(secure)
check("the secure row closes the menu and lets the buttons go", not ns.HudMenu.isOpen() and not secure.shown
    and claims["top-menu"] == nil)
combat = true
ns.HudMenu.open(dropAnchor, topItems, nil, { drop = true, pad = true })
check("in a fight the dropdown opens for the mouse alone", ns.HudMenu.isOpen() and claims["top-menu"] == nil)
combat = false
ns.HudMenu.close()
hit.scripts.OnClick(hit, "RightButton")
check("a quest's menu still opens beside it and claims nothing", claims["top-menu"] == nil
    and not ns.HudMenu.drop)
ns.HudMenu.close()

local question = nil
ns.Dialogue = { question = function(text, yes) question = { text = text, yes = yes } end }
local menuTitle = quests[menuQuest].title
selectedQuest = 7
hit.scripts.OnClick(hit, "RightButton")
itemLabeled("Abandon").run()
check("Abandon asks first, in XIV Forever's own Yes/No box", question and question.text == "Abandon \"" .. menuTitle .. "\"?"
    and #abandoned == 0)
check("leaving the quest log's selection as it was", selectedQuest == 7)
question.yes()
check("Yes abandons that quest", abandoned[1] == menuQuest and selectedQuest == 7)
abandonItems[menuQuest] = { 1001, 1002 }
itemNames[1001], itemNames[1002] = "Red Burlap Bandana", "Kobold Candle"
hit.scripts.OnClick(hit, "RightButton")
itemLabeled("Abandon").run()
check("the question names the quest items you'd lose", question.text
    == "Abandon \"" .. menuTitle .. "\"? You'll lose Red Burlap Bandana, Kobold Candle.")
abandonItems[menuQuest] = nil
keptQuests[menuQuest] = true
hit.scripts.OnClick(hit, "RightButton")
check("a quest the game won't let go of has no Abandon", itemLabeled("Abandon") == nil)
ns.HudMenu.close()
keptQuests[menuQuest] = nil
watched = { 103, 101, 102 }
XIVForeverDB.dutyTips = false
XIVForeverDB.dutyClicks = false
settle()
check("with tooltips and clicks off it lets the mouse through", not rows[2].hit.shown)
XIVForeverDB.dutyTips = nil
XIVForeverDB.dutyClicks = nil

Polestar.Nav.API = polestarApi
fire("PLAYER_LOGIN")
check("it follows Polestar's arrow", followed and followed.owner == "XIVForever" and tickers == 1)
target = { map = 1429, x = 0.4, y = 0.6, title = "Marshal Dughan", quest = 101 }
settle()
check("Polestar's next step heads the list with the main story's arrow", rows[1].title.fs.text == "Marshal Dughan"
    and near(rows[1].mark.coords[1], art.cells.main.next[1] / art.width) and rows[1].steps[1].text.fs.text == "3 min away")
check("Polestar's quest stays in the list without a ring", rows[3].title.fs.text == "Kobold Camp Cleanup" and rows[3].ring == nil)
local asked = estimates
settle()
check("the travel time is asked again only after a while", estimates == asked)
run(11)
settle()
check("then refreshed", estimates == asked + 1)
XIVForeverDB.dutyTravel = false
settle()
check("Travel time off drops the line under it", rows[1].used == 0)
XIVForeverDB.dutyGuide = false
settle()
check("Polestar's next step off drops it", rows[1].title.fs.text == "Report to Goldshire")
XIVForeverDB.dutyTravel = nil
XIVForeverDB.dutyGuide = nil
target = nil
Polestar.Nav.API = nil

local stage = CreateFrame("Frame")
stage:SetSize(788, 340)

check("it listens for Polestar's dungeon run", runListeners.DUNGEON_RUN_CHANGED ~= nil)
inInstance = true
zoneText = "The Deadmines"
settle()
local block = duty.live.block
check("inside a dungeon, Duty Information, the dungeon's name and its bosses open the list",
    block.header.text.fs.text == "Duty Information" and block.header.text.fs.shown and block.icon.shown
    and block.name.text.fs.text == "The Deadmines" and block.used == 5 and block.rule.shown
    and block.rows[1].text.fs.text == "Defeat Rhahk'Zor: 0/1" and block.rows[2].text.fs.text == "???")
instance.map = 2875
settle()
check("one with no boss list shows its name alone", block.name.text.fs.text == "The Deadmines" and block.used == 0
    and block.rule.shown)
instance.map = 36
check("Polestar's own dungeon tracker steps aside while it shows", not PolestarDungeonTracker.shown)
Polestar.UI.DungeonTracker.Refresh()
check("and stays aside when Polestar refreshes it", not PolestarDungeonTracker.shown)

local function defeat(...)
    for _, order in ipairs({ ... }) do
        local id = ns.BOSSES[instance.map][order]
        fire("ENCOUNTER_END", id, ns.BOSS_NAMES[id], instance.difficulty, 5, 1)
    end
    run(0.2)
end
local function startOver()
    fire("ENCOUNTER_START", ns.BOSSES[instance.map][1], "", instance.difficulty, 5)
    run(0.2)
end

XIVForeverDB.dutyDungeonBosses = "last"
fire("ENCOUNTER_END", 101, "Rhahk'Zor", 1, 5, 0)
run(0.2)
check("a wipe defeats nobody", block.rows[1].text.fs.text == "Defeat Rhahk'Zor: 0/1")
defeat(1)
quests[104] = { index = 9, title = "Red Silk Bandanas", zone = "Westfall", level = 17, distance = 50,
    steps = { { "6/10 Red Silk Bandana", false } } }
settle()
check("a dungeon's quest filed under another zone stays out while untracked", rows[1].title.fs.text ~= "Red Silk Bandanas")
quests[104].zone = "Deadmines"
settle()
check("one filed under the dungeon comes first, tracked or not", rows[1].title.fs.text == "Red Silk Bandanas")
quests[104].zone = "Westfall"
runQuests[1] = { id = 104 }
runListeners.DUNGEON_RUN_CHANGED("deadmines")
run(0.2)
local objectives = block.rows
check("Last defeated lists the bosses in order: the dead one checked off, the next named, the rest ???",
    block.used == 5 and objectives[1].text.fs.text == "Defeat Rhahk'Zor: 1/1"
    and objectives[2].text.fs.text == "Defeat Sneed's Shredder: 0/1" and objectives[3].text.fs.text == "???"
    and objectives[5].text.fs.text == "???" and not objectives[6])
check("a defeated boss dims with a check and a full pale bar", near(objectives[1].chip.coords[1], 32 / 256)
    and objectives[1].text.fs.color[4] == duty.DONE and objectives[1].track.shown and objectives[1].fill.shown
    and objectives[1].fill.alpha == duty.RUN.filled and objectives[1].fill.vertex == nil)
check("the next boss has the arrow chip and an empty bar", near(objectives[2].chip.coords[1], 0)
    and objectives[2].track.shown and not objectives[2].fill.shown)
check("??? keeps its chip but has no bar", objectives[3].chip.shown and not objectives[3].track.shown)
check("so does one Polestar knows is for the dungeon", rows[1].title.fs.text == "Red Silk Bandanas")

local named, first, between = A.scaled(duty.RUN.named), A.scaled(duty.PITCH.first), A.scaled(duty.PITCH.step)
local headerY = -duty.ASCENT * titleSize
local nameY = headerY - named
local lastY = nameY - first - 4 * between
local ruleY = lastY - A.scaled(duty.RUN.rule.under)
check("the name sits under Duty Information, the bosses at the steps' pitch",
    near(block.name.text.fs.points.TOPRIGHT.y, nameY + duty.ASCENT * titleSize)
    and near(objectives[1].text.fs.points.TOPRIGHT.y, nameY - first + duty.ASCENT * stepSize)
    and near(objectives[5].text.fs.points.TOPRIGHT.y, lastY + duty.ASCENT * stepSize))
check("the red icon sits in the icon column beside Duty Information", near(block.icon.points.CENTER.x, column)
    and near(block.icon.points.CENTER.y, headerY + duty.CAP * titleSize / 2) and block.icon.width == duty.RUN.icon[3])
local bar = duty.RUN.track[3] - 2 * duty.RUN.glow
check("a counted boss ends where its bar starts, the bar where text ends", near(objectives[2].fill.points.LEFT.x, textRight - bar)
    and near(objectives[2].text.fs.points.TOPRIGHT.x, textRight - bar - duty.RUN.gap)
    and near(objectives[3].text.fs.points.TOPRIGHT.x, textRight))
check("a faint rule under the bosses, then the quests", near(block.rule.points.RIGHT.y, ruleY)
    and block.rule.points.RIGHT.x == 0 and block.rule.color[4] == duty.RUN.rule.alpha
    and near(rows[1].title.fs.points.TOPRIGHT.y, ruleY - A.scaled(duty.RUN.rule.over) - duty.CAP * titleSize
        + duty.ASCENT * titleSize))

defeat(2)
local ghost = block.ghost
local slotY = nameY - first
local tall = frame.height
check("a boss falling checks it off and names the next", block.used == 4
    and objectives[1].text.fs.text == "Defeat Sneed's Shredder: 1/1" and objectives[2].text.fs.text == "Defeat Gilnid: 0/1"
    and objectives[3].text.fs.text == "???" and objectives[4].text.fs.text == "???")
check("the one before it stays a moment, checked, in its old place", ghost.text.fs.shown
    and ghost.text.fs.text == "Defeat Rhahk'Zor: 1/1" and near(ghost.chip.coords[1], 32 / 256) and ghost.fill.shown
    and near(ghost.text.fs.points.TOPRIGHT.y, slotY + duty.ASCENT * stepSize) and ghost.text.fs.color[4] == duty.DONE
    and duty.animator.shown)
check("with the rest a step down, where they were", near(objectives[1].text.fs.points.TOPRIGHT.y,
    slotY - between + duty.ASCENT * stepSize))
local L = duty.RUN.leave
now = now + L.time / 4
duty.sample(stage)
duty.animator.scripts.OnUpdate()
local e = 1 - (3 / 4) ^ 2
check("then it rises and fades while the rest move up, whatever the side panel draws",
    near(ghost.text.fs.points.TOPRIGHT.y, slotY + between * L.rise * e + duty.ASCENT * stepSize)
    and near(ghost.text.fs.color[4], duty.DONE * (1 - e / L.fade))
    and near(objectives[1].text.fs.points.TOPRIGHT.y, slotY - between * (1 - e) + duty.ASCENT * stepSize)
    and near(frame.height, tall - between * e))
now = now + L.time
duty.animator.scripts.OnUpdate()
check("once it's gone the rest sit in their places", not duty.animator.shown and duty.leaving.at == nil
    and not ghost.text.fs.shown and not ghost.chip.shown and not ghost.track.shown
    and near(objectives[1].text.fs.points.TOPRIGHT.y, slotY + duty.ASCENT * stepSize) and near(frame.height, tall - between))
local function leaveDone()
    now = now + 2 * L.time
    duty.animator.scripts.OnUpdate()
end

defeat(4)
check("skip a boss and the list moves on: the next is the first one alive after your last kill", block.used == 3
    and objectives[1].text.fs.text == "???" and objectives[2].text.fs.text == "Defeat Mr. Smite: 1/1"
    and objectives[3].text.fs.text == "Defeat Edwin VanCleef: 0/1" and ghost.text.fs.text == "Defeat Sneed's Shredder: 1/1")
leaveDone()

local most = duty.RUN.most
duty.RUN.most = 2
settle()
check("with more bosses than fit, the ??? rows go first", block.used == 2
    and objectives[1].text.fs.text == "Defeat Mr. Smite: 1/1"
    and objectives[2].text.fs.text == "Defeat Edwin VanCleef: 0/1" and not objectives[3].text.fs.shown)
defeat(5)
check("past the last boss, one you skipped is next again", block.used == 2
    and objectives[1].text.fs.text == "Defeat Gilnid: 0/1" and objectives[2].text.fs.text == "Defeat Edwin VanCleef: 1/1")
check("a row that wasn't there before fades in", objectives[1].text.fs.color[4] == 0)
leaveDone()
defeat(3)
check("with every boss down only your last kill stays", block.used == 1
    and objectives[1].text.fs.text == "Defeat Gilnid: 1/1")
leaveDone()
duty.RUN.most = most
startOver()
check("pulling a boss that's already down starts the run over", block.used == 5
    and objectives[1].text.fs.text == "Defeat Rhahk'Zor: 0/1" and duty.leaving.at == nil)

XIVForeverDB.dutyDungeonBosses = "progress"
defeat(1)
local fill = objectives[1].fill
check("Progress shows a Duty Progress count, then the next boss", block.used == 2
    and objectives[1].text.fs.text == "Duty Progress: 1/5" and objectives[2].text.fs.text == "Defeat Sneed's Shredder: 0/1"
    and not objectives[3].text.fs.shown and near(objectives[1].chip.coords[1], 0))
check("its bar fills from the left by the share defeated", fill.shown and near(fill.width, bar / 5)
    and near(fill.points.LEFT.x, textRight - bar))
defeat(2)
check("a boss falling changes the count and the next boss at once", objectives[1].text.fs.text == "Duty Progress: 2/5"
    and objectives[2].text.fs.text == "Defeat Gilnid: 0/1" and duty.leaving.at == nil and not duty.animator.shown
    and not ghost.text.fs.shown and near(fill.width, 2 * bar / 5))
defeat(4)
check("a boss killed out of order counts without a row of its own", block.used == 2
    and objectives[1].text.fs.text == "Duty Progress: 3/5"
    and objectives[2].text.fs.text == "Defeat Edwin VanCleef: 0/1")
defeat(3, 5)
check("with every boss down only the full count stays, checked", block.used == 1
    and objectives[1].text.fs.text == "Duty Progress: 5/5" and near(objectives[1].chip.coords[1], 32 / 256)
    and near(fill.width, bar))

XIVForeverDB.dutyDungeonBosses = nil
startOver()
defeat(1, 2, 4)
check("Every boss, a dungeon's default, keeps the defeated ones in order, dimmed and checked", block.used == 5
    and objectives[1].text.fs.text == "Defeat Rhahk'Zor: 1/1" and objectives[2].text.fs.text == "Defeat Sneed's Shredder: 1/1"
    and objectives[3].text.fs.text == "???" and objectives[4].text.fs.text == "Defeat Mr. Smite: 1/1"
    and objectives[5].text.fs.text == "Defeat Edwin VanCleef: 0/1" and objectives[1].text.fs.color[4] == duty.DONE)
duty.RUN.most = 2
settle()
check("with more than fit, the ??? rows go, then the earliest defeated", block.used == 2
    and objectives[1].text.fs.text == "Defeat Mr. Smite: 1/1"
    and objectives[2].text.fs.text == "Defeat Edwin VanCleef: 0/1")
duty.RUN.most = most

XIVForeverDB.dutyDungeonBosses = "count"
settle()
check("By count lists every boss in a dungeon with six or fewer", block.used == 5
    and objectives[1].text.fs.text == "Defeat Rhahk'Zor: 1/1")
local listed = duty.RUN.listed
duty.RUN.listed = 4
settle()
check("and shows Progress in a bigger one", block.used == 2 and objectives[1].text.fs.text == "Duty Progress: 3/5")
duty.RUN.listed = listed

XIVForeverDB.dutyDungeonBosses = "last"
settle()
defeat(3)
check("Last defeated slides the one before away", duty.leaving.at ~= nil and duty.animator.shown and ghost.text.fs.shown)
XIVForeverDB.dutyDungeonBosses = nil
settle()
check("and switching away mid-slide stops it at once", duty.leaving.at == nil and not duty.animator.shown
    and not ghost.text.fs.shown)

check("a dungeon asks for no raid lock", raidLock.asked == 0)
instance = { kind = "raid", title = "Molten Core", map = 409, difficulty = 9 }
zoneText = "Molten Core"
settle()
check("in a raid, Bosses in raids applies, with Progress its default", block.name.text.fs.text == "Molten Core"
    and block.used == 2 and objectives[1].text.fs.text == "Duty Progress: 0/10"
    and objectives[2].text.fs.text == "Defeat Lucifron: 0/1")
XIVForeverDB.dutyRaidBosses = "all"
XIVForeverDB.dutyDungeonBosses = "progress"
settle()
check("each setting holds for its own kind of duty", block.used == duty.RUN.most
    and objectives[1].text.fs.text == "Defeat Lucifron: 0/1" and objectives[2].text.fs.text == "???")
XIVForeverDB.dutyRaidBosses = nil
XIVForeverDB.dutyDungeonBosses = nil
check("a raid asks the game for its lock once", raidLock.asked == 1)
fire("BOSS_KILL", 203, "Gehennas")
run(0.2)
check("the game's boss kill message counts too", objectives[1].text.fs.text == "Duty Progress: 1/10")
raidLock[201], raidLock[202] = true, true
fire("UPDATE_INSTANCE_INFO")
run(0.2)
check("bosses the raid lock says are down count, killed with you or not", objectives[1].text.fs.text == "Duty Progress: 3/10"
    and objectives[2].text.fs.text == "Defeat Garr: 0/1")
instance = { kind = "party", title = "Deadmines", map = 36, difficulty = 1 }
zoneText = "The Deadmines"
settle()
check("another instance starts its own run", block.rows[1].text.fs.text == "Defeat Rhahk'Zor: 0/1")

local startedAt = server
server = server + 754
XIVForeverDB.dutyTimer = true
settle()
local timing = duty.RUN.timer
local timer = block.timer.text.fs
local timerSize = A.scaled(timing.size)
local timerY = nameY - A.scaled(timing.below)
check("XIV+ Elapsed time: a clock under the name, counting from when you came in", block.timed and timer.shown
    and timer.text == "12:34" and timer.size == timing.size and near(timer.points.TOPRIGHT.x, textRight)
    and near(timer.points.TOPRIGHT.y, timerY + duty.ASCENT * timerSize))
local lift = duty.CAP * timerSize / 2 - duty.ASCENT * timerSize + timer:GetHeight() / 2
check("with the clock and the dungeon's icon to its left", block.clock.shown and block.dungeon.shown
    and block.clock.points.RIGHT.rel == timer and block.clock.points.RIGHT.relPoint == "LEFT"
    and near(block.clock.points.RIGHT.x, -timing.gap) and near(block.clock.points.RIGHT.y, lift)
    and block.dungeon.points.RIGHT.rel == block.clock and near(block.dungeon.points.RIGHT.x, -timing.apart)
    and block.clock.width == timing.clockSize and block.dungeon.width == timing.dungeonSize)
check("the bosses start a timer's gap below it", near(objectives[1].text.fs.points.TOPRIGHT.y,
    timerY - A.scaled(timing.after) + duty.ASCENT * stepSize))
local ticker = duty.ticker
local made = #ticking
check("a ticker moves it once a second", ticker == ticking[made] and ticker.every == timing.every and not ticker.cancelled)
server = server + 1
ticker.fn()
check("and moves the clock", timer.text == "12:35")
settle()
check("refreshing keeps the one ticker", #ticking == made and duty.ticker == ticker)
local own = XIVForeverCharDB.dutyRun
check("the start is kept with the character", own.map == 36 and own.entered == startedAt and own.left == nil)
defeat(1)
inInstance = false
zoneText = "Elwynn Forest"
settle()
check("leaving notes when and stops the ticker", own.left == server and ticker.cancelled and duty.ticker == nil)
check("Polestar's tracker comes back once the duty goes", PolestarDungeonTracker.shown)
server = server + 600
inInstance = true
instance.loading = true
settle()
check("a loading screen halfway in doesn't start another run", XIVForeverCharDB.dutyRun == own and own.left ~= nil)
instance.loading = nil
zoneText = "The Deadmines"
settle()
check("coming back within the hour keeps the time and the bosses", XIVForeverCharDB.dutyRun == own and own.left == nil
    and timer.text == "22:35" and duty.ticker ~= nil and objectives[1].text.fs.text == "Defeat Rhahk'Zor: 1/1")
fire("PLAYER_LOGOUT")
check("logging out inside notes when", own.left == server)
settle()
check("and logging back in there goes on", XIVForeverCharDB.dutyRun == own and own.left == nil)
fire("CHAT_MSG_SYSTEM", "The Deadmines has been reset.")
settle()
check("the game's reset message starts it again, bosses and all", XIVForeverCharDB.dutyRun ~= own and timer.text == "0:00"
    and objectives[1].text.fs.text == "Defeat Rhahk'Zor: 0/1")
own = XIVForeverCharDB.dutyRun
inInstance = false
settle()
server = server + timing.resume + 1
inInstance = true
settle()
check("so does an hour away", XIVForeverCharDB.dutyRun ~= own and timer.text == "0:00")
local last = duty.ticker
XIVForeverDB.dutyTimer = nil
settle()
check("Elapsed time off drops the clock and its ticker", not block.timed and not timer.shown and not block.clock.shown
    and not block.dungeon.shown and last.cancelled and duty.ticker == nil)

XIVForeverDB.dutyInstance = "hide"
settle()
check("In dungeons: Hide hides the duty too", not frame.shown)
defeat(2)
XIVForeverDB.dutyInstance = nil
settle()
check("but the bosses still count while it's hidden", objectives[2].text.fs.text == "Defeat Sneed's Shredder: 1/1")
XIVForeverDB.dutyDungeon = false
settle()
check("Duty information off drops it and the untracked dungeon quests", not block.header.text.fs.shown
    and not objectives[1].text.fs.shown and not block.rule.shown and rows[1].title.fs.text ~= "Red Silk Bandanas")
XIVForeverDB.dutyDungeon = nil
inInstance = false
zoneText = "Elwynn Forest"
runQuests[1] = nil
quests[104] = nil
settle()
check("outside a dungeon there's no duty", not block.header.text.fs.shown and not block.rule.shown)

XIVForeverDB.dutyPanel = true
settle()
check("XIV+ background behind the list", duty.live.backdrop[1].shown and duty.live.backdrop[2].vertex[1] == 0)
XIVForeverDB.dutyPanel = nil
settle()
check("off by default", not duty.live.backdrop[1].shown)

quests[101].item = { link = "|Hitem:5395|h[Pick]|h", texture = "Interface\\Icons\\Pick" }
watched = { 101 }
settle()
local item = rows[1].item
check("a key item sits between the name and the icon", item.shown and item.texture == "Interface\\Icons\\Pick"
    and near(item.points.CENTER.x, textRight - duty.ITEM / 2)
    and near(rows[1].title.fs.points.TOPRIGHT.x, textRight - duty.ITEM - duty.ITEM_GAP))
local button = _G.XIVForeverDutyItem1
check("with a secure button over it that uses the item", button and button.template == "SecureActionButtonTemplate"
    and button.attributes.type == "item" and button.attributes.item == quests[101].item.link and button.shown
    and button.points.BOTTOMLEFT.rel == UIParent)
combat = true
quests[101].item = nil
settle()
check("in a fight the button waits", button.shown and not rows[1].item.shown)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("and goes once it's over", not button.shown)
XIVForeverDB.dutyItems = false
quests[101].item = { link = "|Hitem:5395|h[Pick]|h", texture = "Interface\\Icons\\Pick" }
settle()
check("Key items off hides them", not rows[1].item.shown and not button.shown)
XIVForeverDB.dutyItems = nil
quests[101].item = nil

watched = {}
settle()
check("an empty list hides", not frame.shown)
Polestar.Nav.API = polestarApi
duty.preview()
check("a setting change shows samples for a moment, Polestar's step first", frame.shown
    and rows[1].title.fs.text == duty.SAMPLE_GUIDE.title and rows[2].title.fs.text == duty.SAMPLES[1].title)
check("sample quests take no clicks", rows[2].id < 0)
Polestar.Nav.API = nil
run(3.1)
check("then hides them", not frame.shown)

Polestar.Nav.API = polestarApi
local root, zoom = duty.sample(stage)
check("the side panel draws Polestar's step and sample quests, centred in the preview", root == duty.panel.root
    and root.points.CENTER and root.points.CENTER.rel == stage
    and duty.panel.rows[1].title.fs.text == duty.SAMPLE_GUIDE.title and duty.panel.rows[2].title.fs.text == duty.SAMPLES[1].title
    and zoom > 0)
made = #frames
duty.sample(stage)
check("drawing it again makes nothing new", #frames == made)
duty.sample(stage, "dungeon")
local sampleBlock = duty.panel.block
check("Duty information's sample opens with a dungeon run above the rest, listing every boss", sampleBlock.name.text.fs.text == duty.SAMPLE_RUN.name
    and sampleBlock.used == 6 and sampleBlock.rows[1].text.fs.text == "Defeat Rhahk'Zor: 1/1"
    and sampleBlock.rows[3].text.fs.text == "Defeat Gilnid: 0/1" and sampleBlock.rows[6].text.fs.text == "???" and sampleBlock.rule.shown
    and duty.panel.rowsUsed == 1 and duty.panel.rows[1].title.fs.text == duty.SAMPLES[duty.SAMPLE_RUN.quest].title)
XIVForeverDB.dutyDungeonBosses = "progress"
duty.sample(stage, "dungeon")
check("and follows Bosses in dungeons: Progress counts them", sampleBlock.used == 2
    and sampleBlock.rows[1].text.fs.text == "Duty Progress: 2/6" and sampleBlock.rows[2].text.fs.text == "Defeat Gilnid: 0/1")
XIVForeverDB.dutyDungeonBosses = "last"
duty.sample(stage, "dungeon")
check("Last defeated keeps only the last one", sampleBlock.used == 5
    and sampleBlock.rows[1].text.fs.text == "Defeat Sneed's Shredder: 1/1" and sampleBlock.rows[2].text.fs.text == "Defeat Gilnid: 0/1")
XIVForeverDB.dutyDungeonBosses = nil
duty.sample(stage, "raid")
check("Bosses in raids previews a raid, counted by default, with no quests", sampleBlock.name.text.fs.text == duty.SAMPLE_RAID.name
    and sampleBlock.used == 2 and sampleBlock.rows[1].text.fs.text == "Duty Progress: 3/10"
    and sampleBlock.rows[2].text.fs.text == "Defeat Garr: 0/1" and duty.panel.rowsUsed == 0)
XIVForeverDB.dutyRaidBosses = "all"
duty.sample(stage, "raid")
check("listing every boss, the raid sample keeps to the eight lines that fit", sampleBlock.used == duty.RUN.most
    and sampleBlock.rows[1].text.fs.text == "Defeat Lucifron: 1/1" and sampleBlock.rows[4].text.fs.text == "Defeat Garr: 0/1"
    and sampleBlock.rows[8].text.fs.text == "???")
XIVForeverDB.dutyRaidBosses = nil
XIVForeverDB.dutyTimer = true
duty.sample(stage, "dungeon")
check("with Elapsed time on it shows a clock too", sampleBlock.timed and sampleBlock.timer.text.fs.shown
    and sampleBlock.timer.text.fs.text == "12:34")
XIVForeverDB.dutyTimer = nil
duty.sample(stage)
check("the other rows' samples leave it out", not sampleBlock.header.text.fs.shown and not sampleBlock.timer.text.fs.shown)
Polestar.Nav.API = nil

loaded.DaylightUI_Quests = true
loaded.Questie = false
watched = { 101 }
settle()
check("DaylightUI's tracker can't be turned off without Questie, so the list steps aside", not frame.shown
    and duty.note():find("Questie") ~= nil)
loaded.DaylightUI_Quests = nil
loaded.Questie = true
settle()
check("and comes back without it", frame.shown)

XIVForeverDB.dutyList = "game"
duty.changed()
check("Default hides the list and gives the game's tracker its look back", not frame.shown and T.alpha == 1
    and T.mouse and T.Header.MinimizeButton.mouse and not T.NineSlice.mouse)
check("and turns Questie's tracker back on", Questie.db.profile.trackerEnabled == true and XIVForeverDB.dutyQuestie == nil)
XIVForeverDB.dutyList = nil
duty.changed()

local progress = ns.QuestProgress
local line = _G.XIVForeverQuestProgress
local function shownLines()
    local count = 0
    for _, l in ipairs(progress.lines) do if l.shownAt then count = count + 1 end end
    return count
end
check("quest progress takes the game's yellow quest lines", BLACK_LISTED_MESSAGE_TYPES[301] == true
    and BLACK_LISTED_MESSAGE_TYPES[307] == true and progress.written[306] == nil)
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 5/10")
local first = progress.lines[1].text
local function bandY(i) return progress.lines[progress.order[i]].band[2].points.CENTER.y end
check("a kill shows mid-screen in blue, with the game's sound", line.shown and first.fs.text == "Kobold Vermin slain: 5/10"
    and near(first.fs.color[1], 165 / 255) and sounds[#sounds] == 1101)
check("over a deep blue band", progress.lines[1].band[2].shown and near(progress.lines[1].band[2].vertex[3], 128 / 255))
local pixel = 768 / 1440
local function onPixel(origin, offset) local n = (origin + offset) / pixel return math.abs(n - math.floor(n + 0.5)) < 1e-6 end
local lx, ly = line:GetCenter()
local top = first.fs.points.TOPLEFT
check("the band's middle 89 px above the middle of the screen, the baseline 82", line.points.CENTER.relPoint == "CENTER"
    and line.points.CENTER.y == 89 and near(bandY(1), 0) and math.abs(top.y - (0.88 - 0.391) * 14.5) <= pixel / 2
    and math.abs(top.x + first.fs:GetStringWidth() / 2) <= pixel / 2)
check("the text sits on whole screen pixels, drawn from its left and top edges", onPixel(lx, top.x) and onPixel(ly, top.y)
    and first.fs.justifyH == "LEFT" and first.fs.justifyV == "TOP" and first.rings[1].copies[3].justifyH == "LEFT")
check("and so does its pale edge", near(first.rings[1].copies[1].points.CENTER.x, 2 * pixel)
    and first.rings[1].copies[1].points.CENTER.y == 0 and near(first.rings[1].copies[5].points.CENTER.x, pixel)
    and near(first.rings[1].copies[5].points.CENTER.y, pixel))
check("the band shows at once, the text not yet", first.fs.color[4] == 0 and progress.lines[1].band[2].vertex[4] == 1)
line.scripts.OnUpdate()
check("the update in the same frame as the kill keeps the line", line.shown and progress.lines[1].shownAt ~= nil)
now = now + 0.15
line.scripts.OnUpdate()
check("the text waits a quarter second", first.fs.color[4] == 0 and progress.lines[1].band[2].vertex[4] == 1)
now = now + 0.2
line.scripts.OnUpdate()
check("then fades in", near(first.fs.color[4], 0.5) and progress.lines[1].band[2].vertex[4] == 1)
now = now + 3
line.scripts.OnUpdate()
check("holding", first.fs.color[4] == 1)
now = now + 0.7
line.scripts.OnUpdate()
check("then gone", not line.shown)
XIVForeverDB.progressHold = 6
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 6/10")
now = now + 5
line.scripts.OnUpdate()
check("Time shown keeps it longer", line.shown)
fire("UI_INFO_MESSAGE", 302, "Gold Dust: 1/10")
check("a new line goes under the one showing", shownLines() == 2
    and progress.lines[progress.order[2]].text.fs.text == "Gold Dust: 1/10" and near(bandY(2), -1.79 * 14.5))
now = now + 1.48
line.scripts.OnUpdate()
check("as the older one fades out", progress.lines[progress.order[1]].text.fs.color[4] < 1
    and progress.lines[progress.order[1]].band[2].vertex[4] < 1 and near(bandY(2), -1.79 * 14.5))
now = now + 0.05
line.scripts.OnUpdate()
check("the newer one moves up into its place", near(bandY(2), -1.79 * 14.5 / 2))
now = now + 0.06
line.scripts.OnUpdate()
check("and settles there", shownLines() == 1 and near(bandY(1), 0))
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 7/10")
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 8/10")
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 9/10")
now = now + 0.2
line.scripts.OnUpdate()
check("three at most, the newest at the bottom and the oldest dropped", shownLines() == 3
    and progress.lines[progress.order[1]].text.fs.text == "Kobold Vermin slain: 7/10"
    and progress.lines[progress.order[3]].text.fs.text == "Kobold Vermin slain: 9/10"
    and near(bandY(1), 0) and near(bandY(3), -2 * 1.79 * 14.5))
XIVForeverDB.progressStack = "replace"
fire("UI_INFO_MESSAGE", 302, "Gold Dust: 2/10")
check("XIV+ Replace takes the place of every line showing", shownLines() == 1
    and progress.lines[progress.order[1]].text.fs.text == "Gold Dust: 2/10" and near(bandY(1), 0))
XIVForeverDB.progressStack = nil
XIVForeverDB.progressHold = nil
check("its text matches the game's yellow line: Axis 14.5 in the game's UI units", first.fs.size == 14.5 and line.scale == 1)
XIVForeverDB.progressScale = 125
progress.layout()
check("Element Size 125% draws it at XIV's size, in the same place", line.scale == 1.25
    and near(line.points.CENTER.y, 89 / 1.25))
XIVForeverDB.progressScale = nil
progress.layout()
now = now + 20
line.scripts.OnUpdate()
fire("UI_INFO_MESSAGE", 50, "Not enough rage")
check("other lines are left to the game", not line.shown)
suppressed = true
fire("UI_INFO_MESSAGE", 302, "Wolf Pelt: 2/4")
check("not while the game holds its messages back", not line.shown)
suppressed = false
XIVForeverDB.progressKinds = "objectives"
fire("UI_INFO_MESSAGE", 307, "Kobold Camp Cleanup completed.")
check("Lines: Objectives leaves out quests completed", not line.shown)
XIVForeverDB.progressKinds = nil
local heard = #sounds
XIVForeverDB.progressSound = false
fire("UI_INFO_MESSAGE", 307, "Kobold Camp Cleanup completed.")
check("Sound off keeps it quiet", line.shown and #sounds == heard)
XIVForeverDB.progressSound = nil
XIVForeverDB.progressColor = "e64545"
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 10/10")
now = now + 0.2
line.scripts.OnUpdate()
check("Color takes a picked color with a darker glow", progress.lines[progress.order[1]].text.fs.color[1] > 0.5
    and progress.lines[progress.order[1]].text.fs.color[2] < 0.5)
XIVForeverDB.progressColor = nil
XIVForeverDB.questProgress = false
progress.changed()
check("turned off, the game's lines come back and others' entries stay", BLACK_LISTED_MESSAGE_TYPES[301] == nil
    and BLACK_LISTED_MESSAGE_TYPES[306] == true and BLACK_LISTED_MESSAGE_TYPES[50] == true and not line.shown)
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 6/10")
check("and nothing shows", not line.shown and progress.sample(stage) == nil)
XIVForeverDB.questProgress = nil
progress.changed()
local proot = progress.sample(stage)
check("the side panel shows the sample lines, centred in the preview", proot == progress.panel.root
    and proot.points.CENTER and proot.points.CENTER.rel == stage
    and progress.panel.lines[1].text.fs.text == progress.SAMPLES[1] and progress.panel.lines[3].text.fs.shown
    and progress.panel.lines[3].band[2].shown)
XIVForeverDB.progressStack = "replace"
progress.sample(stage)
check("and one with Replace", not progress.panel.lines[2].text.fs.shown and not progress.panel.lines[2].band[2].shown)
XIVForeverDB.progressStack = nil

local api = Polestar.Nav.API
Polestar.Nav.API = nil
root = duty.sample(stage)
check("without Polestar the samples leave its step out", duty.panel.rows[1].title.fs.text == duty.SAMPLES[1].title
    and duty.polestarNote() ~= nil)
Polestar.Nav.API = api


Polestar.Nav.API = polestarApi
quests[101].complete = false
quests[101].item = { link = "|Hitem:5395|h[Pick]|h", texture = "Interface\\Icons\\Pick" }
quests[102].item = nil
watched = { 101, 102 }
focused = 0
settle()
local header = _G.XIVForeverDutyNav
local menu = ns.HudMenu
local stops = duty.navRows
check("the cursor claims HUD Select (Back) and stops on each quest's name and each of its steps, as FFXIV's does",
    claims["duty-nav"] and claims["duty-nav"].PADBACK == "XIVForeverDutyOpen"
    and header:GetAttribute("xiv-count") == 6 and header:GetAttribute("xiv-guide-1") == 1
    and header:GetAttribute("xiv-item-2") == 1 and header:GetAttribute("xiv-button-2") == 2
    and header:GetAttribute("xiv-item-3") == nil and stops[3].kind == "step" and stops[3].step == 1
    and stops[4].kind == "quest" and stops[4].id == 102 and stops[6].step == 2)
check("Polestar's line offers to choose a guide when it has none", rows[1].title.fs.text == "Choose a guide")
press("XIVForeverDutyOpen")
local b = header.bindings
check("Back puts the cursor on the list with HUD Select's sound", header:GetAttribute("xiv-mode") == "list"
    and fired[#fired] == "switch")
check("and takes the D-pad, A, X and B", header:GetAttribute("xiv-mode") == "list"
    and header:GetAttribute("xiv-sel") == 1 and b.PADDUP == "XIVForeverDutyUp" and b.PADDDOWN == "XIVForeverDutyDown"
    and b.PAD1 == "XIVForeverDutyConfirm" and b.PAD3 == "XIVForeverDutySub" and b.PAD2 == "XIVForeverDutyCancel"
    and b.PADBACK == "XIVForeverDutyOpen")
local C = duty.cursor
check("FFXIV's hand points at the selected line on its own, with no glow", C.hand.shown and C.row == rows[1]
    and not rows[1].glow[1].shown and C.slideAt == 0)
local from = C.x
press("XIVForeverDutyDown")
check("D-pad down moves to the next quest", header:GetAttribute("xiv-sel") == 2 and C.row == rows[2]
    and not rows[2].glow[1].shown and fired[#fired] == "cursor")
check("and the hand slides there from where it was", C.slideAt == GetTime() and C.fromX == from and near(C.x, from))
press("XIVForeverDutyLeft")
check("left steps onto its key item, and A then uses it", header:GetAttribute("xiv-part") == "item"
    and header.bindings.PAD1 == "XIVForeverDutyItem2")
press("XIVForeverDutyRight")
check("right steps back to the quest", header:GetAttribute("xiv-part") == "title" and header.bindings.PAD1 == "XIVForeverDutyLog")
press("XIVForeverDutyDown")
press("XIVForeverDutyLeft")
check("down reaches the quest's step, which has no key item to step onto", header:GetAttribute("xiv-sel") == 3
    and header:GetAttribute("xiv-part") == "title" and C.row == rows[2] and C.step == 1)
local logButton, logQuest = _G.XIVForeverDutyLog, _G.XIVForeverDutyLogQuest
check("A runs a secure macro: the game's Quest Log button, then a click on the quest's own title in it",
    header.bindings.PAD1 == "XIVForeverDutyLog" and logButton:GetAttribute("type") == "macro"
    and logButton:GetAttribute("macrotext") == ns.DutyNav.LOG_MACRO and logQuest:GetAttribute("type") == "click")
titleButtons[101] = newObject("Button")
opened = nil
press("XIVForeverDutyLogQuest")
check("A on a step opens the quest's page, whose map shows where the quest is, all through the game's own buttons",
    logQuest:GetAttribute("clickbutton") == titleButtons[101] and opened == nil
    and header:GetAttribute("xiv-mode") == "list")
press("XIVForeverDutyUp")
logQuest:SetAttribute("clickbutton", nil)
press("XIVForeverDutyLogQuest")
check("A on a quest's name opens its page in the quest log, and leaves the focus alone",
    header.bindings.PAD1 == "XIVForeverDutyLog" and logQuest:GetAttribute("clickbutton") == titleButtons[101]
    and focused == 0 and opened == nil and header:GetAttribute("xiv-mode") == "list")
titleButtons[101] = nil
press("XIVForeverDutyLogQuest")
check("a quest the log doesn't list (under a closed header) leaves the log on its list", logQuest:GetAttribute("clickbutton") == nil)
titleButtons[101] = newObject("Button")
press("XIVForeverDutySub")
check("X opens a menu for it", header:GetAttribute("xiv-mode") == "menu" and menu.isOpen()
    and menu.stack[1].items[1].label == "Focus" and menu.stack[1].items[2].label == "Open in the quest log"
    and menu.stack[1].items[3].label == "Stop tracking" and header.bindings.PAD1 == "XIVForeverDutyMenuConfirm")
check("with the menu sound", fired[#fired] == "menu")
local box = menu.frame
local widest = #"Open in the quest log" * menu.TEXT_SIZE * 0.5
check("the menu is FFXIV's context menu: 22 rows, Axis 14, 17 before the text and 39 after, at the Duty List's size",
    menu.ROW_H == 22 and box.rows[1].label.size == 14 and near(box.width, 17 + widest + 39)
    and near(box.height, 6 * 22 + 2 * menu.PAD) and near(box.scale, 1)
    and near(box.rows[1].width, box.width) and not box.rows[7].shown)
check("its selected row is FFXIV's dark band, and the hand stands at its left edge",
    near(box.band.rest.width, box.width - 2 * menu.BAND.inset - ns.Window.BAND.cap)
    and near(box.band.left.points.TOPLEFT.y, -menu.PAD) and box.cursor.points.RIGHT.x <= menu.HAND_X)
press("XIVForeverDutyMenuDown")
check("on Open in the quest log, A takes the same secure route", header.bindings.PAD1 == "XIVForeverDutyMenuLog"
    and _G.XIVForeverDutyMenuLog:GetAttribute("macrotext") == ns.DutyNav.LOG_MACRO)
press("XIVForeverDutyMenuUp")
check("and the other entries keep the menu's own A", header.bindings.PAD1 == "XIVForeverDutyMenuConfirm")
press("XIVForeverDutyMenuDown")
opened = nil
press("XIVForeverDutyMenuLog")
check("its entries do what they say, then the cursor is back on the list", opened == nil and not menu.isOpen()
    and header:GetAttribute("xiv-mode") == "list" and header.bindings.PAD1 == "XIVForeverDutyLog"
    and header:GetAttribute("xiv-menu-log") == nil and fired[#fired] == "accept")
ns.oursUp = true
ns.DutyNav.refresh()
check("with our map in charge, A on a quest goes to our map, without the game's quest log", header.bindings.PAD1 == "XIVForeverDutyMap")
opened = nil
_G.XIVForeverDutyMap.scripts.OnClick(_G.XIVForeverDutyMap)
check("and opens that quest there", ns.logged == 101 and opened == nil and header:GetAttribute("xiv-mode") == "list")
press("XIVForeverDutySub")
press("XIVForeverDutyMenuDown")
check("Open in the quest log is a plain entry then", menu.stack[1].items[2].label == "Open in the quest log"
    and header.bindings.PAD1 == "XIVForeverDutyMenuConfirm")
ns.logged = nil
press("XIVForeverDutyMenuConfirm")
check("and opens our map as well", ns.logged == 101 and opened == nil and not menu.isOpen())
ns.oursUp = false
ns.DutyNav.refresh()
check("and back with the game's map, A takes the game's route again", header.bindings.PAD1 == "XIVForeverDutyLog")

press("XIVForeverDutySub")
press("XIVForeverDutyCancel")
check("B closes the menu first", not menu.isOpen() and header:GetAttribute("xiv-mode") == "list")

press("XIVForeverDutySub")
check("Esc closes the menu too, while it's open, on the key's press so the game never sees it",
    overrides[menu.frame].ESCAPE == menu.BACK and menu.frame.back.clicks[1] == "AnyDown")
menu.frame.back.scripts.OnClick(menu.frame.back)
check("and lets go of Esc after", not menu.isOpen() and overrides[menu.frame] == nil
    and header:GetAttribute("xiv-mode") == "list")
press("XIVForeverDutySub")
menu.frame.over = true
fire("GLOBAL_MOUSE_DOWN", "LeftButton")
check("a click on the menu keeps it open", menu.isOpen())
menu.frame.over = false
fire("GLOBAL_MOUSE_DOWN", "LeftButton")
check("a click anywhere else closes it", not menu.isOpen() and overrides[menu.frame] == nil
    and header:GetAttribute("xiv-mode") == "list")
press("XIVForeverDutySub")
menu.frame.scripts.OnMouseWheel(menu.frame, 1)
check("the wheel stops at the top", menu.stack[1].index == 1)
menu.frame.scripts.OnMouseWheel(menu.frame, -1)
menu.frame.scripts.OnMouseWheel(menu.frame, -1)
check("and moves one entry per notch", menu.stack[1].index == 3)
press("XIVForeverDutyCancel")

press("XIVForeverDutyUp")
press("XIVForeverDutyConfirm")
local picks = menu.stack[1].items
check("A on Polestar's line lists guides: the zone guide, suggestions and all of them", header:GetAttribute("xiv-mode") == "menu"
    and picks[1].label == "Zone guide: Elwynn Forest" and picks[2].label == "Westfall (10-20)"
    and picks[3].label == "Elwynn Forest (1-10)" and picks[4].label == "All guides")
check("entries that open another menu wear FFXIV's arrow", menu.frame.rows[4].arrow.shown
    and not menu.frame.rows[1].arrow.shown)
press("XIVForeverDutyMenuDown")
press("XIVForeverDutyMenuConfirm")
check("picking one switches Polestar to it", current == byId.westfall and not menu.isOpen())
settle()
check("and Polestar's line names it", rows[1].title.fs.text == "Westfall")
press("XIVForeverDutyConfirm")
check("the current guide is marked, and the cursor starts on it", menu.stack[1].items[2].current == true
    and menu.stack[1].index == 2)
for _ = 1, 2 do press("XIVForeverDutyMenuDown") end
press("XIVForeverDutyMenuConfirm")
run(0)
local categories = menu.stack[2] and menu.stack[2].items
check("All guides opens their categories, for your side only, Leveling first", header:GetAttribute("xiv-mode") == "menu"
    and categories and categories[1].label == "Leveling" and categories[2].label == "Professions" and #categories == 2)
press("XIVForeverDutyMenuConfirm")
run(0)
local leveling = menu.stack[3].items
check("then the guides, lowest level first", #leveling == 2 and leveling[1].label == "Elwynn Forest (1-10)"
    and leveling[2].label == "Westfall (10-20)" and leveling[2].current)
press("XIVForeverDutyCancel")
run(0)
check("B steps back a level", #menu.stack == 2 and header:GetAttribute("xiv-mode") == "menu")
press("XIVForeverDutyCancel")
press("XIVForeverDutyCancel")
run(0)
check("and out", not menu.isOpen() and header:GetAttribute("xiv-mode") == "list")
press("XIVForeverDutySub")
local actions = menu.stack[1].items
check("X on Polestar's line: choose, plan the zone, skip, postpone and open Polestar", actions[1].label == "Choose a guide"
    and actions[2].label == "Plan this zone" and actions[3].label == "Skip this step"
    and actions[4].label == "Postpone the focused quest" and actions[5].label == "Open Polestar")
press("XIVForeverDutyMenuDown")
press("XIVForeverDutyMenuConfirm")
check("Plan this zone opens the zone guide", zoneOpened == 1)

local said = {}
ns.say = function(text) said[#said + 1] = text end
local function openDungeons()
    press("XIVForeverDutyConfirm")
    menu.select(#menu.stack[1].items)
    press("XIVForeverDutyMenuConfirm")
    run(0)
end
openDungeons()
local guideList = menu.stack[1].items
check("the guide list ends with Polestar's dungeons", guideList[#guideList].label == "Dungeons")
local dungeons = menu.stack[2].items
check("Dungeons lists the ones for your level, not the other side's city dungeon, then all of them and the raids",
    #dungeons == 4 and dungeons[1].label == "The Deadmines (17-26)" and dungeons[2].label == "Wailing Caverns (17-24)"
    and dungeons[3].label == "All dungeons" and dungeons[4].label == "Raids")
press("XIVForeverDutyMenuConfirm")
run(0)
local deadmines = menu.stack[3].items
check("a dungeon offers its hand-in guide while its quests are in your log, its pick-up guide, the way in and its page",
    #deadmines == 4 and deadmines[1].label == "No quests to hand in yet" and deadmines[1].disabled
    and deadmines[2].label == "Pick up the quests" and not deadmines[2].disabled
    and deadmines[3].label == "Guide me to the entrance" and deadmines[4].label == "Open in Polestar")
press("XIVForeverDutyMenuDown")
press("XIVForeverDutyMenuConfirm")
check("Pick up the quests opens Polestar's pick-up guide", dungeonCalls[#dungeonCalls] == "pickup deadmines"
    and not menu.isOpen() and header:GetAttribute("xiv-mode") == "list")
openDungeons()
press("XIVForeverDutyMenuDown")
press("XIVForeverDutyMenuConfirm")
run(0)
local wailing = menu.stack[3].items
check("with nothing to take, it says so and won't open", wailing[1].label == "Nothing to pick up" and wailing[1].disabled
    and wailing[2].label == "Guide me to the entrance")
press("XIVForeverDutyMenuConfirm")
check("choosing it is blocked", fired[#fired] == "blocked" and menu.isOpen())
press("XIVForeverDutyMenuDown")
press("XIVForeverDutyMenuConfirm")
check("Guide me to the entrance points Polestar's arrow at the way in", dungeonCalls[#dungeonCalls] == "goto wailing")
openDungeons()
menu.select(3)
press("XIVForeverDutyMenuConfirm")
run(0)
local everything = menu.stack[3].items
check("All dungeons lists every dungeon by level, raids left out", #everything == 4
    and everything[1].label == "Ragefire Chasm (13-22)" and everything[4].label == "Uldaman (35-47)")
press("XIVForeverDutyMenuDown")
press("XIVForeverDutyMenuConfirm")
run(0)
tabsFull = true
press("XIVForeverDutyMenuDown")
press("XIVForeverDutyMenuConfirm")
check("with six Polestar tabs open it says so", fired[#fired] == "blocked" and said[#said]:find("six guides") ~= nil)
tabsFull = false

combat = true
press("XIVForeverDutyConfirm")
check("guides wait for the fight to end", not menu.isOpen() and fired[#fired] == "blocked"
    and header:GetAttribute("xiv-mode") == "list")
press("XIVForeverDutyDown")
press("XIVForeverDutySub")
check("in a fight the quest menu leaves out the quest log", menu.stack[1].items[2].label == "Stop tracking")
press("XIVForeverDutyCancel")
logQuest:SetAttribute("clickbutton", nil)
press("XIVForeverDutyLogQuest")
check("in a fight A still opens the quest log, on its list, since buttons can't be retargeted then",
    header.bindings.PAD1 == "XIVForeverDutyLog" and logQuest:GetAttribute("clickbutton") == nil)
combat = false

press("XIVForeverDutyCancel")
check("B leaves the list and gives the buttons back", header:GetAttribute("xiv-mode") == nil and next(header.bindings) == nil
    and not C.hand.shown and fired[#fired] == "leaveHud")
check("and the hand can still be placed once more in the frame it left", pcall(duty.pointer.scripts.OnUpdate))
press("XIVForeverDutyOpen")
press("XIVForeverDutyOpen")
check("HUD Select again leaves too, with its own sound each time", header:GetAttribute("xiv-mode") == nil
    and fired[#fired] == "switch" and fired[#fired - 1] == "switch")
check("HUD Select gives Back to the game's Focus UI while a game window is up", yielding["duty-nav"] == true)
press("XIVForeverDutyOpen")
ns.Binds.stepped.PADBACK = "TOGGLEUIFOCUS"
commit()
check("a game window or pop-up taking Back ends the cursor", header:GetAttribute("xiv-mode") == nil
    and next(header.bindings) == nil and not C.hand.shown)
ns.Binds.stepped.PADBACK = nil
press("XIVForeverDutyOpen")
press("XIVForeverDutySub")
ns.DutyNav.leave()
check("opening the main menu ends HUD Select, its quest menu and its bindings", header:GetAttribute("xiv-mode") == nil
    and next(header.bindings) == nil and not menu.isOpen() and not C.hand.shown)
settle()
check("and a refresh after doesn't take the buttons again", next(header.bindings) == nil)
local mainMenu = CreateFrame("Frame")
ns.DutyNav.watchMenu(mainMenu)
mainMenu.shown = true
press("XIVForeverDutyOpen")
check("HUD Select stays off while the main menu is open, whatever button it's on", header:GetAttribute("xiv-mode") == nil
    and next(header.bindings) == nil)
mainMenu.shown = false
press("XIVForeverDutyOpen")
check("and works again once it's closed", header:GetAttribute("xiv-mode") == "list")
header.bindings = {}
commit()
check("a binding change underneath puts the cursor's buttons back on top", header.bindings.PADDUP == "XIVForeverDutyUp"
    and header.bindings.PAD1 == "XIVForeverDutyLog" and header.bindings.PAD2 == "XIVForeverDutyCancel")
header.bindings = {}
commit({ PADDUP = "QuestMapFrame", PAD1 = "QuestMapFrame" })
check("but a game window that opens over it keeps its buttons", next(header.bindings) == nil)
commit()
check("and the cursor has them back once the window closes", header.bindings.PADDUP == "XIVForeverDutyUp")
press("XIVForeverDutySub")
fire("PLAYER_REGEN_DISABLED")
check("a fight starting closes the quest menu and hands the buttons back to the list", not menu.isOpen()
    and header:GetAttribute("xiv-mode") == "list" and header:GetAttribute("xiv-sub") == nil
    and header.bindings.PAD1 == "XIVForeverDutyLog")
fire("PLAYER_REGEN_ENABLED")
press("XIVForeverDutyCancel")

fire("PLAYER_REGEN_DISABLED")
combat = true
XIVForeverDB.dutySort = "near"
quests[101].distance = 900
settle()
check("in a fight the order holds still so the cursor stays on the same quests", rows[2].title.fs.text == "Kobold Camp Cleanup")
combat = false
fire("PLAYER_REGEN_ENABLED")
run(0.2)
check("and follows the order again after", rows[2].title.fs.text == "The Defias Brotherhood")
XIVForeverDB.dutySort = nil

ns.DutyNav.box(true)
press("XIVForeverDutyOpen")
check("HUD Select stops on a voiced text box first: X pauses, Y replays, B stops, the D-pad stays with the game",
    header:GetAttribute("xiv-mode") == "box" and talkFocus and header.bindings.PAD3 == "XIVForeverTalkPause"
    and header.bindings.PAD4 == "XIVForeverTalkReplay" and header.bindings.PAD2 == "XIVForeverDutyCancel"
    and header.bindings.PADDUP == nil and header.bindings.PAD1 == nil and not C.hand.shown and fired[#fired] == "switch")
XIVForeverTalkPause.scripts.OnClick(XIVForeverTalkPause)
XIVForeverTalkReplay.scripts.OnClick(XIVForeverTalkReplay)
check("its buttons pause and replay the voice", voiceKeys[1] == "pause" and voiceKeys[2] == "replay")
windowsUp = true
commit()
check("the Duty List comes before game windows", header.bindings.PADBACK == "XIVForeverDutyOpen")
press("XIVForeverDutyOpen")
check("HUD Select again moves on to the Duty List", header:GetAttribute("xiv-mode") == "list" and not talkFocus
    and C.hand.shown and header.bindings.PAD3 == "XIVForeverDutySub")
check("and from there leaves the key to the game, whose command must never be bound", header.bindings.PADBACK == nil
    and ns.Binds.owner.bindings.PADBACK == nil and header:GetAttribute("xiv-lent") == 1)
mapUp = true
ns.DutyNav.refresh()
check("by way of the paper map, if it's open", header.bindings.PADBACK == "XIVForeverMapFocus"
    and ns.Binds.owner.bindings.PADBACK == "XIVForeverDutyOpen" and header:GetAttribute("xiv-lent") == nil)
fire("PLAYER_REGEN_DISABLED")
check("which a fight skips", header.bindings.PADBACK == nil and ns.Binds.owner.bindings.PADBACK == nil)
fire("PLAYER_REGEN_ENABLED")
mapUp = false
ns.DutyNav.refresh()
check("and closing it does too", header.bindings.PADBACK == nil and ns.Binds.owner.bindings.PADBACK == nil)
uiFocused = true
commit()
check("the game's window cursor taking over ends ours", header:GetAttribute("xiv-mode") == nil
    and next(header.bindings) == nil and not C.hand.shown)
uiFocused, windowsUp = false, false
commit()
press("XIVForeverDutyOpen")
press("XIVForeverDutyOpen")
check("with no game window up, HUD Select leaves after the Duty List", header:GetAttribute("xiv-mode") == "list")
press("XIVForeverDutyOpen")
check("and then leaves", header:GetAttribute("xiv-mode") == nil)
press("XIVForeverDutyOpen")
press("XIVForeverDutyCancel")
check("B on the text box stops the line and leaves", header:GetAttribute("xiv-mode") == nil and not talkFocus
    and voiceKeys[3] == "stop" and fired[#fired] == "leaveHud" and next(header.bindings) == nil)
press("XIVForeverDutyOpen")
ns.DutyNav.box(false)
check("the box closing ends its stop", header:GetAttribute("xiv-mode") == nil and not talkFocus
    and header:GetAttribute("xiv-box") == nil)
ns.DutyNav.box(true)
fire("PLAYER_REGEN_DISABLED")
press("XIVForeverDutyOpen")
check("in a fight HUD Select skips the box", header:GetAttribute("xiv-mode") == "list")
press("XIVForeverDutyCancel")
fire("PLAYER_REGEN_ENABLED")
check("and stops on it again after", header:GetAttribute("xiv-box") == 1)
ns.DutyNav.box(false)

local hitRow = rows[2]
hitRow.hit.scripts.OnClick(hitRow.hit, "RightButton")
check("right-clicking a quest opens the same menu", menu.isOpen() and hitRow.title.fs.text == "The Defias Brotherhood"
    and menu.stack[1].items[1].label == "Focus")
menu.close()
XIVForeverDB.dutyNav = false
settle()
check("Controller cursor off lets Back go", claims["duty-nav"] == nil)
mapUp = true
ns.DutyNav.refresh()
check("unless the paper map is open for it to reach", claims["duty-nav"].PADBACK == "XIVForeverMapFocus")
mapUp = false
ns.DutyNav.refresh()
check("until that closes", claims["duty-nav"] == nil)
XIVForeverDB.dutyNav = nil
settle()
check("turning it on again takes Back again", claims["duty-nav"].PADBACK == "XIVForeverDutyOpen")
ns.DutyNav.write({}, 0)
check("with nothing on the Duty List, Back stays with the game's windows", claims["duty-nav"] == nil)

print(failed and "SOME FAILED" or "ALL PASSED")
