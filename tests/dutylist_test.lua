local dir = arg[1]
local failed = false
local now = 100
local timers = {}
local combat = false
local fighting = false
local inInstance = false
local zoneText = "Elwynn Forest"
local shift, ctrl = false, false

GetTime = function() return now end
time = function() return now end
securecallfunction = function(fn, ...) return fn(...) end
InCombatLockdown = function() return combat end
UnitAffectingCombat = function() return fighting end
IsInInstance = function() return inInstance end
GetRealZoneText = function() return zoneText end
IsShiftKeyDown = function() return shift end
IsControlKeyDown = function() return ctrl end
local tickers = 0
C_Timer = {
    After = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end,
    NewTicker = function() tickers = tickers + 1 end,
}

local runBody
local function newObject(kind)
    local o = { kind = kind, shown = true, points = {}, scripts = {}, scale = 1, alpha = 1, mouse = true, children = {},
        attributes = {}, rect = { 1500, 700, 200, 14 } }
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:SetShown(v) self.shown = v and true or false end
    function o:IsShown() return self.shown end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:SetWidth(w) self.width = w end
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
    function o:IsMouseEnabled() return self.mouse end
    function o:GetChildren() return table.unpack(self.children) end
    function o:SetAlpha(v) self.alpha = v end
    function o:GetAlpha() return self.alpha end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:SetVertexColor(r, g, b) self.vertex = { r, g, b } end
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
    function o:Run(body) return runBody(body, "self", self) end
    function o:SetFrameRef(label, ref) self.refs = self.refs or {} self.refs[label] = ref end
    function o:GetFrameRef(label) return self.refs and self.refs[label] end
    function o:CallMethod(name, ...) return self[name](self, ...) end
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:HookScript(k, fn) self.scripts[k] = fn end
    function o:SetParent(p) self.parent = p end
    function o:GetRect() return self.rect[1], self.rect[2], self.rect[3], self.rect[4] end
    function o:CreateTexture() local t = newObject("Texture") t.rect = { 10, 20, 24, 24 } return t end
    function o:CreateFontString()
        local fs = newObject("FontString")
        fs.text = ""
        function fs:SetFont(path, size) self.font, self.size = path, size return true end
        function fs:SetShadowOffset() end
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

