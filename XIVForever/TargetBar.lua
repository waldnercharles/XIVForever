local _, xiv = ...

local targetBar = {}
xiv.TargetBar = targetBar

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

targetBar.ATLAS = xiv.MEDIA .. "Textures\\TargetBar"
targetBar.STATUS_EDGE = xiv.MEDIA .. "Textures\\StatusEdge"
targetBar.STATUS_GLOSS = xiv.MEDIA .. "Textures\\StatusGloss"
targetBar.ATLAS_WIDTH = 256
targetBar.ATLAS_HEIGHT = 128
targetBar.STATUS_FRAME = { buff = { x = 0, y = 0, w = 96, h = 128 }, debuff = { x = 96, y = 0, w = 96, h = 128 } }
targetBar.STATUS_MASK = {
    buff = xiv.MEDIA .. "Textures\\StatusBuffMask",
    debuff = xiv.MEDIA .. "Textures\\StatusDebuffMask",
}
targetBar.CLEANSE = xiv.MEDIA .. "Textures\\StatusCleanse"
targetBar.CLEANSE_TYPES = { "Magic", "Curse", "Disease", "Poison" }
targetBar.CHEVRONS = { x = 192, y = 0, w = 64, h = 48 }
targetBar.RING = { x = 192, y = 64, w = 64, h = 32, cap = 16 }
targetBar.CAST_FILL = xiv.MEDIA .. "Textures\\CastFill"
targetBar.WHITE = "Interface\\Buttons\\WHITE8X8"
targetBar.RAID_ICONS = "Interface\\TargetingFrame\\UI-RaidTargetingIcons"
targetBar.TEXEL = 0.5

targetBar.NAME_FONT = xiv.wordFont("AxisRegular.ttf")
targetBar.LEVEL_FONT = xiv.MEDIA .. "Fonts\\MavenPro-Bold.ttf"
targetBar.DIGIT_FONT = xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf"
targetBar.TIMER_FONTS = xiv.TIMER_FONTS
targetBar.NAME_SIZE = 13.7
targetBar.LEVEL_SIZE = 12
targetBar.DIGIT_SIZE = 11.5
targetBar.HEAD_SIZE = 11.5
targetBar.TIMER_SIZE = 10
targetBar.FIT_TIMER_SIZE = 9.5
targetBar.COUNT_SIZE = 11
targetBar.COUNT_LAYER = 3
targetBar.COUNT_SPOTS = { corner = { "TOPRIGHT", 1, 1 }, center = { "CENTER", 0, 0 }, bottom = { "BOTTOMRIGHT", 1, -1 } }
targetBar.COUNT_EDGES = {
    xiv = { shadow = 0.8 },
    shadow = { flags = "none", shadow = 1.6 },
    outline = { flags = "outline", shadow = 0.8 },
    thick = { flags = "thick", shadow = 0.8 },
}
targetBar.CAP = 0.36
targetBar.CAP_TOP = 0.15

targetBar.BAR = { w = 434, h = 7 }
targetBar.TEXT = { x = 2.5, y = 2.2, levelGap = 4, nameGap = 2, percentGap = 6 }
targetBar.MARK = { size = 13, gap = 5 }
targetBar.CAST = { w = 190, h = 7.5, right = 1.25, rise = 16.5, textRight = 2.5, textY = 4.8, ringX = 7, ringY = 6 }
targetBar.TOT = { x = 477, y = 0.6, w = 146, h = 6, chevronX = 440, chevronY = 3, nameX = 1 }
targetBar.SLOT = { w = 23, h = 30.67, gap = 5, x = 2.3, y = 12, line = 7, timer = 25.9, max = 30 }
targetBar.ICON_BOX = { buff = { 1.92, 1.95, 21.08, 24.92 }, debuff = { 1.92, 5.75, 21.08, 28.72 } }
targetBar.ICON_CROP = xiv.ICON_CROP
targetBar.CLEANSE_BOX = { rise = 0.96, h = 5.75 }
targetBar.FOCUS = { w = 191, h = 8, x = 1, headY = 16, nameY = 3, levelGap = 1, nameGap = 3 }
targetBar.SHADE = { { 1, 0.35 }, { 2, 0.18 } }
targetBar.GLOW = {
    { 0.8, 0 }, { -0.8, 0 }, { 0, 0.8 }, { 0, -0.8 },
    { 0.57, 0.57 }, { -0.57, 0.57 }, { 0.57, -0.57 }, { -0.57, -0.57 },
}
targetBar.EDGE_ALPHA = 0.6
targetBar.CAST_ALPHA = 0.33
targetBar.SCREEN_UNITS = 768
targetBar.TOT_TICK = 0.2
targetBar.PULSE = 0.9
targetBar.PULSE_GROW = 1.12
targetBar.RING_ALPHA = 0.6
targetBar.PREVIEW = 5
targetBar.SAMPLE = { name = "Striking Dummy", level = "1", focus = "Little Ladybug", focusLevel = "2" }
targetBar.PANEL = { name = "Striking Dummy", level = "1", hp = 0.74, percent = 74, mark = 8, cast = "Fireball",
    castFill = 0.6, dots = 0.22, tot = "Moonwhisper", totClass = "DRUID", focus = "Moonwhisper", focusLevel = "2",
    focusClass = "DRUID", top = 30, gap = 30, timer = 9, pad = 24, zoom = 3 }
targetBar.PANEL_STATUSES = {
    { kind = "buff", icon = "Interface\\Icons\\Spell_Nature_Thorns", timer = "9m" },
    { kind = "debuff", icon = "Interface\\Icons\\Spell_Nature_StarFall", timer = "12" },
    { kind = "debuff", icon = "Interface\\Icons\\Spell_Nature_FaerieFire", timer = "38", cleanse = true },
    { kind = "debuff", icon = "Interface\\Icons\\Spell_Nature_StrangleVines", timer = "4" },
}
targetBar.PLUS = "plus"
targetBar.HEAD_TEXT = "FOCUS TARGET"
targetBar.ON_ICON = "icon"

targetBar.KINDS = {
    engaged = { core = rgb(249, 184, 196), edge = rgb(176, 48, 60), outline = rgb(246, 134, 150),
        track = rgb(66, 20, 24), fill = rgb(244, 188, 194), shade = rgb(70, 14, 24) },
    passive = { core = rgb(255, 246, 196), edge = rgb(150, 112, 20), outline = rgb(236, 214, 118),
        track = rgb(64, 52, 12), fill = rgb(255, 238, 150), shade = rgb(60, 46, 10) },
    player = { core = rgb(222, 247, 255), edge = rgb(40, 98, 168), outline = rgb(150, 222, 255),
        track = rgb(18, 44, 74), fill = rgb(234, 251, 255), shade = rgb(14, 40, 80) },
    npc = { core = rgb(224, 255, 210), edge = rgb(34, 112, 34), outline = rgb(156, 226, 128),
        track = rgb(20, 52, 18), fill = rgb(214, 255, 196), shade = rgb(16, 50, 16) },
}
targetBar.TIMER_COLOR = rgb(203, 254, 217)
targetBar.TIMER_EDGE = rgb(37, 97, 60)
targetBar.TIMER_LOOK = { size = targetBar.TIMER_SIZE, top = targetBar.SLOT.timer, x = 0, core = targetBar.TIMER_COLOR,
    edge = targetBar.TIMER_EDGE, shadow = 0.8, shadowAlpha = 1 }
targetBar.COUNT_COLOR = rgb(255, 255, 255)
targetBar.EXPIRING = 5
targetBar.PULSE_STEP = 0.25
targetBar.PULSE_DIM = 0.4
targetBar.EXPIRING_COLOR = rgb(255, 160, 60)
targetBar.statusSlots = {}
targetBar.texts = {}
targetBar.curves = {}
targetBar.restylePending = false
targetBar.fitPending = false
targetBar.dots = false
targetBar.CAST_COLORS = {
    top = { rgb(194, 158, 52), rgb(236, 70, 70) },
    bottom = { rgb(145, 106, 33), rgb(186, 40, 46) },
    track = { rgb(46, 32, 12), rgb(40, 12, 12) },
}
targetBar.RING_COLOR = rgb(214, 200, 184)

