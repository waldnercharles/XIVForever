local _, xiv = ...

local tr = xiv.text

local paramBar = {}
xiv.ParameterBar = paramBar

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

paramBar.ATLAS = xiv.MEDIA .. "Textures\\Parameter"
paramBar.ATLAS_WIDTH = 512
paramBar.ATLAS_HEIGHT = 128
paramBar.TEXEL = 0.5
paramBar.FRAME = { x = 0, y = 0, w = 316, h = 36, cellX = 2, cellY = 4, cap = 24 }
paramBar.TRACK = { x = 0, y = 40, w = 300, h = 16, cellX = 10, cellY = 12, cap = 8 }
paramBar.FILL = { x = 0, w = 296, h = 16, cellX = 12, cellY = 12 }
paramBar.FILL_Y = { hp = 56, mp = 72, tp = 88 }
paramBar.GREY_Y = 104
paramBar.BEVEL = { x = 324, y = 56, w = 24, h = 16 }
paramBar.WHITE = "Interface\\Buttons\\WHITE8X8"
paramBar.WIDTH = 160
paramBar.HEIGHT = 20
paramBar.OVER = 1.5
paramBar.CAP = 0.36

paramBar.LABEL_FONT = xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf"
paramBar.FILTER_FONT = xiv.wordFont("MiedingerMedium.ttf")
paramBar.VALUE_FONT = xiv.MEDIA .. "Fonts\\EurostileExtended.ttf"
paramBar.LABEL = { size = 11.8, x = 5, y = 21.5 }
paramBar.VALUE = { size = 21.2, x = 88.75, y = 19.3 }
paramBar.FILTER = { size = 11.8, x = 24.9, y = -0.9, iconX = 4.1, iconY = 12.7, icon = 20 }
paramBar.FILTER_TEXT = { core = rgb(255, 255, 255), halo = rgb(243, 134, 30), edge = rgb(243, 134, 30) }
paramBar.WEAPONS = { drawn = { x = 392, y = 0, w = 40, h = 40 }, sheathed = { x = 440, y = 0, w = 40, h = 40 } }
paramBar.TEXT = { core = rgb(246, 242, 235), halo = rgb(192, 169, 124), edge = rgb(192, 169, 124) }
paramBar.RINGS = { { key = "halo", r = 1.4, a = 0.2 }, { key = "edge", r = 0.4, a = 0.41 } }
paramBar.SHIELD = rgb(255, 196, 20)
paramBar.SHIELD_TEXT = { core = rgb(255, 226, 140), halo = rgb(196, 140, 30), edge = rgb(176, 120, 20) }
paramBar.SHIELD_CLIP = { side = 12, top = 8, bottom = 48 }
paramBar.HEAL = { 120 / 255, 230 / 255, 150 / 255, 0.59 }
paramBar.HP_SWATCH = { 0.45, 0.66, 0.18 }
paramBar.COST = { 0, 0, 0, 0.45 }
paramBar.REGEN = 5
paramBar.MANA_QUIET = 1.5
paramBar.LIGHT = { 1, 248 / 255, 189 / 255, 0.6 }
paramBar.TRAIL = 28

paramBar.KINDS = { "hp", "mp", "tp" }
paramBar.LABELS = { hp = tr("HP"), mp = tr("MP"), tp = tr("TP") }
paramBar.HP_MP = { "hp", "mp" }
paramBar.HP_TP = { "hp", "tp" }
paramBar.HP_MP_TP = { "hp", "mp", "tp" }
paramBar.MANA = 0
paramBar.MANA_TOKEN = "MANA"
paramBar.MANA_CLASSES = { DRUID = true, HUNTER = true, MAGE = true, PALADIN = true, PRIEST = true, SHAMAN = true,
    WARLOCK = true }
paramBar.SHIFTERS = { DRUID = true }
paramBar.ENERGY = 3
paramBar.ENERGY_TOKEN = "ENERGY"
paramBar.TP_KEEP = "keep"
paramBar.TP_FADE = "fade"
paramBar.GLIDE_TIME = 0.3
paramBar.PERCENT = "percent"
paramBar.CLASS = "class"
paramBar.GAME = "game"
paramBar.NEVER = "never"
paramBar.FULL = "full"
paramBar.FADE_TIME = 0.3
paramBar.IDLE = "idle"
paramBar.WAKES = { UNIT_HEALTH = true, UNIT_MAXHEALTH = true }
paramBar.COSTLY = { "mp", "tp" }
paramBar.SAMPLE = { health = 4870, healthMax = 6000, shield = 720, heal = 600, mana = 3410, manaMax = 4580, tp = 60,
    tpMax = 100, token = "ENERGY", cost = 640, light = 0.55, filter = "All" }
paramBar.PANEL = { pad = 16, zoom = 2, top = 16, h = 36 }

paramBar.HEALTH_EVENTS = { "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_HEAL_PREDICTION" }
paramBar.POWER_EVENTS = { "UNIT_POWER_FREQUENT", "UNIT_MAXPOWER" }
paramBar.KIND_EVENTS = { "UNIT_DISPLAYPOWER" }
paramBar.CAST_EVENTS = { "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED",
    "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_SUCCEEDED" }
paramBar.GAME_FRAME = "PlayerFrame"
paramBar.PET_FRAME = "PetFrame"
paramBar.TOTEM_FRAME = "TotemFrame"
paramBar.TRAY = "PlayerBottomManagedFrameContainer"
paramBar.STAND_IN = "player"

