local dir = arg[1]
local now = 100
local frames = {}
local regions = 0
local failed = false

local secretMeta = { __secret = true }
local function secret(v) return setmetatable({ v = v }, secretMeta) end
issecretvalue = function(v) return type(v) == "table" and getmetatable(v) == secretMeta end

local function newObject(kind, name)
    local o = { kind = kind, name = name, scripts = {}, hooks = {}, shown = true, alpha = 1, scale = 1, points = {},
        level = 1, events = {}, min = 0, max = 1, value = 0 }
    setmetatable(o, { __index = function(_, k)
        if type(k) == "string" and k:match("^%u") then
            return function() end
        end
        return nil
    end })
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:GetScript(k) return self.scripts[k] end
    function o:HookScript(k, fn)
        local list = self.hooks[k] or {}
        list[#list + 1] = fn
        self.hooks[k] = list
    end
    local function run(self, k) for _, fn in ipairs(self.hooks[k] or {}) do fn(self) end end
    function o:Show()
        local was = self.shown
        self.shown = true
        if not was then run(self, "OnShow") end
    end
    function o:Hide() self.shown = false end
    function o:SetShown(v) if v then self:Show() else self:Hide() end end
    function o:IsShown() return self.shown end
    function o:SetAlpha(a) self.alpha = a end
    function o:GetAlpha() return self.alpha end
    function o:SetScale(s) self.scale = s end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel, relPoint, x, y } end
    function o:ClearAllPoints() self.points = {} end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:SetWidth(w) self.width = w end
    function o:SetHeight(h) self.height = h end
    function o:GetWidth() return self.width or 0 end
    function o:GetHeight() return self.height or 0 end
    function o:GetEffectiveScale() return self.scale end
    function o:GetLeft() return self.left or 0 end
    function o:GetTop() return self.top or 0 end
    function o:GetPoint()
        local point, at = next(self.points)
        return point, at[1], at[2], at[3], at[4]
    end
    function o:SetVertexColor(r, g, b) self.vertex = { r, g, b } end
    function o:SetStatusBarColor(r, g, b) self.barColor = { r, g, b } end
    function o:SetFrameLevel(l) self.level = l end
    function o:GetFrameLevel() return self.level end
    function o:CreateTexture() regions = regions + 1 return newObject("Texture") end
    function o:CreateMaskTexture() regions = regions + 1 return newObject("MaskTexture") end
    function o:AddMaskTexture(m) self.mask = m end
    function o:CreateFontString() regions = regions + 1 return newObject("FontString") end
    function o:SetFont(path, size, flags) self.font, self.size, self.flags = path, size, flags return true end
    function o:SetText(t) assert(self.kind ~= "FontString" or self.font, "FontString:SetText(): Font not set") self.text = t end
    function o:GetText() return self.text end
    function o:SetFormattedText(fmt, v)
        if issecretvalue(v) then self.text = "secret" self.secretText = v return end
        self.text = string.format(fmt, v)
    end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:RegisterUnitEvent(event, unit) self.events[event] = unit end
    function o:SetTimerDuration(d, interpolation, direction) self.timer = { d = d, direction = direction } end
    function o:SetMinMaxValues(a, b) self.min, self.max, self.timer = a, b, nil end
    function o:SetValue(v) self.value, self.timer = v, nil end
    function o:GetValue() return self.value end
    return o
end

CreateFrame = function(kind, name)
    local o = newObject(kind, name)
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
local high = 768
GetPhysicalScreenSize = function() return high * 16 / 9, high end
UIParent = newObject("Frame", "UIParent")
function UIParent:GetHeight() return 1080 end
GetTime = function() return now end
InCombatLockdown = function() return false end
securecallfunction = function(fn, ...) return fn(...) end
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
Enum = {
    StatusBarTimerDirection = { ElapsedTime = 0, RemainingTime = 1 },
    StatusBarInterpolation = { Immediate = 0, ExponentialEaseOut = 1 },
}
hooksecurefunc = function(target, name, fn)
    local orig = target[name]
    target[name] = function(...) local r = { orig(...) } fn(...) return unpack(r) end
