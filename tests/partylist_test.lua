local dir = arg[1]
local now = 100
local frames = {}
local failed = false

local secretMeta = { __secret = true }
local function secret(v) return setmetatable({ v = v }, secretMeta) end
issecretvalue = function(v) return type(v) == "table" and getmetatable(v) == secretMeta end

local combat = false
local protectedWrites = 0

local function runSecure(body, frame, owner)
    local fn = assert(loadstring(body))
    setfenv(fn, setmetatable({ self = frame, owner = owner }, { __index = _G }))
    return fn()
end

local function fireWrap(frame, script)
    local wrap = frame.wraps and frame.wraps[script]
    if wrap then
        runSecure(wrap.body, frame, wrap.header)
    end
end

local function newObject(kind, name, parent)
    local o = { kind = kind, name = name, parent = parent, scripts = {}, shown = true, alpha = 1, scale = 1,
        points = {}, level = 1, events = {}, attrs = {}, min = 0, max = 1, value = 0 }
    setmetatable(o, { __index = function(_, k)
        if type(k) == "string" and k:match("^%u") then
            return function() end
        end
        return nil
    end })
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:Show()
        if self.secure and combat then protectedWrites = protectedWrites + 1 end
        self.shown = true
        fireWrap(self, "OnShow")
    end
    function o:Hide()
        if self.secure and combat then protectedWrites = protectedWrites + 1 end
        self.shown = false
        fireWrap(self, "OnHide")
    end
    function o:SetFrameRef(k, f) self.refs = self.refs or {} self.refs[k] = f end
    function o:GetFrameRef(k) return self.refs[k] end
    function o:Execute(body) runSecure(body, self) end
    function o:RunAttribute(k) runSecure(self.attrs[k], self) end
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
    function o:SetAttribute(k, v)
        if self.secure and combat then protectedWrites = protectedWrites + 1 end
        self.attrs[k] = v
    end
    function o:GetAttribute(k) return self.attrs[k] end
    function o:SetAlpha(a) self.alpha = a self.alphaFrom = nil end
    function o:SetAlphaFromBoolean(b, t, f) self.alphaFrom = { b, t, f } end
    function o:SetScale(s) self.scale = s end
    function o:GetEffectiveScale()
        if self.parent then return (self.scale or 1) * self.parent:GetEffectiveScale() end
        return self.scale or 1
    end
    function o:GetLeft() return 0 end
    function o:GetRight() return 0 end
    function o:GetTop() return 0 end
    function o:GetPoint()
        for point, v in pairs(self.points) do return point, v[1], v[2], v[3], v[4] end
    end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel, relPoint, x, y } end
    function o:SetHitRectInsets(...) self.hitInsets = { ... } end
    function o:ClearAllPoints() self.points = {} end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:SetWidth(w) self.width = w end
    function o:SetHeight(h) self.height = h end
    function o:SetFrameLevel(l) self.level = l end
    function o:GetFrameLevel() return self.level end
    function o:GetParent() return self.parent end
    function o:SetParent(p) self.parent = p end
    function o:CreateTexture() return newObject("Texture", nil, self) end
    function o:CreateMaskTexture() return newObject("MaskTexture", nil, self) end
    function o:CreateFontString() return newObject("FontString", nil, self) end
    function o:SetFont(path, size, flags) self.font, self.size, self.flags = path, size, flags return true end
    function o:SetText(t) assert(self.font, "FontString:SetText(): Font not set") self.text = t end
    function o:SetFormattedText(fmt, v)
        if issecretvalue(v) then self.text = "secret" self.secretText = v return end
        self.text = string.format(fmt, v)
    end
    function o:SetTextColor(r, g, b, a) self.color = { r, g, b, a } end
    function o:SetShadowOffset(x, y) self.shadow = { x, y } end
    function o:SetVertexColor(r, g, b, a) self.color = { r, g, b, a } end
    function o:SetStatusBarColor(r, g, b, a) self.color = { r, g, b, a } end
    function o:SetTexture(t) self.texture = t end
    function o:SetColorTexture(r, g, b) self.texture, self.color = "color", { r, g, b } end
    function o:SetAtlas(a) self.atlas = a end
    function o:SetDesaturated(v) self.desaturated = v end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:GetStatusBarTexture()
        self.bar = self.bar or newObject("Texture", nil, self)
        return self.bar
    end
    function o:RegisterUnitEvent(event, unit) self.events[event] = unit end
    function o:UnregisterAllEvents() self.events = {} end
    function o:SetTimerDuration(d, interpolation, direction) self.timer = { d = d, direction = direction } end
    function o:SetMinMaxValues(a, b) self.min, self.max = a, b end
    function o:SetValue(v, ease) self.value, self.ease = v, ease end
    function o:CreateAnimationGroup()
        local g = newObject("AnimationGroup", nil, self)
        function g:CreateAnimation(kind) return newObject(kind, nil, self) end
        return g
    end
    return o
end

local visible = true
UnitIsVisible = function() return visible end
SetPortraitTexture = function(texture, unit, unmasked)
    texture.texture = "portrait:" .. unit
    texture.unmasked = unmasked
end

CreateFrame = function(kind, name, parent, template)
    local o = newObject(kind, name, parent)
    o.secure = template and template:find("Secure") and true or nil
    if kind == "PlayerModel" then
        function o:SetUnit(u) self.loaded = u return true end
        function o:SetShown(v)
            local was = self.shown
            self.shown = v and true or false
            if self.shown and not was and self.scripts.OnShow then self.scripts.OnShow(self) end
        end
        function o:SetDesaturation(v) self.desaturation = v end
    end
    if template == "PetFrameHappinessTemplate" then
        o.updates = 0
        function o:UpdateHappiness() self.updates = self.updates + 1 end
    end
    if kind == "AuraContainer" then
        o.groups = {}
        o.enabled = false
        function o:SetUnit(u) self.unit = u end
        function o:SetAuraGroupLayout(key, layout) self.groups[key].options.layout = layout end
        function o:SetAuraGroupFilterString(key, filter) self.groups[key].filter = filter end
        function o:SetAuraGroupMaxFrameCount(key, max) self.groups[key].max = max end
        function o:SetAuraGroupEnabled(key, on) self.groups[key].enabled = on end
        function o:SetFlowLayoutMaximumLineSize(size) self.lineSize = size end
        function o:AddAuraGroup(key, filter, options)
            local slot = CreateFrame("AuraButton", nil, self)
            function slot:SetIcon(t) self.icon = t end
            function slot:SetDurationText(fs, opts) self.duration = fs self.durationOptions = opts end
            function slot:ClearDurationText() self.duration = nil self.durationOptions = nil end
            function slot:SetApplicationCount(fs) self.count = fs end
            function slot:AddDispelTypeTexture(texture, opts) self.dispel = { texture = texture, options = opts } end
            options.initializeFrame(slot)
            self.groups[key] = { filter = filter, options = options, slot = slot }
        end
        function o:SetEnabled(v) self.enabled = v end
        function o:UpdateAllAuras() self.refreshed = (self.refreshed or 0) + 1 end
    end
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject("Frame", "UIParent")
function UIParent:GetEffectiveScale() return 768 / 1080 end
GetPhysicalScreenSize = function() return 1920, 1080 end
function UIParent:GetHeight() return 1080 end
GetTime = function() return now end
hooksecurefunc = function() end
SecureHandlerWrapScript = function(frame, script, header, body)
    frame.wraps = frame.wraps or {}
    frame.wraps[script] = { header = header, body = body }