paramBar.kinds = paramBar.HP_MP
paramBar.token = nil
paramBar.powerType = nil
paramBar.formPower = paramBar.ENERGY
paramBar.formToken = paramBar.ENERGY_TOKEN
paramBar.filter = { name = nil, drawn = false, key = nil }
paramBar.percent = false
paramBar.shields = false
paramBar.goldHP = false
paramBar.heals = false
paramBar.previewCost = false
paramBar.regenSweep = false
paramBar.castGUID = nil
paramBar.sweepGen = 0
paramBar.regenTime = C_DurationUtil.CreateDuration()
paramBar.parked = false
paramBar.parkWanted = false
paramBar.parkPending = false
paramBar.panel = nil
paramBar.fade = paramBar.NEVER
paramBar.fighting = false
paramBar.alpha = 1
paramBar.alphaFrom = 1
paramBar.alphaTo = nil
paramBar.alphaTime = 0
paramBar.manaAt = GetTime()

local A = xiv.Appearance
local G = xiv.GlowText
local trails = xiv.Trails
local T = paramBar.TEXEL
local F = paramBar.FILL
local LABEL_BASE = -(paramBar.LABEL.y + paramBar.CAP * paramBar.LABEL.size)
local VALUE_BASE = -(paramBar.VALUE.y + paramBar.CAP * paramBar.VALUE.size)
local TRACK_END = (paramBar.TRACK.cellX + paramBar.TRACK.w) * T

local function crop(texture, x, y, w, h)
    texture:SetTexture(paramBar.ATLAS)
    texture:SetTexCoord(x / paramBar.ATLAS_WIDTH, (x + w) / paramBar.ATLAS_WIDTH,
        y / paramBar.ATLAS_HEIGHT, (y + h) / paramBar.ATLAS_HEIGHT)
end

paramBar.crop = crop

local function newText(owner, path, size, role)
    local text = G.new(owner, path, size, paramBar.RINGS, role)
    G.paint(text, paramBar.TEXT)
    return text
end

paramBar.newText = newText

local function newMeter(owner)
    local meter = CreateFrame("StatusBar", nil, owner)
    meter:SetStatusBarTexture(paramBar.WHITE)
    meter:SetStatusBarColor(0, 0, 0, 0)
    meter:SetMinMaxValues(0, 1)
    meter:SetValue(0)
    return meter
end

local function trace(owner, layer, from, fromPoint, meter)
    local texture = owner:CreateTexture(nil, layer)
    texture:SetPoint("TOPLEFT", from, fromPoint, 0, 0)
    texture:SetPoint("BOTTOMRIGHT", meter:GetStatusBarTexture(), "BOTTOMRIGHT", 0, 0)
    return texture
end

local function fitGauge(gauge, width, p)
    local L, frame = xiv.Layout, gauge.frame
    local side, tall, over = L.snap(F.cellX * T, p), L.snap(F.h * T, p), L.line(paramBar.OVER, p)
    local w, stretch = width - 2 * side, width - paramBar.WIDTH
    frame:SetWidth(width)
    L.fitStrip(gauge.track, frame, p)
    L.fitStrip(gauge.border, frame, p)
    gauge.meter:SetPoint("TOPLEFT", frame, "TOPLEFT", side, -L.snap(F.cellY * T, p))
    gauge.meter:SetSize(w, tall)
    gauge.shield:SetSize(w, tall)
    gauge.heal:SetSize(w, tall)
    gauge.high:SetSize(w, over)
    gauge.over:SetSize(w, over)
    gauge.cost:SetSize(w, tall)
    gauge.timer:SetSize(w, tall)
    gauge.over:ClearAllPoints()
    gauge.over:SetPoint("TOPLEFT", gauge.meter:GetStatusBarTexture(), "TOPRIGHT", -w, 0)
    if gauge.gold then
        gauge.shielded:SetWidth(width + 2 * paramBar.SHIELD_CLIP.side)
        A.place(gauge.gold.fs, "CENTER", frame, "TOPLEFT", paramBar.VALUE.x + stretch / 2, VALUE_BASE, paramBar.CAP)
    end
    if gauge.valueRight then
        A.place(gauge.value.fs, "RIGHT", frame, "TOPLEFT", TRACK_END + stretch, VALUE_BASE, paramBar.CAP)
        return
    end
    A.place(gauge.value.fs, "CENTER", frame, "TOPLEFT", paramBar.VALUE.x + stretch / 2, VALUE_BASE, paramBar.CAP)
end

local function clipInside(clip)
    clip:SetClipsChildren(true)
    local inside = CreateFrame("Frame", nil, clip)
    inside:SetAllPoints(clip)
    return inside
end

local function shieldClips(gauge, frame, rim)
    local C = paramBar.SHIELD_CLIP
    local shielded = newMeter(frame)
    shielded:SetPoint("TOPLEFT", frame, "TOPLEFT", -C.side, 0)
    shielded:SetHeight(F.h * T)
    local lit = shielded:GetStatusBarTexture()
    gauge.shielded = shielded

    local plain = CreateFrame("Frame", nil, rim)
    plain:SetPoint("TOPLEFT", lit, "TOPRIGHT", 0, C.top)
    plain:SetPoint("BOTTOMRIGHT", shielded, "TOPRIGHT", 0, -C.bottom)
    local gold = CreateFrame("Frame", nil, rim)
    gold:SetPoint("TOPLEFT", shielded, "TOPLEFT", 0, C.top)
    gold:SetPoint("BOTTOMRIGHT", lit, "TOPRIGHT", 0, -C.bottom)

    gauge.gold = G.new(clipInside(gold), paramBar.VALUE_FONT, paramBar.VALUE.size, paramBar.RINGS, A.NUMBER)
    G.paint(gauge.gold, paramBar.SHIELD_TEXT)
    gauge.gold.fs:SetJustifyH("CENTER")
    return clipInside(plain)
