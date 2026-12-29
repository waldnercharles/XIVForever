local dir = arg[1]
local now = 100
local frames = {}
local regions = 0
local failed = false

local function newObject(kind, name)
    local o = { kind = kind, name = name, scripts = {}, hooks = {}, shown = true, alpha = 1, scale = 1, level = 1,
        points = {}, mouse = true }
    setmetatable(o, { __index = function(_, k)
        if type(k) == "string" and k:match("^%u") then
            return function() end
        end
        return nil
    end })
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:HookScript(k, fn) self.hooks[k] = fn end
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:IsShown() return self.shown end
    function o:IsVisible() return self.shown end
    function o:IsForbidden() return self.forbidden == true end
    function o:SetShown(v) self.shown = v and true or false end
    function o:SetAlpha(a) self.alpha = a end
    function o:GetAlpha() return self.alpha end
    function o:SetScale(v) self.scale = v end
    function o:GetEffectiveScale() return self.scale end
    function o:SetPoint(p, rel, relPoint, x, y) self.points[p] = { rel = rel, relPoint = relPoint, x = x, y = y } end
    function o:ClearAllPoints() self.points = {} end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:GetWidth() return self.width or 0 end
    function o:GetHeight() return self.height or 0 end
    function o:GetSize() return self.width or 0, self.height or 0 end
    function o:GetScale() return self.scale end
    function o:SetFrameLevel(l) self.level = l end
    function o:GetFrameLevel() return self.level end
    function o:EnableMouse(v) self.mouse = v end
    function o:SetText(t) self.text = t end
    function o:SetTexture(t) self.texture = t end
    function o:SetAtlas(a) self.atlas = a end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:SetVertexColor(r, g, b, a) self.vertex = { r, g, b, a } end
    function o:CreateTexture() regions = regions + 1 return newObject("Texture") end
    return o
end

CreateFrame = function(kind, name, parent, template)
    local o = newObject(kind, name)
    o.parent, o.template = parent, template
    if parent then o.level = parent.level + 1 end
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject("Frame", "UIParent")
GetTime = function() return now end
securecallfunction = function(fn, ...) return fn(...) end
hooksecurefunc = function(target, name, fn)
    local orig = target[name]
    target[name] = function(...) local r = { orig(...) } fn(...) return unpack(r) end
end
SpellIsTargeting = function() return false end
SmartNavigation_GetCustomCursorAnchorPointForFrame = function(button) return button.custom end
OKAY = "Okay"
local function color(r, g, b)
    return { GetRGB = function() return r, g, b end, GetRGBA = function() return r, g, b, 1 end }
end
GAMEPAD_SMARTNAV_CURSOR_COLOR = color(0.9, 0.8, 0.1)
GAMEPAD_SMARTNAV_TARGETING_CURSOR_COLOR = color(1, 0.2, 0.2)
local atlases = { ["gamepad-largecursor-white"] = { width = 40, height = 36 } }
C_Texture = { GetAtlasInfo = function(name) return atlases[name] end }

SmartNavigation = newObject("Frame", "SmartNavigation")
SmartNavigation:SetSize(32, 32)
SmartNavigation.cursorOffsetX = 10
SmartNavigation.cursorOffsetY = 0
SmartNavigation.shown = false
SmartNavigation.Pointer = { Icon = { Cursor = newObject("Texture") } }
for _, method in ipairs({ "SetCursorArtHorizontal", "SetCursorArtVerical", "SetOverrideIconAtlas",
    "ClearOverrideIconAtlas", "UpdateCursorColor", "SelectButton", "ShowCursor", "HideCursor", "ShowCursorAsActive" }) do
    SmartNavigation[method] = function() end
end

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end

GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
local poking = 1
ns.MenuView = {
    TEXTURES = "Interface\\AddOns\\XIVForever_Media\\Textures\\Menu\\",
    PARTS = { cursor = { file = "Cursor", w = 128, h = 128, rect = { 20, 108, 30, 104 } } },
    POKE = { reach = 0.1 },
    poke = function() return poking end,
}
ns.Sounds = { cursor = function() end }
local rows = {}
ns.ContextMenu = { isRow = function(button) return rows[button] == true end, lit = nil }
ns.HudMenu = { HAND_X = 12 }
load("WindowCursor.lua")

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function fire(event, ...) for _, fn in ipairs(ns.handlers[event] or {}) do fn(event, ...) end end
local function near(a, b) return math.abs(a - b) < 0.001 end

XIVForeverDB = {}
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")

