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
    function o:SetScale(s) self.scale = s end
    function o:GetEffectiveScale() return self.scale end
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
UIParent = newObject("Frame", "UIParent")
function UIParent:GetHeight() return 1080 end
GetTime = function() return now end
InCombatLockdown = function() return combat end
securecallfunction = function(fn, ...) return fn(...) end
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
Enum = { StatusBarInterpolation = { Immediate = 0, ExponentialEaseOut = 1 },
    StatusBarTimerDirection = { ElapsedTime = 0, RemainingTime = 1 } }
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
UnitHealthPercent = function(_, _, curve) assert(curve == 100) return 75 end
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

local player = newObject("Button", "PlayerFrame", UIParent)
PlayerFrame = player
local pet = newObject("Button", "PetFrame", player)
PetFrame = pet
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

load("Core.lua")
ns.loadFont = function() return true end
ns.watchFonts = function() end
load("Appearance.lua")
load("Layout.lua")
load("GlowText.lua")
load("ParameterBar.lua")
load("ExpBar.lua")
ns.TargetBar = { align = function() end }

local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end
local param = ns.ParameterBar
local live = param.live
local holder = _G.XIVForeverParameterBar
local function unitEvent(e) holder.scripts.OnEvent(holder, e, "player") end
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
    and mp.meter.max == 2400 and mp.meter.value == 1800 and hp.meter.ease == 1)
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
check("and your pet's frame stays out", pet.parent == UIParent)
check("DaylightUI's player frame stands aside", standIns.player == 1)

health = secret(2500)
unitEvent("UNIT_HEALTH")
check("hidden health passes straight through", issecretvalue(hp.meter.value) and hp.value.fs.text == "secret")
health = 3000
unitEvent("UNIT_HEALTH")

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

class, power, token = "WARRIOR", 1, "RAGE"
unitEvent("UNIT_DISPLAYPOWER")
check("a warrior sees HP then TP in the second slot", hp.frame.shown and tp.frame.shown and not mp.frame.shown
    and tp.frame.points.TOPLEFT[3] == 160 and tp.value.fs.text == "40" and tp.meter.max == 100)

class, power, token = "DRUID", 3, "ENERGY"
fire("UPDATE_SHAPESHIFT_FORM")
check("a druid in cat form sees HP, MP and TP", hp.frame.shown and mp.frame.shown and tp.frame.shown
    and mp.frame.points.TOPLEFT[3] == 160 and tp.frame.points.TOPLEFT[3] == 320 and tp.value.fs.text == "70"
    and mp.value.fs.text == "1800")
XIVForeverDB.paramFormMana = false
param.changed()
check("Mana in forms off leaves the form's own power", tp.frame.shown and not mp.frame.shown
    and tp.frame.points.TOPLEFT[3] == 160)
XIVForeverDB.paramFormMana = nil
power, token = secret(0), secret("MANA")
param.changed()
check("a hidden power type reads by class", mp.frame.shown and not tp.frame.shown)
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
    and hp.track.center.width == (300 - 16) / 2 + 80 and hp.border.center.width == (316 - 48) / 2 + 80)
check("and keeps the number centred", hp.value.fs.points.CENTER[3] == param.VALUE.x + 40)
check("the second gauge moves along", mp.frame.points.TOPLEFT[3] == 240 and holder.width == 480)
XIVForeverDB.paramLength = nil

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
check("then comes back with your pet's frame", player.parent == UIParent and pet.parent == player)
check("and DaylightUI gets its frame back", released.player == 1)
check("nothing to preview while it's Default", param.sample(stage) == nil)
XIVForeverDB.paramBar = nil
param.changed()
check("switching back parks it again", holder.shown and player.parent == hidden and standIns.player == 2)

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
check("the track's gold caps sit on the bar's ends", near(bar.track.width, W - 2)
    and near(bar.track.height, exp.TRACK.h / 2))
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
check("length and text follow the settings", near(expHolder.width, W / 2) and near(bar.track.width, W / 2 - 2)
    and near(bar.fill.width, 1234 / 5000 * (W / 2 - 2)) and not bar.job.fs.shown and not bar.exp.rings[1].copies[1].shown)
XIVForeverDB.expLength = nil
XIVForeverDB.expText = nil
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
