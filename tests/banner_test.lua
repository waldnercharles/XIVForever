local dir = arg[1]
local now = 100
local timers = {}
local frames = {}
local regions = 0
local pendingFonts = {}
local unmeasured = false
local hinted = nil
local failed = false

local function newObject(kind, name, parent)
    local o = { kind = kind, name = name, parent = parent, scripts = {}, hooks = {}, shown = true, alpha = 1, scale = 1,
        points = {} }
    setmetatable(o, { __index = function(_, k)
        if type(k) == "string" and k:match("^%u") then
            return function() end
        end
        return nil
    end })
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:GetScript(k) return self.scripts[k] end
    function o:HookScript(k, fn) self.hooks[k] = fn end
    function o:Show()
        local was = self.shown
        self.shown = true
        if not was and self.hooks.OnShow then self.hooks.OnShow(self) end
    end
    function o:Hide()
        local was = self.shown
        self.shown = false
        if was and self.hooks.OnHide then self.hooks.OnHide(self) end
    end
    function o:SetShown(v) if v then self:Show() else self:Hide() end end
    function o:IsShown() return self.shown end
    function o:IsVisible() return self.shown and (self.parent == nil or self.parent:IsVisible()) end
    function o:SetAlpha(a) self.alpha = a end
    function o:GetAlpha() return self.alpha end
    function o:SetScale(s) self.scale = s end
    function o:GetEffectiveScale() return self.scale * (self.parent and self.parent:GetEffectiveScale() or 1) end
    function o:GetParent() return self.parent end
    function o:EnableMouse(v) self.mouse = v end
    function o:SetPoint(...) self.points[#self.points + 1] = { ... } end
    function o:ClearAllPoints() self.points = {} end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:SetHeight(h) self.height = h end
    function o:GetWidth() return self.width or 0 end
    function o:GetHeight() return self.height or 0 end
    function o:SetVertexColor(r, g, b) self.vertex = { r, g, b } end
    function o:SetTextColor(r, g, b, a) self.color = { r, g, b, a } end
    function o:CreateTexture() regions = regions + 1 return newObject("Texture", nil, self) end
    function o:CreateFontString() regions = regions + 1 return newObject("FontString", nil, self) end
    function o:SetFont(path, size) self.font, self.size = path, size return not pendingFonts[path] end
    function o:SetText(t) assert(self.kind ~= "FontString" or self.font, "FontString:SetText(): Font not set") self.text = t end
    function o:GetText() return self.text end
    function o:GetStringWidth()
        if unmeasured then return 0 end
        local width = #(self.text or "") * (self.size or 10) * 0.5
        if hinted and self:GetEffectiveScale() < hinted then return width * 0.98 end
        return width
    end
    function o:GetStringHeight() return (self.size or 10) * 0.918 end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:SetTexture(file) self.texture = file end
    function o:RegisterEvent() end
    return o
end

CreateFrame = function(kind, name, parent)
    local o = newObject(kind, name, parent)
    o.shown = true
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject("Frame", "UIParent")
function UIParent:GetHeight() return 1080 end
GetTime = function() return now end
securecallfunction = function(fn, ...) return fn(...) end
C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end }
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
LEVEL = "Level"
CONTESTED_TERRITORY = "Contested Territory"
SANCTUARY_TERRITORY = "Sanctuary"
Enum = { EventToastEventType = { LevelUp = 0 }, UIMapType = { Continent = 2, Zone = 3 } }

local zoneText, subText = "Elwynn Forest", "Northshire Valley"
GetZoneText = function() return zoneText end
GetSubZoneText = function() return subText end
local instance = nil
IsInInstance = function() if instance then return true, instance end return false, "none" end
GetInstanceInfo = function() return "Deadmines", instance or "none", 1, "Normal", 5, 0, false, instance and 36 or 0 end
EJ_GetInstanceForMap = function() if instance then return 63 end return 0 end
local encounters = { 1001, 1002, 1003 }
EJ_GetEncounterInfoByIndex = function(index, journal)
    if journal ~= 63 or not encounters[index] then return nil end
    return "Boss " .. index, "", index, 0, "", 63, encounters[index], 36
end
C_Map = {
    GetBestMapForUnit = function() return 37 end,
    GetMapInfo = function(id)
        if id == 37 then return { mapType = 3, name = "Elwynn Forest", parentMapID = 13 } end
        if id == 13 then return { mapType = 2, name = "Eastern Kingdoms", parentMapID = 947 } end
        return nil
    end,
}
local pvp = "contested"
C_PvP = { GetZonePVPInfo = function() return pvp, false, nil end }
local log = { [100] = { title = "A Threat Within" }, [101] = { title = "Hidden Flag", hidden = true } }
C_QuestLog = {
    GetLogIndexForQuestID = function(id) if log[id] then return id end return nil end,
    GetInfo = function(index) return { isHidden = log[index].hidden == true } end,
    GetTitleForQuestID = function(id) return log[id] and log[id].title or ("Quest " .. id) end,
    IsQuestTask = function() return false end,
}
local rewardTitle = nil
GetTitleText = function() return rewardTitle end
UnitLevel = function() return 12 end

EventToastManagerFrame = newObject("Frame", "EventToastManagerFrame")
EventToastManagerFrame.shown = false
ZoneTextFrame = newObject("Frame", "ZoneTextFrame")
ZoneTextFrame.shown = false
SubZoneTextFrame = newObject("Frame", "SubZoneTextFrame")
SubZoneTextFrame.shown = false

local fonts = {}
local lsm = {
    Fetch = function(_, _, name) return fonts[name] end,
}

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end

GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
load("Media.lua")
load("Appearance.lua")
load("Layout.lua")
GetPhysicalScreenSize = function() return 1638, 921.6 end
ns.Sounds = ns.Sounds or { tick = function() countdownTicks = (countdownTicks or 0) + 1 end }
ns.sharedMedia = function() return lsm end
Enum.StartTimerType = { PlayerCountdown = 3, Pvp = 0 }
local cvars = { floatingCombatTextCombatDamageDirectionalScale_v2 = "1", floatingCombatTextFloatMode_v2 = "1" }
local savedCVars = {}
C_CVar = {
    GetCVar = function(name) return cvars[name] end,
    SetCVar = function(name, value)
        if savedCVars[name] ~= nil then
            savedCVars[name] = tostring(value)
            return
        end
        cvars[name] = tostring(value)
    end,
    SetTempCVar = function(name, value)
        if savedCVars[name] == nil then
            savedCVars[name] = cvars[name]
        end
        cvars[name] = tostring(value)
    end,
    RemoveTempCVar = function(name)
        if savedCVars[name] ~= nil then
            cvars[name] = savedCVars[name]
            savedCVars[name] = nil
        end
    end,
}
local function savedCVar(name) return savedCVars[name] or cvars[name] end
local combat = false
InCombatLockdown = function() return combat end
IsInGroup = function() return false end
DAMAGE_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
CombatTextFont = newObject("Font", "CombatTextFont")
CombatTextFont.font = { "Fonts\\FRIZQT__.TTF", 25, "OUTLINE" }
function CombatTextFont:GetFont() return self.font[1], self.font[2], self.font[3] end
function CombatTextFont:SetFont(path, size, flags) self.font = { path, size, flags } return true end
TimerTracker = newObject("Frame", "TimerTracker")
TimerTracker.timerList = {}
TimerTracker_StartTimerOfType = function(self, timerType)
    local timer = self.timerList[1]
    if not timer then
        timer = newObject("Frame")
        self.timerList[1] = timer
    end
    timer.type, timer.isFree = timerType, false
end
hooksecurefunc = function(name, fn)
    local orig = _G[name]
    _G[name] = function(...) local r = { orig(...) } fn(...) return unpack(r) end
end
load("TitleGlyphs.lua")
load("TitleScripts.lua")
load("Banner.lua")
load("Countdown.lua")
load("FlyText.lua")
load("Damage.lua")

