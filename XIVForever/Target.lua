local _, xiv = ...

local tr = xiv.text

local arrow = {}
xiv.Arrow = arrow

arrow.ATLAS = xiv.MEDIA .. "Textures\\TargetCursor"
arrow.ATLAS_WIDTH = 1024
arrow.ATLAS_HEIGHT = 512
arrow.PARTS = {
    arrowGlow = { 209.5, 3, 132, 216 },
    arrowEdge = { 353.5, 3, 132, 216 },
    focusGlow = { 209.5, 247, 132, 156 },
    focusEdge = { 353.5, 247, 132, 156 },
    autoEdge = { 608.5, 144.5, 86, 86 },
    autoGlow = { 696.5, 144.5, 86, 86 },
    ringEdge = { 1.5, 1.5, 200, 200 },
    ringGlow = { 1.5, 205.5, 200, 200 },
}
arrow.ARROW_HEIGHT = 216
arrow.TIP_ROWS = { arrowEdge = 18, focusEdge = 20 }
arrow.COLORS = {
    party = { 0.53, 0.77, 1.05 },
    hostile = { 0.73, 0.47, 0.55 },
    neutral = { 0.75, 0.71, 0.45 },
    friendly = { 0.69, 0.89, 0.45 },
    claimed = { 0.68, 0.50, 0.90 },
    dead = { 0.40, 0.40, 0.40 },
    white = { 0.62, 0.62, 0.64 },
}
arrow.RING_BOOST = 1.24
arrow.CHOICES = {
    { value = "ffxiv", label = tr("By combat") },
    { value = "reaction", label = tr("By reaction") },
    { value = "white", label = tr("White") },
}
arrow.LIFT = 10
arrow.SLIDE_TIME = 0.15
arrow.FADE_TIME = 0.06
arrow.LEVEL_ABOVE = 50
arrow.AUTO_RISE = 8
arrow.AUTO_DEGREES = -180
arrow.AUTO_TURN = 0.48
arrow.AUTO_REST = 0.98
arrow.RING_DEGREES = -360
arrow.RING_TURN = 1.69
arrow.RING_ENTER_TIME = 0.12
arrow.RING_GLIDE_TIME = 0.12
arrow.RING_LEAVE_TIME = 0.18
arrow.RING_LEAVE_SCALE = 1.45
arrow.RING_FLASH = 0.9
arrow.RING_FLASH_TIME = 0.3
arrow.REACH = { yards = 20, least = 0.25, most = 4, still = 0.004, ease = 0.3 }
arrow.BANDS = {
    { yards = 10, items = { 17626, 17689, 10699 } },
    { yards = 15, items = { 1251, 4559 } },
    { yards = 20, items = { 21519, 10645, 1191, 4388 } },
    { yards = 25, items = { 13289 } },
    { yards = 30, items = { 17202, 7734, 835, 2091 } },
    { yards = 35, items = { 18904, 1399, 1402 } },
}
arrow.BAND_REACH = 3
arrow.BAND_BEYOND = 5
arrow.BAND_EVERY = 0.2
arrow.SETTLE_TIME = 0.1
arrow.AUTO_ATTACK = 6603
arrow.PARTY_SIZE = 4
arrow.PLATE = { w = 152, h = 65 }
arrow.PANEL = { pad = 16, zoom = 3, gap = 32 }
arrow.SAMPLE_CARDS = {
    { category = "engaged", fighting = true, targeted = true, hp = 0.62, letter = 1,
        glow = { ffxiv = "hostile", reaction = "hostile", white = "white" } },
    { category = "unengaged", fighting = true, targeted = false, hp = 1,
        glow = { ffxiv = "neutral", reaction = "hostile", white = "white" } },
}

arrow.attacking = false
arrow.repeating = false
arrow.panel = nil

local function setPart(texture, name)
    local part = arrow.PARTS[name]
    texture:SetTexture(arrow.ATLAS)
    texture:SetTexCoord(part[1] / arrow.ATLAS_WIDTH, (part[1] + part[3]) / arrow.ATLAS_WIDTH,
        part[2] / arrow.ATLAS_HEIGHT, (part[2] + part[4]) / arrow.ATLAS_HEIGHT)
end

local function layer(parent, name, sublevel, glow)
    local texture = parent:CreateTexture(nil, "OVERLAY", nil, sublevel)
    texture:SetAllPoints()
    setPart(texture, name)
    if glow then
        texture:SetBlendMode("ADD")
    end
    return texture
end

