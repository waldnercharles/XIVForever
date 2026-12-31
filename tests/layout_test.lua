local dir = arg[1]
local failed = false

local function newObject()
    local o = { shown = true, points = {}, scripts = {}, scale = 1 }
    function o:Show() self.shown = true end
    function o:IsVisible() return self.shown end
    function o:Hide() self.shown = false end
    function o:IsShown() return self.shown end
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
load("Words.lua")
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
low, high = L.span("LEFT", 1, 10)
check("the ranges follow a smaller screen", low == 0 and high == 1280)
XIVForeverDB.paramAt = "BOTTOMRIGHT"
low, high = L.range("param", 1, 10)()
check("an element's range follows its anchor", low == -1280 and high == 0)
XIVForeverDB.paramAt = nil

local frame = newObject()
XIVForeverDB.paramScale = 150
XIVForeverDB.paramAt = "RIGHT"
XIVForeverDB.paramX = -50
XIVForeverDB.paramY = 20
local k = L.place(frame, "param")
check("placing scales by the element's size alone, in the game's UI units", near(k, 1.5) and near(frame.scale, k))
check("and pins the element's own point to the same point of the screen", frame.points.RIGHT.rel == UIParent
    and frame.points.RIGHT.relPoint == "RIGHT" and near(frame.points.RIGHT.x * k, -50)
    and near(frame.points.RIGHT.y * k, 20))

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

local STEP, LINE = 28, 38
local function place(point)
    return L.settle(point, 6 * STEP, LINE, 2 * LINE)
end
local function obstacle(left, top, width, height, scale, above, below)
    local region = newObject()
    region.scale = scale
    region.rect = { left / scale, (1080 - top - height) / scale, width / scale, height / scale }
    L.obstruct(region, nil, above, below)
    return region
end
local x, y, room = place("TOPRIGHT")
check("with nothing around, a bar takes the corner and has the whole width", x == L.EDGE and y == L.EDGE
    and room == 1920 - 2 * L.EDGE)

local map = obstacle(1667, 69.5, 206.4, 230, 0.8)
local server = obstacle(1586, 25, 320, 24, 0.8)
local targetBar = obstacle(778, 96, 434, 7, 1, 18, 43)
local targetOfTarget = obstacle(1255, 96, 146, 6, 1, 18)
local focus = obstacle(1478, 178, 191, 8, 1, 18)
local guide = obstacle(4, 10, 332, 280, 1)
local party = obstacle(24, 300, 240, 340, 1)
local chat = obstacle(35, 1080 - 170, 430, 120, 1, 28)
local hotbar = obstacle(660, 860, 600, 130, 1)

x, y, room = place("TOPRIGHT")
check("top right, it lands under the server info bar and left of the minimap", near(x, 1920 - 1667 + 24) and near(y, 25 + 24 + 24))
check("a focus bar below doesn't push it away, and target of target ends its rows", near(room, 1920 - 1401 - 24 - x))
targetOfTarget.shown = false
x, y, room = place("TOPRIGHT")
check("without target of target they reach the target bar", near(room, 1920 - 1212 - 24 - x))
targetOfTarget.shown = true
server.shown = false
x, y = place("TOPRIGHT")
check("without the server info bar it goes up beside the minimap", near(x, 277) and y == L.EDGE)
server.shown = true
server.rect = { 1406 / 0.8, server.rect[2], 500 / 0.8, 30 }
x, y = place("TOPRIGHT")
check("however long that bar is, it stays under it", near(x, 277) and near(y, 73))

x, y, room = place("TOPLEFT")
check("top left, it lands right of the control guide and stops before the target bar", near(x, 360) and y == L.EDGE
    and near(room, 778 - 24 - 360))
guide.shown = false
x, y = place("TOPLEFT")
check("or in the corner without the guide", x == L.EDGE and y == L.EDGE)
guide.shown = true

x, y, room = place("BOTTOMLEFT")
check("bottom left, it sits above the chat and its tabs", x == L.EDGE and near(y, 170 + 28 + 24))
x, y, room = place("BOTTOMRIGHT")
check("bottom right, it takes the corner and stops before the hotbar", x == L.EDGE and y == L.EDGE
    and near(room, 1920 - 1260 - 24 - 24))

screen = { 1280, 720 }
map.rect, server.rect = { 1027 / 0.8, (720 - 299.5) / 0.8, 258, 287.5 }, { 946 / 0.8, (720 - 49) / 0.8, 400, 30 }
targetBar.rect, targetOfTarget.rect = { 458, 617, 434, 7 }, { 935, 618, 146, 6 }
focus.shown, guide.shown = false, false
x, y, room = place("TOPRIGHT")
check("on a small screen it goes under the target bar and its statuses rather than over them", near(x, 277)
    and near(y, 96 + 7 + 43 + 24) and room > 6 * STEP)
screen = { 1920, 1080 }

local runs = 0
L.whenMoved(function() runs = runs + 1 end)
check("watching for moves costs nothing until something moves", runs == 0)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
