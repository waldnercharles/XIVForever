local _, xiv = ...

local castBar = {}
xiv.CastBar = castBar

castBar.ATLAS = xiv.MEDIA .. "Textures\\CastBar"
castBar.ATLAS_WIDTH = 512
castBar.ATLAS_HEIGHT = 128
castBar.TEXEL = 0.5
castBar.FRAME = { x = 0, y = 0, w = 316, h = 36, cellX = 2, cellY = 4, cap = 24 }
castBar.TRACK = { x = 0, y = 40, w = 300, h = 16, cellX = 10, cellY = 12, cap = 8 }
castBar.FILL = { x = 0, y = 60, w = 296, h = 16, cellX = 12, cellY = 12 }
castBar.TINT_Y = 80
castBar.ICON_FRAME = { x = 320, y = 0, w = 96, h = 96 }
castBar.ICON_BOX = { x = 7, y = 5, size = 82 }
castBar.ICON_AT = { x = -45.3, y = -12.7 }
castBar.ICON_CROP = xiv.ICON_CROP
castBar.MASK = xiv.MEDIA .. "Textures\\IconMask"
castBar.WIDTH = 160
castBar.HEIGHT = 20
castBar.FILL_MIN = 0.001
castBar.FILL_COLOR = { 0.71, 0.2, 0.45 }
castBar.WHITE = "Interface\\Buttons\\WHITE8X8"
castBar.CLASS = "class"

castBar.NAME_FONT = xiv.wordFont("AxisRegular.ttf")
castBar.TIMER_FONT = xiv.MEDIA .. "Fonts\\EurostileExtended.ttf"
castBar.CAP = 0.36
castBar.NAME = { size = 12, x = 6, y = -5.75, width = 168 }
castBar.LABEL = { x = 5, y = 22.4 }
castBar.TIMER = { size = 20, x = 167.4, y = 24.8 }
castBar.ALERT = { x = -40, y = 9 }
castBar.TEXT_COLOR = { 0.965, 0.949, 0.922 }
castBar.EDGE_COLOR = { 0.706, 0.592, 0.251 }
castBar.GLOW = {
    { 0.8, 0, 0.33 }, { -0.8, 0, 0.33 }, { 0, 0.8, 0.33 }, { 0, -0.8, 0.33 },
    { 0.57, 0.57, 0.33 }, { -0.57, 0.57, 0.33 }, { 0.57, -0.57, 0.33 }, { -0.57, -0.57, 0.33 },
}
castBar.FORMAT = "%05.2f"

castBar.TEXT_ATLAS = xiv.MEDIA .. "Textures\\CastText"
castBar.TEXT_WIDTH = 512
castBar.TEXT_HEIGHT = 256
castBar.TEXT_SCALE = 2.4
castBar.DIGIT = { x = 0, y = 0, w = 50, h = 48, pad = 4.84, advance = 16.8 }
castBar.DOT = { x = 0, y = 48, w = 26, h = 40, pad = 3.95, advance = 7.54 }
castBar.CASTING = { x = 32, y = 48, w = 208, h = 40, pad = 4 }
castBar.INTERRUPTED = { x = 0, y = 88, w = 500, h = 60, pad = 4 }
castBar.TIME_MAX = 9999

castBar.HOLD = 0.1
castBar.FADE = 0.1
castBar.GRACE = 0.5
castBar.DIM = 0.5
castBar.ENTER = 0.13
castBar.SLIDE = 40
castBar.SHOW = 0.4
castBar.HIDE = 0.13
castBar.BLINKS = 3

castBar.SAMPLE_SPELL = 133
castBar.SAMPLE_NAME = "Fireball"
castBar.SAMPLE_ICON = "Interface\\Icons\\Spell_Fire_FlameBolt"
castBar.SAMPLE_TIME = 2.5
castBar.SAMPLE_CUT = 0.56
castBar.PANEL = { pad = 16, zoom = 3, left = 46, right = 10, top = 13, h = 49, gap = 20, fill = 0.6 }

