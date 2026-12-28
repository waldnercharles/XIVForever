local dir = arg[1]
local failed = false
local now = 100
local resting = false
local timers = {}

GetTime = function() return now end
IsResting = function() return resting end
securecallfunction = function(fn, ...) return fn(...) end
C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end }
local regions = 0
local function newObject()
    local o = { shown = true, points = {}, scripts = {}, scale = 1 }
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:SetShown(v) self.shown = v and true or false end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:GetWidth() return self.width or 0 end
    function o:GetHeight() return self.height or 0 end
    function o:SetScale(v) self.scale = v end
    function o:GetEffectiveScale() return self.scale end
    function o:ClearAllPoints() self.points = {} end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel = rel, relPoint = relPoint, x = x, y = y } end
    function o:SetAllPoints() end
    function o:SetFrameStrata() end
    function o:EnableMouse() end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:CreateTexture() regions = regions + 1 return newObject() end
    function o:RegisterEvent() end
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:HookScript(k, fn) self.scripts[k] = fn end
    function o:IsShown() return self.shown end
    function o:SetParent(p) self.parent = p end
    return o
end
local frames = {}
CreateFrame = function(_, name)
    local o = newObject()
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject()
function UIParent:GetHeight() return 1080 end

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
local expHolder = newObject()
ns.ExpBar = { on = false, live = { holder = expHolder } }
load("Rested.lua")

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

XIVForeverDB = {}
fire("ADDON_LOADED", "XIVForever")
local moon = _G.XIVForeverRested
check("no moon out in the world", not moon.shown)
resting = true
fire("PLAYER_UPDATE_RESTING")
check("the moon shows while you're resting", moon.shown)
check("without the EXP bar, at its own spot by the bottom of the screen", moon.parent == ns.Layout.shells.rested
    and moon.points.BOTTOM.relPoint == "BOTTOM" and moon.points.BOTTOM.x == 250 and moon.points.BOTTOM.y == 28)
check("FFXIV's size at 1080 lines", math.abs(moon.height - 24) < 0.01)

ns.ExpBar.on = true
expHolder.scripts.OnShow()
check("with the EXP bar, it sits past the bar's right end and a little below", moon.parent == expHolder
    and moon.points.CENTER.rel == expHolder and moon.points.CENTER.relPoint == "RIGHT"
    and moon.points.CENTER.x == ns.Rested.AT_BAR.x and moon.points.CENTER.y == ns.Rested.AT_BAR.y
    and math.abs(moon.height - 24) < 0.01)
expHolder.shown = false
expHolder.scripts.OnHide()
check("if the bar hides, the moon goes back to its own spot", moon.parent == ns.Layout.shells.rested and moon.points.BOTTOM.x == 250)
ns.ExpBar.on = false
expHolder.shown = true
resting = false
fire("PLAYER_UPDATE_RESTING")
check("and goes when you leave", not moon.shown)
XIVForeverDB.restedSize = 200
XIVForeverDB.restedX = 100
ns.Rested.preview()
check("changing a setting shows it for a moment, at its new size and place", moon.shown and math.abs(moon.height - 48) < 0.01 and moon.points.BOTTOM.x == 100)
run(3)
check("then hides it again", not moon.shown)
XIVForeverDB.restedSize = nil
XIVForeverDB.restedX = nil
fire("PLAYER_UPDATE_RESTING")

local stage = CreateFrame("Frame")
stage:SetSize(788, 340)
local root, zoom = ns.Rested.sample(stage)
local panel = ns.Rested.panel
check("the side panel draws the moon", root == panel.root and panel.moon.texture == ns.Rested.TEXTURE
    and panel.moon.coords[2] == 23 / 32 and panel.moon.coords[4] == 24 / 32)
check("at its live size, centered in the stage", math.abs(root.height - 24) < 0.01
    and math.abs(root.width - 24 * 23 / 24) < 0.01 and root.points.CENTER.rel == stage and root.points.CENTER.relPoint == "CENTER")
check("at the largest whole zoom", zoom == 3 and root.scale == 3)
check("the live moon stays hidden", not moon.shown)
local made, drawn = #frames, regions
ns.Rested.sample(stage)
check("drawing it again makes nothing new", #frames == made and regions == drawn)
XIVForeverDB.restedSize = 200
root, zoom = ns.Rested.sample(stage)
check("it follows the size", math.abs(root.height - 48) < 0.01 and zoom == 3)
stage.scale = 0.75
root, zoom = ns.Rested.sample(stage)
check("the zoom counts the menu's own scale", zoom == 3 and math.abs(root.scale - 3 / 0.75) < 0.001)
stage.scale = 1
stage:SetSize(60, 60)
root, zoom = ns.Rested.sample(stage)
check("a stage too small for it shrinks it to fit", math.abs(zoom - (60 - 2 * ns.Rested.PANEL.pad) / 48) < 0.001)
stage:SetSize(788, 340)
XIVForeverDB.restedSize = nil
check("the live moon is still hidden", not moon.shown)

resting = true
XIVForeverDB.restedMoon = false
fire("PLAYER_UPDATE_RESTING")
check("turned off, it never shows", not moon.shown)
check("and the side panel shows nothing", ns.Rested.sample(stage) == nil)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