local frames = {}
CreateFrame = function(kind, name, parent, template)
    local o = newObject(kind)
    o.template = template
    if name then _G[name] = o end
    if parent then parent.children[#parent.children + 1] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject()
function UIParent:GetHeight() return 1080 end
function UIParent:GetWidth() return 1920 end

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
    SetSelectedQuest = function() end,
    RemoveQuestWatch = function(id)
        for i, w in ipairs(watched) do if w == id then table.remove(watched, i) return true end end
        return false
    end,
}
C_SuperTrack = {
    GetSuperTrackedQuestID = function() return focused end,
    SetSuperTrackedQuestID = function(id) focused = id end,
}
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
load("Core.lua")
ns.loadFont = function() return true end
ns.watchFonts = function() end
load("Appearance.lua")
load("GlowText.lua")
load("Layout.lua")
local fired = {}
ns.Sounds = { byKey = { questReady = { key = "questReady" } }, fire = function(event) fired[#fired + 1] = event.key end,
    cursor = function() fired[#fired + 1] = "cursor" end, accept = function() fired[#fired + 1] = "accept" end,
    back = function() fired[#fired + 1] = "back" end, blocked = function() fired[#fired + 1] = "blocked" end }
local claims = {}
local commitListeners = {}
ns.Binds = { claim = function(name, keys) claims[name] = keys end, release = function(name) claims[name] = nil end,
    onCommit = function(fn) commitListeners[#commitListeners + 1] = fn end }
local function commit(game) for _, fn in ipairs(commitListeners) do fn(game or {}) end end
ns.Pad = { baseKey = function(key) return (string.gsub(key, "^.*%-", "")) end }
local function place(region, parent, x, y) region:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y) end
ns.MenuView = {
    PARTS = { cursor = { file = "Cursor", w = 128, h = 128, rect = { 20, 108, 30, 104 } }, frame = {}, list = { gold = {} },
        radio = { on = {} } },
    TEXTURES = "Menu\\", POKE = { reach = 0.088 }, poke = function() return 0 end, FONT_BODY = "Axis", TEXT = { 1, 1, 1 },
    TEXT_LIFT = 1, PICK_CURSOR_W = 52, PICK_CURSOR_H = 44,
    draw = {
        image = function(parent) return parent:CreateTexture() end,
        text = function(parent) local fs = parent:CreateFontString() fs.size = 24 return fs end,
        place = place, placeLeft = place, placeCenter = place,
        nineSlice = function() return { pieces = {} } end, layoutNine = function() end, tintNine = function() end,
    },
}
load("NpcArt.lua")
load("QuestMarks.lua")
load("DutyList.lua")
load("HudMenu.lua")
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
check("the focused quest wears the gold ring", rows[3].ring[1].shown and not rows[1].ring[1].shown
    and near(rows[3].ring[1].coords[1], 152 / 256))
XIVForeverDB.dutyHighlight = "off"
settle()
check("Highlight off drops it", not rows[3].ring[1].shown)
XIVForeverDB.dutyHighlight = nil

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
shift = true
hit.scripts.OnClick(hit, "LeftButton")
shift = false
check("Shift-click stops tracking it", watched[2] == 102)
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
check("Polestar's quest wears the ring", rows[3].title.fs.text == "Kobold Camp Cleanup" and rows[3].ring[1].shown)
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

local stage = CreateFrame("Frame")
stage:SetSize(788, 340)
Polestar.Nav.API = polestarApi
local root, zoom = duty.sample(stage)
check("the side panel draws Polestar's step and sample quests", root == duty.panel.root
    and duty.panel.rows[1].title.fs.text == duty.SAMPLE_GUIDE.title and duty.panel.rows[2].title.fs.text == duty.SAMPLES[1].title
    and duty.panel.rows[2].ring[1].shown and zoom > 0)
local made = #frames
duty.sample(stage)
check("drawing it again makes nothing new", #frames == made)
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
check("a kill shows mid-screen in blue, with the game's sound", line.shown and first.fs.text == "Kobold Vermin slain: 5/10"
    and near(first.fs.color[1], 160 / 255) and sounds[#sounds] == 1101)
check("above the middle of the screen", line.points.CENTER.relPoint == "CENTER" and line.points.CENTER.y == 83)
now = now + 0.05
line.scripts.OnUpdate()
check("fading in", near(first.fs.color[4], 0.5))
now = now + 3
line.scripts.OnUpdate()
check("holding", first.fs.color[4] == 1)
now = now + 0.6
line.scripts.OnUpdate()
check("then gone", not line.shown)
XIVForeverDB.progressHold = 6
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 6/10")
now = now + 5
line.scripts.OnUpdate()
check("Time shown keeps it longer", line.shown)
fire("UI_INFO_MESSAGE", 302, "Gold Dust: 1/10")
check("a new line replaces the old one", shownLines() == 1 and progress.lines[progress.order[1]].text.fs.text == "Gold Dust: 1/10")
XIVForeverDB.progressStack = "stack"
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 7/10")
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 8/10")
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 9/10")
local newest = progress.lines[progress.order[3]].text.fs
local oldest = progress.lines[progress.order[1]].text.fs
check("XIV+ Stack keeps three, the newest at the bottom", shownLines() == 3 and newest.text == "Kobold Vermin slain: 9/10"
    and newest.points.CENTER.y == 0 and oldest.points.CENTER.y > 0)
XIVForeverDB.progressStack = nil
XIVForeverDB.progressHold = nil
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
check("the side panel shows a sample line", proot == progress.panel.root
    and progress.panel.lines[1].text.fs.text == progress.SAMPLES[1] and not progress.panel.lines[2].text.fs.shown)
XIVForeverDB.progressStack = "stack"
progress.sample(stage)
check("and three when stacking", progress.panel.lines[3].text.fs.shown)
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
check("the cursor claims HUD Select (Back) and knows the rows", claims["duty-nav"] and claims["duty-nav"].PADBACK == "XIVForeverDutyOpen"
    and header:GetAttribute("xiv-count") == 3 and header:GetAttribute("xiv-guide-1") == 1
    and header:GetAttribute("xiv-item-2") == 1 and header:GetAttribute("xiv-item-3") == nil)
check("Polestar's line offers to choose a guide when it has none", rows[1].title.fs.text == "Choose a guide")
press("XIVForeverDutyOpen")
local b = header.bindings
check("Back puts the cursor on the list and takes the D-pad, A, X and B", header:GetAttribute("xiv-mode") == "list"
    and header:GetAttribute("xiv-sel") == 1 and b.PADDUP == "XIVForeverDutyUp" and b.PADDDOWN == "XIVForeverDutyDown"
    and b.PAD1 == "XIVForeverDutyConfirm" and b.PAD3 == "XIVForeverDutySub" and b.PAD2 == "XIVForeverDutyCancel"
    and b.PADBACK == "XIVForeverDutyOpen")
local C = duty.cursor
check("FFXIV's hand points at the selected line, with its soft glow", C.hand.shown and C.row == rows[1] and rows[1].glow[1].shown)
press("XIVForeverDutyDown")
check("D-pad down moves to the next quest", header:GetAttribute("xiv-sel") == 2 and C.row == rows[2]
    and not rows[1].glow[1].shown and rows[2].glow[1].shown and fired[#fired] == "cursor")
press("XIVForeverDutyLeft")
check("left steps onto its key item, and A then uses it", header:GetAttribute("xiv-part") == "item"
    and header.bindings.PAD1 == "XIVForeverDutyItem2")
press("XIVForeverDutyRight")
check("right steps back to the quest", header:GetAttribute("xiv-part") == "title" and header.bindings.PAD1 == "XIVForeverDutyConfirm")
press("XIVForeverDutyDown")
press("XIVForeverDutyLeft")
check("a quest without an item stays put", header:GetAttribute("xiv-sel") == 3 and header:GetAttribute("xiv-part") == "title")
press("XIVForeverDutyUp")
press("XIVForeverDutyConfirm")
check("A focuses the quest", focused == 101 and header:GetAttribute("xiv-mode") == "list")
press("XIVForeverDutySub")
check("X opens a menu for it", header:GetAttribute("xiv-mode") == "menu" and menu.isOpen()
    and menu.stack[1].items[1].label == "Stop focusing" and menu.stack[1].items[2].label == "Open in the quest log"
    and menu.stack[1].items[3].label == "Stop tracking" and header.bindings.PAD1 == "XIVForeverDutyMenuConfirm")
press("XIVForeverDutyMenuDown")
press("XIVForeverDutyMenuConfirm")
check("its entries do what they say, then the cursor is back on the list", opened == 101 and not menu.isOpen()
    and header:GetAttribute("xiv-mode") == "list" and header.bindings.PAD1 == "XIVForeverDutyConfirm")
press("XIVForeverDutySub")
press("XIVForeverDutyCancel")
check("B closes the menu first", not menu.isOpen() and header:GetAttribute("xiv-mode") == "list")

press("XIVForeverDutyUp")
press("XIVForeverDutyConfirm")
local picks = menu.stack[1].items
check("A on Polestar's line lists guides: the zone guide, suggestions and all of them", header:GetAttribute("xiv-mode") == "menu"
    and picks[1].label == "Zone guide: Elwynn Forest" and picks[2].label == "Westfall (10-20)"
    and picks[3].label == "Elwynn Forest (1-10)" and picks[4].label == "All guides")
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

combat = true
press("XIVForeverDutyConfirm")
check("guides wait for the fight to end", not menu.isOpen() and fired[#fired] == "blocked"
    and header:GetAttribute("xiv-mode") == "list")
press("XIVForeverDutyDown")
press("XIVForeverDutySub")
check("in a fight the quest menu leaves out the quest log", menu.stack[1].items[2].label == "Stop tracking")
press("XIVForeverDutyCancel")
combat = false

press("XIVForeverDutyCancel")
check("B leaves the list and gives the buttons back", header:GetAttribute("xiv-mode") == nil and next(header.bindings) == nil
    and not C.hand.shown)
press("XIVForeverDutyOpen")
press("XIVForeverDutyOpen")
check("HUD Select again leaves too", header:GetAttribute("xiv-mode") == nil)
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
    and header.bindings.PAD1 == "XIVForeverDutyConfirm" and header.bindings.PAD2 == "XIVForeverDutyCancel")
header.bindings = {}
commit({ PADDUP = "QuestMapFrame", PAD1 = "QuestMapFrame" })
check("but a game window that opens over it keeps its buttons", next(header.bindings) == nil)
commit()
check("and the cursor has them back once the window closes", header.bindings.PADDUP == "XIVForeverDutyUp")
press("XIVForeverDutySub")
fire("PLAYER_REGEN_DISABLED")
check("a fight starting closes the quest menu and hands the buttons back to the list", not menu.isOpen()
    and header:GetAttribute("xiv-mode") == "list" and header:GetAttribute("xiv-sub") == nil
    and header.bindings.PAD1 == "XIVForeverDutyConfirm")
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

local hitRow = rows[2]
hitRow.hit.scripts.OnClick(hitRow.hit, "RightButton")
check("right-clicking a quest opens the same menu", menu.isOpen() and hitRow.title.fs.text == "The Defias Brotherhood"
    and menu.stack[1].items[1].label == "Focus")
menu.close()
XIVForeverDB.dutyNav = false
settle()
check("Controller cursor off lets Back go", claims["duty-nav"] == nil)
XIVForeverDB.dutyNav = nil

print(failed and "SOME FAILED" or "ALL PASSED")