end

local function newFilter(frame, rim)
    local F = paramBar.FILTER
    local icon = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    icon:SetPoint("TOPLEFT", frame, "TOPLEFT", F.iconX, F.iconY)
    icon:SetSize(F.icon, F.icon)
    local text = newText(rim, paramBar.FILTER_FONT, F.size, A.TEXT)
    G.paint(text, paramBar.FILTER_TEXT)
    A.place(text.fs, "LEFT", frame, "TOPLEFT", F.x, F.y, paramBar.CAP)
    return { icon = icon, text = text }
end

local function drawFilter(filter, name, drawn, key)
    local on = name ~= nil
    filter.icon:SetShown(on)
    G.show(filter.text, on)
    if not on then
        return
    end
    G.set(filter.text, xiv.capitals(name))
    local V = xiv.MenuView
    local cell = key and V.CELLS[key]
    if not cell then
        local W = drawn and paramBar.WEAPONS.drawn or paramBar.WEAPONS.sheathed
        crop(filter.icon, W.x, W.y, W.w, W.h)
        return
    end
    filter.icon:SetTexture(V.TEXTURES .. (V.GLYPH_FILES[xiv.Pad.style()] or V.GLYPH_FILES.Letters))
    filter.icon:SetTexCoord(cell[1] / V.GLYPH_TEXTURE_W, (cell[1] + cell[4]) / V.GLYPH_TEXTURE_W,
        cell[2] / V.GLYPH_TEXTURE_H, (cell[2] + cell[4]) / V.GLYPH_TEXTURE_H)
end

local function newGauge(owner, kind)
    local frame = CreateFrame("Frame", nil, owner)
    frame:SetSize(paramBar.WIDTH, paramBar.HEIGHT)
    frame:SetAlpha(0)
    frame:Hide()
    local level = frame:GetFrameLevel()
    local gauge = { frame = frame, kind = kind, valueRight = false, x = 0, alpha = 0, fromX = 0, toX = 0, fromAlpha = 0,
        toAlpha = 0 }

    local meter = newMeter(frame)
    meter:SetFrameLevel(level + 1)
    local reached = meter:GetStatusBarTexture()
    gauge.meter = meter
    gauge.trail = trails.new(frame, meter, level + 1, trails.LOOKS.parameter)

    local clip = CreateFrame("Frame", nil, frame)
    clip:SetAllPoints(meter)
    clip:SetClipsChildren(true)
    clip:SetFrameLevel(level + 2)
    local shield = newMeter(clip)
    shield:SetPoint("TOPLEFT", reached, "TOPRIGHT", 0, 0)
    local heal = newMeter(clip)
    heal:SetPoint("TOPLEFT", shield:GetStatusBarTexture(), "TOPRIGHT", 0, 0)
    gauge.shield, gauge.heal = shield, heal
    local cost = newMeter(clip)
    local C = paramBar.COST
    cost:SetStatusBarColor(C[1], C[2], C[3], C[4])
    cost:SetReverseFill(true)
    cost:SetPoint("TOPRIGHT", reached, "TOPRIGHT", 0, 0)
    cost:Hide()
    gauge.cost = cost

    local paint = CreateFrame("Frame", nil, clip)
    paint:SetAllPoints(clip)
    local B = paramBar.BEVEL
    local shieldFill = trace(paint, "ARTWORK", reached, "TOPRIGHT", shield)
    crop(shieldFill, B.x, B.y, B.w, B.h)
    local s = paramBar.SHIELD
    shieldFill:SetVertexColor(s[1], s[2], s[3])
    local healFill = trace(paint, "ARTWORK", shield:GetStatusBarTexture(), "TOPRIGHT", heal)
    crop(healFill, B.x, B.y, B.w, B.h)
    local h = paramBar.HEAL
    healFill:SetVertexColor(h[1], h[2], h[3], h[4])
    gauge.shieldFill, gauge.healFill = shieldFill, healFill

    local high = CreateFrame("Frame", nil, frame)
    high:SetPoint("TOPLEFT", meter, "TOPLEFT", 0, 0)
    high:SetClipsChildren(true)
    high:SetFrameLevel(level + 3)
    local over = CreateFrame("StatusBar", nil, high)
    over:SetStatusBarTexture(paramBar.WHITE)
    over:SetStatusBarColor(s[1], s[2], s[3])
    over:SetMinMaxValues(0, 1)
    over:SetValue(0)
    gauge.high, gauge.over = high, over

    local lit = CreateFrame("Frame", nil, frame)
    lit:SetPoint("TOPLEFT", meter, "TOPLEFT", 0, 0)
    lit:SetPoint("BOTTOMRIGHT", reached, "BOTTOMRIGHT", 0, 0)
    lit:SetClipsChildren(true)
    lit:SetFrameLevel(level + 3)
    lit:Hide()
    local timer = newMeter(lit)
    timer:SetPoint("TOPLEFT", meter, "TOPLEFT", 0, 0)
    local edge = timer:GetStatusBarTexture()
    local light = timer:CreateTexture(nil, "OVERLAY")
    light:SetTexture(paramBar.WHITE)
    light:SetBlendMode("ADD")
    light:SetPoint("TOPRIGHT", edge, "TOPRIGHT", 0, 0)
    light:SetPoint("BOTTOMRIGHT", edge, "BOTTOMRIGHT", 0, 0)
    light:SetWidth(paramBar.TRAIL)
    local L = paramBar.LIGHT
    light:SetGradient("HORIZONTAL", CreateColor(L[1], L[2], L[3], 0), CreateColor(L[1], L[2], L[3], L[4]))
    gauge.lit, gauge.timer = lit, timer

    local rim = CreateFrame("Frame", nil, frame)
    rim:SetAllPoints(frame)
    rim:SetFrameLevel(level + 4)

    gauge.track = xiv.Layout.newStrip(frame, "BACKGROUND", paramBar.TRACK, crop)
    gauge.fill = trace(frame, "ARTWORK", meter, "TOPLEFT", meter)
    gauge.border = xiv.Layout.newStrip(rim, "BORDER", paramBar.FRAME, crop)

    local L = paramBar.LABEL
    gauge.label = newText(rim, paramBar.LABEL_FONT, L.size, A.TEXT)
    G.set(gauge.label, paramBar.LABELS[kind])
    A.place(gauge.label.fs, "LEFT", frame, "TOPLEFT", L.x, LABEL_BASE, paramBar.CAP)
    local valueOwner = rim
    if kind == "hp" then
        valueOwner = shieldClips(gauge, frame, rim)
        gauge.filter = newFilter(frame, rim)
        drawFilter(gauge.filter, nil)
    end
    gauge.value = newText(valueOwner, paramBar.VALUE_FONT, paramBar.VALUE.size, A.NUMBER)
    gauge.value.fs:SetJustifyH("CENTER")

    fitGauge(gauge, paramBar.WIDTH, 1)
    return gauge
