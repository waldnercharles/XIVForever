local dir = arg[1]
local failed = false
local now = 100
local timers = {}
local combat = false

GetTime = function() return now end
securecallfunction = function(fn, ...) return fn(...) end
InCombatLockdown = function() return combat end
C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end }

local function newObject(kind)
    local o = { kind = kind, shown = true, points = {}, scripts = {}, scale = 1, alpha = 1, mouse = true, children = {},
        attributes = {} }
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
    function o:RegisterEvent() end
    function o:RegisterForClicks(...) self.clicks = { ... } end
    function o:SetAttribute(k, v) self.attributes[k] = v end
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

local hooks = {}
hooksecurefunc = function(target, name, fn)
    local old = target[name]
    target[name] = function(...)
        old(...)
        fn(...)
    end
    hooks[name] = true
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
UnitQuestTrivialLevelRange = function() return 5 end
QUEST_WATCH_QUEST_READY = "Ready for turn-in"
FAILED = "Failed"
UNIT_LEVEL_TEMPLATE = "Level %d"

local quests = {}
local watched = {}
local function questOf(index) for _, q in pairs(quests) do if q.index == index then return q end end end
C_QuestLog = {
    GetNumQuestWatches = function() return #watched end,
    GetQuestIDForQuestWatchIndex = function(i) return watched[i] end,
    GetLogIndexForQuestID = function(id) return quests[id] and quests[id].index end,
    IsComplete = function(id) return quests[id].complete == true end,
    IsFailed = function(id) return quests[id].failed == true end,
    GetTitleForQuestID = function(id) return quests[id].title end,
    GetQuestTagInfo = function(id) return quests[id] and quests[id].tag end,
    RequestLoadQuestByID = function() end,
    GetNumQuestLogEntries = function() return 0 end,
    GetInfo = function() return nil end,
    IsQuestFlaggedCompleted = function() return false end,
    ReadyForTurnIn = function() return false end,
    UnitIsRelatedToActiveQuest = function() return false end,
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
local fontWatchers = {}
ns.watchFonts = function(fn) fontWatchers[#fontWatchers + 1] = fn end
load("Appearance.lua")
load("GlowText.lua")
load("Layout.lua")
load("NpcArt.lua")
load("QuestMarks.lua")
load("DutyList.lua")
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

XIVForeverDB = {}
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

quests[101] = { index = 3, title = "Kobold Camp Cleanup", steps = { { "4/10 Kobold Vermin slain", false } } }
quests[102] = { index = 5, title = "The Defias Brotherhood", tag = { tagID = 81 },
    steps = { { "Defias Hideout found", true }, { "0/1 Edwin VanCleef slain", false } } }
watched = { 101, 102 }
settle()
local rows = duty.live.rows
local A = ns.Appearance
local titleSize, stepSize = A.scaled(duty.TITLE.size), A.scaled(duty.STEP.size)
local textRight = -(duty.COLUMN + duty.ICON / 2)
local column = -duty.ICON / 2
local base = -duty.ASCENT * titleSize
check("tracked quests show, top right", frame.shown and frame.points.TOPRIGHT.relPoint == "TOPRIGHT"
    and frame.points.TOPRIGHT.x == -24 and frame.points.TOPRIGHT.y == -300)
check("the first quest's name tops the list, right-aligned in its cream", rows[1].title.fs.text == "Kobold Camp Cleanup"
    and rows[1].title.fs.justifyH == "RIGHT" and near(rows[1].title.fs.points.TOPRIGHT.x, textRight)
    and near(rows[1].title.fs.points.TOPRIGHT.y, 0) and near(rows[1].title.fs.color[1], 248 / 255))
local art = ns.NPC_ART.quest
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
check("a done step dims with a check", done.text.fs.color[4] == duty.DONE and near(done.chip.coords[1], 32 / 64)
    and done.chip.alpha == duty.DONE)
local after = base2 - A.scaled(duty.PITCH.first) - A.scaled(duty.PITCH.step)
check("the next step follows at its own pitch", near(rows[2].steps[2].text.fs.points.TOPRIGHT.y, after + duty.ASCENT * stepSize))
check("the list's box covers its lines", near(frame.height, -after + (1 - duty.ASCENT) * stepSize))

quests[101].steps[1] = { "4/10 Kobold Vermin slain in the depths of the Fargodeep Mine and the Jasperlode Mine near Goldshire", false }
settle()
local lines = rows[1].steps[1].text.fs:GetNumLines()
check("a long objective wraps, right-aligned", lines > 1 and rows[1].steps[1].text.fs.wrap
    and rows[1].steps[1].text.fs.width == duty.WRAP)
local wrapped = stepBase - (lines - 1) * duty.PITCH.line * stepSize - A.scaled(duty.PITCH.quest)
check("and pushes the next quest down by its extra lines", near(rows[2].title.fs.points.TOPRIGHT.y, wrapped + duty.ASCENT * titleSize))
quests[101].steps[1] = { "4/10 Kobold Vermin slain", false }

quests[101].complete = true
quests[101].completion = "Return to Marshal Dughan in Goldshire."
settle()
local report = art.cells.side.report
check("a finished quest shows the green check and where to turn it in", near(rows[1].mark.coords[1], report[1] / art.width)
    and rows[1].steps[1].text.fs.text == "Return to Marshal Dughan in Goldshire." and rows[1].used == 1)
quests[101].completion = nil
settle()
check("or the game's ready line", rows[1].steps[1].text.fs.text == "Ready for turn-in")
quests[101].complete = false

quests[103] = { index = 7, title = "Report to Goldshire", steps = {}, summary = "Speak with Marshal Dughan." }
watched = { 103, 101, 102 }
settle()
check("a quest with no objectives shows its summary", rows[1].steps[1].text.fs.text == "Speak with Marshal Dughan."
    and rows[1].used == 1)
XIVForeverDB.dutyCount = 2
settle()
check("Quests shown caps the list", duty.live.shown == 2 and not rows[3].title.fs.shown)
XIVForeverDB.dutyCount = nil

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
    and button.points.BOTTOMLEFT.rel == UIParent and button.width == 24)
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
duty.preview()
check("a setting change shows samples for a moment", frame.shown and rows[1].title.fs.text == duty.SAMPLES[1].title)
check("sample items get no button", not button.shown)
run(3.1)
check("then hides them", not frame.shown)

local stage = CreateFrame("Frame")
stage:SetSize(788, 340)
local root, zoom = duty.sample(stage)
check("the side panel draws sample quests", root == duty.panel.root and duty.panel.shown == 5
    and duty.panel.rows[2].title.fs.text == "The Defias Brotherhood" and zoom > 0)
local made = #frames
duty.sample(stage)
check("drawing it again makes nothing new", #frames == made)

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
check("quest progress takes the game's yellow quest lines", BLACK_LISTED_MESSAGE_TYPES[301] == true
    and BLACK_LISTED_MESSAGE_TYPES[307] == true and progress.written[306] == nil)
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 5/10")
check("a kill shows mid-screen in blue, with the game's sound", line.shown and progress.line.fs.text == "Kobold Vermin slain: 5/10"
    and near(progress.line.fs.color[1], 160 / 255) and sounds[#sounds] == 1101)
check("above the middle of the screen", line.points.CENTER.relPoint == "CENTER" and line.points.CENTER.y == 83)
now = now + 0.05
line.scripts.OnUpdate()
check("fading in", near(line.alpha, 0.5))
now = now + 3
line.scripts.OnUpdate()
check("holding", line.alpha == 1)
now = now + 0.6
line.scripts.OnUpdate()
check("then gone", not line.shown)
fire("UI_INFO_MESSAGE", 50, "Not enough rage")
check("other lines are left to the game", not line.shown)
suppressed = true
fire("UI_INFO_MESSAGE", 302, "Wolf Pelt: 2/4")
check("not while the game holds its messages back", not line.shown)
suppressed = false
XIVForeverDB.questProgress = false
progress.changed()
check("turned off, the game's lines come back and others' entries stay", BLACK_LISTED_MESSAGE_TYPES[301] == nil
    and BLACK_LISTED_MESSAGE_TYPES[306] == true and BLACK_LISTED_MESSAGE_TYPES[50] == true)
fire("UI_INFO_MESSAGE", 301, "Kobold Vermin slain: 6/10")
check("and nothing shows", not line.shown and progress.sample(stage) == nil)
XIVForeverDB.questProgress = nil
progress.changed()
local proot = progress.sample(stage)
check("the side panel shows a sample line", proot == progress.panel.root and progress.panel.line.fs.text == progress.SAMPLE)

print(failed and "SOME FAILED" or "ALL PASSED")