local function spin(texture, degrees, turn, rest)
    local group = texture:CreateAnimationGroup()
    group:SetLooping("REPEAT")
    local rotation = group:CreateAnimation("Rotation")
    rotation:SetDegrees(degrees)
    rotation:SetDuration(turn)
    rotation:SetOrder(1)
    if rest then
        local hold = group:CreateAnimation("Alpha")
        hold:SetFromAlpha(1)
        hold:SetToAlpha(1)
        hold:SetDuration(rest)
        hold:SetOrder(2)
    end
    return group
end

local function setGlow(first, second, color, boost)
    local r, g, b = color[1] * boost / 2, color[2] * boost / 2, color[3] * boost / 2
    first:SetVertexColor(r, g, b)
    second:SetVertexColor(r, g, b)
end

local function playTurns(turns, on)
    if not turns then
        return
    end
    for _, group in ipairs(turns) do
        if not on then
            group:Stop()
        elseif not group:IsPlaying() then
            group:Play()
        end
    end
end

local function plainNumbers(...)
    for i = 1, select("#", ...) do
        local value = select(i, ...)
        if type(value) ~= "number" or xiv.isSecret(value) then
            return false
        end
    end
    return true
end

local function newMarker(parent, glowPart, edgePart, unit, name)
    local m = { unit = unit, glowPart = glowPart, edgePart = edgePart, plate = nil, tip = nil, lift = 0, elapsed = 0 }
    local frame = CreateFrame("Frame", name, parent)
    frame:Hide()
    frame:EnableMouse(false)
    frame:SetIgnoreParentScale(true)
    m.frame = frame
    m.glow = layer(frame, glowPart, 1, true)
    m.glow2 = layer(frame, glowPart, 1, true)
    m.edge = layer(frame, edgePart, 2, false)
    return m
end

local function newRing(parent, unit, name)
    local ring = { unit = unit, state = "hidden", plate = nil, elapsed = 0, size = 1, reach = 1, placed = 1,
        yards = nil, aim = nil, bandWait = 0, color = arrow.COLORS.white }
    local frame = CreateFrame("Frame", name, parent)
    frame:Hide()
    frame:EnableMouse(false)
    frame:SetIgnoreParentScale(true)
    ring.frame = frame
    ring.glow = layer(frame, "ringGlow", 1, true)
    ring.glow2 = layer(frame, "ringGlow", 1, true)
    ring.edge = layer(frame, "ringEdge", 2, false)
    ring.flash = layer(frame, "ringGlow", 3, true)
    ring.flash:SetAlpha(0)
    ring.turns = {
        spin(ring.glow, arrow.RING_DEGREES, arrow.RING_TURN),
        spin(ring.glow2, arrow.RING_DEGREES, arrow.RING_TURN),
        spin(ring.edge, arrow.RING_DEGREES, arrow.RING_TURN),
        spin(ring.flash, arrow.RING_DEGREES, arrow.RING_TURN),
    }
    ring.helper = CreateFrame("Frame", nil, parent)
    ring.helper:SetSize(1, 1)
    ring.helper:EnableMouse(false)
    ring.helper:SetIgnoreParentScale(true)
    return ring
end

local function addSpinner(m)
    local spinner = CreateFrame("Frame", nil, m.frame)
    spinner:Hide()
    spinner:EnableMouse(false)
    m.spinner = spinner
    m.spinGlow = layer(spinner, "autoGlow", 3, true)
    m.spinGlow2 = layer(spinner, "autoGlow", 3, true)
    m.spinEdge = layer(spinner, "autoEdge", 4, false)
    m.spinTurns = {
        spin(m.spinGlow, arrow.AUTO_DEGREES, arrow.AUTO_TURN, arrow.AUTO_REST),
        spin(m.spinGlow2, arrow.AUTO_DEGREES, arrow.AUTO_TURN, arrow.AUTO_REST),
        spin(m.spinEdge, arrow.AUTO_DEGREES, arrow.AUTO_TURN, arrow.AUTO_REST),
    }
end

local target = newMarker(UIParent, "arrowGlow", "arrowEdge", "target", "XIVForeverTargetArrow")
target.slides = true
local focus = newMarker(UIParent, "focusGlow", "focusEdge", "focus", "XIVForeverFocusMarker")
focus.slides = true
local softEnemy = newRing(UIParent, "softenemy", "XIVForeverSoftEnemyRing")
local softFriend = newRing(UIParent, "softfriend", "XIVForeverSoftFriendRing")
local navPick = newRing(UIParent, "player", "XIVForeverNavPickRing")
navPick.scan = true
arrow.target = target
arrow.focus = focus
arrow.softEnemy = softEnemy
arrow.softFriend = softFriend
arrow.navPick = navPick
arrow.markers = { target, focus }
arrow.rings = { softEnemy, softFriend, navPick }
arrow.plateTokens = {}
arrow.frame = target.frame
addSpinner(target)