end
securecallfunction = function(fn, ...) return fn(...) end
GameTooltip_Hide = function() end
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
Enum = {
    StatusBarTimerDirection = { ElapsedTime = 0, RemainingTime = 1 },
    StatusBarInterpolation = { Immediate = 0, ExponentialEaseOut = 1 },
    LuaCurveType = { Linear = 0, Step = 1, Cosine = 2 },
    DurationTextBindingProperty = { RemainingDuration = 0 },
    CustomAuraButtonDispelTypeTextureStyle = { CustomAsset = 4 },
}
CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end
C_DurationUtil = { CreateDuration = function()
    return { SetTimeFromStart = function(self, start, length) self.start, self.length = start, length end }
end }
AnchorUtil = { FlowDirection = { Right = 1, Down = 2 } }
local function newCurve()
    local c = { points = {} }
    function c:SetType(t) self.type = t end
    function c:AddPoint(x, color) self.points[#self.points + 1] = { x = x, color = color } end
    function c:ClearPoints() self.points = {} end
    return c
end
C_CurveUtil = { CreateColorCurve = newCurve, CreateCurve = newCurve }
C_StringUtil = { CreateNumericRuleFormatter = function()
    return { AddBreakpoint = function() end }
end }
C_AddOns = { IsAddOnLoaded = function() return false end }
local timers = {}
C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
RegisterUnitWatch = function(f)
    if combat then protectedWrites = protectedWrites + 1 end
    f.unitWatch = true
end
UnregisterUnitWatch = function(f)
    if combat then protectedWrites = protectedWrites + 1 end
    f.unitWatch = false
end
RegisterStateDriver = function(f, state, rule)
    if combat then protectedWrites = protectedWrites + 1 end
    f.drivers = f.drivers or {}
    f.drivers[state] = rule
end
UnregisterStateDriver = function(f, state)
    if combat then protectedWrites = protectedWrites + 1 end
    f.drivers = f.drivers or {}
    f.drivers[state] = nil
end
RAID_CLASS_COLORS = {
    PRIEST = { r = 1, g = 1, b = 1 },
    WARRIOR = { r = 0.78, g = 0.61, b = 0.43 },
    SHAMAN = { r = 0, g = 0.44, b = 0.87 },
    MAGE = { r = 0.25, g = 0.78, b = 0.92 },
    HUNTER = { r = 0.67, g = 0.83, b = 0.45 },
}
CurveConstants = { ScaleTo100 = "to100" }
local grouped = false
IsInGroup = function() return grouped end
rawset(_G, "PartyFrame", newObject("Frame", "PartyFrame", UIParent))
InCombatLockdown = function() return combat end
rawset(_G, "TargetFrame", newObject("Button", "TargetFrame", UIParent))
rawset(_G, "FocusFrame", newObject("Button", "FocusFrame", UIParent))

local me = { name = "Lyse", surname = "Hext", class = "PRIEST", level = 100, hp = secret(3000), max = 3412,
    power = secret(4000), powerMax = 4580, powerType = 0, dead = false, connected = true, leader = false, ready = nil,
    rez = false }
local members = {}
UnitExists = function(u) return u == "player" or members[u] == true end
UnitName = function() return me.name, me.surname end
UnitClass = function() return "Priest", me.class end
UnitLevel = function() return me.level end
UnitHealth = function() return me.hp end
UnitHealthMax = function() return me.max end
UnitGetTotalAbsorbs = function() return secret(200) end
UnitGetIncomingHeals = function() return nil end
UnitPower = function() return me.power end
UnitPowerType = function() return me.powerType end
UnitHealthPercent = function(_, predicted, curve) return secret({ predicted = predicted, curve = curve }) end
UnitPowerMax = function() return me.powerMax end
UnitIsDeadOrGhost = function() return me.dead end
UnitIsConnected = function() return me.connected end
UnitIsUnit = function(a, b) return a == b end
UnitInRange = function() return false, false end
UnitIsGroupLeader = function() return me.leader end
UnitHasIncomingResurrection = function() return me.rez end
GetReadyCheckStatus = function() return me.ready end
C_IncomingSummon = { HasIncomingSummon = function() return false end, IncomingSummonStatus = function() return 0 end }
UnitCastingInfo = function() return me.cast end
UnitChannelInfo = function() return nil end
UnitCastingDuration = function() return { cast = true } end
UnitChannelDuration = function() return { channel = true } end
UnitCanAttack = function() return false end
UnitAffectingCombat = function() return combat end
UnitPlayerControlled = function() return true end

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end

GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
load("Media.lua")
CLASS_ICON_TCOORDS = {}
for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID",
    "DEATHKNIGHT", "MONK", "DEMONHUNTER", "EVOKER" }) do
    CLASS_ICON_TCOORDS[class] = { 0, 0.25, 0, 0.25 }
end
load("Appearance.lua")
load("JobIcons.lua")
load("Layout.lua")
load("GlowText.lua")
ns.CastBar = { TEXT_COLOR = { 0.965, 0.949, 0.922 }, EDGE_COLOR = { 0.706, 0.592, 0.251 } }
load("DotSpells.lua")
load("Dots.lua")
load("Trails.lua")
load("TargetBar.lua")
local refreshes, updates = 0, 0
ns.Party = { update = function() updates = updates + 1 end }
function ns.Party.newMark(frame, kind)
    local mark = CreateFrame("Frame", nil, frame)
    mark.kind = kind
    mark:Hide()
    return mark
end
ns.PartyNav = { refresh = function() refreshes = refreshes + 1 end }
local petPlacements = 0
ns.ParameterBar = { placePet = function() petPlacements = petPlacements + 1 end }
load("PartyList.lua")

local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

local list = ns.PartyList
local rows = list.rows
local holder = _G.XIVForeverPartyList
local function tick(seconds)
    now = now + seconds
    holder.scripts.OnUpdate(holder, seconds)
end
local function shownDigits(row)
    local n = 0
    for _, glyph in ipairs(row.digits) do
        if glyph.core.shown then n = n + 1 end
    end
    return n