end
UnitClass = function() return "Mage", "MAGE" end
RAID_CLASS_COLORS = { MAGE = { r = 0.25, g = 0.78, b = 0.92 } }
C_Spell = {
    GetSpellName = function(id) if id == 133 then return "Fireball" end return nil end,
    GetSpellTexture = function(id) if id == 133 then return 135812 end return nil end,
}

local function gameBar(name)
    local f = newObject("StatusBar", name)
    f.HoldFadeOutAnim = { playing = false, Play = function(a) a.playing = true end, Stop = function(a) a.playing = false end }
    function f:ApplyAlpha(a) self:SetAlpha(a) end
    function f:PlayInterruptAnims() self.HoldFadeOutAnim:Play() end
    _G[name] = f
    return f
end
local blizz = gameBar("PlayerCastingBarFrame")
local overlay = gameBar("OverlayPlayerCastingBarFrame")

local cast, channel = nil, nil
local durations = true
local function durationOf(c, secretTimes)
    if not c then return nil end
    return {
        GetStartTime = function() if secretTimes then return secret(c.from) end return c.from end,
        GetEndTime = function() if secretTimes then return secret(c.to) end return c.to end,
        GetRemainingDuration = function() if secretTimes then return secret(c.to - now) end return c.to - now end,
    }
end
UnitCastingInfo = function(unit)
    assert(unit == "player")
    if not cast then return nil end
    local s, e = cast.from * 1000, cast.to * 1000
    if cast.secret then s, e = secret(s), secret(e) end
    return cast.name, cast.name, cast.icon, s, e, false, cast.id, false, cast.spell
end
UnitChannelInfo = function(unit)
    assert(unit == "player")
    if not channel then return nil end
    return channel.name, channel.name, channel.icon, channel.from * 1000, channel.to * 1000, false, false, channel.spell
end
UnitCastingDuration = function() if not durations then return nil end return durationOf(cast, cast and cast.secret) end
UnitChannelDuration = function() if not durations then return nil end return durationOf(channel, false) end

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
load("CastBar.lua")

local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end
local bar = ns.CastBar
local live = bar.live
local holder = _G.XIVForeverCastBar
local function unitEvent(e, ...) holder.scripts.OnEvent(holder, e, "player", ...) end
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function run(seconds)
    for _ = 1, math.floor(seconds / 0.01 + 0.5) do
        now = now + 0.01
        if holder.shown then holder.scripts.OnUpdate(holder, 0.01) end
    end
end
local function near(a, b) return math.abs(a - b) < 0.02 end
local FULL = 148
local function startCast(name, seconds, id, spell)
    cast = { name = name, icon = 136000 + spell, from = now, to = now + seconds, id = id, spell = spell }
    unitEvent("UNIT_SPELLCAST_START", id, spell)
end
local function stopCast(event, ...)
    local c = cast
    cast = nil
    unitEvent(event or "UNIT_SPELLCAST_STOP", c.id, c.spell, ...)
end

XIVForeverDB = {}
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")

check("only the player's cast events are registered", holder.events.UNIT_SPELLCAST_START == "player" and holder.events.UNIT_SPELLCAST_CHANNEL_STOP == "player")
check("nothing shows while you aren't casting", not holder.shown)
check("the game's cast bar is veiled", blizz.alpha == 0 and overlay.alpha == 0)
check("at 100% the bar is FFXIV's size at 1080p, its bottom 290 px up so it's centred at 300", holder.scale == 1
    and holder.points.BOTTOM[2] == "BOTTOM" and holder.points.BOTTOM[3] == 0 and holder.points.BOTTOM[4] == 290)

startCast("Frostbolt", 2.5, "Cast-1", 116)
check("a cast shows the bar", holder.shown and bar.state == "cast" and holder.alpha == 1)
check("with the spell name and icon", live.title.text == "Frostbolt" and live.icon.texture == 136116)
local function clock()
    return string.format("%02d.%02d", math.floor(live.shownTime / 100), live.shownTime % 100)
end
local function digitShown(index, digit)
    return live.cells[index].coords[1] == bar.DIGIT_COORDS[digit][1]