local function scale()
    return xiv.setting("arrowSize") / arrow.ARROW_HEIGHT
end

local function plateFor(unit)
    if not (C_NamePlate and C_NamePlate.GetNamePlateForUnit) then
        return nil
    end
    local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
    if not ok or type(plate) ~= "table" then
        return nil
    end
    if plate.IsForbidden and plate:IsForbidden() then
        return nil
    end
    return plate
end

local function tokenPlate(unit)
    for token in pairs(arrow.plateTokens) do
        if xiv.ask(UnitIsUnit, token, unit) == true then
            return plateFor(token)
        end
    end
    return nil
end

local function fitScale(frame, plate)
    local parent = plate:GetParent() or WorldFrame
    local value = parent:GetEffectiveScale()
    if plainNumbers(value) then
        frame:SetScale(value)
    end
end

local function inGroup(unit)
    if xiv.ask(UnitIsUnit, unit, "player") then
        return true
    end
    if xiv.ask(UnitInParty, unit) then
        return true
    end
    if xiv.ask(UnitInRaid, unit) then
        return true
    end
    return false
end

local function engaged(unit)
    if xiv.ask(UnitThreatSituation, "player", unit) then
        return true
    end
    if not IsInRaid() then
        for i = 1, arrow.PARTY_SIZE do
            local member = "party" .. i
            if UnitExists(member) and xiv.ask(UnitThreatSituation, member, unit) then
                return true
            end
        end
    end
    local victim = unit .. "target"
    if xiv.ask(UnitExists, victim) and inGroup(victim) then
        return true
    end
    return false
end

arrow.engaged = engaged

local function colorKey(unit)
    local mode = xiv.setting("arrowColor")
    if mode == "white" then
        return "white"
    end
    if xiv.ask(UnitIsDeadOrGhost, unit) then
        return "dead"
    end
    if inGroup(unit) then
        return "party"
    end
    local reaction = xiv.ask(UnitReaction, unit, "player")
    if xiv.ask(UnitCanAttack, "player", unit) then
        if mode == "ffxiv" then
            if xiv.ask(UnitIsTapDenied, unit) then
                return "claimed"
            end
            if engaged(unit) then
                return "hostile"
            end
            return "neutral"
        end
        if reaction == 4 and not xiv.ask(UnitAffectingCombat, unit) then
            return "neutral"
        end
        return "hostile"
    end
    if xiv.ask(UnitIsPlayer, unit) then
        return "party"
    end
    if type(reaction) == "number" and reaction <= 3 then
        return "hostile"
    end
    if reaction == 4 then
        return "neutral"
    end
    return "friendly"
end

local function colorOf(unit)
    return arrow.COLORS[colorKey(unit)]
end

local function raise()
    return xiv.setting("arrowHeight") - xiv.DEFAULTS.arrowHeight
end

local function place(m)
    m.frame:ClearAllPoints()
    if m.tip then
        m.frame:SetPoint("BOTTOM", m.tip, "CENTER", 0, m.lift + raise() - arrow.TIP_ROWS[m.edgePart] * scale())
        return
    end
    m.frame:SetPoint("BOTTOM", m.plate, "TOP", 0, xiv.setting("arrowHeight") + m.lift)
end

local function slideStep(m, elapsed)
    m.elapsed = m.elapsed + elapsed
    local progress = math.min(1, m.elapsed / arrow.SLIDE_TIME)
    local eased = 1 - (1 - progress) * (1 - progress)
    m.lift = arrow.LIFT * scale() * (1 - eased)
    m.frame:SetAlpha(math.min(1, m.elapsed / arrow.FADE_TIME))
    place(m)
    if progress >= 1 then
        m.frame:SetScript("OnUpdate", nil)
    end
end

for _, m in ipairs(arrow.markers) do
    m.step = function(_, elapsed)
        slideStep(m, elapsed)
    end
end

local function hide(m)
    m.frame:SetScript("OnUpdate", nil)
    m.frame:Hide()
    m.frame:ClearAllPoints()
    m.frame:SetParent(UIParent)
    m.plate = nil
    m.tip = nil
end

local function sizeMarker(m)
    local part = arrow.PARTS[m.edgePart]
    m.frame:SetSize(part[3] * scale(), part[4] * scale())
end

local function paint(m, color)
    setGlow(m.glow, m.glow2, color, 1)
    if m.spinGlow then
        setGlow(m.spinGlow, m.spinGlow2, color, 1)
    end
end

local function land(m, slide)
    if slide and m.slides and xiv.setting("arrowSlide") then
        m.elapsed = 0
        m.lift = arrow.LIFT * scale()
        m.frame:SetAlpha(0)
        place(m)
        m.frame:SetScript("OnUpdate", m.step)
        return
    end
    if not m.frame:GetScript("OnUpdate") then
        m.lift = 0
        m.frame:SetAlpha(1)
    end
    place(m)