targetBar.HELPFUL = "HELPFUL"
targetBar.HARMFUL = "HARMFUL"
targetBar.HARMFUL_MINE = "HARMFUL|PLAYER"

targetBar.DAYLIGHT_MODULE = "DaylightUI_UnitFrames"
targetBar.DAYLIGHT_TARGET = { "target", "targettarget", "targetCastbar" }
targetBar.DAYLIGHT_FOCUS = { "focus", "focustarget" }
targetBar.GAME_FRAMES = { "TargetFrame", "FocusFrame" }
targetBar.EVENTS = {
    "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_NAME_UPDATE", "UNIT_LEVEL", "UNIT_FACTION", "UNIT_FLAGS", "UNIT_TARGET",
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED",
    "UNIT_SPELLCAST_DELAYED", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_UPDATE",
    "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_INTERRUPTIBLE", "UNIT_SPELLCAST_NOT_INTERRUPTIBLE",
}
targetBar.CAST_EVENTS = {
    UNIT_SPELLCAST_START = true, UNIT_SPELLCAST_STOP = true, UNIT_SPELLCAST_FAILED = true,
    UNIT_SPELLCAST_INTERRUPTED = true, UNIT_SPELLCAST_DELAYED = true, UNIT_SPELLCAST_CHANNEL_START = true,
    UNIT_SPELLCAST_CHANNEL_UPDATE = true, UNIT_SPELLCAST_CHANNEL_STOP = true,
    UNIT_SPELLCAST_INTERRUPTIBLE = true, UNIT_SPELLCAST_NOT_INTERRUPTIBLE = true,
}

targetBar.standIns = {}
targetBar.veilWanted = false
targetBar.veilPending = false
targetBar.clicksPending = false
targetBar.VEIL_SCALE = 0.01
targetBar.MENU_GAP = 12
targetBar.CLICK_LIFT = 20

local T = targetBar.TEXEL
local CAP = targetBar.CAP
local trails = xiv.Trails
local IMMEDIATE = Enum.StatusBarInterpolation.Immediate
local EASE = Enum.StatusBarInterpolation.ExponentialEaseOut

local function missingCurve()
    local curve = C_CurveUtil.CreateCurve()
    curve:SetType(Enum.LuaCurveType.Step)
    curve:AddPoint(0, 1)
    curve:AddPoint(1, 0)
    return curve
end

targetBar.missing = missingCurve()

local function color(c, a)
    return CreateColor(c[1], c[2], c[3], a or 1)
end

local CAST_TINT = {}
for key, pair in pairs(targetBar.CAST_COLORS) do
    CAST_TINT[key] = { color(pair[1]), color(pair[2]) }
end

local function crop(texture, piece)
    texture:SetTexture(targetBar.ATLAS)
    texture:SetTexCoord(piece.x / targetBar.ATLAS_WIDTH, (piece.x + piece.w) / targetBar.ATLAS_WIDTH,
        piece.y / targetBar.ATLAS_HEIGHT, (piece.y + piece.h) / targetBar.ATLAS_HEIGHT)
end

local function font(fs, path, size, role)
    xiv.Appearance.face(fs, path, size, role)
    fs:SetShadowOffset(0, 0)
    fs:SetWordWrap(false)
end

local function newText(owner, path, size, alpha, role)
    local text = { glows = {}, alpha = alpha }
    for i = 1, #targetBar.GLOW do
        local glow = owner:CreateFontString(nil, "ARTWORK")
        font(glow, path, size, role)
        text.glows[i] = glow
    end
    local fs = owner:CreateFontString(nil, "OVERLAY")
    font(fs, path, size, role)
    text.fs = fs
    targetBar.texts[#targetBar.texts + 1] = text
    for i, offset in ipairs(targetBar.GLOW) do
        text.glows[i]:SetPoint("CENTER", fs, "CENTER", offset[1], offset[2])
    end
    return text
end

local function setText(text, value)
    text.fs:SetText(value)
    for _, glow in ipairs(text.glows) do
        glow:SetText(value)
    end
end

local function setPercent(text, value)
    text.fs:SetFormattedText("%d%%", value)
    for _, glow in ipairs(text.glows) do
        glow:SetFormattedText("%d%%", value)
    end
end

local function paintText(text, core, edge)
    text.core, text.edge = core, edge
    text.fs:SetTextColor(core[1], core[2], core[3])
    local alpha = xiv.Appearance.glowAlpha(text.alpha)
    for _, glow in ipairs(text.glows) do
        glow:SetTextColor(edge[1], edge[2], edge[3], alpha)
    end
end

local function repaintTexts()
    for _, text in ipairs(targetBar.texts) do
        if text.core then
            paintText(text, text.core, text.edge)
        end
    end
end

local function showText(text, on)
    text.fs:SetShown(on)
    for _, glow in ipairs(text.glows) do
        glow:SetShown(on)
    end
end

local function edges(frame, layer)
    local top = frame:CreateTexture(nil, layer)
    top:SetTexture(targetBar.WHITE)
    top:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, 0)
    top:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, 0)
    top:SetHeight(1)
    local bottom = frame:CreateTexture(nil, layer)
    bottom:SetTexture(targetBar.WHITE)
    bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 1, 0)
    bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 0)
    bottom:SetHeight(1)
    local left = frame:CreateTexture(nil, layer)
    left:SetTexture(targetBar.WHITE)
    left:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -1)
    left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 1)
    left:SetWidth(1)
    local right = frame:CreateTexture(nil, layer)
    right:SetTexture(targetBar.WHITE)
    right:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, -1)
    right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 1)
    right:SetWidth(1)
    return { top = top, bottom = bottom, left = left, right = right }
end

local function newGauge(owner, w, h, fillTexture)
    local frame = CreateFrame("Frame", nil, owner)
    frame:SetSize(w, h)

    local shades = {}
    for i, step in ipairs(targetBar.SHADE) do
        local shade = frame:CreateTexture(nil, "BACKGROUND", nil, -i)
        shade:SetTexture(targetBar.WHITE)
        shade:SetPoint("TOPLEFT", frame, "TOPLEFT", -step[1], step[1])
        shade:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", step[1], -step[1])
        shades[i] = shade
    end

    local track = frame:CreateTexture(nil, "BORDER")
    track:SetTexture(targetBar.WHITE)
    track:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
    track:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)

    local fill = CreateFrame("StatusBar", nil, frame)
    fill:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
    fill:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)
    fill:SetStatusBarTexture(fillTexture or targetBar.WHITE)
    fill:SetMinMaxValues(0, 1)
    fill:SetValue(1)

    return { frame = frame, shades = shades, track = track, fill = fill, edges = edges(frame, "ARTWORK") }
end

local function paintGauge(gauge, kind)
    local c = targetBar.KINDS[kind]
    for i, shade in ipairs(gauge.shades) do
        shade:SetVertexColor(c.shade[1], c.shade[2], c.shade[3], targetBar.SHADE[i][2])
    end
    gauge.track:SetVertexColor(c.track[1], c.track[2], c.track[3])
    gauge.fill:SetStatusBarColor(c.fill[1], c.fill[2], c.fill[3])
    for _, edge in pairs(gauge.edges) do
        edge:SetVertexColor(c.outline[1], c.outline[2], c.outline[3])
    end
end

local function ringPieces(frame)
    local R = targetBar.RING
    local height = targetBar.CAST.h + 2 * targetBar.CAST.ringY
    local cap = R.cap * height / R.h
    local pieces = {}
    local left = frame:CreateTexture(nil, "ARTWORK")
    crop(left, { x = R.x, y = R.y, w = R.cap, h = R.h })
    left:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    left:SetWidth(cap)
    pieces[1] = left
    local right = frame:CreateTexture(nil, "ARTWORK")
    crop(right, { x = R.x + R.w - R.cap, y = R.y, w = R.cap, h = R.h })
    right:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    right:SetWidth(cap)
    pieces[2] = right
    local middle = frame:CreateTexture(nil, "ARTWORK")
    crop(middle, { x = R.x + R.cap, y = R.y, w = R.w - 2 * R.cap, h = R.h })
    middle:SetPoint("TOPLEFT", left, "TOPRIGHT", 0, 0)
    middle:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT", 0, 0)
    pieces[3] = middle
    local c = targetBar.RING_COLOR
    for _, piece in ipairs(pieces) do
        piece:SetVertexColor(c[1], c[2], c[3], targetBar.RING_ALPHA)
    end