end

local function glide(bar, t)
    local k = t * t * (3 - 2 * t)
    bar.holder:SetWidth(bar.fromWidth + (bar.toWidth - bar.fromWidth) * k)
    for _, kind in ipairs(paramBar.KINDS) do
        local gauge = bar.gauges[kind]
        gauge.x = gauge.fromX + (gauge.toX - gauge.fromX) * k
        gauge.alpha = gauge.fromAlpha + (gauge.toAlpha - gauge.fromAlpha) * k
        gauge.frame:SetPoint("TOPLEFT", bar.holder, "TOPLEFT", gauge.x, 0)
        gauge.frame:SetAlpha(gauge.alpha)
        if t == 1 and gauge.toAlpha == 0 then
            gauge.frame:Hide()
        end
    end
    if t == 1 and bar.prefix then
        xiv.Layout.place(bar.holder, bar.prefix)
        xiv.Layout.align(bar.holder, "LEFT")
    end
end

local function newBar(parent, name)
    local holder = CreateFrame("Frame", name, parent)
    holder:SetSize(2 * paramBar.WIDTH, paramBar.HEIGHT)
    holder:EnableMouse(false)
    local bar = { holder = holder, gauges = {}, p = 1, fromWidth = 0, toWidth = 0, time = 0 }
    for _, kind in ipairs(paramBar.KINDS) do
        bar.gauges[kind] = newGauge(holder, kind)
    end

    local glider = CreateFrame("Frame")
    glider:Hide()
    glider:SetScript("OnUpdate", function(self, elapsed)
        bar.time = bar.time + elapsed
        local t = math.min(bar.time / paramBar.GLIDE_TIME, 1)
        glide(bar, t)
        if t == 1 then
            self:Hide()
        end
    end)
    bar.glider = glider
    return bar
end

local function length()
    return paramBar.WIDTH * xiv.setting("paramLength") / 100
end

local function fillColor(kind, token)
    if kind == "hp" then
        local chosen = xiv.setting("paramHpColor")
        if chosen == A.XIV then
            return nil
        end
        if chosen == paramBar.CLASS then
            local _, class = UnitClass("player")
            local _, _, color = A.classTints(class)
            return color
        end
        return { A.soften(A.color(chosen)) }
    end

    if xiv.setting("paramPowerColors") ~= paramBar.GAME then
        return nil
    end
    if kind == "mp" then
        token = paramBar.MANA_TOKEN
    end
    local colors = rawget(_G, "PowerBarColor")
    local color = token and colors and colors[token]
    if not color then
        return nil
    end
    return { A.soften({ color.r, color.g, color.b }) }
end

local function paintFill(gauge, token)
    local color = fillColor(gauge.kind, token)
    if color then
        crop(gauge.fill, F.x, paramBar.GREY_Y, F.w, F.h)
        gauge.fill:SetVertexColor(color[1], color[2], color[3])
        return
    end
    crop(gauge.fill, F.x, paramBar.FILL_Y[gauge.kind], F.w, F.h)
    gauge.fill:SetVertexColor(1, 1, 1)
end

