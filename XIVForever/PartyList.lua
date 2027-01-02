local _, xiv = ...

local tr = xiv.text

local partyList = {}
xiv.PartyList = partyList

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end


partyList.ATLAS = xiv.MEDIA .. "Textures\\PartyList"
partyList.ATLAS_SIZE = 512
partyList.BAND = 96
partyList.PAD = 5
partyList.CELLS = {
    lv = { 0, 48, 45, 35 },
    box1 = { 0, 0, 44, 44 },
    box2 = { 44, 0, 44, 44 },
    box3 = { 88, 0, 44, 43 },
    box4 = { 132, 0, 44, 43 },
    box5 = { 176, 0, 44, 43 },
    box6 = { 220, 0, 44, 44 },
    box7 = { 264, 0, 44, 44 },
    box8 = { 308, 0, 44, 43 },
    d0 = { 45, 48, 37, 36 },
    d1 = { 82, 48, 23, 35 },
    d2 = { 105, 48, 35, 35 },
    d3 = { 140, 48, 35, 35 },
    d4 = { 175, 48, 35, 35 },
    d5 = { 210, 48, 35, 35 },
    d6 = { 245, 48, 35, 35 },
    d7 = { 280, 48, 34, 35 },
    d8 = { 314, 48, 35, 35 },
    d9 = { 349, 48, 35, 35 },
}
partyList.GLYPH_SCALE = { box = 0.4029, lv = 0.3709, digit = 0.3798 }
partyList.DIGIT_CELLS = { "d0", "d1", "d2", "d3", "d4", "d5", "d6", "d7", "d8", "d9" }
partyList.BOX_CELLS = { "box1", "box2", "box3", "box4", "box5", "box6", "box7", "box8" }
partyList.DOWN_CELL = { 0, 288, 26, 24 }
partyList.WHITE = "Interface\\Buttons\\WHITE8X8"

partyList.NAME_FONT = xiv.wordFont("AxisRegular.ttf")
partyList.DIGIT_FONT = xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf"
partyList.NAME_SIZE = 13.4
partyList.NUMBER_SIZE = 12.6
partyList.CAP = 0.36

partyList.ROWS = 5
partyList.ORIGIN = { x = 46, y = 28 }
partyList.ROW_SIZE = { w = 252, h = 40 }
partyList.TILE = { x = -40, y = -26, w = 236, h = 42 }
partyList.BAR = { x = 0, y = 0, w = 87.5, h = 7.5, foot = 1.2, over = 1 }
partyList.MP_X = 105
partyList.MP_BAR = { x = partyList.MP_X, y = 0, w = partyList.BAR.w, h = partyList.BAR.h }
partyList.NAME_BASE = -2
partyList.NUMBER_BASE = 16.6
partyList.DOWN = { x = 5, y = 5, scale = 0.5 }
partyList.ICON = { x = -35.6, y = -20, size = 28.75 }
partyList.LEADER = { x = -41.7, y = -20.6, size = 11 }
partyList.CENTER_SIZE = 20
partyList.BESIDE = { x = -8, y = -1, size = 14 }
partyList.LINE = { box = 0.2, boxDrop = 0.6, lvGap = 2.1, digitGap = 1.4, glyphDrop = 0.5, nameGap = 3.8, slack = 0.35, digits = 3 }
partyList.CAST = { x = 3, y = -20.6, w = 189, h = 5.6, textRight = 189, textBase = -2.5 }
partyList.STATUS = { x = 203, y = -27.5, gap = 2, max = 5, slots = 3 }
partyList.MOOD = { template = "PetFrameHappinessTemplate", class = "HUNTER", ratio = 23 / 24, y = -1.95 }
partyList.TIMER = { size = xiv.TargetBar.FIT_TIMER_SIZE, top = 26.4, x = 0 }
partyList.SHADE = { { 1, 0.3 }, { 2, 0.15 } }
partyList.STATE_TIME = 4
partyList.STATE_STRIDE = 3
partyList.CAST_TIME = 2.5
partyList.PREVIEW = 5
partyList.POWER_SHARE = 0.75
partyList.PLUS = "plus"
partyList.UP = "up"
partyList.PERCENT = "percent"
partyList.MANA = 0
partyList.FOOT = 0.8
partyList.SELF_SOLO = "[group] show; hide"
partyList.PANEL = { pad = 12, zoom = 3, h = 46, columns = 3, castFill = 0.6, health = 3412, power = 4580, hard = 3,
    soft = 4 }
partyList.PANEL_STATES = {
    {},
    { health = 0.8, shield = 0.35, leader = true },
    { casting = true },
    { health = 0.18, heal = 0.2, dispel = true },
    { far = true },
}

partyList.NAME_RINGS = { { key = "halo", r = 1.055, a = 0.07 }, { key = "edge", r = 0.502, a = 0.323 } }
partyList.CAST_RINGS = { { key = "edge", r = 0.8, a = 0.85 } }
partyList.TEXT = { core = rgb(227, 247, 255), halo = rgb(0, 0, 0), edge = rgb(73, 123, 146) }
partyList.DIM_TEXT = { core = rgb(150, 160, 170), halo = rgb(0, 0, 0), edge = rgb(30, 50, 80) }
partyList.BOX_TEXT = { core = rgb(255, 255, 255), halo = rgb(0, 0, 0), edge = rgb(20, 30, 50) }
partyList.CAST_TEXT = { core = rgb(255, 255, 255), edge = rgb(10, 14, 22) }
partyList.GAUGE = { shade = rgb(8, 36, 70), outline = rgb(120, 190, 240), track = rgb(10, 24, 44),
    fill = rgb(255, 255, 255), foot = rgb(196, 194, 214) }
partyList.DIM_GAUGE = { shade = rgb(8, 36, 70), outline = rgb(70, 100, 130), track = rgb(10, 24, 44),
    fill = rgb(150, 160, 170), foot = rgb(118, 122, 138) }
partyList.CAST_GAUGE = { shade = rgb(40, 20, 0), outline = rgb(236, 150, 40), track = rgb(44, 26, 8),
    fill = rgb(255, 250, 240), foot = rgb(214, 200, 180) }
partyList.SHIELD = rgb(255, 196, 20)
partyList.HEAL = { 120 / 255, 230 / 255, 150 / 255, 0.59 }
partyList.OWN_TIMER = rgb(209, 244, 239)
partyList.OTHER_TIMER = rgb(232, 240, 248)

partyList.READY = { ready = "UI-LFG-ReadyMark-Raid", notready = "UI-LFG-DeclineMark-Raid", waiting = "UI-LFG-PendingMark-Raid" }
partyList.SUMMON = { "RaidFrame-Icon-SummonPending", "RaidFrame-Icon-SummonAccepted", "RaidFrame-Icon-SummonDeclined" }
partyList.REZ = "RaidFrame-Icon-Rez"
partyList.LEADER_ATLAS = "UI-HUD-UnitFrame-Player-Group-LeaderIcon"
partyList.UNITS = { "player", "party1", "party2", "party3", "party4" }
partyList.PET_UNITS = { "pet", "partypet1", "partypet2", "partypet3", "partypet4" }
partyList.PETS_MINE = "mine"
partyList.PETS_ALL = "all"
partyList.PET_PICTURE = "art"
partyList.PET_CHOCOBO = "chocobo"
partyList.PET_ART = { 0.08, 0.92, 0.08, 0.92 }
partyList.PLACE = [[
    local x = self:GetAttribute("xiv-x")
    local slot = 0
    for index = 1, self:GetAttribute("xiv-rows") do
        local row = self:GetFrameRef("xiv-row-" .. index)
        if row:IsShown() then
            slot = slot + 1
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", "$parent", "TOPLEFT", x, self:GetAttribute("xiv-y-" .. slot))
        end
    end
]]
partyList.PLACE_RUN = [[ self:RunAttribute("xiv-place") ]]
partyList.PLACE_WRAP = [[ owner:RunAttribute("xiv-place") ]]
partyList.HELPFUL = "HELPFUL|PLAYER"
partyList.GAME_FRAMES = { "PartyFrame" }
partyList.HARMFUL = "HARMFUL"
partyList.DISPELLABLE = "HARMFUL|RAID"