end

local function newCast(holder)
    local C = targetBar.CAST
    local gauge = newGauge(holder, C.w, C.h, targetBar.CAST_FILL)
    local frame = gauge.frame
    frame:SetPoint("TOPLEFT", holder, "TOPLEFT", targetBar.BAR.w - C.right - C.w, C.rise)
    frame:Hide()
    for i, shade in ipairs(gauge.shades) do
        shade:SetVertexColor(0.12, 0.08, 0.02, targetBar.SHADE[i][2])
    end
    gauge.fill:SetStatusBarColor(1, 1, 1)

    local ring = CreateFrame("Frame", nil, frame)
    ring:SetPoint("TOPLEFT", frame, "TOPLEFT", -C.ringX, C.ringY)
    ring:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", C.ringX, -C.ringY)
    ringPieces(ring)
    local wave = CreateFrame("Frame", nil, ring)
    wave:SetAllPoints(ring)
    ringPieces(wave)
    local pulse = wave:CreateAnimationGroup()
    pulse:SetLooping("REPEAT")
    local grow = pulse:CreateAnimation("Scale")
    grow:SetScaleFrom(1, 1)
    grow:SetScaleTo(targetBar.PULSE_GROW, targetBar.PULSE_GROW)
    grow:SetOrigin("CENTER", 0, 0)
    grow:SetDuration(targetBar.PULSE)
    local fade = pulse:CreateAnimation("Alpha")
    fade:SetFromAlpha(1)
    fade:SetToAlpha(0)
    fade:SetDuration(targetBar.PULSE)

    local words = CreateFrame("Frame", nil, frame)
    words:SetAllPoints(holder)
    words:SetFrameLevel(frame:GetFrameLevel() + 3)
    local text = newText(words, targetBar.NAME_FONT, targetBar.NAME_SIZE, targetBar.CAST_ALPHA)
    text.fs:SetJustifyH("RIGHT")
    xiv.Appearance.place(text.fs, "RIGHT", holder, "TOPLEFT", targetBar.BAR.w - C.textRight, C.textY, CAP)
    paintText(text, xiv.CastBar.TEXT_COLOR, xiv.CastBar.EDGE_COLOR)

    gauge.ring = ring
    gauge.pulse = pulse
    gauge.text = text
    return gauge
end

local function iconCoords(box)
    local w, h = box[3] - box[1], box[4] - box[2]
    local span = (1 - 2 * targetBar.ICON_CROP) / (1 + xiv.setting("statusZoom") / 100)
    local half = span * w / h / 2
    return { 0.5 - half, 0.5 + half, 0.5 - span / 2, 0.5 + span / 2 }
end

local function timerFormat()
    local formatter = C_StringUtil.CreateNumericRuleFormatter()
    formatter:AddBreakpoint({ threshold = 0, format = "%d", step = 1, rounding = 1 })
    formatter:AddBreakpoint({ threshold = 60, format = "%dm", components = { { div = 60, step = 1, rounding = 1 } } })
    formatter:AddBreakpoint({ threshold = 3600, format = "%dh", components = { { div = 3600, step = 1, rounding = 1 } } })
    return { textFormat = { formatString = "{}", components = { { property = 0, formatter = formatter } } } }
end

local function expiringCurve(look)
    local curve = targetBar.curves[look]
    if curve then
        return curve
    end
    curve = C_CurveUtil.CreateColorCurve()
    curve:SetType(Enum.LuaCurveType.Cosine)
    local warm = targetBar.EXPIRING_COLOR
    local steps = math.floor(targetBar.EXPIRING / targetBar.PULSE_STEP + 0.5)
    for i = 0, steps do
        local alpha = i % 2 == 1 and targetBar.PULSE_DIM or 1
        curve:AddPoint(i * targetBar.PULSE_STEP, CreateColor(warm[1], warm[2], warm[3], alpha))
    end
    local core = look.core
    curve:AddPoint(targetBar.EXPIRING + 0.01, CreateColor(core[1], core[2], core[3], 1))
    targetBar.curves[look] = curve
    return curve
end

local function timerOptions(look)
    if not xiv.setting("statusExpiring") then
        return targetBar.timerFormat
    end
    return { textFormat = targetBar.timerFormat.textFormat,
        textColor = { curve = expiringCurve(look), property = Enum.DurationTextBindingProperty.RemainingDuration } }
end

targetBar.timerOptions = timerOptions

local function pixelsPer(frame)
    local _, height = GetPhysicalScreenSize()
    return frame:GetEffectiveScale() * height / targetBar.SCREEN_UNITS
end

local function snap(fit, units)
    return math.floor(units * fit.p + 0.5) / fit.p
end

local function fitAt(fit, p)
    local S, C = targetBar.SLOT, targetBar.CLEANSE_BOX
    fit.p = p
    fit.w, fit.h = snap(fit, S.w), snap(fit, S.h)
    fit.cleanse, fit.rise = snap(fit, C.h), snap(fit, C.rise)
    for kind, box in pairs(targetBar.ICON_BOX) do
        fit.boxes[kind] = { snap(fit, box[1]), snap(fit, box[2]), snap(fit, box[3]), snap(fit, box[4]) }
    end
    return fit
end

local function newFit()
    return fitAt({ boxes = {}, fitted = false }, 1)
end

local function fitTo(fit, frame)
    local p = pixelsPer(frame)
    if fit.fitted and p == fit.p then
        return false
    end
    fitAt(fit, p)
    fit.fitted = true
    return true
end

local function align(frame, side)
    local p = pixelsPer(frame)
    local edge = side == "RIGHT" and frame:GetRight() or frame:GetLeft()
    local top = frame:GetTop()
    local point, relative, relativePoint, x, y = frame:GetPoint(1)
    frame:SetPoint(point, relative, relativePoint, x + (math.floor(edge * p + 0.5) - edge * p) / p,
        y + (math.floor(top * p + 0.5) - top * p) / p)
end

targetBar.snap = snap
targetBar.newFit = newFit
targetBar.fitTo = fitTo
targetBar.align = align
targetBar.fit = newFit()

local function timerFont()
    return targetBar.TIMER_FONTS[xiv.setting("statusDigits")]
end

local function placeStatus(record)
    local fit, slot, look = record.fit, record.slot, record.look
    slot:SetSize(fit.w, fit.h)

    local box = fit.boxes[record.kind]
    local icon = record.icon
    icon:ClearAllPoints()
    icon:SetPoint("TOPLEFT", slot, "TOPLEFT", box[1], -box[2])
    icon:SetPoint("BOTTOMRIGHT", slot, "TOPLEFT", box[3], -box[4])
    local c = iconCoords(box)
    icon:SetTexCoord(c[1], c[2], c[3], c[4])

    if xiv.setting("statusTimerAt") == targetBar.ON_ICON then
        xiv.Appearance.place(record.timer, "CENTER", slot, "TOPLEFT", fit.w / 2 + look.x, -(box[2] + box[4]) / 2, 0)
    else
        xiv.Appearance.place(record.timer, "TOP", slot, "TOPLEFT", fit.w / 2 + look.x, -look.top, targetBar.CAP_TOP)
    end

    local spot = targetBar.COUNT_SPOTS[xiv.setting("statusCountAt")]
    record.count:ClearAllPoints()
    record.count:SetPoint(spot[1], icon, spot[1], spot[2], spot[3])

    if record.cleanse then
        record.cleanse:SetSize(fit.w, fit.cleanse)
        record.cleanse:ClearAllPoints()
        record.cleanse:SetPoint("TOPLEFT", slot, "TOPLEFT", 0, fit.rise)
    end