end

local function show(m, slide)
    if not m.want() or not UnitExists(m.unit) then
        hide(m)
        return
    end
    local plate = plateFor(m.unit)
    if not plate then
        hide(m)
        return
    end
    if plate ~= m.plate then
        m.plate = plate
        m.frame:SetParent(plate)
        m.frame:SetFrameLevel(plate:GetFrameLevel() + arrow.LEVEL_ABOVE)
    end
    m.tip = xiv.Nameplates.tipFor(plate)
    fitScale(m.frame, plate)
    sizeMarker(m)
    paint(m, colorOf(m.unit))
    m.frame:Show()
    land(m, slide)
end

local function screenPoint(frame)
    local ok, x, y = pcall(frame.GetCenter, frame)
    if not ok or not plainNumbers(x, y) then
        return nil
    end
    local okScale, frameScale = pcall(frame.GetEffectiveScale, frame)
    if not okScale or not plainNumbers(frameScale) then
        return nil
    end
    local ratio = frameScale / UIParent:GetEffectiveScale()
    return x * ratio, y * ratio, ratio
end

local function easeOut(p)
    local rest = 1 - p
    return 1 - rest * rest * rest
end

local function lerp(a, b, t)
    return a + (b - a) * t
end

local function ringBase()
    return arrow.PARTS.ringEdge[3] * scale() * xiv.setting("ringScale") / 100
end

local function exactYards(unit)
    local py, px = UnitPosition("player")
    local uy, ux = UnitPosition(unit)
    if plainNumbers(py, px, uy, ux) then
        return math.sqrt((px - ux) ^ 2 + (py - uy) ^ 2), "position"
    end
    local squared, checked = UnitDistanceSquared(unit)
    if not xiv.isSecret(checked) and checked and plainNumbers(squared) then
        return math.sqrt(squared), "distance"
    end
    return nil, "none"
end

local function itemSays(items, unit)
    for _, item in ipairs(items) do
        local answer = C_Item.IsItemInRange(item, unit)
        if answer ~= nil and not xiv.isSecret(answer) then
            return answer
        end
    end
    return nil
end

local function bandYards(unit)
    if InCombatLockdown() then
        return nil
    end

    local below = nil
    for _, band in ipairs(arrow.BANDS) do
        local answer = itemSays(band.items, unit)
        local edge = band.yards + arrow.BAND_REACH
        if answer == true then
            return ((below or 0) + edge) / 2
        end
        if answer == false then
            below = edge
        end
    end
    return below and below + arrow.BAND_BEYOND
end

local function freshYards(unit)
    local yards, source = exactYards(unit)
    if yards then
        return yards, source
    end
    yards = bandYards(unit)
    return yards, yards and "range" or "none"
end

local function nearness(yards)
    if not yards then
        return 1
    end
    local R = arrow.REACH
    return math.max(R.least, math.min(R.most, R.yards / (yards + GetCameraZoom())))
end

local function track(ring, elapsed)
    local yards = exactYards(ring.unit)
    if yards then
        ring.yards, ring.aim = yards, nil
        return
    end
    ring.bandWait = ring.bandWait - elapsed
    if ring.bandWait <= 0 then
        ring.bandWait = arrow.BAND_EVERY
        ring.aim = bandYards(ring.unit) or ring.aim
    end
    if ring.aim then
        ring.yards = lerp(ring.yards or ring.aim, ring.aim, math.min(1, elapsed / arrow.REACH.ease))
    end
end

local function reading(unit)
    local yards, source = freshYards(unit)
    local who = xiv.ask(UnitIsPlayer, unit) and "player" or "npc"
    local side = xiv.ask(UnitCanAttack, "player", unit) and "enemy" or "friend"
    return string.format("%s %s %s, yards %s (%s), zoom %.1f, nearness %.2f", unit, who, side,
        yards and string.format("%.1f", yards) or "?", source, GetCameraZoom(), nearness(yards))
end

arrow.TRACE_EVERY = 0.5

local function trace(ring, elapsed)
    ring.traceWait = (ring.traceWait or 0) - elapsed
    if ring.traceWait > 0 then
        return
    end
    ring.traceWait = arrow.TRACE_EVERY
    xiv.Log.add("trace", reading(ring.unit))
end

function arrow.probe()
    local unit = (UnitExists("target") and "target") or (UnitExists("softenemy") and "softenemy") or "softfriend"
    if not UnitExists(unit) then
        return tr("no target or soft target")
    end
    return reading(unit)
end

