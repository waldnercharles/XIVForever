local dir = arg[1]
local failed = false
local now = 100
local timers = {}
local class = "ROGUE"
local powerToken = "ENERGY"
local points = 0
local targetPlate = nil
local targetOn, paramOn = true, true
local valueRight = false
local layouts = 0
local played = {}

GetTime = function() return now end
PlaySoundFile = function(path, channel) played[#played + 1] = { path = path, channel = channel } end
UnitClass = function() return class:lower(), class end
UnitPowerType = function() return 3, powerToken end
GetComboPoints = function(unit, target)
    assert(unit == "player" and target == "target")
    return points
end
securecallfunction = function(fn, ...) return fn(...) end
C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end }
C_NamePlate = { GetNamePlateForUnit = function(unit)
    if unit == "target" then
        return targetPlate
    end
    return nil
end }
UnitIsUnit = function(a, b) return a == "nameplate1" and b == "target" and targetPlate ~= nil end

local regions = 0
local function newObject()
    local o = { shown = true, points = {}, scripts = {}, hooks = {}, scale = 1, alpha = 1, events = {} }
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:SetShown(v) self.shown = v and true or false end
    function o:IsShown() return self.shown end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:SetHeight(h) self.height = h end
    function o:SetWidth(w) self.width = w end
    function o:SetDesaturated(v) self.desaturated = v end
    function o:SetAllPoints(rel) self.points = { ALL = { rel = rel } } end
    function o:IsVisible() return self.shown and (self.parent == nil or self.parent:IsVisible()) end
    function o:SetColorTexture(r, g, b) self.color = { r, g, b } end
    function o:GetWidth() return self.width or 0 end
    function o:GetHeight() return self.height or 0 end
    function o:SetScale(v) self.scale = v end
    function o:GetEffectiveScale() return self.scale end
    function o:SetAlpha(v) self.alpha = v end
    function o:ClearAllPoints() self.points = {} end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel = rel, relPoint = relPoint, x = x, y = y } end
    function o:SetFrameStrata() end
    function o:EnableMouse() end
    function o:SetParent(p) self.parent = p end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:SetVertexColor(r, g, b) self.color = { r, g, b } end
    function o:SetBlendMode(mode) self.blend = mode end
    function o:CreateTexture(_, layer, _, sublevel)
        regions = regions + 1
        local t = newObject()
        t.layer, t.sublevel = layer, sublevel
        return t
    end
    function o:RegisterEvent() end
    function o:RegisterUnitEvent(event, unit) self.events[event] = unit end
    function o:UnregisterAllEvents() self.events = {} end
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:HookScript(k, fn) self.hooks[#self.hooks + 1] = { k = k, fn = fn } end
    return o
end
local frames = {}
CreateFrame = function(_, name, parent)
    local o = newObject()
    o.parent = parent
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject()
function UIParent:GetHeight() return 1080 end
function UIParent:GetWidth() return 1920 end
NamePlateDriverFrame = newObject()

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end
GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
load("Layout.lua")
ns.SOUND_BY_KEY = { gaugeChime = { key = "gaugeChime" }, lbCharged = { key = "lbCharged" } }
ns.soundPath = function(sound) return sound.key end

local barHolder, barGauge = newObject(), newObject()
barGauge:SetSize(434, 7)
local function rgb(r, g, b) return { r / 255, g / 255, b / 255 } end
GetPhysicalScreenSize = function() return 1365, 768 end
ns.TargetBar = { SLOT = { y = 12 }, BAR = { h = 7 }, shows = function() return targetOn end,
    SHADE = { { 1, 0.35 }, { 2, 0.18 } },
    KINDS = { passive = { fill = rgb(255, 238, 150), track = rgb(64, 52, 12), outline = rgb(236, 214, 118),
        shade = rgb(60, 46, 10) } },
    snap = function(fit, units) return math.floor(units * fit.p + 0.5) / fit.p end,
    inset = function(region, frame, by)
        region:SetPoint("TOPLEFT", frame, "TOPLEFT", by, -by)
        region:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -by, by)
    end,
    newEdges = function(frame, layer)
        return { top = frame:CreateTexture(nil, layer), bottom = frame:CreateTexture(nil, layer),
            left = frame:CreateTexture(nil, layer), right = frame:CreateTexture(nil, layer) }
    end,
    fitEdges = function(edges, _, line)
        edges.top:SetHeight(line)
        edges.left:SetWidth(line)
    end,
    layout = function() layouts = layouts + 1 end,
    target = { holder = barHolder, gauge = { frame = barGauge }, drop = 0 } }
local tp = { frame = newObject(), label = { fs = newObject() } }
ns.ParameterBar = { live = { gauges = { tp = tp } }, shows = function() return paramOn end,
    valueRight = function(on) valueRight = on end }
local plate = newObject()
local view = { unit = "nameplate1", root = newObject(), bar = { frame = newObject() } }
view.bar.frame:SetSize(120, 6)
local hung, hangs = {}, 0
ns.Nameplates = { on = true, hang = function(v, depth) hung[v], hangs = depth, hangs + 1 end, views = { [plate] = view }, ART = "NamePlate", ART_SIZE = { w = 512, h = 256 }, HR = 0.5,
    FRAME = { x = 3, y = 1, w = 258, h = 30, inset = 9 }, TRACK = { 0.2, 0.2, 0.2, 0.75 }, BAR = { w = 120, h = 6 },
    COLORS = { unengaged = { core = rgb(255, 247, 175), frame = rgb(150, 120, 14) } } }
