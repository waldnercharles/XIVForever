local dir = arg[1]
local failed = false
local now = 100
local said = {}

local function newObject()
    local o = { shown = true, points = {}, scripts = {}, alpha = 1, width = 0, height = 0, scale = 1 }
    local methods = {}
    function methods:Show() self.shown = true end
    function methods:Hide() self.shown = false end
    function methods:SetShown(v) self.shown = v and true or false end
    function methods:SetIsFrameBuffer(v) self.whole = v and not self.shown end
    function methods:IsShown() return self.shown end
    function methods:SetSize(w, h) self.width, self.height = w, h end
    function methods:SetWidth(w) self.width = w end
    function methods:SetHeight(h) self.height = h end
    function methods:GetWidth() return self.width end
    function methods:GetHeight() return self.height end
    function methods:ClearAllPoints() self.points = {} end
    function methods:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel = rel, relPoint = relPoint, x = x, y = y } end
    function methods:SetAlpha(v) self.alpha = v end
    function methods:GetAlpha() return self.alpha end
    function methods:SetTexture(t) self.texture = t end
    function methods:SetRotation(r) self.rotation = r end
    function methods:SetScript(k, fn) self.scripts[k] = fn end
    function methods:CreateTexture() return newObject() end
    function methods:CreateLine() return newObject() end
    function methods:CreateMaskTexture() return newObject() end
    function methods:CreateFontString() return newObject() end
    function methods:SetText(t) assert(rawget(self, "font"), "FontString:SetText(): Font not set") self.text = t and tostring(t) end
    function methods:GetText() return self.text end
    function methods:SetTextColor(r, g, b, a) self.color = { r, g, b, a } end
    function methods:SetFont(path, size) self.font, self.fontSize = path, size end
    function methods:GetUnboundedStringWidth() return #(self.text or "") * self.fontSize * 0.6 end
    function methods:GetStringHeight() return self.fontSize * 1.2 end
    function methods:GetStringWidth() return #(self.text or "") * self.fontSize * 0.6 end
    function methods:SetScale(s) self.scale = s end
    function methods:SetFormattedText(f, ...) assert(rawget(self, "font"), "FontString:SetText(): Font not set") self.text = string.format(f, ...) end
    function methods:GetFrameLevel() return 1 end
    function methods:GetEffectiveScale() return 1 end
    function methods:GetLeft() return rawget(self, "left") or 0 end
    function methods:GetTop() return rawget(self, "top") or 0 end
    function methods:GetRight() return rawget(self, "right") or 0 end
    function methods:IsVisible() return self.shown end
    function methods:GetBottom() return rawget(self, "bottom") or 0 end
    function methods:GetScale() return self.scale end
    function methods:SetVertexColor(...) self.vertex = { ... } end
    function methods:SetTexCoord(...) self.coords = { ... } end
    function methods:EnableGamePadStick(v) self.stick = v end
    function methods:SetFrameLevel(v) self.level = v end
    function methods:SetFrameStrata(v) self.strata = v end
    function methods:GetName() return rawget(self, "name") end
    function methods:GetParent() return rawget(self, "parent") end
    function methods:GetHighlightTexture() self.highlight = rawget(self, "highlight") or newObject() return self.highlight end
    return setmetatable(o, { __index = function(_, key)
        return methods[key] or string.find(key, "^%u") and function() end or nil
    end })
end

local shaped = {}
local asks, gameArea = 0, 0.6
GetQuestPOIBlobCount = function(id) return shaped[id] or 0 end
GetQuestUiMapID = function() return _G.questHome or 1426 end

CreateFrame = function(kind, name, parent)
    local o = newObject()
    o.name, o.parent = name, parent
    if kind == "QuestPOIFrame" then
        function o:SetMapID(ui) self.ui = ui end
        function o:DrawNone() self.drawn = nil end
        function o:DrawBlob(id, on) assert(self.ui and on) self.drawn = id end
        function o:UpdateMouseOverTooltip(x, y)
            asks = asks + 1
            local ground = _G.gameGround
            if ground then
                local map = XIVForeverMaps[self.ui]
                local north, west = map.north - y * map.height, map.west - x * map.width
                return self.shown and north < ground[1] and north > ground[2] and west < ground[3] and west > ground[4] and self.drawn or nil
            end
            return self.shown and x > 0.4 and x < gameArea and y > 0.4 and y < 0.5 and self.drawn or nil
        end
    end
    if name then _G[name] = o end
    return o
end
UIParent = newObject()
function UIParent:GetHeight() return 1080 end
UIParent.width = 1920
MinimapCluster = newObject()
Minimap = newObject()
Minimap.width, Minimap.parent = 198, MinimapCluster
Minimap.points.CENTER = { rel = MinimapCluster, relPoint = "CENTER", x = 0, y = 0 }
function Minimap:GetPoint() for point, at in pairs(self.points) do return point, at.rel, at.relPoint, at.x, at.y end end
function Minimap:IsProtected() return rawget(self, "guarded") or false end
Minimap.zoom, Minimap.children = 2, {}
function Minimap:GetZoom() return self.zoom end
function Minimap:SetZoom(level) self.zoom = level end
function Minimap:GetZoomLevels() return 6 end
function Minimap:GetNumChildren() return #self.children end
function Minimap:GetChildren() return unpack(self.children) end
function Minimap:SetParent(to) self.parent = to end
function Minimap:SetIconScale(size) self.icons = size end
function Minimap:EnableMouse(on) self.mouse = on end
function Minimap:SetAlpha(alpha) self.faded = alpha == 0 end
SetCVar = function(name, value) Minimap[name] = value end
IsIndoors = function() return XIVForeverIndoors == true end
IsFalling = function() return false end
Enum = Enum or {}
Enum.GameRule = { HardcoreRuleset = 10, PvPRuleset = 201, RPRuleset = 202 }
local rules = {}
C_GameRules = { IsGameRuleActive = function(rule) assert(rule) return rules[rule] == true end }
local temps = {}
C_CVar = { GetCVar = function() return "0" end, SetTempCVar = function(name, value) temps[name] = value end,
    RemoveTempCVar = function(name) temps[name] = nil end }
local overrides, fight, ctrl = {}, false, false
InCombatLockdown = function() return fight end
IsControlKeyDown = function() return ctrl end
SetOverrideBindingClick = function(_, _, key, name) overrides[key] = name end
ClearOverrideBindings = function() overrides = {} end
tinsert = table.insert
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
GetTime = function() return now end
GOLD_AMOUNT_SYMBOL, SILVER_AMOUNT_SYMBOL, COPPER_AMOUNT_SYMBOL = "g", "s", "c"
GetLocale = function() return "enUS" end
local timers = {}
C_Timer = { After = function(delay, fn) if delay == 0 then fn() else timers[delay] = fn end end,
    NewTimer = function(delay, fn) timers[delay] = fn return { Cancel = function() timers[delay] = nil end } end }
CreateColor = function(...) return { ... } end
securecallfunction = function(fn, ...) return fn(...) end

local zoneNow = 1426
local zoneName = "Dun Morogh"
local position = { -5600, -500, 0, 0 }
local facing = 0.5
local speed = 0
C_Map = {
    GetBestMapForUnit = function() return zoneNow end,
    GetMapInfo = function(id)
        if id == 1426 then return { name = zoneName, parentMapID = 1415 } end
        if id == 1415 then return { name = "Eastern Kingdoms", parentMapID = 947 } end
        if id == 1429 then return { name = "Elwynn Forest", parentMapID = 1415 } end
        if id == 947 then return { name = "Azeroth", parentMapID = 946 } end
        if id == 1414 then return { name = "Kalimdor", parentMapID = 947 } end
        return nil
    end,
    GetAreaInfo = function(id)
        local areas = { [131] = "Kharanos", [134] = "Gol'Bolar Quarry", [136] = "", [38] = "Loch Modan", [12] = "Elwynn Forest", [11] = "Wetlands" }
        return areas[id] or (id >= 1000 and "Area " .. id or nil)
    end,
    CanSetUserWaypointOnMap = function() return true end,
}
local waypoint = nil
UiMapPoint = { CreateFromCoordinates = function(ui, x, y) return { ui = ui, x = x, y = y } end }
C_Map.SetUserWaypoint = function(point) waypoint = point end
C_Map.ClearUserWaypoint = function() waypoint = nil end
C_Map.GetUserWaypoint = function()
    return waypoint and { uiMapID = waypoint.ui, position = { x = waypoint.x, y = waypoint.y } }
end
local under, askedOf = nil, nil
C_Map.GetMapInfoAtPosition = function(ui) askedOf = ui return under and { mapID = under } or nil end
C_Map.GetUserWaypointPositionForMap = function(ui)
    if waypoint == nil or waypoint.ui ~= ui then return nil end
    return { GetXY = function() return waypoint.x, waypoint.y end }
end
local tracks = { { name = "Find Herbs", active = false }, { name = "Mailbox", active = true, texture = "Mailbox" } }
C_Minimap = { GetNumTrackingTypes = function() return #tracks end, GetTrackingInfo = function(index) return tracks[index] end,
    SetTracking = function(index, on) tracks[index].active = on end,
    SetDrawGroundTextures = function(on) Minimap.ground = on end, SetIgnoreRotateMinimap = function(on) Minimap.north = on end,
    SetMinimapInsetInfo = function(_, _, far) Minimap.rim = far end, ClearMinimapInsetInfo = function() Minimap.rim = nil end,
    GetViewRadius = function()
        local radii = IsIndoors() and { 150, 120, 90, 60, 40, 25 } or { 700 / 3, 200, 500 / 3, 400 / 3, 100, 200 / 3 }
        return radii[Minimap.zoom + 1]
    end }
local called = nil
AddonCompartmentFrame = { registeredAddons = { { text = "|cffe6b85cOpen|rMap", func = function(_, mouse) called = mouse.buttonName end } } }
local icon = { dataObject = { OnClick = function(_, button) called = "Hekili " .. button end } }
LibStub = function() return { GetButtonList = function() return { "Hekili", "OpenMap" } end, GetMinimapButton = function() return icon end } end
group = { raid = false, spots = {}, sub = {}, me = nil, offline = nil, class = {} }
MAX_PARTY_MEMBERS, MAX_RAID_MEMBERS = 4, 40
IsInRaid = function() return group.raid end
IsInGroup = function() return next(group.spots) ~= nil end
UnitExists = function(unit) return group.spots[unit] ~= nil end
UnitIsUnit = function(unit, other) return unit == group.me and other == "player" end
UnitIsConnected = function(unit) return unit ~= group.offline end
UnitClass = function(unit) return "", group.class[unit] end
RAID_CLASS_COLORS = RAID_CLASS_COLORS or {}
RAID_CLASS_COLORS.MAGE = { r = 0.25, g = 0.78, b = 0.92 }
UnitInSubgroup = function(unit) return group.sub[unit] == true end
NameUtil = { FormatUnitNameForDisplay = function(unit) return "Name of " .. unit end }
UnitPosition = function(unit)
    local at = unit ~= "player" and unit ~= group.me and assert(group.spots[unit], unit) or position
    return at[1], at[2], at[3], at[4]
end
GetPlayerFacing = function() return facing end
IsPlayerMoving = function() return speed > 0 end
GetSubZoneText = function() return "Kharanos" end
local spot = "Kharanos"
GetMinimapZoneText = function() return spot end
local cursorX, cursorY = 0, 0
GetCursorPosition = function() return cursorX, cursorY end
GetRealZoneText = function() return zoneName end