end
check("the icon is clipped to its frame's rounded corners", live.icon.mask and live.icon.mask.texture == bar.MASK)
check("its crop trims the game's 4-texel icon border", live.icon.coords[1] == 4 / 64 and live.icon.coords[4] == 1 - 4 / 64)
check("the label is FFXIV's CASTING with its golden glow", live.label.texture == bar.TEXT_ATLAS and live.label.shown)
check("the time left shows as SS.cc", clock() == "02.50" and digitShown(1, 0) and digitShown(2, 2) and digitShown(3, 5) and digitShown(4, 0))
check("each digit has its own fixed place, so the time never shifts", near(live.cells[4].points.LEFT[3] - live.cells[3].points.LEFT[3], bar.DIGIT.advance))
check("the fill starts empty", live.fill.width < 0.01 and live.fill.shown and not live.meter.shown)
run(1)
check("the time counts down in hundredths", clock() == "01.50")
check("the fill grows left to right", near(live.fill.width, FULL * 0.4))

blizz:ApplyAlpha(1)
check("the game's bar stays invisible when a cast resets its alpha", blizz.alpha == 0)
blizz:Hide()
blizz:SetAlpha(1)
blizz:Show()
check("and when it shows again", blizz.alpha == 0)
blizz:SetAlpha(1)
UIParent.hooks.OnShow[1](UIParent)
check("and when the whole UI comes back", blizz.alpha == 0)
blizz.isInEditMode = true
blizz:ApplyAlpha(1)
check("Edit Mode can still show it", blizz.alpha == 1)
blizz.isInEditMode = nil
blizz:ApplyAlpha(1)
blizz:PlayInterruptAnims()
check("its interrupt hold animation can't flash it back", not blizz.HoldFadeOutAnim.playing)

unitEvent("UNIT_SPELLCAST_FAILED", "Cast-2", 133)
check("a failed second spell leaves the cast alone", bar.state == "cast")

cast.to = cast.to + 0.5
unitEvent("UNIT_SPELLCAST_DELAYED", "Cast-1", 116)
check("pushback adds the time back", clock() == "02.00")

run(1.95)
stopCast()
check("completion fills the bar", bar.state == "done" and near(live.fill.width, FULL))
local frozenText = clock()
run(0.08)
check("and holds it", holder.alpha == 1 and holder.shown and clock() == frozenText)
run(0.06)
check("then fades", holder.alpha < 1 and holder.shown)
run(0.08)
check("and goes", not holder.shown and bar.state == "idle")

startCast("Fireball", 2, "Cast-3", 133)
run(1)
local width = live.fill.width
cast = nil
unitEvent("UNIT_SPELLCAST_INTERRUPTED", "Cast-3", 133, nil)
check("an interrupt freezes the fill and timer", bar.state == "interrupted" and near(live.fill.width, width) and clock() == "01.00")
check("and dims the bar", live.body.alpha == 0.5)
run(0.05)
local x = live.shout.points.LEFT[3]
check("INTERRUPTED slides in from the right and fades in", live.alert.shown and live.alert.alpha > 0 and live.alert.alpha < 1 and x > live.shoutX)
check("in FFXIV's words", live.shout.texture == bar.TEXT_ATLAS and live.shout.coords[2] == bar.INTERRUPTED.w / bar.TEXT_WIDTH)
unitEvent("UNIT_SPELLCAST_STOP", "Cast-3", 133)
run(0.15)
check("it settles in place over the bar", live.alert.alpha == 1 and live.shout.points.LEFT[3] == live.shoutX and live.alert.shown)
check("the stop after it changes nothing", bar.state == "interrupted" and near(live.fill.width, width) and clock() == "01.00")
run(0.36)
check("then blinks off", not live.alert.shown)
run(0.13)
check("and on", live.alert.shown)
run(1.1)
check("three times, then the bar goes", not holder.shown and bar.state == "idle")

startCast("Fireball", 2, "Cast-4", 133)
run(0.5)
width = live.fill.width
stopCast()
unitEvent("UNIT_SPELLCAST_INTERRUPTED", "Cast-4", 133, nil)
check("a stop that comes before its interrupt still shows the interrupt at the right fill", bar.state == "interrupted" and near(live.fill.width, width) and holder.alpha == 1)
run(2)