end

local function styleStatus(record)
    local A = xiv.Appearance
    A.face(record.timer, timerFont(), record.look.size * xiv.setting("statusTimerSize") / 100, A.NUMBER, nil, true)
    local edge = targetBar.COUNT_EDGES[xiv.setting("statusCountEdge")]
    A.face(record.count, targetBar.NAME_FONT, targetBar.COUNT_SIZE * xiv.setting("statusCountSize") / 100, A.NUMBER, nil,
        true, edge.flags)
    record.count:SetShadowOffset(edge.shadow, -edge.shadow)
    record.timer:SetShown(xiv.setting("statusTimer"))
    local gloss = xiv.setting("statusGloss") / 100
    record.gloss:SetAlpha(math.min(gloss, 1))
    record.boost:SetAlpha(math.max(gloss - 1, 0))
end

local function newGloss(slot, piece)
    local gloss = slot:CreateTexture(nil, "OVERLAY", nil, 1)
    gloss:SetTexture(targetBar.STATUS_GLOSS)
    gloss:SetTexCoord(piece.x / targetBar.ATLAS_WIDTH, (piece.x + piece.w) / targetBar.ATLAS_WIDTH,
        piece.y / targetBar.ATLAS_HEIGHT, (piece.y + piece.h) / targetBar.ATLAS_HEIGHT)
    gloss:SetAllPoints(slot)
    return gloss
end