local function placeRing(ring, dx, dy)
    local reach = ring.reach
    ring.frame:ClearAllPoints()
    ring.frame:SetPoint("CENTER", ring.plate, "BOTTOM", dx, dy - xiv.setting("ringDrop") * reach)
    local size = ringBase() * ring.size * reach
    ring.frame:SetSize(size, size)
    ring.placed = reach
end

local function tintRing(ring, color)
    ring.color = color
    setGlow(ring.glow, ring.glow2, color, arrow.RING_BOOST)
end

local function hideRing(ring)
    ring.frame:SetScript("OnUpdate", nil)
    ring.frame:Hide()
    ring.frame:ClearAllPoints()
    ring.frame:SetParent(UIParent)
    ring.helper:ClearAllPoints()
    ring.helper:SetParent(UIParent)
    ring.flash:SetAlpha(0)
    ring.state = "hidden"
    ring.plate = nil
    ring.from = nil
    playTurns(ring.turns, false)
end

local function attachRing(ring, plate)
    ring.plate = plate
    ring.frame:SetParent(plate)
    ring.frame:SetFrameLevel(plate:GetFrameLevel() + arrow.LEVEL_ABOVE)
    fitScale(ring.frame, plate)
    ring.yards, ring.aim, ring.bandWait = nil, nil, 0
    track(ring, 0)
    ring.reach = nearness(ring.yards)
end

local function arrive(ring)
    ring.state = "shown"
    ring.elapsed = 0
    ring.from = nil
    ring.size = 1
    ring.frame:SetAlpha(1)
    placeRing(ring, 0, 0)
end

local function ringStep(ring, elapsed)
    ring.elapsed = ring.elapsed + elapsed
    track(ring, elapsed)
    ring.reach = nearness(ring.yards)
    if arrow.tracing then
        trace(ring, elapsed)
    end
    if ring.state == "enter" then
        local p = math.min(1, ring.elapsed / arrow.RING_ENTER_TIME)
        ring.frame:SetAlpha(easeOut(p))
        if p >= 1 then
            arrive(ring)
        end
        return
    end
    if ring.state == "glide" then
        local p = math.min(1, ring.elapsed / arrow.RING_GLIDE_TIME)
        local nx, ny, nk = screenPoint(ring.helper)
        if p >= 1 or not nx then
            tintRing(ring, ring.goal)
            arrive(ring)
            return
        end
        local e = easeOut(p)
        local from = ring.from
        ring.size = lerp(from.size * from.k / nk / ring.reach, 1, e)
        tintRing(ring, {
            lerp(from.color[1], ring.goal[1], e),
            lerp(from.color[2], ring.goal[2], e),
            lerp(from.color[3], ring.goal[3], e),
        })
        ring.frame:SetAlpha(lerp(from.alpha, 1, e))
        placeRing(ring, (from.x - nx) * (1 - e) / nk, (from.y - ny) * (1 - e) / nk)
        return
    end
    if ring.state == "leave" then
        local p = math.min(1, ring.elapsed / arrow.RING_LEAVE_TIME)
        ring.size = lerp(ring.leaveSize, arrow.RING_LEAVE_SCALE, easeOut(p))
        ring.frame:SetAlpha(ring.leaveAlpha * (1 - p))
        placeRing(ring, 0, 0)
        if p >= 1 then
            hideRing(ring)
        end
        return
    end
    local left = math.max(0, 1 - ring.elapsed / arrow.RING_FLASH_TIME)
    ring.flash:SetAlpha(arrow.RING_FLASH * left)
    if math.abs(ring.reach - ring.placed) > arrow.REACH.still then
        placeRing(ring, 0, 0)
    end
end

for _, ring in ipairs(arrow.rings) do
    ring.step = function(_, elapsed)
        ringStep(ring, elapsed)
    end
end

local function beginRing(ring, state)
    ring.state = state
    ring.elapsed = 0
    ring.frame:Show()
    playTurns(ring.turns, true)
    ring.frame:SetScript("OnUpdate", ring.step)
end

local function enterRing(ring, plate)
    attachRing(ring, plate)
    tintRing(ring, colorOf(ring.unit))
    ring.size = 1
    ring.frame:SetAlpha(0)
    ring.flash:SetAlpha(arrow.RING_FLASH)
    placeRing(ring, 0, 0)
    beginRing(ring, "enter")
end