castBar.DAYLIGHT = "playerCastbar.enabled"
castBar.GAME_BARS = { "PlayerCastingBarFrame", "OverlayPlayerCastingBarFrame" }
castBar.EVENTS = {
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED",
    "UNIT_SPELLCAST_DELAYED", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_UPDATE",
    "UNIT_SPELLCAST_CHANNEL_STOP",
}

castBar.state = "idle"
castBar.since = 0
castBar.channel = false
castBar.castID = nil
castBar.spellID = nil
castBar.startTime = nil
castBar.endTime = nil
castBar.duration = nil
castBar.secret = false
castBar.frozen = nil
castBar.settled = false
castBar.sampling = nil
castBar.timed = true
castBar.opacity = 1
castBar.veiled = false
castBar.hooked = {}
castBar.uiWatched = false
castBar.panel = nil

local A = xiv.Appearance
local T = castBar.TEXEL
local S = castBar.TEXT_SCALE
local DIGIT = castBar.DIGIT
local DOT = castBar.DOT
local PENS = { 0, DIGIT.advance, 2 * DIGIT.advance + DOT.advance, 3 * DIGIT.advance + DOT.advance }
local NAME_BASE = -castBar.NAME.y - castBar.CAP * castBar.NAME.size
local TIMER_BASE = -castBar.TIMER.y - castBar.CAP * castBar.TIMER.size
local SHOUT_X = castBar.ALERT.x - castBar.INTERRUPTED.pad / S
castBar.SHOUT_X = SHOUT_X

castBar.DIGIT_COORDS = {}
for digit = 0, 9 do
    local x = DIGIT.x + digit * DIGIT.w
    castBar.DIGIT_COORDS[digit] = {
        x / castBar.TEXT_WIDTH, (x + DIGIT.w) / castBar.TEXT_WIDTH,
        DIGIT.y / castBar.TEXT_HEIGHT, (DIGIT.y + DIGIT.h) / castBar.TEXT_HEIGHT,
    }
end

local function crop(texture, x, y, w, h)
    texture:SetTexture(castBar.ATLAS)
    texture:SetTexCoord(x / castBar.ATLAS_WIDTH, (x + w) / castBar.ATLAS_WIDTH,
        y / castBar.ATLAS_HEIGHT, (y + h) / castBar.ATLAS_HEIGHT)
end

local function textCrop(texture, x, y, w, h)
    texture:SetTexture(castBar.TEXT_ATLAS)
    texture:SetTexCoord(x / castBar.TEXT_WIDTH, (x + w) / castBar.TEXT_WIDTH,
        y / castBar.TEXT_HEIGHT, (y + h) / castBar.TEXT_HEIGHT)
end

local function slice(holder, owner, layer, piece)
    local cap, middle = piece.cap, piece.w - 2 * piece.cap
    local top = -piece.cellY * T
    local height = piece.h * T

    local left = owner:CreateTexture(nil, layer)
    crop(left, piece.x, piece.y, cap, piece.h)
    left:SetPoint("TOPLEFT", holder, "TOPLEFT", piece.cellX * T, top)
    left:SetSize(cap * T, height)

    local center = owner:CreateTexture(nil, layer)
    crop(center, piece.x + cap, piece.y, middle, piece.h)
    center:SetPoint("TOPLEFT", holder, "TOPLEFT", (piece.cellX + cap) * T, top)

    local right = owner:CreateTexture(nil, layer)
    crop(right, piece.x + cap + middle, piece.y, cap, piece.h)
    right:SetSize(cap * T, height)

    return { piece = piece, center = center, right = right }
end

local function stretchSlice(holder, part, stretch)
    local piece = part.piece
    local middle = piece.w - 2 * piece.cap
    part.center:SetSize(middle * T + stretch, piece.h * T)
    part.right:SetPoint("TOPLEFT", holder, "TOPLEFT", (piece.cellX + piece.cap + middle) * T + stretch, -piece.cellY * T)
end