end
local function same(a, b) return math.abs(a[1] - b[1]) < 1e-6 and math.abs(a[2] - b[2]) < 1e-6 and math.abs(a[3] - b[3]) < 1e-6 end

XIVForeverDB = { partyList = "game" }
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_ENTERING_WORLD")

check("ten rows, five for members and five for pets, all secure unit buttons", #rows == 10 and rows[1].secure
    and rows[10].secure and not rows[5].pet and rows[6].pet and not rows[6].shown)
check("the list stays hidden until the test starts", not holder.shown)
check("rows step down by 40 at 1080p", rows[2].points.TOPLEFT[4] == -40 and rows[5].points.TOPLEFT[4] == -160)
check("placed and scaled like the target bar", holder.scale == 1 and holder.points.TOPLEFT[3] == 24 and holder.points.TOPLEFT[4] == -300)
check("clicks target, right click opens the menu, with or without Shift, Ctrl or Alt", rows[1].attrs["*type1"] == "target"
    and rows[1].attrs["*type2"] == "togglemenu")
check("pointing at a row shows that member's tooltip", rows[1].scripts.OnEnter == ns.TargetBar.unitTip
    and rows[1].scripts.OnLeave == GameTooltip_Hide)
check("each row has its own status container for real units", rows[1].statuses.groups.debuffs.filter == "HARMFUL"
    and rows[1].statuses.groups.buffs.filter == "HELPFUL|PLAYER" and not rows[1].statuses.enabled)
check("party debuffs that can be cleansed get FFXIV's white bar", rows[1].statuses.groups.debuffs.slot.dispel
    and rows[1].statuses.groups.debuffs.slot.dispel.options == ns.TargetBar.cleanseOptions
    and rows[1].statuses.groups.buffs.slot.dispel == nil)

combat = true
list.toggleTest()
check("in a fight the test waits: nothing protected is touched", not holder.shown and protectedWrites == 0 and list.testPending)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("it starts when the fight ends", holder.shown and list.testing and not list.testPending)
check("D-pad targeting and the party tiles are told", refreshes == 1 and updates >= 1)

local mine = rows[1]
check("row 1 is you, as a real unit", mine.attrs.unit == "player" and mine.unit == "player")
check("your name with your surname", mine.name.fs.text == "Lyse Hext" and mine.name.rings[2].copies[8].text == "Lyse Hext")
check("a priest shows White Mage from the job atlas", mine.job.shown and mine.job.texture == ns.JobIcons.ATLAS
    and mine.job.coords[1] == 7 / 8 and mine.job.coords[3] == 2 / 8)
check("three level digits for level 100", shownDigits(mine) == 3)
check("hidden health goes straight to the number and the bar", mine.health.fs.text == "secret"
    and issecretvalue(mine.hp.fill.value) and mine.hp.fill.max == 3412)
check("hidden shields go to both shield bars", issecretvalue(mine.hp.shield.value) and issecretvalue(mine.hp.over.value))
check("no incoming heals reads as zero", mine.hp.heal.value == 0)
check("hidden power fills the MP bar", issecretvalue(mine.mp.fill.value) and mine.power.fs.text == "secret")
check("FFXIV's own white \226\150\188 sits at the HP bar's bottom left, over the bar, 1:1 from its hr1 art",
    mine.down.texture == list.ATLAS and mine.down.parent == mine.words and mine.down.coords[1] == 0
    and mine.down.coords[2] == 26 / 512 and mine.down.coords[3] == 288 / 512 and mine.down.coords[4] == 312 / 512
    and mine.down.width == 13 and mine.down.height == 12 and mine.down.points.TOPLEFT[1] == mine
    and mine.down.points.TOPLEFT[3] == list.ORIGIN.x + 5 and mine.down.points.TOPLEFT[4] == -(list.ORIGIN.y + 5))
check("hidden health shows it through the missing-HP curve, current HP only", issecretvalue(mine.down.alpha)
    and mine.down.alpha.v.curve == ns.TargetBar.missing and mine.down.alpha.v.predicted == false)
check("your row never fades for range", mine.body.alpha == 1 and mine.body.alphaFrom == nil)
check("your statuses come from the game", mine.statuses.enabled and mine.statuses.unit == "player")
check("your row listens for your health and casts", mine.body.events.UNIT_HEALTH == "player" and mine.body.events.UNIT_SPELLCAST_START == "player")
check("name in FFXIV's fitted colour", same(mine.name.fs.color, list.TEXT.core) and same(mine.name.rings[2].copies[1].color, list.TEXT.edge)
    and math.abs(mine.name.rings[2].copies[1].color[4] - 0.323) < 1e-6)
check("the edge ring sits half a pixel out, the halo a pixel", mine.name.rings[2].copies[1].points.CENTER[3] == 0.502
    and mine.name.rings[1].copies[1].points.CENTER[3] == 1.055)

local samples = ns.Party.samples
check("the party tiles get you, four samples and a pet", #samples == 6 and samples[1].unit == "player" and samples[1].sample == nil
    and samples[2].sample == 2 and samples[5].sample == 5 and samples[3].frame == rows[3].tile and samples[6].frame == rows[6].tile)

check("sample rows have no unit to click", rows[2].attrs.unit == nil and rows[2].sample == list.SAMPLES[1])
check("samples get XIV job icons and your level", rows[2].job.coords[1] == 4 / 8 and rows[2].job.coords[3] == 2 / 8
    and shownDigits(rows[2]) == 3)
check("the sample name", rows[3].name.fs.text == "Stormhoof")

local r2, r3, r4, r5 = rows[2], rows[3], rows[4], rows[5]
check("phase 0, row 2: plain, full health", r2.health.fs.text == "4870" and r2.hp.fill.value == 4870 and not r2.dim)
check("phase 0, row 3: dead, greyed, 0 HP", r3.dim and r3.health.fs.text == "0" and same(r3.name.fs.color, list.DIM_TEXT.core) and r3.job.desaturated)
check("dead members lose their statuses", not r3.buffSlots[1].shown)
check("full health has no \226\150\188, a dead member keeps it", r2.down.alpha == 0 and r3.down.alpha == 1)
check("phase 0, row 4: casting replaces the name line", r4.cast.frame.shown and r4.castText.fs.shown and not r4.name.fs.shown
    and not r4.box.core.shown and shownDigits(r4) == 0 and r4.castText.fs.text == "Frostbolt")
check("phase 0, row 5: ready check over the job icon", r5.center.shown and r5.center.atlas == "UI-LFG-ReadyMark-Raid")
check("samples show two buffs", r2.buffSlots[1].shown and r2.buffSlots[2].shown and not r2.debuffSlot.shown)
local own = r2.buffSlots[1].timer
check("timers small enough for 28m to fit under the icon, in the timer cut of Axis", own.size == 9.5
    and own.font:find("AxisTimer") ~= nil
    and ns.TargetBar.TIMER_SIZE == 10)