local function arrange(bar, kinds, slots, ease)
    local snap = xiv.Layout.snap
    local gap = snap(xiv.setting("paramGap"), bar.p)
    local pitch = snap(length(), bar.p) + gap
    for _, kind in ipairs(paramBar.KINDS) do
        local gauge = bar.gauges[kind]
        gauge.fromX, gauge.toX = gauge.x, gauge.x
        gauge.fromAlpha, gauge.toAlpha = gauge.alpha, 0
    end
    for slot, kind in ipairs(kinds) do
        local gauge = bar.gauges[kind]
        gauge.toX, gauge.toAlpha = (slot - 1) * pitch, 1
        if gauge.alpha == 0 then
            gauge.fromX = gauge.toX
        end
        gauge.frame:Show()
    end
    bar.fromWidth, bar.toWidth = bar.holder:GetWidth(), slots * pitch - gap
    bar.time = 0

    if ease then
        bar.glider:Show()
        return
    end
    bar.glider:Hide()
    glide(bar, 1)
end

local function shape(bar, kinds, slots, token, ease)
    local width = xiv.Layout.snap(length(), bar.p)
    local labels = xiv.setting("paramLabels")
    local values = xiv.setting("paramValues")
    for _, kind in ipairs(paramBar.KINDS) do
        local gauge = bar.gauges[kind]
        fitGauge(gauge, width, bar.p)
        paintFill(gauge, token)
        G.show(gauge.label, labels)
        G.show(gauge.value, values)
        if gauge.gold then
            G.show(gauge.gold, values and paramBar.goldHP)
        end
        local hp = kind == "hp"
        gauge.shieldFill:SetShown(hp and paramBar.shields)
        gauge.high:SetShown(hp and paramBar.shields)
        gauge.healFill:SetShown(hp and paramBar.heals)
        if not paramBar.previewCost then
            gauge.cost:Hide()
        end
        if not paramBar.regenSweep then
            gauge.lit:Hide()
        end
    end
    arrange(bar, kinds, slots, ease)
end

local function setMeter(gauge, max, value, ease)
    gauge.meter:SetMinMaxValues(0, max)
    gauge.meter:SetValue(value, ease)
end

local function formatHealth(gauge, format, value)
    G.format(gauge.value, format, value)
    if paramBar.goldHP then
        G.format(gauge.gold, format, value)
    end
end

local function setOverlays(gauge, max, absorb, heal)
    gauge.shield:SetMinMaxValues(0, max)
    gauge.shield:SetValue(absorb)
    gauge.over:SetMinMaxValues(0, max)
    gauge.over:SetValue(absorb)
    gauge.heal:SetMinMaxValues(0, max)
    gauge.heal:SetValue(heal)
end

local live = newBar(xiv.Layout.shell("param"), "XIVForeverParameterBar")
live.holder:SetFrameStrata("LOW")
live.holder:Hide()
live.prefix = "param"
paramBar.live = live
local holder = live.holder

local function kindsFor(class, power)
    local mana = paramBar.MANA_CLASSES[class]
    local formMana = mana and xiv.setting("paramFormMana")
    if power == paramBar.MANA or power == nil and mana then
        if not formMana or not paramBar.SHIFTERS[class] then
            return paramBar.HP_MP, 2
        end
        local tp = xiv.setting("paramFormTP")
        if tp == paramBar.TP_KEEP then
            return paramBar.HP_MP_TP, 3
        end
        if tp == paramBar.TP_FADE then
            return paramBar.HP_MP, 3
        end
        return paramBar.HP_MP, 2
    end
    if formMana then
        return paramBar.HP_MP_TP, 3
    end
    return paramBar.HP_TP, 2
end

paramBar.kindsFor = kindsFor

local function readKinds(ease)
    local _, class = UnitClass("player")
    local power, token = UnitPowerType("player")
    if xiv.isSecret(power) then
        power = nil
    end
    if xiv.isSecret(token) then
        token = nil
    end
    local kinds, slots = kindsFor(class, power)
    if paramBar.SHIFTERS[class] then
        if power ~= nil and power ~= paramBar.MANA then
            paramBar.formPower, paramBar.formToken = power, token
        end
        power, token = paramBar.formPower, paramBar.formToken
    end

    paramBar.kinds = kinds
    paramBar.token = token
    paramBar.powerType = power
    shape(live, kinds, slots, token, ease)
end

local function readHealth()
    local gauge = live.gauges.hp
    local max = UnitHealthMax("player")
    local health = UnitHealth("player")
    setMeter(gauge, max, health, Enum.StatusBarInterpolation.Immediate)

    local absorb, heal = 0, 0
    if paramBar.shields or paramBar.goldHP then
        absorb = UnitGetTotalAbsorbs("player")
        if type(absorb) == "nil" then
            absorb = 0
        end
    end
    if paramBar.heals then
        heal = UnitGetIncomingHeals("player")
        if type(heal) == "nil" then
            heal = 0
        end
    end
    local stretch, gold = 0, 0
    if paramBar.shields then
        stretch = absorb
    end
    if paramBar.goldHP then
        gold = absorb
    end
    setOverlays(gauge, max, stretch, heal)
    gauge.shielded:SetValue(gold)

    if paramBar.percent then
        formatHealth(gauge, "%d%%", UnitHealthPercent("player", true, CurveConstants.ScaleTo100))
    else
        formatHealth(gauge, "%d", health)
    end
    return max, health
end

local function moveHealth()
    local max, health = readHealth()
    trails.move(live.gauges.hp.trail, max, health)
end

local function resetHealth()
    local _, health = readHealth()
    trails.reset(live.gauges.hp.trail, health)
end

local function follow(gauge, changed, token, max, value)
    if changed == nil then
        trails.reset(gauge.trail, value)
        return
    end
    if changed == token then
        trails.move(gauge.trail, max, value)
    end
