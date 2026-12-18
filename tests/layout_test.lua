local dir = arg[1]
local failed = false

local function newObject()
    local o = { shown = true, points = {}, scripts = {}, scale = 1 }
    function o:Show() self.shown = true end
    function o:IsVisible() return self.shown end
    function o:Hide() self.shown = false end
    function o:SetScale(v) self.scale = v end
    function o:SetAllPoints() end
    function o:SetAlpha(v) self.alpha = v end
    function o:GetEffectiveScale() return self.scale end
    function o:ClearAllPoints() self.points = {} end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel = rel, relPoint = relPoint, x = x, y = y } end
    function o:RegisterEvent() end
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:GetRect()
        if not self.rect then return nil end
        return unpack(self.rect)
    end
    return o
end
CreateFrame = function() return newObject() end
securecallfunction = function(fn, ...) return fn(...) end
UIParent = newObject()
local screen = { 1920, 1080 }
function UIParent:GetWidth() return screen[1] end
function UIParent:GetHeight() return screen[2] end

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end
GetLocale = function() return "enUS" end
load("Core.lua")
load("Layout.lua")
ns.Options = { set = function(key, value) XIVForeverDB[key] = math.floor(value + 0.5) end }

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function near(a, b) return math.abs(a - b) < 0.01 end
local function fire(event, ...) for _, fn in ipairs(ns.handlers[event] or {}) do fn(event, ...) end end
local L = ns.Layout

XIVForeverDB = { paramY = 276, statusRight = 100, xhbButton = 40, xhbY = 30, paramScale = 120, statusX = -200,
    statusY = 34, layoutVersion = 2 }
fire("ADDON_LOADED", "XIVForever")
check("the old positions and hotbar sizes are cleared once", XIVForeverDB.paramY == nil and XIVForeverDB.statusRight == nil
    and XIVForeverDB.xhbButton == nil and XIVForeverDB.xhbY == nil and XIVForeverDB.layoutVersion == L.VERSION)
check("including an even older version's statusX and statusY, which the new scheme reuses", XIVForeverDB.statusX == nil
    and XIVForeverDB.statusY == nil)
check("sizes and other settings stay", XIVForeverDB.paramScale == 120)
XIVForeverDB.paramY = 300
fire("ADDON_LOADED", "XIVForever")
check("and only once", XIVForeverDB.paramY == 300)
XIVForeverDB.paramY = nil
XIVForeverDB.paramScale = nil

screen = { 2560, 1080 }
local low, high = L.span("LEFT", 1, 10)
check("on an ultrawide, a left anchor reaches across the whole width", low == 0 and high == 2560)
low, high = L.span("CENTER", 1, 10)
check("a centered one reaches both edges", low == -1280 and high == 1280)
low, high = L.span("BOTTOMRIGHT", 1, 10)
check("a right one reaches back to the left edge", low == -2560 and high == 0)
low, high = L.span("TOP", 2, 2)
check("a top anchor reaches down to the bottom", low == -1080 and high == 0)
low, high = L.span("BOTTOM", 2, 2)
check("a bottom one reaches up to the top", low == 0 and high == 1080)

screen = { 1280, 800 }
check("a Steam Deck is 1728 lines wide at 1080 lines tall", near(L.width(), 1728))
low, high = L.span("LEFT", 1, 10)
check("so the ranges follow its screen", low == 0 and high == 1720)
XIVForeverDB.paramAt = "BOTTOMRIGHT"
low, high = L.range("param", 1, 10)()
check("an element's range follows its anchor", low == -1720 and high == 0)
XIVForeverDB.paramAt = nil

local frame = newObject()
XIVForeverDB.paramScale = 150
XIVForeverDB.paramAt = "RIGHT"
XIVForeverDB.paramX = -50
XIVForeverDB.paramY = 20
local k = L.place(frame, "param")
local unit = 800 / 1080
check("placing scales to the screen's height and the element's size", near(k, unit * 1.5) and near(frame.scale, k))
check("and pins the element's own point to the same point of the screen", frame.points.RIGHT.rel == UIParent
    and frame.points.RIGHT.relPoint == "RIGHT" and near(frame.points.RIGHT.x * k, -50 * unit)
    and near(frame.points.RIGHT.y * k, 20 * unit))