partyList.HEALTH_EVENTS = { "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_HEAL_PREDICTION" }
partyList.POWER_EVENTS = { "UNIT_POWER_UPDATE", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER" }
partyList.STATE_EVENTS = { "UNIT_CONNECTION", "UNIT_FLAGS" }
partyList.OTHER_EVENTS = { "UNIT_NAME_UPDATE", "UNIT_LEVEL", "UNIT_IN_RANGE_UPDATE" }

partyList.SAMPLES = {
    { name = "Grimtusk", class = "WARRIOR", health = 4870, power = 100, mana = false, cast = tr("Slam"),
        debuff = "Interface\\Icons\\Spell_Shadow_CreepingPlague" },
    { name = "Stormhoof", class = "SHAMAN", health = 2950, power = 3410, mana = true, cast = tr("Healing Wave"),
        debuff = "Interface\\Icons\\Spell_Nature_CorrosiveBreath" },
    { name = "Frostbyte", class = "MAGE", health = 2980, power = 3120, mana = true, cast = tr("Frostbolt"),
        debuff = "Interface\\Icons\\Spell_Frost_FrostNova" },
    { name = "Arrowroot", class = "HUNTER", health = 3105, power = 3800, mana = true, cast = tr("Aimed Shot"),
        debuff = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras" },
}
partyList.SAMPLE_PET = { name = "Ironfang", health = 1840, power = 100, mana = false, cast = "",
    icon = "Interface\\Icons\\Ability_Hunter_Pet_Wolf" }
partyList.SAMPLE_BUFFS = {
    { icon = "Interface\\Icons\\Spell_Holy_Renew", timer = "12" },
    { icon = "Interface\\Icons\\Spell_Holy_WordFortitude", timer = "28m" },
}
partyList.STATES = {
    {},
    { health = 0.8, shield = 0.35 },
    { health = 0.18, heal = 0.2 },
    { health = 0, dead = true },
    { offline = true },
    { far = true },
    { casting = true },
    { dispel = true },
    { leader = true },
    { ready = "ready" },
    { summon = 1 },
    { health = 0, dead = true, rez = true },
}

partyList.rows = {}
partyList.painted = {}
partyList.looks = {}
partyList.live = false
partyList.standIn = nil
partyList.veilWanted = false
partyList.veilPending = false
partyList.refreshPending = false
partyList.testing = false
partyList.testWanted = false
partyList.testPending = false
partyList.previewUntil = 0
partyList.layoutPending = false
partyList.fit = xiv.TargetBar.newFit()
partyList.grid = xiv.TargetBar.newFit()
partyList.started = 0
partyList.phase = nil
partyList.petsBound = 0
partyList.petIcons = {}
partyList.skipping = false

local G = xiv.GlowText
local trails = xiv.Trails
local IMMEDIATE = Enum.StatusBarInterpolation.Immediate
local EASE = Enum.StatusBarInterpolation.ExponentialEaseOut

local function place(region, point, row, x, y)
    local O = partyList.ORIGIN
    region:SetPoint(point, row, "TOPLEFT", O.x + x, -(O.y + y))
end

local function placeText(fs, point, row, x, base)
    local O = partyList.ORIGIN
    xiv.Appearance.place(fs, point, row, "TOPLEFT", O.x + x, -(O.y + base), partyList.CAP)
end

local function setNumber(text, value)
    G.format(text, "%d", value)
end

local function setPercent(text, value)
    G.format(text, "%d%%", value)
end

local function newGlyph(owner)
    local glyph = {
        halo = owner:CreateTexture(nil, "ARTWORK", nil, 1),
        edge = owner:CreateTexture(nil, "ARTWORK", nil, 2),
        core = owner:CreateTexture(nil, "OVERLAY"),
    }
    glyph.halo:SetTexture(partyList.ATLAS)
    glyph.edge:SetTexture(partyList.ATLAS)
    glyph.core:SetTexture(partyList.ATLAS)
    return glyph
end

local function cutBand(texture, cell, band, row, w, h, x, y)
    local S = partyList.ATLAS_SIZE
    local top = cell[2] + band * partyList.BAND
    texture:SetTexCoord(cell[1] / S, (cell[1] + cell[3]) / S, top / S, (top + cell[4]) / S)
    texture:SetSize(w, h)
    texture:ClearAllPoints()
    place(texture, "BOTTOMLEFT", row, x, y)
end

local function glyphWidth(name, kind)
    return (partyList.CELLS[name][3] - 2 * partyList.PAD) * partyList.GLYPH_SCALE[kind]
end

local function setGlyph(glyph, row, name, kind, x, base)
    local cell = partyList.CELLS[name]
    local scale = partyList.GLYPH_SCALE[kind]
    local pad = partyList.PAD * scale
    local w, h = cell[3] * scale, cell[4] * scale
    cutBand(glyph.core, cell, 0, row, w, h, x - pad, base + pad)
    cutBand(glyph.edge, cell, 1, row, w, h, x - pad, base + pad)
    cutBand(glyph.halo, cell, 2, row, w, h, x - pad, base + pad)
end

local function paintGlyph(glyph, palette)
    local core, edge, halo = palette.core, palette.edge, palette.halo
    glyph.core:SetVertexColor(core[1], core[2], core[3])
    glyph.edge:SetVertexColor(edge[1], edge[2], edge[3])
    glyph.halo:SetVertexColor(halo[1], halo[2], halo[3])
end

local function showGlyph(glyph, on)
    glyph.core:SetShown(on)
    glyph.edge:SetShown(on)
    glyph.halo:SetShown(on)
end

local function newBar(owner, texture)
    local bar = CreateFrame("StatusBar", nil, owner)
    bar:SetStatusBarTexture(texture or partyList.WHITE)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    return bar
end

local function newGauge(owner, row, box)
    local gauge = xiv.TargetBar.newGauge(owner, partyList.SHADE)
    gauge.fill:SetValue(0)
    local foot = newBar(gauge.frame)
    foot:SetFrameLevel(gauge.fill:GetFrameLevel() + 1)
    gauge.row, gauge.box, gauge.foot = row, box, foot
    return gauge
end

local function addShields(gauge)
    local fillEnd = gauge.fill:GetStatusBarTexture()

    local clip = CreateFrame("Frame", nil, gauge.frame)
    clip:SetAllPoints(gauge.fill)
    clip:SetClipsChildren(true)
    clip:SetFrameLevel(gauge.foot:GetFrameLevel() + 2)
    local shield = newBar(clip)
    shield:SetPoint("TOPLEFT", fillEnd, "TOPRIGHT", 0, 0)
    local heal = newBar(clip)
    heal:SetPoint("TOPLEFT", shield:GetStatusBarTexture(), "TOPRIGHT", 0, 0)

    local high = CreateFrame("Frame", nil, gauge.frame)
    high:SetClipsChildren(true)
    local over = newBar(high)

    local s, c = partyList.SHIELD, partyList.HEAL
    shield:SetStatusBarColor(s[1], s[2], s[3])
    over:SetStatusBarColor(s[1], s[2], s[3])
    heal:SetStatusBarColor(c[1], c[2], c[3], c[4])
    gauge.shield, gauge.heal, gauge.over, gauge.high = shield, heal, over, high
end

local function fitShields(gauge, wide, tall)
    local rise = xiv.TargetBar.snap(gauge, gauge.h + partyList.BAR.over)
    gauge.shield:SetSize(wide, tall)
    gauge.heal:SetSize(wide, tall)
    gauge.high:SetSize(wide, tall)
    gauge.high:SetPoint("TOPLEFT", gauge.fill, "TOPLEFT", 0, rise)
    gauge.over:SetSize(wide, tall)
    gauge.over:SetPoint("TOPLEFT", gauge.fill:GetStatusBarTexture(), "TOPRIGHT", -wide, rise)
end

local function fitGauge(gauge, p)
    if gauge.fitted == p then
        return
    end
    gauge.fitted = p
    local TB, O, box = xiv.TargetBar, partyList.ORIGIN, gauge.box
    TB.fitGauge(gauge, box.w, box.h, p)

    local frame, foot, line = gauge.frame, gauge.foot, gauge.line
    frame:SetPoint("TOPLEFT", gauge.row, "TOPLEFT", TB.snap(gauge, O.x + box.x), -TB.snap(gauge, O.y + box.y))
    foot:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", line, line)
    foot:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -line, line)
    foot:SetHeight(math.max(line, TB.snap(gauge, partyList.BAR.foot)))
    if gauge.shield then
        fitShields(gauge, gauge.w - 2 * line, gauge.h - 2 * line)
    end
end

local function paintGauge(gauge, palette)
    local shade = palette.shade
    for i, texture in ipairs(gauge.shades) do
        texture:SetVertexColor(shade[1], shade[2], shade[3], partyList.SHADE[i][2])
    end
    local track, fill, foot, outline = palette.track, palette.fill, palette.foot, palette.outline
    gauge.track:SetVertexColor(track[1], track[2], track[3])
    gauge.fill:SetStatusBarColor(fill[1], fill[2], fill[3])
    gauge.foot:SetStatusBarColor(foot[1], foot[2], foot[3])
    for _, edge in pairs(gauge.edges) do
        edge:SetVertexColor(outline[1], outline[2], outline[3])
    end
end

local function setGauge(gauge, max, value, ease)
    gauge.fill:SetMinMaxValues(0, max)
    gauge.fill:SetValue(value, ease)
    gauge.foot:SetMinMaxValues(0, max)
    gauge.foot:SetValue(value, ease)
end

local function setShields(gauge, max, absorb, heal)
    gauge.shield:SetMinMaxValues(0, max)
    gauge.shield:SetValue(absorb)
    gauge.over:SetMinMaxValues(0, max)
    gauge.over:SetValue(absorb)
    gauge.heal:SetMinMaxValues(0, max)
    gauge.heal:SetValue(heal)
end

local function timerLook(core)
    local T = partyList.TIMER
    return { size = T.size, top = T.top, x = T.x, core = core, edge = core, shadow = 0, shadowAlpha = 0 }
end

partyList.OWN_LOOK = timerLook(partyList.OWN_TIMER)
partyList.OTHER_LOOK = timerLook(partyList.OTHER_TIMER)
partyList.LOOKS = { buff = partyList.OWN_LOOK, debuff = partyList.OTHER_LOOK }

local function initOwn(slot)
    xiv.TargetBar.initStatus(slot, "buff", partyList.OWN_LOOK, partyList.fit)
end

local function initOther(slot)
    xiv.TargetBar.initStatus(slot, "debuff", partyList.OTHER_LOOK, partyList.fit)
end

local function newSampleSlot(row, kind, fit)
    local slot = CreateFrame("Frame", nil, row.shelf)
    local icon, timer, _, cleanse = xiv.TargetBar.dressStatus(slot, kind, partyList.LOOKS[kind], fit)
    slot.icon, slot.timer, slot.cleanse, slot.fit = icon, timer, cleanse, fit
    slot:Hide()
    return slot
end

local function statusGap(fit)
    return xiv.TargetBar.snap(fit, partyList.STATUS.gap)
end

local function statusLayout(fit, index)
    local gap = statusGap(fit)
    return { elementSpacing = gap, lineSpacing = gap, groupSpacing = gap, layoutIndex = index }
end

local function newStatuses(row, unit)
    local S = partyList.STATUS
    local auras = CreateFrame("AuraContainer", "XIVForeverPartyStatuses" .. row.index, row.shelf, "CustomAuraContainerTemplate")
    auras:SetSize(1, 1)
    auras:SetPoint("TOPLEFT", row.shelf, "TOPLEFT", 0, 0)
    auras:SetFlowLayoutAnchorPoint("TOPLEFT")
    auras:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right, AnchorUtil.FlowDirection.Down)
    auras:SetUnit(unit)
    auras:AddAuraGroup("debuffs", partyList.HARMFUL, { maxFrameCount = S.max, initializeFrame = initOther,
        layout = statusLayout(partyList.fit, 1) })
    auras:AddAuraGroup("buffs", partyList.HELPFUL, { maxFrameCount = S.max, initializeFrame = initOwn,
        layout = statusLayout(partyList.fit, 2) })
    auras:SetEnabled(false)
    return auras