local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end
secretNumber = setmetatable({}, { __secret = true })
issecretvalue = function(v) return type(v) == "table" and getmetatable(v) and getmetatable(v).__secret == true end
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function tick(seconds)
    now = now + seconds
    local keep = {}
    local due = {}
    for _, t in ipairs(timers) do
        if t.at <= now then due[#due + 1] = t else keep[#keep + 1] = t end
    end
    timers = keep
    for _, t in ipairs(due) do t.fn() end
    for _, f in ipairs({ _G.XIVForeverBanner, _G.XIVForeverZoneTitle }) do
        local step = f.scripts.OnUpdate
        if step then step(f, seconds) end
    end
end
local function run(seconds) for _ = 1, math.floor(seconds / 0.05 + 0.5) do tick(0.05) end end

local banner = ns.Banner
local screen = banner.screen
local zone = banner.zone
local function art() return screen.item and screen.item.moment.art end
local function bodies(g)
    local n = 0
    for _, t in ipairs(g.art.bodies) do if t.shown then n = n + 1 end end
    return n
end
local function letters(text)
    local n = 0
    for letter in string.gmatch(text, "[%z\1-\127\194-\244][\128-\191]*") do if letter ~= " " then n = n + 1 end end
    return n
end
local function glyphWidth(text, cap)
    local data = ns.TITLE_GLYPHS
    local x, previous = 0, nil
    for letter in string.gmatch(text, "[%z\1-\127\194-\244][\128-\191]*") do
        if previous then x = x + (data.kern[previous .. letter] or 0) end
        x = x + data.glyphs[letter].advance
        previous = letter
    end
    return x * cap
end
local function drawn(g, text) return g.art.shown and not g.text.shown and bodies(g) == letters(text) end

XIVForeverDB = {}
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")

fire("QUEST_ACCEPTED", 100)
check("a quest waits a moment for others to arrive", screen.state == "hidden")
tick(0.1)
check("then Quest Accepted plays", screen.state == "enter" and art() == "accept" and _G.XIVForeverBanner.shown)
run(0.2)
check("it lands and holds", screen.state == "hold" and screen.frame.alpha == 1 and screen.frame.scale == 1)
run(3.5)
check("it fades and hides", screen.state == "hidden" and not _G.XIVForeverBanner.shown)
check("no quest name by default", not screen.detail.shown)

fire("QUEST_ACCEPTED", 101)
tick(0.2)
check("a hidden quest shows nothing", screen.state == "hidden")

fire("PLAYER_LEVEL_UP", 13)
fire("QUEST_TURNED_IN", 100, 500, 0)
tick(0.1)
check("turned in plays before level up", art() == "complete")
run(3.6)
check("then level up", art() == "levelUp" and screen.state ~= "hidden")
run(3.6)
check("then the queue is empty", screen.state == "hidden" and #banner.queue == 0)

fire("QUEST_TURNED_IN", 555, 0, 0)
tick(0.2)
check("a quest that was never in the log shows nothing", screen.state == "hidden")
rewardTitle = "Quest 556"
fire("QUEST_COMPLETE")
fire("QUEST_TURNED_IN", 556, 0, 0)
tick(0.1)
check("a quest turned in at the reward window shows", art() == "complete" and screen.state ~= "hidden")
run(3.6)

XIVForeverDB.bannerDetail = true
fire("QUEST_ACCEPTED", 100)
tick(0.1)
check("the quest name shows under the banner when asked", screen.detail.shown and drawn(screen.detail, "A Threat Within"))
run(3.6)
XIVForeverDB.bannerDetail = nil

for _ = 1, 6 do fire("QUEST_ACCEPTED", 100) end
check("the queue stops growing at its bound", #banner.queue == banner.QUEUE_MAX)
run(20)

XIVForeverDB.bannerQuestAccept = "game"
fire("QUEST_ACCEPTED", 100)
tick(0.2)
check("Off shows no quest banner", screen.state == "hidden")
XIVForeverDB.bannerQuestAccept = nil

check("the PvP line is off by default", ns.setting("bannerPvP") == false)
XIVForeverDB.bannerPvP = true
fire("ZONE_CHANGED_NEW_AREA")
check("a new zone plays the title", zone.state == "enter" and not zone.area)
check("with the zone's name in FFXIV's drawn letters", drawn(zone.place, "Elwynn Forest"))
check("laid out by their own widths", math.abs(zone.place.width - glyphWidth("Elwynn Forest", zone.place.cap)) < 0.01)
check("and the continent spaced out", zone.region.shown and drawn(zone.region, "Eastern Kingdoms"))
check("in the small letters", zone.region.cap <= banner.SMALL_GLYPHS)
check("and the PvP line", zone.pvp.shown and zone.pvp.text == "Contested Territory")
ZoneTextFrame:Show()
SubZoneTextFrame:Show()
check("the game's zone text is hidden", not ZoneTextFrame.shown and not SubZoneTextFrame.shown)
run(5)
check("the title goes away", zone.state == "hidden")

subText = "Northshire Abbey"
fire("ZONE_CHANGED")
check("a new area plays the small title", zone.state == "enter" and zone.area and drawn(zone.place, "Northshire Abbey"))
check("without the continent", not zone.region.shown)
run(0.2)
fire("ZONE_CHANGED_INDOORS")
check("the same area twice plays once", zone.elapsed > 0.1)
now = now + 1
SubZoneTextFrame:Show()
check("the game's subzone text is hidden", not SubZoneTextFrame.shown)
run(4)

XIVForeverDB.bannerArea = "game"
subText = "Goldshire"
fire("ZONE_CHANGED")
check("Game's own leaves a new area to the game", zone.state == "hidden")
now = now + 1
SubZoneTextFrame:Show()
check("and keeps the game's subzone text", SubZoneTextFrame.shown)
SubZoneTextFrame:Hide()
XIVForeverDB.bannerArea = nil

XIVForeverDB.bannerZone = "none"
fire("ZONE_CHANGED_NEW_AREA")
check("Hidden shows no title", zone.state == "hidden")
ZoneTextFrame:Show()
check("and hides the game's", not ZoneTextFrame.shown)
XIVForeverDB.bannerZone = "game"
ZoneTextFrame:Show()
check("Game's own keeps the game's zone text", ZoneTextFrame.shown)
ZoneTextFrame:Hide()
XIVForeverDB.bannerZone = nil

EventToastManagerFrame.currentDisplayingToast = { toastInfo = { eventType = 0 } }
EventToastManagerFrame:Show()
check("the game's level-up banner is blanked", EventToastManagerFrame.alpha == 0 and EventToastManagerFrame.mouse == false)
EventToastManagerFrame.currentDisplayingToast = { toastInfo = { eventType = 1 } }
banner.checkToast()
check("the toasts after it are not", EventToastManagerFrame.alpha == 1 and EventToastManagerFrame.mouse == true)
EventToastManagerFrame.currentDisplayingToast = { toastInfo = { eventType = 0 } }
XIVForeverDB.bannerLevelUp = "game"
banner.checkToast()
check("Game's own leaves the level-up banner alone", EventToastManagerFrame.alpha == 1)
EventToastManagerFrame:Hide()
XIVForeverDB.bannerLevelUp = nil

zoneText, subText = "Dun Morogh \230\157\177", nil
fire("ZONE_CHANGED_NEW_AREA")
check("a letter that isn't drawn falls back to text", zone.place.text.shown and not zone.place.art.shown)
run(5)

fonts["XIV Jupiter"] = banner.JUPITER_FILE
XIVForeverDB.bannerFont = "XIV Jupiter"
zoneText, subText = "Middle La Noscea", nil
fire("ZONE_CHANGED_NEW_AREA")
local shown = zone.place.text.bands[1].text.text
check("Jupiter gets its small capitals", shown:sub(1, 1) == "M" and shown:find("\238\130\163", 1, true) ~= nil)
check("Jupiter's capital N is the hooked one", shown:find("\238\128\181", 1, true) ~= nil)
local diamonds = 0
for _, d in ipairs(zone.place.text.diamonds) do if d.shown then diamonds = diamonds + 1 end end
check("each A gets FFXIV's diamond", diamonds == 2)
fonts["XIV Jupiter"] = nil
fonts["XIV Cinzel"] = banner.CINZEL_FILE
XIVForeverDB.bannerFont = "XIV Cinzel"
zoneText = "Elwynn Forest"
fire("ZONE_CHANGED_NEW_AREA")
diamonds = 0
for _, d in ipairs(zone.place.text.diamonds) do if d.shown then diamonds = diamonds + 1 end end
check("other fonts get plain text and no diamonds", zone.place.text.bands[1].text.text == "Elwynn Forest" and diamonds == 0)
XIVForeverDB.bannerFont = nil
run(5)

check("word fonts stay XIV's on a western client", ns.wordFont("AxisRegular.ttf") == ns.MEDIA .. "Fonts\\AxisRegular.ttf")
ns.LOCALE_FONT = ns.MEDIA .. "Fonts\\NotoSansKR-Medium.ttf"
zoneText = "\237\149\156\234\184\128"
fire("ZONE_CHANGED_NEW_AREA")
check("on a Korean client the gilt title draws in Noto Sans KR", zone.place.text.shown
    and zone.place.text.bands[1].text.font == ns.LOCALE_FONT and ns.wordFont("AxisRegular.ttf") == ns.LOCALE_FONT)
XIVForeverDB.bannerFont = "XIV Cinzel"
fire("ZONE_CHANGED_NEW_AREA")
check("a font you chose still wins", zone.place.text.bands[1].text.font == banner.CINZEL_FILE)
XIVForeverDB.bannerFont = nil
ns.LOCALE_FONT = nil
zoneText = "Elwynn Forest"
fire("ZONE_CHANGED_NEW_AREA")
run(5)

local overrides, offs, listeners = {}, 0, {}
local daylight = { QoL = { zoneTitle = true, levelUp = true } }
DaylightUI = { API = {
    GetSetting = function(scope, path)
        local held = overrides[path]
        if held then return false end
        return daylight[scope] and daylight[scope][path]
    end,
    For = function() return { Override = function(scope, path, value) local h = { path = path } overrides[path] = h return h end } end,
    Off = function(h) overrides[h.path] = nil offs = offs + 1 end,
    On = function(event, fn) listeners[event] = fn end,
} }
banner.changed()
ns.watchDaylight()
check("DaylightUI's zone title and level-up are switched off through its API", overrides.zoneTitle and overrides.levelUp)
fire("ZONE_CHANGED_NEW_AREA")
check("and ours plays", zone.state == "enter")
run(5)
listeners.SettingChanged("QoL", "zoneTitle", true)
overrides.zoneTitle = nil
check("turning DaylightUI's back on in DaylightUI wins", not banner.shows(banner.byKey.zone) and not ns.daylightHeld("QoL", "zoneTitle"))
check("and ours steps aside, hiding nothing of the game's", not banner.hidesGame(banner.byKey.zone))
check("the setting says why", banner.note("zone"):find("DaylightUI shows its own zone title") == 1
    and banner.note("zone"):find("Change a setting here") ~= nil)
banner.syncDaylight()
check("and isn't taken back until a setting here changes", overrides.zoneTitle == nil)
banner.changed()
check("which takes it back", overrides.zoneTitle ~= nil)
DaylightUI = nil
ns.daylightHolds = {}

HorizonSuite = {
    IsModuleEnabled = function(_, key) return key == "presence" end,
    Presence = { IsTypeEnabled = function(key) return key == "presenceZoneChange" end },
}
check("Horizon Suite's zone banner wins", not banner.shows(banner.byKey.zone) and banner.note("zone"):find("Horizon") == 1)
check("its absent ones don't", banner.shows(banner.byKey.questAccept))
HorizonSuite = nil

banner.preview("questAccept")
check("a preview plays at once", screen.state == "enter" and screen.sample == "questAccept")
run(1)
XIVForeverDB.bannerY = 40
banner.preview("questAccept")
check("a second preview keeps it up without starting over", screen.state == "hold" and screen.frame.alpha == 1)
run(5)
banner.preview("zone")
check("the zone preview shows your zone", zone.state == "enter" and drawn(zone.place, "Elwynn Forest"))
run(5)

XIVForeverDB.banners = false
banner.changed()
fire("QUEST_ACCEPTED", 100)
fire("ZONE_CHANGED_NEW_AREA")
tick(0.2)
check("FFXIV banners off shows nothing", screen.state == "hidden" and zone.state == "hidden")
ZoneTextFrame:Show()
check("and leaves the game's zone text alone", ZoneTextFrame.shown)
ZoneTextFrame:Hide()
XIVForeverDB.banners = nil
banner.changed()

instance = "party"
fire("PLAYER_ENTERING_WORLD", false, false)
tick(1)
check("Duty Commenced waits for the world to settle", screen.state == "hidden")
tick(0.6)
tick(0.1)
check("then plays", art() == "commenced")
run(4)
fire("ENCOUNTER_END", 1002, "Boss 2", 1, 5, 1)
tick(0.2)
check("a boss that isn't the last shows nothing", screen.state == "hidden")
fire("ENCOUNTER_END", 1003, "Boss 3", 1, 5, 0)
tick(0.1)
check("a wipe shows Duty Failed", art() == "dutyFailed")
run(4)
fire("ENCOUNTER_END", 1003, "Boss 3", 1, 5, 1)
tick(0.1)
check("the last boss shows Duty Complete", art() == "dutyComplete")
run(4)
fire("LFG_COMPLETION_REWARD")
tick(0.2)
check("and only once", screen.state == "hidden")
instance = nil
fire("PLAYER_ENTERING_WORLD", false, false)
instance = "party"
fire("PLAYER_ENTERING_WORLD", false, false)
run(2)
check("running back in shows nothing", screen.state == "hidden")
instance = nil
fire("PLAYER_ENTERING_WORLD", false, false)
now = now + 1000
instance = "party"
fire("PLAYER_ENTERING_WORLD", false, false)
run(1.7)
check("a new run later shows it again", art() == "commenced")
run(4)
instance = nil
fire("PLAYER_ENTERING_WORLD", false, false)

zoneText, subText = "Stormwind City", "Trade District"
fire("PLAYER_ENTERING_WORLD", false, true)
fire("ZONE_CHANGED")
check("after a reload the first zone event plays nothing", zone.state == "hidden")

local function near(a, b) return math.abs(a - b) < 0.001 end
local stage = CreateFrame("Frame")
stage:SetSize(788, 340)
local inside = { w = 788 - 2 * banner.PANEL.pad, h = 340 - 2 * banner.PANEL.pad }
local livePlace = zone.place.width
local function liveQuiet()
    return not _G.XIVForeverBanner.shown and not _G.XIVForeverZoneTitle.shown and screen.state == "hidden"
        and zone.state == "hidden" and #banner.queue == 0 and zone.place.width == livePlace
end

local accept = banner.ART.accept
local k = 1 / (banner.HIGH_RES * accept[6]) * accept[5]
local root, zoom = banner.sample(stage, "questAccept")
local panel = banner.panel
local plate = panel.screen
check("a moment's sample draws its banner", root == plate.root and plate.art.coords[2] == accept[3] / banner.ATLAS_WIDTH
    and near(plate.frame.width, accept[3] * k) and near(plate.frame.height, accept[4] * k))
check("held, without the quest name by default", not plate.detail.shown and plate.frame.alpha == 1 and plate.frame.scale == 1)
check("shrunk to fit the stage", zoom < 1 and near(zoom, inside.w / (accept[3] * k)) and root.scale == zoom)
check("centred on the stage", root.points[1][1] == "CENTER" and root.points[1][2] == stage and plate.frame.points[1][5] == 0)
local made, built = #frames, regions
banner.sample(stage, "questAccept")
check("drawing it again makes nothing new", #frames == made and regions == built)

XIVForeverDB.bannerDetail = true
root, zoom = banner.sample(stage, "questAccept")
local detailTop = accept[4] * k * (banner.DETAIL_RISE - 0.5)
check("Quest name and level puts the sample quest under it", plate.detail.shown and drawn(plate.detail, "A Threat Within")
    and near(plate.bottom, detailTop - plate.detail.height))
check("and centres the pair", near(plate.frame.points[1][5], -(plate.top + plate.bottom) / 2) and plate.frame.points[1][5] > 0)
banner.sample(stage, "levelUp")
local levelUp = banner.ART.levelUp
check("Level up draws its own art with a sample level", plate.art.coords[1] == levelUp[1] / banner.ATLAS_WIDTH
    and drawn(plate.detail, "Level 2"))
banner.sample(stage, "dutyFailed")
check("duty banners carry no detail, as in play", plate.art.coords[3] == banner.ART.dutyFailed[2] / banner.ATLAS_HEIGHT
    and not plate.detail.shown)
XIVForeverDB.bannerSize = 40
root, zoom = banner.sample(stage, "questAccept")
check("a smaller banner shows at its true size", zoom == 1 and root.scale == 1 and near(plate.frame.width, accept[3] * k * 0.4))
XIVForeverDB.bannerSize = nil
XIVForeverDB.bannerDetail = nil

XIVForeverDB.bannerQuestAccept = "game"
check("no sample while a moment is Off", banner.sample(stage, "questAccept") == nil)
XIVForeverDB.bannerQuestAccept = nil
XIVForeverDB.bannerLevelUp = "none"
check("or Hidden", banner.sample(stage, "levelUp") == nil)
XIVForeverDB.bannerLevelUp = nil
XIVForeverDB.banners = false
check("or while banners are off", banner.sample(stage, "dutyStart") == nil and banner.sample(stage, "zone") == nil)
XIVForeverDB.banners = nil
HorizonSuite = {
    IsModuleEnabled = function(_, key) return key == "presence" end,
    Presence = { IsTypeEnabled = function(key) return key == "presenceZoneChange" end },
}
check("or while another addon shows it", banner.sample(stage, "zone") == nil)
HorizonSuite = nil

root, zoom = banner.sample(stage, "zone")
local title = panel.zone
local cap = banner.PLACE_CAP * 1080
local gap = banner.GAP * 1080
local regionCap = banner.REGION_CAP * 1080
local top = cap / 2 + gap + banner.RULE_DROP * regionCap + regionCap
local bottom = -cap / 2 - 2 * gap - banner.PVP_LINE * 1080 * 0.918
local width = glyphWidth("Stranglethorn Vale", cap)
check("the zone sample has a root of its own", root == title.root and root ~= plate.root)
check("with the sample zone in drawn letters", drawn(title.place, "Stranglethorn Vale") and title.place.cap == cap)
check("the continent above", title.region.shown and title.rule.shown and drawn(title.region, "Eastern Kingdoms"))
local pixels = title.rule.height * title.frame.parent:GetEffectiveScale() * 1.2
check("its rule and the rule's shadow the same whole number of pixels", pixels > 0.99
    and math.abs(pixels - math.floor(pixels + 0.5)) < 1e-6 and title.ruleShadow.height == title.rule.height)
check("and the PvP status under it", title.pvp.shown and title.pvp.text == "Contested Territory"
    and title.pvp.color[1] == banner.PVP_COLORS.contested[1])
check("no area under the name by default", not title.sub.shown)
check("in gold", title.place.art.bodies[1].vertex[1] == 1 and title.place.art.bodies[1].vertex[3] == 1)
check("its box runs from the continent to the PvP line", near(title.top, top) and near(title.bottom, bottom)
    and near(title.width, width))
check("fitted to the stage and centred", near(zoom, math.min(1, inside.w / width, inside.h / (top - bottom)))
    and near(title.frame.points[1][5], -(top + bottom) / 2))
made, built = #frames, regions
banner.sample(stage, "zone")
check("drawing it again makes nothing new", #frames == made and regions == built)

XIVForeverDB.bannerZoneSub = true
banner.sample(stage, "zone")
check("Area under the name adds the sample area", title.sub.shown and drawn(title.sub, "Booty Bay")
    and title.bottom < bottom - gap)
XIVForeverDB.bannerRegion = false
banner.sample(stage, "zone")
check("Continent off drops it and its rule", not title.region.shown and not title.rule.shown and near(title.top, cap / 2))
XIVForeverDB.bannerPvP = false
banner.sample(stage, "zone")
check("PvP status off drops the status line", not title.pvp.shown and near(title.bottom, title.sub.points[1][5] - title.sub.height))
XIVForeverDB.bannerZoneColor = "pvp"
banner.sample(stage, "zone")
local tint = title.place.art.bodies[1].vertex
check("By PvP status tints a contested zone", tint[1] == banner.PVP_COLORS.contested[1]
    and tint[3] == banner.PVP_COLORS.contested[3] and title.sub.art.bodies[1].vertex[3] == banner.PVP_COLORS.contested[3])
XIVForeverDB.bannerFont = "XIV Cinzel"
banner.sample(stage, "zone")
check("a chosen font draws the title in it", title.place.text.shown and not title.place.art.shown
    and title.place.text.bands[1].text.font == banner.CINZEL_FILE and title.place.text.bands[1].text.text == "Stranglethorn Vale")
XIVForeverDB.bannerZoneSub = nil
XIVForeverDB.bannerRegion = nil
XIVForeverDB.bannerPvP = true
XIVForeverDB.bannerZoneColor = nil

root = banner.sample(stage, "area")
check("the area sample draws the smaller title alone", root == title.root and title.place.text.bands[1].text.text == "Booty Bay"
    and title.place.cap == banner.AREA_CAP * 1080 and not title.region.shown and not title.sub.shown and not title.pvp.shown)

XIVForeverDB.bannerZoneSize = 200
title.root:Show()
unmeasured = true
root = banner.sample(stage, "zone")
local early = root.scale
unmeasured = false
root.scripts.OnUpdate(root, 0.02)
check("text that measures late is fitted again", title.place.width > 0 and root.scale < early
    and near(root.scale, math.min(1, inside.w / title.width, inside.h / (title.top - title.bottom))))
hinted = root.scale * 1.01
local scales = {}
for i = 1, 6 do
    root.scripts.OnUpdate(root, 0.02)
    scales[i] = root.scale
end
check("a title whose width changes with the zoom settles instead of jittering", scales[2] == scales[3] and scales[3] == scales[6])
hinted = nil
XIVForeverDB.bannerZoneSize = nil

fonts["Late Font"] = "Fonts\\Late.ttf"
pendingFonts["Fonts\\Late.ttf"] = true
XIVForeverDB.bannerFont = "Late Font"
banner.sample(stage, "zone")
check("a font still loading shows the game's font meanwhile", title.place.text.bands[1].text.font == STANDARD_TEXT_FONT)
pendingFonts["Fonts\\Late.ttf"] = nil
tick(0.2)
check("and the sample redraws in it once it loads", title.place.text.bands[1].text.font == "Fonts\\Late.ttf")
title.root:Hide()
XIVForeverDB.bannerFont = nil
check("the live banners stay hidden through it all", liveQuiet())

banner.sample(stage, "zone")
banner.playZone("Stranglethorn Vale", "Booty Bay", false)
check("the sample lays out exactly as the live title", zone.place.width == title.place.width
    and zone.region.points[1][5] == title.region.points[1][5] and zone.pvp.points[1][5] == title.pvp.points[1][5]
    and zone.top == title.top and zone.bottom == title.bottom and zone.width == title.width)
run(5)

local cd = ns.Countdown
local function countdownEvent(seconds, name)
    fire("START_PLAYER_COUNTDOWN", "Player-1", seconds, seconds, true, name)
    TimerTracker_StartTimerOfType(TimerTracker, Enum.StartTimerType.PlayerCountdown, seconds, seconds)
end
local function stepCountdown(seconds)
    for _ = 1, math.floor(seconds / 0.05 + 0.5) do
        now = now + 0.05
        local f = _G.XIVForeverCountdown
        if f.scripts.OnUpdate then f.scripts.OnUpdate(f, 0.05) end
    end
end
countdownEvent(10, "Thrall")
check("a countdown starts", _G.XIVForeverCountdown.shown and cd.endTime ~= nil)
check("its first notice names who started it", cd.box.shown and cd.message.text == "Battle commencing in 10 seconds! (Thrall)")
check("no big number above 5", not cd.art.shown)
check("the game's countdown numbers are hidden", TimerTracker.timerList[1].alpha == 0)
stepCountdown(5.05)
check("at 5 FFXIV's 5 pops in large", cd.digit == 5 and cd.art.shown and cd.inner.scale > 1.5)
check("with the countdown tick", countdownTicks == 1)
check("with the 5 notice", cd.message.text == "Battle commencing in 5 seconds!")
stepCountdown(0.45)
check("and settles", cd.inner.scale == 1)
stepCountdown(4.6)
check("at zero START! shows", cd.startAt ~= nil and _G.XIVForeverCountdown.shown)
check("after a tick for each of 5 to 1", countdownTicks == 5)
stepCountdown(2.5)
check("then it all goes away", not _G.XIVForeverCountdown.shown)

countdownEvent(8, nil)
fire("CANCEL_PLAYER_COUNTDOWN", "Player-1", true, nil)
check("a cancelled countdown stops", not _G.XIVForeverCountdown.shown and TimerTracker.timerList[1].alpha == 1)

fire("START_PLAYER_COUNTDOWN", "Player-1", secretNumber, 10, true, nil)
TimerTracker_StartTimerOfType(TimerTracker, Enum.StartTimerType.PlayerCountdown, 10, 10)
check("secret seconds leave the game's countdown showing", not _G.XIVForeverCountdown.shown and TimerTracker.timerList[1].alpha == 1)

XIVForeverDB.countdown = "none"
countdownEvent(6, nil)
check("Hidden hides the game's and shows nothing", not _G.XIVForeverCountdown.shown and TimerTracker.timerList[1].alpha == 0)
TimerTracker_StartTimerOfType(TimerTracker, Enum.StartTimerType.Pvp, 30, 30)
check("a battleground timer on the same frame shows", TimerTracker.timerList[1].alpha == 1)
XIVForeverDB.countdown = "game"
countdownEvent(6, nil)
check("Game's own leaves the game's countdown alone", not _G.XIVForeverCountdown.shown and TimerTracker.timerList[1].alpha == 1)
XIVForeverDB.countdown = nil
cd.preview()
check("a preview plays a short countdown", _G.XIVForeverCountdown.shown)
stepCountdown(9)

local liveInner = cd.inner.width
local five = cd.ART[cd.PANEL.digit]
local k5 = 1080 / (cd.SCREEN * cd.HIGH_RES * five[5])
local roomW, roomH = 788 - 2 * cd.PANEL.pad, 340 - 2 * cd.PANEL.pad
root, zoom = cd.sample(stage)
local clock = cd.panel
check("the countdown sample draws a 5", root == clock.root and clock.art.coords[1] == five[1] / cd.ATLAS_WIDTH
    and near(clock.inner.width, five[3] * k5) and near(clock.inner.height, five[4] * k5) and clock.inner.scale == 1)
check("with the Battle commencing notice under it", clock.box.shown and clock.message.text == "Battle commencing in 5 seconds!")
local size = 1080 * cd.MESSAGE_SIZE
local boxBottom = -1080 * cd.MESSAGE_DROP - clock.box.height
check("its box fits the notice", near(clock.box.width, clock.message:GetStringWidth() + 4 * size * cd.MESSAGE_PAD))
check("at its true size, centred", zoom == 1 and root.scale == 1 and root.points[1][2] == stage
    and near(clock.holder.points[1][5], -(five[4] * k5 / 2 + boxBottom) / 2))
check("the live countdown stays hidden", not _G.XIVForeverCountdown.shown and not cd.box.shown and cd.endTime == nil
    and cd.inner.width == liveInner)
made, built = #frames, regions
cd.sample(stage)
check("drawing it again makes nothing new", #frames == made and regions == built)

XIVForeverDB.countdownMessages = false
XIVForeverDB.countdownSize = 200
root, zoom = cd.sample(stage)
check("notices off leaves the digit alone", not clock.box.shown and near(clock.holder.points[1][5], 0))
check("and a bigger countdown shrinks to fit", near(zoom, roomH / (2 * five[4] * k5)) and root.scale == zoom)
XIVForeverDB.countdownSize = 40
root, zoom = cd.sample(stage)
check("a small one stays at its true size", zoom == 1 and root.scale == 1)
XIVForeverDB.countdownMessages = nil
XIVForeverDB.countdownSize = 200
root, zoom = cd.sample(stage)
boxBottom = -2160 * cd.MESSAGE_DROP - clock.box.height
check("notices on fit too", near(zoom, math.min(roomW / clock.box.width, roomH / (five[4] * k5 - boxBottom))))
XIVForeverDB.countdownSize = nil
stage:SetSize(400, 340)
root, zoom = cd.sample(stage)
check("a notice wider than the stage sets the zoom", near(zoom, (400 - 2 * cd.PANEL.pad) / clock.box.width))
stage:SetSize(788, 340)

clock.root:Show()
unmeasured = true
root, zoom = cd.sample(stage)
local narrow = clock.box.width
unmeasured = false
root.scripts.OnUpdate(root, 0.02)
check("a notice that measures late is sized again", clock.box.width > narrow
    and near(clock.box.width, clock.message:GetStringWidth() + 4 * size * cd.MESSAGE_PAD))
clock.root:Hide()

stage:SetSize(400, 340)
clock.zoom = nil
root, zoom = cd.sample(stage)
hinted = zoom * 1.01
clock.root:Show()
local zooms = {}
for i = 1, 6 do
    root.scripts.OnUpdate(root, 0.02)
    zooms[i] = root.scale
end
check("a notice whose width changes with the zoom settles instead of jittering", zooms[2] == zooms[3] and zooms[3] == zooms[6])
hinted = nil
clock.root:Hide()
stage:SetSize(788, 340)

XIVForeverDB.countdown = "game"
check("no countdown sample while it is Default", cd.sample(stage) == nil)
XIVForeverDB.countdown = "none"
check("or Hidden", cd.sample(stage) == nil)
XIVForeverDB.countdown = nil

local dmg = ns.Damage
check("damage numbers are FFXIV's flying text by default, the game's own font blank to hide its XP number", dmg.mode() == "ffxiv" and DAMAGE_TEXT_FONT == dmg.BLANK and cvars.floatingCombatTextFloatMode_v2 == "2")
XIVForeverDB.damageNumbers = "game"
dmg.changed()
check("Game's own puts the game's font and motion back", DAMAGE_TEXT_FONT == "Fonts\\FRIZQT__.TTF" and cvars.floatingCombatTextCombatDamageDirectionalScale_v2 == "1" and cvars.floatingCombatTextFloatMode_v2 == "1")
fonts["XIV Jupiter"] = banner.JUPITER_FILE
XIVForeverDB.damageNumbers = "styled"
cvars.floatingCombatTextCombatDamageDirectionalScale_v2 = "2.5"
dmg.changed()
check("Styled sets Jupiter for the game's numbers", DAMAGE_TEXT_FONT == banner.JUPITER_FILE)
check("and for the combat text over you, keeping its size", CombatTextFont.font[1] == banner.JUPITER_FILE and CombatTextFont.font[2] == 25)
check("numbers rise straight up and text on you drifts down", cvars.floatingCombatTextCombatDamageDirectionalScale_v2 == "0" and cvars.floatingCombatTextFloatMode_v2 == "2")
XIVForeverDB.damageNumbers = "game"
dmg.changed()
check("Game's own puts every one back", DAMAGE_TEXT_FONT == "Fonts\\FRIZQT__.TTF" and CombatTextFont.font[1] == "Fonts\\FRIZQT__.TTF" and cvars.floatingCombatTextCombatDamageDirectionalScale_v2 == "2.5" and cvars.floatingCombatTextFloatMode_v2 == "1")
combat = true
XIVForeverDB.damageNumbers = "styled"
dmg.changed()
check("settings wait for the fight to end", cvars.floatingCombatTextFloatMode_v2 == "1")
combat = false
fire("PLAYER_REGEN_ENABLED")
check("and then apply", cvars.floatingCombatTextFloatMode_v2 == "2")

local held = {}
DaylightUI = { API = {
    GetSetting = function() return nil end,
    For = function() return { Override = function(scope, path, value) local h = { scope = scope, path = path, value = value } held[scope .. "." .. path] = h return h end } end,
    Off = function(h) held[h.scope .. "." .. h.path] = nil end,
    On = function() end,
} }
dmg.changed()
check("with DaylightUI its damage fonts and spread follow", held["general.damage.font"] and held["general.damage.font"].value == "lsm:XIV Jupiter" and held["general.damage.sctFont"] and held["general.damage.spread"].value == 0)
XIVForeverDB.damageNumbers = nil
dmg.changed()
DaylightUI = nil
ns.daylightHolds = {}

XIVForeverDB = { bannerRegion = true, bannerZoneSub = true }
local function inScript(locale)
    local client = {}
    local real = ns
    GetLocale = function() return locale end
    ns = client
    for _, name in ipairs({ "Core.lua", "Words.lua", "Media.lua", "Appearance.lua", "Layout.lua", "TitleGlyphs.lua", "TitleCyrillic.lua", "TitleScripts.lua", "Banner.lua" }) do
        load(name)
    end
    ns = real
    client.sharedMedia = function() return lsm end
    return client
end
local function pieces(g)
    local n = 0
    for i, t in ipairs(g.art.bodies) do if t.shown and g.art.glows[i].shown then n = n + 1 end end
    return n
end
local function file(texture) return texture.texture:match("([^\\]+\\[^\\]+)$") end
local function sheetOf(client, locale, letter)
    local n = 0
    for each in string.gmatch(client.TITLE_SCRIPTS[locale].letters, client.Banner.UTF8) do
        n = n + 1
        if each == letter then return n end
    end
end

for _, case in ipairs({
    { locale = "zhTW", zone = "艾爾文森林", sub = "北郡修道院", region = "東部王國", mixed = "等級 12", quest = "沙普塔隆的爪子" },
    { locale = "zhCN", zone = "艾尔文森林", sub = "北郡修道院", region = "东部王国", mixed = "等级 12", quest = "沙普塔隆的爪子" },
    { locale = "koKR", zone = "엘윈 숲", sub = "북녘골 수도원", region = "동부 왕국", mixed = "레벨 12", quest = "뾰족발톱의 발톱" },
}) do
    local client = inScript(case.locale)
    local title = client.Banner
    local spec = client.TITLE_SCRIPTS[case.locale]
    local info = C_Map.GetMapInfo
    C_Map.GetMapInfo = function(id)
        if id == 37 then return { mapType = 3, name = case.zone, parentMapID = 13 } end
        return { mapType = 2, name = case.region, parentMapID = 947 }
    end
    local function count(text)
        local n = 0
        for letter in string.gmatch(text, title.UTF8) do if letter ~= " " then n = n + 1 end end
        return n
    end

    title.playZone(case.zone, case.sub, false)
    local place, sub, region = title.zone.place, title.zone.sub, title.zone.region
    check(case.locale .. " zone, area and region draw in gold letters", place.art.shown and not place.text.shown
        and pieces(place) == count(case.zone) and pieces(sub) == count(case.sub) and pieces(region) == count(case.region))
    check(case.locale .. " art comes from its own folder, large for the zone and small below", file(place.art.bodies[1]):find("^" .. case.locale .. "\\Large%d") ~= nil
        and file(place.art.glows[1]):find("^" .. case.locale .. "\\LargeGlow%d") ~= nil and file(sub.art.bodies[1]):find("^" .. case.locale .. "\\Small%d") ~= nil)

    local first = string.match(case.zone, title.UTF8)
    local at = sheetOf(client, case.locale, first) - 1
    local body = spec.large.body
    local across = math.floor(2048 / body.cell)
    local sheet = math.floor(at / (across * across))
    at = at - sheet * across * across
    local coord = place.art.bodies[1].coords
    check(case.locale .. " each letter shows its own cell", file(place.art.bodies[1]) == case.locale .. "\\Large" .. sheet + 1
        and math.abs(coord[1] * 2048 - at % across * body.cell) < 0.01 and math.abs(coord[3] * body.heights[sheet + 1] - math.floor(at / across) * body.cell) < 0.01)

    title.playZone(case.quest, case.mixed, false)
    check(case.locale .. " digits come from Jupiter beside its letters", pieces(sub) == count(case.mixed)
        and sub.art.bodies[count(case.mixed) + 1].texture == title.GLYPH_FILES.small)
    title.playZone("Elwynn Forest", nil, false)
    check(case.locale .. " a Latin name still draws in Jupiter", place.art.shown and place.art.bodies[1].texture == title.GLYPH_FILES.large)
    title.playZone("\240\160\128\128", nil, false)
    check(case.locale .. " a letter we don't hold falls back to the font", place.text.shown and not place.art.shown and place.text.bands[1].text.font == client.LOCALE_FONT)
    local rare = nil
    local n = 0
    for letter in string.gmatch(spec.letters, title.UTF8) do
        n = n + 1
        if n == spec.large.count + 1 then rare = letter end
    end
    check(case.locale .. " the table holds as many letters as it says", n == spec.small.count)
    title.playZone(rare, nil, false)
    check(case.locale .. " a letter only the small set holds draws from it", place.art.shown and file(place.art.bodies[1]):find("Small") ~= nil)
    C_Map.GetMapInfo = info
end

do
    local client = inScript("ruRU")
    local title = client.Banner
    title.playZone("Тернистая долина", "Лагерь Ёж", false)
    local place, sub = title.zone.place, title.zone.sub
    check("ruRU zone and area draw in gold letters", place.art.shown and not place.text.shown and pieces(place) == 15 and pieces(sub) == 8)
    check("ruRU letters come from their own sheet", place.art.bodies[1].texture == ns.MEDIA .. "Textures\\TitleLarge_ruRU"
        and place.art.glows[1].texture == ns.MEDIA .. "Textures\\TitleLargeGlow_ruRU")
    title.playZone("Elwynn Forest", nil, false)
    check("ruRU a Latin name draws in the same letters", place.art.shown and place.art.bodies[1].texture == ns.MEDIA .. "Textures\\TitleLarge_ruRU")
end

for locale, sheet in pairs({ deDE = "deDE", frFR = "frFR", esES = "esES", esMX = "esES", ptBR = "ptBR", ruRU = "ruRU", koKR = "koKR", zhCN = "zhCN", zhTW = "zhTW" }) do
    local title = inScript(locale).Banner
    local whole = title.LETTERS == ns.MEDIA .. "Textures\\Banners_" .. sheet
    for _, m in ipairs(title.MOMENTS) do
        local part = m.art and title.ART[m.art]
        whole = whole and (not part or part[1] + part[3] <= title.ATLAS_WIDTH and part[2] + part[4] <= title.ATLAS_HEIGHT)
    end
    check(locale .. " banners use their own words", whole and title.screen.art.texture == title.LETTERS and title.screen.flash.texture == title.LETTERS)
end
GetLocale = function() return "enUS" end
check("English banners keep their sheet", banner.LETTERS == banner.ATLAS and banner.ART.accept[3] == 1258)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
