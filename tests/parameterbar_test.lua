local dir = arg[1]
local now = 100
local frames = {}
local failed = false
local combat = false

local secretMeta = { __secret = true }
local function secret(v) return setmetatable({ v = v }, secretMeta) end
issecretvalue = function(v) return type(v) == "table" and getmetatable(v) == secretMeta end

local function newObject(kind, name, parent)
    local o = { kind = kind, name = name, parent = parent, scripts = {}, shown = true, alpha = 1, scale = 1, points = {},
        level = 1, events = {}, min = 0, max = 1, value = 0 }
    setmetatable(o, { __index = function(_, k)
        if type(k) == "string" and k:match("^%u") then
            return function() end
        end
        return nil
    end })
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:SetShown(v) self.shown = v and true or false end
    function o:IsShown() return self.shown end
    function o:SetAlpha(a) self.alpha = a end
    function o:GetAlpha() return self.alpha end
    function o:SetScale(s) self.scale = s end
    function o:GetScale() return self.scale end
    function o:GetEffectiveScale() return self.scale end
    function o:SetFrameStrata(s) self.strata = s end
    function o:GetFrameStrata() return self.strata or "MEDIUM" end
    function o:GetLeft() return self.left or 0 end
    function o:GetTop() return self.top or 0 end
    function o:GetPoint()
        local point, at = next(self.points)
        return point, at[1], at[2], at[3], at[4]
    end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel, relPoint, x, y } end
    function o:ClearAllPoints() self.points = {} end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:SetWidth(w) self.width = w end
    function o:GetWidth() return self.width or 0 end
    function o:GetHeight() return self.height or 0 end
    function o:SetParent(p) self.parent = p end
    function o:GetParent() return self.parent end
    function o:SetFrameLevel(l) self.level = l end
    function o:GetFrameLevel() return self.level end
    function o:SetVertexColor(r, g, b, a) self.vertex = { r, g, b, a } end
    function o:SetStatusBarColor(r, g, b, a) self.barColor = { r, g, b, a } end
    function o:SetStatusBarTexture(t) self.barTexture = newObject("Texture") self.barTexture.texture = t end
    function o:GetStatusBarTexture() return self.barTexture end
    function o:SetMinMaxValues(a, b) self.min, self.max = a, b end
    function o:SetValue(v, ease) self.value, self.ease = v, ease end
    function o:CreateTexture() return newObject("Texture") end
    function o:CreateFontString() return newObject("FontString") end
    function o:SetFont(path, size, flags) self.font, self.size, self.flags = path, size, flags return true end
    function o:SetText(t) self.text = t end
    function o:SetFormattedText(fmt, v)
        if issecretvalue(v) then self.text = "secret" return end
        self.text = string.format(fmt, v)
    end
    function o:SetTextColor(r, g, b, a) self.color = { r, g, b, a } end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:SetReverseFill(v) self.reverse = v end
    function o:SetTimerDuration(d, ease, direction) self.timer = { d = d, ease = ease, direction = direction } end
    function o:SetGradient(dir, from, to) self.gradient = { dir, from, to } end
    function o:RegisterUnitEvent(event, unit) self.events[event] = unit end
    function o:UnregisterAllEvents() self.events = {} end
    return o
end

CreateFrame = function(kind, name, parent)
    local o = newObject(kind, name, parent)
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
local high = 768
GetPhysicalScreenSize = function() return high * 16 / 9, high end
UIParent = newObject("Frame", "UIParent")
function UIParent:GetHeight() return 1080 end
GetTime = function() return now end
InCombatLockdown = function() return combat end
securecallfunction = function(fn, ...) return fn(...) end
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
Enum = { StatusBarInterpolation = { Immediate = 0, ExponentialEaseOut = 1 },
    StatusBarTimerDirection = { ElapsedTime = 0, RemainingTime = 1 }, LuaCurveType = { Step = 1 } }