local function text(owner, layer, path, size, color, alpha, role)
    local fs = owner:CreateFontString(nil, layer)
    A.face(fs, path, size, role)
    fs:SetTextColor(color[1], color[2], color[3], alpha)
    fs:SetShadowOffset(0, 0)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(false)
    return fs
end

local function word(owner, piece)
    local texture = owner:CreateTexture(nil, "OVERLAY")
    textCrop(texture, piece.x, piece.y, piece.w, piece.h)
    texture:SetSize(piece.w / S, piece.h / S)
    return texture
end

local function placeWord(holder, texture, piece, x, y)
    texture:SetPoint("LEFT", holder, "TOPLEFT", x - piece.pad / S, -y)
end

local function paintGlows(bar)
    local c = castBar.EDGE_COLOR
    for i, o in ipairs(castBar.GLOW) do
        bar.titleGlows[i]:SetTextColor(c[1], c[2], c[3], A.glowAlpha(o[3]))
    end
end

local function stretchBar(bar, stretch)
    local holder = bar.holder
    bar.fillWidth = castBar.FILL.w * T + stretch
    holder:SetWidth(castBar.WIDTH + stretch)
    stretchSlice(holder, bar.track, stretch)
    stretchSlice(holder, bar.frame, stretch)
    bar.meter:SetWidth(bar.fillWidth)

    bar.title:SetWidth(castBar.NAME.width + stretch)
    for _, glow in ipairs(bar.titleGlows) do
        glow:SetWidth(castBar.NAME.width + stretch)
    end

    local timeLeft = castBar.TIMER.x + stretch - 4 * DIGIT.advance - DOT.advance
    for i, cell in ipairs(bar.cells) do
        placeWord(holder, cell, DIGIT, timeLeft + PENS[i], castBar.TIMER.y)
    end
    placeWord(holder, bar.dot, DOT, timeLeft + 2 * DIGIT.advance, castBar.TIMER.y)
    A.place(bar.timerText, "LEFT", holder, "TOPLEFT", timeLeft, TIMER_BASE, castBar.CAP)

    bar.shoutX = SHOUT_X + stretch / 2
    bar.shout:SetPoint("LEFT", holder, "TOPLEFT", bar.shoutX, -castBar.ALERT.y)
end