end

local function readPower(changed)
    local immediate = Enum.StatusBarInterpolation.Immediate
    local kinds = paramBar.kinds

    if kinds ~= paramBar.HP_TP then
        local mp = live.gauges.mp
        local max, mana = UnitPowerMax("player", paramBar.MANA), UnitPower("player", paramBar.MANA)
        setMeter(mp, max, mana, immediate)
        G.format(mp.value, "%d", mana)
        follow(mp, changed, paramBar.MANA_TOKEN, max, mana)
    end

    if kinds ~= paramBar.HP_MP then
        local tp = live.gauges.tp
        local max, power = UnitPowerMax("player", paramBar.powerType), UnitPower("player", paramBar.powerType)
        setMeter(tp, max, power, immediate)
        G.format(tp.value, "%d", power)
        follow(tp, changed, paramBar.token, max, power)
    end
end

local function readBars()
    resetHealth()
    readPower()
end

local function costApplies(entry)
    local aura, has = entry.requiredAuraID, entry.hasRequiredAura
    if xiv.isSecret(aura) or aura == nil or aura == 0 then
        return true
    end
    return xiv.isSecret(has) or has == true
end

local function spellCost(spellID, powerType)
    if xiv.isSecret(spellID) or powerType == nil then
        return nil
    end
    local costs = C_Spell.GetSpellPowerCost(spellID)
    if costs == nil then
        return nil
    end
    for _, entry in ipairs(costs) do
        local kind = entry.type
        if not xiv.isSecret(kind) and kind == powerType and costApplies(entry) then
            return entry.cost
        end
    end
    return nil
end

local function gaugePower(kind)
    if kind == "mp" then
        return paramBar.MANA
    end
    return paramBar.powerType
end

local function showCost(gauge, spellID)
    local power = gaugePower(gauge.kind)
    local cost = spellCost(spellID, power)
    if cost == nil then
        gauge.cost:Hide()
        return
    end
    gauge.cost:SetMinMaxValues(0, UnitPowerMax("player", power))
    gauge.cost:SetValue(cost)
    gauge.cost:Show()
end

local function hideCosts()
    for _, kind in ipairs(paramBar.COSTLY) do
        live.gauges[kind].cost:Hide()
    end
end

local function sweep()
    local gauge = live.gauges.mp
    if not gauge.frame:IsShown() then
        return
    end
    paramBar.sweepGen = paramBar.sweepGen + 1
    local gen = paramBar.sweepGen
    paramBar.regenTime:SetTimeFromStart(GetTime(), paramBar.REGEN)
    gauge.timer:SetTimerDuration(paramBar.regenTime, Enum.StatusBarInterpolation.Immediate,
        Enum.StatusBarTimerDirection.ElapsedTime)
    gauge.lit:Show()
    C_Timer.After(paramBar.REGEN, function()
        if gen == paramBar.sweepGen then
            gauge.lit:Hide()
        end
    end)
end

local function spendsMana(spellID)
    local cost = spellCost(spellID, paramBar.MANA)
    return cost ~= nil and (xiv.isSecret(cost) or cost > 0)
end

local function ownCast(castGUID)
    local mine = paramBar.castGUID
    return mine ~= nil and (xiv.isSecret(castGUID) or xiv.isSecret(mine) or castGUID == mine)
end

local function castStarted(_, castGUID, spellID)
    if not paramBar.previewCost then
        return
    end
    paramBar.castGUID = castGUID
    for _, kind in ipairs(paramBar.COSTLY) do
        local gauge = live.gauges[kind]
        if gauge.frame:IsShown() then
            showCost(gauge, spellID)
        end
    end
end

local function castEnded(_, castGUID)
    if not ownCast(castGUID) then
        return
    end
    paramBar.castGUID = nil
    hideCosts()
end

local function castSucceeded(unit, castGUID, spellID)
    castEnded(unit, castGUID)
    if paramBar.regenSweep and spendsMana(spellID) then
        sweep()
    end
end

local function intoTray(name)
    local frame = _G[name]
    if frame:GetParent() == _G[paramBar.GAME_FRAME] then
        frame:SetParent(_G[paramBar.TRAY])
    end
end

function paramBar.placePet()
    intoTray(paramBar.PET_FRAME)
    local pet = _G[paramBar.PET_FRAME]
    if xiv.PartyList.takesPet() then
        xiv.park(pet, xiv.hiddenParent)
        return
    end
    xiv.unpark(pet)
end

local function park(on)
    paramBar.parkWanted = on
    if InCombatLockdown() then
        paramBar.parkPending = true
        return
    end
    paramBar.parkPending = false
    if on == paramBar.parked then
        return
    end
    paramBar.parked = on

    local player, tray = _G[paramBar.GAME_FRAME], _G[paramBar.TRAY]
    paramBar.placePet()
    intoTray(paramBar.TOTEM_FRAME)
    if on then
        tray:SetScale(player:GetScale())
        tray:SetFrameStrata(player:GetFrameStrata())
        xiv.park(tray, UIParent)
        xiv.park(player, xiv.hiddenParent)
        return
    end
    tray:SetScale(1)
    xiv.unpark(tray)
    xiv.unpark(player)
end

paramBar.park = park

local function newCurve()
    local curve = C_CurveUtil.CreateCurve()
    curve:SetType(Enum.LuaCurveType.Step)
    return curve
end

paramBar.full = newCurve()

