local dir = arg[1]
local now = 100
local frames = {}
local failed = false
local timers = {}

local secretMeta = { __secret = true }
local function secret(v) return setmetatable({ v = v }, secretMeta) end
issecretvalue = function(v) return type(v) == "table" and getmetatable(v) == secretMeta end

local function newObject(kind, name, parent)
    local o = { kind = kind, name = name, parent = parent, scripts = {}, shown = kind ~= "Frame" or true, alpha = 1,
        scale = 1, points = {}, level = 1, events = {}, min = 0, max = 1, value = 0, mouse = true }
    setmetatable(o, { __index = function(_, k)
        if type(k) == "string" and k:match("^%u") then
            return function() end
        end
        return nil
    end })
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:SetAttribute(k, v) self.attrs = self.attrs or {} self.attrs[k] = v end
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:SetShown(v) self.shown = v and true or false end
    function o:IsShown() return self.shown end
    function o:IsVisible()
        local f = self
        while f do
            if not f.shown then return false end
            f = f.parent
        end
        return true
    end
    function o:SetAlpha(a) self.alpha = a end
    function o:SetAlphaFromBoolean(b, t, f) self.alphaFrom = { b, t, f } end
    function o:SetScale(s) self.scale = s end
    function o:GetScale() return self.scale end
    function o:GetEffectiveScale()
        if self.parent then return (self.scale or 1) * self.parent:GetEffectiveScale() end
        return self.scale or 1
    end
    function o:GetLeft() return 0 end
    function o:GetRight() return 0 end
    function o:GetTop() return 0 end
    function o:GetCenter() return 0, self.centerY or 0 end
    function o:GetRect()
        if self.rect then return unpack(self.rect) end
    end
    function o:GetPoint()
        for point, v in pairs(self.points) do return point, v[1], v[2], v[3], v[4] end
    end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel, relPoint, x, y } end
    function o:ClearAllPoints() self.points = {} end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:SetWidth(w) self.width = w end
    function o:SetHeight(h) self.height = h end
    function o:GetWidth() return self.width end
    function o:GetSize() return self.width, self.height end
    function o:GetHeight() return self.height end
    function o:SetFrameLevel(l) self.level = l end
    function o:GetFrameLevel() return self.level end
    function o:SetParent(p) self.parent = p end
    function o:GetParent() return self.parent end
    function o:EnableMouse(v) self.mouse = v end
    function o:CreateTexture()
        local texture = newObject("Texture", nil, self)
        self.textures = self.textures or {}
        self.textures[#self.textures + 1] = texture
        return texture
    end
    function o:CreateMaskTexture() return newObject("MaskTexture", nil, self) end
    function o:AddMaskTexture(m) self.mask = m end
    function o:CreateFontString() return newObject("FontString", nil, self) end
    function o:SetFont(path, size, flags)
        self.font, self.size, self.flags = path, size, flags
        return fontsLoading[path] == nil
    end
    function o:SetShadowOffset(x, y) self.shadow = { x, y } end
    function o:SetText(t) assert(self.font, "FontString:SetText(): Font not set") self.text = t end
    function o:SetFormattedText(fmt, v)
        if issecretvalue(v) then self.text = "secret" self.secretText = v return end
        self.text = string.format(fmt, v)
    end
    function o:SetTextColor(r, g, b, a) self.color = { r, g, b, a } end
    function o:SetVertexColor(r, g, b, a) self.color = { r, g, b, a } self.colorFrom = nil end
    function o:SetVertexColorFromBoolean(b, t, f) self.colorFrom = { b, t, f } end
    function o:SetStatusBarColor(r, g, b) self.color = { r, g, b } end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:RegisterUnitEvent(event, a, b) self.events[event] = { a, b } end
    function o:SetTimerDuration(d, interpolation, direction) self.timer = { d = d, direction = direction } end
    function o:SetMinMaxValues(a, b) self.min, self.max, self.timer = a, b, nil end
    function o:SetValue(v, ease) self.value, self.ease, self.timer = v, ease, nil end
    function o:GetStatusBarTexture()
        self.fill = self.fill or newObject("Texture", nil, self)
        return self.fill
    end
    function o:SetOrientation(v) self.orientation = v end
    function o:SetReverseFill(v) self.reverse = v end
    function o:CreateAnimationGroup()
        local g = newObject("AnimationGroup", nil, self)
        g.playing = false
        function g:Play() self.playing = true self.plays = (self.plays or 0) + 1 end
        function g:Stop() self.playing = false end
        function g:IsPlaying() return self.playing end
        function g:CreateAnimation(kind) return newObject(kind, nil, self) end
        return g
    end
    return o
end

local containers = {}
CreateFrame = function(kind, name, parent, template)
    local o = newObject(kind, name, parent)
    if kind == "AuraContainer" then
        o.template = template
        o.groups = {}
        o.enabled = false
        o.updates = 0
        function o:SetUnit(u) self.unit = u end
        local function newSlot(owner, init)
            local slot = CreateFrame("AuraButton", nil, owner)
            function slot:SetIcon(t) self.icon = t end
            function slot:SetDurationText(fs, opts) self.duration = fs self.durationOptions = opts end
            function slot:ClearDurationText() self.duration = nil self.durationOptions = nil end
            function slot:SetApplicationCount(fs) self.count = fs end
            function slot:SetCancelAuraButtons(buttons) self.cancel = buttons end
            function slot:SetTooltipAnchorPoint(point) self.tooltip = point end
            slot.dispels = {}
            function slot:AddDispelTypeTexture(texture, opts)
                self.dispel = self.dispel or { texture = texture, options = opts }
                self.dispels[#self.dispels + 1] = { texture = texture, options = opts }
            end
            function slot:RemoveDispelTypeTexture(texture)
                for i, entry in ipairs(self.dispels) do
                    if entry.texture == texture then table.remove(self.dispels, i) break end
                end
                self.removed = (self.removed or 0) + 1
            end
            init(slot)
            return slot
        end
        function o:AddAuraGroup(key, filter, options)
            self.groups[key] = { filter = filter, options = options, slot = newSlot(self, options.initializeFrame),
                enabled = true }
        end
        function o:SetAuraGroupEnabled(key, v) self.groups[key].enabled = v end
        function o:SetAuraGroupLayout(key, layout) self.groups[key].options.layout = layout end
        function o:SetAuraGroupSortMethod(key, method, direction)
            self.groups[key].sort = method
            self.groups[key].direction = direction
        end
        o.enchants = {}
        function o:AddItemEnchantment(which, options) self.enchants[which] = newSlot(self, options.initializeFrame) end
        function o:SetItemEnchantmentLayout(layout) self.enchantLayout = layout end
        o.enchantOn = {}
        function o:SetItemEnchantmentEnabled(which, v) self.enchantOn[which] = v end
        function o:SetFlowLayoutMaximumLineSize(size) self.lineSize = size end
        function o:SetFlowLayoutPadding(left, right, top, bottom) self.padding = { left, right, top, bottom } end
        function o:SetFlowLayoutAnchorPoint(point) self.flowAnchor = point end
        function o:SetFlowLayoutGrowthDirection(along, down) self.growth = { along, down } end
        function o:SetAuraGroupFilterString(key, filter) self.groups[key].filter = filter end
        function o:SetEnabled(v) self.enabled = v end
        function o:UpdateAllAuras() self.updates = self.updates + 1 end
        containers[#containers + 1] = o
    end
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject("Frame", "UIParent")
function UIParent:GetEffectiveScale() return 768 / 1080 end
GetPhysicalScreenSize = function() return 1920, 1080 end
function UIParent:GetWidth() return 1920 end
function UIParent:GetHeight() return 1080 end
GetTime = function() return now end
fontsLoading = {}
securecallfunction = function(fn, ...) return fn(...) end
local watched = {}
local hooks = {}
hooksecurefunc = function(name, fn) hooks[name] = fn end
RegisterUnitWatch = function(frame) watched[frame] = true end
UnregisterUnitWatch = function(frame) watched[frame] = nil end
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
Enum = {
    StatusBarTimerDirection = { ElapsedTime = 0, RemainingTime = 1 },
    StatusBarInterpolation = { Immediate = 0, ExponentialEaseOut = 1 },
    LuaCurveType = { Linear = 0, Step = 1, Cosine = 2 },
    DurationTextBindingProperty = { RemainingDuration = 0 },
    CustomAuraButtonDispelTypeTextureStyle = { PreserveAsset = 3, CustomAsset = 4 },
}
RAID_CLASS_COLORS = {}
for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }) do
    RAID_CLASS_COLORS[class] = { r = #class / 10, g = 0.5, b = 0.25 }
end
local DISPEL_COLORS = {
    None = { r = 0.8, g = 0, b = 0 }, Magic = { r = 0.2, g = 0.6, b = 1 }, Curse = { r = 0.6, g = 0, b = 1 },
    Disease = { r = 0.6, g = 0.4, b = 0 }, Poison = { r = 0, g = 0.6, b = 0 },
}
AuraUtil = {
    SetAuraBorderColor = function(region, dispel) region.dispelColor = dispel or "None" end,
    GetDebuffDisplayInfoTable = function()
        local out = {}
        for name, color in pairs(DISPEL_COLORS) do out[name] = { color = color } end
        return out
    end,
}
CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end
C_DurationUtil = { CreateDuration = function()
    return { SetTimeFromStart = function(self, start, length) self.start, self.length = start, length end }
end }
CurveConstants = { ScaleTo100 = "ScaleTo100" }
AnchorUtil = { FlowDirection = { Right = 1, Down = 2, Left = 3 } }
local function newCurve()
    local c = { points = {} }
    function c:SetType(t) self.type = t end
    function c:AddPoint(x, color) self.points[#self.points + 1] = { x = x, color = color } end
    function c:ClearPoints() self.points = {} end
    return c
end
C_CurveUtil = { CreateColorCurve = newCurve, CreateCurve = newCurve }
C_StringUtil = { CreateNumericRuleFormatter = function()
    return { breakpoints = {}, AddBreakpoint = function(self, b) self.breakpoints[#self.breakpoints + 1] = b end }
end }
local loaded = {}
C_AddOns = { IsAddOnLoaded = function(name) return loaded[name] or false end }
C_Timer = { After = function(seconds, fn) timers[#timers + 1] = { at = now + seconds, fn = fn } end }
local combat = false
InCombatLockdown = function() return combat end
rawset(_G, "TargetFrame", newObject("Button", "TargetFrame", UIParent))
rawset(_G, "FocusFrame", newObject("Button", "FocusFrame", UIParent))
AuraContainerItemEnchantmentSlot = { MainHand = 0, OffHand = 1, Ranged = 2 }
AuraContainerSortMethod = { Default = 0, ExpirationOnly = 5, NameOnly = 7 }
AuraContainerSortDirection = { Normal = 0, Reverse = 1 }
local registry = {}
EventRegistry = { RegisterCallback = function(_, event, fn) registry[event] = fn end }
GamepadMode = { FrameControlsManager = { isUIFocused = false } }
local function newAuraFrame(name)
    local frame = newObject("Frame", name, UIParent)
    frame.auraFrames = {}
    for index = 1, 2 do
        local button = newObject("Button", nil, frame)
        function button:IsObjectType(kind) return kind == "Button" end
        frame.auraFrames[index] = button
    end
    rawset(_G, name, frame)
    return frame
end
newAuraFrame("BuffFrame").CollapseAndExpandButton = newObject("CheckButton", nil, BuffFrame)
newAuraFrame("DebuffFrame")

local units = {}
local function unitOf(u) return units[u] end
UnitExists = function(u) return unitOf(u) ~= nil end
UnitName = function(u) return unitOf(u).name end
UnitLevel = function(u) return unitOf(u).level end
UnitHealth = function(u) return unitOf(u).hp end
UnitHealthMax = function(u) return unitOf(u).max end
UnitHealthPercent = function(u, predicted, curve)
    assert(curve == "ScaleTo100")
    local x = unitOf(u)
    if x.secretHp then return secret(x.hp / x.max * 100) end
    return x.hp / x.max * 100
end
UnitCanAttack = function(_, u) return unitOf(u).hostile or false end
UnitAffectingCombat = function(u)
    if u == "player" then return combat end
    return unitOf(u).fighting or false
end
UnitPlayerControlled = function(u) return unitOf(u).player or false end
UnitIsPlayer = function(u) return unitOf(u).player or false end
UnitClass = function(u) local class = unitOf(u).class return class, class end
GetRaidTargetIndex = function(u) return unitOf(u).mark end
SetRaidTargetIconTexture = function(t, i) t.raidIndex = i end
UnitCastingInfo = function(u)
    local c = unitOf(u).cast
    if not c or c.channel then return nil end
    return c.name, c.name, 1, 0, 0, false, "Cast-1", c.locked, 1
end
UnitChannelInfo = function(u)
    local c = unitOf(u).cast
    if not c or not c.channel then return nil end
    return c.name, c.name, 1, 0, 0, false, c.locked, 1
end
UnitCastingDuration = function(u) return { cast = u } end
UnitChannelDuration = function(u) return { channel = u } end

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
local mover = frames[#frames]
ns.CastBar = { TEXT_COLOR = { 0.965, 0.949, 0.922 }, EDGE_COLOR = { 0.706, 0.592, 0.251 } }
load("DotSpells.lua")
load("Dots.lua")
load("Trails.lua")
load("TargetBar.lua")
load("BuffCategories.lua")
ChatFrame1 = newObject("Frame", "ChatFrame1", UIParent)
load("StatusInfo.lua")

local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end
local bar = ns.TargetBar
local target, focus = bar.target, bar.focus
local unitEvents = nil
for _, f in ipairs(frames) do if f.events.UNIT_HEALTH then unitEvents = f end end
local function unitEvent(e, unit) unitEvents.scripts.OnEvent(unitEvents, e, unit) end
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function run(seconds)
    now = now + seconds
    local due = timers
    timers = {}
    for _, t in ipairs(due) do
        if t.at <= now then t.fn() else timers[#timers + 1] = t end
    end
end
local function near(a, b) return math.abs(a - b) < 0.001 end
local function same(color, c) return near(color[1], c[1]) and near(color[2], c[2]) and near(color[3], c[3]) end
local function glowsMatch(text)
    for _, g in ipairs(text.glows) do
        if g.text ~= text.fs.text then return false end
    end
    return #text.glows == 8
end

check("the status bar defaults to XIV+ edges, time left order, proportional digits and shadowed counts",
    ns.DEFAULTS.statusEdges == "plus" and ns.DEFAULTS.statusSort == "time" and ns.DEFAULTS.statusDigits == "proportional"
    and ns.DEFAULTS.statusCountEdge == "shadow")
XIVForeverDB = { targetDots = false, statusEdges = "xiv", statusSort = "default", statusDigits = "fixed", statusCountEdge = "xiv",
    settingsVersion = ns.SETTINGS_VERSION }
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")

check("nothing shows without a target", not target.holder.shown and not focus.holder.shown)
check("both bars are on by default", target.on and focus.on)
local openMenu = newObject("Frame", "Menu")
Menu = { GetManager = function() return { GetOpenMenu = function() return openMenu end } end }
target.holder:Show()
target.holder.centerY = 1000 / target.holder:GetEffectiveScale()
target.tot.gauge.frame.centerY = target.holder.centerY
hooks.TargetFrame_OpenMenu(TargetFrame)
check("the controller's target menu opens to the right of the target bar, as the game's does beside its frame",
    openMenu.points.TOPLEFT and openMenu.points.TOPLEFT[1] == target.holder and openMenu.points.TOPLEFT[2] == "TOPRIGHT")
check("and hangs down from a bar in the top half, so a long menu clears the screen's top edge",
    openMenu.points.LEFT == nil and openMenu.points.BOTTOMLEFT == nil)
target.tot.frame:Show()
hooks.TargetFrame_OpenMenu(TargetFrame)
check("and past the target's target when that shows", openMenu.points.TOPLEFT[1] == target.tot.gauge.frame)
target.tot.frame:Hide()
openMenu:ClearAllPoints()
focus.holder.centerY = 100 / focus.holder:GetEffectiveScale()
_G.XIVForeverFocusBarClick.scripts.PostClick(_G.XIVForeverFocusBarClick, "RightButton")
check("a right-click's menu opens beside its own bar too, growing up from a bar in the bottom half",
    openMenu.points.BOTTOMLEFT and openMenu.points.BOTTOMLEFT[1] == focus.holder and openMenu.points.BOTTOMLEFT[2] == "BOTTOMRIGHT")
focus.tot.frame:Show()
_G.XIVForeverFocusBarClick.scripts.PostClick(_G.XIVForeverFocusBarClick, "RightButton")
check("and still beside the bar with the focus's target under it", openMenu.points.BOTTOMLEFT[1] == focus.holder)
XIVForeverDB.focusTotSpot = "right"
bar.changed()
focus.tot.frame:Show()
focus.tot.gauge.frame.centerY = focus.holder.centerY
openMenu:ClearAllPoints()
_G.XIVForeverFocusTargetClick.scripts.PostClick(_G.XIVForeverFocusTargetClick, "RightButton")
check("but past the focus's target when that sits on the right", openMenu.points.BOTTOMLEFT[1] == focus.tot.gauge.frame)
XIVForeverDB.focusTotSpot = nil
bar.changed()
focus.tot.frame:Hide()
target.holder:Hide()
check("the game's target and focus frames are veiled, not hidden, and shrunk to a speck so no part catches the mouse",
    TargetFrame.parent == bar.veil and FocusFrame.parent == bar.veil and bar.veil.alpha == 0 and bar.veil.shown
    and bar.veil.scale == bar.VEIL_SCALE and TargetFrame.mouse == false)
check("at 100% the bar is FFXIV's size at 1080p, 96 px from the top", target.holder.scale == 1 and target.holder.points.TOP[3] == 35 and target.holder.points.TOP[4] == -96)
check("the focus bar sits where FFXIV's does", focus.holder.points.TOP[3] == 518 and focus.holder.points.TOP[4] == -178)
check("the HP bar is 434 by 7", target.holder.width == 434 and target.holder.height == 7)

units.target = { name = "Defias Pillager", level = 23, hp = 740, max = 1000, hostile = true }
fire("PLAYER_TARGET_CHANGED")
check("a target shows the bar", target.holder.shown)
check("with its name and level", target.name.fs.text == "Defias Pillager" and target.level.fs.text == "Lv" and target.digits.fs.text == "23")
check("each text has FFXIV's eight-way glow with the same words", glowsMatch(target.name) and glowsMatch(target.digits))
check("level in Maven Pro and Miedinger, name in Axis", target.level.fs.font:find("MavenPro") and target.digits.fs.font:find("Miedinger") and target.name.fs.font:find("AxisRegular"))
check("an enemy out of a fight is yellow", target.kind == "passive" and same(target.gauge.fill.color, bar.KINDS.passive.fill) and same(target.name.fs.color, bar.KINDS.passive.core))
check("the edge glow uses the darker color", same(target.name.glows[1].color, bar.KINDS.passive.edge) and target.name.glows[1].color[4] == bar.EDGE_ALPHA)
check("the HP bar reads health", target.gauge.fill.max == 1000 and target.gauge.fill.value == 740)
local percentAt = target.percent.fs.points.LEFT
check("text sits by its baseline: the percentage's middle is a cap height above it",
    near(percentAt[4], bar.TEXT.y + bar.CAP * bar.NAME_SIZE))
XIVForeverDB.textFont, XIVForeverDB.textScale, XIVForeverDB.textEdge = "Fonts\\FRIZQT__.TTF", 120, "outline"
ns.Appearance.refresh()
check("Text font swaps the words' font and leaves the numbers' alone", target.name.fs.font == "Fonts\\FRIZQT__.TTF"
    and target.digits.fs.font:find("Miedinger") and target.percent.fs.font:find("AxisRegular"))
check("Text size scales every text", near(target.name.fs.size, bar.NAME_SIZE * 1.2) and near(target.digits.fs.size, bar.DIGIT_SIZE * 1.2))
local timed = bar.statusSlots[1]
check("but status timers and stack counts keep their sizes, since icon spacing sets their room",
    near(timed.timer.size, timed.look.size) and near(timed.count.size, bar.COUNT_SIZE))
check("and keeps the baseline where it was", near(target.percent.fs.points.LEFT[4], bar.TEXT.y + bar.CAP * bar.NAME_SIZE * 1.2))
check("the digits stay level with Lv", near(target.digits.fs.points.LEFT[4], bar.CAP * (bar.DIGIT_SIZE - bar.LEVEL_SIZE) * 1.2))
check("a thin outline replaces the glow", target.name.fs.flags == "OUTLINE" and target.name.glows[1].color[4] == 0)
XIVForeverDB.numberFont = "Fonts\\ARIALN.TTF"
ns.Appearance.refresh()
check("Number font swaps levels, percentages and timers", target.digits.fs.font == "Fonts\\ARIALN.TTF"
    and target.percent.fs.font == "Fonts\\ARIALN.TTF" and timed.timer.font == "Fonts\\ARIALN.TTF")
XIVForeverDB.textFont, XIVForeverDB.textScale, XIVForeverDB.textEdge, XIVForeverDB.numberFont = nil, nil, nil, nil
local A = ns.Appearance
fontsLoading["Fonts\\MORPHEUS.TTF"] = true
XIVForeverDB.textFont = "Fonts\\MORPHEUS.TTF"
A.refresh()
check("while a chosen font loads, the text keeps its own font", target.name.fs.font:find("AxisRegular")
    and A.loading[target.name.fs] ~= nil and ns.fontLoads["Fonts\\MORPHEUS.TTF"] ~= nil)
fontsLoading["Fonts\\MORPHEUS.TTF"] = nil
run(ns.FONT_STEP)
check("and takes it once it loads", target.name.fs.font == "Fonts\\MORPHEUS.TTF"
    and A.loading[target.name.fs] == nil and not ns.fontTicking)
fontsLoading["Fonts\\SKURRI.TTF"] = true
XIVForeverDB.textFont = "Fonts\\SKURRI.TTF"
A.refresh()
for _ = 1, ns.FONT_TIME / ns.FONT_STEP + 1 do
    run(ns.FONT_STEP)
end
check("a font that never loads leaves the element's own font and stops being waited for",
    target.name.fs.font:find("AxisRegular") and next(ns.fontWaits) == nil and not ns.fontTicking)
fontsLoading["Fonts\\SKURRI.TTF"] = nil
XIVForeverDB.textFont = nil
A.refresh()
check("XIV puts every font, size and glow back", target.name.fs.font:find("AxisRegular") and target.name.fs.flags == ""
    and target.name.glows[1].color[4] == bar.EDGE_ALPHA and near(target.name.fs.size, bar.NAME_SIZE)
    and near(target.percent.fs.points.LEFT[4], bar.TEXT.y + bar.CAP * bar.NAME_SIZE))
check("out of combat the level shows, not the percent", target.level.fs.shown and not target.percent.fs.shown)
check("the name follows the level", target.name.fs.points.LEFT[1] == target.digits.fs and target.name.fs.points.LEFT[3] == bar.TEXT.nameGap)
check("its statuses refresh for the new target", bar.target.statuses.updates == 1)

combat = true
units.target.fighting = true
fire("PLAYER_REGEN_DISABLED")
unitEvent("UNIT_FLAGS", "target")
check("in a fight the enemy turns red", target.kind == "engaged" and same(target.gauge.edges.top.color, bar.KINDS.engaged.outline))
check("and the HP percentage takes the level's place", target.percent.fs.shown and not target.digits.fs.shown and target.percent.fs.text == "74%")
check("the name follows the percent", target.name.fs.points.LEFT[1] == target.percent.fs and target.name.fs.points.LEFT[3] == bar.TEXT.percentGap)
units.target.hp = 500
units.target.secretHp = true
unitEvent("UNIT_HEALTH", "target")
check("a hidden HP value is formatted by the game", target.percent.fs.text == "secret" and target.gauge.fill.value == 500)
units.target.secretHp = false

XIVForeverDB.targetPercent = false
bar.changed()
check("with the percent off the level stays in fights", target.digits.fs.shown and not target.percent.fs.shown)
XIVForeverDB.targetPercent = nil
bar.changed()

units.target.mark = 8
fire("RAID_TARGET_UPDATE")
check("a raid marker sits left of the bar and leaves the name where it was", target.mark.shown
    and target.mark.raidIndex == 8 and target.mark.width == bar.MARK.size and target.mark.points.RIGHT[1] == target.holder
    and target.mark.points.RIGHT[2] == "LEFT" and target.mark.points.RIGHT[3] == bar.MARK.x
    and target.name.fs.points.LEFT[1] == target.percent.fs)
units.target.mark = secret(7)
fire("RAID_TARGET_UPDATE")
check("and stays when the game keeps it secret, as in fights and dungeons", target.mark.shown
    and issecretvalue(target.mark.raidIndex))
units.target.mark = nil
fire("RAID_TARGET_UPDATE")
check("and leaves when it's cleared", not target.mark.shown)

local cast = target.cast
check("no cast, no cast bar", not cast.frame.shown)
units.target.cast = { name = "Fireball", locked = secret(false) }
unitEvent("UNIT_SPELLCAST_START", "target")
check("a cast shows its bar with the spell name", cast.frame.shown and cast.text.fs.text == "Fireball" and glowsMatch(cast.text))
check("the cast name has our cast bar's cream text and gold glow", same(cast.text.fs.color, ns.CastBar.TEXT_COLOR) and same(cast.text.glows[1].color, ns.CastBar.EDGE_COLOR) and cast.text.glows[1].color[4] == bar.CAST_ALPHA)
check("it fills from the game's timer", cast.fill.timer.d.cast == "target" and cast.fill.timer.direction == 0)
check("the outline and ring follow whether you can interrupt, even when that's hidden", cast.edges.top.colorFrom and issecretvalue(cast.edges.top.colorFrom[1]) and cast.ring.alphaFrom[2] == 0 and cast.ring.alphaFrom[3] == 1)
check("gold when it can't be interrupted, red when it can", near(cast.edges.top.colorFrom[2].g, 154 / 255)
    and near(cast.edges.top.colorFrom[2].b, 0) and near(cast.edges.top.colorFrom[3].g, 97 / 255))
check("with a glow of the same color fading out around it", #cast.shades == #bar.CAST_SHADE
    and issecretvalue(cast.shades[1].colorFrom[1]) and near(cast.shades[1].colorFrom[2].g, 77 / 255)
    and near(cast.shades[1].colorFrom[3].g, 0) and cast.shades[5].colorFrom[3].a < cast.shades[1].colorFrom[3].a)
local pulse, young, old = bar.RING, cast.ring.young, cast.ring.old
local function centered(wave, gauge)
    local from, to = wave.frame.points.TOPLEFT, wave.frame.points.BOTTOMRIGHT
    return from[1] == gauge.frame and from[2] == "TOPLEFT" and to[1] == gauge.frame and to[2] == "BOTTOMRIGHT"
        and to[3] == -from[3] and to[4] == -from[4] and to[3] > 0 and from[4] > 0
end
check("rings start tight on the outline, an older one still fading outside", cast.ring.age == 0 and young.frame.alpha == 1
    and old.frame.shown and old.frame.alpha > 0 and old.frame.alpha < 0.5
    and near(young.frame.points.TOPLEFT[4], bar.snap(cast, pulse.reach))
    and near(young.frame.points.TOPLEFT[3], -bar.snap(cast, pulse.reach + pulse.wide))
    and old.frame.points.TOPLEFT[4] > young.frame.points.TOPLEFT[4]
    and old.frame.points.TOPLEFT[3] < young.frame.points.TOPLEFT[3])
check("each centered on the bar", centered(young, cast) and centered(old, cast))
check("over the outline but under the fill and the words", cast.ring.level > cast.frame.level
    and cast.fill.level > cast.ring.level and cast.words.level > cast.fill.level)
cast.ring.scripts.OnUpdate(cast.ring, 0.4)
check("each grows and fades", near(young.frame.alpha, 1 - 0.4 / pulse.life)
    and near(young.frame.points.BOTTOMRIGHT[4], -bar.snap(cast, pulse.reach + pulse.rise * 0.4))
    and near(young.frame.points.BOTTOMRIGHT[3], bar.snap(cast, pulse.reach + pulse.wide + pulse.run * 0.4)))
check("and is gone before the next starts to fade", not old.frame.shown)
cast.ring.scripts.OnUpdate(cast.ring, 0.5)
check("a new one every 0.8 seconds", near(cast.ring.age, 0.1) and old.frame.shown
    and near(old.frame.alpha, 1 - 0.9 / pulse.life))
unitEvent("UNIT_SPELLCAST_DELAYED", "target")
check("a pushed-back cast doesn't restart the pulse", near(cast.ring.age, 0.1))
units.target.cast = nil
unitEvent("UNIT_SPELLCAST_STOP", "target")
check("the bar leaves when the cast ends, and the next starts a new pulse", not cast.frame.shown and cast.ring.age == 0)
units.target.cast = { name = "Drain Life", locked = true, channel = true }
unitEvent("UNIT_SPELLCAST_CHANNEL_START", "target")
check("a channel drains", cast.frame.shown and cast.fill.timer.d.channel == "target" and cast.fill.timer.direction == 1)
units.target.cast = nil
unitEvent("UNIT_SPELLCAST_CHANNEL_STOP", "target")

units.friend = nil
units.target = { name = "Marshal Dughan", level = 25, hp = 100, max = 100, cast = { name = "Heal", locked = false } }
fire("PLAYER_TARGET_CHANGED")
check("a friendly NPC is green", target.kind == "npc" and same(target.gauge.fill.color, bar.KINDS.npc.fill))
check("and its casts stay gold with no ring", cast.frame.shown and cast.edges.top.colorFrom == nil and near(cast.edges.top.color[2], 154 / 255) and not cast.ring.shown)
check("a friendly target shows its level even in a fight", target.digits.fs.shown)
units.target.cast = nil
unitEvent("UNIT_SPELLCAST_STOP", "target")

units.target = { name = "Kobold", level = -1, hp = 10, max = 10, hostile = true }
combat = false
fire("PLAYER_REGEN_ENABLED")
fire("PLAYER_TARGET_CHANGED")
check("an unknown level is ??", target.digits.fs.text == "??")

local tot = target.tot
check("no target of target, no arrows", not tot.frame.shown)
units.targettarget = { name = "Thicc Smalls", hp = 50, max = 100, player = true }
unitEvent("UNIT_TARGET", "target")
check("the target's target shows after the arrows", tot.frame.shown and tot.name.fs.text == "Thicc Smalls" and tot.kind == "player")
check("its bar is 146 by 6", tot.gauge.frame.width == 146 and tot.gauge.frame.height == 6 and tot.gauge.fill.value == 50)
units.targettarget.hp = 30
local ticker = nil
for _, f in ipairs(frames) do if f.scripts.OnUpdate and f.parent == target.holder then ticker = f end end
ticker.scripts.OnUpdate(ticker, 0.1)
check("its health waits for the next tick", tot.gauge.fill.value == 50)
ticker.scripts.OnUpdate(ticker, 0.15)
check("and then catches up", tot.gauge.fill.value == 30)
units.targettarget = nil
unitEvent("UNIT_TARGET", "target")
check("and leaves when the target drops its target", not tot.frame.shown)

local statuses = target.statuses
check("statuses come from the game's secure aura container on the target", statuses.template == "CustomAuraContainerTemplate" and statuses.unit == "target" and statuses.enabled)
check("buffs then debuffs", statuses.groups.buffs.filter == "HELPFUL" and statuses.groups.debuffs.filter == "HARMFUL" and statuses.groups.buffs.options.layout.layoutIndex == 1 and statuses.groups.debuffs.options.layout.layoutIndex == 2)
check("they wrap at the bar's width", statuses.groups.buffs.options.maxFrameCount == 30)
local buff, debuff = statuses.groups.buffs.slot, statuses.groups.debuffs.slot
check("each slot is FFXIV's 48x64 status shape, fitted to whole pixels at 1080p", buff.width == 23 and buff.height == 31)
check("buffs are masked pointed-top, debuffs pointed-bottom", buff.icon.mask.texture == bar.STATUS_MASK.buff and debuff.icon.mask.texture == bar.STATUS_MASK.debuff)
local box = { buff.icon.points.TOPLEFT, buff.icon.points.BOTTOMRIGHT }
check("the icon box sits on whole pixels", box[1][3] == 2 and box[1][4] == -2 and box[2][3] == 21 and box[2][4] == -25)
check("only the icon's 4-texel frame is cropped top and bottom", near(buff.icon.coords[3], 4 / 64) and near(buff.icon.coords[4], 60 / 64))
check("the icon art is cropped, not stretched", near((buff.icon.coords[2] - buff.icon.coords[1]) / (buff.icon.coords[4] - buff.icon.coords[3]),
    (box[2][3] - box[1][3]) / (box[1][4] - box[2][4])))
check("debuff art sits lower in its slot", debuff.icon.points.TOPLEFT[4] < buff.icon.points.TOPLEFT[4])
local cleanse = debuff.dispel
check("debuffs that can be cleansed get FFXIV's white bar above the icon", cleanse and cleanse.texture.texture == bar.CLEANSE
    and cleanse.texture.points.TOPLEFT[4] > 0 and near(cleanse.texture.width, bar.SLOT.w) and not cleanse.texture.shown)
local assets = cleanse.options.customDispelAssetMap
check("the game shows it for magic, curses, diseases and poisons only", cleanse.options.style == 4
    and cleanse.options.showWhenHarmful and not cleanse.options.showWithoutDispelType
    and assets.Magic.asset == bar.CLEANSE and assets.Curse and assets.Disease and assets.Poison and assets.None == nil)
check("buffs never get one", buff.dispel == nil)
check("timers are mint with a dark green edge, under the icon", buff.duration and same(buff.duration.color, bar.TIMER_COLOR) and buff.duration.points.TOP)
check("timers use the timer cut of Axis, with FFXIV's centred 1", buff.duration.font:find("AxisTimer.ttf", 1, true) ~= nil)
local function glossOf(slot)
    local out = {}
    for _, texture in ipairs(slot.textures) do
        if texture.texture == bar.STATUS_GLOSS then out[#out + 1] = texture end
    end
    return out
end
local shine = glossOf(buff)
check("each status wears the gloss layer, at full strength by default", #shine == 2 and shine[1].alpha == 1 and shine[2].alpha == 0)
XIVForeverDB.statusGloss, XIVForeverDB.statusDigits = 150, "proportional"
ns.TargetBar.restyleStatuses()
check("Gloss above 100% stacks a second layer", shine[1].alpha == 1 and near(shine[2].alpha, 0.5))
check("Proportional switches every timer to Axis's proportional digits", buff.duration.font:find("AxisTimerProportional", 1, true) ~= nil
    and buff.duration.size == bar.TIMER_SIZE)
XIVForeverDB.statusGloss = 0
ns.TargetBar.restyleStatuses()
check("and 0% turns the gloss off", shine[1].alpha == 0 and shine[2].alpha == 0)
XIVForeverDB.statusGloss, XIVForeverDB.statusDigits = nil, "fixed"
ns.TargetBar.restyleStatuses()
check("timers use FFXIV's seconds, minutes and hours", #buff.durationOptions.textFormat.components[1].formatter.breakpoints == 3)
local pulse = buff.durationOptions.textColor
check("running out, the timer pulses orange for its last 5 seconds", pulse and pulse.property == 0 and pulse.curve.type == 2
    and pulse.curve.points[1].x == 0 and pulse.curve.points[1].color.a == 1 and pulse.curve.points[2].color.a == 0.4
    and math.abs(pulse.curve.points[1].color.r - 1) < 1e-9 and pulse.curve.points[21].x == 5)
local last = pulse.curve.points[#pulse.curve.points]
check("then back to the timer's own colour", last.x > 5 and last.color.r == ns.TargetBar.TIMER_LOOK.core[1] and last.color.a == 1)
combat = true
XIVForeverDB.statusExpiring = false
ns.TargetBar.restyleStatuses()
check("turning it off in combat waits", buff.durationOptions.textColor ~= nil and ns.TargetBar.restylePending)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("and applies after combat", buff.durationOptions.textColor == nil and not ns.TargetBar.restylePending)
XIVForeverDB.statusExpiring = nil
ns.TargetBar.restyleStatuses()
check("turning it back on restores the pulse", buff.durationOptions.textColor ~= nil)
check("stack counts show", buff.count ~= nil)
XIVForeverDB.targetMine = true
bar.changed()
check("only your debuffs when asked", statuses.groups.debuffs.filter == "HARMFUL|PLAYER" and statuses.groups.buffs.filter == "HELPFUL")
XIVForeverDB.targetMine = nil
bar.changed()

check("no focus, no focus bar", not focus.holder.shown)
units.focus = { name = "Little Ladybug", level = 2, hp = 5, max = 5, hostile = true }
fire("PLAYER_FOCUS_CHANGED")
check("a focus shows FFXIV's focus bar", focus.holder.shown and focus.name.fs.text == "Little Ladybug" and focus.digits.fs.text == "2")
check("under FOCUS TARGET in Miedinger with the cast bar's glow", focus.head.fs.text == "FOCUS TARGET" and focus.head.fs.font:find("Miedinger") and same(focus.head.glows[1].color, ns.CastBar.EDGE_COLOR))
check("its bar is 191 by 8", focus.holder.width == 191 and focus.holder.height == 8)

local focusCast, focusTot = focus.cast, focus.tot
check("a focus that isn't casting has no cast bar, and one without a target no arrows", not focusCast.frame.shown
    and not focusTot.frame.shown)
units.focus.cast = { name = "Heal", locked = secret(false) }
unitEvent("UNIT_SPELLCAST_START", "focus")
check("a focus's cast shows its own bar with the spell name", focusCast.frame.shown and focusCast.text.fs.text == "Heal"
    and glowsMatch(focusCast.text) and focusCast.fill.timer.d.cast == "focus" and not target.cast.frame.shown)
check("with the same ring and outline for casts you can interrupt", focusCast.ring.shown
    and issecretvalue(focusCast.edges.top.colorFrom[1]) and focusCast.ring.alphaFrom[3] == 1)
check("as wide as the HP bar, above the label", focusCast.frame.width == bar.FOCUS.w
    and focusCast.frame.points.TOPRIGHT[1] == focus.holder and near(focusCast.frame.points.TOPRIGHT[3], 0)
    and near(focusCast.frame.points.TOPRIGHT[4], bar.FOCUS_CAST_AT.y)
    and bar.FOCUS_CAST_AT.y + bar.CAST.nameY > bar.FOCUS.headY)
check("the target's and focus's cast bars are one shape, with the name at the same spot",
    focusCast.frame.height == target.cast.frame.height and #focusCast.shades == #target.cast.shades
    and focusCast.text.fs.points.RIGHT[1] == focusCast.frame and target.cast.text.fs.points.RIGHT[1] == target.cast.frame
    and focusCast.text.fs.points.RIGHT[2] == "TOPRIGHT"
    and near(focusCast.text.fs.points.RIGHT[3], target.cast.text.fs.points.RIGHT[3])
    and near(focusCast.text.fs.points.RIGHT[4], target.cast.text.fs.points.RIGHT[4]))
XIVForeverDB.targetCast = false
bar.changed()
check("the target's cast setting leaves the focus's alone", focusCast.frame.shown)
XIVForeverDB.targetCast, XIVForeverDB.focusCast = nil, false
bar.changed()
check("which has its own", not focusCast.frame.shown)
unitEvent("UNIT_SPELLCAST_DELAYED", "focus")
check("and stays off through the cast", not focusCast.frame.shown)
XIVForeverDB.focusCast = nil
bar.changed()
check("back on, it picks the cast up partway", focusCast.frame.shown)
units.focus.cast = nil
unitEvent("UNIT_SPELLCAST_INTERRUPTED", "focus")
check("an interrupt takes it away", not focusCast.frame.shown)

units.focustarget = { name = "Thicc Smalls", hp = 50, max = 100, player = true }
unitEvent("UNIT_TARGET", "focus")
check("the focus's target shows with its name and HP", focusTot.frame.shown and focusTot.name.fs.text == "Thicc Smalls"
    and focusTot.kind == "player" and focusTot.gauge.fill.value == 50 and not target.tot.frame.shown)
check("below the focus bar, after the arrows, ending where the bar ends",
    near(focusTot.gauge.frame.points.TOPLEFT[4], bar.snap(focus, bar.FOCUS_TOT.below.y - bar.FOCUS.h - bar.TOT.y))
    and near(focusTot.gauge.frame.points.TOPLEFT[3] + focusTot.gauge.frame.width, bar.FOCUS.w)
    and focusTot.chevrons.points.LEFT[3] == 0)
local belowTop = focusTot.gauge.frame.points.TOPLEFT[4]
XIVForeverDB.focusTotSpot = "indent"
bar.changed()
check("Below, indented is as low, a step right and sticks out past the bar",
    near(focusTot.gauge.frame.points.TOPLEFT[4], belowTop) and focusTot.gauge.frame.points.TOPLEFT[3] > bar.FOCUS_TOT.below.x
    and focusTot.gauge.frame.width == bar.TOT.w and focusTot.right > bar.FOCUS.w
    and focusTot.gauge.frame.points.TOPLEFT[3] - focusTot.chevrons.points.LEFT[3] == bar.FOCUS_TOT.below.x)
XIVForeverDB.focusTotSpot = "right"
bar.changed()
check("Right is spaced as the target's target is, with the names level",
    near(focusTot.gauge.frame.points.TOPLEFT[3] - bar.FOCUS.w, bar.TOT.x - bar.BAR.w)
    and near(focusTot.chevrons.points.LEFT[3] - bar.FOCUS.w, bar.TOT.chevronX - bar.BAR.w)
    and near(focusTot.gauge.frame.points.TOPLEFT[4], bar.snap(focus, 0.2)) and focusTot.gauge.frame.width == bar.TOT.w)
XIVForeverDB.focusTotSpot = nil
bar.changed()
units.focustarget.hp = 30
focusTot.frame.scripts.OnUpdate(focusTot.frame, 0.1)
check("its health waits for the next tick too", focusTot.gauge.fill.value == 50)
focusTot.frame.scripts.OnUpdate(focusTot.frame, 0.15)
check("and catches up", focusTot.gauge.fill.value == 30)
XIVForeverDB.focusTot = false
bar.changed()
check("it can be turned off", not focusTot.frame.shown and focus.holder.shown)
XIVForeverDB.focusTot = nil
bar.changed()
check("and on again", focusTot.frame.shown)
units.focustarget = nil
unitEvent("UNIT_TARGET", "focus")
check("and leaves when the focus drops its target", not focusTot.frame.shown)
XIVForeverDB.focusBar = false
bar.changed()
check("the focus bar can be turned off", not focus.holder.shown and target.holder.shown)
XIVForeverDB.focusBar = nil
bar.changed()

XIVForeverDB.targetScale = 150
XIVForeverDB.targetAlpha = 25
bar.changed()
check("size and transparency", target.holder.scale == 1.5 and target.holder.alpha == 0.75 and near(target.holder.points.TOP[4], -96 / 1.5))
XIVForeverDB.targetScale = nil
XIVForeverDB.targetAlpha = nil
bar.changed()

units.target = nil
fire("PLAYER_TARGET_CHANGED")
check("losing the target hides the bar", not target.holder.shown)
bar.preview("target")
check("a preview shows a sample while there's no target", target.holder.shown and target.name.fs.text == "Striking Dummy" and not target.cast.frame.shown)
run(bar.PREVIEW + 0.1)
check("and goes away", not target.holder.shown)

units.target = { name = "Defias Pillager", level = 23, hp = 740, max = 1000, hostile = true, mark = 8,
    cast = { name = "Fireball", locked = false } }
units.targettarget = { name = "Xivtest", level = 2, hp = 50, max = 50, player = true, class = "DRUID" }
fire("PLAYER_TARGET_CHANGED")
check("a target shows its marker, cast and target's target", target.mark.shown and target.cast.frame.shown
    and target.tot.frame.shown)
XIVForeverDB.targetMark, XIVForeverDB.targetCast, XIVForeverDB.targetTot = false, false, false
bar.changed()
check("each can be turned off", not target.mark.shown and not target.cast.frame.shown and not target.tot.frame.shown)
XIVForeverDB.targetMark, XIVForeverDB.targetCast, XIVForeverDB.targetTot = nil, nil, nil
bar.changed()
check("and on again", target.mark.shown and target.cast.frame.shown and target.tot.frame.shown)

XIVForeverDB.targetLength, XIVForeverDB.targetThickness = 150, 12
bar.changed()
local long = bar.BAR.w * 1.5
check("Bar length and thickness reshape the bar", near(target.holder.width, long) and near(target.gauge.frame.height, 12)
    and near(target.gauge.frame.width, long))
check("the cast bar and the target's target keep to its right end",
    target.cast.frame.points.TOPRIGHT[1] == target.holder and near(target.cast.frame.points.TOPRIGHT[3], bar.CAST_AT.x)
    and near(target.tot.gauge.frame.points.TOPLEFT[3], bar.TOT.x + long - bar.BAR.w))
check("statuses start below the thicker bar and wrap at its length",
    near(statuses.points.TOPLEFT[4], -bar.snap(bar.fit, bar.SLOT.y + 12 - bar.BAR.h)) and near(statuses.lineSize, long))
XIVForeverDB.targetLength, XIVForeverDB.targetThickness = nil, nil
XIVForeverDB.targetStatusSize = 150
bar.changed()
check("Status size scales the statuses against the bar", statuses.scale == 1.5 and near(statuses.lineSize, bar.BAR.w / 1.5)
    and near(bar.fit.p, 1.5))
XIVForeverDB.targetStatusSize = nil
XIVForeverDB.targetStatuses = "debuffs"
bar.changed()
check("Debuffs only turns the buff group off", statuses.groups.buffs.enabled == false
    and statuses.groups.debuffs.enabled and statuses.enabled)
XIVForeverDB.targetStatuses = "none"
bar.changed()
check("None stops reading statuses", not statuses.enabled)
XIVForeverDB.targetStatuses = nil
bar.changed()
check("All brings both back", statuses.groups.buffs.enabled and statuses.groups.debuffs.enabled and statuses.enabled)

units.target = { name = "Moonwhisper", level = 20, hp = 500, max = 1000, player = true, class = "DRUID" }
fire("PLAYER_TARGET_CHANGED")
check("XIV colors a player blue", same(target.gauge.fill.color, bar.KINDS.player.fill))
XIVForeverDB.targetColors = "plus"
bar.changed()
local druid = RAID_CLASS_COLORS.DRUID
local dr, dg, db = ns.Appearance.soften({ druid.r, druid.g, druid.b })
check("XIV+ gives players their softened class color", near(target.gauge.fill.color[1], dr)
    and near(target.gauge.fill.color[2], dg) and target.name.fs.color[1] > dr)
check("and the target's target too", near(target.tot.gauge.fill.color[1], dr))
XIVForeverDB.targetColors = nil
bar.changed()
check("and back", same(target.gauge.fill.color, bar.KINDS.player.fill))

XIVForeverDB.focusHead, XIVForeverDB.focusLength = false, 150
bar.changed()
check("the focus bar can drop its label and grow", not focus.head.fs.shown and near(focus.holder.width, bar.snap(focus, bar.FOCUS.w * 1.5)))
check("its cast bar and its target's bar grow with it", near(focus.cast.frame.width, focus.holder.width)
    and near(focus.tot.gauge.frame.points.TOPLEFT[3] + focus.tot.gauge.frame.width, focus.holder.width))
XIVForeverDB.focusHead, XIVForeverDB.focusLength = nil, nil
bar.changed()

local function whole(units, p)
    return math.abs(units * p - math.floor(units * p + 0.5)) < 1e-6
end
local function crisp(gauge, p)
    local line = gauge.edges.top.height
    local track, fill, sides = gauge.track.points, gauge.fill.points, gauge.edges
    local even = whole(line, p) and line * p > 0.99 and math.abs(line * p - p) <= math.max(0.5, 1 - p) + 1e-6
        and sides.bottom.height == line and sides.left.width == line and sides.right.width == line
        and whole(gauge.frame.width, p) and whole(gauge.frame.height, p)
    for _, box in ipairs({ track, fill }) do
        even = even and box.TOPLEFT[3] == line and box.TOPLEFT[4] == -line
            and box.BOTTOMRIGHT[3] == -line and box.BOTTOMRIGHT[4] == line
    end
    for _, shade in ipairs(gauge.shades) do
        local reach = shade.points.TOPLEFT[4]
        even = even and whole(reach, p) and reach > 0 and shade.points.TOPLEFT[3] == -reach
            and shade.points.BOTTOMRIGHT[3] == reach and shade.points.BOTTOMRIGHT[4] == -reach
    end
    return even
end
local function placedWhole(frame, point, p)
    return whole(frame.points[point][3], p) and whole(frame.points[point][4], p)
end
local screen = GetPhysicalScreenSize
for _, high in ipairs({ 800, 1080, 1200, 1296, 1440, 1516, 1620, 2160 }) do
    GetPhysicalScreenSize = function() return high * 16 / 9, high end
    for _, spot in ipairs({ "below", "indent", "right" }) do
        XIVForeverDB.focusTotSpot = spot
        bar.layout()
        local p, even = high / 1080, true
        for _, view in ipairs(bar.views) do
            even = even and near(view.p, p) and crisp(view.gauge, p) and crisp(view.cast, p) and crisp(view.tot.gauge, p)
                and placedWhole(view.cast.frame, "TOPRIGHT", p) and placedWhole(view.tot.gauge.frame, "TOPLEFT", p)
        end
        check(("every outline is as thick on all four sides, %.2f pixels to a unit, %s"):format(p, spot), even)
    end
    check("and the focus's bars still end together", near(focus.cast.frame.width, focus.holder.width))
    local p, level = high / 1080, true
    for age = 0, bar.RING.life, 0.05 do
        focus.cast.ring.age = 0
        focus.cast.ring.scripts.OnUpdate(focus.cast.ring, age % bar.RING.every)
        for _, wave in ipairs({ focus.cast.ring.young, focus.cast.ring.old }) do
            local at, corner = wave.frame.points.TOPLEFT, wave.corners[1]
            local height = focus.cast.frame.height + 2 * at[4]
            level = level and centered(wave, focus.cast) and placedWhole(wave.frame, "TOPLEFT", p) and whole(corner.width, p)
                and whole(corner.height, p) and 2 * corner.height <= height + 1e-6 and corner.height >= bar.RING.reach
            for _, other in ipairs(wave.corners) do
                level = level and other.width == corner.width and other.height == corner.height
            end
        end
    end
    check(("the ring stays as far from every side, %.2f pixels to a unit"):format(p), level)
end
GetPhysicalScreenSize = screen
XIVForeverDB.focusTotSpot = nil
bar.layout()

local panelParent = newObject("Frame", nil, UIParent)
panelParent:SetScale(0.75)
local stage = newObject("Frame", nil, panelParent)
stage:SetSize(788, 300)
local root, zoom = bar.sample(stage)
local panel = bar.panel
check("the menu's preview draws its own target and focus bars", root.parent == stage and panel.target.holder.parent == root
    and panel.target.name.fs.text == bar.PANEL.name and panel.focus.name.fs.text == bar.PANEL.focus
    and panel.target.cast.frame.shown and panel.target.tot.frame.shown and panel.target.mark.shown)
check("with the focus's cast and target", panel.focus.cast.frame.shown and panel.focus.cast.text.fs.text == bar.PANEL.focusCast
    and panel.focus.tot.frame.shown and panel.focus.tot.name.fs.text == bar.PANEL.focusTot)
local wholeZoom = zoom
check("and room for the raid marker left of the bar", panel.target.holder.points.TOPLEFT[3] == bar.MARK.size - bar.MARK.x
    and panel.focus.holder.points.TOPLEFT[3] == bar.MARK.size - bar.MARK.x)
XIVForeverDB.targetMark = false
root, zoom = bar.sample(stage)
check("which the preview takes back without a marker", not panel.target.mark.shown
    and panel.target.holder.points.TOPLEFT[3] == 0 and zoom > wholeZoom)
XIVForeverDB.targetMark = nil
XIVForeverDB.focusCast, XIVForeverDB.focusTot = false, false
root, zoom = bar.sample(stage)
check("which follow their settings and give their room back", not panel.focus.cast.frame.shown
    and not panel.focus.tot.frame.shown and panel.focus.holder.shown and zoom >= wholeZoom)
XIVForeverDB.focusCast, XIVForeverDB.focusTot = nil, nil
XIVForeverDB.focusTotSpot = "right"
root, zoom = bar.sample(stage)
check("and a focus's target on the right needs no height", near(panel.focus.tot.gauge.frame.points.TOPLEFT[3], bar.snap(panel.focus, panel.focus.w + 43))
    and zoom >= wholeZoom)
XIVForeverDB.focusTotSpot = nil
root, zoom = bar.sample(stage)
check("shrunk to fit the stage when the bar is wider", zoom < 1
    and near(root:GetEffectiveScale(), zoom * target.holder:GetEffectiveScale()))
check("with the target's statuses under it", panel.slots[1].slot.shown and panel.slots[4].slot.shown)
check("no DoT shade while DoT damage left is off", panel.target.shade.value == 0)
XIVForeverDB.targetDots = true
bar.sample(stage)
check("DoT damage left darkens the sample's HP bar", panel.target.shade.value == bar.PANEL.dots
    and panel.target.shade.max == 1 and panel.target.shade.points.TOPRIGHT[1] == panel.target.gauge.fill:GetStatusBarTexture())
XIVForeverDB.targetDots = false
XIVForeverDB.targetTot, XIVForeverDB.targetStatuses, XIVForeverDB.focusBar = false, "debuffs", false
root, zoom = bar.sample(stage)
check("it follows the settings", not panel.target.tot.frame.shown and not panel.slots[1].slot.shown
    and panel.slots[2].slot.shown and not panel.focus.holder.shown and zoom >= 1)
XIVForeverDB.targetTot, XIVForeverDB.targetStatuses, XIVForeverDB.focusBar = nil, nil, nil
check("and is drawn once", bar.sample(stage) == root and bar.panel == panel)

local click, focusClick, totClick = _G.XIVForeverTargetBarClick, _G.XIVForeverFocusBarClick, _G.XIVForeverTargetTargetClick
local focusTotClick = _G.XIVForeverFocusTargetClick
check("the target bar takes mouse clicks: left targets, right opens the unit's menu", click.attrs.unit == "target"
    and click.attrs["*type1"] == "target" and click.attrs["*type2"] == "togglemenu" and click.parent == UIParent)
check("and so do the focus bar and the target's target", focusClick.attrs.unit == "focus" and totClick.attrs.unit == "targettarget"
    and totClick.attrs["*type2"] == "togglemenu")
check("and the focus's target", focusTotClick.attrs.unit == "focustarget" and focusTotClick.attrs["*type1"] == "target"
    and focusTotClick.attrs["*type2"] == "togglemenu" and focusTotClick.points.TOPLEFT[1] == focusClick
    and focusTotClick.width == focus.tot.gauge.frame.width)
check("each shows while its unit exists", watched[click] and watched[focusClick] and watched[totClick]
    and watched[focusTotClick])
local clickAt = click:GetPoint()
check("they copy the bars' places but anchor to the screen, so the bars stay free to show and hide in a fight",
    click.points[clickAt][1] == UIParent and clickAt == target.holder:GetPoint() and click.width == target.holder.width
    and focusClick.points[focusClick:GetPoint()][1] == UIParent and totClick.points.TOPLEFT[1] == click
    and totClick.width == target.tot.gauge.frame.width)
XIVForeverDB.targetTot = false
bar.changed()
check("no target's target click while that gauge is off", not watched[totClick] and not totClick.shown and watched[click])
XIVForeverDB.targetTot, XIVForeverDB.focusTot = nil, false
bar.changed()
check("nor a focus's target click while that one is off", watched[totClick] and not watched[focusTotClick]
    and watched[focusClick])
XIVForeverDB.focusTot = nil
combat = true
XIVForeverDB.focusBar = false
bar.changed()
check("in a fight the clicks wait", watched[focusClick] and bar.clicksPending)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("until it ends", not watched[focusClick] and not focusClick.shown and not watched[focusTotClick]
    and not bar.clicksPending)
XIVForeverDB.focusBar = nil
bar.changed()

XIVForeverDB.targetBar = "game"
bar.changed()
check("Game's own puts the game's frames back", not target.on and not focus.on and TargetFrame.parent == UIParent and FocusFrame.parent == UIParent and TargetFrame.mouse == true)
check("and stops reading auras", not statuses.enabled)
check("and leaves clicks to the game's frames", not watched[click] and not watched[focusClick] and not watched[totClick]
    and not watched[focusTotClick])
combat = true
XIVForeverDB.targetBar = nil
bar.changed()
check("in a fight the game's frames wait", TargetFrame.parent == UIParent and bar.veilPending)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("until it ends", TargetFrame.parent == bar.veil and not bar.veilPending)

local overrides, handles = {}, {}
DaylightUI = { API = {
    GetSetting = function(scope, path) return overrides[path] end,
    For = function(name)
        return { StandIn = function(what)
            local h = { what = what }
            handles[what] = h
            return h
        end }
    end,
    Off = function(h) handles[h.what] = nil end,
} }
loaded.DaylightUI_UnitFrames = true
bar.changed()
check("with DaylightUI, XIV Forever stands in for its target, target of target, focus, focus target and target cast bar", handles.target and handles.targettarget and handles.focus and handles.focustarget and handles.targetCastbar)
check("and leaves hiding the game's frames to DaylightUI", TargetFrame.parent == UIParent and not bar.veilWanted)
overrides["target.enabled"] = true
bar.changed()
check("even with DaylightUI's target frame on, ours takes over", handles.target and target.on)
overrides["target.enabled"] = nil
DaylightUI = nil
loaded.DaylightUI_UnitFrames = nil
bar.changed()
check("without DaylightUI the game's frames are veiled again", TargetFrame.parent == bar.veil)

check("the target's timers have room for 28m between neighbours", bar.TIMER_SIZE * 29.7 / 12.5 < bar.SLOT.w + bar.SLOT.gap)

local info = ns.StatusInfo
local mine = info.statuses
local function mouseOn(frame)
    for _, button in ipairs(frame.auraFrames) do
        if not button.mouse then return false end
    end
    return true
end
local function mouseOff(frame)
    for _, button in ipairs(frame.auraFrames) do
        if button.mouse then return false end
    end
    return true
end
check("your status effects show on their own bar", info.on and info.holder.shown and mine.enabled and mine.unit == "player")
check("buffs, then weapon enchants, in lines of 30", mine.groups.buffs.filter == "HELPFUL"
    and mine.groups.buffs.options.layout.layoutIndex == 1 and mine.enchantLayout.layoutIndex == info.ENCHANT_INDEX
    and near(mine.lineSize, 30 * (bar.SLOT.w + bar.SLOT.gap)))
check("running leftward from the top right corner", mine.flowAnchor == "TOPRIGHT" and mine.points.TOPRIGHT
    and mine.growth[1] == AnchorUtil.FlowDirection.Left and mine.growth[2] == AnchorUtil.FlowDirection.Down)
check("debuffs start their own row below", mine.groups.debuffs.filter == "HARMFUL"
    and mine.groups.debuffs.options.layout.layoutIndex == info.DEBUFF_INDEX and mine.groups.debuffs.options.layout.forceNewLine == true
    and not mine.groups.buffs.options.layout.forceNewLine and not mine.enchantLayout.forceNewLine)
local debuffLayout = mine.groups.debuffs.options.layout
check("with room above them for the cleanse bar, in whole pixels", debuffLayout.groupLineSpacing == 6
    and near(debuffLayout.lineSpacing, debuffLayout.groupLineSpacing)
    and near(debuffLayout.elementHeight, info.fit.h + bar.SLOT.line)
    and mine.groups.buffs.options.layout.lineSpacing == 0
    and near(mine.groups.buffs.options.layout.elementHeight, info.fit.h + bar.SLOT.line))
check("statuses keep the same gap, on both bars", mine.groups.debuffs.options.layout.groupSpacing == nil
    and mine.enchantLayout.groupSpacing == nil and target.statuses.groups.debuffs.options.layout.groupSpacing == nil
    and mine.groups.debuffs.options.layout.elementSpacing == bar.SLOT.gap)
check("main hand, off hand and ranged enchants each get a slot", mine.enchants[0] and mine.enchants[1] and mine.enchants[2])
local myBuff, myDebuff = mine.groups.buffs.slot, mine.groups.debuffs.slot
check("in FFXIV's status shapes with the party list's smaller timers", near(myBuff.width, 23)
    and myBuff.duration.size == bar.FIT_TIMER_SIZE and myDebuff.duration.size == bar.FIT_TIMER_SIZE
    and myDebuff.icon.points.TOPLEFT[4] < myBuff.icon.points.TOPLEFT[4])
check("with the cleanse bar on debuffs", myDebuff.dispel and myDebuff.dispel.options == bar.cleanseOptions and myBuff.dispel == nil)
check("right-click cancels a buff or an enchant, never a debuff", myBuff.cancel == "RightButtonUp"
    and mine.enchants[0].cancel == "RightButtonUp" and myDebuff.cancel == nil)
check("tooltips open below and to the left, away from the screen edge", myBuff.tooltip == "ANCHOR_BOTTOMLEFT"
    and myDebuff.tooltip == "ANCHOR_BOTTOMLEFT")

local function edgeOf(slot)
    for _, texture in ipairs(slot.textures) do
        if texture.texture == bar.STATUS_EDGE then return texture end
    end
end
local function tinted(texture, color)
    return math.abs(texture.color[1] - color[1]) < 1e-6 and math.abs(texture.color[2] - color[2]) < 1e-6
        and math.abs(texture.color[3] - color[3]) < 1e-6
end
local function softened(color, amount, bright)
    amount, bright = amount or 0.15, bright or 0.95
    local c = { color[1] or color.r, color[2] or color.g, color[3] or color.b }
    local gray = c[1] * 0.299 + c[2] * 0.587 + c[3] * 0.114
    return { (c[1] + (gray - c[1]) * amount) * bright, (c[2] + (gray - c[2]) * amount) * bright,
        (c[3] + (gray - c[3]) * amount) * bright }
end
local cats = ns.BUFF_CATEGORIES
local plusGroups = { "other", "debuffs+" }
for _, key in ipairs(cats.order) do plusGroups[#plusGroups + 1] = key end
local function plusOn(on)
    for _, key in ipairs(plusGroups) do
        if mine.groups[key].enabled ~= on then return false end
    end
    return mine.groups.buffs.enabled ~= on and mine.groups.debuffs.enabled ~= on
end
check("XIV edges: one buff group and one debuff group, dark outlines", ns.setting("statusEdges") == "xiv"
    and plusOn(false) and edgeOf(myBuff) == nil and not edgeOf(mine.enchants[0]).shown)
check("XIV+ sorts buffs into a group per category by spell ID, built from game data",
    mine.groups.DRUID.options.candidateFilters.includeSpellIDs[1126] and mine.groups.PRIEST.options.candidateFilters.includeSpellIDs[1243]
    and mine.groups.consumable.options.candidateFilters.includeSpellIDs[19705]
    and mine.groups.world.options.candidateFilters.includeSpellIDs[22888] and mine.groups.DRUID.filter == "HELPFUL")
check("with anything unlisted in grey Other, after the categories", mine.groups.other.options.candidateFilters.excludeSpellIDs[1126]
    and mine.groups.other.options.layout.layoutIndex == #cats.order + 1
    and mine.groups.other.options.layout.layoutIndex < mine.enchantLayout.layoutIndex
    and mine.groups.DRUID.options.layout.layoutIndex == 9 and not mine.groups.DRUID.options.layout.forceNewLine)
check("each category's buffs wear its edge: class colours from the game, our own for the rest, softened 15% and at 95%",
    tinted(edgeOf(mine.groups.DRUID.slot), softened(RAID_CLASS_COLORS.DRUID))
    and edgeOf(mine.groups.DRUID.slot).shown
    and tinted(edgeOf(mine.groups.other.slot), softened(ns.Appearance.color(ns.DEFAULTS.statusColorOther)))
    and tinted(edgeOf(mine.groups.world.slot), softened(ns.Appearance.color(ns.DEFAULTS.statusColorWorld)))
    and tinted(edgeOf(mine.enchants[0]), softened(ns.Appearance.color(ns.DEFAULTS.statusColorWeapon))))
check("the default edge colors are on the palette, so the menu shows them by name", (function()
    local named = {}
    for _, item in ipairs(ns.Appearance.colors()) do named[item.value] = item.swatch ~= nil end
    return named[ns.DEFAULTS.statusColorWeapon] and named[ns.DEFAULTS.statusColorConsumable]
        and named[ns.DEFAULTS.statusColorWorld] and named[ns.DEFAULTS.statusColorOther]
end)())
XIVForeverDB.statusColorWorld = "e64545"
info.repaint()
check("picking a new edge color repaints the live edges", tinted(edgeOf(mine.groups.world.slot), softened({ 0xe6 / 255, 0x45 / 255, 0x45 / 255 })))
XIVForeverDB.statusColorWorld = nil
info.repaint()
local plusDebuff = mine.groups["debuffs+"].slot
check("XIV+ debuffs keep the cleanse bar and let the game tint their edge by dispel type, including none",
    #plusDebuff.dispels == 2 and plusDebuff.dispels[1].options == bar.cleanseOptions
    and plusDebuff.dispels[2].texture == edgeOf(plusDebuff)
    and plusDebuff.dispels[2].options.style == Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset
    and plusDebuff.dispels[2].options.showWithoutDispelType and plusDebuff.dispels[2].options.showWhenHarmful
    and mine.groups["debuffs+"].options.layout.forceNewLine)
XIVForeverDB.statusEdges = "plus"
info.changed()
check("switching to XIV+ swaps the groups and shows the enchant edges", plusOn(true) and edgeOf(mine.enchants[0]).shown)
local fortitude, pain = info.samples.edges[1], info.samples.edges[8]
check("the samples show XIV+ edges too", fortitude.shown and pain.shown
    and tinted(fortitude, softened(RAID_CLASS_COLORS.PRIEST))
    and tinted(pain, softened(DISPEL_COLORS.Magic)) and tinted(info.samples.edges[10], softened(DISPEL_COLORS.None)))
local curve = plusDebuff.dispels[2].options.customDispelColorCurve
check("live debuff edges take softened dispel colours from a curve keyed by dispel type", curve == info.dispelCurve
    and curve.type == Enum.LuaCurveType.Step and #curve.points == 6 and curve.points[2].x == 1
    and near(curve.points[2].color.r, softened(DISPEL_COLORS.Magic)[1]) and curve.points[5].x == 4
    and near(curve.points[6].color.g, softened(DISPEL_COLORS.None)[2]))
XIVForeverDB.colorSoftness, XIVForeverDB.colorBrightness = 0, 100
combat = true
info.repaint()
check("changing softness in a fight waits", info.repaintPending and tinted(fortitude, softened(RAID_CLASS_COLORS.PRIEST)))
combat = false
local removedBefore = plusDebuff.removed or 0
fire("PLAYER_REGEN_ENABLED")
check("then repaints edges, samples and the dispel curve", not info.repaintPending
    and tinted(fortitude, softened(RAID_CLASS_COLORS.PRIEST, 0, 1))
    and tinted(edgeOf(mine.groups.DRUID.slot), softened(RAID_CLASS_COLORS.DRUID, 0, 1))
    and near(curve.points[2].color.b, DISPEL_COLORS.Magic.b))
check("and re-attaches each live debuff edge so the game picks the new colours up", plusDebuff.removed == removedBefore + 1
    and #plusDebuff.dispels == 2 and plusDebuff.dispels[2].texture == edgeOf(plusDebuff))
XIVForeverDB.colorSoftness, XIVForeverDB.colorBrightness = nil, nil
info.repaint()
XIVForeverDB.statusEdges = "xiv"
info.changed()
check("and back", plusOn(false) and not edgeOf(mine.enchants[0]).shown)
check("the game's buffs and debuffs are moved out of sight", BuffFrame.parent == info.veil and DebuffFrame.parent == info.veil
    and info.veil.alpha == 0)
check("and can't be hovered or right-clicked there", mouseOff(BuffFrame) and mouseOff(DebuffFrame)
    and not BuffFrame.CollapseAndExpandButton.mouse)
check("with nothing in the way it sits in the top right corner", info.holder.points.TOPRIGHT[2] == "TOPRIGHT"
    and near(info.holder.points.TOPRIGHT[3], -24) and near(info.holder.points.TOPRIGHT[4], -24))

GamepadMode.FrameControlsManager.isUIFocused = true
GamepadMode.FrameControlsManager.focusedFrame = BuffFrame
registry["Gamepad.RefreshFrameFocus"]()
check("the controller's buff cursor shows the game's buffs while it's on them", info.veil.alpha == 1 and mouseOn(BuffFrame))
GamepadMode.FrameControlsManager.isUIFocused = false
GamepadMode.FrameControlsManager.focusedFrame = nil
registry["Gamepad.RefreshFrameFocus"]()
check("and hides them again after", info.veil.alpha == 0 and mouseOff(BuffFrame))

XIVForeverDB.statusSpot = "own"
XIVForeverDB.statusX = -100
XIVForeverDB.statusY = -200
XIVForeverDB.statusScale = 150
info.changed()
info.preview()
check("moving it shows samples in place of your own", info.samples.frame.shown and info.live.alpha == 0
    and near(info.holder.points.TOPRIGHT[3], -100 / 1.5) and near(info.holder.points.TOPRIGHT[4], -200 / 1.5)
    and info.holder.scale == 1.5)
local sampleSlots = {}
for i, sample in ipairs(info.samples.slots) do sampleSlots[i] = sample.slot end
local fit = info.fit
local pitch = fit.w + bar.snap(fit, bar.SLOT.gap)
local rowPitch = fit.h + bar.snap(fit, bar.SLOT.line) + fit.cleanse
local function whole(units) return near(units * fit.p, math.floor(units * fit.p + 0.5)) end
check("at 150% the slots, gaps and rows refit to whole screen pixels", near(fit.p, 1.5) and whole(fit.w) and whole(fit.h)
    and whole(pitch) and whole(rowPitch) and near(pitch, 43 / 1.5))
local firstDebuff, secondDebuff = sampleSlots[8], sampleSlots[9]
check("samples run leftward with debuffs on the row below", #sampleSlots == 10
    and near(sampleSlots[2].points.TOPRIGHT[3], -pitch) and near(sampleSlots[2].points.TOPRIGHT[4], 0)
    and near(firstDebuff.points.TOPRIGHT[3], 0) and near(firstDebuff.points.TOPRIGHT[4], -rowPitch)
    and near(secondDebuff.points.TOPRIGHT[3], -pitch))
local function cleanseOf(slot)
    for _, texture in ipairs(slot.textures) do
        if texture.texture == bar.CLEANSE then return texture end
    end
end
check("the cleansable sample shows the bar and the other doesn't", cleanseOf(firstDebuff).shown
    and not cleanseOf(secondDebuff).shown and cleanseOf(sampleSlots[1]) == nil)
local function countOf(slot)
    for _, record in ipairs(bar.statusSlots) do
        if record.slot == slot then return record.count.text end
    end
end
check("one sample shows a stack count and the expiring one's timer is orange", countOf(sampleSlots[4]) == "3"
    and countOf(sampleSlots[1]) == ""
    and info.samples.slots[7].timer.color[1] == bar.EXPIRING_COLOR[1]
    and info.samples.slots[1].timer.color[1] == info.TIMER_LOOK.core[1])
run(5)
check("for five seconds", not info.samples.frame.shown and info.live.alpha == 1)
XIVForeverDB.statusX = nil
XIVForeverDB.statusY = nil
XIVForeverDB.statusScale = nil

info.changed()
pitch = fit.w + bar.snap(fit, bar.SLOT.gap)
local line = bar.snap(fit, bar.SLOT.line)
XIVForeverDB.statusPerRow = 3
info.changed()
check("Icons per row sets the bar's width and wraps the samples", near(info.holder.width, 3 * pitch)
    and near(mine.lineSize, 3 * pitch) and near(sampleSlots[4].points.TOPRIGHT[3], 0)
    and near(sampleSlots[4].points.TOPRIGHT[4], -(fit.h + line))
    and near(sampleSlots[8].points.TOPRIGHT[4], -(2 * (fit.h + line) + fit.h + line + fit.cleanse)))
XIVForeverDB.statusPerRow = nil
XIVForeverDB.statusGap, XIVForeverDB.statusLine = 0, 12
info.changed()
check("Icon and row spacing reach the live groups and the samples", mine.groups.buffs.options.layout.elementSpacing == 0
    and near(mine.groups.buffs.options.layout.elementHeight, fit.h + bar.snap(fit, 12))
    and near(mine.groups.debuffs.options.layout.elementHeight, fit.h + bar.snap(fit, 12))
    and near(mine.groups.debuffs.options.layout.lineSpacing, fit.cleanse)
    and near(sampleSlots[2].points.TOPRIGHT[3], -fit.w))
XIVForeverDB.statusGap, XIVForeverDB.statusLine = nil, nil
XIVForeverDB.statusFill = "left"
info.changed()
check("Fill from left starts statuses at the bar's left end and runs them rightward", mine.flowAnchor == "TOPLEFT"
    and mine.growth[1] == AnchorUtil.FlowDirection.Right and mine.points.TOPLEFT[2] == "TOPLEFT"
    and near(sampleSlots[2].points.TOPLEFT[3], pitch) and info.holder.points.TOPRIGHT ~= nil)
XIVForeverDB.statusFill = nil
XIVForeverDB.statusSpot = nil
info.changed()
check("and back", mine.flowAnchor == "TOPRIGHT" and mine.growth[1] == AnchorUtil.FlowDirection.Left)
check("Order starts as the game's own", mine.groups.buffs.sort == AuraContainerSortMethod.Default
    and mine.groups.debuffs.sort == AuraContainerSortMethod.Default)
XIVForeverDB.statusSort = "time"
info.changed()
check("Time left orders every group by time left", mine.groups.buffs.sort == AuraContainerSortMethod.ExpirationOnly
    and mine.groups.PRIEST.sort == AuraContainerSortMethod.ExpirationOnly
    and mine.groups["debuffs+"].sort == AuraContainerSortMethod.ExpirationOnly
    and mine.groups.other.direction == AuraContainerSortDirection.Normal)
XIVForeverDB.statusSort = "name"
info.changed()
check("Name orders them by name", mine.groups.debuffs.sort == AuraContainerSortMethod.NameOnly)
XIVForeverDB.statusSort = "default"
info.changed()

local live = mine.groups.buffs.slot
local function recordOf(slot)
    for _, record in ipairs(bar.statusSlots) do
        if record.slot == slot then return record end
    end
end
local liveRecord, sampleRecord = recordOf(live), recordOf(sampleSlots[1])
XIVForeverDB.statusZoom = 50
bar.restyleStatuses()
local span = (1 - 2 * bar.ICON_CROP) / 1.5
check("Icon zoom crops further into the art of every status", near(liveRecord.icon.coords[3], 0.5 - span / 2)
    and near(liveRecord.icon.coords[4], 0.5 + span / 2) and near(sampleRecord.icon.coords[3], 0.5 - span / 2))
XIVForeverDB.statusZoom = nil
XIVForeverDB.statusTimer = false
bar.restyleStatuses()
check("turning time left off unbinds the live timers and hides every timer", live.duration == nil
    and not liveRecord.timer.shown and not sampleRecord.timer.shown and liveRecord.timer.text == "")
XIVForeverDB.statusTimer = nil
bar.restyleStatuses()
check("and on again binds them back", live.duration == liveRecord.timer and liveRecord.timer.shown)
XIVForeverDB.statusTimerAt = "icon"
bar.restyleStatuses()
local box = liveRecord.fit.boxes.buff
check("On the icon centres the timer on the art", liveRecord.timer.points.CENTER ~= nil
    and near(liveRecord.timer.points.CENTER[4], -(box[2] + box[4]) / 2) and liveRecord.timer.points.TOP == nil)
XIVForeverDB.statusTimerAt = nil
XIVForeverDB.statusTimerSize, XIVForeverDB.statusCountSize = 150, 50
bar.restyleStatuses()
check("timer and stack count sizes scale every status", near(liveRecord.timer.size, liveRecord.look.size * 1.5)
    and near(liveRecord.count.size, bar.COUNT_SIZE * 0.5) and near(sampleRecord.timer.size, info.TIMER_LOOK.size * 1.5))
XIVForeverDB.statusTimerSize, XIVForeverDB.statusCountSize = nil, nil
bar.restyleStatuses()
check("and back", liveRecord.timer.points.TOP ~= nil and near(liveRecord.timer.size, liveRecord.look.size))
check("stack counts sit in the icon's top right corner with a thin shadow", liveRecord.count.points.TOPRIGHT[1] == liveRecord.icon
    and liveRecord.count.points.TOPRIGHT[3] == 1 and liveRecord.count.points.TOPRIGHT[4] == 1
    and liveRecord.count.flags == "" and near(liveRecord.count.shadow[1], 0.8))
XIVForeverDB.statusCountAt = "center"
XIVForeverDB.statusCountEdge = "outline"
bar.restyleStatuses()
check("Center moves every stack count to the middle of the art", liveRecord.count.points.TOPRIGHT == nil
    and liveRecord.count.points.CENTER[1] == liveRecord.icon and sampleRecord.count.points.CENTER[1] == sampleRecord.icon)
check("Outline gives them a dark outline", liveRecord.count.flags == "OUTLINE" and sampleRecord.count.flags == "OUTLINE")
XIVForeverDB.statusCountAt = "bottom"
XIVForeverDB.statusCountEdge = "shadow"
bar.restyleStatuses()
check("Bottom right and a deeper shadow", liveRecord.count.points.BOTTOMRIGHT[1] == liveRecord.icon
    and liveRecord.count.flags == "" and near(liveRecord.count.shadow[1], 1.6) and near(liveRecord.count.shadow[2], -1.6))
XIVForeverDB.textEdge = "thick"
bar.restyleStatuses()
check("their own edge wins over Text outline", liveRecord.count.flags == "")
XIVForeverDB.statusCountEdge = "xiv"
bar.restyleStatuses()
check("while XIV follows it", liveRecord.count.flags == "THICKOUTLINE")
XIVForeverDB.textEdge = nil
XIVForeverDB.statusCountAt = nil
bar.restyleStatuses()

local panel = newObject("Frame", nil, UIParent)
panel:SetScale(0.5)
local stageFrame = newObject("Frame", nil, panel)
stageFrame:SetSize(788, 300)
XIVForeverDB.statusEdges = "plus"
local drawn, zoom = info.sample(stageFrame)
local set = info.stage
check("the menu's preview gets its own samples at the bar's true size when only that fits", drawn == set.frame
    and drawn.parent == stageFrame and zoom == 1 and near(drawn:GetEffectiveScale(), info.holder:GetEffectiveScale())
    and #set.slots == #info.SAMPLES and set.edges[1].shown)
check("inset from the stage's top right", drawn.points.TOPRIGHT[2] == "TOPRIGHT"
    and near(drawn.points.TOPRIGHT[3] * drawn.scale, -info.STAGE_PAD) and near(drawn.points.TOPRIGHT[4] * drawn.scale, -info.STAGE_PAD))
check("and it is drawn once", info.sample(stageFrame) == drawn and info.stage == set)
stageFrame:SetSize(2000, 1000)
drawn, zoom = info.sample(stageFrame)
check("a roomy stage magnifies it by whole steps, up to 3x", zoom == info.STAGE_ZOOM
    and near(drawn:GetEffectiveScale(), 3 * info.holder:GetEffectiveScale()))
XIVForeverDB.statusFill, XIVForeverDB.statusSpot = "left", "own"
info.sample(stageFrame)
check("filled from the left, it is inset from the stage's top left", drawn.points.TOPLEFT[2] == "TOPLEFT"
    and near(drawn.points.TOPLEFT[3] * drawn.scale, info.STAGE_PAD))
XIVForeverDB.statusFill, XIVForeverDB.statusSpot = nil, nil
XIVForeverDB.statusEdges = "xiv"
info.sample(stageFrame)
check("its edges follow the setting", not set.edges[1].shown)

local harmful, others = XIVForeverPlayerDebuffs, XIVForeverPlayerOtherStatuses
check("one bar by default: the split bars stay hidden and off", ns.DEFAULTS.statusSplit == "single"
    and not XIVForeverStatusDebuffs.shown and not XIVForeverStatusOther.shown and not harmful.enabled and not others.enabled
    and mine.enchantOn[0] == true and mine.groups.consumable.enabled == false and not mine.groups.enhancements.enabled)
XIVForeverDB.statusSplit = "split"
info.changed()
check("split into 3 groups, each bar shows on its own", info.holder.shown and XIVForeverStatusDebuffs.shown
    and XIVForeverStatusOther.shown and mine.enabled and harmful.enabled and others.enabled
    and harmful.unit == "player" and others.unit == "player")
check("enhancements leave food, world buffs and enchants to Other", mine.groups.enhancements.enabled
    and not mine.groups.buffs.enabled and mine.groups.enhancements.options.candidateFilters.excludeSpellIDs[19705]
    and mine.groups.enhancements.options.candidateFilters.excludeSpellIDs[22888]
    and not mine.groups.enhancements.options.candidateFilters.excludeSpellIDs[1126]
    and mine.enchantOn[0] == false and mine.enchantOn[1] == false and mine.enchantOn[2] == false)
check("Other holds them, enchants included", others.groups.effects.enabled
    and others.groups.effects.options.candidateFilters.includeSpellIDs[19705]
    and others.groups.effects.options.candidateFilters.includeSpellIDs[22888]
    and not others.groups.effects.options.candidateFilters.includeSpellIDs[1126]
    and others.enchants[0] and others.enchants[2] and others.enchantLayout.layoutIndex == info.ENCHANT_INDEX)
check("enfeeblements move to their own bar", not mine.groups.debuffs.enabled and not mine.groups["debuffs+"].enabled
    and harmful.groups.debuffs.enabled and not harmful.groups["debuffs+"].enabled
    and harmful.groups.debuffs.slot.dispel ~= nil)
local P = info.PARTS
local rowTall = fit.h + bar.snap(fit, bar.SLOT.line)
check("the other bars hang one row apart: other effects, then enfeeblements with room for the cleanse bar",
    P[2].holder == XIVForeverStatusOther and P[3].holder == XIVForeverStatusDebuffs
    and P[2].holder.points.TOPRIGHT[1] == P[1].holder and near(P[2].holder.points.TOPRIGHT[4], -rowTall)
    and P[3].holder.points.TOPRIGHT[1] == P[2].holder and near(P[3].holder.points.TOPRIGHT[4], -rowTall - fit.cleanse)
    and near(info.holder.height, fit.h))
local function under(region, part, lift)
    local point = region.points.TOPRIGHT
    return point[1] == part.meter:GetStatusBarTexture() and point[2] == "BOTTOMRIGHT" and near(point[4], lift)
end
check("their live statuses hang from the end of the bar above, however tall it is", under(others, P[1], 0)
    and under(harmful, P[2], -fit.cleanse) and under(P[2].meter, P[1], info.CLOSED)
    and P[1].meter.points.TOPRIGHT[1] == P[1].live and near(P[1].meter.points.TOPRIGHT[4], info.CLOSED))
check("a container's height counts every row and one unit more, so an empty bar takes no room", mine.padding[4] == info.CLOSED
    and P[1].meter.orientation == "VERTICAL" and P[1].meter.reverse and P[1].meter.min == 0
    and near(P[1].meter.max, P[1].meter.height) and P[1].meter.height >= 2 * rowTall + info.CLOSED)
mine.height, others.height = secret(rowTall + 1), secret(1)
P[1].live.scripts.OnUpdate(P[1].live)
check("each frame the bars ease toward those heights without reading them", P[1].meter.value == mine.height
    and P[2].meter.value == others.height and P[1].meter.ease == Enum.StatusBarInterpolation.ExponentialEaseOut
    and P[3].meter.value == 0)
XIVForeverDB.statusOtherSpot = "own"
info.changed()
check("a bar with a place of its own goes there, and the one below hangs from the first", others.points.TOPRIGHT[1] == P[2].live
    and P[2].holder.points.TOPRIGHT[1] == UIParent and near(P[2].holder.points.TOPRIGHT[3], -280)
    and near(P[2].holder.points.TOPRIGHT[4], -120) and P[3].holder.points.TOPRIGHT[1] == P[1].holder
    and under(harmful, P[1], -fit.cleanse) and #info.leading == 1)
XIVForeverDB.statusDebuffsSpot = "own"
info.changed()
check("with none stacked, nothing runs each frame", P[1].live.scripts.OnUpdate == nil
    and near(P[3].holder.points.TOPRIGHT[4], -170) and harmful.points.TOPRIGHT[1] == P[3].live)
XIVForeverDB.statusOtherSpot, XIVForeverDB.statusDebuffsSpot = nil, nil

local function moved()
    ns.Layout.touch()
    mover.scripts.OnUpdate(mover)
end
local map = newObject("Frame", "Map", UIParent)
map.scale = 1
map.shown = false
map.rect = { 1920 - 250, 1080 - 290, 206, 220 }
ns.Layout.obstruct(map)
XIVForeverDB.statusSpot, XIVForeverDB.statusDebuffsSpot = "TOPLEFT", "TOPRIGHT"
info.changed()
local function cornered(part, corner, x, y)
    local point = part.holder.points[corner]
    return point ~= nil and point[1] == UIParent and point[2] == corner and near(point[3], x) and near(point[4], y)
end
check("buffs attach to the top left corner and run rightward, other effects under them", cornered(P[1], "TOPLEFT", 24, -24)
    and mine.flowAnchor == "TOPLEFT" and mine.growth[1] == AnchorUtil.FlowDirection.Right
    and P[2].holder.points.TOPLEFT[1] == P[1].holder and others.flowAnchor == "TOPLEFT"
    and others.points.TOPLEFT[1] == P[1].meter:GetStatusBarTexture() and others.points.TOPLEFT[2] == "BOTTOMLEFT")
check("while debuffs attach to the top right and run leftward", cornered(P[3], "TOPRIGHT", -24, -24)
    and harmful.flowAnchor == "TOPRIGHT" and harmful.growth[1] == AnchorUtil.FlowDirection.Left
    and harmful.points.TOPRIGHT[1] == P[3].live and #info.leading == 1)
map.shown = true
moved()
check("a minimap that comes up in the corner is dodged", cornered(P[3], "TOPRIGHT", -(250 + ns.Layout.CORNER_GAP), -24)
    and cornered(P[1], "TOPLEFT", 24, -24) and near(harmful.lineSize, 30 * pitch) and not mover.shown)
local wide = newObject("Frame", "Wide", UIParent)
wide.rect = { 900, 1080 - 110, 200, 20 }
ns.Layout.obstruct(wide)
moved()
local room = 1920 - 1100 - 250 - 2 * ns.Layout.CORNER_GAP
check("something further along makes its rows shorter instead", cornered(P[3], "TOPRIGHT", -(250 + ns.Layout.CORNER_GAP), -24)
    and near(harmful.lineSize, math.floor(room / pitch) * pitch) and near(P[3].holder.width, harmful.lineSize)
    and harmful.lineSize < 30 * pitch)
local placed = P[3].holder.points.TOPRIGHT
moved()
check("and nothing is laid out again when nothing moved", P[3].holder.points.TOPRIGHT == placed)
combat = true
wide.shown, map.shown = false, false
moved()
check("in a fight a bar stays put until it ends", P[3].holder.points.TOPRIGHT == placed and info.layoutPending)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("then takes the free corner", cornered(P[3], "TOPRIGHT", -24, -24))

XIVForeverDB.statusSpot, XIVForeverDB.statusDebuffsSpot = "BOTTOMRIGHT", nil
info.changed()
check("in a bottom corner the rows grow upward", cornered(P[1], "BOTTOMRIGHT", -24, 24)
    and mine.growth[2] == AnchorUtil.FlowDirection.Up and mine.padding[3] == info.CLOSED and mine.padding[4] == 0
    and not P[1].meter.reverse and near(P[2].holder.points.BOTTOMRIGHT[4], rowTall)
    and near(P[3].holder.points.BOTTOMRIGHT[4], rowTall + fit.cleanse)
    and harmful.points.BOTTOMRIGHT[2] == "TOPRIGHT" and near(harmful.points.BOTTOMRIGHT[4], fit.cleanse))
info.sample(stageFrame)
check("the menu's preview still reads from the top", info.stage.frame.points.TOPRIGHT ~= nil
    and info.stage.slots[1].slot.points.TOPRIGHT ~= nil)
XIVForeverDB.statusSpot, XIVForeverDB.statusDebuffsSpot = "TOPLEFT", "BOTTOMLEFT"
info.changed()
local options = ns.Options
ns.Options = { set = function(key, value) XIVForeverDB[key] = value end }
P[1].holder.rect = { 360, 1080 - 24 - 31, 840, 31 }
XIVForeverDB.statusSpot = "own"
info.takeOwnPlace("status")
info.changed()
check("a bar let go of its corner stays where it was and keeps running the same way", XIVForeverDB.statusAt == "TOPLEFT"
    and near(XIVForeverDB.statusX, 360) and near(XIVForeverDB.statusY, -24) and XIVForeverDB.statusFill == "left"
    and near(P[1].holder.points.TOPLEFT[3], 360) and mine.flowAnchor == "TOPLEFT" and info.ownPlaces() == 1)
P[3].holder.rect = { 24, 222, 840, 31 }
XIVForeverDB.statusFill = "right"
XIVForeverDB.statusDebuffsSpot = "own"
info.takeOwnPlace("statusDebuffs")
check("a second one leaves the first's direction alone", XIVForeverDB.statusFill == "right"
    and XIVForeverDB.statusDebuffsAt == "BOTTOMLEFT" and near(XIVForeverDB.statusDebuffsY, 222) and info.ownPlaces() == 2)
ns.Options = options
P[1].holder.rect, P[3].holder.rect = nil, nil
for _, key in ipairs({ "statusSpot", "statusAt", "statusX", "statusY", "statusFill", "statusDebuffsSpot", "statusDebuffsAt",
    "statusDebuffsX", "statusDebuffsY" }) do
    XIVForeverDB[key] = nil
end
info.changed()
XIVForeverDB.statusDebuffsScale = 150
XIVForeverDB.statusOtherAlpha = 40
info.changed()
check("each keeps its own size and transparency", near(XIVForeverStatusDebuffs.scale, 1.5) and near(info.holder.scale, 1)
    and near(XIVForeverStatusOther.alpha, 0.6) and info.holder.alpha == 1)
check("and a bigger bar still starts where the one above ends", near(P[3].holder.points.TOPRIGHT[4],
    -rowTall / 1.5 - P[3].fit.cleanse))
XIVForeverDB.statusDebuffsScale = nil
XIVForeverDB.statusOtherAlpha = nil
XIVForeverDB.statusEdges = nil
info.changed()
check("XIV+ edges keep categories on their bars", mine.groups.DRUID.enabled and not mine.groups.consumable.enabled
    and not mine.groups.world.enabled and mine.groups.other.enabled and not mine.groups.enhancements.enabled
    and others.groups.consumable.enabled and others.groups.world.enabled and not others.groups.effects.enabled
    and harmful.groups["debuffs+"].enabled and not harmful.groups.debuffs.enabled)
info.preview()
local function samplesShown(part, list)
    for i in ipairs(info.SAMPLES) do
        if (part.samples.slots[i].slot.shown == true) ~= (list[i] == true) then return false end
    end
    return true
end
check("samples show on the bar they belong to", samplesShown(P[1], { true, true, true, true, nil, nil, true })
    and samplesShown(P[3], { [8] = true, [9] = true, [10] = true }) and samplesShown(P[2], { [5] = true, [6] = true })
    and P[2].samples.frame.shown and P[3].samples.frame.shown)
check("the first sample on each bar starts at its corner", near(P[3].samples.slots[8].slot.points.TOPRIGHT[4], 0)
    and near(P[2].samples.slots[5].slot.points.TOPRIGHT[4], 0) and near(P[2].samples.slots[6].slot.points.TOPRIGHT[3], -pitch))
run(5)

XIVForeverDB.statusSplit = "row"
XIVForeverDB.statusFill = "right"
map.shown = true
info.changed()
info.preview()
local close = fit.w + bar.snap(fit, 1)
local clear = 250 + ns.Layout.CORNER_GAP
check("as one row, buffs start in the top left corner and debuffs in the top right, clear of the minimap",
    ns.DEFAULTS.statusRowSpot == "top" and cornered(P[1], "TOPLEFT", 24, -24) and cornered(P[3], "TOPRIGHT", -clear, -24)
    and mine.flowAnchor == "TOPLEFT" and mine.growth[1] == AnchorUtil.FlowDirection.Right
    and harmful.flowAnchor == "TOPRIGHT" and harmful.growth[1] == AnchorUtil.FlowDirection.Left
    and not P[2].holder.shown and not others.enabled and P[1].live.scripts.OnUpdate == nil)
check("each end stops at the middle of the screen", near(mine.lineSize, math.floor((960 - 24) / close) * close)
    and near(harmful.lineSize, math.floor((960 - clear) / close) * close)
    and near(P[1].holder.width, mine.lineSize) and near(P[3].holder.width, harmful.lineSize))
wide.rect = { 700, 1080 - 110, 200, 20 }
wide.shown = true
moved()
check("or before something in between", near(mine.lineSize, math.floor((700 - 24 - 24) / close) * close))
wide.shown, map.shown = false, false
XIVForeverDB.statusRowSpot = "bottom"
info.changed()
check("they can start from the bottom corners instead, growing upward", cornered(P[1], "BOTTOMLEFT", 24, 24)
    and cornered(P[3], "BOTTOMRIGHT", -24, 24) and mine.growth[2] == AnchorUtil.FlowDirection.Up
    and harmful.growth[2] == AnchorUtil.FlowDirection.Up)
stageFrame:SetSize(788, 300)
drawn, zoom = info.sample(stageFrame)
check("the menu's preview shows both ends on one line", info.stage.slots[1].slot.points.TOPLEFT[1] == drawn
    and info.stage.slots[8].slot.points.TOPRIGHT[1] == drawn and near(info.stage.slots[8].slot.points.TOPRIGHT[4], 0)
    and drawn.width * drawn.scale > 788 - 2 * info.STAGE_PAD - close * drawn.scale)
XIVForeverDB.statusRowSpot = "own"
info.changed()
info.preview()
check("with a place of its own, buffs and debuffs share one row above the target bar", P[1].holder.shown and P[3].holder.shown
    and not P[2].holder.shown and not others.enabled and harmful.enabled and P[1].holder.points.TOP[1] == UIParent
    and P[1].holder.points.TOP[3] == 0 and P[1].holder.points.TOP[4] == -42 and P[3].holder.points.TOP[4] == -42
    and near(P[1].holder.width, 20 * close - (close - fit.w)) and near(P[3].holder.width, P[1].holder.width)
    and ns.Layout.frames.statusRow == P[1].holder)
check("buffs run from its left end and debuffs from its right, each with its share", mine.flowAnchor == "TOPLEFT"
    and mine.growth[1] == AnchorUtil.FlowDirection.Right and near(mine.lineSize, 12 * close)
    and harmful.flowAnchor == "TOPRIGHT" and harmful.growth[1] == AnchorUtil.FlowDirection.Left
    and near(harmful.lineSize, 8 * close) and harmful.points.TOPRIGHT[1] == P[3].live)
check("every buff and enchant is on it, and debuffs only on the right", mine.groups.consumable.enabled
    and mine.groups.world.enabled and mine.groups.DRUID.enabled and mine.enchantOn[0] == true
    and not mine.groups["debuffs+"].enabled and harmful.groups["debuffs+"].enabled)
check("its samples do the same", samplesShown(P[1], { true, true, true, true, true, true, true })
    and samplesShown(P[3], { [8] = true, [9] = true, [10] = true })
    and near(P[1].samples.slots[2].slot.points.TOPLEFT[3], close)
    and near(P[3].samples.slots[9].slot.points.TOPRIGHT[3], -close))
check("and nothing runs each frame", P[1].live.scripts.OnUpdate == nil)
XIVForeverDB.statusRowScale, XIVForeverDB.statusRowAlpha, XIVForeverDB.statusRowLength = 200, 50, 30
info.changed()
check("it has its own size, transparency and length", P[1].holder.scale == 2 and P[3].holder.scale == 2
    and near(P[1].holder.alpha, 0.5) and near(P[1].holder.points.TOP[4], -21)
    and near(mine.lineSize, 18 * (fit.w + bar.snap(fit, 1))) and near(harmful.lineSize, 12 * (fit.w + bar.snap(fit, 1))))
XIVForeverDB.statusRowScale, XIVForeverDB.statusRowAlpha, XIVForeverDB.statusRowLength = nil, nil, nil
XIVForeverDB.statusRowGap = 6
info.changed()
local loose = fit.w + bar.snap(fit, 6)
check("and its own icon spacing", near(mine.lineSize, 12 * loose) and near(P[1].holder.width, 20 * loose - (loose - fit.w))
    and near(mine.groups.DRUID.options.layout.elementSpacing, bar.snap(fit, 6)))
XIVForeverDB.statusRowGap = nil
info.changed()
stageFrame:SetSize(788, 300)
drawn, zoom = info.sample(stageFrame)
local columns = (drawn.width + close - fit.w) / close
check("the menu's preview shortens the row to fit and keeps both ends", zoom == 1 and drawn.width * drawn.scale <= 788 - 2 * info.STAGE_PAD
    and near(columns, math.floor(columns + 0.5)) and columns >= 10
    and info.stage.slots[1].slot.points.TOPLEFT[1] == drawn and info.stage.slots[8].slot.points.TOPRIGHT[1] == drawn)
XIVForeverDB.statusFill = nil
XIVForeverDB.statusRowSpot = nil
run(5)
XIVForeverDB.statusSplit = nil
XIVForeverDB.statusEdges = "xiv"
info.changed()
check("and back to one bar", not XIVForeverStatusDebuffs.shown and not XIVForeverStatusOther.shown and not harmful.enabled
    and mine.groups.buffs.enabled and mine.groups.debuffs.enabled and mine.enchantOn[0] == true
    and samplesShown(P[1], { true, true, true, true, true, true, true, true, true, true }))

combat = true
XIVForeverDB.statusInfo = "game"
info.changed()
check("Default in a fight hides the bar, and the game's frames wait for the fight to end", not info.holder.shown
    and not mine.enabled and BuffFrame.parent == info.veil and info.veilPending)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("then come back where they were, with the mouse", BuffFrame.parent == UIParent and DebuffFrame.parent == UIParent
    and mouseOn(BuffFrame) and BuffFrame.CollapseAndExpandButton.mouse)
XIVForeverDB.statusInfo = nil
info.changed()

local moduleOn = true
handles = {}
DaylightUI = { API = {
    IsModuleEnabled = function(name) return name == "Buffs" and moduleOn end,
    For = function()
        return { StandIn = function(what)
            local h = { what = what }
            handles[what] = h
            return h
        end }
    end,
    Off = function(h) handles[h.what] = nil end,
} }
loaded.DaylightUI_Buffs = true
info.changed()
check("with DaylightUI's buffs, XIV Forever stands in for its buff and debuff bars", handles.buffs and handles.debuffs and info.on)
check("and leaves hiding the game's frames to DaylightUI", BuffFrame.parent == UIParent and not info.veilWanted)
moduleOn = false
info.changed()
check("with DaylightUI's Buffs & Debuffs off, it hides the game's frames itself", info.on and BuffFrame.parent == info.veil)
moduleOn = true
DaylightUI = nil
loaded.DaylightUI_Buffs = nil
info.changed()

UnitGUID = function(u) return unitOf(u) and unitOf(u).guid end
C_Timer.NewTicker = function() return { Cancel = function() end } end
units.player = { name = "Xivtest", level = 60 }
units.target = { name = "Kobold", level = 5, hp = 250, max = 300, hostile = true, guid = "Creature-kobold" }
fire("PLAYER_TARGET_CHANGED")
local trail = target.trail
check("the target and focus bars carry XIV's white trail", trail.look == ns.Trails.LOOKS.target
    and focus.trail.look == ns.Trails.LOOKS.target and not trail.gain)
check("a new target starts clean and drops on the frame", trail.prev == 250 and trail.loss.value == 0
    and target.gauge.fill.ease == 0)
units.target.hp = 200
unitEvent("UNIT_HEALTH", "target")
check("a hit holds the lost part from the last HP", trail.top.value == 250 and trail.loss.value == 1 and trail.prev == 200)
unitEvent("UNIT_MAXHEALTH", "target")
check("a new max HP drops it", trail.loss.value == 0)
units.target.hp = 250
unitEvent("UNIT_MAXHEALTH", "target")
local focusHp = units.focus.hp
units.focus.hp = focusHp - 2
unitEvent("UNIT_HEALTH", "focus")
check("a hit on the focus holds its lost part too", focus.trail.top.value == focusHp and focus.trail.loss.value == 1
    and focus.gauge.fill.ease == 0)
units.focus.hp = focusHp
unitEvent("UNIT_MAXHEALTH", "focus")
check("DoT damage left is on by default, and off here", ns.DEFAULTS.targetDots == true and target.shade.value == 0)
XIVForeverDB.targetDots = true
bar.refresh()
ns.Dots.onSent("Kobold", "Cast-target", 8921)
ns.Dots.onCast("Cast-target", 8921)
check("on, your Moonfire darkens the target's bar back from the fill's end",
    target.shade.points.TOPRIGHT[1] == target.gauge.fill:GetStatusBarTexture() and target.shade.value == 12
    and target.shade.max == 300 and target.shade.width == bar.BAR.w * ns.DEFAULTS.targetLength / 100 - 2)
check("the focus bar shows none while the focus has none", focus.shade.value == 0)
unitEvent("UNIT_MAXHEALTH", "target")
check("a new max HP keeps the damage left", target.shade.value == 12)
XIVForeverDB.targetDots = false
bar.refresh()
check("off again, the shade empties", target.shade.value == 0 and not ns.Dots.wanted.target)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