local function newBar(parent, name)
    local bar = { shownTime = -1, shownDigits = { -1, -1, -1, -1 } }

    local holder = CreateFrame("Frame", name, parent)
    holder:SetSize(castBar.WIDTH, castBar.HEIGHT)
    holder:EnableMouse(false)
    bar.holder = holder

    local body = CreateFrame("Frame", nil, holder)
    body:SetAllPoints(holder)
    bar.body = body

    local meter = CreateFrame("StatusBar", nil, body)
    meter:SetFrameLevel(body:GetFrameLevel() + 1)
    meter:SetPoint("TOPLEFT", holder, "TOPLEFT", castBar.FILL.cellX * T, -castBar.FILL.cellY * T)
    meter:SetSize(castBar.FILL.w * T, castBar.FILL.h * T)
    meter:SetStatusBarTexture(castBar.WHITE)
    meter:SetMinMaxValues(0, 1)
    meter:Hide()
    bar.meter = meter

    local rim = CreateFrame("Frame", nil, body)
    rim:SetAllPoints(holder)
    rim:SetFrameLevel(body:GetFrameLevel() + 2)

    local alert = CreateFrame("Frame", nil, holder)
    alert:SetAllPoints(holder)
    alert:SetFrameLevel(body:GetFrameLevel() + 3)
    alert:Hide()
    bar.alert = alert

    bar.track = slice(holder, body, "BACKGROUND", castBar.TRACK)
    bar.frame = slice(holder, rim, "BORDER", castBar.FRAME)

    local fill = body:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", holder, "TOPLEFT", castBar.FILL.cellX * T, -castBar.FILL.cellY * T)
    fill:SetSize(castBar.FILL_MIN, castBar.FILL.h * T)
    bar.fill = fill

    local C = castBar.ICON_CROP
    local icon = body:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", holder, "TOPLEFT", castBar.ICON_AT.x + castBar.ICON_BOX.x * T,
        -(castBar.ICON_AT.y + castBar.ICON_BOX.y * T))
    icon:SetSize(castBar.ICON_BOX.size * T, castBar.ICON_BOX.size * T)
    icon:SetTexCoord(C, 1 - C, C, 1 - C)
    bar.icon = icon

    local iconFrame = body:CreateTexture(nil, "OVERLAY")
    crop(iconFrame, castBar.ICON_FRAME.x, castBar.ICON_FRAME.y, castBar.ICON_FRAME.w, castBar.ICON_FRAME.h)
    iconFrame:SetPoint("TOPLEFT", holder, "TOPLEFT", castBar.ICON_AT.x, -castBar.ICON_AT.y)
    iconFrame:SetSize(castBar.ICON_FRAME.w * T, castBar.ICON_FRAME.h * T)
    bar.iconFrame = iconFrame

    local mask = body:CreateMaskTexture()
    mask:SetTexture(castBar.MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(iconFrame)
    icon:AddMaskTexture(mask)

    bar.title = text(rim, "OVERLAY", castBar.NAME_FONT, castBar.NAME.size, castBar.TEXT_COLOR, 1, A.TEXT)
    A.place(bar.title, "LEFT", holder, "TOPLEFT", castBar.NAME.x, NAME_BASE, castBar.CAP)
    bar.titleGlows = {}
    for i, o in ipairs(castBar.GLOW) do
        local glow = text(rim, "ARTWORK", castBar.NAME_FONT, castBar.NAME.size, castBar.EDGE_COLOR, o[3], A.TEXT)
        A.place(glow, "LEFT", holder, "TOPLEFT", castBar.NAME.x + o[1], NAME_BASE + o[2], castBar.CAP)
        bar.titleGlows[i] = glow
    end
    paintGlows(bar)

    bar.label = word(rim, castBar.CASTING)
    placeWord(holder, bar.label, castBar.CASTING, castBar.LABEL.x, castBar.LABEL.y)

    local timer = CreateFrame("Frame", nil, rim)
    timer:SetAllPoints(holder)
    bar.timer = timer

    local digits = CreateFrame("Frame", nil, timer)
    digits:SetAllPoints(holder)
    bar.digits = digits

    bar.cells = {}
    for i = 1, #PENS do
        bar.cells[i] = word(digits, DIGIT)
    end
    bar.dot = word(digits, DOT)

    local timerText = text(timer, "OVERLAY", castBar.TIMER_FONT, castBar.TIMER.size, castBar.TEXT_COLOR, 1, A.NUMBER)
    timerText:SetShadowColor(castBar.EDGE_COLOR[1], castBar.EDGE_COLOR[2], castBar.EDGE_COLOR[3], 0.9)
    timerText:SetShadowOffset(0.8, -0.8)
    timerText:Hide()
    bar.timerText = timerText

    bar.shout = word(alert, castBar.INTERRUPTED)

    stretchBar(bar, 0)
    return bar
end

local function stretchFor()
    return castBar.WIDTH * (xiv.setting("castBarLength") / 100 - 1)
end

local function fillColor()
    local chosen = xiv.setting("castBarColor")
    if chosen == A.XIV then
        return nil
    end
    if chosen == castBar.CLASS then
        local _, class = UnitClass("player")
        local _, _, color = A.classTints(class)
        return color
    end
    return { A.soften(A.color(chosen)) }
end

local function paintFill(bar, color)
    local F = castBar.FILL
    if color then
        crop(bar.fill, F.x, castBar.TINT_Y, F.w, F.h)
        bar.fill:SetVertexColor(color[1], color[2], color[3])
        bar.meter:SetStatusBarColor(color[1], color[2], color[3])
        return
    end
    local c = castBar.FILL_COLOR
    crop(bar.fill, F.x, F.y, F.w, F.h)
    bar.fill:SetVertexColor(1, 1, 1)
    bar.meter:SetStatusBarColor(c[1], c[2], c[3])
end

local function parts(bar)
    local showIcon = xiv.setting("castBarIcon")
    bar.icon:SetShown(showIcon)
    bar.iconFrame:SetShown(showIcon)
    local showName = xiv.setting("castBarName")
    bar.title:SetShown(showName)
    for _, glow in ipairs(bar.titleGlows) do
        glow:SetShown(showName)
    end
    bar.label:SetShown(xiv.setting("castBarLabel"))
    bar.timer:SetShown(xiv.setting("castBarTimer"))
end

local function shape(bar)
    stretchBar(bar, stretchFor())
    paintFill(bar, fillColor())
    paintGlows(bar)
    parts(bar)
end

local function setTitle(bar, name)
    bar.title:SetText(name)
    for _, glow in ipairs(bar.titleGlows) do
        glow:SetText(name)
    end
end

local function setDigit(bar, index, digit)
    if bar.shownDigits[index] == digit then
        return
    end
    bar.shownDigits[index] = digit
    local c = castBar.DIGIT_COORDS[digit]
    bar.cells[index]:SetTexCoord(c[1], c[2], c[3], c[4])
end

local function setTime(bar, left)
    local n = math.min(math.floor(left * 100 + 0.5), castBar.TIME_MAX)
    if n == bar.shownTime then
        return
    end
    bar.shownTime = n
    setDigit(bar, 1, math.floor(n / 1000))
    setDigit(bar, 2, math.floor(n / 100) % 10)
    setDigit(bar, 3, math.floor(n / 10) % 10)
    setDigit(bar, 4, n % 10)
end

local function setFill(bar, p)
    bar.fill:SetWidth(math.max(p * bar.fillWidth, castBar.FILL_MIN))
end

local live = newBar(xiv.Layout.shell("castBar"), "XIVForeverCastBar")
live.holder:SetFrameStrata("HIGH")
live.holder:Hide()
castBar.live = live
local holder = live.holder

local function rival()
    if xiv.daylightHeld("UnitFrames", castBar.DAYLIGHT) then
        return false
    end
    return xiv.daylightSetting("UnitFrames", castBar.DAYLIGHT) == true
end

function castBar.shows()
    return xiv.setting("castBar") == "ffxiv" and not rival()
end

function castBar.note()
    if rival() then
        return "DaylightUI shows its own player cast bar, so this one steps aside. Change a setting here to take over again, or turn DaylightUI's off in DaylightUI > Unit Frames > Player cast bar."
    end
    if xiv.daylightHeld("UnitFrames", castBar.DAYLIGHT) then
        return "DaylightUI's player cast bar is off while this one is on. Your DaylightUI settings stay as they are."
    end
    return nil
end

local function veilBar(frame)
    if castBar.veiled and not frame.isInEditMode then
        frame:SetAlpha(0)
    end
end

local function quietInterrupt(frame)
    if castBar.veiled and frame.HoldFadeOutAnim then
        frame.HoldFadeOutAnim:Stop()
    end
end

local function veilAll()
    if not castBar.veiled then
        return
    end
    for _, name in ipairs(castBar.GAME_BARS) do
        local frame = rawget(_G, name)
        if type(frame) == "table" then
            veilBar(frame)
        end
    end
end

local function hookBar(frame)
    castBar.hooked[frame] = true
    frame:HookScript("OnShow", veilBar)
    if type(frame.ApplyAlpha) == "function" then
        hooksecurefunc(frame, "ApplyAlpha", veilBar)
    end
    if type(frame.PlayInterruptAnims) == "function" then
        hooksecurefunc(frame, "PlayInterruptAnims", quietInterrupt)
    end
    if not castBar.uiWatched then
        castBar.uiWatched = true
        UIParent:HookScript("OnShow", veilAll)
    end
end

function castBar.veil(on)
    if on == castBar.veiled then
        return
    end
    castBar.veiled = on
    for _, name in ipairs(castBar.GAME_BARS) do
        local frame = rawget(_G, name)
        if type(frame) == "table" then
            if on and not castBar.hooked[frame] then
                hookBar(frame)
            end
            if on then
                veilBar(frame)
            elseif frame.casting or frame.channeling then
                frame:SetAlpha(1)
            end
        end
    end
end

function castBar.layout()
    xiv.Layout.place(holder, "castBar")

    castBar.opacity = (100 - xiv.setting("castBarAlpha")) / 100
    if castBar.state == "cast" or castBar.state == "interrupted" then
        holder:SetAlpha(castBar.opacity)
    end
end

xiv.Layout.add("castBar", holder)

local function progress(now)
    local total = math.max(castBar.endTime - castBar.startTime, castBar.FILL_MIN)
    local left = math.min(math.max(castBar.endTime - now, 0), total)
    if castBar.channel then
        return left / total, left
    end
    return 1 - left / total, left
end

local function stop()
    castBar.state = "idle"
    castBar.sampling = nil
    castBar.duration = nil
    castBar.frozen = nil
    holder:Hide()
end

local function enter(state, now)
    castBar.state = state
    castBar.since = now
end

local function complete(now)
    castBar.frozen = nil
    if not castBar.secret then
        castBar.frozen = progress(now)
    end
    if not castBar.channel and castBar.secret then
        live.meter:SetMinMaxValues(0, 1)
        live.meter:SetValue(1)
    elseif not castBar.channel then
        setFill(live, 1)
    end
    enter("done", now)
end

local function freeze(now)
    if castBar.secret then
        live.meter:SetValue(live.meter:GetValue())
        return
    end
    local p, left = progress(now)
    setFill(live, p)
    if castBar.timed then
        setTime(live, left)
    end
end

local function interrupt(now)
    if castBar.state == "cast" then
        freeze(now)
    elseif castBar.frozen then
        setFill(live, castBar.frozen)
    end
    holder:SetAlpha(castBar.opacity)
    if not xiv.setting("castBarInterrupt") then
        enter("done", now)
        return
    end

    enter("interrupted", now)
    castBar.settled = false
    live.body:SetAlpha(castBar.DIM)
    live.shout:SetPoint("LEFT", holder, "TOPLEFT", live.shoutX + castBar.SLIDE, -castBar.ALERT.y)
    live.alert:SetAlpha(0)
    live.alert:Show()
end

local function tick(now)
    if castBar.secret then
        if castBar.timed then
            live.timerText:SetFormattedText(castBar.FORMAT, castBar.duration:GetRemainingDuration())
        end
        return
    end
    local p, left = progress(now)
    setFill(live, p)
    if castBar.timed then
        setTime(live, left)
    end
    if castBar.sampling == "interrupt" and p >= castBar.SAMPLE_CUT then
        interrupt(now)
    elseif left <= 0 and (castBar.sampling or now > castBar.endTime + castBar.GRACE) then
        complete(now)
    end
end

local function fadeOut(now)
    local t = now - castBar.since
    if t >= castBar.HOLD + castBar.FADE then
        stop()
        return
    end
    if t > castBar.HOLD then
        holder:SetAlpha(castBar.opacity * (1 - (t - castBar.HOLD) / castBar.FADE))
    end
end

local function blink(now)
    local t = now - castBar.since
    local alert, shout = live.alert, live.shout
    if t < castBar.ENTER then
        local q = t / castBar.ENTER
        shout:SetPoint("LEFT", holder, "TOPLEFT", live.shoutX + castBar.SLIDE * (1 - q), -castBar.ALERT.y)
        alert:SetAlpha(q)
        return
    end
    if not castBar.settled then
        castBar.settled = true
        shout:SetPoint("LEFT", holder, "TOPLEFT", live.shoutX, -castBar.ALERT.y)
        alert:SetAlpha(1)
    end
    local period = castBar.SHOW + castBar.HIDE
    local u = t - castBar.ENTER
    local cycle = math.floor(u / period)
    if cycle >= castBar.BLINKS then
        stop()
        return
    end
    alert:SetShown(u - cycle * period < castBar.SHOW)
end

local function step()
    local now = GetTime()
    local state = castBar.state
    if state == "cast" then
        tick(now)
    elseif state == "done" then
        fadeOut(now)
    elseif state == "interrupted" then
        blink(now)
    end
end

holder:SetScript("OnUpdate", step)

local function show(now)
    enter("cast", now)
    castBar.frozen = nil
    live.fill:SetShown(not castBar.secret)
    live.meter:SetShown(castBar.secret)
    live.digits:SetShown(not castBar.secret)
    live.timerText:SetShown(castBar.secret)
    holder:SetAlpha(castBar.opacity)
    live.body:SetAlpha(1)
    live.alert:Hide()
    holder:Show()
    tick(now)
end

local function readDuration(channel)
    local fn = rawget(_G, channel and "UnitChannelDuration" or "UnitCastingDuration")
    if type(fn) ~= "function" then
        return nil
    end
    local ok, duration = pcall(fn, "player")
    if not ok or type(duration) == "nil" then
        return nil
    end
    return duration
end

local function plain(value)
    return type(value) == "number" and not xiv.isSecret(value)
end

local function span(duration, startMs, endMs)
    if duration then
        local from = xiv.ask(duration.GetStartTime, duration)
        local to = xiv.ask(duration.GetEndTime, duration)
        if plain(from) and plain(to) then
            return from, to
        end
    end
    if plain(startMs) and plain(endMs) then
        return startMs / 1000, endMs / 1000
    end
    return nil, nil
end

local function begin()
    local on = castBar.shows()
    castBar.veil(on)
    if not on then
        stop()
        return
    end

    local name, display, texture, startMs, endMs, _, castID, _, spellID = UnitCastingInfo("player")
    local channel = false
    if type(name) == "nil" then
        name, display, texture, startMs, endMs, _, _, spellID = UnitChannelInfo("player")
        castID = nil
        channel = true
    end
    if type(name) == "nil" then
        if castBar.state == "cast" and not castBar.sampling then
            stop()
        end
        return
    end

    local duration = readDuration(channel)
    local from, to = span(duration, startMs, endMs)
    if not from and not duration then
        stop()
        return
    end

    castBar.sampling = nil
    castBar.channel = channel
    castBar.castID = castID
    castBar.spellID = spellID
    castBar.startTime, castBar.endTime = from, to
    castBar.secret = from == nil
    castBar.duration = castBar.secret and duration or nil
    if castBar.secret then
        local direction = Enum.StatusBarTimerDirection
        live.meter:SetTimerDuration(duration, Enum.StatusBarInterpolation.Immediate,
            channel and direction.RemainingTime or direction.ElapsedTime)
    end

    if type(display) == "nil" then
        display = name
    end
    setTitle(live, display)
    live.icon:SetTexture(texture)
    show(GetTime())
end

local function same(castID, spellID)
    local mine, theirs = castBar.castID, castID
    if castBar.channel then
        mine, theirs = castBar.spellID, spellID
    end
    if xiv.isSecret(mine) or xiv.isSecret(theirs) then
        return true
    end
    return mine == theirs
end

local function onEvent(_, event, _, castID, spellID, interruptedBy)
    if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" then
        begin()
        return
    end
    if castBar.sampling then
        return
    end
    local state = castBar.state
    if event == "UNIT_SPELLCAST_DELAYED" or event == "UNIT_SPELLCAST_CHANNEL_UPDATE" then
        if state == "cast" then
            begin()
        end
    elseif event == "UNIT_SPELLCAST_STOP" then
        if state == "cast" and not castBar.channel and same(castID, spellID) then
            complete(GetTime())
        end
    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        if state == "cast" and castBar.channel and type(interruptedBy) ~= "nil" then
            interrupt(GetTime())
        elseif state == "cast" and castBar.channel then
            complete(GetTime())
        end
    elseif (state == "cast" or state == "done") and not (castBar.channel and event == "UNIT_SPELLCAST_FAILED")
        and same(castID, spellID) then
        interrupt(GetTime())
    end
end

for _, event in ipairs(castBar.EVENTS) do
    pcall(holder.RegisterUnitEvent, holder, event, "player")
end
holder:SetScript("OnEvent", onEvent)

function castBar.refresh()
    xiv.holdDaylight("UnitFrames", castBar.DAYLIGHT, false,
        xiv.setting("castBar") == "ffxiv")
    local on = castBar.shows()
    castBar.veil(on)
    castBar.layout()
    shape(live)
    castBar.timed = xiv.setting("castBarTimer")
    if not on then
        stop()
        return
    end
    if castBar.state == "idle" then
        begin()
    end
end

function castBar.changed()
    xiv.forgetYield("UnitFrames", castBar.DAYLIGHT)
    castBar.refresh()
end

local function sampleSpell()
    local spells = rawget(_G, "C_Spell")
    if type(spells) ~= "table" then
        return castBar.SAMPLE_NAME, castBar.SAMPLE_ICON
    end
    local name = xiv.ask(spells.GetSpellName, castBar.SAMPLE_SPELL)
    local texture = xiv.ask(spells.GetSpellTexture, castBar.SAMPLE_SPELL)
    return name or castBar.SAMPLE_NAME, texture or castBar.SAMPLE_ICON
end

function castBar.preview(kind)
    if not castBar.shows() or castBar.state == "cast" and not castBar.sampling then
        return
    end
    local now = GetTime()
    local name, texture = sampleSpell()
    castBar.sampling = kind == "interrupt" and "interrupt" or "cast"
    castBar.channel = false
    castBar.castID = nil
    castBar.spellID = castBar.SAMPLE_SPELL
    castBar.startTime, castBar.endTime = now, now + castBar.SAMPLE_TIME
    castBar.secret = false
    castBar.duration = nil
    setTitle(live, name)
    live.icon:SetTexture(texture)
    show(now)
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    local panel = { root = root, casting = newBar(root), broken = newBar(root) }
    panel.broken.body:SetAlpha(castBar.DIM)
    panel.broken.alert:Show()
    return panel
end

local function drawPanelBar(panel, bar, y, p)
    shape(bar)
    bar.holder:ClearAllPoints()
    bar.holder:SetPoint("TOPLEFT", panel.root, "TOPLEFT", castBar.PANEL.left, -y)
    setTitle(bar, panel.name)
    bar.icon:SetTexture(panel.texture)
    setFill(bar, p)
    setTime(bar, castBar.SAMPLE_TIME * (1 - p))
end

function castBar.sample(stage)
    if xiv.setting("castBar") ~= "ffxiv" then
        return nil
    end
    local panel = castBar.panel
    if not panel then
        panel = newPanel(stage)
        castBar.panel = panel
    end

    local P = castBar.PANEL
    local interrupts = xiv.setting("castBarInterrupt")
    local width = P.left + castBar.WIDTH + stretchFor() + P.right
    local height = P.h
    if interrupts then
        height = 2 * P.h + P.gap
    end
    local unit = holder:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit),
        (stage:GetHeight() - 2 * P.pad) / (height * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local k = zoom * unit
    local root = panel.root
    root:SetScale(k)
    root:ClearAllPoints()
    root:SetPoint("TOPLEFT", stage, "TOPLEFT", P.pad / k, -P.pad / k)
    xiv.TargetBar.align(root, "LEFT")

    panel.name, panel.texture = sampleSpell()
    drawPanelBar(panel, panel.casting, P.top, P.fill)
    drawPanelBar(panel, panel.broken, P.top + P.h + P.gap, castBar.SAMPLE_CUT)
    panel.broken.holder:SetShown(interrupts)
    return root, zoom
end

local function restyle()
    paintGlows(live)
    paintFill(live, fillColor())
end

A.watch(restyle)

xiv.onLoad(castBar.refresh)

xiv.on("PLAYER_ENTERING_WORLD", function()
    castBar.layout()
    begin()
end)

xiv.on("UI_SCALE_CHANGED", castBar.layout)
xiv.on("DISPLAY_SIZE_CHANGED", castBar.layout)