C_CurveUtil = { CreateCurve = function()
    local curve = { points = {} }
    function curve:SetType(kind) self.kind = kind end
    function curve:ClearPoints() self.points = {} end
    function curve:AddPoint(x, y) self.points[#self.points + 1] = { x, y } end
    function curve:Evaluate(x)
        local y = self.points[1][2]
        for _, point in ipairs(self.points) do
            if x >= point[1] then y = point[2] end
        end
        return y
    end
    return curve
end }
CurveConstants = { ScaleTo100 = 100 }
local timers = {}
C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end }
local function run(seconds)
    now = now + seconds
    local keep = {}
    for _, t in ipairs(timers) do
        if t.at <= now then t.fn() else keep[#keep + 1] = t end
    end
    timers = keep
end
C_DurationUtil = { CreateDuration = function()
    return { SetTimeFromStart = function(self, start, length) self.start, self.length = start, length end }
end }
CreateColor = function(r, g, b, a) return { r, g, b, a } end
local spellCosts = {}
C_Spell = { GetSpellPowerCost = function(id) return spellCosts[id] end }

local class, power, token = "MAGE", 0, "MANA"
local health, healthMax, absorb, incoming = 3000, 4000, 500, 300
local units = { [0] = { 1800, 2400 }, [1] = { 40, 100 }, [3] = { 70, 100 } }
UnitClass = function() return "Class", class end
UnitPowerType = function() return power, token end
UnitHealth = function() return health end
UnitHealthMax = function() return healthMax end
local function plainOf(v)
    if issecretvalue(v) then return v.v end
    return v
end
UnitHealthPercent = function(_, _, curve)
    if curve == 100 then return 75 end
    return curve:Evaluate(plainOf(health) / plainOf(healthMax))
end
UnitGetTotalAbsorbs = function() return absorb end
UnitGetIncomingHeals = function() return incoming end
local function shown(kind)
    if kind then return units[kind] end
    if issecretvalue(power) then return units[power.v] end
    return units[power]
end
UnitPower = function(_, kind) return shown(kind)[1] end
UnitPowerMax = function(_, kind) return shown(kind)[2] end
RAID_CLASS_COLORS = { MAGE = { r = 0.25, g = 0.78, b = 0.92 }, WARRIOR = { r = 0.78, g = 0.61, b = 0.43 },
    DRUID = { r = 1, g = 0.49, b = 0.04 } }
PowerBarColor = { MANA = { r = 0, g = 0, b = 1 }, RAGE = { r = 1, g = 0, b = 0 }, ENERGY = { r = 1, g = 1, b = 0 } }

local level, xp, xpMax, rested, atMax = 12, 1234, 5000, 800, false
UnitLevel = function() return level end
UnitXP = function() return xp end
UnitXPMax = function() return xpMax end
GetXPExhaustion = function() return rested end
IsXPUserDisabled = function() return false end
GameRulesUtil = { IsPlayerAtEffectiveMaxLevel = function() return atMax end }
BreakUpLargeNumbers = function(n)
    local s = tostring(n)
    local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return (out:gsub("^,", ""))
end

local questLog = { { isHeader = true }, { questID = 11 }, { questID = 12 } }
local questDone = { [11] = true }
local questXP = { [11] = 600, [12] = 900 }
C_QuestLog = {
    GetNumQuestLogEntries = function() return #questLog end,
    GetInfo = function(i) return questLog[i] end,
    ReadyForTurnIn = function(id) return questDone[id] == true end,
    IsComplete = function() return false end,
}
GetQuestLogRewardXP = function(id) return questXP[id] end
local factions = {}
local watched = nil
C_Reputation = {
    GetWatchedFactionData = function() return watched and factions[watched] end,
    GetFactionDataByID = function(id) return factions[id] end,
}
local function faction(id, name, reaction, low, high, standing)
    factions[id] = { factionID = id, name = name, reaction = reaction, currentReactionThreshold = low,
        nextReactionThreshold = high, currentStanding = standing }
end
FACTION_STANDING_LABEL5 = "Friendly"
FACTION_STANDING_LABEL8 = "Exalted"
GetText = function(token) return _G[token] end
UnitSex = function() return 2 end
FACTION_BAR_COLORS = { [5] = { r = 0, g = 0.6, b = 0.1 }, [8] = { r = 0, g = 0.6, b = 0.1 } }

local player = newObject("Button", "PlayerFrame", UIParent)
PlayerFrame = player
player.scale, player.strata = 1.2, "LOW"
local tray = newObject("Frame", "PlayerBottomManagedFrameContainer", player)
PlayerBottomManagedFrameContainer = tray
local pet = newObject("Button", "PetFrame", player)
PetFrame = pet
TotemFrame = newObject("Frame", "TotemFrame", player)
local statusParent = newObject("Frame", "StatusTrackingBarManager", UIParent)
StatusTrackingBarManager = statusParent
MainStatusTrackingBarContainer = newObject("Frame", "MainStatusTrackingBarContainer", statusParent)
SecondaryStatusTrackingBarContainer = newObject("Frame", "SecondaryStatusTrackingBarContainer", statusParent)

local standIns, released = {}, {}
DaylightUI = { API = {
    For = function() return { StandIn = function(what) standIns[what] = (standIns[what] or 0) + 1 return what end,
        Override = function() return nil end } end,
    Off = function(handle) released[handle] = (released[handle] or 0) + 1 end,
    GetSetting = function() return nil end,
} }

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
load("Layout.lua")
load("GlowText.lua")
load("Trails.lua")
local listedPet = false
ns.PartyList = { takesPet = function() return listedPet end }
load("ParameterBar.lua")
load("ExpBar.lua")
local questWatch = nil
ns.QuestMarks = { watch = function(fn) questWatch = fn end }

local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end
local param = ns.ParameterBar
local live = param.live
local holder = _G.XIVForeverParameterBar
local function unitEvent(e, ...) holder.scripts.OnEvent(holder, e, "player", ...) end
local function castEvent(e, guid, spell) holder.scripts.OnEvent(holder, e, "player", guid, spell) end
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function near(a, b) return math.abs(a - b) < 0.02 end
local function same(a, b) return near(a[1], b[1]) and near(a[2], b[2]) and near(a[3], b[3]) end
local function coordsAt(texture, y)
    return texture.coords and near(texture.coords[3], y / 128) and near(texture.coords[4], (y + 16) / 128)
end
local hp, mp, tp = live.gauges.hp, live.gauges.mp, live.gauges.tp

check("shields, heals, spell costs and the regen light are on by default", ns.DEFAULTS.paramShields and ns.DEFAULTS.paramHeals
    and ns.DEFAULTS.paramCost and ns.DEFAULTS.paramRegen)
XIVForeverDB = { paramShields = false, paramHeals = false, paramCost = false, paramRegen = false,
    settingsVersion = ns.SETTINGS_VERSION }
fire("ADDON_LOADED", "XIVForever")

check("the HP and MP bar shows", holder.shown)
check("it listens to your health, power and power type only", holder.events.UNIT_HEALTH == "player"
    and holder.events.UNIT_HEAL_PREDICTION == "player" and holder.events.UNIT_POWER_FREQUENT == "player"
    and holder.events.UNIT_DISPLAYPOWER == "player")
check("pinned by its bottom, 70 px up at 100%, so it's centred at 80 under the cross hotbar", holder.scale == 1
    and holder.points.BOTTOM[2] == "BOTTOM" and holder.points.BOTTOM[3] == 0 and holder.points.BOTTOM[4] == 70)
check("a mage sees HP then MP, side by side", hp.frame.shown and mp.frame.shown and not tp.frame.shown
    and hp.frame.points.TOPLEFT[3] == 0 and mp.frame.points.TOPLEFT[3] == 160 and holder.width == 320)
check("each gauge is the cast bar's 160 by 20", hp.frame.width == 160 and hp.frame.height == 20
    and hp.meter.width == 148 and hp.meter.height == 8)
check("labels read HP and MP", hp.label.fs.text == "HP" and mp.label.fs.text == "MP" and tp.label.fs.text == "TP")
check("HP and MP as plain numbers", hp.value.fs.text == "3000" and mp.value.fs.text == "1800")
check("every glow copy carries the same number", hp.value.rings[2].copies[8].text == "3000" and #hp.value.rings == 2
    and #hp.value.rings[1].copies == 8)
check("off-white text with a creamy tan glow, close and soft", same(hp.value.fs.color, param.TEXT.core)
    and same(hp.value.rings[2].copies[1].color, param.TEXT.edge) and near(hp.value.rings[2].copies[1].color[4], 0.41)
    and near(hp.value.rings[1].copies[1].color[4], 0.2) and hp.value.rings[2].copies[1].points.CENTER[3] == 0.4
    and hp.value.rings[1].copies[1].points.CENTER[3] == 1.4)
check("the gauges fill from your health and mana", hp.meter.max == 4000 and hp.meter.value == 3000
    and mp.meter.max == 2400 and mp.meter.value == 1800)
check("HP, MP and TP drop and rise on the frame, as XIV's do", hp.meter.ease == 0 and mp.meter.ease == 0)
check("the fill follows the meter's end", hp.fill.points.BOTTOMRIGHT[1] == hp.meter.barTexture
    and hp.fill.points.TOPLEFT[1] == hp.meter)
check("XIV green, pink and orange fills from the atlas", coordsAt(hp.fill, 56) and coordsAt(mp.fill, 72)
    and coordsAt(tp.fill, 88) and hp.fill.vertex[1] == 1)
check("the number is centred under the gauge, a little right of middle",
    hp.value.fs.points.CENTER[3] == param.VALUE.x and param.VALUE.x > param.WIDTH / 2 and hp.value.fs.points.CENTER[1] == hp.frame)
check("shields and heals stay off", hp.shield.value == 0 and hp.heal.value == 0 and not hp.shieldFill.shown
    and not hp.healFill.shown and not hp.high.shown)

local hidden = ns.hiddenParent
check("the default player frame goes under a hidden parent", player.parent == hidden and not hidden.shown)
check("your pet's and totems' frames stay out, in the game's tray under the player frame", pet.parent == tray
    and TotemFrame.parent == tray and tray.parent == UIParent)
check("at the player frame's size and strata", tray.scale == 1.2 and tray.strata == "LOW")
listedPet = true
ns.ParameterBar.placePet()
check("until the party list lists your pet, which hides its frame", pet.parent == ns.hiddenParent)
listedPet = false
ns.ParameterBar.placePet()
check("and it comes back out when the list lets the pet go", pet.parent == tray)
check("DaylightUI's player frame stands aside", standIns.player == 1)

health = secret(2500)
unitEvent("UNIT_HEALTH")
check("hidden health passes straight through", issecretvalue(hp.meter.value) and hp.value.fs.text == "secret")
health = 3000
unitEvent("UNIT_HEALTH")

local trail = hp.trail
check("every gauge carries XIV's orange and cyan trail", trail.look == ns.Trails.LOOKS.parameter
    and mp.trail.look == ns.Trails.LOOKS.parameter and tp.trail.look == ns.Trails.LOOKS.parameter)
health = 2000
unitEvent("UNIT_HEALTH")
check("a hit holds the lost part from the last HP", trail.top.value == 3000 and trail.loss.value == 1
    and trail.prev == 2000 and hp.value.fs.text == "2000")
unitEvent("UNIT_MAXHEALTH")
check("a new max HP drops it", trail.loss.value == 0 and trail.gain.value == 0)
health = 3000
unitEvent("UNIT_MAXHEALTH")

units[0][1] = 1400
unitEvent("UNIT_POWER_FREQUENT", "MANA")
check("spent mana holds in orange from the last MP", mp.trail.top.value == 1800 and mp.trail.loss.value == 1
    and mp.trail.prev == 1400 and mp.meter.value == 1400 and mp.meter.ease == 0)
units[0][1] = 1500
unitEvent("UNIT_POWER_FREQUENT", "COMBO_POINTS")
check("another power's change leaves the MP trail alone", mp.trail.prev == 1400 and mp.meter.value == 1500)
unitEvent("UNIT_MAXPOWER", "MANA")
check("a new max MP drops it", mp.trail.loss.value == 0 and mp.trail.prev == 1500)
units[0][1] = 1800
unitEvent("UNIT_MAXPOWER", "MANA")

XIVForeverDB.paramShields = true
XIVForeverDB.paramHeals = true
param.changed()
check("Shields show your absorbs past the fill, and the overflow line", hp.shield.value == 500 and hp.over.value == 500
    and hp.shieldFill.shown and hp.high.shown and hp.shield.points.TOPLEFT[1] == hp.meter.barTexture)
check("Incoming heals follow the shield", hp.heal.value == 300 and hp.healFill.shown
    and hp.heal.points.TOPLEFT[1] == hp.shield.barTexture)
check("the overflow line starts a gauge's width back from the fill's end", hp.over.points.TOPLEFT[1] == hp.meter.barTexture
    and hp.over.points.TOPLEFT[3] == -148)
check("only the HP gauge gets them", not mp.shieldFill.shown and not mp.healFill.shown)
absorb, incoming = nil, nil
unitEvent("UNIT_ABSORB_AMOUNT_CHANGED")
check("no absorbs reads as none", hp.shield.value == 0 and hp.heal.value == 0)
absorb, incoming = 500, 300
XIVForeverDB.paramShields = false
XIVForeverDB.paramHeals = false

XIVForeverDB.paramHpText = "percent"
param.changed()
check("HP as a percent", hp.value.fs.text == "75%")
XIVForeverDB.paramHpText = nil

spellCosts[116] = { { type = 0, cost = 300 } }
spellCosts[75] = {}
spellCosts[8936] = { { type = 0, cost = secret(250) } }
spellCosts[2457] = { { type = 0, cost = 400, requiredAuraID = 71, hasRequiredAura = false } }
check("spell costs and the regen light stay off, without cast events", holder.events.UNIT_SPELLCAST_START == nil
    and not mp.cost.shown and not mp.lit.shown)
XIVForeverDB.paramCost = true
XIVForeverDB.paramRegen = true
param.changed()
check("turning them on listens to your casts", holder.events.UNIT_SPELLCAST_START == "player"
    and holder.events.UNIT_SPELLCAST_SUCCEEDED == "player")
castEvent("UNIT_SPELLCAST_START", "Cast-1", 116)
check("a cast shades what it will spend at the end of the MP fill", mp.cost.shown and mp.cost.value == 300
    and mp.cost.max == 2400 and mp.cost.reverse and mp.cost.points.TOPRIGHT[1] == mp.meter.barTexture)
check("the shade is dark and see-through", mp.cost.barColor[4] == param.COST[4] and mp.cost.barColor[1] == 0)
check("a mana spell leaves TP alone", not tp.cost.shown)
castEvent("UNIT_SPELLCAST_SUCCEEDED", "Cast-2", 75)
check("another cast landing mid-cast keeps the shade", mp.cost.shown and not mp.lit.shown)
castEvent("UNIT_SPELLCAST_SUCCEEDED", "Cast-1", 116)
check("its own end clears it", not mp.cost.shown)
check("and spending mana starts the 5-second light across MP", mp.lit.shown and mp.timer.timer.d == param.regenTime
    and param.regenTime.start == now and param.regenTime.length == 5 and mp.timer.timer.direction == 0)
check("the light trails behind the moving end, added on", mp.lit.points.BOTTOMRIGHT[1] == mp.meter.barTexture)
run(3)
castEvent("UNIT_SPELLCAST_SUCCEEDED", "Cast-3", 116)
run(2.5)
check("another spell starts the light over", mp.lit.shown and param.regenTime.start == now - 2.5)
run(3)
check("then it goes when the 5 seconds are up", not mp.lit.shown)
castEvent("UNIT_SPELLCAST_SUCCEEDED", "Cast-4", 75)
check("a free spell starts no light", not mp.lit.shown)
castEvent("UNIT_SPELLCAST_START", "Cast-5", 8936)
check("a hidden cost passes straight through", mp.cost.shown and issecretvalue(mp.cost.value))
castEvent("UNIT_SPELLCAST_INTERRUPTED", secret("Cast-5"), 8936)
check("a hidden cast's end clears it too", not mp.cost.shown)
castEvent("UNIT_SPELLCAST_SUCCEEDED", "Cast-6", 8936)
check("and a hidden cost still counts as spending mana", mp.lit.shown)
run(5)
castEvent("UNIT_SPELLCAST_START", "Cast-7", 2457)
check("a cost that needs an aura you lack shows nothing", not mp.cost.shown)
castEvent("UNIT_SPELLCAST_START", "Cast-8", secret(116))
check("a hidden spell shows nothing", not mp.cost.shown)
castEvent("UNIT_SPELLCAST_STOP", "Cast-8", 116)
class, power, token = "WARRIOR", 1, "RAGE"
unitEvent("UNIT_DISPLAYPOWER")
spellCosts[1464] = { { type = 1, cost = 15 } }
castEvent("UNIT_SPELLCAST_START", "Cast-9", 1464)
check("a warrior's Slam shades its rage on TP", tp.cost.shown and tp.cost.value == 15 and tp.cost.max == 100
    and not mp.cost.shown)
castEvent("UNIT_SPELLCAST_SUCCEEDED", "Cast-9", 1464)
check("and spends no mana, so no light", not tp.cost.shown and not mp.lit.shown)
class, power, token = "MAGE", 0, "MANA"
unitEvent("UNIT_DISPLAYPOWER")
XIVForeverDB.paramCost = false
XIVForeverDB.paramRegen = false
param.changed()
check("off again, the cast events go", holder.events.UNIT_SPELLCAST_START == nil and holder.events.UNIT_HEALTH == "player")

local glider = live.glider
local function glideFor(seconds) glider.scripts.OnUpdate(glider, seconds) end

class, power, token = "WARRIOR", 1, "RAGE"
unitEvent("UNIT_DISPLAYPOWER")
glideFor(0.3)
check("a warrior sees HP then TP in the second slot", hp.frame.shown and tp.frame.shown and not mp.frame.shown
    and tp.frame.points.TOPLEFT[3] == 160 and tp.value.fs.text == "40" and tp.meter.max == 100)
units[1][1] = 25
unitEvent("UNIT_POWER_FREQUENT", "RAGE")
check("spent rage holds on TP the same way", tp.trail.top.value == 40 and tp.trail.loss.value == 1 and tp.trail.prev == 25
    and tp.meter.ease == 0)
units[1][1] = 40
unitEvent("UNIT_MAXPOWER", "RAGE")

class, power, token = "DRUID", 3, "ENERGY"
fire("UPDATE_SHAPESHIFT_FORM")
check("a druid in cat form sees HP, MP and TP, MP fading in", hp.frame.shown and mp.frame.shown and tp.frame.shown
    and mp.alpha == 0 and glider.shown and mp.frame.points.TOPLEFT[3] == 160 and tp.value.fs.text == "70"
    and mp.value.fs.text == "1800")
glideFor(0.15)
check("TP slides from the second slot to the third while the bar widens", near(mp.alpha, 0.5)
    and near(tp.frame.points.TOPLEFT[3], 240) and near(holder.width, 400))
glideFor(0.15)
check("and settles side by side", mp.alpha == 1 and tp.frame.points.TOPLEFT[3] == 320 and holder.width == 480
    and not glider.shown)

check("TP stays out of forms by default", ns.DEFAULTS.paramFormTP == "keep")
power, token = 0, "MANA"
fire("UPDATE_SHAPESHIFT_FORM")
glideFor(0.3)
check("so a druid in caster form keeps HP, MP and TP in place", tp.frame.shown and tp.alpha == 1
    and tp.frame.points.TOPLEFT[3] == 320 and holder.width == 480)
check("with the last form's energy on TP", tp.value.fs.text == "70" and param.powerType == 3 and param.token == "ENERGY")
power, token = 1, "RAGE"
fire("UPDATE_SHAPESHIFT_FORM")
power, token = 0, "MANA"
fire("UPDATE_SHAPESHIFT_FORM")
glideFor(0.3)
check("bear form leaves its rage there instead", tp.value.fs.text == "40" and param.token == "RAGE")
units[1][1] = 30
unitEvent("UNIT_POWER_FREQUENT", "RAGE")
check("and it keeps following that rage", tp.value.fs.text == "30" and tp.trail.prev == 30)
units[1][1] = 40
unitEvent("UNIT_MAXPOWER", "RAGE")

XIVForeverDB.paramFormTP = "fade"
param.changed()
check("Fade hides TP out of forms and keeps its space", not tp.frame.shown and mp.frame.points.TOPLEFT[3] == 160
    and holder.width == 480)
power, token = 3, "ENERGY"
fire("UPDATE_SHAPESHIFT_FORM")
check("shifting brings TP back in its own slot, from nothing", tp.frame.shown and tp.alpha == 0
    and tp.frame.points.TOPLEFT[3] == 320)
glideFor(0.15)
check("fading in where it stands", near(tp.alpha, 0.5) and tp.frame.points.TOPLEFT[3] == 320 and holder.width == 480)
glideFor(0.15)
power, token = 0, "MANA"
fire("UPDATE_SHAPESHIFT_FORM")
glideFor(0.15)
check("leaving the form fades it out again while nothing moves", tp.frame.shown and near(tp.alpha, 0.5)
    and mp.frame.points.TOPLEFT[3] == 160 and holder.width == 480)
glideFor(0.15)
check("until it's gone", not tp.frame.shown and tp.alpha == 0)

XIVForeverDB.paramFormTP = "center"
param.changed()
check("Fade and center sizes the bar to HP and MP", holder.width == 320 and not tp.frame.shown)
power, token = 3, "ENERGY"
fire("UPDATE_SHAPESHIFT_FORM")
glideFor(0.15)
check("a form widens it smoothly while TP fades in", near(holder.width, 400) and near(tp.alpha, 0.5))
glideFor(0.15)
power, token = 0, "MANA"
fire("UPDATE_SHAPESHIFT_FORM")
glideFor(0.15)
check("and caster form narrows it back", near(holder.width, 400) and near(tp.alpha, 0.5))
glideFor(0.15)
check("so HP and MP end centred", holder.width == 320 and not tp.frame.shown)
power, token = 3, "ENERGY"
fire("UPDATE_SHAPESHIFT_FORM")
glideFor(0.1)
power, token = 0, "MANA"
fire("UPDATE_SHAPESHIFT_FORM")
check("a quick shift back turns around from where it is", tp.frame.shown and tp.alpha > 0 and tp.alpha < 0.5)
glideFor(0.3)
check("without a jump", holder.width == 320 and not tp.frame.shown)
XIVForeverDB.paramFormTP = nil

power, token = 3, "ENERGY"
XIVForeverDB.paramFormMana = false
param.changed()
check("Mana in forms off leaves the form's own power", tp.frame.shown and not mp.frame.shown
    and tp.frame.points.TOPLEFT[3] == 160)
power, token = 0, "MANA"
fire("UPDATE_SHAPESHIFT_FORM")
glideFor(0.15)
check("and shifting crossfades TP into MP in the second slot", near(tp.alpha, 0.5) and near(mp.alpha, 0.5)
    and tp.frame.points.TOPLEFT[3] == 160 and mp.frame.points.TOPLEFT[3] == 160 and holder.width == 320)
glideFor(0.15)
check("leaving MP alone", mp.frame.shown and not tp.frame.shown)
XIVForeverDB.paramFormMana = nil
power, token = secret(0), secret("MANA")
param.changed()
check("a hidden power type reads by class", mp.frame.shown and tp.frame.shown and tp.value.fs.text == "70")
class, power, token = "MAGE", 0, "MANA"
param.changed()

XIVForeverDB.paramHpColor = "66b3ff"
param.changed()
local r, g, b = ns.Appearance.soften(ns.Appearance.color("66b3ff"))
check("a palette HP color tints the grey fill, softened", coordsAt(hp.fill, 104) and near(hp.fill.vertex[1], r)
    and near(hp.fill.vertex[2], g) and near(hp.fill.vertex[3], b))
XIVForeverDB.paramHpColor = "class"
param.changed()
local _, _, classFill = ns.Appearance.classTints("MAGE")
check("Class takes your class's color", coordsAt(hp.fill, 104) and near(hp.fill.vertex[1], classFill[1]))
XIVForeverDB.paramHpColor = nil

XIVForeverDB.paramPowerColors = "game"
class, power, token = "DRUID", 3, "ENERGY"
param.changed()
r, g, b = ns.Appearance.soften({ 0, 0, 1 })
check("Game colors give mana the game's blue", coordsAt(mp.fill, 104) and near(mp.fill.vertex[3], b))
r, g, b = ns.Appearance.soften({ 1, 1, 0 })
check("and energy its yellow", coordsAt(tp.fill, 104) and near(tp.fill.vertex[1], r) and near(tp.fill.vertex[2], g))
check("HP keeps its green", coordsAt(hp.fill, 56))
token = secret("ENERGY")
param.changed()
check("a hidden power token falls back to XIV orange", coordsAt(tp.fill, 88))
XIVForeverDB.paramPowerColors = nil
class, power, token = "MAGE", 0, "MANA"
param.changed()

XIVForeverDB.paramLength = 150
param.changed()
check("a longer gauge stretches every part", hp.frame.width == 240 and hp.meter.width == 228 and hp.shield.width == 228
    and hp.track.right.points.TOPRIGHT[1] == hp.frame and hp.track.right.points.TOPRIGHT[3] == -5
    and hp.border.right.points.TOPRIGHT[3] == -1 and hp.border.center.points.BOTTOMRIGHT[1] == hp.border.right)
check("and keeps the number centred", hp.value.fs.points.CENTER[3] == param.VALUE.x + 40)
check("the second gauge moves along", mp.frame.points.TOPLEFT[3] == 240 and holder.width == 480)
XIVForeverDB.paramLength = nil

XIVForeverDB.paramGap = 20
param.changed()
check("a gap spaces the gauges and keeps the pair centred", mp.frame.points.TOPLEFT[3] == 180 and holder.width == 340)
class, power, token = "DRUID", 3, "ENERGY"
param.changed()
check("a third gauge keeps the same gap", tp.frame.points.TOPLEFT[3] == 360)
class, power, token = "MAGE", 0, "MANA"
XIVForeverDB.paramGap = nil
param.changed()
check("no gap by default", mp.frame.points.TOPLEFT[3] == 160 and holder.width == 320)

check("the HP number stays cream by default", ns.DEFAULTS.paramShieldGold == false and not hp.gold.fs.shown
    and hp.shielded.value == 0 and mp.gold == nil)
XIVForeverDB.paramShieldGold = true
param.changed()
check("Gold HP with a shield draws a gold copy of the HP number in the same place", hp.gold.fs.shown
    and hp.gold.fs.text == "3000" and same(hp.gold.fs.color, param.SHIELD_TEXT.core)
    and hp.gold.fs.points.CENTER[3] == hp.value.fs.points.CENTER[3]
    and hp.gold.fs.points.CENTER[4] == hp.value.fs.points.CENTER[4])
check("a 0-to-1 bar fed the shield opens the gold copy's clip and closes the cream one's", hp.shielded.value == 500
    and hp.shielded.min == 0 and hp.shielded.max == 1)
absorb = secret(500)
unitEvent("UNIT_ABSORB_AMOUNT_CHANGED")
check("a hidden shield still drives it", issecretvalue(hp.shielded.value))
absorb = 0
unitEvent("UNIT_ABSORB_AMOUNT_CHANGED")
check("no shield, cream number", hp.shielded.value == 0)
absorb = 500
XIVForeverDB.paramHpText = "percent"
param.changed()
check("a percentage turns gold too", hp.gold.fs.text == "75%")
XIVForeverDB.paramHpText = nil
XIVForeverDB.paramShieldGold = nil
param.changed()
check("off, the gold copy goes", not hp.gold.fs.shown and hp.shielded.value == 0)

local fader = param.fader
local function fade(seconds)
    fader.scripts.OnUpdate(fader, seconds)
end
check("the bar doesn't fade by default", ns.DEFAULTS.paramFade == "never" and holder.alpha == 1)
XIVForeverDB.paramFade = "idle"
param.changed()
check("Out of fights fades it to 70% see-through", near(holder.alpha, 0.3) and not fader.shown)
fire("PLAYER_REGEN_DISABLED")
check("a fight brings it back at once", holder.alpha == 1 and not fader.shown)
fire("PLAYER_REGEN_ENABLED")
fade(param.FADE_TIME / 2)
check("leaving the fight fades it out over a moment", near(holder.alpha, 0.65) and fader.shown)
fade(param.FADE_TIME)
check("and settles at the faded transparency", near(holder.alpha, 0.3) and not fader.shown)
XIVForeverDB.paramAlpha = 40
param.changed()
check("the fade stacks on Transparency", near(holder.alpha, 0.6 * 0.3))
XIVForeverDB.paramAlpha = nil

XIVForeverDB.paramFade = "full"
param.changed()
check("At full HP and MP keeps the bar while either is down", holder.alpha == 1)
health = healthMax
unitEvent("UNIT_HEALTH")
fade(param.FADE_TIME)
check("full HP alone keeps it", holder.alpha == 1)
units[0][1] = 2400
unitEvent("UNIT_POWER_FREQUENT", "MANA")
fade(param.FADE_TIME / 2)
check("full HP and mana fade the whole bar together, over a moment", near(holder.alpha, 0.65))
fade(param.FADE_TIME)
check("down to the faded transparency", near(holder.alpha, 0.3) and not fader.shown)
health = 3000
unitEvent("UNIT_HEALTH")
check("losing HP brings it back at once, through the game's HP curve", holder.alpha == 1)
health = healthMax
unitEvent("UNIT_HEALTH")
fade(param.FADE_TIME)
check("HP topping off fades it again", near(holder.alpha, 0.3))
units[0][1] = 1800
unitEvent("UNIT_POWER_FREQUENT", "MANA")
fade(param.FADE_TIME)
check("spending mana brings it back", holder.alpha == 1)
units[0][1] = 2400
unitEvent("UNIT_POWER_FREQUENT", "MANA")
fade(param.FADE_TIME)
fire("PLAYER_REGEN_DISABLED")
check("a fight brings it back at once", holder.alpha == 1)
fire("PLAYER_REGEN_ENABLED")
fade(param.FADE_TIME)
check("and it fades again after the fight", near(holder.alpha, 0.3))
health = secret(4000)
unitEvent("UNIT_HEALTH")
fade(param.FADE_TIME)
check("hidden HP still fades it", near(holder.alpha, 0.3))
units[0][1] = secret(2400)
unitEvent("UNIT_POWER_FREQUENT", "MANA")
fade(param.FADE_TIME)
check("hidden mana changing brings it back", holder.alpha == 1)
local quiet = param.quiet
local function hush(seconds)
    now = now + seconds
    quiet.scripts.OnUpdate(quiet, seconds)
end
hush(param.MANA_QUIET - 0.5)
check("hidden mana still ticking keeps it shown", holder.alpha == 1 and quiet.shown)
unitEvent("UNIT_POWER_FREQUENT", "MANA")
hush(param.MANA_QUIET - 0.5)
check("each tick restarts the wait", holder.alpha == 1 and quiet.shown)
hush(0.5)
fade(param.FADE_TIME)
check("hidden mana gone quiet counts as full and fades the bar", near(holder.alpha, 0.3) and not quiet.shown)
unitEvent("UNIT_POWER_FREQUENT", "RAGE")
fade(param.FADE_TIME)
check("other power doesn't wake it", near(holder.alpha, 0.3))
spellCosts[133] = { { type = 0, cost = 50 } }
castEvent("UNIT_SPELLCAST_SUCCEEDED", "Cast-20", 133)
fade(param.FADE_TIME)
check("a spell that spends mana brings it back", holder.alpha == 1)
hush(param.REGEN)
check("and the five-second rule keeps it shown with no ticks", holder.alpha == 1 and quiet.shown)
hush(param.MANA_QUIET)
fade(param.FADE_TIME)
check("until the wait after the rule ends", near(holder.alpha, 0.3))
units[0][1] = 1800
class, power, token = "WARRIOR", 1, "RAGE"
health = healthMax
param.changed()
check("without mana, full HP is enough", near(holder.alpha, 0.3))
class, power, token = "MAGE", 0, "MANA"
units[0][1] = 2400
XIVForeverDB.paramFaded = 50
param.changed()
check("Faded transparency sets how far", near(holder.alpha, 0.5))
health = 3000
units[0][1] = 1800
XIVForeverDB.paramFaded = nil
XIVForeverDB.paramFade = nil
param.changed()
check("Off leaves it alone", holder.alpha == 1)

XIVForeverDB.paramLabels = false
XIVForeverDB.paramValues = false
param.changed()
check("labels and numbers turn off", not hp.label.fs.shown and not hp.label.rings[1].copies[1].shown and not hp.value.fs.shown)
XIVForeverDB.paramLabels = nil
XIVForeverDB.paramValues = nil
param.changed()

XIVForeverDB.paramScale = 150
XIVForeverDB.paramX = -100
XIVForeverDB.paramY = 300
XIVForeverDB.paramAlpha = 40
param.changed()
check("size, place and transparency follow the settings", holder.scale == 1.5 and near(holder.points.BOTTOM[3], -100 / 1.5)
    and near(holder.points.BOTTOM[4], 200) and near(holder.alpha, 0.6))
XIVForeverDB.paramScale = nil
XIVForeverDB.paramX = nil
XIVForeverDB.paramY = nil
XIVForeverDB.paramAlpha = nil

local stage = CreateFrame("Frame", "Stage", UIParent)
stage.width, stage.height = 788, 340
local before = #frames
local root, zoom = param.sample(stage)
local filter, shape = hp.filter, param.FILTER
local V = { TEXTURES = "Menu\\", GLYPH_FILES = { Letters = "ButtonsXbox", Shapes = "ButtonsPS" }, GLYPH_TEXTURE_W = 512,
    GLYPH_TEXTURE_H = 256, CELLS = { PAD3 = { 160, 40, 40, 40 } } }
local padStyle = "Letters"
ns.MenuView = V
ns.Pad = { style = function() return padStyle end }
local function cropIs(texture, x, y, w, h)
    local c = texture.coords
    return near(c[1], x / w) and near(c[2], (x + 40) / w) and near(c[3], y / h) and near(c[4], (y + 40) / h)
end
check("no target filter shows until the D-pad has one", not filter.icon.shown and not filter.text.fs.shown and not param.showsFilter())
param.setFilter("All", false, nil)
check("the filter sits over the HP gauge's left end: a sheathed sword and its name in capitals", filter.icon.shown
    and filter.text.fs.shown and filter.text.fs.text == "ALL" and filter.icon.texture == param.ATLAS
    and cropIs(filter.icon, 440, 0, 512, 128) and param.showsFilter())
check("where the original has it, behind the gauge's rim", filter.icon.points.TOPLEFT[1] == hp.frame
    and filter.icon.points.TOPLEFT[3] == shape.iconX and filter.icon.points.TOPLEFT[4] == shape.iconY
    and filter.icon.width == 20 and filter.icon.height == 20)
check("only the HP gauge has it", mp.filter == nil and tp.filter == nil)
param.setFilter("Enemies", true, nil)
check("a drawn sword for the weapon out", filter.text.fs.text == "ENEMIES" and cropIs(filter.icon, 392, 0, 512, 128))
param.setFilter("Party", true, "PAD3")
check("the button that picked it, in place of the sword", filter.icon.texture == "Menu\\ButtonsXbox"
    and cropIs(filter.icon, 160, 40, 512, 256))
padStyle = "Shapes"
param.setFilter("Party", false, "PAD3")
check("on a PlayStation pad, that pad's button", filter.icon.texture == "Menu\\ButtonsPS")
param.setFilter("Players", false, "F5")
check("a key with no art keeps the sword", filter.icon.texture == param.ATLAS and cropIs(filter.icon, 440, 0, 512, 128))
XIVForeverDB.paramFilter = false
param.changed()
check("the setting hides it", not filter.icon.shown and not filter.text.fs.shown and not param.showsFilter())
param.setFilter("All", false, nil)
check("and it stays hidden as the filter changes", not filter.icon.shown and not filter.text.fs.shown)
XIVForeverDB.paramFilter = nil
param.changed()
check("back on, it shows the filter it missed", filter.icon.shown and filter.text.fs.text == "ALL")
holder:Hide()
check("with the bar off, the filter isn't on screen", not param.showsFilter())
holder:Show()
root, zoom = param.sample(stage)
check("the side panel shows it too", param.panel.bar.gauges.hp.filter.text.fs.text == "ALL")
XIVForeverDB.nav = false
root, zoom = param.sample(stage)
check("but not with D-pad targeting off", not param.panel.bar.gauges.hp.filter.icon.shown)
XIVForeverDB.nav = nil
param.setFilter(nil)
root, zoom = param.sample(stage)
check("and with no filter yet it shows a sample", param.panel.bar.gauges.hp.filter.text.fs.text == "ALL"
    and not filter.icon.shown)
check("the side panel draws all three gauges", root and hp ~= param.panel.bar.gauges.hp
    and param.panel.bar.gauges.tp.frame.shown and zoom == 1)
check("with sample numbers", param.panel.bar.gauges.hp.value.fs.text == "4870"
    and param.panel.bar.gauges.mp.value.fs.text == "3410" and param.panel.bar.gauges.tp.value.fs.text == "60")
local made = #frames
param.sample(stage)
check("drawing it again makes no new frames", #frames == made and made > before)
XIVForeverDB.paramShields = true
param.changed()
param.sample(stage)
check("and follows the settings", param.panel.bar.gauges.hp.shield.value == 720
    and param.panel.bar.gauges.hp.shieldFill.shown)
XIVForeverDB.paramShields = false
local panelMp = param.panel.bar.gauges.mp
check("no spell cost or light in the panel while they're off", not panelMp.cost.shown and not panelMp.lit.shown)
XIVForeverDB.paramCost = true
XIVForeverDB.paramRegen = true
param.changed()
param.sample(stage)
check("the panel shows a sample spell cost and the light partway", panelMp.cost.shown
    and panelMp.cost.value == param.SAMPLE.cost and panelMp.lit.shown and panelMp.timer.value == param.SAMPLE.light)
check("while the live bar shows neither", not mp.cost.shown and not mp.lit.shown)
XIVForeverDB.paramCost = false
XIVForeverDB.paramRegen = false
param.changed()

combat = true
XIVForeverDB.paramBar = "game"
param.changed()
check("Default hides the bar at once", not holder.shown and next(holder.events) == nil)
check("but the player frame waits for the fight to end", player.parent == hidden)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("then comes back with the tray and your pet's frame", player.parent == UIParent and tray.parent == player
    and tray.scale == 1 and pet.parent == tray)
listedPet = true
ns.ParameterBar.placePet()
check("a listed pet hides its frame with the player frame up too", pet.parent == ns.hiddenParent)
listedPet = false
ns.ParameterBar.placePet()
check("and gives it back to the tray", pet.parent == tray)
check("and DaylightUI gets its frame back", released.player == 1)
check("nothing to preview while it's Default", param.sample(stage) == nil)
XIVForeverDB.paramBar = nil
param.changed()
check("switching back parks it again", holder.shown and player.parent == hidden and tray.parent == UIParent
    and standIns.player == 2)

local exp = ns.ExpBar
local bar = exp.live
local expHolder = _G.XIVForeverExpBar
check("the EXP bar shows under the HP bar", expHolder.shown and expHolder.points.BOTTOM[4] == 48.5
    and expHolder.width == exp.WIDTH)
check("with your class, level and EXP", bar.job.fs.text == "MAG" and bar.level.fs.text == "Lv12"
    and bar.exp.fs.text == "EXP 1,234/5,000")
check("the line runs from the class on", bar.level.fs.points.LEFT[1] == bar.job.fs
    and bar.exp.fs.points.LEFT[1] == bar.level.fs)
local W = exp.WIDTH
local inner = W - 2
check("the fill covers your share of the level between the end caps", near(bar.fill.width, 1234 / 5000 * inner)
    and bar.fill.shown and bar.fill.points.LEFT[3] == 1)
check("the rested bonus runs on from it", bar.rest.shown and near(bar.rest.points.LEFT[3], 1 + 1234 / 5000 * inner)
    and near(bar.rest.width, 800 / 5000 * inner))
local function railAt(col, row) return bar.track[(row - 1) * 5 + col].points end
check("the track's gold caps sit on the bar's ends", railAt(2, 2).TOPLEFT[3] == 0 and railAt(2, 2).BOTTOMRIGHT[3] == 1
    and railAt(4, 2).TOPLEFT[3] == W - 1 and railAt(4, 2).BOTTOMRIGHT[3] == W and railAt(1, 1).TOPLEFT[3] == -4
    and railAt(5, 5).BOTTOMRIGHT[3] == W + 4 and railAt(5, 5).BOTTOMRIGHT[4] == -exp.BAR_H - 4)
check("the default XP bars' manager goes under the hidden parent and keeps its bars",
    statusParent.parent == hidden and MainStatusTrackingBarContainer.parent == statusParent
    and SecondaryStatusTrackingBarContainer.parent == statusParent and standIns.xpbar == 1)

rested = 9000
fire("UPDATE_EXHAUSTION")
check("the rested bonus stops short of the end cap", near(bar.rest.width, (5000 - 1234) / 5000 * inner))
rested = nil
fire("UPDATE_EXHAUSTION")
check("no rested bonus, no teal", not bar.rest.shown)
rested = 800
XIVForeverDB.expRested = false
exp.changed()
check("Rested bonus off hides it", not bar.rest.shown)
XIVForeverDB.expRested = nil

check("finished quests don't show by default", ns.DEFAULTS.expQuests == false and not bar.quests.shown)
XIVForeverDB.expQuests = true
exp.changed()
check("Finished quests adds the EXP of quests ready to hand in", bar.quests.shown
    and near(bar.quests.points.LEFT[3], 1 + 1234 / 5000 * inner) and near(bar.quests.width, 600 / 5000 * inner))
check("in XIV's gold stretch", near(bar.quests.coords[1], exp.QUESTS.x / 512) and near(bar.quests.coords[3], 0))
check("and the rested bonus starts after it", near(bar.rest.points.LEFT[3], 1 + 1834 / 5000 * inner)
    and near(bar.rest.width, 800 / 5000 * inner))
questDone[12] = true
questWatch()
check("a quest you finish adds to it", near(bar.quests.width, 1500 / 5000 * inner))
questXP[12] = 9000
questWatch()
check("it stops at the bar's end, and the rested bonus with it", near(bar.quests.width, (5000 - 1234) / 5000 * inner)
    and not bar.rest.shown)
questDone[12], questXP[12] = nil, 900
XIVForeverDB.expQuests = nil
exp.changed()
questWatch()
check("off, the stretch goes", not bar.quests.shown and near(bar.rest.points.LEFT[3], 1 + 1234 / 5000 * inner))

local grower = exp.grower
local function grow(seconds)
    grower.scripts.OnUpdate(grower, seconds)
end
xp = 1500
fire("PLAYER_XP_UPDATE", "player")
check("EXP gains fill at once by default", ns.DEFAULTS.expGains == false and near(bar.fill.width, 1500 / 5000 * inner)
    and not bar.gain.shown)
xp = 1234
fire("PLAYER_XP_UPDATE", "player")
XIVForeverDB.expGains = true
exp.changed()
xp = 1500
fire("PLAYER_XP_UPDATE", "player")
check("EXP gains lights the gain first and holds the fill", near(bar.fill.width, 1234 / 5000 * inner)
    and bar.gain.shown and near(bar.gain.points.LEFT[3], 1 + 1234 / 5000 * inner)
    and near(bar.gain.width, 266 / 5000 * inner) and bar.exp.fs.text == "EXP 1,500/5,000")
check("in the white of XIV's fill", near(bar.gain.coords[3], exp.GAIN.y / 128))
check("the rested bonus starts at the new EXP", near(bar.rest.points.LEFT[3], 1 + 1500 / 5000 * inner))
grow(0.2)
check("it holds for a quarter second", near(bar.fill.width, 1234 / 5000 * inner))
grow(0.05 + 0.125)
check("then the fill grows into it", near(bar.fill.width, (1234 + 133) / 5000 * inner)
    and near(bar.gain.width, 133 / 5000 * inner))
xp = 1800
fire("PLAYER_XP_UPDATE", "player")
check("another gain while it grows joins the growth", near(bar.fill.width, (1234 + 133) / 5000 * inner)
    and near(bar.gain.width, (1800 - 1367) / 5000 * inner))
grow(0.25)
check("and it ends at the new EXP", near(bar.fill.width, 1800 / 5000 * inner) and not bar.gain.shown
    and not grower.shown)
xp = 300
fire("PLAYER_LEVEL_UP", 13)
check("a new level snaps", near(bar.fill.width, 300 / 5000 * inner) and not bar.gain.shown)
level = 13
xp = 100
fire("PLAYER_XP_UPDATE", "player")
check("so does EXP going down", near(bar.fill.width, 100 / 5000 * inner) and not bar.gain.shown)
level = 12
xp = 1234
XIVForeverDB.expGains = nil
exp.changed()

faction(72, "Stormwind", 5, 3000, 9000, 4000)
watched = 72
fire("PLAYER_ENTERING_WORLD")
factions[72].currentStanding = 4250
fire("UPDATE_FACTION")
check("reputation gains don't show by default", ns.DEFAULTS.expRepFlash == false and bar.exp.fs.text == "EXP 1,234/5,000")
XIVForeverDB.expRepFlash = true
exp.changed()
factions[72].currentStanding = 4500
fire("UPDATE_FACTION")
check("Reputation gains turns the bar to the faction", bar.job.fs.text == "Stormwind" and bar.level.fs.text == ""
    and bar.exp.fs.text == "Friendly 1,500/6,000" and near(bar.fill.width, 1500 / 6000 * inner))
r, g, b = ns.Appearance.soften({ 0, 0.6, 0.1 })
check("in the standing's color, on a grey fill", near(bar.fill.coords[3], exp.GREY.y / 128)
    and near(bar.fill.vertex[2], g) and not bar.rest.shown)
fire("PLAYER_XP_UPDATE", "player")
check("EXP from the same kill waits", bar.job.fs.text == "Stormwind")
run(exp.REP_HOLD)
check("after 4 seconds the EXP comes back", bar.exp.fs.text == "EXP 1,234/5,000" and bar.job.fs.text == "MAG"
    and near(bar.fill.coords[3], exp.FILL.y / 128) and bar.fill.vertex[1] == 1 and bar.rest.shown)
fire("UPDATE_FACTION")
check("no change, no flash", bar.job.fs.text == "MAG")
factions[72].currentStanding = 4400
fire("UPDATE_FACTION")
check("a loss doesn't show", bar.job.fs.text == "MAG")
faction(54, "Gnomeregan", 8, 42000, 42000, 42999)
fire("FACTION_STANDING_CHANGED", 54, 42999)
check("a gain with any faction shows it, Exalted as a full bar", bar.job.fs.text == "Gnomeregan"
    and bar.exp.fs.text == "Exalted" and near(bar.fill.width, inner))
run(exp.REP_HOLD / 2)
faction(54, "Gnomeregan", 8, 42000, 42000, 42990)
fire("FACTION_STANDING_CHANGED", 54, 42990)
run(exp.REP_HOLD / 2)
check("a later loss doesn't restart it", bar.job.fs.text == "MAG")
atMax = true
XIVForeverDB.expAtMax = "hide"
exp.changed()
faction(54, "Gnomeregan", 8, 42000, 42000, 42995)
fire("FACTION_STANDING_CHANGED", 54, 42995)
check("a hidden bar shows for the gain", expHolder.shown and bar.job.fs.text == "Gnomeregan")
run(exp.REP_HOLD)
check("and hides again", not expHolder.shown)
atMax = false
XIVForeverDB.expAtMax = nil
XIVForeverDB.expRepFlash = nil
exp.changed()

xp = 0
fire("PLAYER_LEVEL_UP", 13)
check("a level up shows the new level before the game's catches up", bar.level.fs.text == "Lv13" and not bar.fill.shown)
xp = 1234

atMax = true
fire("PLAYER_XP_UPDATE", "player")
check("at max level it reads EXP -/- with an empty bar", bar.exp.fs.text == "EXP -/-" and not bar.fill.shown
    and not bar.rest.shown and expHolder.shown)
XIVForeverDB.expAtMax = "hide"
exp.changed()
check("or hides when asked", not expHolder.shown)
XIVForeverDB.expAtMax = nil
atMax = false
exp.changed()

XIVForeverDB.expLength = 50
XIVForeverDB.expText = false
exp.changed()
check("length and text follow the settings", near(expHolder.width, W / 2) and railAt(4, 1).TOPLEFT[3] == W / 2 - 1
    and near(bar.fill.width, 1234 / 5000 * (W / 2 - 2)) and not bar.job.fs.shown and not bar.exp.rings[1].copies[1].shown)
XIVForeverDB.expLength = nil
XIVForeverDB.expText = nil
exp.changed()

local function whole(units, p) return math.abs(units * p - math.floor(units * p + 0.5)) < 1e-6 end
local function evenStrip(strip, on, p)
    local left, right = strip.left, strip.right
    local x, y = left.points.TOPLEFT[3], left.points.TOPLEFT[4]
    local wide = (left.coords[2] - left.coords[1]) * param.ATLAS_WIDTH * param.TEXEL
    local tall = (left.coords[4] - left.coords[3]) * param.ATLAS_HEIGHT * param.TEXEL
    return left.points.TOPLEFT[1] == on and whole(x, p) and whole(y, p) and right.points.TOPRIGHT[3] == -x
        and right.points.TOPRIGHT[4] == y and left.width == right.width and whole(left.width, p) and whole(left.height, p)
        and near(wide, left.width) and near(tall, left.height)
end
XIVForeverDB.paramGap = 7
for _, tall in ipairs({ 800, 900, 921.6, 1080, 1152, 1440 }) do
    high = tall
    holder.left, holder.top = 100.3, 200.7
    param.layout()
    exp.layout()
    exp.changed()
    local p, even = tall / 768, true
    for _, gauge in ipairs({ hp, mp }) do
        local margin = gauge.meter.points.TOPLEFT[3]
        even = even and whole(gauge.frame.width, p) and evenStrip(gauge.track, gauge.frame, p)
            and evenStrip(gauge.border, gauge.frame, p) and near(gauge.meter.width, gauge.frame.width - 2 * margin)
            and whole(margin, p) and whole(gauge.meter.height, p) and whole(gauge.high.height, p)
            and gauge.shield.width == gauge.meter.width and gauge.cost.height == gauge.meter.height
            and whole(gauge.frame.points.TOPLEFT[3], p)
    end
    check(("at %.2f pixels to a unit the HP and MP bars keep even margins on whole pixels"):format(p), even)
    local x = holder.points[next(holder.points)][3] - ns.setting("paramX")
    check("and sit on one", whole(100.3 + x, p) and math.abs(x * p) <= 0.5)

    local line, wide, deep = bar.line, expHolder.width, expHolder.height
    local rails = whole(line, p) and line * p > 0.99 and whole(wide, p) and whole(deep, p)
    for i, piece in ipairs(bar.track) do
        local mirror = bar.track[#bar.track + 1 - i].points
        rails = rails and near(piece.points.TOPLEFT[3], wide - mirror.BOTTOMRIGHT[3])
            and near(-piece.points.TOPLEFT[4], deep + mirror.BOTTOMRIGHT[4])
    end
    check("the EXP bar's rails and caps are as thick on both sides", rails
        and near(railAt(3, 2).TOPLEFT[4] - railAt(3, 2).BOTTOMRIGHT[4], line)
        and near(railAt(3, 4).TOPLEFT[4] - railAt(3, 4).BOTTOMRIGHT[4], line)
        and near(railAt(2, 3).BOTTOMRIGHT[3] - railAt(2, 3).TOPLEFT[3], line)
        and bar.fill.height == deep and bar.fill.points.LEFT[3] == line)
end
high = 768
XIVForeverDB.paramGap = nil
holder.left, holder.top = nil, nil
param.changed()
exp.changed()

root, zoom = exp.sample(stage)
check("the side panel draws a sample EXP bar", root and exp.panel.bar.exp.fs.text == "EXP 12,345/30,000"
    and exp.panel.bar.level.fs.text == "Lv24" and exp.panel.bar.rest.shown and zoom >= 1)

XIVForeverDB.expBar = "game"
exp.changed()
check("Default hides it and gives the XP bars back", not expHolder.shown
    and statusParent.parent == UIParent and released.xpbar == 1)
check("nothing to preview", exp.sample(stage) == nil)
XIVForeverDB.expBar = nil
exp.changed()

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