load("JobGauge.lua")

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function fire(event, ...) for _, fn in ipairs(ns.handlers[event] or {}) do fn(event, ...) end end
local function run(seconds)
    now = now + seconds
    local keep = {}
    for _, t in ipairs(timers) do
        if t.at <= now then t.fn() else keep[#keep + 1] = t end
    end
    timers = keep
end
local function near(a, b) return math.abs(a - b) < 0.001 end
local function partAt(texture, name, part)
    local P, J = part or ns.JobGauge.PARTS[name], ns.JobGauge
    return near(texture.coords[1], P.x / J.ATLAS_WIDTH) and near(texture.coords[3], P.y / J.ATLAS_HEIGHT)
end
local function lit(set)
    local n = 0
    for _, pip in ipairs(set.pips) do
        if pip.lit.shown then n = n + 1 end
    end
    return n
end

local listener
for _, f in ipairs(frames) do
    if f.scripts.OnEvent and f ~= frames[1] then listener = f end
end
local function power(kind)
    listener.scripts.OnEvent(listener, "UNIT_POWER_FREQUENT", "player", kind)
end
local function display()
    listener.scripts.OnEvent(listener, "UNIT_DISPLAYPOWER", "player")
end
local function driverStep()
    for _, f in ipairs(frames) do
        if f.scripts.OnUpdate then f.scripts.OnUpdate(f, 0) end
    end
end

XIVForeverDB = { comboBar = true, comboPlateLook = "circle" }
fire("ADDON_LOADED", "XIVForever")
local J = ns.JobGauge
local holder, main, rows = _G.XIVForeverJobGauge, J.main, J.rows

check("the old Limit Break bar switch becomes each spot's Look, keeping a Look already picked",
    XIVForeverDB.comboBar == nil and XIVForeverDB.comboTargetLook == "limit" and XIVForeverDB.comboPlateLook == "circle")
XIVForeverDB.comboTargetLook, XIVForeverDB.comboPlateLook = nil, nil
ns.JobGauge.changed()

check("a rogue sees the job gauge", holder.shown)
check("Ninja's by class: the purple swirl's art, dark with no points", partAt(main.back, "ninjaDark") and main.back.shown
    and not main.top.shown)
check("five dark kunai and none lit", lit(main) == 0 and main.pips[5].empty.shown and partAt(main.pips[1].empty, "kunaiDark"))
check("at FFXIV's size: 262 by 187 half-texels", near(holder.width, 131) and near(holder.height, 93.5))
check("placed right of center, as FFXIV's default", holder.points.CENTER.relPoint == "CENTER"
    and holder.points.CENTER.x == 500 and holder.points.CENTER.y == 200)
check("listening to the player's power only", listener.events.UNIT_POWER_FREQUENT == "player"
    and listener.events.UNIT_DISPLAYPOWER == "player")

points = 3
power("ENERGY")
check("energy ticks don't redraw it", lit(main) == 0)
power("COMBO_POINTS")
check("three points light three kunai", lit(main) == 3 and not main.pips[3].empty.shown and main.pips[4].empty.shown)
check("and the swirl turns purple", partAt(main.back, "ninjaSwirl"))
local kunai, spot = main.pips[3], J.LOOKS.ninja.spots[3]
local function at(pip, dx, dy)
    local c = pip.lit.points.CENTER
    return near(c.x, (spot[1] + dx) / 2) and near(c.y, -(spot[2] + dy) / 2)
end
check("a new kunai slides in from up and right, faint", at(kunai, 7, -19) and near(kunai.lit.alpha, 0.25))
check("with no white flash on Ninja", not kunai.flash.shown and not main.pips[1].flash.shown)
check("and a lilac light sweeps the swirl, added", main.sweep[1].shown and main.sweep[18].shown
    and main.sweep[1].blend == "ADD" and near(main.sweep[1].color[1], 133 / 255) and main.sweep[1].layer == "BORDER")
check("each slice cut from the atlas", partAt(main.sweep[5], nil, J.SWEEP_SLICES[5]))
now = now + 0.045
driverStep()
check("halfway in at 0.045 s", at(kunai, 3.5, -9.5) and near(kunai.lit.alpha, 0.625))
now = now + 0.005
driverStep()
check("the sweep leads clockwise from the top left", near(main.sweep[1].alpha, 0.85) and near(main.sweep[3].alpha, 0.6)
    and main.sweep[4].alpha == 0)
now = now + 0.05
driverStep()
check("at rest by 0.09 s", at(kunai, 0, 0) and near(kunai.lit.alpha, 1))
check("left to right, high and low", near(main.pips[1].lit.points.CENTER.x, 21) and near(main.pips[2].lit.points.CENTER.y, -50.5))
check("lit kunai pulse faintly together", main.pips[1].shine.shown and main.pips[3].shine.shown and not main.pips[4].shine.shown
    and main.pips[1].shine.blend == "ADD" and partAt(main.pips[1].shine, "kunai") and J.effects[main.loop] ~= nil)
now = now + 0.4
driverStep()
check("the sweep is gone by 0.5 s", not main.sweep[1].shown and not main.sweep[18].shown and J.effects[main.sweeping] == nil)
check("and the pulse peaks each second", near(main.pips[1].shine.alpha, 0.067))
points = 1
power("COMBO_POINTS")
check("a spent kunai stays to slide out", kunai.lit.shown and kunai.empty.shown and kunai.empty.alpha == 0 and lit(main) == 3)
now = now + 0.025
driverStep()
check("down and left, fading in 0.05 s", at(kunai, -6.5, 6) and near(kunai.lit.alpha, 0.5)
    and near(kunai.empty.alpha, 0.15))
now = now + 0.2
driverStep()
check("its dark kunai back by 0.22 s", not kunai.lit.shown and near(kunai.empty.alpha, 1) and lit(main) == 1)
check("a spend doesn't sweep", not main.sweep[1].shown)

points = 0
targetPlate = nil
fire("PLAYER_TARGET_CHANGED")
check("a new target reads its own points", lit(main) == 0 and partAt(main.back, "ninjaDark"))

XIVForeverDB.jobGaugeStyle = "monk"
ns.JobGauge.changed()
check("Monk's chakra on choice", partAt(main.back, "monkFrame") and main.top.shown and partAt(main.top, "monkClasp")
    and near(holder.width, 164))
points = 2
fire("PLAYER_TARGET_CHANGED")
check("orbs fill from the top, clockwise", main.pips[1].lit.shown and main.pips[2].lit.shown and not main.pips[3].lit.shown
    and near(main.pips[1].lit.points.CENTER.x, 96.75) and near(main.pips[2].lit.points.CENTER.x, 123.25))
check("Monk's sockets are in the frame, so no empty art", not main.pips[3].empty.shown)
check("another target's points don't flash", not main.pips[1].flash.shown)
local orb = main.pips[3]
points = 3
power("COMBO_POINTS")
check("a new orb flashes white: the orb drawn again, grey and added", orb.flash.shown and orb.flash.desaturated
    and orb.flash.blend == "ADD" and partAt(orb.flash, "monkOrb") and orb.flash.alpha == 0 and orb.lit.alpha == 0)
check("a streak through its centre", orb.streak.shown and partAt(orb.streak, "monkStreak")
    and orb.streak.points.CENTER.x == orb.lit.points.CENTER.x)
check("and the frame warms", main.wash.shown and main.wash.blend == "ADD" and partAt(main.wash, "monkFrame")
    and near(main.wash.color[1], 0.41))
now = now + 0.05
driverStep()
check("lit and white by 0.05 s", near(orb.lit.alpha, 1) and near(orb.flash.alpha, 1)
    and near(orb.streak.width, 127 / 2 * 1.3) and near(main.wash.alpha, 0.17 + 0.39 * 0.017 / 0.05))
check("one orb short of 5: no bloom and no pulse", not main.bloom[1].shown and J.effects[main.loop] == nil
    and not orb.shine.shown)
now = now + 0.26
driverStep()
check("all gone by 0.3 s", not orb.flash.shown and not orb.streak.shown and not main.wash.shown and orb.lit.shown)
points = 5
power("COMBO_POINTS")
check("at 5 the whole cluster blooms white, three layers deep", #main.bloom == 3 and main.bloom[3].shown
    and partAt(main.bloom[1], "monkBloom") and main.bloom[1].blend == "ADD" and near(main.bloom[2].width, 162)
    and near(main.bloom[3].points.CENTER.x, 82.5) and near(main.bloom[1].points.CENTER.y, -60.5))
check("and all five orbs pulse", main.pips[1].shine.shown and main.pips[5].shine.shown and J.effects[main.loop] ~= nil
    and near(main.pips[1].shine.color[3], 0.53))
now = now + 0.1
driverStep()
check("the bloom peaks at 0.1 s", near(main.bloom[1].alpha, 1) and near(main.bloom[3].alpha, 1))
now = now + 0.2
driverStep()
check("and goes by 0.25 s, the pulse rising", not main.bloom[1].shown and not main.bloom[3].shown and near(main.pips[1].shine.alpha, 0.35 + 0.65 * 0.3 / 0.45))
points = 0
power("COMBO_POINTS")
check("spent orbs stay to fade, a gold glint round them", orb.lit.shown and orb.burst.shown and partAt(orb.burst, "monkGlow")
    and orb.burst.layer == "BORDER" and near(orb.burst.alpha, 1) and not orb.shine.shown)
now = now + 0.05
driverStep()
check("turning orange as they fade", near(orb.lit.alpha, 0.6) and near(orb.lit.color[2], 1 + (170 / 255 - 1) * 0.05 / 0.14)
    and near(orb.burst.alpha, 0))
now = now + 0.1
driverStep()
check("dark by 0.14 s, the pulse stopped", not orb.lit.shown and not orb.burst.shown and J.effects[main.loop] == nil)
points = 2
fire("PLAYER_TARGET_CHANGED")

XIVForeverDB.jobGaugeMode = "simple"
ns.JobGauge.changed()
check("simple Monk: gold chevrons", partAt(main.pips[1].base, "chevronFrame") and main.pips[1].base.shown
    and partAt(main.pips[1].lit, "chevronGlow") and not main.back.shown and not main.top.shown)
check("lit in Monk's yellow", near(main.pips[1].lit.color[3], 150 / 255) and lit(main) == 2)
check("a new look doesn't animate", not main.pips[1].burst.shown and near(main.pips[1].lit.width, 32))
check("a row of five at a 19 pitch", near(main.pips[2].lit.points.CENTER.x - main.pips[1].lit.points.CENTER.x, 19)
    and near(holder.width, 108) and near(holder.height, 32))
local pip = main.pips[3]
points = 3
power("COMBO_POINTS")
check("a new pip shrinks in from twice its size", near(pip.lit.width, 64) and near(pip.lit.alpha, 0.16) and not pip.flash.shown)
now = now + 0.05
driverStep()
check("halfway at 0.05 s", near(pip.lit.width, 48) and near(pip.lit.alpha, 0.58))
now = now + 0.06
driverStep()
check("in place by 0.1 s", near(pip.lit.width, 32) and near(pip.lit.alpha, 1))
check("no pulse short of 5", J.effects[main.loop] == nil and not pip.shine.shown)
points = 5
power("COMBO_POINTS")
check("a full row pulses white", main.pips[5].shine.shown and main.pips[5].shine.blend == "ADD"
    and near(main.pips[5].shine.color[2], 1) and J.effects[main.loop] ~= nil)
now = now + 0.12
driverStep()
check("rising to its peak at 0.12 s", near(main.pips[1].shine.alpha, 0.18))
points = 2
power("COMBO_POINTS")
check("a spent pip goes at once, its glow bursting out behind the frame", not pip.lit.shown and pip.burst.shown
    and partAt(pip.burst, "chevronGlow") and pip.burst.layer == "BORDER" and pip.burst.sublevel == -1
    and near(pip.burst.width, 32) and near(pip.burst.color[3], 150 / 255) and not pip.shine.shown)
now = now + 0.067
driverStep()
check("growing as it fades", near(pip.burst.width, 56) and near(pip.burst.alpha, 0.66))
now = now + 0.11
driverStep()
check("gone by 0.17 s, the pulse stopped", not pip.burst.shown and J.effects[main.loop] == nil and lit(main) == 2)
XIVForeverDB.jobGaugeStyle = nil
ns.JobGauge.changed()
check("simple Ninja: purple diamonds", partAt(main.pips[1].base, "diamondFrame")
    and near(main.pips[1].lit.color[1], 226 / 255))
XIVForeverDB.jobGaugePips = "circle"
ns.JobGauge.changed()
check("XIV+ circles: gold rings holding glass orbs", partAt(main.pips[1].base, "circleFrame")
    and partAt(main.pips[1].lit, "circleGlow") and partAt(main.pips[1].burst, "circleFlash"))
check("in Ninja's purple", near(main.pips[1].lit.color[1], 226 / 255) and near(main.pips[1].burst.color[2], 158 / 255))
check("a ring apart, so they never overlap", near(main.pips[2].lit.points.CENTER.x - main.pips[1].lit.points.CENTER.x, 21)
    and near(holder.width, 116))
XIVForeverDB.jobGaugeStyle = "monk"
ns.JobGauge.changed()
check("in Monk's yellow with Monk's style", partAt(main.pips[1].base, "circleFrame")
    and near(main.pips[1].lit.color[3], 150 / 255))
XIVForeverDB.jobGaugePips = "diamond"
ns.JobGauge.changed()
check("any shape takes the style's color", partAt(main.pips[1].base, "diamondFrame")
    and near(main.pips[1].lit.color[3], 150 / 255))
XIVForeverDB.jobGaugeStyle, XIVForeverDB.jobGaugePips = nil, nil
XIVForeverDB.jobGaugeMode = nil

XIVForeverDB.jobGaugeScale = 150
XIVForeverDB.jobGaugeAlpha = 40
ns.JobGauge.changed()
check("Element Size and Transparency", near(holder.scale, 1.5) and near(holder.alpha, 0.6))
XIVForeverDB.jobGaugeScale, XIVForeverDB.jobGaugeAlpha = nil, nil

XIVForeverDB.comboTarget = true
local before = layouts
ns.JobGauge.changed()
local row = rows.target
check("XIV+ pips under the target bar", row.frame.shown and row.frame.parent == barHolder
    and row.frame.points.TOPLEFT.rel == barGauge and row.frame.points.TOPLEFT.relPoint == "BOTTOMLEFT"
    and near(row.frame.scale, 0.6))
check("in the style's simple pips", partAt(row.pips[1].base, "diamondFrame") and lit(row) == 2)
check("the statuses move down past them", ns.TargetBar.target.drop > 0 and layouts == before + 1)
local drop = ns.TargetBar.target.drop
check("by the row and a gap each side", near(drop, 2 * J.GAP + (54 - 11) / 2 * 0.6 - 5))
ns.JobGauge.changed()
check("the same drop doesn't lay the bar out again", layouts == before + 1)
XIVForeverDB.comboTargetSize = 100
ns.JobGauge.changed()
check("Pip size sets the row's scale and the drop", near(row.frame.scale, 1)
    and near(ns.TargetBar.target.drop, 2 * J.GAP + (54 - 11) / 2 - 5) and layouts == before + 2)
XIVForeverDB.comboTargetSize = nil
XIVForeverDB.jobGaugePips = "circle"
ns.JobGauge.changed()
check("the rows follow Pips while the gauge stays normal", partAt(row.pips[1].base, "circleFrame")
    and partAt(main.back, "ninjaSwirl") and near(row.pips[1].lit.color[1], 226 / 255))
XIVForeverDB.jobGaugePips = nil
ns.JobGauge.changed()
targetOn = false
ns.JobGauge.changed()
check("with the target bar off, no row and no drop", not row.frame.shown and ns.TargetBar.target.drop == 0)
targetOn = true
XIVForeverDB.comboTarget = nil
ns.JobGauge.changed()

XIVForeverDB.comboPlate = true
ns.JobGauge.changed()
check("no target plate, no plate row", not rows.plate.frame.shown)
targetPlate = plate
fire("PLAYER_TARGET_CHANGED")
check("XIV+ pips under the target's HP gauge, fading and hiding with it", rows.plate.frame.shown
    and rows.plate.frame.parent == view.bar.frame
    and rows.plate.frame.points.TOP.rel == view.bar.frame and rows.plate.frame.points.TOP.relPoint == "BOTTOM"
    and near(rows.plate.frame.scale, 0.5))
local seen = (54 - 11) / 2
check("the plate's cast bar moves down past the pips and their gap", near(hung[view], J.GAP + seen * 0.5))
XIVForeverDB.comboPlateSize = 80
ns.JobGauge.changed()
check("the plate row at its own Pip size", near(rows.plate.frame.scale, 0.8))
check("and the cast bar drops with bigger pips", near(hung[view], J.GAP + seen * 0.8))
XIVForeverDB.comboPlateSize = nil
ns.JobGauge.changed()
check("centered on the diamonds' drawn edges, not their cells", near(rows.plate.frame.points.TOP.x, (5.5 - 6) / 2))
XIVForeverDB.comboPlateAlign = "left"
ns.JobGauge.changed()
local anchor = rows.plate.frame.points.TOPLEFT
check("Left: the first diamond's edge on the gauge's left end", anchor and anchor.rel == view.bar.frame
    and anchor.relPoint == "BOTTOMLEFT" and near(anchor.x, -6))
XIVForeverDB.comboPlateAlign = "right"
ns.JobGauge.changed()
anchor = rows.plate.frame.points.TOPRIGHT
check("Right: the last diamond's edge on the gauge's right end", anchor and anchor.rel == view.bar.frame
    and anchor.relPoint == "BOTTOMRIGHT" and near(anchor.x, 5.5) and not rows.plate.frame.points.TOP)
XIVForeverDB.comboPlateAlign = nil
targetPlate = nil
fire("PLAYER_TARGET_CHANGED")
check("gone with the target", not rows.plate.frame.shown)
check("and the cast bar goes back up", hung[view] == 0)
targetPlate = plate
for _, hook in ipairs(NamePlateDriverFrame.hooks) do
    hook.fn(NamePlateDriverFrame, "NAME_PLATE_UNIT_ADDED", "nameplate1")
end
check("back when the target's plate comes into view", rows.plate.frame.shown)
local otherPlate = newObject()
local other = { unit = "nameplate1", root = newObject(), bar = { frame = newObject() } }
other.bar.frame:SetSize(120, 6)
ns.Nameplates.views[otherPlate] = other
targetPlate = otherPlate
fire("PLAYER_TARGET_CHANGED")
check("a new target's cast bar drops and the last one's goes back up", hung[other] > 0 and hung[view] == 0)
targetPlate = plate
fire("PLAYER_TARGET_CHANGED")
check("and back again", hung[other] == 0 and hung[view] > 0)
ns.Nameplates.on = false
fire("PLAYER_TARGET_CHANGED")
check("not with our nameplates off", not rows.plate.frame.shown)
check("nor a lowered cast bar", hung[view] == 0)
ns.Nameplates.on = true
XIVForeverDB.comboPlate = nil
ns.JobGauge.changed()
check("and off again", not rows.plate.frame.shown)
hangs = 0
fire("PLAYER_TARGET_CHANGED")
check("with no pips on plates, cast bars are left alone", hangs == 0)

points = 2
XIVForeverDB.comboTarget, XIVForeverDB.comboTargetLook = true, "limit"
ns.JobGauge.changed()
local bar = J.bars.target
local B = J.BAR
local function px(units, p) return math.floor(units * p + 0.5) / p end
local top = -px(J.GAP / 0.6 - B.seen[1] / 2, 0.6)
check("XIV+ Limit Break bar in place of the target bar's pips", bar.frame.shown and not rows.target.frame.shown
    and bar.frame.parent == barHolder and near(bar.frame.scale, 0.6))
check("as wide as the HP gauge, under it", bar.frame.points.TOPLEFT.rel == barGauge
    and bar.frame.points.TOPLEFT.relPoint == "BOTTOMLEFT" and bar.frame.points.TOPRIGHT.relPoint == "BOTTOMRIGHT"
    and near(bar.frame.points.TOPLEFT.y, top) and near(bar.frame.height, 20))
local width = 434 / 0.6
local function rimmed(b, p)
    local left, right, art = b.rim.left, b.rim.right, J.PARTS.lbFrame
    return near(left.width, px(28, p)) and near(right.width, left.width) and left.points.TOPLEFT.x == 0
        and right.points.TOPRIGHT.rel == b.frame and right.points.TOPRIGHT.x == 0
        and b.rim.center.points.TOPLEFT.rel == left and b.rim.center.points.BOTTOMRIGHT.rel == right
        and near(left.coords[1], art.x / J.ATLAS_WIDTH) and near(right.coords[2], (art.x + art.w) / J.ATLAS_WIDTH)
        and near((left.coords[4] - left.coords[3]) * J.ATLAS_HEIGHT / 2, left.height)
end
local function celled(b, p, wide)
    local side, at, fits, least, most = px(18, p), px(18, p), true, math.huge, 0
    local seam = math.max(1, math.floor(3 * p + 0.5)) / p
    for i, c in ipairs(b.cells) do
        local w = c.track.width
        fits = fits and near(c.track.points.TOPLEFT.x, at) and near(c.track.points.TOPLEFT.y, -px(5, p))
            and near(c.full.width, w) and near(px(w, p), w)
        least, most, at = math.min(least, w), math.max(most, w), at + w
        if b.seams[i] then
            fits = fits and near(b.seams[i].points.TOPLEFT.x, at) and near(b.seams[i].width, seam)
            at = at + seam
        end
    end
    return fits and near(at, wide - side) and most - least < 1 / p + 1e-6
end
check("the frame's ends kept, its middle stretched", rimmed(bar, 0.6))
check("five cells in the frame's window, split by seams, all on whole pixels", celled(bar, 0.6, width))
for _, high in ipairs({ 800, 921.6, 1080, 1440 }) do
    GetPhysicalScreenSize = function() return 1365, high end
    local wide = px(434, high / 768)
    barGauge:SetSize(wide, 7)
    ns.JobGauge.changed()
    local p = 0.6 * high / 768
    check(("also at %.2f pixels to a unit"):format(p), rimmed(bar, p) and celled(bar, p, wide / 0.6) and near(bar.p, p))
end
GetPhysicalScreenSize = function() return 1365, 768 end
barGauge:SetSize(434, 7)
ns.JobGauge.changed()
check("the statuses move down past the bar", near(ns.TargetBar.target.drop, 2 * J.GAP + 31 / 2 * 0.6 - 5))
XIVForeverDB.comboTargetGap = 10
ns.JobGauge.changed()
check("Gap moves the bar and the statuses", near(bar.frame.points.TOPLEFT.y, -px(10 / 0.6 - B.seen[1] / 2, 0.6))
    and near(ns.TargetBar.target.drop, 10 + J.GAP + 31 / 2 * 0.6 - 5))
XIVForeverDB.comboTargetGap = nil
ns.JobGauge.changed()
check("lit cells show the full art", bar.cells[2].full.shown and not bar.cells[3].full.shown
    and partAt(bar.cells[1].full, "lbFull") and partAt(bar.cells[3].track, "lbTrack"))
check("and pulse together on one loop", J.effects[bar.pulsing] ~= nil and bar.cells[2].glow.shown and not bar.cells[3].glow.shown
    and bar.cells[1].glow.blend == "ADD")
now = now + 0.3
driverStep()
check("the pulse peaks 0.3 s in", near(bar.cells[1].glow.alpha, 1) and near(bar.cells[2].glow.alpha, 1))
now = now + 0.4
driverStep()
check("and falls", near(bar.cells[1].glow.alpha, 0.2))
now = now + 0.3
driverStep()
check("rests, then rises again each second", near(bar.cells[1].glow.alpha, 0.08))
points = 3
power("COMBO_POINTS")
check("a new point joins the loop without a flash", bar.cells[3].full.shown and not bar.shine.left.shown)
points = 0
power("COMBO_POINTS")
check("spending flashes the whole bar white", bar.shine.left.shown and bar.shine.center.blend == "ADD" and bar.window.shown
    and not bar.cells[1].full.shown)
now = now + 0.22
driverStep()
check("and fades back", near(bar.window.alpha, 0.5) and near(bar.shine.right.alpha, 0.5))
now = now + 0.15
driverStep()
check("then goes, with the pulse", not bar.window.shown and J.effects[bar.pulsing] == nil and J.effects[bar.spending] == nil)
points = 4
fire("PLAYER_TARGET_CHANGED")
check("a target with points shows them without the flash", bar.cells[4].full.shown and not bar.window.shown)
targetOn = false
ns.JobGauge.changed()
driverStep()
check("hidden with the target bar, and its pulse stops", not bar.frame.shown and J.effects[bar.pulsing] == nil)
targetOn = true

XIVForeverDB.comboTarget, XIVForeverDB.comboTargetLook = nil, nil
XIVForeverDB.comboPlate, XIVForeverDB.comboPlateLook = true, "limit"
targetPlate = plate
ns.JobGauge.changed()
local plateBar = J.bars.plate
check("on the nameplate too, as wide as its HP gauge, and fading and hiding with it", plateBar.frame.shown
    and not rows.plate.frame.shown and plateBar.frame.parent == view.bar.frame
    and plateBar.frame.points.TOPLEFT.rel == view.bar.frame
    and near(plateBar.frame.scale, 0.5) and rimmed(plateBar, 0.5))
check("with the cast bar below it", near(hung[view], J.GAP + (J.BAR.seen[2] - J.BAR.seen[1]) / 2 * 0.5))
XIVForeverDB.comboTarget, XIVForeverDB.comboTargetLook = true, "circle"
ns.JobGauge.changed()
check("each spot takes its own Look: circles on the target bar, a Limit Break bar on the nameplate",
    rows.target.frame.shown and partAt(rows.target.pips[1].base, "circleFrame") and not J.bars.target.frame.shown
    and plateBar.frame.shown and not rows.plate.frame.shown)
XIVForeverDB.comboPlateLook = nil
ns.JobGauge.changed()
check("Same as Pips: the pips come back", rows.plate.frame.shown and not plateBar.frame.shown
    and partAt(rows.plate.pips[1].base, "diamondFrame"))

XIVForeverDB.comboTargetLook = "plain"
ns.JobGauge.changed()
local plain = J.plains.target
check("XIV+ Plain bar under the target bar, in place of its pips", plain.frame.shown and not rows.target.frame.shown
    and not J.bars.target.frame.shown and plain.frame.parent == barHolder and plain.frame.scale == 1)
check("as wide as the HP gauge, Size setting its thickness", plain.frame.points.TOPLEFT.rel == barGauge
    and plain.frame.points.TOPLEFT.relPoint == "BOTTOMLEFT" and near(plain.frame.width, 434)
    and near(plain.frame.points.TOPLEFT.y, -J.GAP) and near(plain.frame.height, 4))
check("drawn like the HP gauge: shades, a track and a 1-unit outline", #plain.shades == 2
    and plain.shades[2].sublevel == -2 and plain.track.points.TOPLEFT.x == 1 and plain.edges.top.layer == "ARTWORK")
local function plainCells(bar, inset, line, wide)
    local at, fits, least, most = inset, true, math.huge, 0
    for i, cell in ipairs(bar.cells) do
        local full, seam = cell.full, bar.seams[i]
        fits = fits and near(full.points.TOPLEFT.x, at) and near(cell.glow.width, full.width)
        at = at + full.width
        least, most = math.min(least, full.width), math.max(most, full.width)
        if seam then
            fits = fits and near(seam.points.TOPLEFT.x, at) and near(seam.width, line)
            at = at + line
        end
    end
    return fits and near(at, wide - inset) and most - least < line + 1e-6
end
check("five cells inside the outline, split by 1-unit seams", plainCells(plain, 1, 1, 434)
    and near(plain.cells[1].full.height, 4 - 2))
GetPhysicalScreenSize = function() return 1638, 768 * 1.2 end
ns.JobGauge.changed()
check("on whole pixels at any scale", plainCells(plain, 1 / 1.2, 1 / 1.2, plain.frame.width) and near(plain.edges.left.width, 1 / 1.2)
    and near(plain.frame.width * 1.2, 521) and near(plain.shades[2].points.TOPLEFT.x, -2 / 1.2))
GetPhysicalScreenSize = function() return 1365, 768 end
ns.JobGauge.changed()
check("in Ninja's lilac, the seams in a deep purple that shows on lit and empty cells",
    near(plain.cells[1].full.color[1], 226 / 255) and near(plain.seams[1].color[2], 30 / 255)
    and near(plain.edges.left.color[3], 236 / 255))
check("the statuses move down past it", near(ns.TargetBar.target.drop, 2 * J.GAP + 7 * 0.6 - 5))
check("lit cells fill and pulse", plain.cells[4].full.shown and not plain.cells[5].full.shown
    and plain.cells[1].glow.blend == "ADD" and J.effects[plain.pulsing] ~= nil)
points = 1
power("COMBO_POINTS")
check("and spending flashes it white", plain.flash.shown and plain.flash.blend == "ADD"
    and plain.flash.layer == "OVERLAY" and not plain.cells[2].full.shown)
XIVForeverDB.jobGaugeStyle = "monk"
ns.JobGauge.changed()
check("Monk's in the yellow of a passive target's HP gauge", near(plain.cells[1].full.color[3], 150 / 255)
    and near(plain.track.color[1], 64 / 255) and near(plain.shades[1].color[3], 10 / 255)
    and near(plain.seams[1].color[1], 150 / 255))
XIVForeverDB.jobGaugeStyle = nil
XIVForeverDB.comboTargetSize, XIVForeverDB.comboTargetGap = 25, 0
ns.JobGauge.changed()
check("a thin bar with no gap doesn't pull the statuses up", ns.TargetBar.target.drop == 0
    and near(plain.frame.points.TOPLEFT.y, 0))
XIVForeverDB.comboTargetSize, XIVForeverDB.comboTargetGap = nil, nil
XIVForeverDB.comboTargetWidth = 50
ns.JobGauge.changed()
check("XIV+ Width narrows it from the gauge's left end, its cells with it", near(plain.frame.width, 217)
    and plain.frame.points.TOPLEFT.relPoint == "BOTTOMLEFT" and plainCells(plain, 1, 1, 217))
local function resizeGauge(width)
    barGauge:SetSize(width, 7)
    for _, hook in ipairs(barGauge.hooks) do
        if hook.k == "OnSizeChanged" then
            hook.fn(barGauge, width, 7)
        end
    end
end
resizeGauge(300)
check("and follows the gauge when the target bar's Length changes", near(plain.frame.width, 150))
resizeGauge(434)
XIVForeverDB.comboTargetWidth = nil
XIVForeverDB.comboTarget, XIVForeverDB.comboTargetLook = nil, nil

XIVForeverDB.comboPlateLook = "plain"
ns.JobGauge.changed()
local platePlain = J.plains.plate
check("and on the nameplate, fading and hiding with its HP gauge", platePlain.frame.shown and not rows.plate.frame.shown
    and platePlain.frame.parent == view.bar.frame and platePlain.frame.points.TOP.rel == view.bar.frame
    and platePlain.frame.points.TOP.relPoint == "BOTTOM" and near(platePlain.frame.width, 120)
    and near(platePlain.frame.points.TOP.y, -J.GAP) and near(platePlain.frame.height, 3))
check("with the cast bar below it too", near(hung[view], J.GAP + 3))
check("the nameplate's glow, its ends kept and its middle stretched", platePlain.rims[1].texture == "NamePlate"
    and near(platePlain.rims[1].coords[1], 3 / 512) and near(platePlain.rims[1].width, 8)
    and near(platePlain.rims[1].points.TOPLEFT.x, -5) and near(platePlain.rims[1].points.TOPLEFT.y, 2)
    and near(platePlain.rims[2].width, 120 + 10 - 16) and near(platePlain.rims[3].points.TOPLEFT.x, 120 + 5 - 8)
    and near(platePlain.rims[2].height, 3 + 2 * 2))
check("cells edge to edge over the track, split by seams", plainCells(platePlain, 0, 1, 120)
    and platePlain.track.points.TOPLEFT.x == 0 and near(platePlain.track.color[1], 0.2))
check("glow and seams in a deep purple", near(platePlain.rims[2].color[1], 140 / 255)
    and near(platePlain.seams[2].color[2], 30 / 255))
XIVForeverDB.comboPlateGap = 6
ns.JobGauge.changed()
check("Gap on the nameplate too", near(platePlain.frame.points.TOP.y, -6) and near(hung[view], 6 + 3))
XIVForeverDB.comboPlateWidth = 60
ns.JobGauge.changed()
check("XIV+ Width on the nameplate, centered by default", near(platePlain.frame.width, 72)
    and platePlain.frame.points.TOP.relPoint == "BOTTOM" and near(platePlain.rims[2].width, 72 + 10 - 16))
XIVForeverDB.comboPlateAlign = "right"
ns.JobGauge.changed()
check("Alignment moves it to the gauge's right end", platePlain.frame.points.TOPRIGHT.rel == view.bar.frame
    and platePlain.frame.points.TOPRIGHT.relPoint == "BOTTOMRIGHT" and platePlain.frame.points.TOP == nil)
XIVForeverDB.comboPlateAlign, XIVForeverDB.comboPlateWidth = nil, nil
XIVForeverDB.comboPlateGap, XIVForeverDB.comboPlateLook = nil, nil
ns.JobGauge.changed()
check("Same as Pips again: the pips come back", rows.plate.frame.shown and not platePlain.frame.shown)
XIVForeverDB.comboPlateGap = 0
ns.JobGauge.changed()
check("the pips' Gap counts from their drawn edge", near(rows.plate.frame.points.TOP.y, 11 / 2))
XIVForeverDB.comboPlateGap = nil
XIVForeverDB.comboPlate = nil
points = 2
ns.JobGauge.changed()

XIVForeverDB.comboParam = "under"
ns.JobGauge.changed()
check("XIV+ pips under the TP gauge, after its label", rows.param.frame.shown and rows.param.frame.parent == tp.frame
    and rows.param.frame.points.LEFT.rel == tp.label.fs and rows.param.frame.points.LEFT.relPoint == "RIGHT"
    and near(rows.param.frame.scale, 0.6))
XIVForeverDB.comboParamSize = 50
ns.JobGauge.changed()
check("the TP row at its own Pip size, the gap kept in screen units", near(rows.param.frame.scale, 0.5)
    and near(rows.param.frame.points.LEFT.x, J.GAP / 0.5 - 12 / 2))
XIVForeverDB.comboParamSize = nil
ns.JobGauge.changed()
check("the TP number moves to the gauge's right end", valueRight)
XIVForeverDB.comboParam = "right"
ns.JobGauge.changed()
check("or past the gauge's right end", rows.param.frame.points.LEFT.rel == tp.frame
    and rows.param.frame.points.LEFT.relPoint == "RIGHT" and not valueRight)
XIVForeverDB.comboParam = "under"
ns.JobGauge.changed()

class = "DRUID"
powerToken = "MANA"
ns.JobGauge.changed()
check("a druid out of cat form sees no gauge", not holder.shown and not rows.param.frame.shown)
check("and the TP number goes back", not valueRight)
check("still listening for the next form", listener.events.UNIT_DISPLAYPOWER == "player")
powerToken = "ENERGY"
display()
check("cat form brings it", holder.shown and rows.param.frame.shown and valueRight)
check("Monk's chakra by class", partAt(main.back, "monkFrame"))
powerToken = "RAGE"
display()
check("bear form takes it away", not holder.shown and not valueRight)
points = 0
powerToken = "ENERGY"
display()
powerToken = "RAGE"
display()
points = 2
fire("PLAYER_TARGET_CHANGED")
powerToken = "ENERGY"
display()
check("back in cat form, the target's points light without a flash", lit(main) == 2 and lit(rows.param) == 2
    and not main.pips[1].flash.shown and not rows.param.pips[1].flash.shown)
XIVForeverDB.comboParam = nil
powerToken = "MANA"

points = 0
ns.JobGauge.preview()
check("changing a setting shows it for a moment anyway, with sample points", holder.shown and lit(main) == J.SAMPLE)
run(J.PREVIEW)
check("then hides it again", not holder.shown)

local stage = CreateFrame("Frame")
stage:SetSize(788, 340)
local root, zoom = ns.JobGauge.sample(stage)
local panel = ns.JobGauge.panel
check("the side panel draws the gauge", root == panel.root and partAt(panel.set.back, "monkFrame")
    and lit(panel.set) == J.SAMPLE)
check("at its live size and the largest whole zoom", near(root.width, 164) and zoom == 2 and root.scale == 2)
local made, drawn = #frames, regions
ns.JobGauge.sample(stage)
check("drawing it again makes nothing new", #frames == made and regions == drawn)

class = "ROGUE"
powerToken = "ENERGY"
ns.JobGauge.changed()
local function reach(from)
    points = from
    power("COMBO_POINTS")
    points = 5
    power("COMBO_POINTS")
end
for i = #played, 1, -1 do
    played[i] = nil
end
reach(4)
check("Ninja by style: silent at 5, as Kazematoi is", #played == 0)
XIVForeverDB.jobGaugeStyle = "monk"
ns.JobGauge.changed()
reach(4)
check("Monk by style: the gauge chime at 5", #played == 1 and played[1].path == "gaugeChime"
    and played[1].channel == "SFX")
power("COMBO_POINTS")
check("staying at 5 doesn't chime again", #played == 1)
points = 0
fire("PLAYER_TARGET_CHANGED")
points = 5
fire("PLAYER_TARGET_CHANGED")
check("nor does a target already at 5", #played == 1)
check("By style previews the style's chime", J.chimeKey("style") == "gaugeChime" and J.chimeKey("lbCharged") == "lbCharged")
XIVForeverDB.comboSound = "lbCharged"
reach(3)
check("any chosen sound plays instead", #played == 2 and played[2].path == "lbCharged")
XIVForeverDB.sounds = false
reach(3)
check("not with Sounds off", #played == 2)
XIVForeverDB.sounds = nil
XIVForeverDB.comboSound = "none"
reach(3)
check("and not when Silent", #played == 2)
XIVForeverDB.comboPointSound = "lbCharged"
points = 3
power("COMBO_POINTS")
check("losing points plays nothing", #played == 2)
reach(4)
check("XIV+ Sound per point: each gain, the 5th too while Sound at 5 points is Silent", #played == 4
    and played[3].path == "lbCharged" and played[4].path == "lbCharged")
XIVForeverDB.comboSound = nil
points = 3
power("COMBO_POINTS")
reach(4)
check("otherwise the 5th plays Sound at 5 points instead", #played == 6 and played[5].path == "lbCharged"
    and played[6].path == "gaugeChime")
XIVForeverDB.comboPointSound = nil
XIVForeverDB.jobGaugeStyle, XIVForeverDB.comboSound = nil, nil
points = 0

XIVForeverDB.jobGauge = false
powerToken = "ENERGY"
ns.JobGauge.changed()
check("turned off, it never shows", not holder.shown)
check("and the side panel shows nothing", ns.JobGauge.sample(stage) == nil)
XIVForeverDB.jobGauge = nil

class = "WARRIOR"
XIVForeverDB.comboTarget = true
ns.JobGauge.changed()
check("a warrior has no gauge, rows or drop", not holder.shown and not rows.target.frame.shown
    and ns.TargetBar.target.drop == 0 and not valueRight)
check("and nothing to listen to", next(listener.events) == nil)
check("nor a sample", ns.JobGauge.sample(stage) == nil)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