local C = ns.WindowCursor
local live = C.state.frame
local HAND_W = 32 * 88 / 74
check("the live hand starts hidden", not live.shown)
check("and points across", near(live.width, HAND_W) and live.height == 32 and #C.state.hand.coords == 4)
SmartNavigation:SetCursorArtVerical()
check("the game's vertical cursor turns it down", live.width == 32 and near(live.height, HAND_W) and #C.state.hand.coords == 8)
SmartNavigation:SetCursorArtHorizontal()
check("and back across", near(live.width, HAND_W) and live.height == 32 and #C.state.hand.coords == 4)

SmartNavigation.shown = true
SmartNavigation.currentButton = {}
function SmartNavigation:GetLeft() return 100 end
function SmartNavigation:GetRect() return 100, 200, 32, 32 end
C.paint()
live.scripts.OnUpdate(live, 0)
check("at the poke's peak the tip touches the game's cursor spot", live.shown
    and near(live.points.RIGHT.x, 132 - C.TIP_INSET))
poking = 0
live.scripts.OnUpdate(live, 0)
check("at rest it sits back by the poke's reach", near(live.points.RIGHT.x, 132 - C.TIP_INSET - 0.1 * HAND_W))
SmartNavigation:SetCursorArtVerical()
live.scripts.OnUpdate(live, 0)
check("pointing down, it pokes along its length", near(live.points.TOP.y, 232 + C.TIP_INSET - 0.1 * HAND_W))
SmartNavigation:SetCursorArtHorizontal()
poking = 1
SmartNavigation.shown = false
SmartNavigation.currentButton = nil
live.scripts.OnUpdate(live, 0)
check("and it hides with the game's cursor", not live.shown)

local row = newObject("Button")
function row:GetRect() return 300, 400, 150, 22 end
rows[row] = true
SmartNavigation.shown = true
SmartNavigation.currentButton = row
C.paint()
live.scripts.OnUpdate(live, 0)
check("on a context menu row the tip sits as far into the row as in the HUD menu", live.shown
    and near(live.points.RIGHT.x, 300 + 12) and near(live.points.RIGHT.y, 411 - 32 * C.TIP_DROP))
poking = 0
live.scripts.OnUpdate(live, 0)
check("and rests back by the poke's reach", near(live.points.RIGHT.x, 312 - 0.1 * HAND_W))
poking = 1
ns.ContextMenu.lit = row
live.scripts.OnUpdate(live, 0)
check("the game's cursor lighting its own row keeps the hand", live.shown)
local hovered = newObject("Button")
ns.ContextMenu.lit = hovered
live.scripts.OnUpdate(live, 0)
check("the mouse lighting another row hides the hand, as FFXIV shows none for the mouse", not live.shown)
ns.ContextMenu.lit = nil
live.scripts.OnUpdate(live, 0)
C.paint()
check("and it stays hidden when the mouse leaves the menu", not live.shown)
local next = newObject("Button")
function next:GetRect() return 300, 378, 150, 22 end
rows[next] = true
ns.ContextMenu.lit = hovered
SmartNavigation.currentButton = next
SmartNavigation:SelectButton(next)
check("the D-pad brings it back on the game's row", live.shown and near(live.points.RIGHT.y, 389 - 32 * C.TIP_DROP))
live.scripts.OnUpdate(live, 0)
check("the mouse row still lit from before the move doesn't hide it", live.shown)
ns.ContextMenu.lit = next
live.scripts.OnUpdate(live, 0)
check("nor does the game's row lighting a frame later", live.shown)
ns.ContextMenu.lit = nil
rows[next] = nil
SmartNavigation.currentButton = row
rows[row] = nil
SmartNavigation.shown = false
SmartNavigation.currentButton = nil
live.scripts.OnUpdate(live, 0)

local ghost = C.state.ghost
function ghost:GetLeft() return self:GetRect() end
function ghost:GetRect()
    local spot = self.points.RIGHT or self.points.TOP
    local left, bottom, width, height = spot.rel:GetRect()
    if self.points.TOP then
        return left + width / 2 - 16, bottom - 32, 32, 32
    end
    return left + spot.x - 32, bottom + height / 2 + spot.y - 16, 32, 32
end
local money, spot = newObject("EditBox"), newObject("Frame")
money.forbidden = true
function spot:GetRect() return 50, 60, 62, 20 end
C.standFor(money, spot)
SmartNavigation.shown = true
SmartNavigation.enabled = true
SmartNavigation:ShowCursor()
SmartNavigation.currentButton = money
SmartNavigation.forbidden = true
local free = {}
for _, name in ipairs({ "IsVisible", "GetAlpha", "GetLeft", "GetRect", "GetEffectiveScale" }) do
    free[name] = SmartNavigation[name]
    SmartNavigation[name] = function() error("touched the game's cursor while it's off limits") end
end
local arrow = SmartNavigation.Pointer.Icon.Cursor
arrow.SetAlpha = function() error("touched the game's arrow while it's off limits") end
SmartNavigation:SelectButton(money)
live.scripts.OnUpdate(live, 0)
check("on a button addons can't touch, the hand points at the spot we lent for it", live.shown
    and near(live.points.RIGHT.x, 50 + 10 - C.TIP_INSET) and near(live.points.RIGHT.y, 70 - 32 * C.TIP_DROP))
spot.shown = false
live.scripts.OnUpdate(live, 0)
check("and goes when the spot does", not live.shown)

local plain = newObject("Button")
function plain:GetRect() return 400, 500, 100, 28 end
SmartNavigation.currentButton = plain
SmartNavigation:SelectButton(plain)
check("the game's cursor stays off limits afterwards, and the hand follows the buttons themselves", live.shown
    and near(live.points.RIGHT.x, 400 + 10 - C.TIP_INSET) and near(live.points.RIGHT.y, 514 - 32 * C.TIP_DROP))
plain.customSmartNavOffsetX = 25
live.scripts.OnUpdate(live, 0)
check("with a button's own distance", near(live.points.RIGHT.x, 400 + 25 - C.TIP_INSET))
SmartNavigation:SetCursorArtVerical()
live.scripts.OnUpdate(live, 0)
check("and from below when the game points up", near(live.points.TOP.y, 500 + C.TIP_INSET))
SmartNavigation:SetCursorArtHorizontal()
SmartNavigation:ShowCursorAsActive(false)
live.scripts.OnUpdate(live, 0)
check("it fades when the game's cursor does", live.shown and live.alpha == C.IDLE)
SmartNavigation:HideCursor()
live.scripts.OnUpdate(live, 0)
check("it goes when the game hides its cursor", not live.shown)
SmartNavigation.isCursorSuspended = true
SmartNavigation:ShowCursor()
check("it stays away while the cursor is suspended", not live.shown)
SmartNavigation.isCursorSuspended = nil
SmartNavigation:ShowCursor()
check("and comes back with it", live.shown)

SmartNavigation.currentButton = newObject("EditBox")
SmartNavigation.currentButton.forbidden = true
SmartNavigation:SelectButton(SmartNavigation.currentButton)
live.scripts.OnUpdate(live, 0)
check("a button addons can't touch and we know nothing about shows no hand", not live.shown)
for name, fn in pairs(free) do
    SmartNavigation[name] = fn
end
arrow.SetAlpha = function(self, a) self.alpha = a end
SmartNavigation.forbidden = false
SmartNavigation.shown = false
SmartNavigation.currentButton = nil
live.scripts.OnUpdate(live, 0)

local stage = CreateFrame("Frame")
stage:SetSize(788, 340)
local root, zoom = C.sample(stage)
local panel = C.panel
check("the side panel draws the hand at a sample button", root == panel.root and panel.hand.shown
    and not panel.arrow.shown and panel.button.text == "Okay" and panel.button.template == "UIPanelButtonNoTooltipTemplate")
check("the hand is the live one's art and size", panel.hand.texture == C.state.hand.texture
    and near(panel.pointer.width, HAND_W) and panel.pointer.height == 32
    and panel.hand.coords[1] == 20 / 128 and panel.hand.coords[2] == 108 / 128)
check("its tip sits where the game's cursor puts it", panel.pointer.points.RIGHT.rel == panel.button
    and panel.pointer.points.RIGHT.relPoint == "LEFT" and panel.pointer.points.RIGHT.x == 10 - C.TIP_INSET
    and near(panel.pointer.points.RIGHT.y, -32 * C.TIP_DROP))
check("over the button, which takes no mouse", panel.pointer.level > panel.button.level and panel.button.mouse == false)
check("at the largest whole zoom that fits", zoom == 3 and root.scale == 3)
check("centered in the stage", root.points.CENTER.rel == stage and root.width == C.PANEL.left + C.PANEL.w)
check("the live hand stays hidden", not live.shown)
local made, drawn = #frames, regions
C.sample(stage)
check("drawing it again makes nothing new", #frames == made and regions == drawn)

XIVForeverDB.windowCursor = "game"
root, zoom = C.sample(stage)
check("Default shows the game's arrow in its place", root == panel.root and not panel.hand.shown and panel.arrow.shown)
check("at the arrow's size and color", panel.arrow.atlas == C.ARROW and near(panel.arrow.width, 40 * 0.8)
    and near(panel.arrow.height, 36 * 0.8) and panel.arrow.vertex[1] == 0.9 and panel.arrow.vertex[3] == 0.1)
check("where the game's pointer starts", panel.arrow.points.LEFT.rel == panel.button
    and panel.arrow.points.LEFT.x == 10 - 32 and panel.arrow.points.LEFT.y == 0)
XIVForeverDB.windowCursor = nil

stage.scale = 0.75
root, zoom = C.sample(stage)
check("the zoom counts the menu's own scale", zoom == 3 and near(root.scale, 3 / 0.75))
stage.scale = 1
stage:SetSize(300, 340)
root, zoom = C.sample(stage)
check("a narrow stage zooms less", zoom == 1)
stage:SetSize(100, 340)
root, zoom = C.sample(stage)
check("and shrinks below 1 when it must", near(zoom, (100 - 2 * C.PANEL.pad) / (C.PANEL.left + C.PANEL.w)))
stage:SetSize(788, 340)
check("the live hand is still hidden", not live.shown)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