local pois = { [1426] = { { questID = 101, x = 0.5, y = 0.5 }, { questID = 102, x = 0.25, y = 0.75 } }, [1429] = {} }
local points = { [101] = { 1426, 0.5, 0.5 }, [102] = { 1426, 0.25, 0.75 }, [103] = { 1429, 0.4, 0.6 }, [104] = { 1453, 0.5, 0.5 } }
local log = {
    { isHeader = true, title = "Elwynn Forest" }, { title = "The Fargodeep Mine", questID = 103, level = 7 },
    { isHeader = true, title = "Dun Morogh" }, { title = "Dwarven Outfitters", questID = 101, level = 5 },
    { title = "Coldridge Valley Mail Delivery", questID = 102, level = 5 },
}
local watches = { 101 }
local waysOut = {}
C_QuestLog = {
    GetQuestsOnMap = function(ui) return pois[ui] end,
    IsComplete = function(id) return id == 102 end,
    GetNumQuestLogEntries = function() return #log, 3 end,
    GetMaxNumQuestsCanAccept = function() return 25 end,
    GetNumQuestWatches = function() return #watches end,
    GetQuestWatchType = function(id) for _, watch in ipairs(watches) do if watch == id then return 1 end end end,
    GetNextWaypointForMap = function(id, ui) if waysOut[id] and ui == 1426 then return waysOut[id][1], waysOut[id][2] end end,
    GetQuestIDForQuestWatchIndex = function(index) return watches[index] end,
    AddQuestWatch = function(id) watches[#watches + 1] = id end,
    RemoveQuestWatch = function(id) for i = #watches, 1, -1 do if watches[i] == id then table.remove(watches, i) end end end,
    GetInfo = function(index) return log[index] end,
    GetLogIndexForQuestID = function(id) for i, entry in ipairs(log) do if entry.questID == id then return i end end end,
    GetTitleForQuestID = function(id) for _, entry in ipairs(log) do if entry.questID == id then return entry.title end end end,
    GetQuestObjectives = function(id) return { { text = "Tough Wolf Meat: 4/8", type = "item", finished = false },
        { text = "Talked to Grelin", type = "monster", finished = true } } end,
}
GetQuestLink = function(id) return "quest:" .. id end
GameTooltip = newObject()

local gameHour, gameMinute = 6, 0
local netHome, netWorld = 40, 60
local newMail = false
GetGameTime = function() return gameHour, gameMinute end
GetNetStats = function() return 0, 0, netHome, netWorld end
HasNewMail = function() return newMail end
local realmName = "Thalassian"
GetRealmName = function() return realmName end
GetLatestThreeSenders = function() return "Grelin" end
date = function() return { hour = 16, min = 20 } end

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end
load("Core.lua")
load("Words.lua")
ns.loadFont = function() return true end
ns.watchFonts = function() end
ns.say = function(text) said[#said + 1] = text end
local menus = {}
local dutyLaid = 0
ns.DutyList = { MARKS = "QuestMarks", ZONE = { core = { 0.8, 0.7, 0.6 } }, TITLE = { palette = { core = { 1, 0.9, 0.8 } } },
    STEP = { palette = { core = { 0.8, 0.9, 0.95 } } }, DONE = 0.6,
    questPoint = function(id) return points[id][1], points[id][2], points[id][3] end,
    menuFor = function(entry) return { { label = "Focus", id = entry.id } } end,
    layout = function() dutyLaid = dutyLaid + 1 end }
ns.HudMenu = { open = function(anchor, items, onClose, options)
        menus[#menus + 1] = items
        menus.anchor, menus.onClose, menus.options = anchor, onClose, options or {}
    end, isOpen = function() return false end, frame = newObject(), BAND = { left = {}, rest = {}, cap = 16, alpha = 0.84 } }
local abandoned = nil
ns.DutyList.abandon = function(id) abandoned = id end
ns.Dialogue = { SYMBOLS = "MapSymbols", SYMBOL_CELLS = { inn = 2, flight = 3, bank = 4, battlemaster = 5, market = 8, repairs = 12 },
    symbolCoords = setmetatable({}, { __index = function(_, cell) return { cell, cell + 1, 0, 1 } end }) }
local spawns = { [9001] = { [1] = { { 20, 20 } } }, [9002] = { [1] = { { 50, 50 }, { 52, 51 }, { 49, 53 }, { 80, 20 } }, [12] = { { 10, 10 } } } }
local starters = { [201] = { { 8001 } }, [202] = { { 8001 } }, [203] = { { 8002 } }, [204] = { nil, { 70 } }, [101] = { { 8001 } } }
local finishers = { [101] = { { 8002 } }, [102] = { { 8003 } } }
local people = { [8001] = "Grelin Whitebeard", [8002] = "Talin Keeneye", [8003] = "Yori Crackhelm", [8004] = "Gryth Thurden", [9001] = "Ragged Wolf", [9002] = "Young Wolf" }
local questNames = { [101] = "Dwarven Outfitters", [201] = "A New Threat", [202] = "The Boar Hunter", [203] = "A Refugee's Quandary", [204] = "Wanted" }
local offerStates = { [201] = "offer", [202] = "again", [203] = "offer" }
local servants = { [8003] = 16, [8004] = 2 }
local watchers = {}
spawns[8001] = { [1] = { { 30, 30 } } }
spawns[8002] = { [1] = { { 60, 60 } } }
spawns[8003] = { [1] = { { 40, 70 } }, [12] = { { 5, 5 } } }
spawns[8004] = { [1] = { { 80, 80 } } }
local function none() return nil end
ns.QuestMarks = { kind = function() return "side" end, watch = function(fn) watchers[#watchers + 1] = fn end,
    offered = function(id) return offerStates[id], id == 204 end, level = function() return 5 end,
    RANK = { report = 6, next = 5, offer = 4, again = 3 }, KIND_RANK = { main = 3, feature = 2, side = 1 }, db = {
    Enum = { npcFlags = { FLIGHT_MASTER = 2, INNKEEPER = 16, BANKER = 256, AUCTIONEER = 4096, BATTLEMASTER = 2048, REPAIR = 16384 } },
    Quest = { GetAllIds = function() return { 101, 201, 202, 203, 204 } end, startedBy = function(id) return starters[id] end,
        finishedBy = function(id) return finishers[id] end, preQuestSingle = function(id) return id == 201 and { 101 } or id == 203 and { 201 } or nil end,
        preQuestGroup = none, nextQuestInChain = none, name = function(id) return questNames[id] end,
        reputationReward = function(id) return id == 101 and { { 47, 250 } } or nil end,
        objectives = function(id) return id == 101 and { { { 9001, "Wolf" } }, {}, { { 7001, "Meat" } } } or nil end,
        extraObjectives = function() return nil end },
    Npc = { spawns = function(id) return spawns[id] end, GetAllIds = function() return { 8001, 8002, 8003, 8004 } end,
        GetRaw = function(id, field) assert(field == "npcFlags") return servants[id] or 0 end, friendlyToFaction = function(id) return id == 8004 and "H" or "AH" end,
        name = function(id) return people[id] end, minLevel = function() return 1 end, maxLevel = function() return 2 end },
    Object = { spawns = function() return nil end, name = function() return "Wanted Poster" end },
    Item = { npcDrops = function(id) return id == 7001 and { 9002 } or nil end, objectDrops = function() return nil end, vendors = none },
} }
UnitFactionGroup = function() return "Alliance" end
GetPhysicalScreenSize = function() return 2560, 1440 end
debugprofilestop = function() return 0 end
local led = nil
C_SuperTrack = { GetSuperTrackedQuestID = function() return nil end, SetSuperTrackedUserWaypoint = function(on) led = on end,
    IsSuperTrackingUserWaypoint = function() return led == true end }
C_Map.HasUserWaypoint = function() return waypoint ~= nil end
C_Reputation = { GetFactionDataByID = function(id) return id == 47 and { name = "Ironforge" } or nil end }
GetQuestLogQuestText = function(index) return "Grelin needs meat. " .. index, "Gather 8 pieces of meat." end
GetQuestLogRewardXP = function() return 170 end
GetQuestLogRewardMoney = function() return 25 end
GetNumQuestLogRewards = function() return 0 end
GetNumQuestLogChoices = function() return 2 end
GetQuestLogChoiceInfo = function(index) return "Boots", 100 + index, 1, 1, index == 1 end
GetQuestLogRewardInfo = none
GetQuestLogItemLink = function(kind, index, id) return kind .. ":" .. index .. ":" .. id end
ns.GearScore = { markBest = function(list)
    for _, item in ipairs(list) do
        item.upgrade = item.link:match("^choice:1:%d+$") ~= nil
    end
end }
C_QuestLog.CanAbandonQuest = function() return true end
ns.QUEST_MAPS = { [1] = 1426, [12] = 1429 }
ns.ParameterBar = { TEXT = { core = { 1, 1, 1 }, halo = { 0.75, 0.66, 0.49 }, edge = { 0.75, 0.66, 0.49 } },
    RINGS = { { key = "halo", r = 1.4, a = 0.2 }, { key = "edge", r = 0.4, a = 0.41 } } }
local claims = {}
local padState = { buttons = {} }
local gamepad, resting = false, false
C_GamePad = { GetDeviceMappedState = function() return padState end }
ns.Keybinds = { restZoom = function(on) resting = on end }
ns.Sounds = { accept = function() end, back = function() end, blocked = function() end, cursor = function() end, leaveHud = function() end, switch = function() end }
local gameWindow, gameFocused, navLeft, navAsked = false, false, 0, 0
ns.CameraYaw = { angle = function(facing) return facing end }
ns.Binds = { FOCUS = "TOGGLEUIFOCUS", FOCUS_KEY = "PADBACK", GAME = "game", claim = function(name, keys) claims[name] = keys end, release = function(name) claims[name] = nil end,
    windowsUp = function() return gameWindow end, uiFocused = function() return gameFocused end }
ns.DutyNav = { active = function() return ns.cursorOut end, leave = function() navLeft = navLeft + 1 end, refresh = function() navAsked = navAsked + 1 end }
ns.Pad = { HUD = "PADBACK", style = function() return "Letters" end, index = function(key) return key == "PADLSHOULDER" and 5 or 6 end,
    allVariants = function(key) return { key, "SHIFT-" .. key } end }
ns.GameSettings = { gamepad = function() return gamepad end }
ns.MenuView = { CELLS = { PAD2 = { 80, 40, 40, 40 }, DIRPAD = { 40, 40, 40, 40 }, PADDRIGHT = { 120, 0, 40, 40 }, PADRSTICKAXIS = { 160, 160, 40, 40 }, PADLSTICKAXIS = { 120, 160, 40, 40 }, PADLSTICK = { 120, 200, 40, 40 }, PADLSHOULDER = { 40, 80, 40, 40 }, PAD1 = { 120, 40, 40, 40 },
    DIRPADVERTICAL = { 160, 0, 40, 40 }, PADRSTICK = { 160, 200, 40, 40 }, PAD3 = { 160, 40, 40, 40 },
    PADBACK = { 108, 120, 108, 40 }, PAD4 = { 0, 80, 40, 40 }, PADRSHOULDER = { 80, 80, 40, 40 }, PADDLEFT = { 80, 0, 40, 40 } }, TEXTURES = "Menu\\",
    GLYPH_FILES = { Letters = "ButtonsXbox" }, GLYPH_TEXTURE_W = 512, GLYPH_TEXTURE_H = 256,
    PARTS = { list = {}, check = {}, scroll = { rect = { 2, 12, 2, 30 }, cap = 5 }, cursor = { rect = { 20, 108, 30, 104 } } },
    FONT_TITLE = "TrumpGothic", draw = { image = function() return newObject() end,
        verticalThree = function() return { top = newObject(), middle = newObject(), bottom = newObject() } end,
        layoutVertical = function(slice, parent, x, y, width, height) slice.y, slice.size = y, height end,
        showVertical = function(slice, on) slice.top:SetShown(on) slice.middle:SetShown(on) slice.bottom:SetShown(on) end } }
load("Appearance.lua")
load("GlowText.lua")
load("Layout.lua")
load("NpcArt.lua")
load("Window.lua")
load("PaperMap.lua")
load("WorldMap.lua")
load("MapFloors.lua")
load("MapGround.lua")
DUNGEONS = "Dungeons"
ns.instance = 0
GetInstanceInfo = function() return ns.instanceName or "", ns.instanceType or "none", 0, "", 0, 0, false, ns.instance end
load("DungeonMap.lua")
hooksecurefunc = function(owner, name, fn)
    local before = owner[name]
    owner[name] = function(...) before(...) fn(...) end
end
C_SummonInfo = { ConfirmSummon = function() end }
IsPartyLFG = function() return ns.partyLFG == true end
load("EntranceList.lua")
ns.realEntrances, ns.ENTRANCE_LIST = ns.ENTRANCE_LIST, { [1] = { 1, 90, 0.5, 0.5, 2, 409, 0.5, 0.5 } }
load("Entrances.lua")
load("Background.lua")
load("Outline.lua")
load("QuestAreas.lua")
load("Money.lua")
load("Journal.lua")
load("QuestFacts.lua")
load("Route.lua")
load("Tracking.lua")
load("Minimap.lua")
load("MapFocus.lua")
load("MapWindow.lua")
load("MapCommand.lua")
load("MapMarks.lua")
load("MapRoute.lua")
load("MapParty.lua")
load("MapLog.lua")
load("QuestPage.lua")
load("ServerInfo.lua")
ns.readFacts, ns.QuestFacts.prepare = ns.QuestFacts.prepare, function() end

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

local function fire(event, ...) for _, fn in ipairs(ns.handlers[event] or {}) do fn(event, ...) end end
local function near(a, b) return math.abs(a - b) < 0.01 end

XIVForeverDB = { mapFly = false, mapOpen = "zone", mapDetails = "off", mapHints = "all", mapAreas = "all", mapLog = false, minimapAreas = "all" }
XIVForeverCharDB = {}
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_ENTERING_WORLD")

local minimap = ns.Minimap
local root = _G.XIVForeverMinimap
local function readout(text)
    local all = ""
    for index, run in ipairs(text.runs) do
        all = all .. (index == 4 and " " or "") .. run.text
    end
    return all
end
function ns.finishAreas()
    local ticker, frames = ns.Background.ticker, 0
    while ticker.shown do
        ticker.scripts.OnUpdate(ticker, 0.016)
        frames = frames + 1
        assert(frames < 20000, "the background work never ends")
    end
    return frames
end
function ns.calm()
    now = now + ns.QuestAreas.SETTLE
    timers[ns.QuestAreas.SETTLE]()
    now = now - ns.QuestAreas.SETTLE
    ns.finishAreas()
end
function ns.shaded(view, look)
    local list = {}
    for _, quest in ipairs(ns.QuestAreas.quests) do
        local patch = view.held[quest.id]
        if patch and patch.shown and patch.look == look then list[#list + 1] = patch end
    end
    return list
end
local function frame(elapsed)
    now = now + elapsed
    minimap.tick(elapsed)
    ns.finishAreas()
    if _G.XIVForeverMapWindow.shown then
        _G.XIVForeverMapWindow.scripts.OnUpdate(_G.XIVForeverMapWindow, elapsed)
    end
end

frame(0.016)
check("without XIV Forever Maps, the game's minimap stays", not root.shown and MinimapCluster.alpha == 1)

do
    local every = {}
    for index, spec in ipairs(ns.MapGround.LEVELS) do every[index - 1] = string.rep("1", spec.count * spec.count) end
    XIVForeverMapGround = { [0] = every, [1] = every }
end
XIVForeverMaps = { [1426] = { map = 0, top = -3341.667, left = 1441.667, span = 4417.708, tiles = 4,
    north = -3122.9, west = 1802.1, height = 3283.3, width = 4925 } }
frame(0.016)
check("with a map for the zone, the paper minimap shows", root.shown)
check("and the game's minimap goes see-through", MinimapCluster.alpha == 0)
check("all but its marks: herbs, ore and what else you track lie over our ground at our scale, north up", Minimap.parent == minimap.disc
    and minimap.disc.strata == "LOW" and Minimap.level == 1 + minimap.LEVELS.tracks and minimap.beam.level < Minimap.level
    and Minimap.ground == false and Minimap.north == true and Minimap.zoom == 3 and near(Minimap.scale * 99 * 1.15, 400 / 3) and Minimap.mouse == false)
check("while other addons' minimap buttons and the arrows at the rim stay out of it", Minimap.faded and Minimap.rim == ns.Tracking.AWAY)
check("as large as ever, with the game's arrow under our marker", near(Minimap.icons * Minimap.scale, minimap.TRACKS.icons) and minimap.plug.shown)
local function corner()
    local at, scale = root.points.CENTER, root.scale
    return (at.x + minimap.REACH.x) * scale, (at.y + minimap.REACH.y) * scale
end
local right, top = corner()
check("about as wide as the game's own, in the top right", root.points.CENTER.relPoint == "TOPRIGHT" and near(root.width * root.scale, 206.4)
    and near(right, -42) and near(top, -61))
check("the Duty List clears the paper minimap and its coordinates", dutyLaid > 0 and minimap.obstacle() == minimap.area
    and minimap.area.points.BOTTOM.rel == root and minimap.area.points.BOTTOM.y < minimap.coords.runs[1].points.BOTTOMLEFT.y)
XIVForeverDB.minimapScale = 80
minimap.refresh()
right, top = corner()
check("the minimap's size keeps its top and its right side where they are", near(root.scale, 0.64) and near(right, -42) and near(top, -61))
XIVForeverDB.minimapScale = nil
minimap.refresh()

local zone = XIVForeverMaps[1426]
local u = (zone.left - position[2]) / zone.span
local v = (zone.top - position[1]) / zone.span
function ns.tilesOf(view)
    local list = {}
    for index, layer in ipairs(view.layers) do
        for key, tile in pairs(layer.held) do
            if layer.shown then
                local at, sheet = tile.points.TOPLEFT, layer.sheet.points.TOPLEFT
                list[#list + 1] = { level = index - 1, row = math.floor(key / 1000), col = key % 1000, texture = tile.texture,
                    x = at.x + sheet.x, y = at.y + sheet.y, side = tile.width, alpha = layer.alpha, tile = tile }
            end
        end
    end
    return list
end
function ns.lies(view, list, x, y, unit)
    local fine = #list > 0
    for _, tile in ipairs(list) do
        local side = ns.MapGround.LEVELS[tile.level + 1].side
        local north, west = 32 * 1600 / 3 - tile.row * side, 32 * 1600 / 3 - tile.col * side
        fine = fine and near(tile.side, side / unit, 0.001) and near(tile.x, (y - west) / unit, 0.01) and near(tile.y, (north - x) / unit, 0.01)
            and tile.tile.shown and tile.texture == "Interface\\AddOns\\XIVForever_Maps\\Ground\\0_" .. tile.level .. "_" .. tile.row .. "_" .. tile.col
    end
    return fine
end
do
    local tiles = ns.tilesOf(minimap.ground)
    check("the minimap draws only the ground near you", #tiles >= 2 and #tiles <= 12)
    check("each piece its own, where the world has it, at 1.15 yards a line", ns.lies(minimap.ground, tiles, position[1], position[2], 1.15))
    zoneNow = 1455
    XIVForeverMaps[1455] = { map = 0, top = -4500, left = -700, span = 963, tiles = 4, north = -4600, west = -720, height = 530, width = 790 }
    frame(0.016)
    local first = minimap.yards
    check("walking into a city eases closer instead of jumping", first < 1.15 and first > 1)
    for _ = 1, 200 do frame(0.016) end
    check("Ironforge, under its mountain, is laid over the ground there", minimap.yards == 0.6 and minimap.city.frame.shown and minimap.city.frame.alpha == 1
        and minimap.city.tiles[1].texture:find("Zones\\1455_0_0", 1, true) ~= nil and minimap.city.outline.texture:find("1455_land", 1, true) ~= nil)
    zoneNow = 1426
    XIVForeverMaps[1455] = nil
    for _ = 1, 200 do frame(0.016) end
    check("and gone again outside", minimap.yards == 1.15 and not minimap.city.frame.shown)
    ns.calm()
end
;(function()
    local wash, side = minimap.ground.wash, ns.MapGround.LEVELS[ns.MapGround.WASH_LEVEL].side
    check("the land has its colors in full unless you ask otherwise", wash.shown and wash.frame.alpha == 1 and next(wash.held) ~= nil)
    XIVForeverDB.mapLand = "soft"
    frame(0.016)
    local fine, count = wash.shown and wash.frame.shown and wash.frame.alpha == ns.MapGround.WASHES.soft, 0
    for key, tile in pairs(wash.held) do
        local row, col, at, sheet = math.floor(key / 1000), key % 1000, tile.points.TOPLEFT, wash.sheet.points.TOPLEFT
        count = count + 1
        fine = fine and tile.texture == "Interface\\AddOns\\XIVForever_Maps\\Wash\\0_3_" .. row .. "_" .. col and near(tile.width, side / 1.15, 0.001)
            and near(at.x + sheet.x, (position[2] - (32 * 1600 / 3 - col * side)) / 1.15, 0.01)
            and near(at.y + sheet.y, (32 * 1600 / 3 - row * side - position[1]) / 1.15, 0.01)
    end
    check("land colors lie over the ground, exactly in place, in a tile or two", fine and count >= 1 and count <= 4)
    check("under caves, rooms and the paper's grain", wash.frame.level > minimap.ground.layers[1].frame.level
        and wash.frame.level < minimap.ground.floors.frame.level and minimap.ground.floors.frame.level < minimap.ground.cover.level)
    XIVForeverDB.mapLand = "even"
    frame(0.016)
    check("and put away for one even color", not wash.shown and not wash.frame.shown and next(wash.held) == nil)
    XIVForeverDB.mapLand = nil
    frame(0.016)
end)()
check("your marker turns with your facing", minimap.marker.rotation == facing)
local reach = minimap.SUN_ORBIT
check("at six in the morning the sun sits by E", near(minimap.sun.points.CENTER.x, reach) and near(minimap.sun.points.CENTER.y, 0))
gameHour = 12
frame(0.016)
check("at noon over N, upright", near(minimap.sun.points.CENTER.x, 0) and near(minimap.sun.points.CENTER.y, reach)
    and near(minimap.sun.rotation, 0))
gameHour, gameMinute = 21, 0
frame(0.016)
check("and at nine at night down past W", near(minimap.sun.points.CENTER.x, -reach * math.sin(math.pi / 4))
    and near(minimap.sun.points.CENTER.y, -reach * math.cos(math.pi / 4)))
gameHour, gameMinute = 8, 51

fire("QUEST_LOG_UPDATE")
frame(0.5)
local unit = zone.span / 2048 / 1.15
local function spotOf(x, y)
    local tx, ty = ns.PaperMap.texel(zone, x, y)
    return (tx - u * 2048) * unit, (ty - v * 2048) * unit
end
local tx, ty = spotOf(0.5, 0.5)
local far = math.sqrt(tx * tx + ty * ty)
local mark = minimap.marks[1]
check("a tracked quest out of view waits at the rim, a chevron pointing its way", minimap.markCount == 2 and far > 80 and mark.icon.shown
    and near(mark.icon.points.CENTER.x, tx / far * 80) and near(mark.icon.points.CENTER.y, -ty / far * 80) and mark.arrow.shown
    and near(mark.arrow.points.CENTER.x, tx / far * 98) and near(mark.arrow.rotation, math.atan2(-tx, -ty)))
check("one you don't track shows only when it's near", not minimap.marks[2].icon.shown and not minimap.marks[2].arrow.shown)
local tx2, ty2 = ns.PaperMap.texel(zone, 0.25, 0.75)
local held = { position[1], position[2] }
position[1], position[2] = zone.top - (ty2 + 10) / 2048 * zone.span, zone.left - (tx2 + 20) / 2048 * zone.span
frame(0.016)
check("near it, its icon sits where it is", minimap.marks[2].icon.shown and near(minimap.marks[2].icon.points.CENTER.x, -20 * unit)
    and near(minimap.marks[2].icon.points.CENTER.y, 10 * unit) and not minimap.marks[2].arrow.shown)
function ns.standIn(id)
    local shape = ns.QuestAreas.known[id].shapes[1426]
    position[1] = zone.top - (shape.top + shape.bottom) / 2 / 2048 * zone.span
    position[2] = zone.left - (shape.left + shape.right) / 2 / 2048 * zone.span
    frame(0.016)
end
check("ground to search that's out of the ring isn't drawn", #ns.shaded(minimap.shades, ns.QuestAreas.LIGHT) == 0)
ns.standIn(101)
check("with the ground to search shaded in the ring, cut round by its mask", #ns.shaded(minimap.shades, ns.QuestAreas.LIGHT) == 1
    and minimap.shades.mask ~= nil)
position[1], position[2] = held[1], held[2]
watches[2], waysOut[103] = 103, { 0.9, 0.4 }
fire("QUEST_WATCH_LIST_CHANGED")
frame(0.1)
check("changes wait their turn", minimap.markCount == 2)
frame(0.3)
check("a tracked quest in another zone points to the way there", minimap.markCount == 3)
watches[2], waysOut[103] = nil, nil
;(function()
    local window, get, waypoint = ns.MapWindow, C_SuperTrack.GetSuperTrackedQuestID, C_SuperTrack.IsSuperTrackingUserWaypoint
    local focus, away = 102, false
    C_SuperTrack.GetSuperTrackedQuestID = function() return focus end
    C_SuperTrack.IsSuperTrackingUserWaypoint = function() return away end
    fire("SUPER_TRACKING_CHANGED")
    check("focusing a quest picks it for the map and the minimap", window.picked == 102)
    window.picked = 101
    fire("SUPER_TRACKING_CHANGED")
    check("what you pick on the map after that stays", window.picked == 101)
    window.picked = 102
    focus, away = 0, true
    fire("SUPER_TRACKING_CHANGED")
    check("a waypoint doesn't take it away", window.picked == 102)
    away = false
    fire("SUPER_TRACKING_CHANGED")
    check("letting go of the focus does", window.picked == nil)
    C_SuperTrack.GetSuperTrackedQuestID, C_SuperTrack.IsSuperTrackingUserWaypoint = get, waypoint
end)()
XIVForeverDB.minimapQuests = false
minimap.refresh()
frame(0.3)
ns.standIn(101)
check("quest markers can be turned off", minimap.markCount == 0 and not mark.icon.shown and not mark.arrow.shown
    and #ns.shaded(minimap.shades, ns.QuestAreas.LIGHT) == 1)
position[1], position[2] = held[1], held[2]
XIVForeverDB.minimapQuests, XIVForeverDB.minimapAreas = nil, nil
minimap.refresh()
frame(0.3)
check("the minimap shades nothing unless you ask", minimap.markCount == 2
    and #ns.shaded(minimap.shades, ns.QuestAreas.LIGHT) == 0 and #ns.shaded(minimap.shades, ns.QuestAreas.PICKED) == 0)
minimap.refresh()
frame(0.3)
local letterE = minimap.letters.E.points.CENTER
check("E sits on the ring, as in XIV", letterE.rel == root and letterE.x > minimap.DISC / 2 and letterE.x < minimap.SIZE / 2)

local before = XIVForeverDB.minimapZoom
minimap.zoomBy(minimap.ZOOM_STEP)
check("zooming in stores the zoom", XIVForeverDB.minimapZoom == 125 and before == nil)
for _ = 1, 20 do minimap.zoomBy(minimap.ZOOM_STEP) end
check("and stops where the game's marks would no longer fit", XIVForeverDB.minimapZoom == 241)
XIVForeverDB.minimapZoom = 300
do
    minimap.tick(0.016)
    local T = minimap.TRACKS
    check("the ring zooms in no closer than the game's marks can follow without leaving it", Minimap.zoom == 5
        and near(Minimap.scale * 99, T.most) and near(Minimap.icons * Minimap.scale, T.icons))
    minimap.zoomBy(1.25)
    check("so zooming in stops there", XIVForeverDB.minimapZoom == 241)
    minimap.zoomBy(0.8)
    check("and zooming out starts there", XIVForeverDB.minimapZoom == 193)
    XIVForeverDB.minimapZoom = 50
    minimap.tick(0.016)
    check("zoomed out, they reach the ring", Minimap.zoom == 0 and near(Minimap.scale * 99 * 2.3, 700 / 3))
end
XIVForeverDB.minimapZoom = nil

frame(0.016)
check("coordinates show under the ring", readout(minimap.coords) == string.format("X:%.1f Y:%.1f",
    math.floor((zone.west - position[2]) / zone.width * 1000 + 0.5) / 10, math.floor((zone.north - position[1]) / zone.height * 1000 + 0.5) / 10))

XIVForeverDB.minimapPaper = false
frame(0.016)
check("turning it off brings the game's minimap back", not root.shown and MinimapCluster.alpha == 1
    and Minimap.points.CENTER.rel == MinimapCluster and Minimap.scale == 1 and Minimap.parent == MinimapCluster and Minimap.ground == true
    and Minimap.north == false and Minimap.zoom == 2 and Minimap.icons == 1 and Minimap.mouse == true)
fight, Minimap.guarded = true, true
XIVForeverDB.minimapPaper = nil
frame(0.016)
check("in a fight, a protected one only goes see-through", MinimapCluster.alpha == 0 and Minimap.parent == MinimapCluster)
fight, Minimap.guarded = false, nil
frame(0.016)
check("and leaves once the fight is over", Minimap.parent == minimap.disc)
XIVForeverDB.minimapPaper = false
frame(0.016)
XIVForeverDB.minimapPaper = nil
frame(0.016)
check("and on again takes over again", root.shown and MinimapCluster.alpha == 0)

position[1] = nil
XIVForeverDB.minimapGame = false
frame(0.016)
check("in an instance with no position, the game's minimap comes back if you like", not root.shown and MinimapCluster.alpha == 1)
;(function()
    local badge, late = newObject(), newObject()
    badge.alpha, Minimap.children = 0.7, { badge }
    XIVForeverDB.minimapGame = nil
    frame(0.016)
    check("or it shows inside our ring, the cluster around it still see-through", root.shown and Minimap.ground == true and Minimap.north == false
        and MinimapCluster.alpha == 0 and Minimap.parent == minimap.disc and near(Minimap.scale * 198, 2 * minimap.COVER))
    check("in the paper's colours and grain", minimap.sheen.shown and minimap.sheen.rock ~= nil and minimap.sheen.tone.texture == minimap.GAME.tone
        and minimap.sheen.grain.texture == "Interface\\AddOns\\XIVForever_Maps\\Ground\\grain")
    check("without our ground, coordinates or quest marks", not minimap.ground.frame.shown and not minimap.coords.frame.shown
        and not minimap.marks[1].icon.shown and not ns.MapRoute.ring.shown)
    check("it turns with you under our own marker, no letters", temps.rotateMinimap == "1" and minimap.marker.shown
        and near(minimap.marker.rotation, 0) and not minimap.letters.N.shown)
    check("with paper behind the marker's hole, over the game's arrow", minimap.plug.shown)
    check("and without the buttons other addons hang on it", badge.alpha == 0)
    Minimap.children = { badge, late }
    frame(0.016)
    check("even ones that come later", late.alpha == 0)
    check("at the game's step nearest our zoom", Minimap.zoom == 3)
    Minimap.zoom = 0
    frame(0.016)
    check("again when the game swaps in its own indoor zoom", Minimap.zoom == 3)
    XIVForeverDB.minimapZoom = 300
    frame(0.016)
    check("closer when you zoom in", Minimap.zoom == 5)
    XIVForeverDB.minimapZoom = nil
    position[1] = -5600
    frame(0.016)
    check("back outside, north is up again and the game keeps its own setting", temps.rotateMinimap == nil and minimap.letters.N.shown
        and Minimap.north == true)
    check("back outside, our ground returns under the game's marks", Minimap.ground == false and Minimap.zoom == 3 and badge.alpha == 0
        and not minimap.sheen.shown and minimap.ground.frame.shown and minimap.coords.frame.shown and minimap.marker.shown
        and near(Minimap.scale * 99 * 1.15, 400 / 3))
    XIVForeverDB.minimapPaper = false
    frame(0.016)
    check("turned off, the other addons' buttons are back too", badge.alpha == 0.7 and late.alpha == 1)
    XIVForeverDB.minimapPaper = nil
    position[1] = nil
    fight, Minimap.guarded = true, true
    frame(0.016)
    fight, Minimap.guarded = false, nil
    frame(0.016)
    check("entering in a fight waits for its end", Minimap.parent == minimap.disc and minimap.sheen.shown)
    XIVForeverDB.minimapPaper = false
    frame(0.016)
    check("turning the paper minimap off in there gives the game's back whole", not root.shown and MinimapCluster.alpha == 1
        and Minimap.scale == 1 and Minimap.points.CENTER.rel == MinimapCluster and badge.alpha == 0.7)
    XIVForeverDB.minimapPaper = nil
    position[1] = -5600
    Minimap.children = {}
    frame(0.5)
end)()
position[1] = -5600

local window = ns.MapWindow
local map = _G.XIVForeverMapWindow
window.toggle()
check("the map window opens on your zone", map.shown and window.ui == 1426 and #said == 0)
do
    local areas, view, background = ns.QuestAreas, window.shades, ns.Background
    local picked = window.picked
    local function redo()
        window.applyTools()
        ns.finishAreas()
    end
    local function light() return ns.shaded(view, areas.LIGHT) end
    local function strong() return ns.shaded(view, areas.PICKED) end
    local function middle(shape) return (shape.left + shape.right) / 2, (shape.top + shape.bottom) / 2 end
    local function shapeOf(id, ui) return areas.known[id].shapes[ui or 1426] end
    local x0, y0 = ns.PaperMap.texel(zone, 0, 0)
    local x1, y1 = ns.PaperMap.texel(zone, 1, 1)
    window.picked = nil
    redo()
    local patch = light()[1]
    local first = patch.shape
    check("QuestieDB's spots for unfinished objectives draw quest areas, finished ones and other zones don't", #light() == 1
        and #first.loops == 2 and #strong() == 0)
    local left, top = window.WIDTH / 2 - window.cx * window.zoom, window.HEIGHT / 2 - window.cy * window.zoom
    check("each is laid where its spots are, at the map's zoom", patch.frame.scale == window.zoom
        and near(patch.frame.points.TOPLEFT.x, left / window.zoom + first.left)
        and near(patch.frame.points.TOPLEFT.y, -top / window.zoom - first.top)
        and near(patch.frame.width, first.right - first.left) and patch.fill[1].shown and patch.edge[1].shown)
    redo()
    check("an area that hasn't changed isn't worked out or drawn again", light()[1] == patch and patch.shape == first
        and #light() == 1)

    local clock, stop = 0, debugprofilestop
    debugprofilestop = function() clock = clock + 0.1 return clock end
    background.hidden = 0
    areas.forget()
    window.applyTools()
    check("an area being worked out again stays up meanwhile", background.ticker.shown and light()[1] == patch and patch.shape == first)
    local frames = ns.finishAreas()
    local again = light()[1].shape
    check("the work is spread over frames and comes out the same", frames > 5 and again ~= first and #again.loops == #first.loops
        and again.points == first.points and again.left == first.left and again.bottom == first.bottom)
    areas.forget()
    fight = true
    background.ticker.scripts.OnUpdate(background.ticker, 0.016)
    check("in a fight, an area you're looking at still comes", background.workers[1].pass ~= nil)
    fight = false
    ns.finishAreas()
    fight = true
    map.shown, view.layer.shown = false, false
    areas.forget()
    local started = clock
    background.ticker.scripts.OnUpdate(background.ticker, 0.016)
    check("but nothing is made ready ahead of time", background.workers[1].pass == nil and background.ticker.shown and clock == started)
    fight = false
    background.hidden = 5
    background.ticker.scripts.OnUpdate(background.ticker, 0.016)
    check("a loading screen lends more of its time, up to a limit", clock - started > 4.5 and clock - started < 6 and background.hidden < 0.5)
    ns.finishAreas()
    map.shown, view.layer.shown = true, true
    debugprofilestop = stop

    again = light()[1].shape
    fire("QUEST_ACCEPTED", 999)
    window.applyTools()
    ns.finishAreas()
    check("a new quest doesn't cost the others theirs", light()[1].shape == again and again.done ~= nil)

    do
        local objectives = C_QuestLog.GetQuestObjectives
        C_QuestLog.GetQuestObjectives = function() return nil end
        fire("QUEST_LOG_UPDATE")
        ns.finishAreas()
        local before = shapeOf(101).points
        C_QuestLog.GetQuestObjectives = objectives
        fire("QUEST_LOG_UPDATE")
        ns.finishAreas()
        check("a quest whose steps arrive late gets its area then", before == 0 and shapeOf(101).points == first.points)
        local held, entry = view.held[101], table.remove(log, 4)
        fire("QUEST_LOG_UPDATE")
        ns.finishAreas()
        check("a quest that's gone leaves nothing behind", held ~= nil and areas.known[101] == nil and areas.cache[101] == nil
            and view.held[101] == nil and held.free)
        table.insert(log, 4, entry)
        fire("QUEST_LOG_UPDATE")
        ns.finishAreas()
    end

    XIVForeverDB.mapShapes, shaped[103] = "game", 1
    areas.forget()
    redo()
    local traced = shapeOf(101)
    if not traced.traced then traced = shapeOf(103) end
    local x, y = middle(traced)
    check("the game's own areas are traced and laid over the zone as its map lays them", traced.traced
        and math.abs(x - (x0 + 0.5 * (x1 - x0))) < 2 and math.abs(y - (y0 + 0.45 * (y1 - y0))) < 2
        and math.abs(traced.right - traced.left - 0.2 * (x1 - x0)) < 4 and not areas.probe.shown)
    check("a quest the game has none for falls back on its spots", #light() == 2 and not shapeOf(101).traced and shapeOf(103).traced)
    asks = 0
    fire("QUEST_POI_UPDATE")
    ns.finishAreas()
    check("when the game's areas may have changed, a few questions tell that one hasn't", shapeOf(103) == traced and asks > 20
        and asks < 200 and not traced.unsure)
    gameArea = 0.7
    fire("QUEST_POI_UPDATE")
    ns.finishAreas()
    check("and it's traced again when it has", shapeOf(103) ~= traced and shapeOf(103).traced
        and math.abs(shapeOf(103).right - shapeOf(103).left - 0.3 * (x1 - x0)) < 4)
    gameArea = 0.6
    shaped[101] = 1
    fire("QUEST_POI_UPDATE")
    ns.finishAreas()
    check("a quest it had none for gets the one it now has", shapeOf(101).traced)
    shaped[101], XIVForeverDB.mapShapes = nil, nil
    areas.forget()

    window.picked = 101
    redo()
    check("the picked quest's is drawn apart, over the rest", #light() == 1 and #strong() == 1
        and areas.PICKED.rise > areas.LIGHT.rise)
    XIVForeverDB.mapAreas = nil
    redo()
    check("or shows alone", #light() == 0 and #strong() == 1)
    areas.known, areas.stale = {}, true
    redo()
    check("the quests it isn't shading are laid out too, before you point at one", #light() == 0
        and view.held[103] ~= nil and not view.held[103].frame.shown and view.held[103].look == areas.PICKED)
    local mine, pin = strong()[1], window.pins[2]
    local other = pin.id
    pin.id = 103
    local touched, setOffset = 0, view.held[103].edge[1]
    setOffset.SetVertexOffset = function() touched = touched + 1 end
    pin.scripts.OnEnter(pin)
    check("pointing at another quest shades that one instead, at once", window.pointed == 103 and #strong() == 1
        and strong()[1] ~= mine and window.picked == 101 and touched == 0)
    pin.scripts.OnLeave(pin)
    check("and leaving it goes back to the picked one", window.pointed == nil and strong()[1] == mine)
    ns.finishAreas()
    pin.id = other

    local shape, cx, zoom = shapeOf(101), window.cx, window.zoom
    local function look(at, scale)
        areas.place(view, window.WIDTH / 2 - at * scale, window.HEIGHT / 2 - 1024 * scale, scale, window.WIDTH, window.HEIGHT)
    end
    ns.finishAreas()
    look(shape.right + 3000, 4)
    check("an area off the edge of the map isn't drawn", #strong() == 0 and not view.held[101].frame.shown)
    window.applyTools()
    local width = view.held[101].drawn
    ns.finishAreas()
    areas.place(view, view.x, view.y, 4 * view.scale, view.wide, view.tall)
    ns.finishAreas()
    local waits = view.held[103].drawn ~= view.scale
    ns.calm()
    check("its outline keeps its width at any zoom", view.held[101].drawn == view.scale and view.held[101].drawn ~= width
        and waits and view.held[103].drawn == view.scale)
    redo()

    local kept = areas.KEPT
    check("the pieces kept are counted", view.made > 0 and view.made == (function()
        local sum = 0
        for _, one in ipairs(view.patches) do sum = sum + #one.fill + #one.edge end
        return sum
    end)())
    areas.KEPT = view.made
    areas.known, areas.stale = {}, true
    for id in pairs(view.held) do view.held[id].wanted = false end
    redo()
    check("and never grow past the limit ahead of time", view.made <= areas.KEPT)
    areas.KEPT = kept
    shaped[103] = nil
    fire("QUEST_POI_UPDATE")
    ns.finishAreas()
    check("a quest whose area is gone loses its shading", view.held[103] == nil and shapeOf(103).points == 0)

    XIVForeverDB.mapAreas = "off"
    redo()
    check("or not at all", #strong() == 0 and window.pinCount == 2)
    XIVForeverDB.mapAreas = "tracked"
    window.picked = nil
    redo()
    check("or with the quests on your Duty List", #light() == 1 and #strong() == 0)
    window.picked = 101
    redo()
    check("a quest changes colour when it's picked", #light() == 0 and #strong() == 1
        and strong()[1].fill[1].texture == areas.PICKED.texture and strong()[1].edge[1].vertex[3] == areas.PICKED.rim[3])
    window.picked = nil
    redo()
    XIVForeverDB.mapAreas = nil
    redo()
    check("by default there's none until you point at one or pick one", #light() == 0 and #strong() == 0)
    window.picked = 101
    redo()
    ns.finishAreas()
    local shiner, was, lit = areas.shiner, now, strong()[1]
    local function shine(late)
        now = was + late
        shiner.scripts.OnUpdate(shiner)
    end
    local function streak()
        local pieces, rims, middle = 0, 0, 0
        for index = 1, lit.fills do
            local c, bands = lit.fill[index].coords, lit.shape.bands
            if #c == 8 and math.max(c[1], c[3], c[5], c[7]) > 0 and math.min(c[1], c[3], c[5], c[7]) < 1 then
                pieces = pieces + 1
            end
            local x, u, wide = bands[index * 6 - 3], c[1], bands[index * 6 - 1] - bands[index * 6 - 3]
            if #c == 8 and wide > 1 then
                middle = x + (0.5 - u) * wide / (c[5] - u)
            end
        end
        for index = 1, lit.edges do
            if lit.edge[index].vertex[1] > areas.PICKED.rim[1] then
                rims = rims + 1
            end
        end
        return pieces, rims, middle
    end
    areas.shine(window.shadeViews, 1426, 101)
    shine(0)
    check("picking a quest starts a shine at once", shiner.patch == lit and streak() == 0)
    shine(0.15)
    local pieces, rims, early = streak()
    shine(0.3)
    local _, _, later = streak()
    check("a streak of light runs across its area and its line", pieces > 0 and rims > 0 and rims < lit.edges and later > early)
    shine(0.5)
    pieces, rims = streak()
    check("and is gone half a second later", pieces == 0 and rims == 0 and shiner.scripts.OnUpdate == nil and shiner.patch == nil)
    was = now
    areas.shine(window.shadeViews, 1426, 101)
    shine(0)
    shine(0.2)
    window.picked = 103
    redo()
    pieces, rims = streak()
    check("another quest cuts it short", pieces == 0 and rims == 0 and shiner.patch == nil)
    window.picked = 101
    redo()
    was = now
    look(shapeOf(101).right + 3000, 4)
    areas.shine(window.shadeViews, 1426, 101)
    shine(0)
    shine(0.4)
    local waited = shiner.patch == nil and shiner.scripts.OnUpdate ~= nil
    window.applyTools()
    shine(0.6)
    check("an area the map is still flying to shines when it comes into view", waited and shiner.patch == strong()[1])
    shine(1.2)
    areas.shine(window.shadeViews, 1, 101)
    shine(1.3)
    shine(9)
    check("and one that never does stops waiting", shiner.scripts.OnUpdate == nil)
    now = was
    local around, layers = window.around, {}
    window.around = {}
    for index, layer in ipairs(window.shadeViews) do
        layers[index] = layer.ui
        layer.ui = 9000 + index
        window.around[index] = { ui = 9000 + index, inView = true }
    end
    window.assignShades(8999)
    local kept = 0
    for _, near in ipairs(window.around) do
        if near.shade and near.shade ~= window.shades then
            kept = kept + 1
        end
    end
    check("when the neighbors hold every layer, the zone in front takes one", window.shades ~= nil and kept == window.NEAR.shades - 1)
    window.around = around
    for index, layer in ipairs(window.shadeViews) do
        layer.ui = layers[index]
    end
    redo()
    XIVForeverDB.mapAreas = "all"
    window.picked = picked
    redo()

    map:Hide()
    view.layer.shown = false
    map.scripts.OnHide(map)
    XIVForeverDB.mapOpen = nil
    fire("ZONE_CHANGED_NEW_AREA")
    ns.calm()
    check("with the map closed, areas are laid for the zoom it opens at", near(view.held[101].drawn, 1016 / 1850 * window.OPEN_ZOOM)
        and view.ui == 1426)
    XIVForeverDB.mapOpen = "zone"
    view.layer.shown = true
    window.toggle()
    ns.finishAreas()
end
local corner = map.points.CENTER
check("the paper sits inside the gold frame, under its title strip", map.width == 1018 and map.height == 737
    and window.view.points.TOPLEFT.x == 1 and window.view.points.TOPLEFT.y == -20 and window.view.points.BOTTOMRIGHT.y == 1
    and corner ~= nil and window.body.points.TOPLEFT ~= nil and window.rim.divider == nil and near(window.rim.top.width, 1018 - 34))
check("and closes on Escape without joining the game's own list of windows", overrides.ESCAPE == "XIVForeverMapEscape")
check("showing the whole zone", near(window.zoom, 1016 / 1850) and window.cx == 1024 and window.cy == 1024)
frame(0.016)
function ns.lying(object)
    local at, canvas = object.points.CENTER, window.canvas
    if at.rel ~= canvas then return at.x, at.y end
    return at.x + canvas.points.TOPLEFT.x, at.y + canvas.points.TOPLEFT.y
end
function ns.liesAt(object, x, y)
    local atX, atY = ns.lying(object)
    return near(atX, x) and near(atY, y)
end
function ns.middle()
    local _, x, y, unit = window.centre()
    return x, y, unit
end
function ns.finest(view)
    local tiles, best = ns.tilesOf(view), 9
    for _, tile in ipairs(tiles) do best = math.min(best, tile.level) end
    local list = {}
    for _, tile in ipairs(tiles) do if tile.level == best then list[#list + 1] = tile end end
    return best, list, tiles
end
do
    local level, best, all = ns.finest(window.ground)
    local x, y, unit = ns.middle()
    check("the whole zone is drawn from pieces as fine as the window can show, over coarser ones", level == 2 and #best >= 6 and #best <= 12
        and #all > #best and near(unit, zone.span / 2048 / window.zoom) and ns.lies(window.ground, all, x, y, unit))
end
check("its header names the continent, zone and area, and -- for no smaller place", window.lines[1].text == "Eastern Kingdoms"
    and window.lines[2].text == "Dun Morogh" and window.lines[3].text == "> Kharanos" and window.lines[4].text == "> --")
spot = "Thunderbrew Distillery"
fire("ZONE_CHANGED_INDOORS")
check("and a building's name on the fourth line", window.lines[4].text == "> Thunderbrew Distillery")
spot = "Kharanos"
fire("ZONE_CHANGED_INDOORS")
check("with smaller, bolder decimals", minimap.coords.runs[3].fontSize < minimap.coords.runs[1].fontSize
    and minimap.coords.runs[3].font == ns.PaperMap.FONT_BOLD and minimap.coords.runs[1].font == ns.PaperMap.FONT)
check("your coordinates at the bottom, as on the minimap", window.playerText.frame.shown
    and string.gsub(readout(window.playerText), ": ", ":") == readout(minimap.coords))
local midX = (zone.west - (zone.left - 0.5 * zone.span)) / zone.width * 100
local midY = (zone.north - (zone.top - 0.5 * zone.span)) / zone.height * 100
check("the map centre's coordinates at the top right in slanted Axis",
    readout(window.cursorText) == string.format("X: %.1f Y: %.1f", math.floor(midX * 10 + 0.5) / 10, math.floor(midY * 10 + 0.5) / 10)
    and window.cursorText.runs[1].font:find("AxisOblique") ~= nil)
check("the banner names the zone in Eorzean letters", window.title.text == "Dun Morogh" and window.title.fontSize == 41 * ns.MapFocus.RIBBON.scale
    and window.title.font:find("AugmentedNeoEorzean") ~= nil and window.title.points.CENTER.rel == window.page.ribbon)
XIVForeverDB.mapTitle = "plain"
window.retitle()
check("or in Jupiter with Plain", window.title.fontSize == 34 * ns.MapFocus.RIBBON.scale and window.title.font:find("Jupiter") ~= nil)
XIVForeverDB.mapTitle = nil
window.retitle()
check("a zone without labels shows none", window.labelCount == 0)

XIVForeverMapLabels = { [1426] = { places = { 131, 900, 1100, 134, 905, 1140, 136, 1500, 600 },
    exits = { 38, 2040, 1000, 1, 0, 11, 1240, 480, 0, -1 } } }
window.toggle()
window.toggle()
local z = window.zoom
local left, top = 1016 / 2 - 1024 * z, 716 / 2 - 1024 * z
local labels = window.labels
local loch, wetlands, kharanos, quarry = labels[1], labels[2], labels[3], labels[4]
check("each named place and exit gets a label, a nameless area none", window.labelCount == 4 and kharanos.text.text == "Kharanos")
check("a place name sits where the bake put it", ns.liesAt(kharanos.text, left + 900 * z, -(top + 1100 * z)) and kharanos.text.shown)
check("in near-white slanted Axis with a dark two-ring edge", kharanos.text.fontSize == 19.5
    and kharanos.text.font:find("AxisOblique") ~= nil and kharanos.copies[1].fs.font:find("AxisOblique") ~= nil
    and near(kharanos.text.color[1], 1) and #kharanos.copies == 16 and near(kharanos.copies[1].fs.color[1], 30 / 255)
    and kharanos.copies[1].fs.shown)
check("a name that would overlap a bigger place's hides", not quarry.text.shown and #quarry.copies == 0)
window.zoomBy(2, 0, 0)
check("and shows once zooming makes room", quarry.text.shown)
window.zoomBy(0.5, 0, 0)
check("exit names are cyan, in smaller upright Axis", near(wetlands.text.color[1], 140 / 255)
    and near(wetlands.text.color[3], 222 / 255) and wetlands.text.fontSize == 14 and wetlands.text.font:find("AxisRegular") ~= nil)
check("above an arrow that points up", near(wetlands.text.points.CENTER.y, -(top + 470 * z - 7)))
local width = loch.text:GetUnboundedStringWidth()
check("under a sideways arrow, whole inside the window's edge", near(loch.text.points.CENTER.x, 1016 - width / 2 - 6)
    and near(loch.text.points.CENTER.y, -(top + 1034 * z + 7)))
XIVForeverDB.mapPlaceSize = 150
XIVForeverDB.mapExitSize = 50
window.restyle()
check("Place names and Exit names resize the open map's names at once", kharanos.text.fontSize == 29.25
    and kharanos.copies[16].fs.fontSize == 29.25 and wetlands.text.fontSize == 7)
check("and space them again", near(wetlands.text.points.CENTER.y, -(top + 470 * z - 3.5)))
XIVForeverDB.mapPlaceSize = nil
XIVForeverDB.mapExitSize = nil
window.restyle()

XIVForeverMapLabels = { [1426] = { places = { 1001, 200, 200, 1002, 700, 200, 1003, 1200, 200, 1004, 1700, 200,
    1005, 200, 900, 1006, 700, 900, 1007, 1200, 900, 1008, 1700, 900 }, exits = { 11, 1240, 330, 0, -1 } } }
window.toggle()
window.toggle()
local function shownNames()
    local count = 0
    for index = 1, window.labelCount do
        local label = window.labels[index]
        count = count + ((not label.exit and label.text.shown) and 1 or 0)
    end
    return count
end
local first = window.labels[2]
local sixth = window.labels[7]
check("the whole zone names only its five largest areas, with every exit", shownNames() == 5 and first.text.shown
    and not sixth.text.shown and window.labels[1].text.shown)
window.zoomBy(2, 0, 0)
check("zooming in names the smaller ones", shownNames() == 8 and sixth.text.shown)
window.zoomBy(0.5, 0, 0)
XIVForeverDB.mapAllNames = true
window.restyle()
check("Name every area names them all at once", shownNames() == 8)
XIVForeverDB.mapAllNames = nil
window.restyle()
check("and off again, five", shownNames() == 5)
XIVForeverMapLabels = nil

zoneName = "The Exceedingly Long Valley of Dun Morogh"
fire("ZONE_CHANGED")
check("a long name shrinks to fit the ribbon", window.title.fontSize < window.titleStyle().size * ns.MapFocus.RIBBON.scale
    and window.title:GetUnboundedStringWidth() <= window.titleStyle().width * ns.MapFocus.RIBBON.scale + 0.01)
zoneName = "Dun Morogh"
fire("ZONE_CHANGED")

window.zoomBy(2, 0, 0)
window.zoomBy(2, 0, 0)
do
    local x, y, unit = ns.middle()
    local level = ns.finest(window.ground)
    frame(0.016)
    local fading, _, some = ns.finest(window.ground)
    check("zooming in fades the sharper pieces in over the ones already there", level == 2 and fading == 0 and unit < 1.3
        and some[1].alpha > 0 and some[1].alpha < 1)
    for _ = 1, 60 do frame(0.016) end
    local best, tiles, all = ns.finest(window.ground)
    local coarse = 0
    for _, tile in ipairs(all) do coarse = math.max(coarse, tile.level) end
    check("until they've taken over, with only the next coarser ones kept beneath", best == 0 and #tiles <= 12 and tiles[1].alpha == 1
        and coarse == 1 and ns.lies(window.ground, all, x, y, unit))
end
window.zoomBy(100, 0, 0)
check("zoom stops at half a yard a line", near(window.zoom, zone.span / 2048 / window.CLOSEST))
window.zoomBy(0.001, 0, 0)
check("and at its farthest", near(window.zoom, 1016 / 1850 * window.ZOOM_MIN))

window.flyTo(5000, window.cy, window.zoom)
check("panning stops at the map's edge", window.cx == 2048)

speed = 7
frame(1)
check("moving makes it see-through", map.alpha < 0.6)
speed = 0
frame(1)
check("and stopping brings it back", map.alpha > 0.95)

local function texelOf(mx, my)
    local wx, wy = zone.north - my * zone.height, zone.west - mx * zone.width
    return (zone.left - wy) / zone.span * 2048, (zone.top - wx) / zone.span * 2048
end

window.toggle()
window.toggle()
z = window.zoom
left, top = 1016 / 2 - 1024 * z, 716 / 2 - 1024 * z
local px, py = texelOf(0.5, 0.5)
local pin = window.pins[1]
check("each quest on the zone gets a pin", window.pinCount == 2 and pin.id == 101 and pin.shown)
check("on its spot, at XIV's 32-line icon size", ns.liesAt(pin, left + px * z, -(top + py * z)) and pin.width == 32)

window.pick(102)
local qx, qy = texelOf(0.25, 0.75)
check("picking a quest centres the map on it, closer in", near(window.cx, qx) and near(window.cy, qy)
    and near(window.zoom, 1016 / 1850 * 2.5) and window.flight == nil)
check("and names it on the band over the window", window.bandText.shown and window.bandText.text == "Coldridge Valley Mail Delivery")
check("and its pin grows", near(window.pins[2].width, 32 * 1.35) and window.pins[1].width == 32)

local path = window.flightPath(0, 0, 1000, 3000, 0, 500)
local x0, _, w0 = window.flightAt(path, 0)
local x1, _, w1 = window.flightAt(path, path.length)
local _, _, wMid = window.flightAt(path, path.length / 2)
check("a flight path starts and ends where asked", near(x0, 0) and near(w0, 1000) and near(x1, 3000) and near(w1, 500))
check("and takes in more of the map on the way", wMid > 1000)
path = window.flightPath(5, 5, 1000, 5, 5, 500)
local _, _, wStill = window.flightAt(path, path.length)
check("a zoom on the spot just zooms", near(wStill, 500) and path.length > 0)

XIVForeverDB.mapFly = true
local startZoom = window.zoom
window.pick(101)
check("with Fly to places, picking starts a flight", window.flight ~= nil and near(window.cx, qx))
local lowest = window.zoom
for _ = 1, 200 do
    frame(0.016)
    lowest = math.min(lowest, window.zoom)
end
check("that rises off the map and settles on the quest", lowest < startZoom * 0.9 and window.flight == nil
    and near(window.cx, px) and near(window.cy, py) and near(window.zoom, startZoom))
window.pick(102)
window.zoomBy(1.2, 0, 0)
check("zooming by hand stops a flight", window.flight == nil)
XIVForeverDB.mapFly = false

XIVForeverMaps[1429] = { map = 0, top = -8000, left = 1000, span = 4000, tiles = 4, north = -7900, west = 900,
    height = 3000, width = 3800 }
window.pick(103)
frame(0.016)
check("a quest in another zone opens that zone's map", window.ui == 1429 and window.lines[2].text == "Elwynn Forest"
    and window.lines[3].text == "> --" and window.title.text == "Elwynn Forest")
check("without your marker or coordinates, and it stays there", window.ui == 1429 and not window.playerText.frame.shown)
window.home()
check("right-click takes the map back to you", window.ui == 1426 and near(window.cx, (zone.left - position[2]) / zone.span * 2048)
    and window.lines[3].text == "> Kharanos")
window.pick(104)
check("a quest with no paper map leaves the map be", window.ui == 1426 and window.picked == 104 and not window.bandText.shown)

local L = ns.MapLog
XIVForeverDB.mapLog = true
window.relayout()
local dock = L.dock
check("the journal shares the map's frame, on its right, with a gold line between them", dock.shown
    and dock.points.TOPLEFT.rel == map and near(dock.points.TOPLEFT.x, 1018 + L.INSET.x) and map.width == 1018 + window.LOG_WIDTH
    and window.rim.divider.shown and near(window.rim.divider.points.TOPLEFT.x + window.rim.divider.width, 1018 + 5)
    and dock.panel.fill.shown and dock.panel.fill.points.TOPLEFT.x == 1018)
check("the light strip along the map's top stops there", near(window.rim.top.points.TOPLEFT.x + window.rim.top.width, 1018)
    and window.rim.topRight.coords[3] == window.rim.journal.coords[3] and window.rim.topRight.coords[3] ~= window.rim.top.coords[3])
check("the pair is centred, with the map its usual size", map.points.CENTER and window.body.width == 1018
    and window.body.points.TOPLEFT and map.scale == 1 and dock.title.text == "Journal")
UIParent.width = 1365
window.relayout()
check("the pair shrinks to fit a screen without room", near(map.scale, 1365 / (1018 + 453 + 32)))
UIParent.width = 1920
window.relayout()
window.pick(101)
local rows = L.rows
check("your zone's quests come first, under its name", L.count == 7 and L.entries[1].kind == "zone"
    and L.entries[1].text == "Dun Morogh" and L.entries[2].id == 101 and L.entries[6].text == "Elwynn Forest")
check("the Quests bar counts the log against its limit, as does the footer", dock.head.count.text == "3/25"
    and dock.head.title.text == "Quests" and dock.footerCount.text == "3" and dock.footerMost.text == "/25")
check("each zone's name sits on its band in dark letters", rows[1].zone.shown and not rows[2].zone.shown
    and rows[1].text.color[1] < 0.2 and rows[2].text.color[1] > 0.8)
check("each quest shows its level", rows[2].level.shown and rows[2].level.text == "Lv. 5" and not rows[1].level.shown)
check("the picked quest shows its objectives beneath it", L.entries[3].kind == "step"
    and rows[3].text.text == "Tough Wolf Meat: 4/8" and L.entries[4].done)
check("with the gold band and its quest mark", rows[2].band.shown and rows[2].mark.shown and not rows[5].band.shown
    and not rows[1].mark.shown)
check("without a controller, no pointing hand", not dock.hand.shown)
check("a finished objective is dimmed", near(rows[4].text.color[4], 0.6) and near(rows[3].text.color[4], 1))
check("a tracked quest's box is checked", rows[2].check.on.shown and not rows[5].check.on.shown)
rows[5].check.scripts.OnClick(rows[5].check)
check("clicking the box tracks the quest", watches[2] == 102 and rows[5].check.on.shown)
rows[5].check.scripts.OnClick(rows[5].check)
check("and clicking it again stops tracking it", #watches == 1 and not rows[5].check.on.shown)
rows[5].scripts.OnEnter(rows[5])
check("hovering a quest lights it more faintly", rows[5].band.shown and rows[5].band.alpha < rows[2].band.alpha
    and window.pointed == rows[5].entry.id)
rows[5].scripts.OnLeave(rows[5])
check("and shades its area until the mouse leaves", window.pointed == nil)
rows[7].scripts.OnClick(rows[7], "LeftButton")
check("clicking another quest goes there", window.picked == 103 and window.ui == 1429 and L.entries[5].id == 103)
rows[5].scripts.OnClick(rows[5], "RightButton")
check("right-clicking opens the Duty List's quest menu", #menus == 1 and menus[1][1].id == 103)
XIVForeverDB.mapLogSide = "left"
window.relayout()
check("it can go on the left instead", near(dock.points.TOPLEFT.x, L.INSET.x) and window.body.points.TOPRIGHT
    and near(window.rim.divider.points.TOPLEFT.x, 453 - 5) and dock.panel.fill.points.TOPLEFT.x == 0
    and near(window.rim.top.points.TOPLEFT.x, 453))
XIVForeverDB.mapLogSide = nil
check("a journal that fits shows no scroll bar", not dock.thumb.middle.shown)
window.HEIGHT = 200
window.relayout()
L.list.scripts.OnMouseWheel(L.list, -1)
check("the wheel scrolls a journal longer than its window", L.offset == 48 and dock.thumb.middle.shown
    and dock.thumb.y > L.LIST.top)
L.list.scripts.OnMouseWheel(L.list, 1)
window.pick(102)
check("picking a quest further down scrolls it and its objectives into view", near(L.offset, 24.2 * 3 + 40 - L.room))
window.HEIGHT = 716
XIVForeverDB.mapLog = false
window.relayout()
check("off, the journal goes and the frame closes up around the map", not dock.shown and not dock.panel.fill.shown
    and not window.rim.divider.shown and not window.rim.journal.shown and map.width == 1018)
window.home()

local info = ns.ServerInfo
local bar = _G.XIVForeverServerInfo
local P = info.parts
bar.scripts.OnUpdate(bar, 1)
check("the server info bar shows your realm and the local time", bar.shown and P.world.fs.text == "Thalassian"
    and P.badges[1].time.fs.text == "4:20 p.m." and P.badges[1].label.text == "LT" and P.badges[1].time.fs.shown
    and not P.badges[2].time.fs.shown)
local function middle() return bar.points.CENTER.x * bar.scale end
realmName = "Ra"
info.refresh()
check("centered over the minimap", near(middle(), root.points.CENTER.x * root.scale) and bar.points.CENTER.relPoint == "TOPRIGHT"
    and near(bar.points.CENTER.y * bar.scale, -37))
realmName = "Thalassian"
info.refresh()
check("from the clock leftward", P.badges[1].time.fs.points.RIGHT.x > -10 and P.world.fs.points.RIGHT.x < P.signal.points.RIGHT.x and P.home.points.RIGHT.x < P.world.fs.points.RIGHT.x)
check("a quick connection lights every bar, with no letter", info.signal == 3 and not P.letter.shown and not P.ping.fs.shown)
XIVForeverDB.serverClock = "both"
XIVForeverDB.serverClock24 = true
XIVForeverDB.serverPing = true
netWorld, newMail = 700, true
info.apply()
bar.scripts.OnUpdate(bar, 1)
check("both clocks, on 24 hours", P.badges[1].time.fs.text == "16:20" and P.badges[2].time.fs.text == "8:51"
    and P.badges[2].label.text == "ST" and P.badges[2].time.fs.shown)
check("a slow connection dims the bars, with its latency in numbers", info.signal == 0 and P.ping.fs.text == "700 ms"
    and P.ping.fs.shown)
check("and a letter for unread mail", P.letter.shown)
XIVForeverDB.serverBar = false
info.apply()
check("the bar can be turned off", not bar.shown)
XIVForeverDB.serverBar = nil
XIVForeverDB.serverScale = 120
realmName = ""
info.apply()
bar.scripts.OnUpdate(bar, 1)
check("without a realm, it shows your ruleset, and the size scales the bar", P.world.fs.text == "Normal" and near(bar.scale, 0.96))
check("never running off the screen", middle() + bar.width * bar.scale / 2 <= -14 + 0.01)
local names = {}
for _, on in ipairs({ { 201 }, { 202 }, { 201, 202 }, { 10 } }) do
    rules = {}
    for _, rule in ipairs(on) do rules[rule] = true end
    fire("PLAYER_ENTERING_WORLD")
    info.refresh()
    names[#names + 1] = P.world.fs.text
end
rules = {}
fire("PLAYER_ENTERING_WORLD")
check("by the names Blizzard gives them", table.concat(names, ", ") == "PvP, Roleplay, Roleplay PvP, Hardcore")
XIVForeverDB.minimapPaper = false
UIParent.GetHeight = function() return 1080 end
MinimapCluster.left, MinimapCluster.right, MinimapCluster.top = 1700, 1910, 1080
frame(0.016)
check("over the game's own minimap, it moves to its left", near(middle() + bar.width * bar.scale / 2, 1700 - 1920 - info.GAP))
XIVForeverDB.minimapPaper = nil
frame(0.016)
realmName, XIVForeverDB.serverScale = "Thalassian", nil
XIVForeverDB.serverClock, XIVForeverDB.serverClock24, XIVForeverDB.serverPing, XIVForeverDB.serverBar = nil, nil, nil, nil
netWorld, newMail = 60, false

map.scripts.OnUpdate(map, 0.016)
check("with a mouse, the map leaves the controller alone", not window.active and claims.paperMap == nil and not window.cross.shown
    and not window.sticks.shown)
gamepad = true
map.scripts.OnUpdate(map, 0.016)
check("with a controller, the open map takes every button the game would act on", window.active and claims.paperMap.PAD2 == "XIVForeverMapClose"
    and claims.paperMap["SHIFT-PAD1"] == "XIVForeverMapAct" and claims.paperMap.PADRSTICK == "XIVForeverMapHome"
    and claims.paperMap.PADDDOWN == "XIVForeverMapDown" and claims.paperMap.PAD3 and claims.paperMap.PAD4
    and claims.paperMap.PADLSHOULDER and claims.paperMap.PADRSHOULDER and claims.paperMap.PADDLEFT and claims.paperMap.PADDRIGHT)
check("and both sticks, so you don't walk or turn the camera", window.sticks.shown and window.sticks.stick and resting
    and window.sticks.scripts.OnGamePadStick(window.sticks, "Movement", 0, 0) == false)
check("a crosshair and a hint bar show", window.cross.shown and window.hintBar.shown and window.hints[1].label.text == "Scroll"
    and window.hints[2].label.text == "Zoom In/Out" and window.hints[5].label.text == "Waypoint" and window.hints[10].label.text == "Center on You"
    and window.hints[11].label.text == "Switch" and window.hints[11].label.shown and not window.hints[9].label.shown)
local function tilt(name, x, y) window.sticks.scripts.OnGamePadStick(window.sticks, name, x, y) end
local startX, startY, startZoom = window.cx, window.cy, window.zoom
tilt("Movement", 1, 0)
map.scripts.OnUpdate(map, 0.5)
check("the left stick scrolls the map under the crosshair", near(window.cx, startX + 380 / startZoom) and near(window.cy, startY))
tilt("Movement", -1, 0)
map.scripts.OnUpdate(map, 0.5)
tilt("Movement", 0, 0)
tilt("Camera", 1, 0)
map.scripts.OnUpdate(map, 0.5)
check("the right stick never moves it", near(window.cx, startX) and near(window.cy, startY) and near(window.zoom, startZoom))
tilt("Camera", 0, 1)
map.scripts.OnUpdate(map, 0.5)
check("it zooms", window.zoom > startZoom * 1.5 and near(window.cy, startY))
tilt("Camera", 0, 0)
padState.buttons[5], padState.buttons[6] = true, true
map.scripts.OnUpdate(map, 0.016)
local fx, fy = texelOf(waypoint.x, waypoint.y)
check("LB + RB sets the game's waypoint under the crosshair", waypoint.ui == 1426 and math.abs(fx - window.cx) < 0.1 and math.abs(fy - window.cy) < 0.1)
map.scripts.OnUpdate(map, 0.016)
check("once for each press", waypoint ~= nil)
fire("USER_WAYPOINT_UPDATED")
check("and it shows on the map", window.flagMark.shown)
padState.buttons[6] = nil
map.scripts.OnUpdate(map, 0.016)
padState.buttons[6] = true
map.scripts.OnUpdate(map, 0.016)
fire("USER_WAYPOINT_UPDATED")
check("pressing it on the waypoint takes it away", waypoint == nil and not window.flagMark.shown)
padState.buttons[5], padState.buttons[6] = nil, nil
window.padButtons.PADLSTICK.scripts.OnClick(window.padButtons.PADLSTICK)
check("pressing the left stick sets it too", waypoint ~= nil and claims.paperMap.PADLSTICK == "XIVForeverMapWaypoint")
window.padButtons.PADLSTICK.scripts.OnClick(window.padButtons.PADLSTICK)
check("and takes it away", waypoint == nil)
local pin = window.pins[1]
window.cx, window.cy = pin.x + 10 / window.zoom, pin.y
window.picked = nil
map.scripts.OnUpdate(map, 0.016)
check("the quest under the crosshair is the one shaded", window.pointed == pin.id)
check("a quest near the crosshair is aimed at, its tooltip shows", window.aimed == pin
    and window.hints[3].label.text == "Zoom In" and window.hints[6].label.text == "Quest Menu")
for _ = 1, 60 do
    map.scripts.OnUpdate(map, 0.016)
end
check("and the crosshair settles onto it", math.abs(window.cx - pin.x) < 1)
window.padButtons.PAD1.scripts.OnClick(window.padButtons.PAD1)
check("A opens the aimed quest", window.picked == pin.id and window.pointed == nil)
local opened = #menus
window.padButtons.PAD1.scripts.OnClick(window.padButtons.PAD1)
check("and again, its menu", #menus == opened + 1 and menus[#menus][1].id == pin.id)
window.padButtons.PADDDOWN.scripts.OnClick(window.padButtons.PADDDOWN)
check("the D-pad steps to the next quest", window.picked == window.pins[2].id)
window.zoneNamed = nil
XIVForeverMapLabels = { [1426] = { exits = { 12, 1500, 1500, 1, 0, 38, 300, 300, -1, 0 }, places = {} } }
window.show(1426)
window.cx, window.cy = 1500, 1500
map.scripts.OnUpdate(map, 0.016)
check("an exit under the crosshair can be opened", window.aimed == window.labels[1])
window.padButtons.PAD1.scripts.OnClick(window.padButtons.PAD1)
check("and A goes to that zone's map", window.ui == 1429)
window.show(1426)
window.cx, window.cy = 300, 300
map.scripts.OnUpdate(map, 0.016)
check("one that leads to a zone without a map can't", window.aimed == nil)
XIVForeverMapLabels = nil
window.show(1426)
window.pick(window.pins[2].id)
local press = window.padButtons
press.PADDLEFT.scripts.OnClick(press.PADDLEFT)
check("D-pad left puts the hand on the tools down the map's left", window.tool == 1 and window.hand.shown)
check("with the tool's name beside it", window.tag.frame.shown and window.tag.label.text == "World Map")
do
    local journal, grip = window.toolButtons[5], window.gripButton
    journal.scripts.OnEnter(journal)
    check("the pointer over another tool names that one", window.tag.label.text == "Journal")
    journal.scripts.OnLeave(journal)
    check("and the name goes back to the hand's when it leaves", window.tag.label.text == "World Map")

    press.PADDUP.scripts.OnClick(press.PADDUP)
    check("up from the first tool goes to the gold corner", window.tool == window.GRIP_STOP and window.tag.label.text == "Resize"
        and window.hand.points.RIGHT.rel == grip)
    local cx, cy = window.cx, window.cy
    window.STICKS.Movement.y = -1
    for _ = 1, 20 do
        map.scripts.OnUpdate(map, 0.016)
    end
    window.STICKS.Movement.y = 0
    local grown = map.scale
    check("the left stick down makes the map bigger, and doesn't scroll it", grown > 1 and window.cx == cx and window.cy == cy
        and XIVForeverDB.mapScale == nil)
    map.scripts.OnUpdate(map, 0.016)
    check("letting go keeps the size", XIVForeverDB.mapScale == math.floor(grown * 100 + 0.5) and near(map.scale, XIVForeverDB.mapScale / 100))
    window.STICKS.Movement.x = -1
    for _ = 1, 300 do
        map.scripts.OnUpdate(map, 0.016)
    end
    window.STICKS.Movement.x = 0
    check("to the left makes it smaller, down to the least", near(map.scale, window.GRIP.least))
    press.PAD1.scripts.OnClick(press.PAD1)
    check("A leaves the corner and keeps the size", window.tool == nil and XIVForeverDB.mapScale == window.GRIP.least * 100
        and not window.tag.frame.shown and not window.hand.shown)
    XIVForeverDB.mapScale, XIVForeverDB.mapX, XIVForeverDB.mapY = nil, nil, nil
    window.relayout()
    press.PADDLEFT.scripts.OnClick(press.PADDLEFT)
end
press.PADDUP.scripts.OnClick(press.PADDUP)
press.PADDUP.scripts.OnClick(press.PADDUP)
press.PADDUP.scripts.OnClick(press.PADDUP)
press.PADDUP.scripts.OnClick(press.PADDUP)
press.PADDUP.scripts.OnClick(press.PADDUP)
check("up and down step through them, not the quests", window.TOOLS[window.tool].key == "names" and window.picked == window.pins[2].id)
press.PAD1.scripts.OnClick(press.PAD1)
check("A turns place names off, and the button loses its ring", XIVForeverDB.mapNames == false
    and not window.toolButtons[7].on.shown and window.toolButtons[4].on.shown)
press.PAD1.scripts.OnClick(press.PAD1)
check("and on again", XIVForeverDB.mapNames == nil and window.toolButtons[7].on.shown)
window.press(6)
check("the eye hides the quests and their areas", XIVForeverDB.mapIcons == false and #ns.shaded(window.shades, ns.QuestAreas.LIGHT) == 0
    and window.pinCount == 0 and not window.pins[1].shown)
window.press(6)
check("and shows them again", XIVForeverDB.mapIcons == nil and window.pinCount == 2 and window.pins[1].shown)
window.press(4)
check("the starburst turns fading off, then back to its usual strength", XIVForeverDB.mapMoveFade == 0)
window.press(4)
check("as it was", XIVForeverDB.mapMoveFade == nil)
do
    local toolWas, button = window.tool, window.toolNamed.journal
    check("the Journal's button has no ring while the Journal is hidden", window.TOOLS[5].key == "journal" and not button.on.shown)
    press.PADDUP.scripts.OnClick(press.PADDUP)
    press.PADDUP.scripts.OnClick(press.PADDUP)
    press.PAD1.scripts.OnClick(press.PAD1)
    check("A on it opens the Journal beside the map, and the hand stays", XIVForeverDB.mapLog == nil and ns.MapLog.dock.shown
        and button.on.shown and map.width == 1018 + window.LOG_WIDTH and window.tool == 5 and window.hand.shown)
    button.scripts.OnClick(button)
    check("a click on it closes the Journal again", XIVForeverDB.mapLog == false and not ns.MapLog.dock.shown
        and not button.on.shown and map.width == 1018)
    window.tool = toolWas
end
window.home()
for _ = 1, 200 do
    map.scripts.OnUpdate(map, 0.016)
end
check("the drop lights up while you're in the middle", window.toolButtons[3].on.shown)
window.cx = window.cx + 200
map.scripts.OnUpdate(map, 0.016)
check("and goes out when you scroll away", not window.toolButtons[3].on.shown)
press.PAD2.scripts.OnClick(press.PAD2)
check("B leaves the tools before it closes the map", window.tool == nil and map.shown and not window.hand.shown)
press.PAD4.scripts.OnClick(press.PAD4)
local zones = menus[#menus]
check("Y drops a list of the region's zones from the header, on the controller", #zones == 2 and zones[1].label == "Dun Morogh"
    and zones[1].current and zones[2].label == "Elwynn Forest" and menus.options.drop and menus.options.pad)
zones[2].run()
check("and picking one shows it", window.ui == 1429)
window.openers[1].scripts.OnClick(window.openers[1])
check("the header's upper arrow lists the regions, each with its zones", menus[#menus][1].label == "Eastern Kingdoms"
    and #menus[#menus][1].submenu() == 2)
window.home()
window.picked = 101
press.PAD3.scripts.OnClick(press.PAD3)
check("X opens the picked quest's menu", menus[#menus][1].id == 101 and menus.options.pad)
window.press(8)
check("the padlock keeps Escape from closing the map", XIVForeverDB.mapLock and overrides.ESCAPE == nil)
press.PAD2.scripts.OnClick(press.PAD2)
map.scripts.OnUpdate(map, 1)
check("and B then only gives the controller back", map.shown and not window.active and not window.sticks.shown and not resting)
window.toggle()
map.scripts.OnUpdate(map, 1)
check("opening the map again takes it", map.shown and window.active)
window.press(8)
ns.Binds.inFight = true
fire("PLAYER_REGEN_DISABLED")
map.scripts.OnUpdate(map, 1)
check("a fight gives everything back at once, and the map waits it out", not window.active and claims.paperMap == nil and map.shown)
ns.Binds.inFight = false
map.scripts.OnUpdate(map, 1)
check("and doesn't take the controller back by itself after", not window.active and window.waiting())
XIVForeverDB.mapFightHide = true
fire("PLAYER_REGEN_DISABLED")
check("it can hide for the fight instead", not map.shown)
fire("PLAYER_REGEN_ENABLED")
map.scripts.OnUpdate(map, 1)
check("and come back after, leaving the controller to you", map.shown and not window.active)
fire("PLAYER_REGEN_DISABLED")
window.toggle()
check("you can still open it in the fight", map.shown)
window.toggle()
fire("PLAYER_REGEN_ENABLED")
check("and one you closed stays closed", not map.shown)
window.toggle()
window.release()
now = now + 1
XIVForeverDB.mapFightHide = nil
_G.XIVForeverMapFocus.scripts.OnClick(_G.XIVForeverMapFocus)
map.scripts.OnUpdate(map, 1)
check("Back comes round to the open map", window.active and claims.paperMap.PAD1 == "XIVForeverMapAct" and navLeft > 0)
check("and lets go of it when pressed again", claims["paperMap-back"].PADBACK == "XIVForeverMapRelease")
_G.XIVForeverMapRelease.scripts.OnClick(_G.XIVForeverMapRelease)
map.scripts.OnUpdate(map, 1)
check("leaving it open", map.shown and not window.active and claims.paperMap == nil and claims["paperMap-back"] == nil)
window.focus()
map.scripts.OnUpdate(map, 1)
gameWindow = true
map.scripts.OnUpdate(map, 1)
check("with a game window up, Back moves on to it", claims["paperMap-back"].PADBACK == ns.Binds.GAME)
gameFocused = true
map.scripts.OnUpdate(map, 1)
check("which takes the controller from the map", map.shown and not window.active and claims.paperMap == nil)
window.focus()
map.scripts.OnUpdate(map, 1)
check("a window that already had the cursor doesn't stop you choosing the map, and Back returns to it", window.active
    and claims["paperMap-back"].PADBACK == "XIVForeverMapRelease")
gameWindow, gameFocused = false, false
map.scripts.OnUpdate(map, 1)
XIVForeverDB.mapLog = true
window.relayout()
check("the journal's pointing hand marks the picked quest", L.dock.hand.shown)
XIVForeverDB.mapLog = false
window.relayout()
speed = 7
map.scripts.OnUpdate(map, 0.016)
check("moving hands the stick back to the camera and lets the keys go", not window.active and claims.paperMap == nil
    and not window.sticks.shown and not window.cross.shown and window.aimed == nil)
check("the tools and place names in the corner go with it, the frame and close button stay", not window.tools.shown
    and not window.lines[1].shown and not window.cursorText.frame.shown and window.close.shown ~= false)
for _ = 1, 30 do
    map.scripts.OnUpdate(map, 0.05)
end
check("and fades the map halfway", math.abs(map.alpha - 0.5) < 0.02)
speed = 0
map.scripts.OnUpdate(map, 0.1)
check("standing still doesn't take the map back at once", not window.active)
now = now + 1
map.scripts.OnUpdate(map, 0.1)
check("but does a moment later", window.active and claims.paperMap ~= nil and window.tools.shown and window.lines[1].shown)
do
    local function free()
        return map.shown and not window.active and not window.sticks.shown and claims.paperMap == nil
            and claims["paperMap-back"] == nil
    end
    fire("GLOBAL_REGION_MOUSE_DOWN", nil, "LeftButton")
    check("a click on the world gives the sticks and the buttons back at once", free())
    speed = 7
    for _ = 1, 30 do
        map.scripts.OnUpdate(map, 0.05)
    end
    check("the map fades as one picture, set up before it first shows", map.whole)
    check("so you can run, and the map fades as you do", free() and math.abs(map.alpha - 0.5) < 0.02)
    speed = 0
    map.scripts.OnUpdate(map, 1)
    now = now + 5
    map.scripts.OnUpdate(map, 1)
    check("and it doesn't take them back when you stop", free() and map.alpha > 0.98)
    fire("GLOBAL_REGION_MOUSE_DOWN", CreateFrame("Frame", nil, CreateFrame("Frame", nil, UIParent)), "LeftButton")
    map.scripts.OnUpdate(map, 1)
    check("nor when you click another window", free())
    fire("GLOBAL_REGION_MOUSE_DOWN", window.view, "LeftButton")
    map.scripts.OnUpdate(map, 1)
    check("a click on the map does", window.active and window.sticks.shown and claims.paperMap ~= nil)
    fire("GLOBAL_REGION_MOUSE_DOWN", window.view, "LeftButton")
    map.scripts.OnUpdate(map, 1)
    check("and another on the map keeps it", window.active)
    local isOpen, beside = ns.HudMenu.isOpen, CreateFrame("Frame", nil, UIParent)
    ns.HudMenu.isOpen = function() return true end
    fire("GLOBAL_REGION_MOUSE_DOWN", beside, "LeftButton")
    map.scripts.OnUpdate(map, 1)
    check("so does one in a menu it opened", window.active)
    ns.HudMenu.isOpen = isOpen
    fire("GLOBAL_REGION_MOUSE_DOWN", beside, "LeftButton")
    check("a click on the HUD beside the map lets go too", free())
    window.toggle()
    map.scripts.OnUpdate(map, 1)
    check("and the map's button takes it again", window.active)
end
window.padButtons.PAD2.scripts.OnClick(window.padButtons.PAD2)
map.scripts.OnHide(map)
check("B closes it and lets everything go", not map.shown and claims.paperMap == nil and not window.sticks.shown)
window.toggle()
ns.Binds.inFight = true
fire("PLAYER_REGEN_DISABLED")
window.toggle()
check("in a fight the map's button closes it", not map.shown)
ns.Binds.inFight = false
gamepad = false
window.toggle()
fire("PLAYER_REGEN_DISABLED")
window.toggle()
check("and with a keyboard it always does", not map.shown)
map.scripts.OnHide(map)
window.toggle()
window.track.bottom = 0
cursorY = window.TRACK.height
window.track.scripts.OnMouseDown(window.track)
map.scripts.OnUpdate(map, 0.016)
check("dragging the slider to the top zooms all the way in", near(window.zoom, zone.span / 2048 / window.CLOSEST))
check("where plus dims, with nothing left to do", window.toolButtons[9].face.vertex[1] == window.TOOL_DIM
    and window.toolButtons[10].face.vertex[1] == 1)
cursorY = 0
map.scripts.OnUpdate(map, 0.016)
window.track.scripts.OnMouseUp(window.track)
check("and to the bottom, all the way out", near(window.zoom, 1016 / 1850 * window.ZOOM_MIN))
local function corner(sign)
    local at = map.points.CENTER
    return (at.x + sign * map.width / 2) * map.scale, (at.y - sign * map.height / 2) * map.scale
end
local function pull(button, x, y)
    cursorX, cursorY = 700, 100
    button.scripts.OnMouseDown(button)
    cursorX, cursorY = 700 + x, 100 + y
    map.scripts.OnUpdate(map, 0.016)
end
local leftWas, topWas = corner(-1)
local rightWas, lowWas = corner(1)
pull(window.gripButton, -0.2 * map.width, 0.2 * map.height)
local leftNow, topNow = corner(-1)
local rightNow, lowNow = corner(1)
check("dragging the gold corner resizes the map from its top left", near(map.scale, 0.8) and near(leftNow, leftWas)
    and near(topNow, topWas))
check("with the corner under the pointer", near(rightNow, rightWas - 0.2 * map.width) and near(lowNow, lowWas + 0.2 * map.height))
window.gripButton.scripts.OnMouseUp(window.gripButton)
check("and keeps the size and the place", XIVForeverDB.mapScale == 80 and XIVForeverDB.mapX == math.floor(-0.1 * map.width + 0.5)
    and XIVForeverDB.mapY == math.floor(0.1 * map.height + 0.5) and window.grip == nil)
pull(window.gripButton, 3000, -3000)
rightNow, lowNow = corner(1)
check("growing stops at the edge of the screen", (near(rightNow, 960) or near(lowNow, -540)) and rightNow <= 960.01 and lowNow >= -540.01)
window.gripButton.scripts.OnMouseUp(window.gripButton)
XIVForeverDB.mapScale, XIVForeverDB.mapX, XIVForeverDB.mapY = 80, nil, nil
window.relayout()
pull(window.movers.body, 60, -30)
check("dragging the strip along the top moves the window", near(map.points.CENTER.x * 0.8, 60) and near(map.points.CENTER.y * 0.8, -30)
    and near(map.scale, 0.8))
window.movers.body.scripts.OnMouseUp(window.movers.body)
check("and it stays there", XIVForeverDB.mapX == 60 and XIVForeverDB.mapY == -30 and window.move == nil)
pull(window.movers.body, 5000, 5000)
rightNow = corner(1)
leftNow, topNow = corner(-1)
check("but never off the screen", near(rightNow, 960) and near(topNow, 540))
map.scripts.OnUpdate(map, 0.016)
window.movers.body.scripts.OnMouseUp(window.movers.body)
XIVForeverDB.mapScale, XIVForeverDB.mapX, XIVForeverDB.mapY = nil, nil, nil
window.relayout()
check("the Journal's title moves it too, while it shows", window.movers.log.shown == (window.logSide() ~= 0))
ctrl, cursorX, cursorY = true, 1016 / 2, -716 / 2
window.view.scripts.OnMouseDown(window.view, "LeftButton")
check("Ctrl and a click set the flag too", waypoint ~= nil and window.drag == nil)
ctrl, waypoint = false, nil
window.toggle()
check("the same button closes it", not map.shown)

minimap.cog.scripts.OnClick(minimap.cog)
local cogItems = menus[#menus]
check("the minimap's cog drops its menu, lifted over it", menus.anchor == minimap.cog and menus.options.drop
    and minimap.cog.strata == "DIALOG" and cogItems[1].label == "Map" and cogItems[1].run == window.toggle and cogItems[2].label == "Tracking"
    and cogItems[3].macro == "/calendar" and cogItems[4].label == "Clock")
local tracking = cogItems[2].submenu()
tracking[1].run()
check("tracking lists what you can track and ticks what's on", tracking[2].check and tracks[1].active and tracking[1].check
    and tracking[1].keep and tracking[1].current == nil)
check("without icons, as in XIV", cogItems[1].image == nil and tracking[1].image == nil)
XIVForeverDB.minimapIcons = true
minimap.cog.scripts.OnClick(minimap.cog)
check("unless you ask for them", menus[#menus][1].image.texture == ns.PaperMap.ART and menus[#menus][2].submenu()[2].image.texture == "Mailbox")
XIVForeverDB.minimapIcons = nil
XIVForeverDB.mapReplace = false
minimap.cog.scripts.OnClick(minimap.cog)
check("with the game's map in charge, Map opens that one", menus[#menus][1].run == nil and menus[#menus][1].macro == ns.MapCommand.LOG)
XIVForeverDB.mapReplace = nil
cogItems = menus[#menus - 2]
local addons = cogItems[5].submenu()
check("addons lists the game's addon menu and the minimap buttons it lacks", #addons == 2 and addons[1].label == "Hekili"
    and addons[2].label == "OpenMap")
addons[1].run()
check("and presses them", called == "Hekili LeftButton")
menus.onClose()
check("the cog goes back when the menu closes", minimap.cog.strata == "MEDIUM")

zoneNow = 1453
window.toggle()
check("a zone without a map says so and stays shut", not map.shown and said[1] ~= nil)

do
    map:Hide()
    zoneNow = 1426
    XIVForeverDB = { mapFly = false, mapOpen = "zone", mapDetails = "off", mapHints = "all", mapAreas = "all", mapLog = false, minimapAreas = "all" }
    XIVForeverDB.mapFly = false
    speed, gamepad = 0, true
    window.toggle()
    local function tick() now = now + 1 map.scripts.OnUpdate(map, 1) end
    tick()
    window.rise()
    check("without the painted world, a zone is the top level", window.ui == 1426 and window.world == nil)

    XIVForeverMapWorld = { ui = 947, tiles = 4, rows = 3, tall = 1443, parts = {
        [1] = { ui = 1414, top = 13906.8, left = 6576.2, span = 38092.8, north = 12799.9, west = 17066.6, height = 24533.2, width = 36799.81, x = 455, y = 700 },
        [0] = { ui = 1415, top = 8718.2, left = 27358.6, span = 38092.8, north = 7466.6, west = 16000, height = 23466.6, width = 35199.9, x = 1556, y = 740 },
    }, zones = { 1426, 1545, 752, 1429, 1495, 968 } }
    ;(function()
        gamepad = false
        window.rise()
        check("one level up, the world still fills the window for the mouse", near(window.cx, 2048 - 640) and math.abs(window.cy - 752) < 60)
        gamepad = true
        window.show(1426)
    end)()
    window.rise()
    local px, py = ns.WorldMap.point(0, position[1], position[2])
    check("up one level goes to the painted world, over the zone you left", window.ui == 947 and window.world ~= nil
        and math.abs(window.cx - 1545) < 60 and math.abs(window.cy - 752) < 60)
    check("near enough to name its zones, and the header its region", window.lines[1].text == "Eastern Kingdoms" and window.land.ui == 1415
        and window.labels[3].text.shown and not window.labels[1].text.shown and not window.labels[2].text.shown)
    check("the sheet is as tall as it was painted", window.tall == 1443 and #window.worldPage.tiles == 12)
    tick()
    check("your marker stands where you do, without coordinates", window.root.shown and not window.cursorText.frame.shown
        and not window.playerText.frame.shown and near(px, (27358.6 - position[2]) / 38092.8 * 2048))
    check("your quests show on it", window.pinCount == 3)

    under = 1429
    window.cx, window.cy = 1400, 1000
    tick()
    check("the crosshair lights the zone under it", window.aimed ~= nil and window.aimed.ui == 1429 and askedOf == 1415
        and near(window.aimed.text.color[3], window.AIMED_COLOR[3]))
    window.padButtons.PADLSTICK.scripts.OnClick(window.padButtons.PADLSTICK)
    check("a waypoint set on the world belongs to that zone", waypoint ~= nil and waypoint.ui == 1429)
    waypoint = nil
    window.padButtons.PAD1.scripts.OnClick(window.padButtons.PAD1)
    check("and A opens that zone's map", window.ui == 1429 and window.world == nil and window.cursorText.frame.shown)

    window.press(1)
    tick()
    check("the first tool shows the whole world", window.world ~= nil and near(window.zoom, 1016 / 2048) and window.lines[1].text == "Azeroth"
        and window.labels[1].text.shown and not window.labels[3].text.shown)
    local farther = window.toolNamed.rise.face.vertex
    check("with nothing above it", farther[1] == window.TOOL_DIM)
    window.cx, window.cy = 455, 700
    tick()
    check("there the crosshair lights a continent", window.aimed ~= nil and window.aimed.land.ui == 1414)
    window.padButtons.PAD1.scripts.OnClick(window.padButtons.PAD1)
    tick()
    check("which A brings closer", window.world ~= nil and window.zoom > 1016 / 2048 * 1.5 and window.land.ui == 1414)
    window.openers[1].scripts.OnClick(window.openers[1])
    check("the region list leads with the world", menus[#menus][1].label == "Azeroth" and menus[#menus][1].current
        and menus[#menus][2].label == "Eastern Kingdoms")

    local link = ns.WorldMap.link
    local function onWorld()
        if window.world then return window.cx, window.cy, window.zoom end
        local scale, x, y = link(window.zone)
        return (window.cx - x) / scale, (window.cy - y) / scale, window.zoom * scale
    end
    local function pageFor(ui)
        for _, page in ipairs(window.pages) do if page.ui == ui then return page end end
    end
    local function step() now = now + 0.016 map.scripts.OnUpdate(map, 0.016) end

    local function sweep(from, tilt, frames)
        under = from
        window.STICKS.Camera.y = tilt
        local wasX, wasY, wasZoom = onWorld()
        local wasPage, widest, changed, fades = pageFor(from) and pageFor(from).alpha or 0, { all = 0, swap = 0 }, nil, true
        local paperWas = window.ground.frame.alpha
        for index = 1, frames do
            local before = window.ui
            step()
            local x, y, zoom = onWorld()
            local moved = math.max(math.abs(math.log(zoom / wasZoom)), math.abs(x - wasX) * zoom / 100, math.abs(y - wasY) * zoom / 100)
            widest.all = math.max(widest.all, moved)
            if window.ui ~= before then widest.swap = moved end
            local page = pageFor(from) and pageFor(from).alpha or 0
            fades = fades and math.abs(page - wasPage) < 0.15 and math.abs(window.ground.frame.alpha - paperWas) < 0.2
            paperWas = window.ground.frame.alpha
            if window.ui ~= before then changed = { index, page, window.ground.frame.alpha } end
            wasX, wasY, wasZoom, wasPage = x, y, zoom, page
        end
        window.STICKS.Camera.y = 0
        return widest, changed, fades
    end

    gamepad = true
    for _, page in ipairs(window.pages) do page.ui = nil end
    window.show(1426)
    for _ = 1, 90 do step() end
    check("up close, the paper covers the painted world", pageFor(1426).alpha == 1 and window.ground.frame.alpha == 1
        and not window.worldPage.frame.shown)
    local widest, changed, fades = sweep(1426, -1, 160)
    check("zooming out runs on from the zone to the whole world", window.world ~= nil and near(window.zoom, 1016 / 2048))
    check("which ends up in the middle of the window", near(window.cx, 1024) and near(window.cy, 721.5))
    check("with no jump where one map becomes the other", widest.swap < 0.03 and widest.all < 0.25 and changed ~= nil)
    check("because the same paper is still there, and only fades into the painted world farther out", changed[3] == 1
        and fades and pageFor(1426).alpha == 0 and not pageFor(1426).frame.shown and not window.ground.frame.shown and window.worldPage.frame.shown)
    window.cx, window.cy = 1545, 752
    widest, changed, fades = sweep(1426, 1, 160)
    check("and zooming in runs on into the zone under the crosshair", window.ui == 1426 and window.world == nil and widest.all < 0.03
        and changed ~= nil and fades and pageFor(1426).alpha == 1)
    check("whose border lies exactly where the world has it", near(pageFor(1426).frame.points.CENTER.x, (1024 - window.cx) * window.zoom))

    do
        local wx, wy = onWorld()
        window.overview()
        window.flyTo(wx, wy, 38092.8 / 2048 / 14)
        for _ = 1, 60 do step() end
        local half = window.ground.frame.alpha
        check("part of the way, both show", window.world ~= nil and half > 0.2 and half < 0.8 and window.worldPage.frame.shown
            and window.ground.frame.shown)
        local x, y, unit = ns.middle()
        check("the paper lying where the painting has it", near(unit, 14) and ns.lies(window.ground, ns.tilesOf(window.ground), x, y, unit)
            and near(window.worldPage.frame.points.TOPLEFT.x, 508 - wx * window.zoom))
        window.flyTo(wx, wy, 38092.8 / 2048 / 8)
        step()
    end
    check("and quest pins grow from the world's size to the zone's", window.pins[1].width > 32 * 0.7 and window.pins[1].width < 32)

    window.overview()
    for _ = 1, 30 do step() end
    window.cx, window.cy = 1545, 752
    local oldCursor = GetCursorPosition
    local aimX, aimY = 0, 0
    local function mouse(ox, oy)
        local scale = window.view:GetEffectiveScale()
        aimX = (window.view:GetLeft() + window.WIDTH / 2 + ox) * scale
        aimY = (window.view:GetTop() - window.HEIGHT / 2 - oy) * scale
    end
    mouse(200, 100)
    GetCursorPosition = function() return aimX, aimY end
    local function below()
        local x, y = onWorld()
        local scale = window.view:GetEffectiveScale()
        local ox = aimX / scale - window.view:GetLeft() - window.WIDTH / 2
        local oy = window.view:GetTop() - aimY / scale - window.HEIGHT / 2
        local _, _, zoom = onWorld()
        return x + ox / zoom, y + oy / zoom
    end
    local bx, by = below()
    window.view.scripts.OnMouseWheel(window.view, 1)
    local first = window.zoom
    step()
    local second = window.zoom
    for _ = 1, 60 do step() end
    local ex, ey = below()
    check("a notch of the wheel eases in rather than jumping", second > first and second < first * 1.1 and near(window.zoom / first, 1.2)
        and window.wheel == 0)
    check("and keeps the place under the mouse where it is", near(ex, bx, 0.01) and near(ey, by, 0.01))
    window.wheel = math.log(3)
    under = 1426
    window.cx, window.cy, window.zoom = 1720, 750, 3
    mouse(-420, 0)
    window.wheel = math.log(1.8)
    local off = 0
    for _ = 1, 160 do
        step()
        if window.ui == 1426 then off = math.max(off, window.cx - 2048) end
    end
    check("the ground goes on past a zone's side, so wheeling in there stays there", window.ui == 1426 and off > 0 and window.cx > 2048)
    GetCursorPosition = oldCursor

    window.show(1426)
    under = 1429
    for _ = 1, 30 do step() end
    window.cx, window.cy = 2060, 1500
    window.STICKS.Movement.x = 1
    step()
    window.STICKS.Movement.x = 0
    local kept = window.ui
    for _ = 1, 9 do step() end
    local still = window.ui
    local wx, wy, wz = onWorld()
    for _ = 1, 2 do step() end
    local second = pageFor(1429)
    local x2, y2, z2 = onWorld()
    check("scrolling into the next zone moves on to it after a moment", kept == 1426 and still == 1426 and window.ui == 1429 and second ~= nil)
    check("with nothing on the ground moving", near(wx, x2) and near(wy, y2) and near(wz, z2))
    check("its border and banner fading in over those of the zone you left", second.alpha > 0 and second.alpha < 0.5
        and pageFor(1426).alpha == 1 and second.order > pageFor(1426).order and window.lines[2].text == "Elwynn Forest"
        and window.title.text == "Elwynn Forest" and second.ribbon.level > pageFor(1426).ribbon.level)
    for _ = 1, 90 do step() end
    check("until it's all you see", second.alpha == 1 and pageFor(1426).alpha == 0)

    ;(function()
        local fit = 1016 / 1850
        local function rest(count) for _ = 1, count do step() end end
        XIVForeverMapLabels = { [1426] = { places = { 131, 900, 1100 }, exits = { 12, 1100, 2000, 0, 1 } },
            [1429] = { places = { 1001, 1024, 300, 1002, 1400, 700, 1003, 1024, 1900 }, exits = {} } }
        under = 1426
        ns.WorldMap.neighbours = {}
        for _, one in ipairs(window.pages) do one.ui = nil end
        window.show(1426)
        rest(30)
        local page = pageFor(1426)
        local beside = window.around[1]
        local function named(text)
            for index = 1, window.labelCount do if window.labels[index].text.text == text then return window.labels[index] end end
        end
        check("a zone knows the ones it meets, and where they lie", #window.around == 1 and beside.ui == 1429
            and near(beside.scale, 4000 / 4417.708) and near(beside.x, (1441.667 - 1000) / 4417.708 * 2048) and near(beside.y, (-3341.667 + 8000) / 4417.708 * 2048))
        check("the whole zone stands out, those around it faded under plain paper", page.shroud.shown and near(page.shroud.alpha, 0.6)
            and page.border.texture:find("1426_edge", 1, true) and page.outline.texture:find("1426_veil", 1, true)
            and near(page.shroud.width, 3 * 2048 * fit) and near(page.frame.width, 2048 * fit) and page.frame.alpha == 1)
        check("its banner over the top, its exit arrow on the border", page.ribbon.shown and page.ribbon.alpha == 1 and page.exits == 1
            and near(page.arrows[1].art.points.CENTER.y, -(2000 - 105) * fit) and near(page.arrows[1].art.rotation, -math.pi / 2))
        check("no names out there yet", named("Area 1001") ~= nil and not named("Area 1001").on and named("Area 1003") == nil)
        now = now + 3
        rest(1)
        check("and the banner stays while the whole zone is in view", page.ribbon.alpha == 1)

        window.zoomBy(2.2, 0, 0)
        rest(2)
        check("closer in the zones around it are drawn as clearly, with no border", not page.shroud.shown and not page.frame.shown)
        check("and the banner steps aside", page.ribbon.alpha == 0)
        window.flyTo(1024, 2048, window.zoom)
        rest(2)
        check("their names come up where they lie", named("Area 1001").on and ns.liesAt(named("Area 1001").text, 508 + (beside.x + 1024 * beside.scale - 1024) * window.zoom,
            -(358 + (beside.y + 300 * beside.scale - 2048) * window.zoom)) and beside.shade ~= nil)
        under = 1429
        window.flyTo(1024, 2060, window.zoom)
        rest(12)
        local passed, left = pageFor(1429), pageFor(1426)
        check("crossing over brings the next zone's banner down", window.ui == 1429 and passed.ribbon.alpha > 0 and left.alpha > 0 and left.alpha <= 1)
        rest(60)
        check("alone", passed.ribbon.alpha == 1 and not left.ribbon.shown)
        now = now + 3
        rest(2)
        check("for a moment", passed.ribbon.alpha == 0)

        XIVForeverDB.mapBeyond = "show"
        under = 1426
        window.show(1426)
        rest(30)
        check("Always drawn keeps the zones around as clear as yours", not page.shroud.shown and pageFor(1426).frame.shown and #window.around == 1)
        do
            local areas, maps, far = ns.QuestAreas, XIVForeverMaps, XIVForeverMaps[1429]
            local nearer = setmetatable({ top = -5500, north = -5400 }, { __index = far })
            maps[1429], ns.WorldMap.neighbours, _G.gameGround = nearer, {}, { -5700, -6100, 300, -300 }
            local function drawnIn(id)
                local found = {}
                for _, view in ipairs(window.shadeViews) do
                    local patch = view.held[id]
                    if view.how ~= "off" and patch and patch.shown then found[#found + 1] = view.ui end
                end
                return #found, found[1]
            end
            local function look(home, shapes)
                _G.questHome, XIVForeverDB.mapShapes = home, shapes
                fire("QUEST_LOG_UPDATE")
                areas.forget()
                window.show(1426)
                window.flyTo(1024, 1400, 0.5)
                rest(60)
                ns.finishAreas()
            end
            shaped[101] = 1
            look(1426, "game")
            local count, ui = drawnIn(101)
            local shapes = areas.known[101].shapes
            check("an area two zones' maps both hold is drawn once, by the quest's own zone", count == 1 and ui == 1426
                and shapes[1426].traced and shapes[1429].traced and shapes[1429].within[1426])
            look(1429, "game")
            count, ui = drawnIn(101)
            check("whichever that is", count == 1 and ui == 1429)
            look(0, "game")
            count = drawnIn(101)
            check("or by one of them when the game can't say", count == 1)
            areas.cache[101][1429] = nil
            look(1429, "spawns")
            count, ui = drawnIn(101)
            check("QuestieDB's spots go before the game's area from the next zone", count == 1 and ui == 1426
                and not areas.known[101].shapes[1426].traced and areas.known[101].shapes[1429].traced)
            maps[1429], ns.WorldMap.neighbours, _G.gameGround, _G.questHome, shaped[101] = far, {}, nil, nil, nil
            XIVForeverDB.mapShapes = nil
            areas.forget()
            window.show(1426)
            rest(30)
        end
        XIVForeverDB.mapBeyond = "hide"
        window.reframe()
        page = pageFor(1426)
        check("Blank paper leaves the zone alone on its page, as in XIV", near(page.shroud.alpha, 0.96) and #window.around == 0
            and named("Area 1001") == nil)
        window.zoomBy(3, 0, 0)
        rest(2)
        check("at any zoom", near(page.shroud.alpha, 0.96) and page.frame.alpha == 1)
        XIVForeverDB.mapBeyond = nil
        XIVForeverMapLabels = nil

        XIVForeverMaps[1455] = { map = 0, top = -4567.7, left = -713.6, span = 954, tiles = 4, north = -4569.2, west = -713.6, height = 527.6, width = 790.6 }
        ns.WorldMap.neighbours = {}
        under = 1426
        window.show(1455)
        check("Ironforge opens laid over its mountain", window.ui == 1455 and window.city.frame.shown and window.city.frame.alpha == 1
            and window.city.outline.texture:find("1455_land", 1, true) and near(window.city.frame.points.TOPLEFT.x, -1024 * window.zoom) and #window.around == 0)
        rest(60)
        local wx, wy = onWorld()
        window.STICKS.Camera.y = -1
        local seen, most, was = {}, 0, 1
        for _ = 1, 40 do
            step()
            local alpha = window.city.frame.shown and window.city.frame.alpha or 0
            most, was = math.max(most, math.abs(alpha - was)), alpha
            if alpha > 0.1 and alpha < 0.9 then seen[#seen + 1] = alpha end
        end
        window.STICKS.Camera.y = 0
        rest(60)
        local mx, my = onWorld()
        check("zooming out melts it back into the mountain", window.ui == 1426 and #seen > 3 and most < 0.25 and not window.city.frame.shown)
        check("with the ground staying where it was", near(wx, mx) and near(wy, my))
        window.STICKS.Camera.y = 1
        local came = nil
        for index = 1, 120 do
            step()
            if window.ui == 1455 and came == nil then came = window.city.frame.shown and window.city.frame.alpha or 0 end
        end
        window.STICKS.Camera.y = 0
        rest(60)
        check("and zooming in over it brings it back the same way", came ~= nil and came < 0.3 and window.ui == 1455 and window.city.frame.alpha == 1)
        XIVForeverMaps[-36] = { map = 36, dungeon = 1581, top = 391, left = -144, span = 1024, floor = 0, grid = "0000011001100000" }
        window.show(-36)
        rest(2)
        check("a dungeon's map opened from the city hides the city", window.ui == -36 and not window.city.frame.shown)
        window.show(1455)
        rest(2)
        check("and going back shows it again", window.ui == 1455 and window.city.frame.shown and window.city.frame.alpha == 1)
        XIVForeverMaps[-36] = nil
        XIVForeverMaps[1455] = nil
        ns.WorldMap.neighbours = {}

        local every = XIVForeverMapGround[0]
        local bare = {}
        for level = 0, 4 do bare[level] = string.rep("0", #every[level]) end
        XIVForeverMapGround[0] = bare
        window.show(1426)
        local sea, others = 0, 0
        for _, tile in ipairs(ns.tilesOf(window.ground)) do
            if tile.texture:find("Ground\\sea", 1, true) then sea = sea + 1 else others = others + 1 end
        end
        check("where nothing was drawn, there's sea", sea > 0 and others == 0)
        window.zoomBy(4, 0, 0)
        rest(60)
        check("not holes, nor sharper pieces that don't exist", ns.finest(window.ground) == 1)
        XIVForeverMapGround[0] = every
        under = 1429
        window.show(1429)
        rest(60)
    end)()

    XIVForeverDB.mapFly = true
    under = nil
    window.show(1426)
    check("with Fly to places, another zone is a flight, not a cut", window.flight ~= nil and window.ui == 1429)
    local x0, y0, z0 = onWorld()
    local jump = 0
    for _ = 1, 200 do
        step()
        local x, y, zoom = onWorld()
        jump = math.max(jump, math.abs(math.log(zoom / z0)), math.sqrt((x - x0) ^ 2 + (y - y0) ^ 2) * zoom / 1016)
        x0, y0, z0 = x, y, zoom
    end
    check("one unbroken move that lands on the zone", window.flight == nil and window.ui == 1426 and jump < 0.12
        and near(window.cx, 1024) and near(window.cy, 1024) and near(window.zoom, 1016 / 1850))
    window.overview()
    check("and so is the way up to the world", window.flight ~= nil and window.world == nil)
    for _ = 1, 200 do step() end
    check("which ends on all of it", window.world ~= nil and near(window.zoom, 1016 / 2048) and near(window.cx, 1024))
    XIVForeverDB.mapFly = false
    window.show(1426)
    gamepad = false
    window.view.scripts.OnMouseDown(window.view, "RightButton")
    check("and so does a right-click", window.world ~= nil)
    under = nil
    map:Hide()
    zoneNow = 9999
    window.toggle()
    check("where no zone has a paper map, the world opens", map.shown and window.ui == 947 and window.here == nil)
    tick()
    zoneNow = 1426
    map:Hide()
    XIVForeverMapWorld = nil
end

do
    map:Hide()
    zoneNow = 1426
    XIVForeverDB = { mapFly = false, mapLog = true, mapDetails = "below" }
    speed, gamepad, waypoint, under = 0, true, nil, nil
    window.picked, window.left = nil, nil
    local facts, marks, quest, route = ns.QuestFacts, ns.MapMarks, ns.QuestPage, ns.Route
    local press = window.padButtons
    local function hit(key) press[key].scripts.OnClick(press[key]) end
    local function tick() now = now + 1 map.scripts.OnUpdate(map, 0.016) end
    local function hinted()
        local list = {}
        for _, slot in ipairs(window.hints) do
            if slot.label.shown then list[#list + 1] = slot.label.text end
        end
        return table.concat(list, ", ")
    end
    local function lines()
        local list = {}
        for _, line in ipairs(quest.ui.texts) do
            if line.shown then list[#list + 1] = line.text end
        end
        return table.concat(list, " / ")
    end

    local function shut()
        window.toggle()
        map.scripts.OnHide(map)
    end

    local ux, uy = ns.PaperMap.uv(zone, position[1], position[2])
    facts.prepare = ns.readFacts
    window.toggle()
    check("the map opens on you, closer in than the whole zone", near(window.cx, ux * 2048) and near(window.cy, uy * 2048)
        and near(window.zoom, 1016 / 1850 * 2))
    window.zoomBy(1.3, 0, 0)
    window.flyTo(900, 800, window.zoom)
    local leftZoom = window.zoom
    shut()
    window.toggle()
    check("each time", near(window.cx, ux * 2048) and near(window.zoom, 1016 / 1850 * 2))
    XIVForeverDB.mapOpen = "last"
    window.flyTo(900, 800, leftZoom)
    shut()
    window.toggle()
    check("or where you left it", window.cx == 900 and window.cy == 800 and near(window.zoom, leftZoom))
    shut()
    window.left.here = 1429
    window.toggle()
    check("unless you've changed zones since", near(window.cx, ux * 2048))
    XIVForeverDB.mapOpen = nil

    check("QuestieDB is read in the background, once", facts.asked and ns.Background.ticker.shown and not facts.ready and marks.count == 0)
    ns.finishAreas()
    facts.prepare()
    check("and then it rests", facts.ready and not ns.Background.ticker.shown)
    local grelin, talin, inn = marks.marks[1], marks.marks[2], marks.marks[3]
    check("quests you can take share a mark for each person giving them, locked ones have none", marks.count == 3
        and grelin.from == 8001 and #grelin.ids == 2 and talin.from == 8002 and #talin.ids == 1)
    check("with your faction's services", inn.from == 8003 and ns.QuestFacts.SERVICES[inn.service].label == "Innkeeper" and inn.icon.texture == "MapSymbols")
    local been = { position[1], position[2] }
    position[1], position[2] = zone.north - 0.31 * zone.height, zone.west - 0.3 * zone.width
    now = now + 1
    minimap.tick(0.016)
    local offered = minimap.marks[1]
    check("the minimap marks quests you can take near you, smaller than your own, with no arrow to far ones", minimap.markCount == 4
        and offered.icon.shown and offered.icon.width == 24 and minimap.marks[3].icon.width == 32 and not minimap.marks[2].icon.shown
        and not minimap.marks[2].arrow.shown)
    local mine = minimap.marks[3].icon.coords
    check("and tells them from the ones you have", mine[1] ~= offered.icon.coords[1])
    local rise, south = offered.icon.points.CENTER.y, position[1]
    position[1] = south - (90 - rise) * minimap.yards
    minimap.tick(0.016)
    check("they reach as far as the game's own, so ours always covers them", offered.icon.shown and near(offered.icon.points.CENTER.y, 90))
    position[1] = south - (minimap.dots + 1 - rise) * minimap.yards
    minimap.tick(0.016)
    check("and end where the game's do", not offered.icon.shown)
    position[1] = south
    XIVForeverDB.minimapOffers = false
    minimap.refresh()
    now = now + 1
    minimap.tick(0.016)
    check("which can be turned off", minimap.markCount == 2)
    XIVForeverDB.minimapOffers = nil
    minimap.refresh()
    position[1], position[2] = been[1], been[2]

    XIVForeverDB.mapServices = false
    marks.load()
    check("services can be turned off", marks.count == 2 and not inn.shown)
    XIVForeverDB.mapServices, XIVForeverDB.mapOffers = nil, false
    marks.load()
    check("and so can the quests", marks.count == 1 and marks.marks[1].from == 8003)
    XIVForeverDB.mapOffers = nil
    offerStates[203] = nil
    for _, fn in ipairs(watchers) do fn() end
    check("a quest you take leaves the map", marks.count == 2)
    offerStates[203] = "offer"
    for _, fn in ipairs(watchers) do fn() end
    local clear = marks.CLEAR
    marks.CLEAR, marks.zoom = 5000, nil
    marks.place()
    check("marks that would overlap fold into one", marks.marks[1].shown and #marks.marks[1].near == 2 and not marks.marks[2].shown
        and not marks.marks[3].shown)
    marks.CLEAR, marks.zoom = clear, nil
    marks.place()

    local gx, gy = texelOf(0.3, 0.3)
    window.flyTo(gx, gy, 1.5)
    window.picked = nil
    tick()
    tick()
    check("the crosshair aims at them too", window.aimed == marks.marks[1] and hinted() == "Go Here, Waypoint, More")
    hit("PAD1")
    check("and A sets a waypoint there", waypoint ~= nil and near(waypoint.x, 0.3) and near(waypoint.y, 0.3) and led == true)
    route.stop()
    check("without a quest to its name", waypoint == nil and ns.DutyList.waypoint == nil)

    ;(function()
        local entrances, tip = ns.Entrances, {}
        local offers = marks.count
        local drawn = { map = 90, dungeon = 1590, top = 391, left = -144, span = 1024, floor = 0, grid = "0000011001100000" }
        GameTooltip.AddDoubleLine = function(_, left, right) tip[#tip + 1] = left .. "/" .. right end
        XIVForeverMaps[-90], XIVForeverMaps[-409] = drawn, { map = 409, dungeon = 1409, top = 391, left = -144, span = 1024, floor = 0, grid = "0000011001100000" }
        ns.ENTRANCE_LIST[1426] = { 1, 90, 0.7, 0.4, 1, 90, 0.8, 0.45, 2, 409, 0.7, 0.4, 3, 1133, 0.2, 0.2, 4, 0, 0.9, 0.2, 3, 1134, 0.7005, 0.4 }
        local function named(name)
            for index = 1, window.labelCount do
                local label = window.labels[index]
                if label.door and label.text.text == name then return label end
            end
        end
        local whole, labels = 1016 / 1850, XIVForeverMapLabels
        XIVForeverMapLabels = { [1426] = { exits = {}, places = { 1590, 600, 600, 131, 300, 1500 } } }

        window.flyTo(1024, 1024, whole)
        window.applyTools()
        tick()
        local door, second, raid, cave, mine, inside = unpack(marks.marks, offers + 1, offers + 6)
        check("dungeon and raid entrances join the marks", marks.count == offers + 6 and door.shown and second.shown and door.icon.texture:find("Map$")
            and near(door.width, 24) and near(door.icon.coords[1], 856 / 1024))
        check("two behind one door share a mark", not raid.shown and door.near[1] == raid)
        check("caves wait until you zoom in", not cave.shown and not mine.shown and not inside.shown and #door.near == 1)
        local gnome, core = named("Area 1590"), named("Area 1409")
        check("each dungeon has its name under its first mark, clickable to its map", gnome and gnome.ui == -90 and gnome.free and gnome.text.shown and near(gnome.x, door.x))
        check("instead of a place's name saying it twice", window.labelCount == 3 and window.labels[3].text.text == "Kharanos")
        check("and names at one door stack, both in sight", core and core.ui == -409 and core.drop > gnome.drop and core.free and core.text.shown)

        window.flyTo(1024, 1024, whole * 2)
        tick()
        check("then they show, smaller, but not at a dungeon's own door", cave.shown and mine.shown and cave.width < door.width and not inside.shown and door.near[2] == inside)
        marks.enter(door)
        check("the tip names all of it", table.concat(tip, " ") == "Area 1590/Dungeon Area 1409/Raid Area 1134/Cave")
        tip = {}
        marks.enter(cave)
        marks.enter(mine)
        check("a cave without a name is just a mine", table.concat(tip, " ") == "Area 1133/Cave Mine/")

        local before = #menus
        window.flyTo(door.x, door.y, whole * 2)
        tick()
        tick()
        check("the crosshair finds the entrance", window.aimed == door and hinted() == "Go Here, Menu, Waypoint, More")
        hit("PAD3")
        local items = menus[#menus]
        check("its menu has the way there and the maps inside", #menus == before + 1 and #items == 3 and items[1].label == "Go Here"
            and items[2].label == "Map of Area 1590" and items[3].label == "Map of Area 1409")
        items[1].run()
        check("the way there leads to the door", waypoint ~= nil and near(waypoint.x, 0.7) and near(waypoint.y, 0.4))
        route.stop()
        items[2].run()
        check("and the map opens", window.ui == -90)
        check("with no marks of the zone's in there", marks.count == 0)
        window.show(1426)
        window.flyTo(cave.x, cave.y, whole * 2)
        tick()
        tick()
        check("a cave has no map to open", window.aimed.entrance == 3 and hinted() == "Go Here, Waypoint, More")

        XIVForeverDB.mapDungeons = false
        window.applyTools()
        check("dungeons can be turned off, names and all", marks.count == offers + 3 and named("Area 1590") == nil)
        XIVForeverDB.mapDungeons, XIVForeverDB.mapCaves = nil, false
        window.applyTools()
        check("and so can caves", marks.count == offers + 3 and named("Area 1590") ~= nil)
        XIVForeverDB.mapCaves, XIVForeverDB.mapIcons = nil, false
        window.applyTools()
        check("the eye button hides both", marks.count == 0 and named("Area 1590") == nil)
        XIVForeverDB.mapIcons = nil

        local home = { position[1], position[2] }
        local function travel(id, kind, summoned)
            position[1], position[2] = zone.north - 0.6 * zone.height, zone.west - 0.3 * zone.width
            fire("LOADING_SCREEN_ENABLED")
            position[1] = nil
            fire("PLAYER_LEAVING_WORLD")
            if summoned then C_SummonInfo.ConfirmSummon() end
            ns.instance, ns.instanceType, ns.instanceName = id, kind, "The Tainted Scar"
            fire("PLAYER_ENTERING_WORLD")
            local saved = XIVForeverDB.entrances and XIVForeverDB.entrances[id]
            fire("PLAYER_LEAVING_WORLD")
            ns.instance, ns.instanceType, ns.instanceName = 0, nil, nil
            position[1], position[2] = home[1], home[2]
            fire("PLAYER_ENTERING_WORLD")
            return saved
        end
        check("a summon into an unknown dungeon says nothing about its door", travel(2789, "party", true) == nil)
        ns.partyLFG = true
        check("nor does the group finder", travel(2789, "party") == nil)
        ns.partyLFG = nil
        check("nor a battleground, nor a dungeon already listed", travel(30, "pvp") == nil and travel(90, "party") == nil)
        local found = travel(2789, "party")
        check("walking into one does", found and found.ui == 1426 and near(found.u, 0.3) and near(found.v, 0.6) and found.kind == 1)
        window.applyTools()
        local last, name = marks.marks[marks.count], named("The Tainted Scar")
        check("from then on it's on the map, by the name the game gave it", last.entrance == 1 and last.from == 2789 and near(last.u, 0.3)
            and name ~= nil and name.ui == nil and #marks.menu(last) == 1)

        XIVForeverMapLabels = labels
        XIVForeverDB.entrances, ns.ENTRANCE_LIST[1426], entrances.learned = nil, nil, {}
        XIVForeverMaps[-90], XIVForeverMaps[-409], GameTooltip.AddDoubleLine = nil, nil, nil
        window.applyTools()

        local count, sound = 0, true
        for ui, list in pairs(ns.realEntrances) do
            for at = 1, #list, entrances.FIELDS do
                count = count + 1
                sound = sound and entrances.LABELS[list[at]] and list[at + 2] > 0 and list[at + 2] < 1 and list[at + 3] > 0 and list[at + 3] < 1
                    and (list[at + 1] > 0 or not entrances.instance(list[at])) and #list % entrances.FIELDS == 0
            end
        end
        check("the list that ships is sound", sound and count > 150)
    end)()

    XIVForeverDB.mapLog = false
    window.relayout()
    check("without the Journal the details open over the map, once there's a quest", quest.place() == "beside" and not quest.available())
    XIVForeverDB.mapLog = true
    window.relayout()
    window.flyTo(1800, 1800, 1.5)
    tick()
    tick()
    check("with nothing under the crosshair, the hints are few", hinted() == "Zoom In, Quests, More")
    padState.buttons[5] = true
    tick()
    check("holding LB shows them all", hinted():find("Choose Zone") ~= nil and hinted():find("Switch") ~= nil)
    padState.buttons[5] = nil
    tick()
    check("until you let go", hinted() == "Zoom In, Quests, More")

    L.draw()
    window.pick(101)
    local spec = quest.spec
    check("the picked quest's details show below the list", quest.ui.frame.shown and quest.ui.plain.shown and not quest.ui.gold.shown
        and spec.title == "Dwarven Outfitters" and L.room < L.dock.height)
    local text = lines()
    check("its objectives, with who drops what", text:find("Tough Wolf Meat: 4/8 / Dropped by Young Wolf (Lv. 1–2)", 1, true) ~= nil)
    check("who to return to", text:find("Then return to Talin Keeneye, Dun Morogh.", 1, true) ~= nil)
    check("its reputation", text:find("Reputation: Ironforge +250", 1, true) ~= nil)
    check("its place in the chain", text:find("Part 1 of 3. Next: A New Threat", 1, true) ~= nil)
    check("and its story", text:find("Grelin needs meat.", 1, true) ~= nil)
    check("the list leaves the steps to them", L.entries[3].kind ~= "step")
    check("the best upgrade among them has the arrow", spec.choices[1].upgrade and not spec.choices[2].upgrade)
    check("rewards say what you can't use", #spec.choices == 2 and spec.choices[2].cannot and not spec.choices[1].cannot and spec.money == 25)

    window.flyTo(1800, 1800, 1.5)
    tick()
    tick()
    check("the hints offer the details", hinted() == "Zoom In, Quests, Details, More")
    hit("PADDRIGHT")
    check("D-pad right goes into them, onto the buttons", window.reading and quest.ui.hand.shown and quest.row == #quest.rows
        and hinted() == "Confirm, Scroll, Choose, Back")
    hit("PAD1")
    check("where A sets the way", ns.DutyList.waypoint == 101 and waypoint.ui == 1426 and quest.rows[quest.row][1] ~= nil)
    hit("PAD1")
    check("and clears it", waypoint == nil and ns.DutyList.waypoint == nil)
    hit("PADDRIGHT")
    hit("PAD1")
    check("Abandon asks as the Duty List does", abandoned == 101)
    local wasPicked, wasZoom = window.picked, window.zoom
    hit("PADDUP")
    check("the D-pad moves among the rewards, not the quests", quest.row == #quest.rows - 1 and window.picked == wasPicked)
    quest.most, quest.offset = 200, 0
    padState.buttons = {}
    window.sticks.scripts.OnGamePadStick(window.sticks, "Camera", 0, -1)
    map.scripts.OnUpdate(map, 0.05)
    window.sticks.scripts.OnGamePadStick(window.sticks, "Camera", 0, 0)
    check("the right stick scrolls them, not the map", quest.offset > 0 and window.zoom == wasZoom)
    hit("PAD2")
    check("B gives the map back", not window.reading and map.shown and not quest.ui.hand.shown)
    hit("PAD2")
    check("and B again closes it", not map.shown)
    map.scripts.OnHide(map)
    window.toggle()
    tick()

    XIVForeverDB.mapDetails = "page"
    L.draw()
    check("as a page, the list keeps its place until you open one", not quest.ui.frame.shown and L.list.shown and L.entries[3].kind == "step")
    hit("PADDDOWN")
    check("moving down the list only shows where the quest is", window.picked == 102 and window.shades.id == 102
        and not quest.ui.frame.shown and L.list.shown)
    window.active = true
    window.redrawHints()
    check("and offers its page", hinted():find("Details, Quest Menu", 1, true) == 1)
    hit("PAD1")
    check("which A opens, wherever the map is", quest.ui.frame.shown and window.reading and quest.spec.id == 102)
    hit("PAD2")
    check("and B closes at once", not quest.ui.frame.shown and not window.reading and map.shown and L.list.shown)
    window.zoomBy(1.1, 0, 0)
    check("once you move the map, A is the map's again", not window.listed)
    L.rows[2].scripts.OnClick(L.rows[2], "LeftButton")
    check("clicking a quest opens its page too", window.picked == 101 and quest.ui.frame.shown and quest.ui.gold.shown and not L.list.shown
        and not L.dock.footer.shown and not L.dock.hand.shown and not quest.ui.close.shown)
    check("its first button goes back", quest.ui.sheet ~= nil and quest.rows[#quest.rows][1].run == quest.close)
    check("the open page has the D-pad, on Back, since the list is under it", window.reading and quest.col == 1)
    hit("PADDDOWN")
    hit("PADDUP")
    check("up and down stay in the page", window.picked == 101 and window.reading and quest.ui.frame.shown)
    quest.row, quest.col = #quest.rows, 1
    hit("PADDLEFT")
    check("and left from there turns back to the list", not window.reading and not quest.ui.frame.shown and L.list.shown
        and L.dock.footer.shown and map.shown)
    XIVForeverDB.mapLog = false
    window.relayout()
    window.pick(102)
    check("without the Journal, picking alone doesn't open it", not quest.ui.frame.shown)
    window.pins[1].scripts.OnClick(window.pins[1])
    check("a click on its mark does, over the map", quest.ui.frame.shown and quest.ui.close.shown)
    hit("PAD2")
    check("and B closes it", not quest.ui.frame.shown and map.shown)

    XIVForeverDB.mapDetails, XIVForeverDB.mapLog = "beside", false
    window.relayout()
    window.pick(102)
    check("beside the Journal, or without it, picking a quest opens its page over the map", quest.ui.frame.shown and quest.ui.close.shown
        and quest.ui.frame.points.TOPRIGHT.rel == window.body and lines():find("Return to Yori Crackhelm, Dun Morogh.", 1, true) ~= nil)
    XIVForeverDB.mapLog, XIVForeverDB.mapLogSide = true, "left"
    window.relayout()
    check("on the Journal's side, clear of the tools", quest.ui.frame.points.TOPLEFT.rel == window.body
        and quest.ui.frame.points.TOPLEFT.x > window.toolButtons[1].width)
    quest.ui.close.scripts.OnClick(quest.ui.close)
    check("its X closes it", not quest.ui.frame.shown and map.shown)
    XIVForeverDB.mapLogSide = nil
    window.pick(101)
    hit("PADDRIGHT")
    local taken = table.remove(log, 4)
    fire("QUEST_LOG_UPDATE")
    check("a quest that leaves the log takes its page with it", not quest.ui.frame.shown and not window.reading and not quest.open)
    table.insert(log, 4, taken)
    XIVForeverDB.mapDetails = "off"
    L.draw()
    window.pick(101)
    check("off, there are none", not quest.ui.frame.shown and not quest.available())
    XIVForeverDB.mapDetails = "below"
    L.draw()

    shut()
    window.picked = nil
    window.toggleLog()
    tick()
    check("the quest log opens the map with its quests under the D-pad and A", map.shown and window.active and window.listed
        and window.picked ~= nil and L.dock.hand.shown and not window.reading)
    window.toggleLog()
    check("and closes it again", not map.shown)
    map.scripts.OnHide(map)
    window.openLog(102)
    tick()
    check("a quest opened from the Duty List shows its details, ready to scroll", map.shown and window.picked == 102 and window.listed
        and window.reading and quest.ui.frame.shown and quest.spec.id == 102)
    hit("PAD2")
    check("B goes back to the list, still on that quest", not window.reading and map.shown and window.listed)
    hit("PAD2")
    map.scripts.OnHide(map)
    check("and B again closes the map", not map.shown)
    window.toggle()
    tick()
    window.release()
    window.toggleLog()
    tick()
    check("with the map open but let go, the quest log takes it back up", map.shown and window.active and window.listed)
    XIVForeverDB.mapLog = false
    window.relayout()
    window.openLog()
    check("and it brings the Journal back when that was hidden", ns.setting("mapLog") and L.dock.shown)
    window.pick(101)

    local db = ns.QuestMarks.db
    ns.QuestMarks.db = nil
    L.draw()
    check("without QuestieDB the game's own details still show", quest.ui.frame.shown and lines():find("Tough Wolf Meat: 4/8 / Talked", 1, true) ~= nil
        and lines():find("Grelin needs meat.", 1, true) ~= nil and not lines():find("Reputation", 1, true))
    ns.QuestMarks.db = db

    local point = points[101]
    points[101] = {}
    local goalMap, goalX, goalY = facts.goal(101)
    check("a quest the game has no spot for leads to its nearest spawns", goalMap == 1426 and near(goalX, 0.52) and near(goalY, 0.51))
    points[101] = point
    point = points[102]
    points[102] = {}
    goalMap, goalX, goalY = facts.goal(102)
    check("or, once done, to who takes it", goalMap == 1426 and near(goalX, 0.4) and near(goalY, 0.7))
    points[102] = point

    ;(function()
    local hear, goals, cleared, answer = nil, {}, nil, { state = "route", seconds = 118 }
    local focus, given = nil, nil
    C_SuperTrack.GetSuperTrackedQuestID = function() return focus end
    C_SuperTrack.SetSuperTrackedQuestID = function(id)
        focus = id ~= 0 and id or nil
        fire("SUPER_TRACKING_CHANGED")
    end
    local function yard(mx, my) return { x = zone.north - my * zone.height, y = zone.west - mx * zone.width } end
    local legs = { { map = 0, kind = "walk", points = { yard(0.2, 0.2), yard(0.3, 0.3), yard(0.4, 0.3) } },
        { map = 0, kind = "ride", points = { yard(0.4, 0.3), yard(0.6, 0.6) } }, { map = 1, kind = "walk", points = { yard(0.4, 0.3), yard(0.6, 0.6) } } }
    local planned = true
    PathlabAPI = { version = 2 }
    check("an older PathLab is left alone", not route.available())
    PathlabAPI = { version = 3, Subscribe = function(fn) hear = fn return function() end end,
        SetGoal = function(ui, x, y, title, options) goals[#goals + 1] = { ui, x, y, title, options.owner } given = answer return true, 40 + #goals end,
        ClearGoal = function(id) cleared, given = id, nil hear("cleared", id) end, GetGoal = function() return given end,
        HasRoute = function() return planned, 642.4 end, GetRoute = function() return planned and legs or nil end }
    ;(function()
        local function piece(source, anchor)
            local frame = newObject()
            frame.parent = UIParent
            function frame:GetSourceLocation() return source end
            function frame:GetPoint() return "TOPRIGHT", anchor end
            function frame:SetParent(parent) self.parent = parent end
            function frame:IsForbidden() return false end
            function frame:GetFrameStrata() return "MEDIUM" end
            return frame
        end
        local strip = piece("Interface/AddOns/Pathlab/Services.lua:1", Minimap)
        local setup = piece("Interface/AddOns/Pathlab/Setup.lua:1", UIParent)
        local other = piece("Interface/AddOns/Another/Core.lua:1", Minimap)
        local notes = piece("Interface/AddOns/Pathlab/Status.lua:1", Minimap)
        local screen = { strip, setup, other }
        function UIParent:GetChildren() return unpack(screen) end
        fire("PLAYER_ENTERING_WORLD")
        fire("PLAYER_ENTERING_WORLD")
        check("with PathLab, the button shows the way", hear ~= nil and route.label(101, route.BUTTONS) == "Show the Way")
        check("PathLab's own buttons by the minimap are put away, nothing else", strip.parent == route.shed and not route.shed.shown
            and setup.parent == UIParent and other.parent == UIParent)
        screen = { setup, other, notes }
        hear("route", 0)
        check("its notes too, once it has a route", notes.parent == route.shed)
        XIVForeverDB.mapRouteButtons = true
        route.placeButtons()
        check("until you ask for them", strip.parent == UIParent and notes.parent == UIParent and strip.strata == "MEDIUM")
        XIVForeverDB.mapRouteButtons = nil
        route.placeButtons()
    end)()
    route.toggle(101)
    check("by focusing the quest, which PathLab follows by itself", focus == 101 and #goals == 0 and route.leading(101) and waypoint == nil
        and route.status(101) == "Finding the way")
    timers[route.SETTLE]()
    check("or, when it knows no place for it, by handing it ours, under our name", #goals == 1 and goals[1][1] == 1426 and goals[1][2] == 0.5
        and goals[1][4] == "Dwarven Outfitters" and goals[1][5] == "XIVForever" and waypoint == nil)
    local stood, start = { position[1], position[2] }, yard(0.2, 0.2)
    position[1], position[2] = start.x, start.y
    hear("route", 41)
    check("the details say how far it is", route.leading(101) and route.status(101) == "642 yd, about 2 min" and lines():find("642 yd, about 2 min", 1, true) ~= nil)
    check("and its route is drawn on the map, only for the land you see", ns.MapRoute.count == 3 and ns.MapRoute.lines[1].core.shown
        and ns.MapRoute.lines[3].core.alpha < ns.MapRoute.lines[1].core.alpha)
    local function followed()
        local mapRoute = ns.MapRoute
        local trail, reach = mapRoute.trail, mapRoute.TRAIL.reach
        mapRoute.follow(zone, 0, 0, 1)
        local run = trail.runs[1]
        local ax, ay, length = run.x, run.y, math.sqrt((run.toX - run.x) ^ 2 + (run.toY - run.y) ^ 2)
        mapRoute.follow(zone, ax, ay, 0.01)
        check("the minimap has the way too", trail.count == 3 and trail.shown == 3 and trail.lines[1].core.shown and trail.lines[3].edge.shown
            and trail.lines[3].core.alpha < trail.lines[1].core.alpha)
        local from, to
        for _, stroke in pairs(trail.lines[1]) do
            function stroke:SetStartPoint(_, _, x, y) from = { x, y } end
            function stroke:SetEndPoint(_, _, x, y) to = { x, y } end
        end
        mapRoute.follow(zone, ax, ay, 2 * reach / length)
        check("cut off at the ring", trail.shown == 1 and near(from[1], 0) and near(from[2], 0) and near(math.sqrt(to[1] ^ 2 + to[2] ^ 2), reach)
            and not trail.lines[2].core.shown)
        mapRoute.follow(zone, -1e6, -1e6, 1)
        check("away from the way, a line leads back to it", trail.shown == 1 and near(from[1], 0) and near(from[2], 0))
        mapRoute.follow(zone, ax, ay, 0.01)
    end
    followed()
    answer.seconds = 20
    check("a short way says so", route.status(101) == "642 yd, under a minute")
    planned = false
    answer.state = "planning"
    check("while it plans, it says that", route.status(101) == "Finding the way")
    answer.state = "noway"
    check("and when there's none", route.status(101) == "No way there on foot")
    hear("route", 41)
    check("losing the route takes its line away", ns.MapRoute.count == 0 and not ns.MapRoute.lines[1].core.shown)
    ns.MapRoute.follow(zone, 0, 0, 1)
    check("from the minimap as well", ns.MapRoute.trail.count == 0 and not ns.MapRoute.trail.lines[1].core.shown)
    answer.state, planned = "route", true
    hear("route", 41)
    XIVForeverDB.mapRoute = false
    ns.MapRoute.load()
    check("the line can be turned off", ns.MapRoute.count == 0)
    XIVForeverDB.mapRoute = nil
    ;(function()
        local mapRoute, trail = ns.MapRoute, ns.MapRoute.trail
        local function at(mx, my)
            local spot = yard(mx, my)
            route.advance(0, spot.x, spot.y)
            local px, py = ns.PaperMap.uv(zone, spot.x, spot.y)
            mapRoute.follow(zone, px * ns.PaperMap.ZONE_PX, py * ns.PaperMap.ZONE_PX, 0.01)
        end
        hear("route", 41)
        route.REACH = 1e6
        at(0.2, 0.2)
        check("at the start the whole way is ahead", trail.shown == 3 and route.at == 1)
        at(0.35, 0.31)
        check("the walked part goes as you walk", trail.shown == 2 and route.at == 2)
        at(0.25, 0.25)
        check("and comes back when you walk back", trail.shown == 3 and route.at == 1)
        route.REACH = 1
        at(0.5, 0.45)
        check("a part far ahead isn't taken for where you are", route.at == 2)
        route.REACH = 40
        local start, spot = nil, yard(0.35, 0.31)
        for _, stroke in pairs(mapRoute.lines[2]) do
            function stroke:SetStartPoint(_, _, x, y) start = { x, y } end
        end
        mapRoute.load()
        route.REACH = 1e6
        position[1], position[2] = spot.x, spot.y
        mapRoute.trim()
        local u, v = ns.PaperMap.uv(zone, spot.x, spot.y)
        check("the map's line starts at you as well", not mapRoute.lines[1].core.shown and mapRoute.lines[2].core.shown
            and near(start[1], u * ns.PaperMap.ZONE_PX * mapRoute.zoom) and near(start[2], -v * ns.PaperMap.ZONE_PX * mapRoute.zoom))
        position[1], position[2] = stood[1], stood[2]
        route.REACH = 40
    end)()
    given = answer
    C_SuperTrack.SetSuperTrackedQuestID(102)
    check("focusing another quest lets go of ours", cleared == 41 and not route.leading(101) and route.status(101) == nil and route.leading(102))
    given = answer
    timers[route.SETTLE]()
    check("and leaves it to PathLab when it found the way", #goals == 1 and route.goal == nil and route.leading(102)
        and route.label(102, route.BUTTONS) == "Stop Route")
    route.to(1426, 0.3, 0.3, "Inn", nil)
    check("a place takes over from the quest", #goals == 2 and not route.leading(102))
    hear("replaced", 42)
    check("a goal someone else replaces isn't sent again", route.goal == nil and #goals == 2)
    route.to(1426, 0.3, 0.3, "Inn", nil)
    C_SuperTrack.SetSuperTrackedQuestID(0)
    check("letting go of a quest doesn't touch the place", route.goal == 43)
    route.toggle(102)
    check("showing the way to a quest does", cleared == 43 and focus == 102)
    given = answer
    route.toggle(102)
    check("the button stops it", focus == nil and not route.leading(102) and route.status(102) == nil)
    given = nil
    ;(function()
        local complete, objectives, spot = C_QuestLog.IsComplete, C_QuestLog.GetQuestObjectives, points[101]
        local done, parts = false, { { text = "Wolves", type = "monster", finished = false }, { text = "Boars", type = "monster", finished = false } }
        C_QuestLog.IsComplete = function(id) return id == 101 and done or id == 102 end
        C_QuestLog.GetQuestObjectives = function() return parts end
        CreateVector2D = function(x, y) return { x = x, y = y } end
        C_Map.GetWorldPosFromMapPos = function(_, place) return 0, yard(place.x, place.y) end
        local function follows(mx, my, source)
            local place = yard(mx, my)
            given = { id = 7, source = source, map = 0, x = place.x, y = place.y, state = "route", seconds = 20 }
        end
        local function lands(at, mx, my)
            return #goals == at and goals[at][1] == 1426 and near(goals[at][2], mx) and near(goals[at][3], my)
        end
        local TRACKED = "the quest that the client tracks"
        local sent = #goals
        points[101] = { 1426, 0.5, 0.4 }
        C_SuperTrack.SetSuperTrackedQuestID(101)
        follows(0.2, 0.2, TRACKED)
        timers[route.SETTLE]()
        check("PathLab picks the spot for a quest you are still on", #goals == sent)

        parts[1].finished, points[101] = true, { 1426, 0.6, 0.6 }
        fire("QUEST_LOG_UPDATE")
        check("finishing one objective moves the way to the next", lands(sent + 1, 0.6, 0.6) and route.quest == 101)
        follows(0.6, 0.6, nil)
        fire("QUEST_LOG_UPDATE")
        check("nothing new, nothing sent", route.waiting == nil)

        local former = route.goal
        parts[2].finished, done, points[101] = true, true, { 1426, 0.3, 0.7 }
        fire("QUEST_LOG_UPDATE")
        check("finishing the quest moves it to who takes it, without a gap", lands(sent + 2, 0.3, 0.7) and cleared ~= former)
        local mine = route.goal
        local there, heading, me = yard(0.3, 0.7), yard(0.2, 0.2), { position[1], position[2] }
        position[1], position[2] = heading.x, heading.y
        given = { id = mine, map = 0, x = there.x, y = there.y, state = "planning", seconds = 20 }
        planned = false
        hear("route", mine)
        local look = route.looker.scripts.OnUpdate
        look(route.looker, 0.1)
        check("a new place shows no line for a moment, in case the way comes at once", route.looker.shown and route.count == 0)
        look(route.looker, 0.1)
        local rough = route.steps[1]
        check("then a straight line from you to the place, while PathLab plans", route.count == 1 and rough.rough and rough.x == heading.x
            and rough.toX == there.x and rough.toY == there.y)
        check("and it is paler than the way", near(ns.MapRoute.lines[1].core.alpha, ns.MapRoute.CORE.alpha * ns.MapRoute.ROUGH))
        hear("route", mine)
        look(route.looker, 0.1)
        check("PathLab's news while it plans leaves it alone", route.count == 1 and route.looker.shown)
        planned, given.state = true, "route"
        look(route.looker, 0.1)
        check("the way takes its place as soon as it is there, before PathLab tells", not route.looker.shown and route.count > 1
            and not route.steps[1].rough and near(ns.MapRoute.lines[1].core.alpha, ns.MapRoute.CORE.alpha))
        planned, given.id, given.map, given.state = false, 90, 1, "planning"
        hear("replaced", 1)
        look(route.looker, 0.2)
        check("no straight line to another continent", route.looker.shown and route.count == 0)
        planned, given.id, given.map, given.state = true, mine, 0, "route"
        hear("route", mine)
        position[1], position[2] = me[1], me[2]
        given.state = "arrived"
        check("arriving doesn't say that it looks for the way", route.leading(101) and route.status(101) == nil)
        given = nil
        hear("arrived", mine)
        fire("QUEST_LOG_UPDATE")
        check("the way is over once you arrive, and doesn't come back", route.goal == nil and not route.leading(101) and #goals == sent + 2)

        C_SuperTrack.SetSuperTrackedQuestID(0)
        follows(0.2, 0.2, TRACKED)
        C_SuperTrack.SetSuperTrackedQuestID(101)
        timers[route.SETTLE]()
        check("focusing a finished quest leads to who takes it, when PathLab has the old spot", lands(sent + 3, 0.3, 0.7))

        C_SuperTrack.SetSuperTrackedQuestID(0)
        follows(0.301, 0.7, TRACKED)
        C_SuperTrack.SetSuperTrackedQuestID(101)
        timers[route.SETTLE]()
        check("and leaves it when PathLab is right", #goals == sent + 3 and route.goal == nil)

        follows(0.8, 0.8, "a waypoint")
        parts[1].finished = false
        fire("QUEST_LOG_UPDATE")
        check("a place you chose in PathLab stays", #goals == sent + 3)
        route.to(1426, 0.9, 0.9, "Inn", nil)
        follows(0.9, 0.9, nil)
        parts[1].finished = true
        fire("QUEST_LOG_UPDATE")
        check("and a place you chose on our map too", #goals == sent + 4 and route.quest == nil and route.goal ~= nil)
        hear("arrived", route.goal)
        check("until you get there", route.goal == nil)

        C_SuperTrack.SetSuperTrackedQuestID(0)
        given = nil
        C_QuestLog.IsComplete, C_QuestLog.GetQuestObjectives, points[101] = complete, objectives, spot
        C_Map.GetWorldPosFromMapPos, CreateVector2D = nil, nil
    end)()
    C_SuperTrack.GetSuperTrackedQuestID, C_SuperTrack.SetSuperTrackedQuestID = function() return nil end, nil
    end)()
    PathlabAPI = nil
    map:Hide()
    gamepad = false
end

;(function()
    local position1, layer = position[1], window.dungeonSheet
    XIVForeverMaps[-36] = { map = 36, dungeon = 1581, top = 391, left = -144, span = 1024, floor = 0, grid = "0000011001100000" }
    XIVForeverMapLabels = XIVForeverMapLabels or {}
    XIVForeverMapWorld = { ui = 947, tiles = 4, rows = 3, tall = 1443, parts = {
        [0] = { ui = 1415, top = 8718.2, left = 27358.6, span = 38092.8, north = 7466.6, west = 16000, height = 23466.6, width = 35199.9, x = 1556, y = 740 },
    }, zones = { 1426, 1545, 752 } }
    XIVForeverMapLabels[-36] = { exits = {}, places = { 1582, 1291, 943, "Goblin Foundry", 865, 1235 } }
    window.regions, window.zoneNamed = nil, nil
    if map.shown then
        map:Hide()
    end
    XIVForeverDB.mapOpen, XIVForeverDB.mapFly = nil, false
    position[1], ns.instance = nil, 36
    local subzone = GetSubZoneText
    GetSubZoneText = function() return "Area 1581" end
    fire("PLAYER_ENTERING_WORLD")
    window.open()
    for _ = 1, 30 do frame(0.016) end
    check("in a dungeon with a drawing, the map opens on it", window.ui == -36 and window.world == nil and layer.frame.shown
        and not window.ground.frame.shown and not window.worldPage.frame.shown)
    check("on a bordered sheet of its own, with its drawing under the paper", layer.paper.texture == "Interface\\AddOns\\XIVForever_Maps\\Dungeons\\paper"
        and layer.front[6].texture == "Interface\\AddOns\\XIVForever_Maps\\Dungeons\\36_0_5" and layer.front[5].texture == "Interface\\AddOns\\XIVForever_Maps\\Dungeons\\blank"
        and near(layer.front[6].points.TOPLEFT.x, 512 * window.zoom) and near(layer.front[6].points.TOPLEFT.y, -512 * window.zoom)
        and near(layer.front[6].width, 512 * window.zoom) and layer.front[6].alpha == 1 and not layer.back[6].shown)
    check("a dungeon of one floor has no floor list", not window.openers[3].shown)
    ;(function()
        local tone, G = ns.Minimap.sheen.tone, ns.Minimap.GAME
        XIVForeverMaps[-36].tone = 11
        XIVForeverDB.minimapPaper, XIVForeverDB.minimapGame = nil, nil
        frame(0.016)
        check("the ring takes the dungeon's own tone", tone.texture == ns.DungeonMap.TONES and near(tone.coords[1], 3 / 8) and near(tone.coords[2], 4 / 8)
            and near(tone.coords[3], 1 / 8) and near(tone.coords[4], 2 / 8))
        local set, count = tone.SetTexture, 0
        tone.SetTexture = function(...) count = count + 1 set(...) end
        frame(0.016)
        check("set once", count == 0)
        ns.instance = 999
        fire("PLAYER_ENTERING_WORLD")
        frame(0.016)
        check("and the plain one where nothing is drawn", tone.texture == G.tone and tone.coords[1] == 0 and tone.coords[2] == 1)
        tone.SetTexture, ns.instance = nil, 36
        fire("PLAYER_ENTERING_WORLD")
    end)()
    check("the whole of it in view", near(window.zoom, 1016 / 1850) and window.cx == 1024 and window.cy == 1024)
    check("named in the title and the corner", window.page.text.text == "Area 1581" and window.lines[1].text == "Dungeons"
        and window.lines[2].text == "Area 1581" and window.lines[3].text == "> --" and not window.page.border.shown and not window.page.shroud.shown)
    check("with the names of its rooms", window.labelCount == 2 and window.labels[1].text.text == "Area 1582"
        and window.labels[2].text.text == "Goblin Foundry" and window.labels[2].text.shown)
    check("but no quests, icons, coordinates or you, for the game keeps your place to itself", window.pinCount == 0 and ns.MapMarks.count == 0
        and not window.cursorText.frame.shown and not window.playerText.frame.shown and not window.flagMark.shown)

    GetSubZoneText = subzone
    local marked = waypoint
    window.padButtons.PADLSTICK.scripts.OnClick()
    check("and no waypoints", waypoint == marked)
    window.zoomBy(1e-6, 0, 0)
    check("zooming out stops where the sheet fills the window", near(window.zoom * 2048, 1016))
    window.zoomBy(2, 500, 300)
    window.zoomBy(0.5, -500, -300)
    window.drag = nil
    check("so you never see past its edge", near(window.cx, 1024) and window.cy >= 358 / window.zoom - 0.01 and window.cy <= 2048 - 358 / window.zoom + 0.01)

    XIVForeverMaps[-2921] = { map = 36, dungeon = 1583, top = 391, left = -144, span = 1024, floor = 0, grid = "0000011001100000", same = true }
    window.regions = nil
    window.regionMenu(newObject())
    local listed = nil
    for _, item in ipairs(menus[#menus]) do
        if item.label == "Dungeons" then listed = item end
    end
    check("the region list has the dungeons", listed ~= nil and listed.current and listed.submenu()[1].label == "Area 1581" and listed.submenu()[1].current)
    check("but not one that borrows another's drawing", #listed.submenu() == 1)
    XIVForeverMaps[-2921], window.regions = nil, nil
    window.zoneMenu(newObject())
    check("and the zone list has the one you're in", #menus[#menus] == 1 and menus[#menus][1].label == "Area 1581")

    window.overview()
    frame(0.016)
    check("up one level is the world map", window.world ~= nil and not layer.frame.shown and window.worldPage.frame.shown)
    window.home()
    for _ = 1, 30 do frame(0.016) end
    check("and Center on You comes back", window.ui == -36 and layer.frame.shown and near(window.zoom, 1016 / 1850))
    XIVForeverDB.mapFly = false
    window.show(1426)
    for _ = 1, 30 do frame(0.016) end
    check("other zones open as ever", window.ui == 1426 and not layer.frame.shown and window.ground.frame.shown and window.page.border.shown)
    window.show(-36)
    for _ = 1, 30 do frame(0.016) end
    check("and so does the dungeon from them", window.ui == -36 and layer.frame.shown)

    ns.instance = 0
    fire("PLAYER_ENTERING_WORLD")
    frame(0.016)
    check("between the two, before the game knows where you are, the page stays", window.ui == -36 and window.here == nil)
    position[1] = position1
    for _ = 1, 30 do frame(0.016) end
    check("leaving the dungeon, an open map follows you out", window.ui == 1426 and window.here == 1426 and not layer.frame.shown)
    position[1], ns.instance = nil, 36
    frame(0.016)
    fire("PLAYER_ENTERING_WORLD")
    for _ = 1, 30 do frame(0.016) end
    check("and in again", window.ui == -36 and layer.frame.shown)
    position[1], ns.instance = position1, 0
    fire("PLAYER_ENTERING_WORLD")
    map:Hide()
    window.open()
    check("and outside it opens on your zone again", window.ui == 1426)
    window.show(-36)
    for _ = 1, 30 do frame(0.016) end
    check("a dungeon can be looked at from anywhere", window.ui == -36 and layer.frame.shown and not window.playerText.frame.shown)
    map:Hide()
    XIVForeverMaps[-36], XIVForeverMapLabels[-36] = nil, nil
    ns.instance, position[1] = 36, nil
    fire("PLAYER_ENTERING_WORLD")
    window.regions = nil
    window.open()
    check("without a drawing, a dungeon still gets the world map", window.world ~= nil)
    map:Hide()
    XIVForeverMapWorld = nil
    ns.instance, position[1] = 0, position1
    fire("PLAYER_ENTERING_WORLD")
end)()

;(function()
    local position1, layer, S = position[1], window.dungeonSheet, ns.DungeonMap
    local spotWas, subWas, room = GetMinimapZoneText, GetSubZoneText, ""
    local function sheet(floor, top, extra)
        local zone = { map = 90, dungeon = 1721, top = top, left = 300, span = 1024, floor = floor, grid = "0000011001100000" }
        for key, value in pairs(extra) do zone[key] = value end
        return zone
    end
    DUNGEON_FLOOR_GNOMEREGAN1 = "The Hall of Gears"
    XIVForeverMaps[-90] = sheet(0, 400, { text = "DUNGEON_FLOOR_GNOMEREGAN1", floors = { -90, -10090, -20090 } })
    XIVForeverMaps[-10090] = sheet(1, 400, { named = 1133, floors = XIVForeverMaps[-90].floors })
    XIVForeverMaps[-20090] = sheet(2, 900, { named = "The Dormitory", floors = XIVForeverMaps[-90].floors })
    XIVForeverMapLabels[-90] = { exits = {}, places = { "Clean Zone", 900, 900, "Shared", 1200, 1000 }, links = { -10090, 1000, 1000, 0, -20090, 700, 800, 1 } }
    XIVForeverMapLabels[-10090] = { exits = {}, places = { "Launch Bay", 900, 900, "Shared", 1200, 1000 }, links = { -90, 1000, 1000, 1 } }
    XIVForeverMapLabels[-20090] = { exits = {}, places = {}, links = {} }
    GetMinimapZoneText, GetSubZoneText = function() return room end, function() return "" end
    window.regions, window.zoneNamed = nil, nil
    if map.shown then map:Hide() end
    position[1], ns.instance = nil, 90
    fire("PLAYER_ENTERING_WORLD")
    window.open()
    for _ = 1, 30 do frame(0.016) end
    check("a dungeon of several floors opens on the first", window.ui == -90 and window.lines[2].text == "Area 1721"
        and window.lines[3].text == "> The Hall of Gears" and window.openers[3].shown)
    check("with a stair to each floor beside it, up or down", layer.stairs[1].shown and layer.stairs[2].shown
        and layer.stairs[1].coords[1] == ns.PaperMap.PARTS.stairsDown[1] / 1024 and layer.stairs[2].coords[1] == ns.PaperMap.PARTS.stairsUp[1] / 1024
        and near(layer.stairs[1].points.CENTER.x, 1000 * window.zoom))
    check("named after where it leads", window.labels[1].ui == -10090 and window.labels[1].text.text == "Area 1133"
        and window.labels[2].text.text == "The Dormitory" and window.labels[1].exit)

    window.zoomBy(2, 100, 50)
    local cx, cy, zoom = window.cx, window.cy, window.zoom
    window.show(-10090)
    check("taking it turns to that floor where you were looking", window.ui == -10090 and near(window.cx, cx) and near(window.cy, cy) and near(window.zoom, zoom))
    check("the old floor stays under the new one as it comes in", layer.front[6].texture == "Interface\\AddOns\\XIVForever_Maps\\Dungeons\\90_1_5"
        and layer.front[6].alpha < 1 and layer.back[6].shown and layer.back[6].texture == "Interface\\AddOns\\XIVForever_Maps\\Dungeons\\90_0_5")
    for _ = 1, 30 do frame(0.016) end
    check("then goes", layer.front[6].alpha == 1 and not layer.back[6].shown and layer.stairs[1].shown and not layer.stairs[2].shown)
    check("where the game names no room, the floor you turn to is yours", S.inside == -10090 and window.here == -10090)

    room = "Clean Zone"
    fire("ZONE_CHANGED_INDOORS")
    for _ = 1, 30 do frame(0.016) end
    check("the map turns to the floor of the room you walk into", window.ui == -90 and window.here == -90 and window.lines[4].text == "> Clean Zone")
    room = "Shared"
    fire("ZONE_CHANGED_INDOORS")
    frame(0.016)
    check("a room on two floors keeps the one you're on", S.inside == -90)
    window.show(-20090)
    for _ = 1, 30 do frame(0.016) end
    check("looking at another floor leaves yours alone", window.ui == -20090 and S.inside == -90 and window.lines[4].text == "> --")
    check("a wing drawn elsewhere opens whole", window.cx == 1024 and near(window.zoom, 1016 / 1850))
    room = "Launch Bay"
    fire("ZONE_CHANGED")
    for _ = 1, 30 do frame(0.016) end
    check("and isn't turned away from", window.ui == -20090 and window.here == -10090)
    window.home()
    for _ = 1, 30 do frame(0.016) end
    check("until you ask for yours", window.ui == -10090)

    window.floorMenu(newObject())
    local items = menus[#menus]
    check("the floor list has them in order, and the other dungeons", #items == 4 and items[1].label == "The Hall of Gears" and items[2].current
        and not items[1].current and items[4].label == "Dungeons" and #items[4].submenu() == 1 and items[4].submenu()[1].current)
    items[3].run()
    check("and turns to the one you pick", window.ui == -20090)
    window.padButtons.PAD4.scripts.OnClick()
    check("the pad's zone button lists floors", menus[#menus][1].label == "The Hall of Gears")
    window.regionMenu(newObject())
    for _, item in ipairs(menus[#menus]) do
        if item.label == "Dungeons" then items = item.submenu() end
    end
    check("the dungeon is listed once", #items == 1 and items[1].label == "Area 1721")

    window.show(1426)
    for _ = 1, 30 do frame(0.016) end
    check("zones have no floor list", not window.openers[3].shown and not layer.frame.shown)
    map:Hide()
    for _, ui in ipairs({ -90, -10090, -20090 }) do
        XIVForeverMaps[ui], XIVForeverMapLabels[ui] = nil, nil
    end
    GetMinimapZoneText, GetSubZoneText = spotWas, subWas
    ns.instance, position[1], window.regions = 0, position1, nil
    fire("PLAYER_ENTERING_WORLD")
end)()

;(function()
    local party, window, map = ns.MapParty, ns.MapWindow, _G.XIVForeverMapWindow
    local px, py = position[1], position[2]
    local yard = 1 / 1.15
    local lines, tipOwner, tint, tipWas = {}, nil, nil, GameTooltip
    GameTooltip = { SetOwner = function(_, owner) tipOwner, lines = owner, {} end, AddLine = function(_, text, r, g, b) lines[#lines + 1], tint = text, { r, g, b } end,
        Show = function() end, Hide = function() tipOwner = nil end, IsOwned = function(_, owner) return tipOwner == owner end }

    minimap.refresh()
    frame(0.3)
    minimap.yards = 1.15
    frame(0.016)
    check("alone, no one is marked", party.count == 0 and #party.mates == 0)

    group.spots = { party1 = { px + 20, py - 30, 0, 0 }, party2 = { px - 900, py, 0, 0 }, party3 = { px, py, 0, 1 }, party4 = {} }
    fire("GROUP_ROSTER_UPDATE")
    frame(0.016)
    local beside, afar, abroad, unknown = unpack(party.mates)
    local function at(mark) return mark.icon.points.CENTER.x, mark.icon.points.CENTER.y end
    local x, y = at(beside.mark)
    check("a party member near you is marked on the minimap where they stand", party.count == 4 and beside.mark.icon.shown
        and not beside.mark.arrow.shown and near(x, 30 * yard) and near(y, 20 * yard))
    x, y = at(afar.mark)
    check("one farther away waits at the rim, a blue chevron pointing their way", afar.mark.icon.shown and afar.mark.arrow.shown
        and near(x, 0) and near(y, -80) and near(afar.mark.arrow.points.CENTER.y, -98) and near(math.abs(afar.mark.arrow.rotation), math.pi))
    group.spots.party2 = { px - 100, py, 0, 0 }
    frame(0.016)
    x, y = at(afar.mark)
    check("not until the game's own dot ends, so the two never part", afar.mark.icon.shown and not afar.mark.arrow.shown
        and near(y, -100 * yard) and minimap.dots > 100 * yard)
    ns.store("minimapPartyDots", true)
    party.gather()
    frame(0.016)
    check("or the game's dots stand alone", not beside.mark.icon.shown and not afar.mark.icon.shown and not beside.mark.arrow.shown)
    group.spots.party2 = { px - 900, py, 0, 0 }
    frame(0.016)
    check("a chevron still points at whoever is past them", afar.mark.arrow.shown and not afar.mark.icon.shown)
    ns.store("minimapPartyDots", false)
    party.gather()
    frame(0.016)
    check("on another continent they're nowhere", not abroad.mark.icon.shown and not abroad.mark.arrow.shown)
    check("nor where the game keeps their place to itself", not unknown.mark.icon.shown and not unknown.mark.arrow.shown)

    window.show(1426)
    map:Show()
    for _ = 1, 30 do frame(0.016) end
    local function mapSpot(spot)
        local mu, mv = ns.PaperMap.uv(XIVForeverMaps[1426], spot[1], spot[2])
        return window.WIDTH / 2 + (mu * 2048 - window.cx) * window.zoom, -(window.HEIGHT / 2 + (mv * 2048 - window.cy) * window.zoom)
    end
    local function pinned(mate, spot)
        local sx, sy = mapSpot(spot)
        return mate.pin.shown and near(mate.pin.points.CENTER.x, sx) and near(mate.pin.points.CENTER.y, sy)
    end
    check("the map marks them near and far", pinned(beside, group.spots.party1) and pinned(afar, group.spots.party2))
    check("but not on another continent, or where their place is unknown", not abroad.pin.shown and not unknown.pin.shown)
    group.spots.party1[1] = px + 60
    frame(0.016)
    check("and follows them as they walk", pinned(beside, group.spots.party1))
    beside.pin.scripts.OnEnter(beside.pin)
    check("pointing at one names them", tipOwner == beside.pin and #lines == 1 and lines[1] == "Name of party1")
    beside.pin.scripts.OnLeave(beside.pin)
    check("and leaving them doesn't", tipOwner == nil)

    group.spots.party2 = { px + 60, py - 30, 0, 0 }
    frame(0.016)
    afar.pin.scripts.OnEnter(afar.pin)
    check("two in one spot are both named", #lines == 2)
    afar.pin.scripts.OnLeave(afar.pin)

    local function crosshair(spot)
        local mu, mv = ns.PaperMap.uv(XIVForeverMaps[1426], spot[1], spot[2])
        window.cx, window.cy = mu * 2048, mv * 2048
        party.place()
    end
    window.active, window.aimed, window.flight = true, nil, nil
    crosshair(group.spots.party1)
    check("the controller's crosshair names the one under it", tipOwner == beside.pin)
    window.aimed = { id = 101 }
    crosshair(group.spots.party1)
    check("but not over a quest it's on", tipOwner == nil)
    window.aimed = nil
    crosshair(position)
    check("nor on you", tipOwner == nil and party.aimed == nil)
    crosshair(group.spots.party1)
    group.spots.party1, group.spots.party2 = nil, nil
    group.spots.party3 = { px + 60, py - 30, 0, 0 }
    fire("GROUP_ROSTER_UPDATE")
    check("someone leaving takes the name along", tipOwner == nil and party.aimed == nil and party.count == 2 and not abroad.pin.shown
        and not unknown.mark.icon.shown)
    window.active = false

    group.offline = "party3"
    fire("UNIT_CONNECTION", "party3", false)
    frame(0.016)
    check("someone offline isn't marked where they left", party.count == 1 and party.mates[1].unit == "party4")
    group.offline = nil
    fire("UNIT_CONNECTION", "party3", true)
    check("until they're back", party.count == 2)

    group.raid, group.me = true, "raid2"
    group.spots = { raid1 = { px + 20, py, 0, 0 }, raid2 = { px, py, 0, 0 }, raid3 = { px, py + 20, 0, 0 }, raid4 = { px, py + 900, 0, 0 } }
    group.sub = { raid1 = true, raid2 = true }
    fire("GROUP_ROSTER_UPDATE")
    frame(0.016)
    local function wears(texture, part) return near(texture.coords[3], ns.PaperMap.PARTS[part][3] / ns.PaperMap.ART_H) end
    check("in a raid, you aren't one of the marks", party.count == 3)
    check("your own group keeps the diamond, the others get the alliance's dot", wears(party.mates[1].mark.icon, "mate")
        and wears(party.mates[1].pin.icon, "mate") and wears(party.mates[2].mark.icon, "ally") and wears(party.mates[2].pin.icon, "ally"))
    check("and only your own group waits at the rim", party.mates[2].mark.icon.shown and not party.mates[3].mark.icon.shown
        and not party.mates[3].mark.arrow.shown and party.mates[3].pin.shown)

    check("in XIV's own colors", near(party.mates[1].mark.icon.vertex[1], 1) and near(party.mates[1].mark.icon.vertex[2], 1))
    group.class = { raid1 = "MAGE", raid3 = "MAGE" }
    ns.store("mapPartyClass", true)
    party.gather()
    frame(0.016)
    local function tinted(texture, part) return wears(texture, part) and near(texture.vertex[1], 0.25) and near(texture.vertex[3], 0.92) end
    check("class colors tint the marks, the chevron and the other group's dot", tinted(party.mates[1].mark.icon, "paleMate")
        and tinted(party.mates[1].pin.icon, "paleMate") and tinted(party.mates[1].mark.arrow, "paleChevron")
        and tinted(party.mates[2].mark.icon, "paleAlly"))
    party.mates[1].pin.scripts.OnEnter(party.mates[1].pin)
    check("and the name", near(tint[1], 0.25) and near(tint[3], 0.92))
    party.mates[1].pin.scripts.OnLeave(party.mates[1].pin)
    check("a class the game doesn't tell keeps XIV's color", wears(party.mates[3].mark.icon, "ally") and near(party.mates[3].mark.icon.vertex[1], 1))
    ns.store("mapPartyClass", false)
    party.gather()
    frame(0.016)
    check("and off brings XIV's colors back", wears(party.mates[1].mark.icon, "mate") and wears(party.mates[1].mark.arrow, "mateChevron")
        and near(party.mates[1].mark.icon.vertex[1], 1))

    local secretWas = ns.isSecret
    ns.isSecret = function(value) return value == px + 20 or secretWas(value) end
    frame(0.016)
    check("a place the game hides isn't used", not party.mates[1].pin.shown and not party.mates[1].mark.icon.shown)
    ns.isSecret = secretWas

    group.raid, group.me, group.spots, group.sub = false, nil, {}, {}
    fire("GROUP_ROSTER_UPDATE")
    frame(0.016)
    check("alone again, all marks go", party.count == 0 and not party.mates[1].pin.shown and not party.mates[2].mark.icon.shown)
    map:Hide()
    GameTooltip = tipWas
end)()

if failed then
    print("SOME FAILED")
    os.exit(1)
end
print("ALL PASSED")