startCast("Fireball", 2, "Cast-5", 133)
run(0.5)
cast = { name = "Pyroblast", icon = 136011, from = now, to = now + 3, id = "Cast-6", spell = 11366 }
unitEvent("UNIT_SPELLCAST_START", "Cast-6", 11366)
check("a new spell mid-cast takes over", live.title.text == "Pyroblast" and clock() == "03.00" and bar.castID == "Cast-6")
stopCast()
run(0.3)

channel = { name = "Arcane Missiles", icon = 136096, from = now, to = now + 3, spell = 5143 }
unitEvent("UNIT_SPELLCAST_CHANNEL_START", nil, 5143)
check("a channel starts full and keeps the CASTING label", near(live.fill.width, FULL) and live.label.shown and clock() == "03.00")
run(1.5)
check("and drains right to left", near(live.fill.width, FULL * 0.5) and clock() == "01.50")
unitEvent("UNIT_SPELLCAST_FAILED", "Cast-7", 5143)
check("a failed press of the same spell doesn't interrupt a channel", bar.state == "cast")
channel.to = channel.to + 1
unitEvent("UNIT_SPELLCAST_CHANNEL_UPDATE", nil, 5143)
check("a channel update moves the end", clock() == "02.50")
channel = nil
unitEvent("UNIT_SPELLCAST_CHANNEL_STOP", nil, 5143, nil)
check("a channel that ends fades without filling", bar.state == "done" and live.fill.width < FULL * 0.7)
run(0.3)
channel = { name = "Drain Life", icon = 136169, from = now, to = now + 5, spell = 689 }
unitEvent("UNIT_SPELLCAST_CHANNEL_START", nil, 689)
run(1)
channel = nil
unitEvent("UNIT_SPELLCAST_CHANNEL_STOP", nil, 689, "Creature-1")
check("a channel stopped by an interrupt shows INTERRUPTED", bar.state == "interrupted")
run(2)

cast = { name = "Hearthstone", icon = 134414, from = now, to = now + 10, id = "Cast-8", spell = 8690, secret = true }
unitEvent("UNIT_SPELLCAST_START", "Cast-8", 8690)
check("secret times hand the fill to the client's timer", live.meter.shown and not live.fill.shown and live.meter.timer and live.meter.timer.direction == 0)
check("and the secret time left goes straight into the text", live.timerText.text == "secret" and live.timerText.shown and not live.digits.shown)
stopCast()
check("completion fills the client's bar too", live.meter.value == 1 and live.meter.timer == nil)
run(0.3)

durations = false
startCast("Frostbolt", 2, "Cast-9", 116)
run(0.5)
check("without duration objects the cast's own times drive the bar", live.fill.shown and near(live.fill.width, FULL * 0.25) and clock() == "01.50")
durations = true
run(1.5)
run(0.6)
check("a cast whose stop never arrives still finishes", bar.state ~= "cast")
cast = nil
run(0.3)

XIVForeverDB.castBarIcon = false
XIVForeverDB.castBarName = false
XIVForeverDB.castBarTimer = false
bar.changed()
check("the icon, name and timer can be hidden", not live.icon.shown and not live.iconFrame.shown and not live.title.shown and not live.timer.shown)
XIVForeverDB.castBarIcon = nil
XIVForeverDB.castBarName = nil
XIVForeverDB.castBarTimer = nil
bar.changed()
check("and shown again", live.icon.shown and live.title.shown and live.timer.shown)
XIVForeverDB.castBarLabel = false
bar.changed()
check("the CASTING label hides on its own", not live.label.shown and live.timer.shown)
XIVForeverDB.castBarLabel = nil
bar.changed()
check("and comes back", live.label.shown)

local A = ns.Appearance
local F = bar.FILL
check("XIV fills with the original pink", live.fill.coords[3] == F.y / bar.ATLAS_HEIGHT and live.fill.vertex[1] == 1
    and live.fill.vertex[2] == 1 and live.fill.vertex[3] == 1)