local function glideRing(ring, plate)
    if ring.state == "glide" then
        tintRing(ring, ring.goal)
        arrive(ring)
    end
    local sx, sy, sk = screenPoint(ring.frame)
    if not sx then
        return false
    end
    ring.helper:SetParent(plate)
    fitScale(ring.helper, plate)
    ring.helper:ClearAllPoints()
    ring.helper:SetPoint("CENTER", plate, "BOTTOM", 0, -xiv.setting("ringDrop") * nearness((freshYards(ring.unit))))
    if not screenPoint(ring.helper) then
        return false
    end
    ring.from = { x = sx, y = sy, k = sk, size = ring.size * ring.reach, alpha = ring.frame:GetAlpha(), color = ring.color }
    ring.goal = colorOf(ring.unit)
    attachRing(ring, plate)
    ring.flash:SetAlpha(arrow.RING_FLASH)
    beginRing(ring, "glide")
    ringStep(ring, 0)
    return true
end

local function leaveRing(ring)
    if ring.state == "hidden" or ring.state == "leave" then
        return
    end
    if ring.state == "glide" then
        tintRing(ring, ring.goal)
        arrive(ring)
    end
    ring.leaveSize = ring.size
    ring.leaveAlpha = ring.frame:GetAlpha()
    ring.flash:SetAlpha(0)
    beginRing(ring, "leave")
end

local function wantRing(ring)
    if not xiv.setting("softRing") then
        return false
    end
    if ring == navPick then
        if not (xiv.setting("ringNav") and xiv.PartyNav.pick()) then
            return false
        end
    elseif wantRing(navPick) and xiv.ask(UnitIsUnit, ring.unit, navPick.unit) == true then
        return false
    end
    return xiv.ask(UnitIsUnit, ring.unit, "target") ~= true
end

function arrow.retarget(ring)
    local plate = nil
    if wantRing(ring) and UnitExists(ring.unit) then
        plate = ring.scan and tokenPlate(ring.unit) or plateFor(ring.unit)
    end
    if not plate then
        leaveRing(ring)
        return
    end
    if plate == ring.plate and ring.state ~= "leave" and ring.state ~= "hidden" then
        if ring.state == "shown" then
            fitScale(ring.frame, plate)
            tintRing(ring, colorOf(ring.unit))
            placeRing(ring, 0, 0)
        end
        return
    end
    if ring.state ~= "hidden" and ring.plate and glideRing(ring, plate) then
        return
    end
    enterRing(ring, plate)
end

target.want = function()
    return xiv.setting("arrow")
end

focus.want = function()
    if not xiv.setting("focusArrow") then
        return false
    end
    return not (target.want() and xiv.ask(UnitIsUnit, "focus", "target") == true)
end

local function placeSpinner(m)
    local part = arrow.PARTS.autoEdge
    m.spinner:SetSize(part[3] * scale(), part[4] * scale())
    m.spinner:ClearAllPoints()
    m.spinner:SetPoint("CENTER", m.frame, "TOP", 0, arrow.AUTO_RISE * scale())
end

function arrow.paintSpinner()
    local want = xiv.setting("arrowAuto") and (arrow.attacking or arrow.repeating) and target.frame:IsShown()
    if not want then
        playTurns(target.spinTurns, false)
        target.spinner:Hide()
        return
    end
    placeSpinner(target)
    target.spinner:Show()
    playTurns(target.spinTurns, true)
end

function arrow.updateTarget(slide)
    show(target, slide)
    arrow.paintSpinner()
end

function arrow.updateFocus(slide)
    show(focus, slide)
end

function arrow.updateRings()
    for _, ring in ipairs(arrow.rings) do
        arrow.retarget(ring)
    end
end

function arrow.updatePick()
    local unit = xiv.PartyNav.pick()
    if unit then
        navPick.unit = unit
    end
    arrow.updateRings()
end

local settle = CreateFrame("Frame")
settle:Hide()
settle.left = 0
settle:SetScript("OnUpdate", function(self, elapsed)
    self.left = self.left - elapsed
    if self.left > 0 then
        return
    end
    self:Hide()
    arrow.updateRings()
end)
arrow.settle = settle

local function retargetSoon(ring)
    if settle:IsShown() then
        return
    end
    arrow.retarget(ring)
end

function arrow.update(slide)
    arrow.updateTarget(slide)
    arrow.updateFocus(false)
    arrow.updateRings()
end

