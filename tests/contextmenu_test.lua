local dir = arg[1]
local failed = false
local guard = { open = true, hits = {} }
local closureCalls = 0
local methods = {}
local noop = function() end

local function newObject(kind, name, parent)
    local o = { _ = { kind = kind, name = name, parent = parent, shown = true, alpha = 1, level = 1, points = {}, order = {},
        regions = {}, scripts = {}, color = { 1, 1, 1, 1 }, width = 0, height = 0 } }
    setmetatable(o, {
        __index = function(_, k)
            local m = methods[k]
            if m then
                return m
            end
            if type(k) == "string" and k:match("^%u") then
                return noop
            end
            return nil
        end,
        __newindex = function(t, k, v)
            if not guard.open and not (t._.name or ""):find("^XIVForever") then
                guard.hits[#guard.hits + 1] = tostring(k)
            end
            rawset(t, k, v)
        end,
    })
    if parent then
        o._.level = parent._.level + 1
    end
    return o
end

local function textWidth(o)
    local size = o._.font and o._.font._.size or 12
    return #(o._.text or "") * size / 2
end

function methods:SetScript(k, fn) self._.scripts[k] = fn end
function methods:GetScript(k) return self._.scripts[k] end
function methods:Show() self._.shown = true end
function methods:Hide() self._.shown = false end
function methods:IsShown() return self._.shown end
function methods:SetShown(v) self._.shown = v and true or false end
function methods:SetAlpha(a) self._.alpha = a end
function methods:GetAlpha() return self._.alpha end
function methods:SetFrameLevel(l) self._.level = l end
function methods:GetFrameLevel() return self._.level end
function methods:GetParent() return self._.parent end
function methods:GetObjectType() return self._.kind end
function methods:IsObjectType(kind) return self._.kind == kind end
function methods:SetPoint(p, a, b, c, d)
    local rel, relPoint, x, y
    if type(a) == "table" then
        rel, relPoint, x, y = a, b or p, c or 0, d or 0
    else
        rel, relPoint, x, y = self._.parent, p, a or 0, b or 0
    end
    if not self._.points[p] then
        self._.order[#self._.order + 1] = p
    end
    self._.points[p] = { rel = rel, relPoint = relPoint, x = x, y = y }
end
function methods:GetPoint(i)
    local p = self._.order[i]
    if p then
        local pt = self._.points[p]
        return p, pt.rel, pt.relPoint, pt.x, pt.y
    end
end
function methods:ClearAllPoints() self._.points, self._.order = {}, {} end
function methods:SetAllPoints(rel)
    self:SetPoint("TOPLEFT", rel or self._.parent, "TOPLEFT")
    self:SetPoint("BOTTOMRIGHT", rel or self._.parent, "BOTTOMRIGHT")
end
function methods:SetSize(w, h) self._.width, self._.height = w, h end
function methods:SetWidth(w) self._.width = w end
function methods:SetHeight(h) self._.height = h end
function methods:GetWidth()
    if self._.kind == "FontString" and self._.width <= 0 then
        return textWidth(self)
    end
    return self._.width
end
function methods:GetHeight() return self._.height end
function methods:GetSize() return self:GetWidth(), self._.height end
function methods:SetText(t) self._.text = t end
function methods:GetText() return self._.text end
function methods:SetTextToFit(t) self._.text = t self._.width = textWidth(self) end
function methods:GetUnboundedStringWidth() return textWidth(self) end
function methods:SetFontObject(f) self._.font = f self._.color = { unpack(f._.color) } end
function methods:SetFont(file, size) self._.file, self._.size = file, size return true end
function methods:SetTextColor(r, g, b, a) self._.color = { r, g, b, a or 1 } end
function methods:GetTextColor() return unpack(self._.color) end
function methods:SetTexture(t) self._.texture = t end
function methods:SetTexCoord(...) self._.coords = { ... } end
function methods:SetAtlas(a) self._.atlas = a end
function methods:GetAtlas() return self._.atlas end
function methods:GetRegions() return unpack(self._.regions) end
function methods:CreateTexture()
    local t = newObject("Texture", nil, self)
    self._.regions[#self._.regions + 1] = t
    return t
end
function methods:CreateFontString()
    local fs = newObject("FontString", nil, self)
    self._.regions[#self._.regions + 1] = fs
    return fs
end

CreateFrame = function(kind, name, parent)
    local o = newObject(kind, name, parent)
    if name then _G[name] = o end
    return o
end
GAMEPAD_FACE_BOTTOM, GAMEPAD_FACE_RIGHT = "PAD1", "PAD2"
BACKPACK_CONTAINER, NUM_BAG_SLOTS = 0, 4
Enum = Enum or {}
Enum.ItemQuality = { Poor = 0, Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5 }
Enum.ItemClass = { Weapon = 2, Armor = 4 }
local bag = { fight = false, known = false, padStyle = true, timers = {}, refreshed = 0, item = 15210 }
bag.items = {
    [15210] = { quality = 2, place = "INVTYPE_WEAPON", class = 2 },
    [4537] = { quality = 1, place = "", class = 0 },
    [2901] = { quality = 1, place = "INVTYPE_WEAPON", class = 2 },
    [4330] = { quality = 2, place = "INVTYPE_BODY", class = 4 },
    [19019] = { quality = 5, place = "INVTYPE_WEAPON", class = 2 },
}
InCombatLockdown = function() return bag.fight end
C_SpellBook = { IsSpellKnown = function(id) return bag.known and id == 13262 end }
C_Spell = { GetSpellName = function() return "Disenchant" end }
C_Container = { GetContainerItemID = function() return bag.item end }
C_Item = { GetItemInfo = function(id)
    local item = bag.items[id]
    return "name", "link", item.quality, 1, 1, "", "", 1, item.place, 1, 1, item.class
end }
C_Timer = { After = function(_, fn) bag.timers[#bag.timers + 1] = fn end }
InputUtil = { IsGamepadUIEnabled = function() return bag.padStyle end }
SmartNavigation = { RefreshButtonGroups = function() bag.refreshed = bag.refreshed + 1 end }
LootFrame = { IsShown = function() return bag.loot end }
GamepadMode = { FrameControlsManager = { DisableReturnToPlayerControl = function(_, frame) bag.kept = frame end } }
function methods:SetParent(parent) self._.parent = parent end
function methods:SetAttribute(k, v) self._.attributes = self._.attributes or {} self._.attributes[k] = v end
function methods:GetAttribute(k) return self._.attributes and self._.attributes[k] end
function methods:GetRect() return 10, 20, self._.width, self._.height end
function methods:GetEffectiveScale() return 1 end
function methods:Enable() self._.enabled = true end
function methods:Disable() self._.enabled = false end
CreateFont = function(name)
    local f = newObject("Font", name)
    _G[name] = f
    return f
end
UIParent = newObject("Frame", "UIParent")
GetTime = function() return 100 end
securecallfunction = function(fn, ...) return fn(...) end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
hooksecurefunc = function(target, name, fn)
    if type(target) == "string" then
        target, name, fn = _G, target, name
    end
    local orig = target[name]
    rawset(target, name, function(...)
        local r = { orig(...) }
        local was = guard.open
        guard.open = false
        fn(...)
        guard.open = was
        return unpack(r)
    end)
end

local callbacks = {}
EventRegistry = {}
function EventRegistry:RegisterCallback(event, fn, owner)
    callbacks[event] = callbacks[event] or {}
    table.insert(callbacks[event], { fn = fn, owner = owner })
end
local function trigger(event, ...)
    local was = guard.open
    guard.open = false
    for _, cb in ipairs(callbacks[event] or {}) do
        cb.fn(cb.owner, ...)
    end
    guard.open = was
end

NORMAL_FONT_COLOR = { r = 1, g = 0.82, b = 0 }
local DISABLED = { 0.5, 0.5, 0.5, 1 }
GameFontHighlight = CreateFont("GameFontHighlight")
GameFontHighlight:SetFont("Fonts\\FRIZQT__.TTF", 12)

local function attachTexture(frame)
    return frame:CreateTexture()
end

local function attachFontString(frame)
    local fs = frame:CreateFontString()
    fs:SetFontObject(GameFontHighlight)
    fs:SetWidth(150)
    return fs
end

MenuVariants = {}
function MenuVariants.CreateFontString(frame)
    local fs = attachFontString(frame)
    fs:SetPoint("LEFT")
    fs:SetHeight(20)
    return fs
end
function MenuVariants.CreateDivider(frame)
    local divider = attachTexture(frame)
    divider:SetPoint("LEFT")
    divider:SetPoint("RIGHT")
    divider:SetTexture("Interface\\Common\\UI-TooltipDivider-Transparent")
    divider:SetHeight(13)
    return divider
end
function MenuVariants.CreateSubmenuArrow(frame)
    local arrow = attachTexture(frame)
    frame.arrow = arrow
    arrow:SetPoint("RIGHT")
    arrow:SetSize(16, 16)
    arrow:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
    return arrow
end
function MenuVariants.CreateHighlight(frame)
    local highlight = attachTexture(frame)
    frame.highlight = highlight
    highlight:SetAllPoints()
    highlight:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    highlight:Hide()
    return highlight
end
function MenuVariants.CreateCheckbox(text, frame, isSelected)
    local left1 = attachTexture(frame)
    frame.leftTexture1 = left1
    left1:SetAtlas("common-dropdown-ticksquare")
    left1:SetSize(16, 16)
    local left2 = nil
    if isSelected() then
        left2 = attachTexture(frame)
        left2:SetAtlas("common-dropdown-icon-checkmark-yellow")
    end
    frame.leftTexture2 = left2
    left1:SetPoint("LEFT")
    local fs = attachFontString(frame)
    frame.fontString = fs
    fs:SetPoint("LEFT", left1, "RIGHT", 7, 1)
    fs:SetHeight(20)
    fs:SetTextToFit(text)
end
function MenuVariants.CreateRadio(text, frame, isSelected)
    local left1 = attachTexture(frame)
    frame.leftTexture1 = left1
    left1:SetPoint("LEFT")
    left1:SetAtlas(isSelected() and "common-dropdown-icon-radialtick-yellow-classic" or "common-dropdown-tickradial-classic")
    left1:SetSize(16, 16)
    local fs = attachFontString(frame)
    frame.fontString = fs
    fs:SetPoint("LEFT", left1, "RIGHT", 2, 0)
    fs:SetHeight(20)
    fs:SetTextToFit(text)
end

MenuTemplates = {}
function MenuTemplates.RecurseSetupFontString(frame)
    for _, region in ipairs(frame._.regions) do
        if region:IsObjectType("FontString") then
            local colors = { on = { region:GetTextColor() } }
            region.autoColors = colors
            region.SetTextColor = function(self, r, g, b, a)
                closureCalls = closureCalls + 1
                if not (r == DISABLED[1] and g == DISABLED[2] and b == DISABLED[3]) then
                    colors.on = { r, g, b, a or 1 }
                end
                methods.SetTextColor(self, r, g, b, a)
            end
        end
    end
end
function MenuTemplates.SetHierarchyEnabled(frame, enabled)
    for _, region in ipairs(frame._.regions) do
        if region.autoColors then
            region:SetTextColor(unpack(enabled and region.autoColors.on or DISABLED))
        end
    end
end
SmartNavigation_MarkFrameIgnored = function() end

local pools = { Button = {}, Frame = {} }
local BLIZZARD_KEYS = { "highlight", "fontString", "arrow", "divider", "leftTexture1", "leftTexture2", "GetElementDescription" }

local function acquire(kind)
    local frame = table.remove(pools[kind], 1) or CreateFrame(kind)
    return frame
end

local function release(kind, frame)
    for _, key in ipairs(BLIZZARD_KEYS) do
        rawset(frame, key, nil)
    end
    frame._.regions = {}
    frame._.parent = nil
    frame:ClearAllPoints()
    table.insert(pools[kind], frame)
end

local function measure(frame)
    local w = frame.fontString:GetWidth()
    if frame.arrow then
        w = w + 15
    end
    if frame.leftTexture1 then
        w = w + 23
    end
    return w, 20
end

local function initButton(frame, spec)
    if spec.submenu then
        MenuVariants.CreateSubmenuArrow(frame)
    end
    MenuVariants.CreateHighlight(frame)
    if spec.kind == "check" then
        MenuVariants.CreateCheckbox(spec.text, frame, function() return spec.selected end)
    elseif spec.kind == "radio" then
        MenuVariants.CreateRadio(spec.text, frame, function() return spec.selected end)
    else
        local fs = MenuVariants.CreateFontString(frame)
        frame.fontString = fs
        fs:SetTextToFit(spec.text)
    end
    if spec.color then
        frame.fontString:SetTextColor(unpack(spec.color))
    end
    local w, h
    if spec.icon then
        local icon = attachTexture(frame)
        icon:SetPoint("RIGHT")
        icon:SetSize(16, 16)
        frame.fontString:SetPoint("RIGHT", icon, "LEFT")
        spec.iconTexture = icon
        w, h = frame.fontString:GetUnboundedStringWidth() + 60, 20
    else
        w, h = measure(frame)
    end
    frame:SetSize(w, h)
    MenuTemplates.RecurseSetupFontString(frame)
    MenuTemplates.SetHierarchyEnabled(frame, not spec.disabled)
end

local function initTitle(frame, spec)
    local fs = MenuVariants.CreateFontString(frame)
    frame.fontString = fs
    fs:SetTextToFit(spec.initial)
    SmartNavigation_MarkFrameIgnored(frame)
    fs:SetTextColor(unpack(spec.color))
    if spec.name then
        fs:SetText(spec.name)
    end
    frame:SetSize(fs:GetWidth(), fs:GetHeight())
end

local function initDivider(frame)
    frame.divider = MenuVariants.CreateDivider(frame)
    SmartNavigation_MarkFrameIgnored(frame)
    frame:SetSize(1, frame.divider:GetHeight())
end

local function kindOf(spec)
    if spec.kind == "title" or spec.kind == "divider" then
        return "Frame"
    end
    return "Button"
end

local function init(frame, spec)
    frame:SetSize(1, 1)
    if spec.kind == "title" then
        initTitle(frame, spec)
    elseif spec.kind == "divider" then
        initDivider(frame)
    else
        initButton(frame, spec)
    end
end

local function layout(menu)
    local width = 50
    menu.asked = {}
    for i, frame in ipairs(menu.frames) do
        menu.asked[i] = frame:GetWidth()
        width = math.max(width, frame:GetWidth())
    end
    width = width + menu.pad
    for _, frame in ipairs(menu.frames) do
        frame:SetWidth(width)
    end
    menu.width = width
end

local proxy = CreateFrame("Frame")
proxy._.level = 40
rawset(proxy, "FrameGlow", { GlowTexture = newObject("Texture") })
rawset(proxy, "footer", {})
rawset(proxy, "FocusGamepad", function(self)
    self.footer.inputLegend = self.footer.inputLegend or newObject("Frame")
end)

local function openMenu(specs, pad)
    local menu = { proxy = proxy, frames = {}, specs = specs, pad = pad }
    proxy._.regions = {}
    proxy.GetInset = function() return { left = 8, top = 8, right = 8, bottom = 15 } end
    proxy.GetChildExtentPadding = function() return { width = pad, height = 0 } end
    menu.background = proxy:CreateTexture()
    menu.background:SetAtlas("common-dropdown-bg")
    for i, spec in ipairs(specs) do
        local frame = acquire(kindOf(spec))
        frame._.parent = proxy
        frame.GetElementDescription = function() return spec end
        menu.frames[i] = frame
        init(frame, spec)
    end
    layout(menu)
    proxy:Show()
    trigger("MenuProxy.OnShow", proxy)
    proxy:FocusGamepad()
    return menu
end

local function refresh(menu)
    for i, frame in ipairs(menu.frames) do
        frame._.regions = {}
        init(frame, menu.specs[i])
    end
    layout(menu)
end

local function closeMenu(menu)
    trigger("MenuProxy.OnClose", proxy)
    proxy:Hide()
    for i, frame in ipairs(menu.frames) do
        release(kindOf(menu.specs[i]), frame)
    end
    proxy.GetInset, proxy.GetChildExtentPadding = nil, nil
end

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end

local source = assert(io.open(dir .. "/MenuView.lua")):read("*a")
local PARTS = assert(loadstring("return " .. source:match("view%.PARTS = (%b{})")))()

local function threeSlice(parent, layer, part, rect, cap)
    local slice = { left = parent:CreateTexture(), middle = parent:CreateTexture(), right = parent:CreateTexture() }
    slice.ratio = cap / (rect[4] - rect[3])
    return slice
end

GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
ns.watchFonts = function(fn) ns.fontWatcher = fn end
ns.MenuView = {
    TEXTURES = "Interface\\AddOns\\XIVForever_Media\\Textures\\Menu\\",
    FONT_BODY = "Interface\\AddOns\\XIVForever_Media\\Fonts\\AxisRegular.ttf",
    TEXT_LIFT = 1,
    GOLD = { 0.87, 0.76, 0.52 },
    shadow = 1,
    PARTS = PARTS,
    draw = {
        image = function(parent, layer, part, rect)
            local t = parent:CreateTexture()
            t:SetTexture("Interface\\AddOns\\XIVForever_Media\\Textures\\Menu\\" .. part.file)
            t:SetTexCoord(rect[1] / part.w, rect[2] / part.w, rect[3] / part.h, rect[4] / part.h)
            return t
        end,
        threeSlice = threeSlice,
        showThree = function(slice, shown)
            slice.left:SetShown(shown)
            slice.middle:SetShown(shown)
            slice.right:SetShown(shown)
        end,
    },
}
ns.Layout = { snap = function(value) return value end }
ns.Binds = { ITEM_MENU = "item-menu", claims = {} }
function ns.Binds.claim(name, keys) ns.Binds.claims[name] = keys end
function ns.Binds.release(name) ns.Binds.claims[name] = nil end
ns.Pad = { allVariants = function(key) return { key, "SHIFT-" .. key } end }
load("Window.lua")
load("HudMenu.lua")
load("ItemMenu.lua")
load("ContextMenu.lua")

local function check(label, cond, detail)
    print((cond and "ok   " or "FAIL ") .. label .. ((not cond and detail) and (" (" .. detail .. ")") or ""))
    if not cond then
        failed = true
    end
end
local function fire(event, ...)
    local was = guard.open
    guard.open = false
    for _, fn in ipairs(ns.handlers[event] or {}) do fn(event, ...) end
    guard.open = was
end
local function near(a, b) return math.abs(a - b) < 0.001 end
local function colorIs(fs, c) local r, g, b = fs:GetTextColor() return near(r, c[1]) and near(g, c[2]) and near(b, c[3]) end
local function shownMarks(frame)
    local marks = ns.ContextMenu.marks[frame]
    return marks and marks.frame._.shown and marks or nil
end
local function onlyLeft(fs, x)
    local p = fs._.points.LEFT
    return #fs._.order == 1 and p and p.relPoint == "LEFT" and p.x == x and p.y == 1
end

local toc = assert(io.open(dir .. "/XIVForever.toc")):read("*a")
check("the toc loads ContextMenu.lua after WindowCursor.lua", toc:find("WindowCursor%.lua\r?\nItemMenu%.lua\r?\nContextMenu%.lua") ~= nil)
check("context menus default to the XIV Forever look", ns.DEFAULTS.contextMenus == "ffxiv")

XIVForeverDB = {}
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")

local C, H = ns.ContextMenu, ns.HudMenu
local font = XIVForeverContextMenuFont
check("a named font holds Axis at the menu's text size", font == C.font
    and font._.file == ns.MenuView.FONT_BODY and font._.size == 14)
check("a shown warm-up label uses it so the first menu measures right", C.warm._.font == font and C.warm._.shown
    and C.warm._.text ~= nil)
check("text colors go through the widget method, not a menu's cached setter", C.setTextColor == methods.SetTextColor)
check("the hooks are in", #callbacks["MenuProxy.OnShow"] == 1 and #callbacks["MenuProxy.OnClose"] == 1)

local CLASS = { 1, 0.49, 0.04, 1 }
local RED = { 1, 0.1, 0.1, 1 }
local STAR = { 1, 0.92, 0, 1 }
local specs = {
    { kind = "title", name = "Young Nightsaber", color = CLASS },
    { kind = "button", text = "Set Focus" },
    { kind = "button", text = "Raid Target Icon", submenu = true },
    { kind = "button", text = "Invite", disabled = true },
    { kind = "button", text = "Report Player", color = RED },
    { kind = "divider" },
    { kind = "title", initial = "Other Options", color = { 1, 0.82, 0, 1 } },
    { kind = "check", text = "Lock Frame", selected = true },
    { kind = "radio", text = "Star", icon = true, color = STAR },
}
local menu = openMenu(specs, 20)
local f = menu.frames
local skin = C.skins[proxy]

check("entries switch to the menu font", f[2].fontString._.font == font and f[8].fontString._.font == font)
check("labels sit 17 in, one unit above the middle", onlyLeft(f[2].fontString, 17) and onlyLeft(f[3].fontString, 17))
check("a check box pushes its label past the box", onlyLeft(f[8].fontString, 37) and onlyLeft(f[9].fontString, 37))
check("rows are 22 tall", f[2]._.height == 22 and f[8]._.height == 22 and f[9]._.height == 22)
local asked = menu.asked
check("rows ask for 17 + text + 39, less the menu's own padding", near(asked[2], 17 + 9 * 7 + 39 - 20)
    and near(asked[3], 17 + 16 * 7 + 39 - 20) and near(asked[4], 17 + 6 * 7 + 39 - 20))
check("a box row adds the box and its gap", near(asked[8], 37 + 10 * 7 + 39 - 20))
check("an initializer's own extra width still counts", near(asked[9], math.max(37 + 4 * 7 + 39, 4 * 7 + 60) - 20))
check("titles ask for their indent each side of the text", near(asked[1], 2 * C.TITLE_X + 16 * 7 - 20)
    and near(asked[7], 2 * C.TITLE_X + 13 * 7 - 20))
check("dividers leave the width alone", asked[6] == 1)
check("the widest row sets the menu width", near(menu.width, 17 + 16 * 7 + 39))
refresh(menu)
check("a refresh asks for the same widths", near(menu.width, 17 + 16 * 7 + 39) and near(menu.asked[2], asked[2])
    and near(menu.asked[1], asked[1]))

check("the game's highlight art is cleared", f[2].highlight._.texture == nil and f[9].highlight._.texture == nil)
check("the game's submenu arrow hides and the art's arrow shows in the slot", not f[3].arrow._.shown
    and shownMarks(f[3]) and shownMarks(f[3]).arrow._.shown and shownMarks(f[3]).arrow._.points.CENTER.relPoint == "RIGHT"
    and shownMarks(f[3]).arrow._.points.CENTER.x == -24)
check("rows without a submenu show no arrow", not shownMarks(f[2]).arrow._.shown)
check("a checked box shows the art's checked box", not f[8].leftTexture1._.shown and not f[8].leftTexture2._.shown
    and shownMarks(f[8]).box._.shown and shownMarks(f[8]).box._.texture:find("Check$")
    and near(shownMarks(f[8]).box._.coords[1], 0.5))
check("an empty radio shows the art's empty ring", not f[9].leftTexture1._.shown
    and shownMarks(f[9]).box._.texture:find("Radio$") and near(shownMarks(f[9]).box._.coords[1], 0))
check("a raid marker icon moves into the arrow slot", specs[9].iconTexture._.points.CENTER
    and specs[9].iconTexture._.points.CENTER.x == -24 and #specs[9].iconTexture._.order == 1)

check("plain entries turn warm white", colorIs(f[2].fontString, H.TEXT) and colorIs(f[3].fontString, H.TEXT))
check("disabled entries turn grey", colorIs(f[4].fontString, H.OFF))
check("colored entries keep their color", colorIs(f[5].fontString, RED) and colorIs(f[9].fontString, STAR))
check("the menu's cached enabled color is left alone", f[2].fontString.autoColors.on[1] == 1
    and f[2].fontString.autoColors.on[3] == 1)

check("titles switch font and sit 8 left of the entries", C.TITLE_X == 17 - 8 and f[1].fontString._.font == font
    and onlyLeft(f[1].fontString, C.TITLE_X)
    and f[1].fontString._.height == 22)
check("a gold section title turns the menu gold", colorIs(f[7].fontString, ns.MenuView.GOLD))
check("a class-colored name keeps its class color", colorIs(f[1].fontString, CLASS))
check("dividers shrink to a 6-unit row with the art's line", f[6].divider._.height == 6 and f[6].divider._.alpha == 0
    and shownMarks(f[6]) and shownMarks(f[6]).line.middle._.shown and not shownMarks(f[6]).arrow._.shown)

check("the menu's own background hides", not menu.background._.shown)
check("the gamepad glow hides", proxy.FrameGlow.GlowTexture._.alpha == 0)
check("so do the game's button hints", proxy.footer.inputLegend._.alpha == 0)
local frame = skin.frame
local tl, br = frame._.points.TOPLEFT, frame._.points.BOTTOMRIGHT
check("the box shows behind the rows", frame._.shown and frame._.parent == proxy and frame._.level == proxy._.level)
check("its edge sits 5.5 above the first row and below the last", tl.rel == proxy and tl.x == 2 and near(tl.y, 2.5)
    and br.rel == proxy and br.x == -2 and near(br.y, 0.5))

local update = frame._.scripts.OnUpdate
check("no band shows before the cursor lands", (update(frame) or true) and not skin.band.left._.shown)
f[2].highlight:Show()
f[2].highlight:SetAlpha(1)
update(frame)
local band = skin.band
check("the dark band follows the game's highlight", band.left._.shown and band.rest._.shown
    and band.left._.points.TOPLEFT.rel == f[2] and band.left._.points.TOPLEFT.x == 2
    and band.rest._.points.BOTTOMRIGHT.rel == f[2] and band.rest._.points.BOTTOMRIGHT.x == -2
    and band.left._.width == 16)
check("at the art's alpha", near(band.left._.alpha, 214 / 255) and near(band.rest._.alpha, 214 / 255))
f[2].highlight:Hide()
f[4].highlight:Show()
f[4].highlight:SetAlpha(0.4)
update(frame)
check("a disabled row's band dims like the game's", band.left._.points.TOPLEFT.rel == f[4]
    and near(band.left._.alpha, 214 / 255 * 0.4))
f[4].highlight:Hide()
update(frame)
check("and goes when the cursor leaves", not band.left._.shown and not band.rest._.shown)
check("leaving no row lit", C.lit == nil)

f[2].highlight:Show()
update(frame)
f[5].highlight:Show()
update(frame)
check("with two rows lit, the band takes the newer one", band.left._.points.TOPLEFT.rel == f[5] and C.lit == f[5])
update(frame)
check("and keeps it", band.left._.points.TOPLEFT.rel == f[5] and C.lit == f[5])
f[5].highlight:Hide()
update(frame)
check("when that one goes, the band falls back to the row still lit", band.left._.points.TOPLEFT.rel == f[2] and C.lit == f[2])
f[2].highlight:Hide()
update(frame)

specs[8].selected = false
local before = #skin.rows
refresh(menu)
check("a refresh redraws the box empty", shownMarks(f[8]).box._.texture:find("Check$")
    and near(shownMarks(f[8]).box._.coords[1], 0))
check("without adding rows twice", #skin.rows == before and #skin.titles == 2)
check("and keeps the layout", near(menu.width, 168) and f[8].fontString._.font == font)
check("titles come back gold after a refresh", colorIs(f[7].fontString, ns.MenuView.GOLD))
check("the glow stays hidden", proxy.FrameGlow.GlowTexture._.alpha == 0)

local reused = { f[1], f[6], f[3] }
check("an open menu's buttons count as rows for the window cursor", C.isRow(reused[3]) and not C.isRow(proxy))
f[2].highlight:Show()
update(frame)
closeMenu(menu)
check("closing hides the box and gives the glow back", not frame._.shown and proxy.FrameGlow.GlowTexture._.alpha == 1)
check("and hides every mark", not shownMarks(reused[2]) and not shownMarks(reused[3]))
check("and forgets the rows", next(C.owner) == nil and #skin.rows == 0 and #skin.frames == 0 and not C.isRow(reused[3])
    and C.lit == nil and next(skin.shown) == nil)

XIVForeverDB.contextMenus = "game"
local plain = openMenu({
    { kind = "title", initial = "Ignore", color = { 1, 0.82, 0, 1 } },
    { kind = "divider" },
    { kind = "button", text = "Whisper" },
    { kind = "button", text = "Invite", submenu = true },
}, 20)
local g = plain.frames
check("Default leaves the reused frames to the game", g[1] == reused[1] and g[2] == reused[2] and g[4] == reused[3])
check("with the game's font and highlight", g[3].fontString._.font == GameFontHighlight
    and g[3].highlight._.texture == "Interface\\QuestFrame\\UI-QuestTitleHighlight")
check("the game's divider and arrow", g[2].divider._.height == 13 and g[2].divider._.alpha == 1 and g[4].arrow._.shown)
check("and no marks from the last menu", not shownMarks(g[1]) and not shownMarks(g[2]) and not shownMarks(g[4]))
check("the game's colors", colorIs(g[1].fontString, { 1, 0.82, 0 }) and colorIs(g[3].fontString, { 1, 1, 1 }))
check("its background and glow", plain.background._.shown and proxy.FrameGlow.GlowTexture._.alpha == 1
    and not frame._.shown)
check("and its button hints", proxy.footer.inputLegend._.alpha == 1)
check("no game sizes change", g[3]._.width == plain.width and plain.width == 6 * 6 + 15 + 20)
closeMenu(plain)
XIVForeverDB.contextMenus = nil

local function later()
    local timers = bag.timers
    bag.timers = {}
    for _, fn in ipairs(timers) do fn() end
end
local entries = { { kind = "button", text = "Destroy" }, { kind = "button", text = "Share in Chat" } }
local slotButton = newObject("ItemButton")
rawset(slotButton, "GetSlotAndBagID", function() return 7, bag.at or 2 end)
rawset(proxy, "GetOwnerRegion", function() return bag.owner end)
local function rowIn(item, at)
    bag.item, bag.at = item, at
    local opened = openMenu(entries, 20)
    local on = ns.ItemMenu.proxy == proxy
    closeMenu(opened)
    later()
    return on
end

bag.owner = slotButton
check("without the profession an item's menu stays the game's", not rowIn(15210))
bag.known = true
bag.owner = proxy
check("and so does any menu that isn't an item's", not rowIn(15210))
bag.owner = nil
check("or has no owner", not rowIn(15210))
bag.owner = slotButton
check("a green weapon gets Disenchant", rowIn(15210))
check("food, a white weapon, a shirt and a legendary don't", not rowIn(4537) and not rowIn(2901) and not rowIn(4330) and not rowIn(19019))
check("nor does the same weapon in the bank", not rowIn(15210, 6))
bag.fight = true
check("nor any item in a fight", not rowIn(15210))
bag.fight = false

bag.item, bag.at, bag.refreshed = 15210, 2, 0
local items = openMenu(entries, 20)
local row, cast, press = XIVForeverDisenchantRow, XIVForeverDisenchant, XIVForeverDisenchantPress
check("the row sits under the menu's last one", row._.shown and row._.parent == proxy and row.fontString._.text == "Disenchant"
    and row._.points.TOPLEFT.relPoint == "BOTTOMLEFT" and row._.points.TOPLEFT.y == 15 and row._.height == H.ROW_H)
check("in the menu's font and colour", row.fontString._.font == font and colorIs(row.fontString, H.TEXT) and not row.back._.shown)
check("and the box grows by one row", frame._.points.BOTTOMRIGHT.y == 15 - H.PAD - H.FRAME.bottom - H.ROW_H)
check("it counts as a row for the window cursor", C.isRow(row))
later()
check("the game's cursor looks for its buttons again", bag.refreshed == 1)
row._.scripts.OnEnter(row)
check("on the row, A presses ours in every variant", ns.Binds.claims["item-menu"].PAD1 == "XIVForeverDisenchantPress"
    and ns.Binds.claims["item-menu"]["SHIFT-PAD1"] == "XIVForeverDisenchantPress")
check("aimed at the item under the menu", cast:GetAttribute("spell") == 13262 and cast:GetAttribute("target-bag") == 2
    and cast:GetAttribute("target-slot") == 7)
check("the press closes the menu, then casts", press:GetAttribute("macrotext")
    == "/click InputFunctionBindingButton_PAD2 LeftButton 1\n/click XIVForeverDisenchant LeftButton 1")
check("and the mouse presses the same button", press._.shown and not cast._.shown)
row._.scripts.OnLeave(row)
later()
check("off the row, A is the game's again", ns.Binds.claims["item-menu"] == nil and not press._.shown)
row._.scripts.OnEnter(row)
closeMenu(items)
later()
check("closing the menu puts the row away", not row._.shown and row._.parent == UIParent and ns.Binds.claims["item-menu"] == nil
    and not press._.shown and next(C.owner) == nil)

items = openMenu(entries, 20)
row._.scripts.OnEnter(row)
fire("PLAYER_REGEN_DISABLED")
check("a fight greys the row out", not row._.enabled and colorIs(row.fontString, H.OFF) and not press._.shown)
closeMenu(items)
later()

XIVForeverDB.contextMenus = "game"
items = openMenu(entries, 20)
check("with the game's menus the row wears the game's look", row._.shown and row._.enabled and row.back._.shown
    and row.fontString._.font == GameFontHighlight and row.highlight._.texture == "Interface\\QuestFrame\\UI-QuestTitleHighlight")
closeMenu(items)
later()
XIVForeverDB.contextMenus = nil

bag.loot = true
local function hear(...) row._.scripts.OnEvent(row, ...) end
hear("LOOT_OPENED", false)
later()
check("other loot windows hand the controls back as the game does", bag.kept == nil)
hear("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 133)
hear("LOOT_OPENED", false)
later()
check("so does one after another spell", bag.kept == nil)
hear("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 13262)
hear("LOOT_OPENED", false)
later()
check("a disenchant's loot window hands them back to the bags", bag.kept == LootFrame)

check("no Lua field was written on a game object", #guard.hits == 0, table.concat(guard.hits, ", "))
guard.open = false
proxy.probe = true
guard.open = true
check("the write guard catches a write", guard.hits[#guard.hits] == "probe")
rawset(proxy, "probe", nil)
table.remove(guard.hits)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