check("no outline or shadow on party timers, as in FFXIV", own.shadow[1] == 0 and own.shadow[2] == 0)
check("your own statuses' timers are pale green", same(own.color, list.OWN_TIMER))
check("timers sit just under the icon, centred", own.points.TOP[3] == 23 / 2
    and math.abs(own.points.TOP[4] + (26.4 - 0.15 * 9.5)) < 1e-9)
check("debuff timers are white", same(r2.debuffSlot.timer.color, list.OTHER_TIMER))
check("icons step by 25, the target bar's pitch", r2.buffSlots[2].points.TOPLEFT[3] - r2.buffSlots[1].points.TOPLEFT[3] == 25)
local real = rows[1].statuses.groups
check("real buffs (yours) get the green timer, real debuffs the white", same(real.buffs.slot.duration.color, list.OWN_TIMER)
    and same(real.debuffs.slot.duration.color, list.OTHER_TIMER) and real.buffs.slot.duration.size == 9.5)
local ownCurve = real.buffs.slot.durationOptions.textColor.curve.points
local otherCurve = real.debuffs.slot.durationOptions.textColor.curve.points
check("real timers pulse orange when running out, then return to green or white", math.abs(ownCurve[#ownCurve].color.g - list.OWN_TIMER[2]) < 1e-9
    and math.abs(otherCurve[#otherCurve].color.g - list.OTHER_TIMER[2]) < 1e-9 and ownCurve[1].color.r == 1)

tick(1.25)
check("the sample cast fills over 2.5 seconds", math.abs(r4.cast.fill.value - 0.5) < 1e-6)

tick(2.75)
check("phase 1, row 2: shields in and above the bar", r2.hp.fill.value == 3896 and math.abs(r2.hp.shield.value - 0.35 * 4870) < 1e-6
    and r2.hp.over.value == r2.hp.shield.value)
check("phase 1, row 3: offline is greyed", r3.dim)
check("an offline sample at full health has no \226\150\188", r3.down.alpha == 0)
check("phase 1, row 4: a dispellable debuff with FFXIV's cleanse bar first", r4.debuffSlot.shown and r4.debuffSlot.icon.texture == list.SAMPLES[3].debuff
    and r4.debuffSlot.cleanse.shown and r4.debuffSlot.cleanse.texture == ns.TargetBar.CLEANSE
    and r4.debuffSlot.points.TOPLEFT[1] == r4.shelf and r4.debuffSlot.points.TOPLEFT[3] == 0
    and r4.shelf.points.TOPLEFT[3] == 46 + 203)
check("the name line comes back after the cast", r4.name.fs.shown and r4.box.core.shown and not r4.cast.frame.shown)
check("phase 1, row 5: summon pending", r5.center.atlas == "RaidFrame-Icon-SummonPending")

tick(4)
check("phase 2, row 2: low health with an incoming heal", r2.hp.fill.value == 877 and math.abs(r2.hp.heal.value - 974) < 1e-6)
check("low health shows the \226\150\188", r2.down.alpha == 1)
check("phase 2, row 3: out of range fades to 0.45", r3.body.alpha == 0.45 and not r3.dim)
check("phase 2, row 4: leader mark", r4.leader.shown)
check("phase 2, row 5: dead with a rez coming", r5.dim and r5.center.atlas == "RaidFrame-Icon-Rez")

tick(4)
check("phase 3: the fade and the mark go back", r3.body.alpha == 1 and not r4.leader.shown)

local seen = {}
for phase = 0, #list.STATES - 1 do
    for index = 2, 5 do
        seen[list.stateFor(index, phase)] = true
    end
end
local count = 0
for _ in pairs(seen) do count = count + 1 end
check("every state comes round on every row", count == #list.STATES)

me.level = 60
mine.body.scripts.OnEvent(mine.body, "UNIT_LEVEL", "player")
check("a two-digit level shows two digits", shownDigits(mine) == 2)
me.dead = true
mine.body.scripts.OnEvent(mine.body, "UNIT_FLAGS", "player")
check("you dying greys your row", mine.dim)
me.dead = false
me.cast = "Flash Heal"
mine.body.scripts.OnEvent(mine.body, "UNIT_SPELLCAST_START", "player")
check("your own cast shows in your row", mine.casting and mine.castText.fs.text == "Flash Heal" and mine.cast.fill.timer.direction == 0)
me.cast = nil
mine.body.scripts.OnEvent(mine.body, "UNIT_SPELLCAST_STOP", "player")
check("and goes when it ends", not mine.casting and mine.name.fs.shown)

local trail = mine.hp.trail
check("your HP gauge carries XIV's white trail and drops on the frame", trail.look == ns.Trails.LOOKS.party
    and not mine.mp.trail and mine.hp.fill.ease == 0)
local before = me.hp
me.hp = 2000
mine.body.scripts.OnEvent(mine.body, "UNIT_HEALTH", "player")
check("a hit holds the lost part from the last HP", trail.top.value == before and trail.loss.value == 1
    and trail.prev == 2000 and trail.from.value == before)
mine.body.scripts.OnEvent(mine.body, "UNIT_MAXHEALTH", "player")
check("a new max HP drops it", trail.loss.value == 0 and trail.gain.value == 0)
me.hp = before
mine.body.scripts.OnEvent(mine.body, "UNIT_MAXHEALTH", "player")

me.ready = "waiting"
fire("READY_CHECK")
check("a real ready check shows over your icon", mine.center.atlas == "UI-LFG-PendingMark-Raid")
me.ready = nil
fire("READY_CHECK_FINISHED")
check("and clears", not mine.center.shown)
me.leader = true
fire("PARTY_LEADER_CHANGED")
check("leading the party shows the mark", mine.leader.shown)

list.toggleTest()
check("off again: hidden, units cleared, samples gone", not holder.shown and rows[1].attrs.unit == nil and ns.Party.samples == nil
    and not rows[1].statuses.enabled and refreshes == 2 and holder.scripts.OnUpdate == nil)
check("nothing protected was touched in a fight", protectedWrites == 0)

grouped = true
members.party1 = true
XIVForeverDB.partyList = "ffxiv"
list.changed()
check("XIV Forever: your real party, you on top", holder.shown and list.live and rows[1].attrs.unit == "player"
    and rows[2].attrs.unit == "party1" and rows[5].attrs.unit == "party4")
check("rows 2 to 5 come and go with the group, in fights too", rows[2].unitWatch and rows[5].unitWatch
    and not rows[1].unitWatch and rows[1].shown)
check("each row's statuses follow its member", rows[2].statuses.unit == "party1" and rows[2].statuses.enabled)
check("the default party frames are put away", PartyFrame.parent == list.veil and not list.veil.shown)
check("the highlight and D-pad targeting use the list's tiles", ns.Party.own[2].frame == rows[2].tile
    and ns.Party.own[2].unit == "party1" and ns.Party.samples == nil)
check("targeting is told once", refreshes == 3)
XIVForeverDB.partyAlpha = 40
list.changed()
check("transparency applies", math.abs(holder.alpha - 0.6) < 1e-9 and refreshes == 3)

members.party2 = true
rows[3].name.fs.text = nil
fire("GROUP_ROSTER_UPDATE")
check("someone joining is read on the roster update", rows[3].name.fs.text == "Lyse Hext" and rows[3].statuses.refreshed == 1)

members.party3 = true
rows[4].level = nil
rows[4].name.fs.text = nil
rows[4].body.scripts.OnEvent(rows[4].body, "UNIT_SPELLCAST_START", "party3")
check("a cast before the roster update reads the whole new member", rows[4].name.fs.text == "Lyse Hext"
    and rows[4].level ~= nil)

local knownClass = me.class
me.class = nil
rows[4].job.coords = nil
fire("GROUP_ROSTER_UPDATE")
check("a member whose class hasn't arrived yet is read without a job icon", rows[4].name.fs.text == "Lyse Hext"
    and not rows[4].job.shown and rows[4].job.coords == nil)
me.class = knownClass
rows[4].body.scripts.OnEvent(rows[4].body, "UNIT_NAME_UPDATE", "party3")
check("and gets it with the name", rows[4].job.shown and rows[4].job.coords ~= nil)

list.toggleTest()
check("the test takes over from your party", list.testing and not list.live and not rows[2].unitWatch
    and rows[2].sample == list.SAMPLES[1])
list.toggleTest()
check("and hands back when it stops", list.live and rows[2].unitWatch and rows[2].attrs.unit == "party1" and holder.shown)

combat = true
XIVForeverDB.partyList = "game"
list.changed()
check("switching in a fight waits for it to end", list.live and list.refreshPending and protectedWrites == 0)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("Default gives the party frames back", not list.live and not holder.shown and PartyFrame.parent == UIParent
    and rows[2].attrs.unit == nil and not rows[2].unitWatch and ns.Party.own == nil)

grouped = false
XIVForeverDB.partyList = "ffxiv"
list.changed()
list.preview()
check("solo, changing a setting shows the sample party", list.testing and rows[2].sample ~= nil)
now = now + list.PREVIEW
timers[#timers]()
check("for five seconds, then your own list again", not list.testing and list.live and rows[2].attrs.unit == "party1")
check("still nothing protected touched in a fight", protectedWrites == 0)

XIVForeverDB.partySpacing = 50
list.changed()
check("Row spacing moves each member", rows[2].points.TOPLEFT[4] == -50 and rows[5].points.TOPLEFT[4] == -200)
XIVForeverDB.partyGrow = "up"
list.changed()
check("growing up puts you at the bottom and the others above you", rows[1].points.TOPLEFT[4] == -200
    and rows[2].points.TOPLEFT[4] == -150 and rows[5].points.TOPLEFT[4] == 0)
XIVForeverDB.partySpacing, XIVForeverDB.partyGrow = nil, nil
list.changed()
check("and back", rows[2].points.TOPLEFT[4] == -40)

check("hiding while solo is on by default", ns.DEFAULTS.partyHideSolo == true)
XIVForeverDB.partyHideSolo = true
list.changed()
check("hiding while solo hands your row to a group state driver", rows[1].drivers.visibility == list.SELF_SOLO)
XIVForeverDB.partyHideSolo = false
list.changed()
check("and turning it off shows your row for good", rows[1].drivers.visibility == nil and rows[1].shown)

local screen = GetPhysicalScreenSize
for _, high in ipairs({ 800, 1080, 1296, 1440, 1620 }) do
    GetPhysicalScreenSize = function() return high * 16 / 9, high end
    list.layout()
    local p, even = high / 1080, true
    local function whole(units)
        return math.abs(units * p - math.floor(units * p + 0.5)) < 1e-6
    end
    for _, gauge in ipairs({ rows[1].hp, rows[2].mp, rows[3].cast }) do
        local line, at = gauge.line, gauge.frame.points.TOPLEFT
        even = even and whole(line) and line * p > 0.99 and gauge.edges.top.height == line and gauge.edges.right.width == line
            and whole(gauge.frame.width) and whole(gauge.frame.height) and whole(at[3]) and whole(at[4])
            and whole(gauge.foot.height) and gauge.foot.height > 0 and gauge.track.points.TOPLEFT[3] == line
    end
    local hp = rows[1].hp
    check(("the bars' outlines are as thick on all four sides, %.2f pixels to a unit"):format(p), even
        and math.abs(hp.shield.width - (hp.w - 2 * hp.line)) < 1e-6 and whole(hp.high.points.TOPLEFT[4]))
end
GetPhysicalScreenSize = screen
list.layout()

XIVForeverDB.partyColors = "plus"
list.changed()
local core, edge, fill = ns.Appearance.classTints("PRIEST")
check("XIV+ colors each member's HP bar and words by class", same(rows[1].hp.fill.color, fill)
    and same(rows[1].name.fs.color, core) and same(rows[1].name.rings[2].copies[1].color, edge))
check("the bar's foot is a darker shade of the class", same(rows[1].hp.foot.color, { fill[1] * list.FOOT, fill[2] * list.FOOT,
    fill[3] * list.FOOT }) and same(rows[1].hp.edges.top.color, list.GAUGE.outline))
XIVForeverDB.colorSoftness = 50
ns.Appearance.refresh()
local softCore = ns.Appearance.classTints("PRIEST")
check("Color softness repaints the class colors", same(rows[1].name.fs.color, softCore))
XIVForeverDB.colorSoftness = nil
XIVForeverDB.partyColors = nil
list.changed()
check("XIV goes back to the fitted colors", same(rows[1].name.fs.color, list.TEXT.core) and same(rows[1].hp.fill.color, list.GAUGE.fill))

check("your pet joins the list by default", ns.DEFAULTS.partyPets == "mine" and rows[6].attrs.unit == "pet" and list.takesPet()
    and rows[7].attrs.unit == nil)
XIVForeverDB.partyPets = "none"
list.changed()
check("None keeps pets out", not rows[6].shown and rows[6].attrs.unit == nil and not list.takesPet())
XIVForeverDB.partyPets = nil
XIVForeverDB.partyHideSolo = true
XIVForeverDB.partyColors = "plus"
members.pet = true
local placed, told = petPlacements, refreshes
list.changed()
check("Your pet: its row follows your pet and comes and goes with it", rows[6].attrs.unit == "pet" and rows[6].unitWatch
    and rows[6].body.events.UNIT_HEALTH == "pet" and rows[6].statuses.unit == "pet" and rows[6].statuses.enabled
    and rows[7].attrs.unit == nil and not rows[7].unitWatch)
check("the game's pet frame is told to step aside, and D-pad targeting to count the pet", list.takesPet()
    and petPlacements == placed + 1 and refreshes == told + 1 and list.lists("pet") and not list.lists("partypet1"))
check("solo, your own row still hides, so a lone pet shows alone as FFXIV's chocobo does",
    rows[1].drivers.visibility == list.SELF_SOLO)
check("the pet keeps the XIV colors and shows its portrait in the class ring", rows[6].class == nil
    and same(rows[6].name.fs.color, list.TEXT.core) and rows[6].job.art.texture == "portrait:pet" and rows[6].job.art.shown)
check("like a chocobo it has no party number, and by default it shows its MP", not rows[6].box.core.shown
    and rows[2].box.core.shown and ns.DEFAULTS.partyPetPower and rows[6].mp.frame.shown and rows[6].power.fs.shown
    and rows[6].body.events.UNIT_POWER_UPDATE == "pet")
do
    local face, shelf = rows[6].mood, rows[6].shelf
    check("your pet's row alone carries the game's happiness face", face.parent == shelf and rows[1].mood == nil
        and rows[7].mood == nil)
    check("it's read with the rest of the row", face.updates > 0)
    local plain, was = shelf.points.TOPLEFT[3], me.class
    check("without a hunter the statuses start where every row's do", plain == rows[2].shelf.points.TOPLEFT[3])
    me.class = "HUNTER"
    list.changed()
    local slot = face.width - face.points.TOPRIGHT[3]
    check("a hunter's pet shows it in the first status place", face.points.TOPRIGHT[1] == shelf and face.width == list.fit.w
        and math.abs(shelf.points.TOPLEFT[3] - plain - slot) < 1e-9
        and rows[2].shelf.points.TOPLEFT[3] == plain)
    me.class = was
    list.changed()
    check("and the statuses move back without one", shelf.points.TOPLEFT[3] == plain)
end
me.cast = "Firebolt"
rows[6].body.scripts.OnEvent(rows[6].body, "UNIT_SPELLCAST_START", "pet")
check("and its casts, as a chocobo does", ns.DEFAULTS.partyPetCasts and rows[6].casting
    and rows[6].castText.fs.text == "Firebolt" and not rows[6].name.fs.shown and not rows[6].box.core.shown)
XIVForeverDB.partyPetCasts = false
rows[6].body.scripts.OnEvent(rows[6].body, "UNIT_SPELLCAST_START", "pet")
check("Display pets' casts off keeps a pet's name line", not rows[6].casting and rows[6].name.fs.shown)
mine.body.scripts.OnEvent(mine.body, "UNIT_SPELLCAST_START", "player")
check("but members still show theirs", mine.casting)
me.cast = nil
mine.body.scripts.OnEvent(mine.body, "UNIT_SPELLCAST_STOP", "player")
XIVForeverDB.partyPetCasts = nil
XIVForeverDB.partyPetPower = false
list.changed()
check("Display pets' MP off drops a pet's MP bar but not a member's", not rows[6].mp.frame.shown
    and not rows[6].power.fs.shown and mine.mp.frame.shown)
XIVForeverDB.partyPetPower = nil
XIVForeverDB.partyPetIcon = "chocobo"
list.changed()
local chocobo = ns.JobIcons.CHOCOBO_ICON.coords
check("Chocobo pet icons paint the companion's icon instead of the portrait", same(rows[6].job.coords, chocobo)
    and rows[6].job.texture == ns.JobIcons.ATLAS and not rows[6].job.art.shown and rows[6].job.shown
    and chocobo[1] == 0 and chocobo[3] == 6 / 8)
XIVForeverDB.partyPetIcon = nil
list.changed()
check("Portrait brings the face back", rows[6].job.art.texture == "portrait:pet" and rows[6].job.art.shown)
check("pet rows target on a left click by default", rows[6].attrs["*type1"] == "target" and not list.skipsPets())
told = refreshes
XIVForeverDB.partyPetSkip = true
list.changed()
check("Skip pets when selecting: a left click on a pet does nothing, and D-pad targeting is told",
    list.skipsPets() and rows[6].attrs["*type1"] == nil and rows[10].attrs["*type1"] == nil
    and rows[6].attrs["*type2"] == "togglemenu" and rows[2].attrs["*type1"] == "target" and refreshes == told + 1)
XIVForeverDB.partyPetSkip = nil
list.changed()
check("off again, a click targets the pet", not list.skipsPets() and rows[6].attrs["*type1"] == "target"
    and refreshes == told + 2)
check("the highlight and D-pad targeting use its tile", ns.Party.own[6].frame == rows[6].tile and ns.Party.own[6].unit == "pet")
rows[3]:Hide() rows[4]:Hide() rows[5]:Hide()
rows[6]:Show()
check("it sits right under the last member, in fights too", rows[6].points.TOPLEFT[4] == -80
    and rows[6].points.TOPLEFT[1] == "$parent" and rows[2].points.TOPLEFT[4] == -40)
rows[3]:Show()
check("and moves down a row when someone joins", rows[6].points.TOPLEFT[4] == -120 and rows[3].points.TOPLEFT[4] == -80)
placed, told = petPlacements, refreshes
list.changed()
check("a setting change that keeps the pets bound leaves them be", petPlacements == placed and refreshes == told)
rows[6].statuses.refreshed = 0
fire("UNIT_PET", "player")
check("a new pet is read at once", rows[6].statuses.refreshed == 1)
XIVForeverDB.partyPets = "all"
list.changed()
check("All pets: every party member's pet gets a row, yours first", rows[6].attrs.unit == "pet"
    and rows[7].attrs.unit == "partypet1" and rows[10].attrs.unit == "partypet4" and rows[10].unitWatch
    and list.lists("partypet4"))
rows[4]:Show() rows[5]:Show()
rows[7]:Show() rows[8]:Show() rows[9]:Show() rows[10]:Show()
rows[10].body.scripts.OnEvent(rows[10].body, "UNIT_LEVEL", "partypet4")
check("ten rows fit, the last pet in the tenth place without a number", rows[10].points.TOPLEFT[4] == -360
    and not rows[10].box.core.shown and rows[10].body.events.UNIT_HEALTH == "partypet4")
rows[7]:Hide() rows[8]:Hide() rows[9]:Hide() rows[10]:Hide()
members.partypet1 = true
rows[7].statuses.refreshed = 0
fire("UNIT_PET", "party1")
check("a party member's new pet is read too", rows[7].statuses.refreshed == 1)
members.partypet1 = nil
XIVForeverDB.partyPets = "none"
list.changed()
check("None lets them go and gives the pet frame back", not rows[6].shown and rows[6].attrs.unit == nil
    and not rows[6].unitWatch and not rows[10].unitWatch and not list.takesPet() and not list.lists("pet"))
members.pet = nil
rows[4]:Show() rows[5]:Show()
XIVForeverDB.partyHideSolo, XIVForeverDB.partyColors = false, nil
list.changed()
local wasGrouped = grouped
grouped = false
XIVForeverDB.partyPets = nil
list.preview()
check("solo, the sample party gets a sample pet under it", list.testing and rows[6].sample == list.SAMPLE_PET
    and rows[6].shown and rows[6].job.art.texture == list.SAMPLE_PET.icon and not rows[6].box.core.shown
    and rows[6].points.TOPLEFT[4] == -200 and ns.Party.samples[6].frame == rows[6].tile)
XIVForeverDB.partyPets = "none"
list.preview()
check("and drops it as soon as pets go off", not rows[6].shown and #ns.Party.samples == 5)
now = now + list.PREVIEW
timers[#timers]()
check("then your own list again", not list.testing and list.live and not rows[6].shown)
do
    XIVForeverDB.partyPets = nil
    list.changed()
    list.preview()
    XIVForeverDB.partyList = "game"
    list.changed()
    local placed = petPlacements
    now = now + list.PREVIEW
    timers[#timers]()
    check("turning the list off while the sample shows still gives the pet frame back", not list.testing and not list.live
        and not list.takesPet() and petPlacements == placed + 1)
    XIVForeverDB.partyList, XIVForeverDB.partyPets = nil, "none"
    list.changed()
end
grouped = wasGrouped

XIVForeverDB.partyHealth = "percent"
list.changed()
check("HP as a percentage takes the game's own percent", rows[1].health.fs.text == "secret"
    and rows[1].health.fs.secretText.v.curve == "to100" and rows[1].health.fs.secretText.v.predicted == true)
XIVForeverDB.partyHealth = nil
list.changed()

XIVForeverDB.partyPower = "mana"
me.powerType = 1
list.changed()
check("Mana only hides MP for members without mana", not rows[1].mp.frame.shown and not rows[1].power.fs.shown)
me.powerType = 0
rows[1].body.scripts.OnEvent(rows[1].body, "UNIT_DISPLAYPOWER", "player")
check("and brings it back when their power turns to mana", rows[1].mp.frame.shown and rows[1].power.fs.shown)
XIVForeverDB.partyPower = "none"
list.changed()
check("None hides every MP bar", not rows[1].mp.frame.shown and not rows[2].mp.frame.shown)
XIVForeverDB.partyPower = nil
list.changed()

XIVForeverDB.partyCasts = false
me.cast = "Flash Heal"
mine.body.scripts.OnEvent(mine.body, "UNIT_SPELLCAST_START", "player")
check("with casts off, the name line stays", not mine.casting and mine.name.fs.shown)
me.cast = nil
XIVForeverDB.partyCasts = nil

local function iconColumn(row)
    return row.points.TOPLEFT[3], row.tile.points.TOPLEFT[3], row.leader.points.TOPLEFT[3], row.center.points.CENTER[3]
end
local rowX, tileX, leaderX, centerX = iconColumn(rows[2])
XIVForeverDB.partyJob = false
list.changed()
list.layout()
check("Display class icons off hides every row's icon", not mine.job.shown and not rows[2].job.shown)
local shift = -rows[2].points.TOPLEFT[3]
local x2, tile2, leader2, center2 = iconColumn(rows[2])
check("and moves the rows left by the icon's width, on whole pixels", rowX == 0
    and shift == ns.TargetBar.snap(list.grid, -list.ICON.x) and math.abs(shift - 35.6) < 1)
check("the crown and highlight stay at the list's left edge", math.abs(tile2 - (tileX + shift)) < 1e-9
    and math.abs(leader2 - (leaderX + shift)) < 1e-9 and math.abs(rows[2].tile.width - (list.TILE.w - shift)) < 1e-9)
check("and the ready-check mark hangs left of the bars, under the crown", rows[2].center.points.CENTER[3] == list.ORIGIN.x
    + list.BESIDE.x and rows[2].center.width == list.BESIDE.size)
check("and clicks start where the list does", rows[2].hitInsets[1] == shift)
XIVForeverDB.partyJob = nil
list.changed()
list.layout()
local x3, tile3 = iconColumn(rows[2])
check("and on brings them back where they were", mine.job.shown and rows[2].job.shown and x3 == rowX and tile3 == tileX
    and rows[2].hitInsets[1] == 0 and rows[2].center.width == list.CENTER_SIZE)

XIVForeverDB.classIcons = "wow"
list.changed()
check("WoW icons use the game's class art", mine.job.texture == ns.JobIcons.WOW
    and same(mine.job.coords, CLASS_ICON_TCOORDS.PRIEST) and mine.job.coords[4] == CLASS_ICON_TCOORDS.PRIEST[4])
check("and draw no framed art", not mine.job.art.shown)
XIVForeverDB.classIcons = "framed"
list.changed()
check("WoW framed puts the class art inside the XIV ring", mine.job.shown and mine.job.texture == ns.JobIcons.ATLAS
    and mine.job.coords[1] == 3 / 8 and mine.job.coords[3] == 5 / 8 and mine.job.art.shown
    and mine.job.art.texture == ns.JobIcons.WOW and mine.job.art.coords[1] > CLASS_ICON_TCOORDS.PRIEST[1])
XIVForeverDB.partyJob = false
list.changed()
check("and Display class icons off hides the art too", not mine.job.shown and not mine.job.art.shown)
XIVForeverDB.partyJob = nil
XIVForeverDB.classIcons = "custom"
XIVForeverDB.classIconPRIEST = "xiv28"
list.changed()
check("Custom shows the icon chosen for the class", mine.job.texture == ns.JobIcons.ATLAS and mine.job.coords[1] == 3 / 8
    and mine.job.coords[3] == 3 / 8 and not mine.job.art.shown)
check("on every member of that class", rows[2].job.texture == ns.JobIcons.ATLAS and rows[2].job.coords[1] == 3 / 8)
XIVForeverDB.classIconPRIEST = "xiv999"
list.changed()
check("a saved icon that no longer exists falls back to XIV", mine.job.coords[1] == 7 / 8)
XIVForeverDB.classIcons, XIVForeverDB.classIconPRIEST = nil, nil
list.changed()

XIVForeverDB.partyPortrait = "portrait"
list.changed()
check("Portrait draws your square portrait inside the XIV ring", mine.job.shown and mine.job.texture == ns.JobIcons.ATLAS
    and mine.job.coords[1] == 3 / 8 and mine.job.art.shown and mine.job.art.texture == "portrait:player"
    and mine.job.art.unmasked == true and not mine.job.model.shown)
visible = false
mine.body.scripts.OnEvent(mine.body, "UNIT_PORTRAIT_UPDATE", "player")
check("someone out of sight shows their XIV class icon", mine.job.shown and not mine.job.art.shown
    and mine.job.coords[1] == 7 / 8)
visible = true
mine.body.scripts.OnEvent(mine.body, "UNIT_PORTRAIT_UPDATE", "player")
check("and their portrait comes back once they're seen", mine.job.art.shown and mine.job.art.texture == "portrait:player")
XIVForeverDB.partyPortrait = "model"
ns.role = function() return "DAMAGER" end
list.changed()
check("3D portrait shows the model with the ring over it", mine.job.model.shown and mine.job.model.unit == "player"
    and not mine.job.shown and not mine.job.art.shown)
local function backAt(row, column)
    local t = row.job.model.back
    local edge = 7 / 512
    return t.texture == ns.JobIcons.ATLAS and math.abs(t.coords[1] - (column / 8 + edge)) < 1e-9
        and math.abs(t.coords[3] - (5 / 8 + edge)) < 1e-9 and t.color[1] == 1
end
check("behind it, your own talents pick your role's XIV tile", backAt(mine, 6))
check("and a member's class picks theirs", backAt(rows[2], 5))
UnitGroupRolesAssigned = function() return "TANK" end
mine.body.scripts.OnEvent(mine.body, "UNIT_MODEL_CHANGED", "player")
check("a chosen group role wins", backAt(mine, 4))
UnitGroupRolesAssigned = function() return "NONE" end
XIVForeverDB.portraitBack = "class"
list.changed()
check("Class shades the grey tile in the class color", mine.job.model.back.coords[1] > 7 / 8 - 1e-9
    and mine.job.model.back.color[1] == RAID_CLASS_COLORS.PRIEST.r)
XIVForeverDB.portraitBack = "black"
list.changed()
check("Black fills it with black", mine.job.model.back.texture == "color" and same(mine.job.model.back.color, { 0, 0, 0 }))
XIVForeverDB.portraitBack = nil
mine.job.model.unit, mine.job.model.loaded = nil, nil
mine.job.model:Hide()
mine.body.scripts.OnEvent(mine.body, "UNIT_MODEL_CHANGED", "player")
check("a model loads its unit once it shows", mine.job.model.shown and mine.job.model.unit == "player"
    and mine.job.model.loaded == "player")
mine.job.model.loaded = nil
mine.body.scripts.OnEvent(mine.body, "UNIT_MODEL_CHANGED", "player")
check("and a shown model loads it at once", mine.job.model.loaded == "player")
XIVForeverDB.partyJob = false
list.changed()
check("and icons off hide the model too", not mine.job.model.shown and not mine.job.shown)
XIVForeverDB.partyJob, XIVForeverDB.partyPortrait = nil, nil
list.changed()
check("Class icon takes the model away again", mine.job.shown and not mine.job.model.shown and mine.job.texture == ns.JobIcons.ATLAS
    and mine.job.coords[1] == 7 / 8)

XIVForeverDB.partyRange = 80
list.changed()
check("Out-of-range transparency sets the fade", rows[2].body.alphaFrom[3] == 0.2)
XIVForeverDB.partyRange = nil

XIVForeverDB.partyStatuses = "debuffs"
XIVForeverDB.partyDispellable = true
XIVForeverDB.partyStatusMax = 3
XIVForeverDB.partyStatusSize = 150
list.changed()
local groups = rows[2].statuses.groups
check("Debuffs only turns off your buffs", groups.debuffs.enabled and not groups.buffs.enabled)
check("only debuffs you can remove", groups.debuffs.filter == list.DISPELLABLE)
check("Most statuses caps each kind and sets the line", groups.debuffs.max == 3 and groups.buffs.max == 3
    and rows[2].statuses.lineSize == 2 * 3 * (list.fit.w + ns.TargetBar.snap(list.fit, list.STATUS.gap)))
check("Status size scales the shelf and keeps its corner on a whole pixel", rows[2].shelf.scale == 1.5
    and math.abs(rows[2].shelf.points.TOPLEFT[3] * 1.5 - 249) < 1e-9 and rows[2].statuses.parent == rows[2].shelf)

local stage = CreateFrame("Frame", nil, UIParent)
function stage:GetWidth() return 600 end
function stage:GetHeight() return 266 end
XIVForeverDB.partyColors, XIVForeverDB.partyPower = "plus", "mana"
local root, zoom = list.sample(stage)
local panel = list.panel.rows
check("the side panel shows you and four members at true size", root.parent == stage and zoom == 1 and #panel == 6
    and panel[1].name.fs.text == "Lyse" and panel[2].name.fs.text == "Grimtusk" and panel[1].attrs.unit == nil
    and not panel[6].shown)
check("its rows are plain frames with no statuses of their own", not panel[1].secure and panel[1].statuses == nil)
check("Mana only hides the warrior's MP there too", not panel[2].mp.frame.shown and panel[3].mp.frame.shown)
check("XIV+ colors the samples by class", same(panel[3].hp.fill.color, select(3, ns.Appearance.classTints("SHAMAN"))))
check("and leaves MP bars in the original look", same(panel[3].mp.fill.color, list.GAUGE.fill)
    and same(rows[1].mp.fill.color, list.GAUGE.fill))
check("one member casts", panel[3].casting and panel[3].cast.fill.value == list.PANEL.castFill and not panel[3].name.fs.shown)
check("Debuffs only keeps the dispellable debuff and drops the buffs", panel[4].debuffSlot.shown
    and not panel[4].buffSlots[1].shown and not panel[2].buffSlots[1].shown)
check("one member is out of range", panel[5].body.alpha == 0.45 and panel[1].body.alpha == 1)
check("the samples' statuses grow with Status size", panel[4].shelf.scale == 1.5)
check("Target highlight outlines one member in blue and another in yellow", list.panel.hard.shown
    and list.panel.hard.kind == "hard" and list.panel.hard.parent == panel[3].tile
    and list.panel.soft.shown and list.panel.soft.parent == panel[4].tile)
XIVForeverDB.partyTarget = false
list.sample(stage)
check("and neither while it's off", not list.panel.hard.shown and not list.panel.soft.shown)
XIVForeverDB.partyTarget = nil
XIVForeverDB.partySpacing = 120
local _, far = list.sample(stage)
check("a list too tall for the stage is drawn smaller", far < 1)

for _, key in ipairs({ "partyStatuses", "partyDispellable", "partyStatusMax", "partyStatusSize", "partyColors",
    "partyPower", "partySpacing" }) do
    XIVForeverDB[key] = nil
end
list.changed()
check("defaults restore every status group", groups.debuffs.enabled and groups.buffs.enabled
    and groups.debuffs.filter == "HARMFUL" and groups.debuffs.max == 5 and rows[2].shelf.scale == 1)
check("still nothing protected touched in a fight", protectedWrites == 0)

if failed then
    print("SOME FAILED")
    os.exit(1)
end
print("ALL PASSED")