function arrow.repaint()
    for _, m in ipairs(arrow.markers) do
        if m.frame:IsShown() then
            paint(m, colorOf(m.unit))
        end
    end
    for _, ring in ipairs(arrow.rings) do
        if ring.state == "shown" then
            tintRing(ring, colorOf(ring.unit))
        end
    end
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    local panel = { root = root, views = {}, plates = {} }
    for i = 1, #arrow.SAMPLE_CARDS do
        local view = xiv.Nameplates.newView(root)
        local plate = CreateFrame("Frame", nil, root)
        plate:SetIgnoreParentScale(true)
        plate:SetSize(arrow.PLATE.w, arrow.PLATE.h)
        plate:SetPoint("CENTER", view.root, "CENTER", 0, 0)
        panel.views[i] = view
        panel.plates[i] = plate
    end

    local level = root:GetFrameLevel() + arrow.LEVEL_ABOVE
    panel.target = newMarker(root, "arrowGlow", "arrowEdge")
    addSpinner(panel.target)
    panel.focus = newMarker(root, "focusGlow", "focusEdge")
    panel.target.plate = panel.plates[1]
    panel.focus.plate = panel.plates[2]
    for _, m in ipairs({ panel.target, panel.focus }) do
        m.slides = true
        m.step = function(_, elapsed)
            slideStep(m, elapsed)
        end
        m.frame:SetFrameLevel(level)
    end
    panel.ring = newRing(root)
    panel.ring.plate = panel.plates[2]
    panel.ring.frame:SetFrameLevel(level)
    panel.worldScaled = { panel.plates[1], panel.plates[2], panel.target.frame, panel.focus.frame, panel.ring.frame }
    return panel
end

local function drawPlate(panel, index, shown)
    local view = panel.views[index]
    view.root:SetShown(shown)
    if not shown then
        return 0, 0, 0, 0
    end
    local plates, card = xiv.Nameplates, arrow.SAMPLE_CARDS[index]
    local left, right = plates.drawSample(view, plates.SAMPLE_UNITS.enemy, card, card.category)
    return left, right, -plates.PANEL.below, plates.PANEL.above
end

local function glowOf(index)
    return arrow.COLORS[arrow.SAMPLE_CARDS[index].glow[xiv.setting("arrowColor")]]
end

local function drawMarker(m, view, shown, color, ratio)
    m.tip = shown and view.tip or nil
    sizeMarker(m)
    paint(m, color)
    land(m, true)

    local part, s = arrow.PARTS[m.edgePart], scale()
    local bottom = (arrow.PLATE.h / 2 + xiv.setting("arrowHeight")) * ratio
    if shown then
        bottom = xiv.Nameplates.tipHeight() + (raise() - arrow.TIP_ROWS[m.edgePart] * s) * ratio
    end
    return bottom, bottom + part[4] * s * ratio, part[3] * s * ratio / 2
end

local function drawRing(ring, color, ratio)
    ring.size = 1
    tintRing(ring, color)
    placeRing(ring, 0, 0)
    ring.frame:SetAlpha(1)

    local center = -(arrow.PLATE.h / 2 + xiv.setting("ringDrop")) * ratio
    local radius = ringBase() / 2 * ratio
    return center - radius, center + radius, radius
end