XIVForeverDB.castBarColor = "66b3ff"
bar.changed()
local sky = { A.soften(A.color("66b3ff")) }
check("a palette color tints the fill's grey copy, softened", live.fill.coords[3] == bar.TINT_Y / bar.ATLAS_HEIGHT
    and near(live.fill.vertex[1], sky[1]) and near(live.fill.vertex[3], sky[3]))
check("and the client's bar for secret times", near(live.meter.barColor[2], sky[2]))
XIVForeverDB.castBarColor = "class"
bar.changed()
local mage = RAID_CLASS_COLORS.MAGE
check("Class takes your class's color", near(live.fill.vertex[1], (A.soften({ mage.r, mage.g, mage.b }))))
XIVForeverDB.colorSoftness = 0
A.refresh()
check("and follows Color softness", near(live.fill.vertex[1], mage.r * ns.setting("colorBrightness") / 100))
XIVForeverDB.colorSoftness = nil
XIVForeverDB.castBarColor = nil
bar.changed()
check("XIV brings the pink back", live.fill.coords[3] == F.y / bar.ATLAS_HEIGHT and live.fill.vertex[1] == 1)

local cellX, shoutX = live.cells[1].points.LEFT[3], live.shoutX
XIVForeverDB.castBarLength = 150
bar.changed()
check("Bar length stretches the bar's middle", holder.width == 240 and live.track.right.points.TOPRIGHT[3] == -5
    and live.frame.right.points.TOPRIGHT[1] == holder and live.frame.center.points.BOTTOMRIGHT[1] == live.frame.right)
check("the time left keeps to its right end", near(live.cells[1].points.LEFT[3], cellX + 80))
check("and INTERRUPTED stays over its middle", near(live.shoutX, shoutX + 40))
startCast("Frostbolt", 2.5, "Cast-a", 116)
run(1)
check("the fill runs the longer length", near(live.fill.width, (FULL + 80) * 0.4))
stopCast()
run(0.3)
XIVForeverDB.castBarLength = nil
bar.changed()
check("and 100% is the original length", holder.width == 160 and near(live.cells[1].points.LEFT[3], cellX))

XIVForeverDB.castBarAlpha = 40
bar.changed()
startCast("Frostbolt", 2, "Cast-b", 116)
check("Transparency fades the whole bar", near(holder.alpha, 0.6))
stopCast()
run(0.14)
check("and the fade-out starts from it", holder.alpha < 0.6 and holder.alpha > 0)
run(0.3)
XIVForeverDB.castBarAlpha = nil
bar.changed()

XIVForeverDB.castBarInterrupt = false
startCast("Fireball", 2, "Cast-10", 133)
run(0.5)
cast = nil
unitEvent("UNIT_SPELLCAST_INTERRUPTED", "Cast-10", 133, nil)
check("with INTERRUPTED off an interrupt just fades", bar.state == "done" and not live.alert.shown)
run(0.3)
XIVForeverDB.castBarInterrupt = nil

XIVForeverDB.castBarScale = 150
XIVForeverDB.castBarX = -100
XIVForeverDB.castBarY = 450
bar.changed()
check("scale and position follow the settings", holder.scale == 1.5 and near(holder.points.BOTTOM[3], -100 / 1.5) and near(holder.points.BOTTOM[4], 300))
XIVForeverDB.castBarScale = nil
XIVForeverDB.castBarX = nil
XIVForeverDB.castBarY = nil
bar.changed()

startCast("Frostbolt", 2, "Cast-11", 116)
blizz.casting = true
XIVForeverDB.castBar = "game"
bar.changed()
check("Game's own hides ours and brings the game's back mid-cast", not holder.shown and blizz.alpha == 1)
blizz:ApplyAlpha(1)
blizz:Hide()
blizz:Show()
check("and stops veiling it", blizz.alpha == 1)
stopCast()
startCast("Frostbolt", 2, "Cast-12", 116)
check("no FFXIV bar for the next cast", not holder.shown)
bar.preview()
check("and no preview of it", not holder.shown)
stopCast()
blizz.casting = nil
XIVForeverDB.castBar = nil
bar.changed()
check("FFXIV veils the game's bar again", blizz.alpha == 0)