end

local function placeMarks(row, shift)
    local T, L, I = partyList.TILE, partyList.LEADER, partyList.ICON
    row.tile:ClearAllPoints()
    place(row.tile, "TOPLEFT", row, T.x + shift, T.y)
    row.tile:SetWidth(T.w - shift)
    row.leader:ClearAllPoints()
    place(row.leader, "TOPLEFT", row, L.x + shift, L.y)
    row.center:ClearAllPoints()
    if shift > 0 then
        local B = partyList.BESIDE
        row.center:SetSize(B.size, B.size)
        place(row.center, "CENTER", row, B.x, B.y)
        return
    end
    row.center:SetSize(partyList.CENTER_SIZE, partyList.CENTER_SIZE)
    place(row.center, "CENTER", row, I.x + I.size / 2, I.y + I.size / 2)
end

local function newMood(shelf)
    local mood = CreateFrame("Frame", nil, shelf, partyList.MOOD.template)
    mood:SetMouseClickEnabled(false)
    return mood
end

local function newRow(holder, index, name, fit)
    local R = partyList.ROW_SIZE
    local row
    if name then
        row = CreateFrame("Button", name, holder, "SecureUnitButtonTemplate")
        row:RegisterForClicks("AnyUp")
        row:SetAttribute("*type1", "target")
        row:SetAttribute("*type2", "togglemenu")
        row:SetScript("OnEnter", xiv.TargetBar.unitTip)
        row:SetScript("OnLeave", GameTooltip_Hide)
        row.xivPartyRow = true
    else
        row = CreateFrame("Frame", nil, holder)
    end
    row:SetSize(R.w, R.h)
    row.index = index
    local level = row:GetFrameLevel()

    local T = partyList.TILE
    local tile = CreateFrame("Frame", nil, row)
    tile:SetSize(T.w, T.h)
    tile:SetFrameLevel(level + 1)
    tile:EnableMouse(false)
    row.tile = tile

    local body = CreateFrame("Frame", nil, row)
    body:SetAllPoints(row)
    body:SetFrameLevel(level + 2)
    body:EnableMouse(false)
    body.row = row
    row.body = body

    local I = partyList.ICON
    local job = xiv.JobIcons.new(body, "ARTWORK", I.size, true)
    place(job, "TOPLEFT", row, I.x, I.y)
    row.job = job

    local B = partyList.BAR
    row.hp = newGauge(body, row, B)
    row.hp.trail = trails.new(row.hp.frame, row.hp.fill, row.hp.foot:GetFrameLevel() + 1, trails.LOOKS.party)
    addShields(row.hp)
    row.mp = newGauge(body, row, partyList.MP_BAR)
    row.cast = newGauge(body, row, partyList.CAST)
    row.cast.frame:Hide()
    paintGauge(row.cast, partyList.CAST_GAUGE)

    local words = CreateFrame("Frame", nil, body)
    words:SetAllPoints(row)
    words:SetFrameLevel(row.hp.frame:GetFrameLevel() + 4)
    row.words = words
    row.hp.high:SetFrameLevel(words:GetFrameLevel() + 1)

    local L = partyList.LEADER
    local leader = words:CreateTexture(nil, "OVERLAY", nil, 3)
    leader:SetAtlas(partyList.LEADER_ATLAS)
    leader:SetSize(L.size, L.size)
    leader:Hide()
    row.leader = leader

    local center = words:CreateTexture(nil, "OVERLAY", nil, 4)
    center:Hide()
    row.center = center
    placeMarks(row, 0)

    row.box = newGlyph(words)
    paintGlyph(row.box, partyList.BOX_TEXT)
    row.lv = newGlyph(words)
    row.digits = {}
    for i = 1, partyList.LINE.digits do
        row.digits[i] = newGlyph(words)
    end
    local A = xiv.Appearance
    row.name = G.new(words, partyList.NAME_FONT, partyList.NAME_SIZE, partyList.NAME_RINGS, A.TEXT)

    local size = partyList.NUMBER_SIZE
    row.health = G.new(words, partyList.DIGIT_FONT, size, partyList.NAME_RINGS, A.NUMBER)
    row.health.fs:SetJustifyH("RIGHT")
    placeText(row.health.fs, "RIGHT", row, B.w, partyList.NUMBER_BASE)
    row.power = G.new(words, partyList.DIGIT_FONT, size, partyList.NAME_RINGS, A.NUMBER)
    row.power.fs:SetJustifyH("RIGHT")
    placeText(row.power.fs, "RIGHT", row, partyList.MP_X + B.w, partyList.NUMBER_BASE)

    local D, cell, S = partyList.DOWN, partyList.DOWN_CELL, partyList.ATLAS_SIZE
    local down = words:CreateTexture(nil, "ARTWORK")
    down:SetTexture(partyList.ATLAS)
    down:SetTexCoord(cell[1] / S, (cell[1] + cell[3]) / S, cell[2] / S, (cell[2] + cell[4]) / S)
    down:SetSize(cell[3] * D.scale, cell[4] * D.scale)
    place(down, "TOPLEFT", row, D.x, D.y)
    row.down = down

    row.castText = G.new(words, partyList.NAME_FONT, partyList.NAME_SIZE, partyList.CAST_RINGS, A.TEXT)
    row.castText.fs:SetJustifyH("RIGHT")
    placeText(row.castText.fs, "RIGHT", row, partyList.CAST.textRight, partyList.CAST.textBase)
    G.paint(row.castText, partyList.CAST_TEXT)
    G.show(row.castText, false)

    local shelf = CreateFrame("Frame", nil, body)
    shelf:SetSize(1, 1)
    row.shelf = shelf
    if name then
        row.statuses = newStatuses(row, partyList.UNITS[index] or partyList.PET_UNITS[index - partyList.ROWS])
    end
    row.debuffSlot = newSampleSlot(row, "debuff", fit)
    row.debuffSlot.cleanse:Show()
    row.buffSlots = {}
    for i = 1, #partyList.SAMPLE_BUFFS do
        row.buffSlots[i] = newSampleSlot(row, "buff", fit)
    end

    row.unit = nil
    row.sample = nil
    row.state = nil
    row.dim = nil
    row.class = nil
    row.level = nil
    row.casting = false
    partyList.painted[#partyList.painted + 1] = row
    return row
end

local function layoutLine(row, level)
    local L = partyList.LINE
    local base = partyList.NAME_BASE
    local x = L.box
    if not row.pet then
        setGlyph(row.box, row, partyList.BOX_CELLS[row.index], "box", x, base + L.boxDrop)
    end
    showGlyph(row.box, not row.pet and not row.casting)
    x = x + glyphWidth(partyList.BOX_CELLS[1], "box") + L.lvGap
    setGlyph(row.lv, row, "lv", "lv", x, base + L.glyphDrop)
    x = x + glyphWidth("lv", "lv") + L.digitGap
    local advance = glyphWidth("d0", "digit")
    local count = #level
    for i = 1, L.digits do
        local glyph = row.digits[i]
        if i <= count then
            local name = partyList.DIGIT_CELLS[string.byte(level, i) - 47]
            setGlyph(glyph, row, name, "digit", x + (advance - glyphWidth(name, "digit")) * L.slack, base + L.glyphDrop)
            showGlyph(glyph, true)
            x = x + advance
        else
            showGlyph(glyph, false)
        end
    end
    placeText(row.name.fs, "LEFT", row, x + L.nameGap, base)
end

local function setLevel(row, level)
    local text = level > 0 and tostring(level) or ""
    if row.level == text then
        return
    end
    row.level = text
    layoutLine(row, text)
end

local function petIcon(file)
    local ring = xiv.JobIcons.RING_ICON
    if not file then
        return ring
    end
    local cached = partyList.petIcons[file]
    if not cached then
        cached = { file = ring.file, coords = ring.coords, art = { file = file, coords = partyList.PET_ART } }
        partyList.petIcons[file] = cached
    end
    return cached
end

local function setPetIcon(row, unit)
    local shown = xiv.setting("partyJob")
    if shown and xiv.setting("partyPetIcon") == partyList.PET_CHOCOBO then
        xiv.JobIcons.paint(row.job, xiv.JobIcons.CHOCOBO_ICON)
    elseif shown then
        xiv.JobIcons.paint(row.job, petIcon(row.sample and row.sample.icon), unit, nil, partyList.PET_PICTURE)
    end
    xiv.JobIcons.show(row.job, shown)
end

local function setJob(row, class, unit)
    row.jobClass, row.jobUnit = class, unit
    if row.pet then
        setPetIcon(row, unit)
        return
    end
    local icon = xiv.setting("partyJob") and xiv.JobIcons.of(class) or nil
    if icon then
        xiv.JobIcons.paint(row.job, icon, unit, class, xiv.setting("partyPortrait"))
    end
    xiv.JobIcons.show(row.job, icon ~= nil)
end

local function classLook(class)
    local look = partyList.looks[class]
    if look then
        return look
    end

    local core, edge, fill = xiv.Appearance.classTints(class)
    local G, foot = partyList.GAUGE, partyList.FOOT
    look = {
        text = { core = core, halo = partyList.TEXT.halo, edge = edge },
        gauge = { shade = G.shade, outline = G.outline, track = G.track, fill = fill,
            foot = { fill[1] * foot, fill[2] * foot, fill[3] * foot } },
    }
    partyList.looks[class] = look
    return look
end

local function plusClass(class)
    if xiv.setting("partyColors") ~= partyList.PLUS or class == nil or RAID_CLASS_COLORS[class] == nil then
        return nil
    end
    return class
end

local function paint(row, dim, class)
    if row.dim == dim and row.class == class then
        return
    end
    row.dim, row.class = dim, class
    local text, gauge = partyList.TEXT, partyList.GAUGE
    if dim then
        text, gauge = partyList.DIM_TEXT, partyList.DIM_GAUGE
    elseif class then
        local look = classLook(class)
        text, gauge = look.text, look.gauge
    end
    G.paint(row.name, text)
    G.paint(row.health, text)
    G.paint(row.power, text)
    paintGlyph(row.lv, text)
    for _, glyph in ipairs(row.digits) do
        paintGlyph(glyph, text)
    end
    paintGauge(row.hp, gauge)
    paintGauge(row.mp, dim and partyList.DIM_GAUGE or partyList.GAUGE)
    xiv.JobIcons.desaturate(row.job, dim)
end

local function showCast(row, on)
    row.casting = on
    row.cast.frame:SetShown(on)
    G.show(row.castText, on)
    G.show(row.name, not on)
    showGlyph(row.box, not on and not row.pet)
    showGlyph(row.lv, not on)
    local count = #row.level
    for i, glyph in ipairs(row.digits) do
        showGlyph(glyph, not on and i <= count)
    end
end

local function setCenter(row, atlas)
    if atlas then
        row.center:SetAtlas(atlas)
        row.center:Show()
    else
        row.center:Hide()
    end
end

local function readName(row)
    local first, last = UnitName(row.unit)
    if type(last) == "string" and last ~= "" then
        G.set(row.name, first .. " " .. last)
    else
        G.set(row.name, first)
    end
end

local function readState(row)
    local unit = row.unit
    local class = nil
    if not row.pet then
        local _, token = UnitClass(unit)
        if not xiv.isSecret(token) then
            class = token
        end
    end
    paint(row, UnitIsDeadOrGhost(unit) or not UnitIsConnected(unit), plusClass(class))
end

local function rangeAlpha()
    return (100 - xiv.setting("partyRange")) / 100
end

local function readRange(row)
    local unit = row.unit
    if unit == "pet" or UnitIsUnit(unit, "player") then
        row.body:SetAlpha(1)
        return
    end
    local near, checked = UnitInRange(unit)
    if row.pet and not xiv.isSecret(checked) and not checked then
        row.body:SetAlpha(1)
        return
    end
    row.body:SetAlphaFromBoolean(near, 1, rangeAlpha())
end

local function readHealth(row)
    local unit = row.unit
    local max = UnitHealthMax(unit)
    local health = UnitHealth(unit)
    local absorb = UnitGetTotalAbsorbs(unit)
    if type(absorb) == "nil" then
        absorb = 0
    end
    local heal = UnitGetIncomingHeals(unit)
    if type(heal) == "nil" then
        heal = 0
    end
    setGauge(row.hp, max, health, IMMEDIATE)
    setShields(row.hp, max, absorb, heal)
    row.down:SetAlpha(UnitHealthPercent(unit, false, xiv.TargetBar.missing))
    if xiv.setting("partyHealth") == partyList.PERCENT then
        setPercent(row.health, UnitHealthPercent(unit, true, CurveConstants.ScaleTo100))
    else
        setNumber(row.health, health)
    end
    return max, health
end

local function moveHealth(row)
    local max, health = readHealth(row)
    trails.move(row.hp.trail, max, health)
end

local function resetHealth(row)
    local _, health = readHealth(row)
    trails.reset(row.hp.trail, health)
end

local function readPower(row)
    local unit = row.unit
    local power = UnitPower(unit)
    setGauge(row.mp, UnitPowerMax(unit), power, EASE)
    setNumber(row.power, power)
end

local function showPower(row, mana)
    local which = xiv.setting("partyPower")
    local on = (which == "all" or (which == "mana" and mana)) and (not row.pet or xiv.setting("partyPetPower"))
    row.mp.frame:SetShown(on)
    G.show(row.power, on)
end

local function readPowerType(row)
    local kind = UnitPowerType(row.unit)
    showPower(row, xiv.isSecret(kind) or kind == partyList.MANA)
    readPower(row)
end

local function castsShown(row)
    return xiv.setting(row.pet and "partyPetCasts" or "partyCasts")
end

local function readCast(row)
    if not castsShown(row) then
        showCast(row, false)
        return
    end
    local unit = row.unit
    local name = UnitCastingInfo(unit)
    local channel = false
    if type(name) == "nil" then
        name = UnitChannelInfo(unit)
        channel = true
    end
    if type(name) == "nil" then
        showCast(row, false)
        return
    end
    local duration = channel and UnitChannelDuration(unit) or UnitCastingDuration(unit)
    local direction = Enum.StatusBarTimerDirection
    local immediate = Enum.StatusBarInterpolation.Immediate
    local way = channel and direction.RemainingTime or direction.ElapsedTime
    row.cast.fill:SetTimerDuration(duration, immediate, way)
    row.cast.foot:SetTimerDuration(duration, immediate, way)
    G.set(row.castText, name)
    showCast(row, true)
end

local function readCenter(row)
    local unit = row.unit
    local ready = xiv.ask(GetReadyCheckStatus, unit)
    local atlas = ready and partyList.READY[ready]
    if not atlas and xiv.ask(C_IncomingSummon.HasIncomingSummon, unit) then
        local status = xiv.ask(C_IncomingSummon.IncomingSummonStatus, unit)
        atlas = status and partyList.SUMMON[status]
    end
    if not atlas and xiv.ask(UnitHasIncomingResurrection, unit) then
        atlas = partyList.REZ
    end
    setCenter(row, atlas)
end

local function readLeader(row)
    row.leader:SetShown(xiv.ask(UnitIsGroupLeader, row.unit) == true)
end

local function readUnit(row)
    local unit = row.unit
    local _, class = UnitClass(unit)
    setJob(row, class, unit)
    setLevel(row, UnitLevel(unit))
    readName(row)
    readState(row)
    readRange(row)
    resetHealth(row)
    readPowerType(row)
    readCast(row)
    readCenter(row)
    readLeader(row)
    if row.mood then
        row.mood:UpdateHappiness()
    end
end

local function readPortrait(row)
    setJob(row, row.jobClass, row.unit)
end

partyList.HANDLERS = {}
for _, event in ipairs(partyList.HEALTH_EVENTS) do
    partyList.HANDLERS[event] = readHealth
end
partyList.HANDLERS.UNIT_HEALTH = moveHealth
partyList.HANDLERS.UNIT_MAXHEALTH = resetHealth
for _, event in ipairs(partyList.POWER_EVENTS) do
    partyList.HANDLERS[event] = readPower
end
partyList.HANDLERS.UNIT_DISPLAYPOWER = readPowerType
for _, event in ipairs(partyList.STATE_EVENTS) do
    partyList.HANDLERS[event] = function(row)
        readState(row)
        readHealth(row)
    end
end
partyList.HANDLERS.UNIT_CONNECTION = function(row)
    readState(row)
    readHealth(row)
    readPortrait(row)
end
for event in pairs(xiv.TargetBar.CAST_EVENTS) do
    partyList.HANDLERS[event] = readCast
end
partyList.HANDLERS.UNIT_NAME_UPDATE = function(row)
    readName(row)
    local _, class = UnitClass(row.unit)
    setJob(row, class, row.unit)
    readState(row)
end
partyList.HANDLERS.UNIT_PORTRAIT_UPDATE = readPortrait
partyList.HANDLERS.UNIT_MODEL_CHANGED = readPortrait
partyList.HANDLERS.UNIT_LEVEL = function(row)
    setLevel(row, UnitLevel(row.unit))
end
partyList.HANDLERS.UNIT_IN_RANGE_UPDATE = readRange

local function onRowEvent(body, event)
    local row = body.row
    if row.level == nil then
        readUnit(row)
        return
    end
    partyList.HANDLERS[event](row)
end

local function hideSampleSlots(row)
    row.debuffSlot:Hide()
    for _, slot in ipairs(row.buffSlots) do
        slot:Hide()
    end
end

local function bindUnit(row, unit)
    row.unit = unit
    row.sample = nil
    row.state = nil
    row:SetAttribute("unit", unit)
    row.body:UnregisterAllEvents()
    hideSampleSlots(row)
    if not unit then
        row.statuses:SetEnabled(false)
        return
    end
    for event in pairs(partyList.HANDLERS) do
        pcall(row.body.RegisterUnitEvent, row.body, event, unit)
    end
    row.statuses:SetUnit(unit)
    row.statuses:SetEnabled(true)
    if UnitExists(unit) then
        readUnit(row)
    end
end

local function bindSample(row, sample)
    bindUnit(row, nil)
    row.sample = sample
    row.state = partyList.STATES[1]
    setJob(row, sample.class)
    setLevel(row, UnitLevel("player"))
    G.set(row.name, sample.name)
    G.set(row.castText, sample.cast)
end

local function placeSlot(slot, row, column)
    local fit = slot.fit
    slot:ClearAllPoints()
    slot:SetPoint("TOPLEFT", row.shelf, "TOPLEFT", column * (fit.w + statusGap(fit)), 0)
    slot:Show()
end

local function statusesShow(group)
    local which = xiv.setting("partyStatuses")
    return which == "all" or which == group
end

local function sampleStatuses(row, state)
    hideSampleSlots(row)
    if state.dead or state.offline then
        return
    end
    local column = 0
    local sample = row.sample
    if state.dispel and statusesShow("debuffs") then
        local slot = row.debuffSlot
        slot.icon:SetTexture(sample.debuff)
        slot.timer:SetText("8")
        placeSlot(slot, row, column)
        column = column + 1
    end
    if not statusesShow("buffs") then
        return
    end
    for i = 1, math.min(xiv.setting("partyStatusMax"), #partyList.SAMPLE_BUFFS) do
        local buff, slot = partyList.SAMPLE_BUFFS[i], row.buffSlots[i]
        slot.icon:SetTexture(buff.icon)
        slot.timer:SetText(buff.timer)
        placeSlot(slot, row, column)
        column = column + 1
    end
end

local function showSample(row, state)
    row.state = state
    local sample = row.sample
    local max = sample.health
    local share = state.health or 1
    local health = math.floor(share * max + 0.5)
    paint(row, state.dead == true or state.offline == true, plusClass(sample.class))
    setGauge(row.hp, max, health, IMMEDIATE)
    trails.reset(row.hp.trail, health)
    setShields(row.hp, max, (state.shield or 0) * max, (state.heal or 0) * max)
    row.down:SetAlpha(health < max and 1 or 0)
    if xiv.setting("partyHealth") == partyList.PERCENT then
        setPercent(row.health, math.floor(share * 100 + 0.5))
    else
        setNumber(row.health, health)
    end
    local power = math.floor(sample.power * partyList.POWER_SHARE + 0.5)
    setGauge(row.mp, sample.power, power, EASE)
    setNumber(row.power, power)
    showPower(row, sample.mana)
    row.body:SetAlpha(state.far and rangeAlpha() or 1)
    row.leader:SetShown(state.leader == true)
    local atlas = nil
    if state.ready then
        atlas = partyList.READY[state.ready]
    elseif state.summon then
        atlas = partyList.SUMMON[state.summon]
    elseif state.rez then
        atlas = partyList.REZ
    end
    setCenter(row, atlas)
    local casting = state.casting == true and castsShown(row)
    showCast(row, casting)
    if casting then
        row.cast.fill:SetMinMaxValues(0, 1)
        row.cast.foot:SetMinMaxValues(0, 1)
    end
    sampleStatuses(row, state)
end

function partyList.stateFor(index, phase)
    local states = partyList.STATES
    return states[(phase + (index - 2) * partyList.STATE_STRIDE) % #states + 1]
end

local function tick()
    local rows = partyList.rows
    local since = GetTime() - partyList.started
    local phase = math.floor(since / partyList.STATE_TIME)
    if phase ~= partyList.phase then
        partyList.phase = phase
        for index = 2, partyList.ROWS do
            showSample(rows[index], partyList.stateFor(index, phase))
        end
    end
    local progress = (since % partyList.CAST_TIME) / partyList.CAST_TIME
    for index = 2, partyList.ROWS do
        local row = rows[index]
        if row.casting then
            row.cast.fill:SetValue(progress)
            row.cast.foot:SetValue(progress)
        end
    end
end

local function rowOffset(index)
    if xiv.setting("partyGrow") == partyList.UP then
        return (partyList.ROWS - index) * xiv.setting("partySpacing")
    end
    return (index - 1) * xiv.setting("partySpacing")
end

local function iconShift(grid)
    if xiv.setting("partyJob") then
        return 0
    end
    return xiv.TargetBar.snap(grid, -partyList.ICON.x)
end

local function slotY(grid, slot)
    return -xiv.TargetBar.snap(grid, rowOffset(slot))
end

local function dressRows(rows, shift, grid)
    for _, row in ipairs(rows) do
        fitGauge(row.hp, grid.p)
        fitGauge(row.mp, grid.p)
        fitGauge(row.cast, grid.p)
        row:SetHitRectInsets(shift, 0, 0, 0)
        placeMarks(row, shift)
    end
end

local function placeRows(rows, parent, grid)
    local shift = iconShift(grid)
    local slot = 0
    for _, row in ipairs(rows) do
        if row:IsShown() then
            slot = slot + 1
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", parent, "TOPLEFT", -shift, slotY(grid, slot))
        end
    end
    dressRows(rows, shift, grid)
end

local function placeShelf(row, grid, scale, lead)
    local S, O, snap = partyList.STATUS, partyList.ORIGIN, xiv.TargetBar.snap
    row.shelf:SetScale(scale)
    row.shelf:ClearAllPoints()
    row.shelf:SetPoint("TOPLEFT", row, "TOPLEFT", snap(grid, O.x + S.x) / scale + lead, -snap(grid, O.y + S.y) / scale)
end

local function placeMood(row, fit, grid, scale)
    local M, gap = partyList.MOOD, statusGap(fit)
    row.mood:SetSize(fit.w, fit.w * M.ratio)
    row.mood:ClearAllPoints()
    row.mood:SetPoint("TOPRIGHT", row.shelf, "TOPLEFT", -gap, M.y)
    local _, class = UnitClass("player")
    placeShelf(row, grid, scale, class == M.class and fit.w + gap or 0)
end

local function filterStatuses(auras, fit)
    local max = xiv.setting("partyStatusMax")
    local harmful = partyList.HARMFUL
    if xiv.setting("partyDispellable") then
        harmful = partyList.DISPELLABLE
    end
    auras:SetAuraGroupFilterString("debuffs", harmful)
    auras:SetAuraGroupMaxFrameCount("debuffs", max)
    auras:SetAuraGroupMaxFrameCount("buffs", max)
    auras:SetAuraGroupEnabled("debuffs", statusesShow("debuffs"))
    auras:SetAuraGroupEnabled("buffs", statusesShow("buffs"))
    auras:SetFlowLayoutMaximumLineSize(2 * max * (fit.w + statusGap(fit)))
end

local function fitStatuses()
    local fit, rows = partyList.fit, partyList.rows
    local scale = xiv.setting("partyStatusSize") / 100
    for _, row in ipairs(rows) do
        placeShelf(row, partyList.grid, scale, 0)
    end
    if xiv.TargetBar.fitTo(fit, rows[1].shelf) then
        for _, row in ipairs(rows) do
            row.statuses:SetAuraGroupLayout("debuffs", statusLayout(fit, 1))
            row.statuses:SetAuraGroupLayout("buffs", statusLayout(fit, 2))
        end
        xiv.TargetBar.restyleStatuses()
    end
    placeMood(rows[partyList.ROWS + 1], fit, partyList.grid, scale)
    for _, row in ipairs(rows) do
        filterStatuses(row.statuses, fit)
    end
end

function partyList.petCount()
    local mode = xiv.setting("partyPets")
    if mode == partyList.PETS_ALL then
        return #partyList.PET_UNITS
    end
    if mode == partyList.PETS_MINE then
        return 1
    end
    return 0
end

local function watchSelf(row, hide)
    if hide then
        RegisterStateDriver(row, "visibility", partyList.SELF_SOLO)
        return
    end
    UnregisterStateDriver(row, "visibility")
    row:Show()
end

local function restyleRows()
    for _, row in ipairs(partyList.rows) do
        if row.unit then
            if UnitExists(row.unit) then
                readUnit(row)
            end
        elseif row.sample then
            showSample(row, row.state)
        end
    end
end

local holder = CreateFrame("Frame", "XIVForeverPartyList", UIParent)
xiv.Layout.add("party", holder)
holder:SetFrameStrata("LOW")
holder:Hide()
partyList.holder = holder

local placer = CreateFrame("Frame", nil, holder, "SecureHandlerBaseTemplate")
placer:SetAttribute("xiv-place", partyList.PLACE)
placer:SetAttribute("xiv-rows", partyList.ROWS + #partyList.PET_UNITS)
partyList.placer = placer

for index = 1, partyList.ROWS + #partyList.PET_UNITS do
    local row = newRow(holder, index, "XIVForeverPartyRow" .. index, partyList.fit)
    row.pet = index > partyList.ROWS
    if row.pet then
        row:Hide()
    end
    if index == partyList.ROWS + 1 then
        row.mood = newMood(row.shelf)
    end
    row.body:SetScript("OnEvent", onRowEvent)
    partyList.rows[index] = row
    placer:SetFrameRef("xiv-row-" .. index, row)
    SecureHandlerWrapScript(row, "OnShow", placer, partyList.PLACE_WRAP)
    SecureHandlerWrapScript(row, "OnHide", placer, partyList.PLACE_WRAP)
end

local function placeLive(grid)
    local shift = iconShift(grid)
    placer:SetAttribute("xiv-x", -shift)
    for slot = 1, #partyList.rows do
        placer:SetAttribute("xiv-y-" .. slot, slotY(grid, slot))
    end
    dressRows(partyList.rows, shift, grid)
    placer:Execute(partyList.PLACE_RUN)
end

function partyList.layout()
    if InCombatLockdown() then
        partyList.layoutPending = true
        return
    end
    partyList.layoutPending = false
    local k = xiv.Layout.scale("party")
    holder:SetScale(k)
    holder:SetSize(partyList.ROW_SIZE.w, (partyList.ROWS - 1) * xiv.setting("partySpacing") + partyList.ROW_SIZE.h)
    xiv.Layout.anchor(holder, "party", k)
    xiv.Layout.align(holder, "LEFT")
    holder:SetAlpha((100 - xiv.setting("partyAlpha")) / 100)

    xiv.TargetBar.fitTo(partyList.grid, holder)
    placeLive(partyList.grid)
    fitStatuses()
    if partyList.live then
        watchSelf(partyList.rows[1], xiv.setting("partyHideSolo"))
    end
    restyleRows()
end

function partyList.shows()
    return xiv.setting("partyList") == "ffxiv"
end

xiv.Layout.obstruct(holder, partyList.shows)

function partyList.skipsPets()
    return partyList.shows() and partyList.petCount() > 0 and xiv.setting("partyPetSkip")
end

local function holdDaylight(want)
    local api = xiv.daylight()
    if not api or type(api.For) ~= "function" then
        return
    end
    local held = partyList.standIn
    if want and not held then
        partyList.standIn = xiv.ask(api.For(xiv.NAME).StandIn, "party")
    elseif held and not want then
        partyList.standIn = nil
        pcall(api.Off, held)
    end
end

local veil = CreateFrame("Frame", nil, UIParent)
veil:Hide()
partyList.veil = veil

function partyList.veilGame(on)
    partyList.veilWanted = on
    if InCombatLockdown() then
        partyList.veilPending = true
        return
    end
    partyList.veilPending = false
    for _, name in ipairs(partyList.GAME_FRAMES) do
        local frame = rawget(_G, name)
        if type(frame) == "table" then
            if on and frame:GetParent() ~= veil then
                frame:SetParent(veil)
            elseif not on and frame:GetParent() == veil then
                frame:SetParent(UIParent)
            end
        end
    end
end

local function ownEntries()
    local list = {}
    for _, row in ipairs(partyList.rows) do
        list[#list + 1] = { frame = row.tile, unit = row.unit }
    end
    return list
end

local function bindPets()
    local count = partyList.petCount()
    if count == partyList.petsBound then
        return false
    end
    partyList.petsBound = count
    for k, unit in ipairs(partyList.PET_UNITS) do
        local row = partyList.rows[partyList.ROWS + k]
        if k <= count then
            bindUnit(row, unit)
            RegisterUnitWatch(row)
        else
            UnregisterUnitWatch(row)
            bindUnit(row, nil)
            row:Hide()
        end
    end
    return true
end

local function selectPets()
    local skip = partyList.skipsPets()
    if skip == partyList.skipping then
        return false
    end
    partyList.skipping = skip
    local click = not skip and "target" or nil
    for k = 1, #partyList.PET_UNITS do
        partyList.rows[partyList.ROWS + k]:SetAttribute("*type1", click)
    end
    return true
end

function partyList.takesPet()
    return partyList.live and partyList.petsBound > 0
end

function partyList.lists(unit)
    for k = 1, partyList.petsBound do
        local listed = partyList.PET_UNITS[k]
        if unit == listed or xiv.ask(UnitIsUnit, unit, listed) then
            return true
        end
    end
    return false
end

local function bindLive()
    for index = 1, partyList.ROWS do
        local row = partyList.rows[index]
        bindUnit(row, partyList.UNITS[index])
        if index > 1 then
            RegisterUnitWatch(row)
        end
    end
    bindPets()
    partyList.live = true
    partyList.layout()
    holder:Show()
    xiv.Party.own = ownEntries()
end

local function unbindLive()
    for index, row in ipairs(partyList.rows) do
        if index > 1 then
            UnregisterUnitWatch(row)
        else
            UnregisterStateDriver(row, "visibility")
        end
        bindUnit(row, nil)
        row:Hide()
    end
    partyList.live = false
    partyList.petsBound = 0
    holder:Hide()
    xiv.Party.own = nil
end

local function applyLive()
    local on = partyList.shows()
    holdDaylight(on)
    partyList.veilGame(on and partyList.standIn == nil)
    if partyList.testing then
        return
    end
    local skipped = selectPets()
    if on and partyList.live then
        local changed = bindPets()
        partyList.layout()
        if not changed and not skipped then
            return
        end
        xiv.Party.own = ownEntries()
    elseif on then
        bindLive()
    elseif partyList.live then
        unbindLive()
    else
        return
    end
    xiv.ParameterBar.placePet()
    xiv.PartyNav.refresh()
    xiv.Party.update()
end

function partyList.refresh()
    if InCombatLockdown() then
        partyList.refreshPending = true
        return
    end
    partyList.refreshPending = false
    applyLive()
end

function partyList.changed()
    for _, row in ipairs(partyList.rows) do
        setJob(row, row.jobClass, row.jobUnit)
    end
    partyList.refresh()
end

local function samplesForParty()
    local list = {}
    local skip = partyList.skipsPets()
    for index, row in ipairs(partyList.rows) do
        if row:IsShown() and not (row.pet and skip) then
            list[#list + 1] = { frame = row.tile, unit = row.unit, sample = row.sample and index or nil }
        end
    end
    return list
end

local function samplePet()
    local pet = partyList.rows[partyList.ROWS + 1]
    if partyList.petCount() == 0 then
        bindUnit(pet, nil)
        pet:Hide()
        return
    end
    bindSample(pet, partyList.SAMPLE_PET)
    showSample(pet, partyList.STATES[1])
    pet:Show()
end

local function applyTest(on)
    partyList.testing = on
    local rows = partyList.rows
    if on then
        if partyList.live then
            unbindLive()
        end
        bindUnit(rows[1], "player")
        rows[1]:Show()
        for index = 2, partyList.ROWS do
            bindSample(rows[index], partyList.SAMPLES[index - 1])
            rows[index]:Show()
        end
        samplePet()
        partyList.started = GetTime()
        partyList.phase = nil
        partyList.layout()
        holder:Show()
        tick()
        holder:SetScript("OnUpdate", tick)
        xiv.Party.samples = samplesForParty()
    else
        holder:SetScript("OnUpdate", nil)
        holder:Hide()
        for _, row in ipairs(rows) do
            bindUnit(row, nil)
            if row.pet then
                row:Hide()
            end
        end
        xiv.Party.samples = nil
        partyList.live = false
        applyLive()
        xiv.ParameterBar.placePet()
    end
    xiv.PartyNav.refresh()
    xiv.Party.update()
end

function partyList.toggleTest()
    local on = not partyList.testWanted
    partyList.testWanted = on
    if InCombatLockdown() then
        partyList.testPending = true
        xiv.say(on and tr("the party list test starts after combat.") or tr("the party list test stops after combat."))
        return
    end
    applyTest(on)
    if on then
        xiv.say(tr("party list test on: you and four sample members. Type /xiv test party again to stop."))
    else
        xiv.say(tr("party list test off."))
    end
end

function partyList.preview()
    if partyList.testing and not InCombatLockdown() then
        samplePet()
        xiv.Party.samples = samplesForParty()
    end
    partyList.layout()
    if InCombatLockdown() or partyList.testWanted or IsInGroup() or not partyList.shows() then
        return
    end
    partyList.previewUntil = GetTime() + partyList.PREVIEW
    if not partyList.testing then
        applyTest(true)
    end
    C_Timer.After(partyList.PREVIEW, function()
        if GetTime() >= partyList.previewUntil and partyList.testing and not partyList.testWanted and not InCombatLockdown() then
            applyTest(false)
        end
    end)
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    local panel = { root = root, fit = xiv.TargetBar.newFit(), grid = xiv.TargetBar.newFit(), rows = {} }
    for index = 1, partyList.ROWS + 1 do
        panel.rows[index] = newRow(root, index, nil, panel.fit)
    end
    panel.pet = panel.rows[partyList.ROWS + 1]
    panel.pet.pet = true

    local P = partyList.PANEL
    panel.hard = xiv.Party.newMark(panel.rows[P.hard].tile, "hard")
    panel.soft = xiv.Party.newMark(panel.rows[P.soft].tile, "soft")
    return panel
end

local function selfSample()
    local _, class = UnitClass("player")
    local P = partyList.PANEL
    return { name = UnitName("player"), class = class, health = P.health, power = P.power,
        mana = UnitPowerType("player") == partyList.MANA, cast = "", unit = "player" }
end

local function drawPanel(panel)
    local P, level = partyList.PANEL, UnitLevel("player")
    for index, row in ipairs(panel.rows) do
        local sample = row.pet and partyList.SAMPLE_PET or partyList.SAMPLES[index - 1] or selfSample()
        row.sample = sample
        setJob(row, sample.class, sample.unit)
        setLevel(row, level)
        G.set(row.name, sample.name)
        G.set(row.castText, sample.cast)
        showSample(row, partyList.PANEL_STATES[index] or partyList.STATES[1])
        row.cast.fill:SetValue(P.castFill)
        row.cast.foot:SetValue(P.castFill)
    end

    local marks = xiv.setting("partyTarget")
    panel.hard:SetShown(marks)
    panel.soft:SetShown(marks)
end

local function panelSize()
    local P, S = partyList.PANEL, partyList.STATUS
    local shift = 0
    if not xiv.setting("partyJob") then
        shift = -partyList.ICON.x
    end
    local width = partyList.ROW_SIZE.w
    if xiv.setting("partyStatuses") ~= "none" then
        local reach = P.columns * (xiv.TargetBar.SLOT.w + S.gap) * xiv.setting("partyStatusSize") / 100
        width = math.max(width, partyList.ORIGIN.x + S.x + reach)
    end
    width = width - shift
    local rows = partyList.ROWS
    if partyList.petCount() > 0 then
        rows = rows + 1
    end
    return width, (rows - 1) * xiv.setting("partySpacing") + P.h
end

function partyList.sample(stage)
    local panel = partyList.panel
    if not panel then
        panel = newPanel(stage)
        partyList.panel = panel
    end
    panel.pet:SetShown(partyList.petCount() > 0)

    local P = partyList.PANEL
    local unit = holder:GetEffectiveScale() / stage:GetEffectiveScale()
    local width, height = panelSize()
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
    xiv.Layout.align(root, "LEFT")

    local TB = xiv.TargetBar
    TB.fitTo(panel.grid, root)
    placeRows(panel.rows, root, panel.grid)
    local scale = xiv.setting("partyStatusSize") / 100
    for _, row in ipairs(panel.rows) do
        placeShelf(row, panel.grid, scale, 0)
    end
    if TB.fitTo(panel.fit, panel.rows[1].shelf) then
        TB.restyleStatuses()
    end
    drawPanel(panel)
    return root, zoom
end

local function refreshLive(fn)
    for _, row in ipairs(partyList.rows) do
        if row.unit then
            fn(row)
        end
    end
end

xiv.on("READY_CHECK", function()
    refreshLive(readCenter)
end)

xiv.on("READY_CHECK_CONFIRM", function()
    refreshLive(readCenter)
end)

xiv.on("READY_CHECK_FINISHED", function()
    refreshLive(readCenter)
end)

xiv.on("INCOMING_SUMMON_CHANGED", function()
    refreshLive(readCenter)
end)

xiv.on("INCOMING_RESURRECT_CHANGED", function()
    refreshLive(readCenter)
end)

xiv.on("PARTY_LEADER_CHANGED", function()
    refreshLive(readLeader)
end)

xiv.on("GROUP_ROSTER_UPDATE", function()
    if not partyList.live then
        refreshLive(readLeader)
        return
    end
    for _, row in ipairs(partyList.rows) do
        if row.unit and UnitExists(row.unit) then
            readUnit(row)
            row.statuses:UpdateAllAuras()
        end
    end
end)

xiv.on("UNIT_PET", function(_, owner)
    local unit = owner == "player" and "pet" or string.gsub(owner, "^party", "partypet")
    for k = 1, partyList.petsBound do
        local row = partyList.rows[partyList.ROWS + k]
        if row.unit == unit and UnitExists(unit) then
            readUnit(row)
            row.statuses:UpdateAllAuras()
        end
    end
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if partyList.testPending or (partyList.testing and not partyList.testWanted) then
        partyList.testPending = false
        if partyList.testWanted ~= partyList.testing then
            applyTest(partyList.testWanted)
        end
    end
    if partyList.layoutPending then
        partyList.layout()
    end
    if partyList.veilPending then
        partyList.veilGame(partyList.veilWanted)
    end
    if partyList.refreshPending then
        partyList.refresh()
    end
end)

local function repaint()
    partyList.looks = {}
    for _, row in ipairs(partyList.painted) do
        local dim, class = row.dim, row.class
        if dim ~= nil then
            row.dim = nil
            paint(row, dim, class)
        end
    end
end

xiv.Appearance.watch(repaint)

xiv.on("PLAYER_ENTERING_WORLD", function()
    partyList.layout()
    partyList.refresh()
end)
xiv.on("UI_SCALE_CHANGED", partyList.layout)
xiv.on("DISPLAY_SIZE_CHANGED", partyList.layout)