function arrow.sample(stage)
    local aim, focusing, ringing = xiv.setting("arrow"), xiv.setting("focusArrow"), xiv.setting("softRing")
    if not (aim or focusing or ringing) then
        return nil
    end
    local panel = arrow.panel
    if not panel then
        panel = newPanel(stage)
        arrow.panel = panel
    end

    local plates, P = xiv.Nameplates, arrow.PANEL
    local shown = plates.shows()
    local world = WorldFrame:GetEffectiveScale()
    local ratio = world / plates.scale()
    local target, focus, ring = panel.target, panel.focus, panel.ring

    local aimLeft, aimRight, aimBottom, aimTop = drawPlate(panel, 1, shown)
    local auto = aim and xiv.setting("arrowAuto")
    target.frame:SetShown(aim)
    target.spinner:SetShown(auto)
    if aim then
        local bottom, top, half = drawMarker(target, panel.views[1], shown, glowOf(1), ratio)
        if auto then
            local part, s = arrow.PARTS.autoEdge, scale()
            placeSpinner(target)
            top = top + (arrow.AUTO_RISE + part[4] / 2) * s * ratio
            half = math.max(half, part[3] * s * ratio / 2)
        end
        aimLeft, aimRight = math.max(aimLeft, half), math.max(aimRight, half)
        aimBottom, aimTop = math.min(aimBottom, bottom), math.max(aimTop, top)
    end

    local foeLeft, foeRight, foeBottom, foeTop = drawPlate(panel, 2, shown)
    focus.frame:SetShown(focusing)
    if focusing then
        local bottom, top, half = drawMarker(focus, panel.views[2], shown, glowOf(2), ratio)
        foeLeft, foeRight = math.max(foeLeft, half), math.max(foeRight, half)
        foeBottom, foeTop = math.min(foeBottom, bottom), math.max(foeTop, top)
    end
    ring.frame:SetShown(ringing)
    if ringing then
        local bottom, top, half = drawRing(ring, glowOf(2), ratio)
        foeLeft, foeRight = math.max(foeLeft, half), math.max(foeRight, half)
        foeBottom, foeTop = math.min(foeBottom, bottom), math.max(foeTop, top)
    end

    local width = aimLeft + aimRight + P.gap + foeLeft + foeRight
    local height = math.max(aimTop - aimBottom, foeTop - foeBottom)
    local unit = plates.scale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit),
        (stage:GetHeight() - 2 * P.pad) / (height * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local root = panel.root
    root:SetScale(zoom * unit)
    root:ClearAllPoints()
    root:SetPoint("CENTER", stage, "CENTER", 0, 0)
    for _, frame in ipairs(panel.worldScaled) do
        frame:SetScale(zoom * world)
    end
    local views = panel.views
    views[1].root:ClearAllPoints()
    views[1].root:SetPoint("CENTER", root, "CENTER", aimLeft - width / 2, -(aimTop + aimBottom) / 2)
    views[2].root:ClearAllPoints()
    views[2].root:SetPoint("CENTER", root, "CENTER", width / 2 - foeRight, -(foeTop + foeBottom) / 2)
    return root, zoom
end

local function recheck(m)
    local plate = nil
    if m.want() and UnitExists(m.unit) then
        plate = plateFor(m.unit)
    end
    if plate ~= m.plate then
        show(m, false)
    end
end

local function readAttacking()
    local isCurrent = C_Spell and C_Spell.IsCurrentSpell or IsCurrentSpell
    arrow.attacking = xiv.ask(isCurrent, arrow.AUTO_ATTACK) == true
    arrow.repeating = false
end

local function watchUnits(first, second)
    local watch = CreateFrame("Frame")
    for _, event in ipairs({ "UNIT_HEALTH", "UNIT_FLAGS", "UNIT_FACTION", "UNIT_TARGET", "UNIT_THREAT_LIST_UPDATE" }) do
        pcall(watch.RegisterUnitEvent, watch, event, first, second)
    end
    watch:SetScript("OnEvent", function()
        arrow.repaint()
    end)
end

watchUnits("target", "focus")
watchUnits("softenemy", "softfriend")

xiv.on("PLAYER_TARGET_CHANGED", function()
    arrow.updateTarget(true)
    arrow.updateFocus(false)
    for _, ring in ipairs(arrow.rings) do
        if not wantRing(ring) then
            leaveRing(ring)
        end
    end
    settle.left = arrow.SETTLE_TIME
    settle:Show()
end)

xiv.on("PLAYER_FOCUS_CHANGED", function()
    arrow.updateFocus(true)
end)

xiv.on("PLAYER_SOFT_ENEMY_CHANGED", function()
    retargetSoon(softEnemy)
end)

xiv.on("PLAYER_SOFT_FRIEND_CHANGED", function()
    retargetSoon(softFriend)
end)

xiv.on("PLAYER_LOGIN", function()
    for _, band in ipairs(arrow.BANDS) do
        for _, item in ipairs(band.items) do
            C_Item.RequestLoadItemDataByID(item)
        end
    end
end)

xiv.on("PLAYER_ENTERING_WORLD", function()
    readAttacking()
    for _, ring in ipairs(arrow.rings) do
        hideRing(ring)
    end
    arrow.update(false)
end)

xiv.on("NAME_PLATE_UNIT_ADDED", function(_, unit)
    arrow.plateTokens[unit] = true
    for _, m in ipairs(arrow.markers) do
        recheck(m)
    end
    arrow.paintSpinner()
    for _, ring in ipairs(arrow.rings) do
        if ring.state == "hidden" then
            retargetSoon(ring)
        end
    end
end)

xiv.on("NAME_PLATE_UNIT_REMOVED", function(_, unit)
    arrow.plateTokens[unit] = nil
    local gone = plateFor(unit)
    for _, m in ipairs(arrow.markers) do
        if m.plate and (m.plate == gone or xiv.ask(UnitIsUnit, unit, m.unit) == true) then
            hide(m)
        else
            recheck(m)
        end
    end
    arrow.paintSpinner()
    for _, ring in ipairs(arrow.rings) do
        if ring.plate and (ring.plate == gone or xiv.ask(UnitIsUnit, unit, ring.unit) == true) then
            hideRing(ring)
        end
    end
end)

xiv.on("PLAYER_ENTER_COMBAT", function()
    arrow.attacking = true
    arrow.paintSpinner()
end)

xiv.on("PLAYER_LEAVE_COMBAT", function()
    arrow.attacking = false
    arrow.paintSpinner()
end)

xiv.on("START_AUTOREPEAT_SPELL", function()
    arrow.repeating = true
    arrow.paintSpinner()
end)

xiv.on("STOP_AUTOREPEAT_SPELL", function()
    arrow.repeating = false
    arrow.paintSpinner()
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    arrow.repaint()
end)

xiv.on("PLAYER_REGEN_DISABLED", function()
    arrow.repaint()
end)