bar.preview()
check("the preview plays a sample Fireball", holder.shown and live.title.text == "Fireball" and live.icon.texture == 135812 and clock() == "02.50")
run(2.55)
check("through completion", bar.state == "done")
run(0.3)
check("and goes", not holder.shown)
bar.preview("interrupt")
run(1.5)
check("the interrupt preview shows INTERRUPTED partway", bar.state == "interrupted" and near(live.fill.width, FULL * 0.56))
run(2)
check("then goes", not holder.shown)
startCast("Frostbolt", 2, "Cast-13", 116)
bar.preview()
check("a preview never replaces a real cast", live.title.text == "Frostbolt")
stopCast()
run(0.3)

local before, framesBefore = regions, #frames
for i = 1, 200 do
    startCast("Spell " .. i, 1, "Cast-x" .. i, 100 + i)
    run(0.02)
    if i % 2 == 0 then stopCast() else cast = nil unitEvent("UNIT_SPELLCAST_INTERRUPTED", "Cast-x" .. i, 100 + i, nil) end
end
run(3)
check("one bar: casts create no frames, textures or text", regions == before and #frames == framesBefore)

local function whole(units, p) return math.abs(units * p - math.floor(units * p + 0.5)) < 1e-6 end
local function evenStrip(strip, on, p)
    local left, right, piece = strip.left, strip.right, strip.piece
    local x, y = left.points.TOPLEFT[3], left.points.TOPLEFT[4]
    local wide = (left.coords[2] - left.coords[1]) * bar.ATLAS_WIDTH * bar.TEXEL
    local tall = (left.coords[4] - left.coords[3]) * bar.ATLAS_HEIGHT * bar.TEXEL
    return left.points.TOPLEFT[1] == on and whole(x, p) and whole(y, p) and right.points.TOPRIGHT[3] == -x
        and right.points.TOPRIGHT[4] == y and left.width == right.width and whole(left.width, p) and whole(left.height, p)
        and near(wide, left.width) and near(tall, left.height) and near(left.coords[1], piece.x / bar.ATLAS_WIDTH)
        and near(right.coords[2], (piece.x + piece.w) / bar.ATLAS_WIDTH)
end
for _, tall in ipairs({ 800, 900, 921.6, 1080, 1152, 1440 }) do
    high = tall
    holder.left, holder.top = 100.3, 200.7
    bar.layout()
    local p, icon = tall / 768, live.icon.points
    local at = holder.points[next(holder.points)]
    local x, y = at[3] - ns.setting("castBarX"), at[4] - ns.setting("castBarY")
    check(("at %.2f pixels to a unit the frame, track and fill keep even margins on whole pixels"):format(p),
        whole(holder.width, p) and evenStrip(live.frame, holder, p) and evenStrip(live.track, holder, p)
        and near(live.fillWidth, holder.width - 2 * live.fill.points.TOPLEFT[3]) and whole(live.fill.height, p)
        and live.fill.points.TOPLEFT[3] == live.meter.points.TOPLEFT[3] and live.fill.height == live.meter.height)
    check("so does the icon in its frame", whole(live.iconFrame.width, p) and whole(live.iconFrame.points.TOPLEFT[3], p)
        and icon.TOPLEFT[3] == -icon.BOTTOMRIGHT[3] and whole(icon.TOPLEFT[4], p) and whole(icon.BOTTOMRIGHT[4], p))
    check("and the bar sits on a whole pixel", whole(100.3 + x, p) and whole(200.7 + y, p)
        and math.abs(x * p) <= 0.5 and math.abs(y * p) <= 0.5)
end
high = 768
holder.left, holder.top = nil, nil
bar.layout()

local stage = CreateFrame("Frame")
stage:SetSize(788, 340)
stage.scale = 1
local root, zoom = bar.sample(stage)
local panel = bar.panel
local casting, broken = panel.casting, panel.broken
check("the side panel draws a casting bar and an interrupted one", root == panel.root and casting.holder.shown
    and broken.holder.shown and broken.alert.shown and broken.body.alpha == bar.DIM)
check("mid-cast, with the sample spell and its time left", casting.title.text == "Fireball"
    and casting.icon.texture == 135812 and near(casting.fill.width, FULL * 0.6) and casting.shownTime == 100)
check("the interrupted one stops where the sample cast does", near(broken.fill.width, FULL * bar.SAMPLE_CUT))
check("at the largest whole zoom that fits", zoom == 2 and root.scale == 2)
check("the live bar stays hidden", not holder.shown)
local made, drawn = #frames, regions
bar.sample(stage)
check("drawing it again makes nothing new", #frames == made and regions == drawn)
XIVForeverDB.castBarInterrupt = false
XIVForeverDB.castBarIcon = false
XIVForeverDB.castBarLength = 150
XIVForeverDB.castBarColor = "66b3ff"
root, zoom = bar.sample(stage)
check("the preview follows the settings", not broken.holder.shown and not casting.icon.shown
    and casting.holder.width == 240 and casting.fill.coords[3] == bar.TINT_Y / bar.ATLAS_HEIGHT)
check("and zooms for one longer bar", zoom == 2 and near(casting.fill.width, (FULL + 80) * 0.6))
XIVForeverDB.castBarLength = nil
root, zoom = bar.sample(stage)
check("one bar at the original length zooms to 3", zoom == 3)
XIVForeverDB.castBar = "game"
check("no preview while the cast bar is Default", bar.sample(stage) == nil)
XIVForeverDB.castBar = nil
XIVForeverDB.castBarInterrupt = nil
XIVForeverDB.castBarIcon = nil
XIVForeverDB.castBarColor = nil
bar.changed()

local overrides, listeners = {}, {}
local daylight = { ["playerCastbar.enabled"] = true }
DaylightUI = { API = {
    GetSetting = function(scope, path)
        if scope ~= "UnitFrames" then return nil end
        if overrides[path] then return overrides[path].value end
        return daylight[path]
    end,
    For = function() return { Override = function(scope, path, value) local h = { scope = scope, path = path, value = value } overrides[path] = h return h end } end,
    Off = function(h) overrides[h.path] = nil end,
    On = function(event, fn) listeners[event] = fn end,
} }
ns.watchDaylight()
bar.changed()
check("DaylightUI's player cast bar is held off through its API", overrides["playerCastbar.enabled"] and overrides["playerCastbar.enabled"].value == false and overrides["playerCastbar.enabled"].scope == "UnitFrames")
startCast("Frostbolt", 2, "Cast-14", 116)
check("and ours shows", holder.shown)
check("the setting says DaylightUI's is off", bar.note():find("off while this one is on") ~= nil)
stopCast()
run(0.3)
listeners.SettingChanged("UnitFrames", "playerCastbar.enabled", true)
overrides["playerCastbar.enabled"] = nil
check("turning DaylightUI's back on in DaylightUI wins", not bar.shows())
check("and the setting says why", bar.note():find("DaylightUI shows its own player cast bar") == 1
    and bar.note():find("Change a setting here") ~= nil)
startCast("Frostbolt", 2, "Cast-16", 116)
blizz:ApplyAlpha(1)
check("and the next cast leaves the game's bar alone", not holder.shown and not bar.veiled and blizz.alpha == 1)
stopCast()
bar.changed()
check("until a setting here changes", overrides["playerCastbar.enabled"] ~= nil and bar.shows())
DaylightUI = nil
ns.daylightHolds = {}
bar.changed()

startCast("Frostbolt", 2, "Cast-17", 116)
holder:Hide()
bar.state = "idle"
fire("PLAYER_ENTERING_WORLD", false, true)
check("a reload mid-cast picks the cast back up", holder.shown and live.title.text == "Frostbolt")
stopCast()
run(0.3)

local anvil, last, repeats, seen = ns.SOUND_BY_KEY.anvil, nil, 0, {}
for _ = 1, 200 do
    local path = ns.soundPath(anvil)
    repeats = repeats + (path == last and 1 or 0)
    last, seen[path] = path, true
end
local kinds = 0
for _ in pairs(seen) do
    kinds = kinds + 1
end
check("the anvil has five strikes and never the same twice in a row", kinds == 5 and repeats == 0)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