local function baseAlpha()
    return 1 - xiv.setting("paramAlpha") / 100
end

local function manaFull()
    if paramBar.kinds == paramBar.HP_TP then
        return true
    end
    local mana, most = UnitPower("player", paramBar.MANA), UnitPowerMax("player", paramBar.MANA)
    if not xiv.isSecret(mana) and not xiv.isSecret(most) then
        return mana >= most
    end
    return GetTime() - paramBar.manaAt >= paramBar.MANA_QUIET
end

local function alphaFor()
    local base = baseAlpha()
    local fade = paramBar.fade
    if fade == paramBar.NEVER or paramBar.fighting or fade == paramBar.FULL and not manaFull() then
        return base
    end
    return base * (1 - xiv.setting("paramFaded") / 100)
end

local function show(alpha)
    paramBar.alpha = alpha
    if paramBar.fade ~= paramBar.FULL or paramBar.fighting then
        holder:SetAlpha(alpha)
        return
    end
    local curve = paramBar.full
    curve:ClearPoints()
    curve:AddPoint(0, baseAlpha())
    curve:AddPoint(1, alpha)
    holder:SetAlpha(UnitHealthPercent("player", false, curve))
end

local fader = CreateFrame("Frame")
fader:Hide()
paramBar.fader = fader
fader:SetScript("OnUpdate", function(self, elapsed)
    paramBar.alphaTime = paramBar.alphaTime + elapsed
    local t = math.min(paramBar.alphaTime / paramBar.FADE_TIME, 1)
    show(paramBar.alphaFrom + (paramBar.alphaTo - paramBar.alphaFrom) * t)
    if t == 1 then
        self:Hide()
    end
end)

local function fadeTo(alpha, now)
    if now then
        paramBar.alphaTo = alpha
        fader:Hide()
        show(alpha)
        return
    end
    if alpha == paramBar.alphaTo then
        return
    end
    paramBar.alphaFrom, paramBar.alphaTo, paramBar.alphaTime = paramBar.alpha, alpha, 0
    fader:Show()
end

local quiet = CreateFrame("Frame")
paramBar.quiet = quiet
quiet:SetScript("OnUpdate", function(self)
    if GetTime() - paramBar.manaAt < paramBar.MANA_QUIET then
        return
    end
    self:Hide()
    if paramBar.fade == paramBar.FULL and not paramBar.fighting then
        fadeTo(alphaFor())
    end
end)

local function heardMana(at)
    paramBar.manaAt = math.max(paramBar.manaAt, at)
    quiet:Show()
end

local function settle()
    local base, target = baseAlpha(), alphaFor()
    if paramBar.fade ~= paramBar.FULL or paramBar.fighting or target == base then
        fadeTo(target)
        return
    end
    show(base)
    paramBar.alphaFrom, paramBar.alphaTo, paramBar.alphaTime = base, target, 0
    fader:Show()
end