local function dressStatus(slot, kind, look, fit)
    look = look or targetBar.TIMER_LOOK
    fit = fit or targetBar.fit

    local icon = slot:CreateTexture(nil, "ARTWORK")
    local mask = slot:CreateMaskTexture()
    mask:SetTexture(targetBar.STATUS_MASK[kind], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(slot)
    icon:AddMaskTexture(mask)

    local piece = targetBar.STATUS_FRAME[kind]
    local frame = slot:CreateTexture(nil, "OVERLAY")
    crop(frame, piece)
    frame:SetAllPoints(slot)
    local gloss, boost = newGloss(slot, piece), newGloss(slot, piece)

    local timer = slot:CreateFontString(nil, "OVERLAY")
    font(timer, timerFont(), look.size, xiv.Appearance.NUMBER)
    local tc, te = look.core, look.edge
    timer:SetTextColor(tc[1], tc[2], tc[3])
    timer:SetShadowColor(te[1], te[2], te[3], look.shadowAlpha)
    timer:SetShadowOffset(look.shadow, -look.shadow)
    timer:SetJustifyH("CENTER")

    local count = slot:CreateFontString(nil, "OVERLAY")
    count:SetDrawLayer("OVERLAY", targetBar.COUNT_LAYER)
    font(count, targetBar.NAME_FONT, targetBar.COUNT_SIZE, xiv.Appearance.NUMBER)
    local cc = targetBar.COUNT_COLOR
    count:SetTextColor(cc[1], cc[2], cc[3])
    count:SetShadowColor(0, 0, 0, 1)

    local cleanse
    if kind == "debuff" then
        cleanse = slot:CreateTexture(nil, "OVERLAY", nil, 1)
        cleanse:SetTexture(targetBar.CLEANSE)
        cleanse:Hide()
    end

    local record = { slot = slot, kind = kind, look = look, fit = fit, icon = icon, timer = timer, count = count,
        cleanse = cleanse, gloss = gloss, boost = boost }
    placeStatus(record)
    styleStatus(record)
    targetBar.statusSlots[#targetBar.statusSlots + 1] = record
    return icon, timer, count, cleanse, record
end

local function addEdge(slot, kind)
    local piece = targetBar.STATUS_FRAME[kind]
    local edge = slot:CreateTexture(nil, "OVERLAY", nil, 2)
    edge:SetTexture(targetBar.STATUS_EDGE)
    edge:SetTexCoord(piece.x / targetBar.ATLAS_WIDTH, (piece.x + piece.w) / targetBar.ATLAS_WIDTH,
        piece.y / targetBar.ATLAS_HEIGHT, (piece.y + piece.h) / targetBar.ATLAS_HEIGHT)
    edge:SetAllPoints(slot)
    edge:Hide()
    return edge
end

targetBar.dressStatus = dressStatus
targetBar.addEdge = addEdge
targetBar.edges = edges
targetBar.newText = newText
targetBar.setText = setText
targetBar.paintText = paintText
targetBar.showText = showText
targetBar.newGauge = newGauge
targetBar.paintGauge = paintGauge

local function cleanseOptions()
    local assets = {}
    for _, name in ipairs(targetBar.CLEANSE_TYPES) do
        assets[name] = { asset = targetBar.CLEANSE }
    end
    return { style = Enum.CustomAuraButtonDispelTypeTextureStyle.CustomAsset, showWhenHarmful = true,
        customDispelAssetMap = assets }
end

targetBar.cleanseOptions = cleanseOptions()

local function bindTimer(record)
    if xiv.setting("statusTimer") then
        record.slot:SetDurationText(record.timer, timerOptions(record.look))
        return
    end
    record.slot:ClearDurationText()
    record.timer:SetText("")
end

local function initStatus(slot, kind, look, fit)
    look = look or targetBar.TIMER_LOOK
    local icon, _, count, cleanse, record = dressStatus(slot, kind, look, fit)
    record.aura = true
    slot:SetIcon(icon)
    bindTimer(record)
    slot:SetApplicationCount(count)
    if cleanse then
        slot:AddDispelTypeTexture(cleanse, targetBar.cleanseOptions)
    end
end

function targetBar.restyleStatuses()
    if InCombatLockdown() then
        targetBar.restylePending = true
        return
    end
    targetBar.restylePending = false
    for _, record in ipairs(targetBar.statusSlots) do
        placeStatus(record)
        styleStatus(record)
        if record.aura then
            bindTimer(record)
        end
    end
end

local function initBuff(slot)
    initStatus(slot, "buff", targetBar.TIMER_LOOK, targetBar.fit)
end

local function initDebuff(slot)
    initStatus(slot, "debuff", targetBar.TIMER_LOOK, targetBar.fit)
end

targetBar.initStatus = initStatus
targetBar.initBuff = initBuff
targetBar.initDebuff = initDebuff

local function newStatuses(holder)
    local S = targetBar.SLOT
    targetBar.timerFormat = timerFormat()
    local auras = CreateFrame("AuraContainer", "XIVForeverTargetStatuses", holder, "CustomAuraContainerTemplate")
    auras:SetSize(1, 1)
    auras:SetPoint("TOPLEFT", holder, "TOPLEFT", S.x, -S.y)
    auras:SetFlowLayoutAnchorPoint("TOPLEFT")
    auras:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right, AnchorUtil.FlowDirection.Down)
    auras:SetFlowLayoutMaximumLineSize(targetBar.BAR.w)
    auras:SetUnit("target")
    auras:AddAuraGroup("buffs", targetBar.HELPFUL, { maxFrameCount = S.max, initializeFrame = initBuff,
        layout = { elementSpacing = S.gap, lineSpacing = S.line, layoutIndex = 1 } })
    auras:AddAuraGroup("debuffs", targetBar.HARMFUL, { maxFrameCount = S.max, initializeFrame = initDebuff,
        layout = { elementSpacing = S.gap, lineSpacing = S.line, layoutIndex = 2 } })
    auras:SetEnabled(true)
    return auras
end

local function groupLayout(fit, index)
    local S = targetBar.SLOT
    return { elementSpacing = snap(fit, S.gap), lineSpacing = snap(fit, S.line), layoutIndex = index }
end

local function statusTop(view)
    return targetBar.SLOT.y + view.h - targetBar.BAR.h + view.drop
end

local function fitStatuses(view)
    if InCombatLockdown() then
        targetBar.fitPending = true
        return
    end
    targetBar.fitPending = false
    local S, fit, statuses = targetBar.SLOT, targetBar.fit, view.statuses
    local scale = xiv.setting("targetStatusSize") / 100
    statuses:SetScale(scale)
    fitTo(fit, statuses)
    statuses:ClearAllPoints()
    statuses:SetPoint("TOPLEFT", view.holder, "TOPLEFT", snap(fit, S.x / scale), -snap(fit, statusTop(view) / scale))
    statuses:SetFlowLayoutMaximumLineSize(view.w / scale)
    statuses:SetAuraGroupLayout("buffs", groupLayout(fit, 1))
    statuses:SetAuraGroupLayout("debuffs", groupLayout(fit, 2))
    targetBar.restyleStatuses()
end

local function newTot(holder)
    local O = targetBar.TOT
    local frame = CreateFrame("Frame", nil, holder)
    frame:SetAllPoints(holder)
    frame:Hide()

    local chevrons = frame:CreateTexture(nil, "ARTWORK")
    local C = targetBar.CHEVRONS
    crop(chevrons, C)
    chevrons:SetSize(C.w * T, C.h * T)
    chevrons:SetPoint("LEFT", holder, "TOPLEFT", O.chevronX, -O.chevronY)

    local gauge = newGauge(frame, O.w, O.h)
    gauge.frame:SetPoint("TOPLEFT", holder, "TOPLEFT", O.x, -O.y)

    local name = newText(frame, targetBar.NAME_FONT, targetBar.NAME_SIZE, targetBar.EDGE_ALPHA)
    xiv.Appearance.place(name.fs, "LEFT", holder, "TOPLEFT", O.x + O.nameX, targetBar.TEXT.y, CAP)

    return { frame = frame, gauge = gauge, name = name, chevrons = chevrons, kind = nil, class = nil }
end

local function newView(parent, name, unit, layout)
    local w, h = layout.w, layout.h
    local holder = CreateFrame("Frame", name, parent)
    holder:SetSize(w, h)
    holder:EnableMouse(false)

    local view = { unit = unit, holder = holder, layout = layout, on = false, kind = nil, class = nil,
        percentMode = false, sampleUntil = 0, w = w, h = h, drop = 0 }
    view.gauge = newGauge(holder, w, h)
    view.gauge.frame:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
    view.trail = trails.new(view.gauge.frame, view.gauge.fill, view.gauge.fill:GetFrameLevel(), trails.LOOKS.target)
    local clip = CreateFrame("Frame", nil, view.gauge.fill)
    clip:SetAllPoints(view.gauge.fill)
    clip:SetClipsChildren(true)
    view.shade = xiv.Dots.newShade(clip, view.gauge.fill, w - 2)

    local words = CreateFrame("Frame", nil, holder)
    words:SetAllPoints(holder)
    words:SetFrameLevel(view.gauge.frame:GetFrameLevel() + 2)
    view.words = words

    local x, y = layout.x, layout.y
    local A = xiv.Appearance
    view.percent = newText(words, targetBar.NAME_FONT, targetBar.NAME_SIZE, targetBar.EDGE_ALPHA, A.NUMBER)
    A.place(view.percent.fs, "LEFT", holder, "TOPLEFT", x, y, CAP)
    view.level = newText(words, targetBar.LEVEL_FONT, targetBar.LEVEL_SIZE, targetBar.EDGE_ALPHA, A.NUMBER)
    A.place(view.level.fs, "LEFT", holder, "TOPLEFT", x, y, CAP)
    setText(view.level, "Lv")
    view.digits = newText(words, targetBar.DIGIT_FONT, targetBar.DIGIT_SIZE, targetBar.EDGE_ALPHA, A.NUMBER)
    A.place(view.digits.fs, "LEFT", view.level.fs, "RIGHT", layout.levelGap, 0, CAP, targetBar.LEVEL_SIZE)
    view.name = newText(words, targetBar.NAME_FONT, targetBar.NAME_SIZE, targetBar.EDGE_ALPHA)
    return view
end

local function dressTarget(view)
    view.mark = view.words:CreateTexture(nil, "OVERLAY")
    view.mark:SetTexture(targetBar.RAID_ICONS)
    view.mark:SetSize(targetBar.MARK.size, targetBar.MARK.size)
    view.mark:Hide()
    view.cast = newCast(view.holder)
    view.tot = newTot(view.holder)
end

local function dressFocus(view)
    local F = targetBar.FOCUS
    view.head = newText(view.words, targetBar.DIGIT_FONT, targetBar.HEAD_SIZE, targetBar.CAST_ALPHA)
    xiv.Appearance.place(view.head.fs, "LEFT", view.holder, "TOPLEFT", F.x, F.headY, CAP)
    setText(view.head, targetBar.HEAD_TEXT)
    paintText(view.head, xiv.CastBar.TEXT_COLOR, xiv.CastBar.EDGE_COLOR)
end

targetBar.TARGET_LAYOUT = { x = targetBar.TEXT.x, y = targetBar.TEXT.y, levelGap = targetBar.TEXT.levelGap,
    nameGap = targetBar.TEXT.nameGap, percentGap = targetBar.TEXT.percentGap, w = targetBar.BAR.w, h = targetBar.BAR.h,
    length = "targetLength", thickness = "targetThickness",
    prefix = "target" }

local F = targetBar.FOCUS
targetBar.FOCUS_LAYOUT = { x = F.x, y = F.nameY, levelGap = F.levelGap, nameGap = F.nameGap,
    percentGap = targetBar.TEXT.percentGap, w = F.w, h = F.h, length = "focusLength",
    prefix = "focus" }

local target = newView(UIParent, "XIVForeverTargetBar", "target", targetBar.TARGET_LAYOUT)
target.holder:SetFrameStrata("LOW")
target.holder:Hide()
xiv.Layout.add("target", target.holder)
dressTarget(target)
target.statuses = newStatuses(target.holder)
targetBar.target = target

local focus = newView(UIParent, "XIVForeverFocusBar", "focus", targetBar.FOCUS_LAYOUT)
focus.holder:SetFrameStrata("LOW")
focus.holder:Hide()
xiv.Layout.add("focus", focus.holder)
dressFocus(focus)
targetBar.focus = focus

targetBar.views = { target, focus }

local function unitTip(self)
    GameTooltip_SetDefaultAnchor(GameTooltip, self)
    GameTooltip:SetUnit(self:GetAttribute("unit"))
end

targetBar.unitTip = unitTip

local function newClick(name, over, unit, lift)
    local click = CreateFrame("Button", name, UIParent, "SecureUnitButtonTemplate")
    click:SetFrameStrata("LOW")
    click:SetFrameLevel(over:GetFrameLevel() + lift)
    click:RegisterForClicks("AnyUp")
    click:SetAttribute("unit", unit)
    click:SetAttribute("*type1", "target")
    click:SetAttribute("*type2", "togglemenu")
    click:SetScript("OnEnter", unitTip)
    click:SetScript("OnLeave", GameTooltip_Hide)
    click:Hide()
    return click
end

target.click = newClick("XIVForeverTargetBarClick", target.holder, "target", targetBar.CLICK_LIFT)
focus.click = newClick("XIVForeverFocusBarClick", focus.holder, "focus", targetBar.CLICK_LIFT)
target.tot.click = newClick("XIVForeverTargetTargetClick", target.tot.gauge.frame, "targettarget", targetBar.CLICK_LIFT * 2)

local function besideTarget()
    if target.tot.frame:IsShown() then
        return target.tot.gauge.frame
    end
    return target.holder
end

target.click.beside = besideTarget
target.tot.click.beside = besideTarget
focus.click.beside = function() return focus.holder end

function targetBar.placeMenu(click)
    local menu = Menu.GetManager():GetOpenMenu()
    if not menu then
        return
    end
    local beside = click.beside()
    local _, y = beside:GetCenter()
    local high = y * beside:GetEffectiveScale() > UIParent:GetHeight() * UIParent:GetEffectiveScale() / 2
    local edge = high and "TOP" or "BOTTOM"

    menu:ClearAllPoints()
    menu:SetPoint(edge .. "LEFT", beside, edge .. "RIGHT", targetBar.MENU_GAP, 0)
end

local function menuBeside(click, button)
    if button == "RightButton" then
        targetBar.placeMenu(click)
    end
end

target.click:SetScript("PostClick", menuBeside)
focus.click:SetScript("PostClick", menuBeside)
target.tot.click:SetScript("PostClick", menuBeside)

local function cover(click, frame, to)
    local point, _, relativePoint, x, y = frame:GetPoint(1)
    click:SetScale(frame:GetEffectiveScale() / UIParent:GetEffectiveScale())
    click:ClearAllPoints()
    click:SetPoint(point, to, relativePoint, x, y)
    click:SetSize(frame:GetSize())
end

local function watch(click, on)
    if on then
        RegisterUnitWatch(click)
        return
    end
    UnregisterUnitWatch(click)
    click:Hide()
end

function targetBar.watchClicks()
    if InCombatLockdown() then
        targetBar.clicksPending = true
        return
    end
    targetBar.clicksPending = false
    cover(target.click, target.holder, UIParent)
    cover(focus.click, focus.holder, UIParent)
    cover(target.tot.click, target.tot.gauge.frame, target.click)
    watch(target.click, target.on)
    watch(focus.click, focus.on)
    watch(target.tot.click, target.on and xiv.setting("targetTot"))
end

function targetBar.kindOf(unit)
    if UnitCanAttack("player", unit) then
        if UnitAffectingCombat(unit) then
            return "engaged"
        end
        return "passive"
    end
    if UnitPlayerControlled(unit) then
        return "player"
    end
    return "npc"
end

local function classOf(unit)
    if xiv.setting("targetColors") ~= targetBar.PLUS or not UnitIsPlayer(unit) then
        return nil
    end
    local _, class = UnitClass(unit)
    if xiv.isSecret(class) or RAID_CLASS_COLORS[class] == nil then
        return nil
    end
    return class
end

local function plusClass(class)
    if xiv.setting("targetColors") ~= targetBar.PLUS then
        return nil
    end
    return class
end

local function tints(kind, class)
    local c = targetBar.KINDS[kind]
    if not class then
        return c.core, c.edge, c.fill
    end
    return xiv.Appearance.classTints(class)
end

local function paintView(view, kind, class)
    if view.kind == kind and view.class == class then
        return
    end
    view.kind, view.class = kind, class
    paintGauge(view.gauge, kind)
    local core, edge, fill = tints(kind, class)
    view.gauge.fill:SetStatusBarColor(fill[1], fill[2], fill[3])
    paintText(view.percent, core, edge)
    paintText(view.level, core, edge)
    paintText(view.digits, core, edge)
    paintText(view.name, core, edge)
end

local function paintTot(tot, kind, class)
    if tot.kind == kind and tot.class == class then
        return
    end
    tot.kind, tot.class = kind, class
    paintGauge(tot.gauge, kind)
    local core, edge, fill = tints(kind, class)
    tot.gauge.fill:SetStatusBarColor(fill[1], fill[2], fill[3])
    paintText(tot.name, core, edge)
end

local function arrange(view)
    local layout = view.layout
    local scaled = xiv.Appearance.scaled
    local rise = CAP * (scaled(targetBar.NAME_SIZE) - scaled(targetBar.DIGIT_SIZE))
    local lead, gap = view.digits.fs, layout.nameGap
    if view.percentMode then
        lead, rise, gap = view.percent.fs, 0, layout.percentGap
    end
    local anchor = lead
    if view.mark and view.mark:IsShown() then
        view.mark:ClearAllPoints()
        view.mark:SetPoint("LEFT", lead, "RIGHT", gap, rise)
        anchor, rise, gap = view.mark, 0, targetBar.MARK.gap
    end
    view.name.fs:ClearAllPoints()
    view.name.fs:SetPoint("LEFT", anchor, "RIGHT", gap, rise)
end

local function setLevel(view, level)
    if xiv.isSecret(level) then
        setText(view.digits, level)
    elseif level <= 0 then
        setText(view.digits, "??")
    else
        setText(view.digits, tostring(level))
    end
end

local function showLead(view, percentMode)
    view.percentMode = percentMode
    showText(view.percent, percentMode)
    showText(view.level, not percentMode)
    showText(view.digits, not percentMode)
end

local function health(gauge, unit, ease)
    local max, value = UnitHealthMax(unit), UnitHealth(unit)
    gauge.fill:SetMinMaxValues(0, max)
    gauge.fill:SetValue(value, ease)
    return max, value
end

local function follow(view, event, max, value)
    if event == "UNIT_HEALTH" then
        trails.move(view.trail, max, value)
        return
    end
    trails.reset(view.trail, value)
end

local function shade(view)
    local key = nil
    if targetBar.dots then
        key = xiv.Dots.keyOf(view.unit)
    end
    xiv.Dots.paint(view.shade, view.unit, key)
end

local function percent(view)
    setPercent(view.percent, UnitHealthPercent(view.unit, true, CurveConstants.ScaleTo100))
end

local function lead(view)
    local unit = view.unit
    local percentMode = xiv.setting("targetPercent") and UnitCanAttack("player", unit)
        and UnitAffectingCombat("player") and true or false
    showLead(view, percentMode)
    if percentMode then
        percent(view)
    else
        setLevel(view, UnitLevel(unit))
    end
    arrange(view)
end

local function mark(view)
    local index = GetRaidTargetIndex(view.unit)
    if not xiv.setting("targetMark") or type(index) == "nil" or xiv.isSecret(index) then
        view.mark:Hide()
    else
        SetRaidTargetIconTexture(view.mark, index)
        view.mark:Show()
    end
end

local function castInfo(unit)
    local name, _, _, _, _, _, _, locked = UnitCastingInfo(unit)
    if type(name) ~= "nil" then
        return name, locked, false
    end
    name, _, _, _, _, _, locked = UnitChannelInfo(unit)
    return name, locked, true
end

local function tintCast(cast, locked, hostile)
    local e = cast.edges
    if hostile then
        local top, bottom, track = CAST_TINT.top, CAST_TINT.bottom, CAST_TINT.track
        e.top:SetVertexColorFromBoolean(locked, top[1], top[2])
        e.left:SetVertexColorFromBoolean(locked, top[1], top[2])
        e.right:SetVertexColorFromBoolean(locked, top[1], top[2])
        e.bottom:SetVertexColorFromBoolean(locked, bottom[1], bottom[2])
        cast.track:SetVertexColorFromBoolean(locked, track[1], track[2])
        cast.ring:SetAlphaFromBoolean(locked, 0, 1)
        return
    end
    local colors = targetBar.CAST_COLORS
    local top, bottom, track = colors.top[1], colors.bottom[1], colors.track[1]
    e.top:SetVertexColor(top[1], top[2], top[3])
    e.left:SetVertexColor(top[1], top[2], top[3])
    e.right:SetVertexColor(top[1], top[2], top[3])
    e.bottom:SetVertexColor(bottom[1], bottom[2], bottom[3])
    cast.track:SetVertexColor(track[1], track[2], track[3])
    cast.ring:SetAlpha(0)
end

local function stopCast(cast)
    cast.frame:Hide()
    cast.pulse:Stop()
end

local function readCast(view)
    local cast = view.cast
    local unit = view.unit
    local name, locked, channel = castInfo(unit)
    if not xiv.setting("targetCast") or type(name) == "nil" then
        stopCast(cast)
        return
    end
    local duration = channel and UnitChannelDuration(unit) or UnitCastingDuration(unit)
    local direction = Enum.StatusBarTimerDirection
    cast.fill:SetTimerDuration(duration, Enum.StatusBarInterpolation.Immediate,
        channel and direction.RemainingTime or direction.ElapsedTime)
    setText(cast.text, name)
    tintCast(cast, locked, UnitCanAttack("player", unit))
    cast.frame:Show()
    if not cast.pulse:IsPlaying() then
        cast.pulse:Play()
    end
end

local function totHealth(tot)
    paintTot(tot, targetBar.kindOf("targettarget"), classOf("targettarget"))
    health(tot.gauge, "targettarget", EASE)
end

local function readTot(view)
    local tot = view.tot
    if not xiv.setting("targetTot") or not UnitExists("targettarget") then
        tot.frame:Hide()
        return
    end
    setText(tot.name, UnitName("targettarget"))
    totHealth(tot)
    tot.frame:Show()
end

local function sample(view)
    view.kind = nil
    paintView(view, "passive")
    showLead(view, false)
    local focusView = view == focus
    setText(view.digits, focusView and targetBar.SAMPLE.focusLevel or targetBar.SAMPLE.level)
    setText(view.name, focusView and targetBar.SAMPLE.focus or targetBar.SAMPLE.name)
    view.gauge.fill:SetMinMaxValues(0, 1)
    view.gauge.fill:SetValue(1)
    if view.mark then
        view.mark:Hide()
    end
    if view.cast then
        stopCast(view.cast)
        view.tot.frame:Hide()
    end
    arrange(view)
    view.holder:Show()
end

local function read(view)
    local unit = view.unit
    if not view.on then
        view.holder:Hide()
        return
    end
    if not UnitExists(unit) then
        if view.sampleUntil > GetTime() then
            sample(view)
        else
            view.holder:Hide()
        end
        return
    end
    paintView(view, targetBar.kindOf(unit), classOf(unit))
    setText(view.name, UnitName(unit))
    local _, value = health(view.gauge, unit, IMMEDIATE)
    trails.reset(view.trail, value)
    shade(view)
    if view.mark then
        mark(view)
    end
    lead(view)
    if view.cast then
        readCast(view)
        readTot(view)
    end
    view.holder:Show()
end

local ticker = CreateFrame("Frame", nil, target.holder)
local tickWait = 0
ticker:SetScript("OnUpdate", function(_, elapsed)
    tickWait = tickWait + elapsed
    if tickWait < targetBar.TOT_TICK then
        return
    end
    tickWait = 0
    if target.tot.frame:IsShown() and UnitExists("targettarget") then
        totHealth(target.tot)
    end
end)

local function daylightFrames()
    return xiv.daylight() ~= nil and C_AddOns.IsAddOnLoaded(targetBar.DAYLIGHT_MODULE)
end

function targetBar.shows()
    return xiv.setting("targetBar") == "ffxiv"
end

function targetBar.focusShows()
    return xiv.setting("focusBar") and xiv.setting("targetBar") == "ffxiv"
end

local function standIn(what, want)
    local api = xiv.daylight()
    if not api or type(api.For) ~= "function" then
        return
    end
    local held = targetBar.standIns[what]
    if want and not held then
        local handle = xiv.ask(api.For(xiv.NAME).StandIn, what)
        if handle then
            targetBar.standIns[what] = handle
        end
    elseif held and not want then
        targetBar.standIns[what] = nil
        pcall(api.Off, held)
    end
end

local function holdDaylight(targetOn, focusOn)
    for _, what in ipairs(targetBar.DAYLIGHT_TARGET) do
        standIn(what, targetOn)
    end
    for _, what in ipairs(targetBar.DAYLIGHT_FOCUS) do
        standIn(what, focusOn)
    end
end

local veil = CreateFrame("Frame", nil, UIParent)
veil:SetAlpha(0)
veil:SetScale(targetBar.VEIL_SCALE)
veil:EnableMouse(false)
targetBar.veil = veil

local function placeGameMenu(frame)
    if frame ~= TargetFrame or frame:GetParent() ~= veil or not target.holder:IsVisible() then
        return
    end
    targetBar.placeMenu(target.click)
end

hooksecurefunc("TargetFrame_OpenMenu", placeGameMenu)

function targetBar.veilGame(on)
    targetBar.veilWanted = on
    if InCombatLockdown() then
        targetBar.veilPending = true
        return
    end
    targetBar.veilPending = false
    for _, name in ipairs(targetBar.GAME_FRAMES) do
        local frame = rawget(_G, name)
        if type(frame) == "table" then
            if on and frame:GetParent() ~= veil then
                frame:SetParent(veil)
                frame:EnableMouse(false)
            elseif not on and frame:GetParent() == veil then
                frame:SetParent(UIParent)
                frame:EnableMouse(true)
            end
        end
    end
end

local function size(view)
    local L = view.layout
    local h = L.thickness and xiv.setting(L.thickness) or L.h
    return L.w * xiv.setting(L.length) / 100, h
end

local function shape(view)
    local w, h = size(view)
    view.w, view.h = w, h
    view.holder:SetSize(w, h)
    view.gauge.frame:SetSize(w, h)
    view.shade:SetWidth(w - 2)
    if view.head then
        showText(view.head, xiv.setting("focusHead"))
    end
    if not view.cast then
        return
    end

    local C, O, holder = targetBar.CAST, targetBar.TOT, view.holder
    local A = xiv.Appearance
    view.cast.frame:ClearAllPoints()
    view.cast.frame:SetPoint("TOPLEFT", holder, "TOPLEFT", w - C.right - C.w, C.rise)
    A.place(view.cast.text.fs, "RIGHT", holder, "TOPLEFT", w - C.textRight, C.textY, CAP)

    local tot, shift = view.tot, w - targetBar.BAR.w
    tot.chevrons:ClearAllPoints()
    tot.chevrons:SetPoint("LEFT", holder, "TOPLEFT", O.chevronX + shift, -O.chevronY * h / targetBar.BAR.h)
    tot.gauge.frame:ClearAllPoints()
    tot.gauge.frame:SetPoint("TOPLEFT", holder, "TOPLEFT", O.x + shift, -O.y)
    A.place(tot.name.fs, "LEFT", holder, "TOPLEFT", O.x + shift + O.nameX, targetBar.TEXT.y, CAP)
end

local function place(view)
    shape(view)
    local prefix = view.layout.prefix
    xiv.Layout.place(view.holder, prefix)
    align(view.holder, "LEFT")
    view.holder:SetAlpha(1 - xiv.setting(prefix .. "Alpha") / 100)
    if view.statuses then
        fitStatuses(view)
    end
end

function targetBar.layout()
    for _, view in ipairs(targetBar.views) do
        place(view)
    end
    targetBar.watchClicks()
end

function targetBar.refresh()
    local targetOn = targetBar.shows()
    local focusOn = targetBar.focusShows()
    holdDaylight(targetOn, focusOn)
    target.on = targetOn
    focus.on = focusOn
    targetBar.dots = xiv.setting("targetDots")
    xiv.Dots.want("target", targetBar.dots and (targetOn or focusOn))
    targetBar.veilGame((targetOn or focusOn) and not daylightFrames())
    local shown = xiv.setting("targetStatuses")
    target.statuses:SetEnabled(targetOn and shown ~= "none")
    target.statuses:SetAuraGroupEnabled("buffs", shown == "all")
    target.statuses:SetAuraGroupEnabled("debuffs", shown ~= "none")
    target.statuses:SetAuraGroupFilterString("debuffs",
        xiv.setting("targetMine") and targetBar.HARMFUL_MINE or targetBar.HARMFUL)
    targetBar.layout()
    target.tot.kind = nil
    for _, view in ipairs(targetBar.views) do
        view.kind = nil
        read(view)
    end
end

function targetBar.changed()
    targetBar.refresh()
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    local panel = { root = root, fit = newFit(), slots = {}, records = {} }

    panel.target = newView(root, nil, nil, targetBar.TARGET_LAYOUT)
    dressTarget(panel.target)
    panel.statuses = CreateFrame("Frame", nil, panel.target.holder)
    panel.statuses:SetSize(1, 1)
    for i, sample in ipairs(targetBar.PANEL_STATUSES) do
        local slot = CreateFrame("Frame", nil, panel.statuses)
        local icon, timer, _, cleanse, record = dressStatus(slot, sample.kind, targetBar.TIMER_LOOK, panel.fit)
        icon:SetTexture(sample.icon)
        timer:SetText(sample.timer)
        if sample.cleanse then
            cleanse:Show()
        end
        panel.slots[i] = { slot = slot, kind = sample.kind }
        panel.records[i] = record
    end

    panel.focus = newView(root, nil, nil, targetBar.FOCUS_LAYOUT)
    dressFocus(panel.focus)
    return panel
end

local function drawPanelTarget(panel)
    local P, view = targetBar.PANEL, panel.target
    local percentMode = xiv.setting("targetPercent")
    view.kind = nil
    paintView(view, percentMode and "engaged" or "passive")
    showLead(view, percentMode)
    setPercent(view.percent, P.percent)
    setText(view.digits, P.level)
    setText(view.name, P.name)
    view.gauge.fill:SetMinMaxValues(0, 1)
    view.gauge.fill:SetValue(P.hp)
    view.shade:SetMinMaxValues(0, 1)
    view.shade:SetValue(xiv.setting("targetDots") and P.dots or 0)
    view.mark:SetShown(xiv.setting("targetMark"))
    SetRaidTargetIconTexture(view.mark, P.mark)
    arrange(view)

    local cast = view.cast
    if xiv.setting("targetCast") then
        cast.fill:SetMinMaxValues(0, 1)
        cast.fill:SetValue(P.castFill)
        setText(cast.text, P.cast)
        tintCast(cast, false, true)
        cast.frame:Show()
    else
        stopCast(cast)
    end

    local tot = view.tot
    tot.kind = nil
    paintTot(tot, "player", plusClass(P.totClass))
    setText(tot.name, P.tot)
    tot.gauge.fill:SetMinMaxValues(0, 1)
    tot.gauge.fill:SetValue(1)
    tot.frame:SetShown(xiv.setting("targetTot"))
end

local function drawPanelStatuses(panel)
    local S, fit = targetBar.SLOT, panel.fit
    local shown = xiv.setting("targetStatuses")
    local scale = xiv.setting("targetStatusSize") / 100
    panel.statuses:SetScale(scale)
    if fitTo(fit, panel.statuses) then
        for _, record in ipairs(panel.records) do
            placeStatus(record)
        end
    end
    panel.statuses:ClearAllPoints()
    panel.statuses:SetPoint("TOPLEFT", panel.target.holder, "TOPLEFT", snap(fit, S.x / scale),
        -snap(fit, statusTop(panel.target) / scale))

    local step, column = fit.w + snap(fit, S.gap), 0
    for _, sample in ipairs(panel.slots) do
        local on = shown == "all" or (shown == "debuffs" and sample.kind == "debuff")
        sample.slot:SetShown(on)
        if on then
            sample.slot:ClearAllPoints()
            sample.slot:SetPoint("TOPLEFT", panel.statuses, "TOPLEFT", column * step, 0)
            column = column + 1
        end
    end
end

local function drawPanelFocus(panel)
    local P, view = targetBar.PANEL, panel.focus
    view.kind = nil
    paintView(view, "player", plusClass(P.focusClass))
    showLead(view, false)
    setText(view.digits, P.focusLevel)
    setText(view.name, P.focus)
    view.gauge.fill:SetMinMaxValues(0, 1)
    view.gauge.fill:SetValue(1)
    arrange(view)
end

function targetBar.sample(stage)
    local panel = targetBar.panel
    if not panel then
        panel = newPanel(stage)
        targetBar.panel = panel
    end

    local P, F, O = targetBar.PANEL, targetBar.FOCUS, targetBar.TOT
    local t, f = panel.target, panel.focus
    shape(t)
    shape(f)
    drawPanelTarget(panel)
    drawPanelFocus(panel)

    local unit = target.holder:GetEffectiveScale() / stage:GetEffectiveScale()
    local wide = t.w
    if xiv.setting("targetTot") then
        wide = t.w - targetBar.BAR.w + O.x + O.w
    end
    local below = t.h
    if xiv.setting("targetStatuses") ~= "none" then
        below = statusTop(t) + (targetBar.SLOT.h + P.timer) * xiv.setting("targetStatusSize") / 100
    end
    local focusTop = P.top + below + P.gap + F.headY
    local width = math.max(wide, f.w)
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit),
        (stage:GetHeight() - 2 * P.pad) / ((focusTop + F.h + P.timer) * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local scale = zoom * unit
    panel.root:SetScale(scale)
    panel.root:ClearAllPoints()
    panel.root:SetPoint("TOPLEFT", stage, "TOPLEFT", P.pad / scale, -P.pad / scale)
    align(panel.root, "LEFT")

    t.holder:ClearAllPoints()
    t.holder:SetPoint("TOPLEFT", panel.root, "TOPLEFT", 0, -P.top)
    align(t.holder, "LEFT")
    f.holder:ClearAllPoints()
    f.holder:SetPoint("TOPLEFT", panel.root, "TOPLEFT", 0, -focusTop)
    align(f.holder, "LEFT")
    f.holder:SetShown(xiv.setting("focusBar"))
    drawPanelStatuses(panel)
    return panel.root, zoom
end

function targetBar.preview(which)
    local view = which == "focus" and focus or target
    view.sampleUntil = GetTime() + targetBar.PREVIEW
    read(view)
    C_Timer.After(targetBar.PREVIEW, function()
        read(view)
    end)
end

local VIEW_BY_UNIT = { target = target, focus = focus }

local function onUnitEvent(event, unit)
    local view = VIEW_BY_UNIT[unit]
    if not view or not view.on or not UnitExists(unit) then
        return
    end
    if targetBar.CAST_EVENTS[event] then
        if view.cast then
            readCast(view)
        end
    elseif event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
        follow(view, event, health(view.gauge, unit, IMMEDIATE))
        shade(view)
        if view.percentMode then
            percent(view)
        end
    elseif event == "UNIT_NAME_UPDATE" then
        setText(view.name, UnitName(unit))
    elseif event == "UNIT_LEVEL" then
        lead(view)
    elseif event == "UNIT_FACTION" or event == "UNIT_FLAGS" then
        paintView(view, targetBar.kindOf(unit), classOf(unit))
        lead(view)
    elseif event == "UNIT_TARGET" and view.tot then
        readTot(view)
    end
end

local events = CreateFrame("Frame")
for _, event in ipairs(targetBar.EVENTS) do
    pcall(events.RegisterUnitEvent, events, event, "target", "focus")
end
events:SetScript("OnEvent", function(_, event, unit)
    onUnitEvent(event, unit)
end)

xiv.on("PLAYER_TARGET_CHANGED", function()
    target.kind = nil
    target.tot.kind = nil
    read(target)
    if target.on and UnitExists("target") then
        target.statuses:UpdateAllAuras()
    end
end)

xiv.on("PLAYER_FOCUS_CHANGED", function()
    focus.kind = nil
    read(focus)
end)

xiv.on("RAID_TARGET_UPDATE", function()
    if target.on and UnitExists("target") then
        mark(target)
        arrange(target)
    end
end)

local function combatChanged()
    for _, view in ipairs(targetBar.views) do
        if view.on and UnitExists(view.unit) then
            lead(view)
        end
    end
end

xiv.on("PLAYER_REGEN_DISABLED", combatChanged)

xiv.on("PLAYER_REGEN_ENABLED", function()
    combatChanged()
    if targetBar.veilPending then
        targetBar.veilGame(targetBar.veilWanted)
    end
    if targetBar.clicksPending then
        targetBar.watchClicks()
    end
    if targetBar.fitPending then
        fitStatuses(target)
    end
    if targetBar.restylePending then
        targetBar.restyleStatuses()
    end
end)

xiv.on("EDIT_MODE_LAYOUTS_UPDATED", function()
    if targetBar.veilWanted then
        targetBar.veilGame(true)
    end
end)

xiv.Dots.watch(function(key)
    for _, view in ipairs(targetBar.views) do
        if view.on and UnitExists(view.unit) and (key == nil or key == xiv.Dots.keyOf(view.unit)) then
            shade(view)
        end
    end
end)

xiv.onLoad(targetBar.refresh)
xiv.Appearance.watch(function()
    repaintTexts()
    targetBar.refresh()
end)

xiv.on("PLAYER_ENTERING_WORLD", targetBar.refresh)
xiv.on("UI_SCALE_CHANGED", targetBar.layout)
xiv.on("DISPLAY_SIZE_CHANGED", targetBar.layout)