screen = { 1920, 1080 }
frame.scale = 1
frame.rect = { 100, 50, 320, 20 }
L.add("param", frame)
XIVForeverDB.paramAt = "TOPRIGHT"
L.reanchor("param")
check("a new anchor keeps the element where it was", XIVForeverDB.paramX == 420 - 1920 and XIVForeverDB.paramY == 70 - 1080)
XIVForeverDB.paramAt = "CENTER"
L.reanchor("param")
check("measured from the middle for a center anchor", XIVForeverDB.paramX == 260 - 960 and XIVForeverDB.paramY == 60 - 540)
frame.scale = 2
frame.rect = { 50, 25, 160, 10 }
XIVForeverDB.paramAt = "BOTTOMLEFT"
L.reanchor("param")
check("a scaled element converts through its scale", XIVForeverDB.paramX == 100 and XIVForeverDB.paramY == 50)
frame.scale = 1
frame.rect = { 1700, 900, 160, 20 }
check("dropped near the top right corner, it takes that corner", L.nearest(frame) == "TOPRIGHT")
frame.rect = { 880, 60, 160, 20 }
check("near the bottom middle, the bottom", L.nearest(frame) == "BOTTOM")
frame.rect = { 40, 500, 160, 20 }
check("near the left edge's middle, the left", L.nearest(frame) == "LEFT")
frame.rect = nil
XIVForeverDB.paramAt = "TOP"
L.reanchor("param")
check("one with no place yet starts at the anchor point", XIVForeverDB.paramX == 0 and XIVForeverDB.paramY == 0)

local list = newObject()
local map = newObject()
local function clear(mapRect)
    L.place(list, "duty")
    list.rect = { 1920 - 24 - 331, 780 - 200, 331, 200 }
    map.rect = mapRect
    L.clearOf(list, "duty", map)
    return list.points.TOPRIGHT.y
end
check("the Duty List stays at its own place when the minimap ends above it", clear({ 1700, 800, 200, 200 }) == -300)
check("and drops just below a minimap it would overlap", clear({ 1700, 760, 200, 200 }) == -300 - 20 - L.CLEAR_GAP)
map.scale = 2
check("measured through the minimap's own scale", clear({ 850, 380, 100, 100 }) == -300 - 20 - L.CLEAR_GAP)
map.scale = 1
check("a minimap off to the side leaves it alone", clear({ 1200, 760, 200, 200 }) == -300)
map.shown = false
check("and so does a hidden one", clear({ 1700, 760, 200, 200 }) == -300)
map.shown = true
XIVForeverDB.dutyScale = 50
L.place(list, "duty")
list.rect = { (1920 - 24) * 2 - 331, (780 - 100) * 2, 331, 200 }
map.rect = { 1700, 760, 200, 200 }
L.clearOf(list, "duty", map)
check("a smaller list moves by the same distance on screen", list.points.TOPRIGHT.y * 0.5 == -300 - 20 - L.CLEAR_GAP)
XIVForeverDB.dutyScale = nil

local bars = newObject()
bars.rect = { 760, 60, 400, 30 }
L.add("param", bars)
L.shell("param")
local gauge = newObject()
gauge.scale = 2
gauge.rect = { 1500, 40, 100, 40 }
L.add("jobGauge", gauge)
L.shell("jobGauge")
local band = newObject()
band.rect = { 0, 0, 1920, 240 }
L.yieldTo(band)
check("the band hides the bars it covers", L.shells.param.alpha == 0)
check("measured through its own scale, an element off the band's right end stays", L.shells.jobGauge.alpha == 1)
gauge.scale = 1
L.yieldTo(band)
check("the same element at its normal size goes", L.shells.jobGauge.alpha == 0)
bars.shown = false
L.yieldTo(band)
check("a hidden element is left as it is", L.shells.param.alpha == 1)
bars.shown = true
L.yieldTo(nil)
check("closing the band brings everything back", L.shells.param.alpha == 1 and L.shells.jobGauge.alpha == 1)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