local function listen(on)
    holder:UnregisterAllEvents()
    if not on then
        return
    end
    local lists = { paramBar.HEALTH_EVENTS, paramBar.POWER_EVENTS, paramBar.KIND_EVENTS }
    if paramBar.previewCost or paramBar.regenSweep or paramBar.fade == paramBar.FULL then
        lists[#lists + 1] = paramBar.CAST_EVENTS
    end
    for _, list in ipairs(lists) do
        for _, event in ipairs(list) do
            pcall(holder.RegisterUnitEvent, holder, event, "player")
        end
    end
end

paramBar.HANDLERS = {}
for _, event in ipairs(paramBar.HEALTH_EVENTS) do
    paramBar.HANDLERS[event] = readHealth
end
paramBar.HANDLERS.UNIT_HEALTH = moveHealth
paramBar.HANDLERS.UNIT_MAXHEALTH = resetHealth
paramBar.HANDLERS.UNIT_POWER_FREQUENT = function(_, token)
    if token == paramBar.MANA_TOKEN then
        heardMana(GetTime())
    end
    readPower(token)
end
paramBar.HANDLERS.UNIT_MAXPOWER = function(_, token)
    if token == paramBar.MANA_TOKEN then
        heardMana(GetTime())
    end
    readPower()
end
paramBar.HANDLERS.UNIT_DISPLAYPOWER = function()
    readKinds(true)
    readPower()
end
paramBar.HANDLERS.UNIT_SPELLCAST_START = castStarted
paramBar.HANDLERS.UNIT_SPELLCAST_STOP = castEnded
paramBar.HANDLERS.UNIT_SPELLCAST_FAILED = castEnded
paramBar.HANDLERS.UNIT_SPELLCAST_INTERRUPTED = castEnded
paramBar.HANDLERS.UNIT_SPELLCAST_SUCCEEDED = function(unit, castGUID, spellID)
    castSucceeded(unit, castGUID, spellID)
    if spendsMana(spellID) then
        heardMana(GetTime() + paramBar.REGEN)
    end
end

holder:SetScript("OnEvent", function(_, event, ...)
    paramBar.HANDLERS[event](...)
    if paramBar.fade ~= paramBar.FULL or paramBar.fighting then
        return
    end
    if paramBar.WAKES[event] then
        settle()
        return
    end
    fadeTo(alphaFor())
end)

function paramBar.showsFilter()
    return xiv.setting("paramFilter") and paramBar.filter.name ~= nil and holder:IsShown()
end

local function refreshFilter()
    local filter = paramBar.filter
    drawFilter(live.gauges.hp.filter, xiv.setting("paramFilter") and filter.name or nil, filter.drawn, filter.key)
end

function paramBar.setFilter(name, drawn, key)
    local filter = paramBar.filter
    if name == filter.name and drawn == filter.drawn and key == filter.key then
        return
    end
    filter.name, filter.drawn, filter.key = name, drawn, key
    refreshFilter()
end

function paramBar.layout()
    xiv.Layout.place(holder, "param")
    live.p = xiv.Layout.pixels(holder)
    if holder:IsShown() then
        readKinds()
    end
    fadeTo(alphaFor(), true)
end

xiv.Layout.add("param", holder)

function paramBar.shows()
    return xiv.setting("paramBar") == "ffxiv"
end

xiv.Layout.obstruct(holder, paramBar.shows)

function paramBar.valueRight(on)
    local tp = live.gauges.tp
    if tp.valueRight == on then
        return
    end
    tp.valueRight = on
    fitGauge(tp, xiv.Layout.snap(length(), live.p), live.p)
end

function paramBar.refresh()
    local on = paramBar.shows()
    xiv.standIn(paramBar.STAND_IN, on)
    park(on)
    paramBar.percent = xiv.setting("paramHpText") == paramBar.PERCENT
    paramBar.shields = xiv.setting("paramShields")
    paramBar.goldHP = xiv.setting("paramShieldGold")
    paramBar.heals = xiv.setting("paramHeals")
    paramBar.previewCost = xiv.setting("paramCost")
    paramBar.regenSweep = xiv.setting("paramRegen")
    paramBar.fade = xiv.setting("paramFade")
    paramBar.fighting = InCombatLockdown()
    if not paramBar.previewCost then
        paramBar.castGUID = nil
    end
    if not paramBar.regenSweep then
        paramBar.sweepGen = paramBar.sweepGen + 1
    end
    listen(on)
    refreshFilter()
    holder:SetShown(on)
    paramBar.layout()
    if on then
        readBars()
    end
end

function paramBar.changed()
    paramBar.refresh()
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    local bar = newBar(root)
    return { root = root, bar = bar }
end

local function drawPanel(panel)
    local bar, S = panel.bar, paramBar.SAMPLE
    local token = paramBar.token or S.token
    bar.p = xiv.Layout.pixels(bar.holder)
    bar.holder:SetPoint("TOPLEFT", panel.root, "TOPLEFT", 0, -xiv.Layout.snap(paramBar.PANEL.top, bar.p))
    shape(bar, paramBar.HP_MP_TP, 3, token)

    local hp = bar.gauges.hp
    setMeter(hp, S.healthMax, S.health)
    setOverlays(hp, S.healthMax, paramBar.shields and S.shield or 0, paramBar.heals and S.heal or 0)
    hp.shielded:SetValue(paramBar.goldHP and S.shield or 0)
    if paramBar.percent then
        formatHealth(hp, "%d%%", math.floor(S.health / S.healthMax * 100))
    else
        formatHealth(hp, "%d", S.health)
    end

    local filter = paramBar.filter
    local filterName = xiv.setting("paramFilter") and xiv.setting("nav") and (filter.name or S.filter) or nil
    drawFilter(hp.filter, filterName, filter.drawn, filter.key)

    local mp, tp = bar.gauges.mp, bar.gauges.tp
    setMeter(mp, S.manaMax, S.mana)
    G.format(mp.value, "%d", S.mana)
    setMeter(tp, S.tpMax, S.tp)
    G.format(tp.value, "%d", S.tp)

    mp.cost:SetMinMaxValues(0, S.manaMax)
    mp.cost:SetValue(S.cost)
    mp.cost:SetShown(paramBar.previewCost)
    mp.timer:SetMinMaxValues(0, 1)
    mp.timer:SetValue(S.light)
    mp.lit:SetShown(paramBar.regenSweep)
end

function paramBar.sample(stage)
    if not paramBar.shows() then
        return nil
    end
    local panel = paramBar.panel
    if not panel then
        panel = newPanel(stage)
        paramBar.panel = panel
    end

    local P = paramBar.PANEL
    local width = 3 * length() + 2 * xiv.setting("paramGap")
    local unit = holder:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit),
        (stage:GetHeight() - 2 * P.pad) / ((P.top + P.h) * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local k = zoom * unit
    local root = panel.root
    root:SetScale(k)
    root:ClearAllPoints()
    root:SetPoint("TOPLEFT", stage, "TOPLEFT", P.pad / k, -P.pad / k)
    xiv.Layout.align(root, "LEFT")
    drawPanel(panel)
    return root, zoom
end

local function restyle()
    if holder:IsShown() then
        readKinds()
    end
end

A.watch(restyle)

xiv.onLoad(paramBar.refresh)

xiv.on("PLAYER_ENTERING_WORLD", function()
    paramBar.layout()
    if holder:IsShown() then
        readBars()
    end
end)

xiv.on("UPDATE_SHAPESHIFT_FORM", function()
    if holder:IsShown() then
        readKinds(true)
        readPower()
    end
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    paramBar.fighting = false
    settle()
    if paramBar.parkPending then
        park(paramBar.parkWanted)
    end
end)

xiv.on("PLAYER_REGEN_DISABLED", function()
    paramBar.fighting = true
    fadeTo(alphaFor(), true)
end)

xiv.on("UI_SCALE_CHANGED", paramBar.layout)
xiv.on("DISPLAY_SIZE_CHANGED", paramBar.layout)
