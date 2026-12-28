local _, xiv = ...

local jobGauge = {}
xiv.JobGauge = jobGauge

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

jobGauge.ATLAS = xiv.MEDIA .. "Textures\\JobGauge"
jobGauge.ATLAS_WIDTH = 1024
jobGauge.ATLAS_HEIGHT = 1024
jobGauge.TEXEL = 0.5
jobGauge.MAX = 5
jobGauge.PARTS = {
    monkFrame = { x = 0, y = 0, w = 328, h = 249 },
    ninjaSwirl = { x = 336, y = 0, w = 259, h = 187 },
    ninjaDark = { x = 600, y = 0, w = 259, h = 187 },
    monkOrb = { x = 0, y = 256, w = 73, h = 78 },
    monkGlow = { x = 80, y = 256, w = 83, h = 79 },
    monkClasp = { x = 168, y = 256, w = 100, h = 100 },
    kunai = { x = 272, y = 256, w = 72, h = 130 },
    kunaiDark = { x = 352, y = 256, w = 72, h = 130 },
    diamondFrame = { x = 528, y = 256, w = 64, h = 64 },
    diamondGlow = { x = 592, y = 256, w = 64, h = 64 },
    chevronFrame = { x = 656, y = 256, w = 64, h = 64 },
    chevronGlow = { x = 720, y = 256, w = 64, h = 64 },
    circleFrame = { x = 784, y = 256, w = 64, h = 64 },
    circleGlow = { x = 848, y = 256, w = 64, h = 64 },
    circleFlash = { x = 912, y = 256, w = 64, h = 64 },
    lbFrame = { x = 432, y = 336, w = 328, h = 40, cellX = 0, cellY = 0, cap = 56 },
    lbTrack = { x = 432, y = 384, w = 256, h = 16 },
    lbFull = { x = 432, y = 408, w = 256, h = 16 },
    monkStreak = { x = 768, y = 340, w = 127, h = 7 },
    monkBloom = { x = 768, y = 352, w = 162, h = 120 },
}
jobGauge.SWEEP_SLICES = {
    { x = 0, y = 520, w = 71, h = 41, at = { 35.5, 135.5 } },
    { x = 73, y = 520, w = 70, h = 59, at = { 35.0, 125.5 } },
    { x = 145, y = 520, w = 72, h = 83, at = { 36.0, 114.5 } },
    { x = 219, y = 520, w = 69, h = 99, at = { 36.5, 104.5 } },
    { x = 290, y = 520, w = 57, h = 114, at = { 42.5, 96.0 } },
    { x = 349, y = 520, w = 43, h = 136, at = { 50.5, 87.0 } },
    { x = 394, y = 520, w = 24, h = 145, at = { 60.0, 80.5 } },
    { x = 420, y = 520, w = 27, h = 153, at = { 85.5, 76.5 } },
    { x = 449, y = 520, w = 57, h = 155, at = { 100.5, 77.5 } },
    { x = 508, y = 520, w = 89, h = 153, at = { 117.5, 76.5 } },
    { x = 599, y = 520, w = 129, h = 154, at = { 137.5, 77.0 } },
    { x = 730, y = 520, w = 167, h = 156, at = { 155.5, 78.0 } },
    { x = 0, y = 678, w = 185, h = 139, at = { 166.5, 85.5 } },
    { x = 187, y = 678, w = 184, h = 107, at = { 167.0, 101.5 } },
    { x = 373, y = 678, w = 186, h = 68, at = { 166.0, 122.0 } },
    { x = 561, y = 678, w = 180, h = 32, at = { 165.0, 140.0 } },
    { x = 743, y = 678, w = 154, h = 22, at = { 152.0, 167.0 } },
    { x = 899, y = 678, w = 122, h = 31, at = { 134.0, 171.5 } },
}
jobGauge.WHITE = { 1, 1, 1 }
jobGauge.STILL = { 0, 0 }
jobGauge.CELL = 64
jobGauge.PITCH = 38
jobGauge.RING_PITCH = 42

local function rowSpots(pitch)
    local spots = {}
    for i = 1, jobGauge.MAX do
        spots[i] = { jobGauge.CELL / 2 + (i - 1) * pitch, jobGauge.CELL / 2 }
    end
    return spots
end

local function rowWidth(pitch)
    return jobGauge.CELL + (jobGauge.MAX - 1) * pitch
end

jobGauge.LOOKS = {
    monk = { w = 328, h = 249, motion = "orb", back = "monkFrame", backAt = { 164, 124.5 }, top = "monkClasp",
        topAt = { 190, 123 }, lit = "monkOrb", shine = "monkOrb", flash = "monkOrb", streak = "monkStreak",
        burst = "monkGlow", burstShift = { 0, 0.5 }, bloom = "monkBloom", bloomAt = { 165, 121 },
        spots = { { 193.5, 67 }, { 246.5, 108 }, { 224.5, 169 }, { 161.5, 169 }, { 138.5, 108 } } },
    ninja = { w = 262, h = 187, motion = "kunai", back = "ninjaSwirl", backEmpty = "ninjaDark", backAt = { 129.5, 93.5 },
        empty = "kunaiDark", lit = "kunai", shine = "kunai", sweep = true,
        spots = { { 42, 69 }, { 78, 101 }, { 134, 69 }, { 170, 101 }, { 226, 69 } } },
    chevron = { w = rowWidth(jobGauge.PITCH), h = 64, motion = "pip", base = "chevronFrame", lit = "chevronGlow",
        shine = "chevronGlow", burst = "chevronGlow", seen = { 8, 14, 53, 48 }, spots = rowSpots(jobGauge.PITCH) },
    diamond = { w = rowWidth(jobGauge.PITCH), h = 64, motion = "pip", base = "diamondFrame", lit = "diamondGlow",
        shine = "diamondGlow", burst = "diamondGlow", seen = { 12, 11, 53, 54 }, spots = rowSpots(jobGauge.PITCH) },
    circle = { w = rowWidth(jobGauge.RING_PITCH), h = 64, motion = "pip", base = "circleFrame", lit = "circleGlow",
        shine = "circleGlow", burst = "circleFlash", seen = { 12, 12, 53, 53 }, spots = rowSpots(jobGauge.RING_PITCH) },
}
jobGauge.PIP_IN = { scale = { 0, 2, 0.1, 1 }, alpha = { 0, 0.16, 0.1, 1 } }
jobGauge.PIP_OUT = { scale = { 0, 1, 0.033, 1.3, 0.067, 1.75, 0.1, 2, 0.133, 2.05 },
    alpha = { 0, 1, 0.033, 0.8, 0.067, 0.66, 0.1, 0.52, 0.133, 0.23, 0.167, 0 } }
jobGauge.KUNAI_IN = { alpha = { 0, 0.25, 0.09, 1 }, from = { 7, -19 }, time = 0.09 }
jobGauge.KUNAI_OUT = { to = { -13, 12 }, time = 0.05, dark = { 0, 0, 0.05, 0.3, 0.22, 1 } }
jobGauge.ORB_IN = { lit = { 0, 0, 0.05, 1 }, flash = { 0, 0, 0.05, 1, 0.12, 1, 0.3, 0 },
    streak = { 0, 0, 0.033, 1, 0.09, 1, 0.12, 0 }, stretch = { 0.033, 1, 0.067, 1.6 },
    wash = { 0, 0, 0.033, 0.17, 0.083, 0.56, 0.11, 1, 0.133, 1, 0.2, 0.49, 0.28, 0 } }
jobGauge.ORB_OUT = { lit = { 0, 1, 0.1, 0.2, 0.14, 0 }, glint = { 0, 1, 0.05, 0 }, ember = rgb(255, 170, 90) }
jobGauge.WASH = { 0.41, 0.23, 0.18 }
jobGauge.BLOOM = { 0, 0, 0.017, 0.19, 0.05, 0.59, 0.1, 1, 0.117, 1, 0.167, 0.6, 0.25, 0 }
jobGauge.BLOOM_SCALE = 2
jobGauge.BLOOM_LAYERS = 3
jobGauge.SWEEP = { start = -70, step = 10, speed = 600, width = 95, color = rgb(133, 94, 139),
    profile = { 0, 0.5, 10, 0.7, 40, 1, 50, 1, 60, 0.8, 85, 0.75, 95, 0.5 } }
jobGauge.BAR = { inset = 36, top = 10, window = 16, gap = 6, seen = { 3, 34 } }
jobGauge.SEAM = rgb(33, 20, 8)
jobGauge.PULSE = { period = 1, keys = { 0, 0.08, 0.05, 0.23, 0.1, 0.41, 0.15, 0.63, 0.2, 0.83, 0.25, 0.97, 0.3, 1,
    0.35, 1, 0.4, 0.96, 0.45, 0.84, 0.5, 0.71, 0.55, 0.59, 0.6, 0.47, 0.65, 0.33, 0.7, 0.2, 0.75, 0.08, 0.8, 0.02,
    0.85, 0, 0.95, 0, 1, 0.08 } }
jobGauge.PULSE_ADD = 64 / 255
jobGauge.SPEND = { 0, 1, 0.07, 1, 0.37, 0 }
jobGauge.SIMPLE = { monk = "chevron", ninja = "diamond" }
jobGauge.TINT = { monk = rgb(255, 255, 150), ninja = rgb(226, 158, 255) }
jobGauge.BY_STYLE = "style"
jobGauge.BY_CLASS = { ROGUE = "ninja", DRUID = "monk" }
jobGauge.CLASS = "class"
jobGauge.ROW_SIZE = { target = "comboTargetSize", plate = "comboPlateSize", param = "comboParamSize" }
jobGauge.ROW_LOOK = { target = "comboTargetLook", plate = "comboPlateLook", param = "comboParamLook" }
jobGauge.ROW_GAP = { target = "comboTargetGap", plate = "comboPlateGap" }
jobGauge.ROW_WIDTH = { target = "comboTargetWidth", plate = "comboPlateWidth" }
jobGauge.SAME = "pips"
jobGauge.LIMIT = "limit"
jobGauge.PLAIN = "plain"
jobGauge.PLATE = "plate"
jobGauge.PLATE_GLOW_CAP = 16
jobGauge.PLAIN_COLORS = {
    monk = { target = xiv.TargetBar.KINDS.passive, plate = xiv.Nameplates.COLORS.unengaged },
    ninja = { target = { fill = rgb(226, 158, 255), outline = rgb(196, 124, 236), track = rgb(48, 18, 64),
        shade = rgb(44, 12, 60) }, plate = { core = rgb(226, 158, 255), frame = rgb(140, 30, 140) } },
}
jobGauge.GAP = 3
jobGauge.PREVIEW = 3
jobGauge.SAMPLE = 3
jobGauge.PANEL = { pad = 16, zoom = 2 }
jobGauge.COMBO = "COMBO_POINTS"
jobGauge.CAT = "ENERGY"
jobGauge.UNDER = "under"
jobGauge.LEFT = "left"
jobGauge.RIGHT = "right"
jobGauge.SIDE = { left = "LEFT", center = "", right = "RIGHT" }
jobGauge.SILENT = "none"
jobGauge.CHIME = { monk = "gaugeChime", ninja = jobGauge.SILENT }
jobGauge.UNIT_EVENTS = { "UNIT_POWER_FREQUENT", "UNIT_DISPLAYPOWER" }

jobGauge.class = nil
jobGauge.previewUntil = 0
jobGauge.effects = {}
jobGauge.panel = nil
jobGauge.heard = 0
jobGauge.hung = nil

local T = jobGauge.TEXEL

local function crop(texture, part)
    texture:SetTexCoord(part.x / jobGauge.ATLAS_WIDTH, (part.x + part.w) / jobGauge.ATLAS_WIDTH,
        part.y / jobGauge.ATLAS_HEIGHT, (part.y + part.h) / jobGauge.ATLAS_HEIGHT)
end

local function cut(texture, x, y, w, h)
    texture:SetTexture(jobGauge.ATLAS)
    texture:SetTexCoord(x / jobGauge.ATLAS_WIDTH, (x + w) / jobGauge.ATLAS_WIDTH, y / jobGauge.ATLAS_HEIGHT,
        (y + h) / jobGauge.ATLAS_HEIGHT)
end

local function newTexture(frame, layer, sublevel)
    local texture = frame:CreateTexture(nil, layer, nil, sublevel)
    texture:SetTexture(jobGauge.ATLAS)
    return texture
end

local function curve(keys, t)
    if t <= keys[1] then
        return keys[2]
    end
    for i = 3, #keys, 2 do
        if t <= keys[i] then
            local t0, v0 = keys[i - 2], keys[i - 1]
            return v0 + (keys[i + 1] - v0) * (t - t0) / (keys[i] - t0)
        end
    end
    return keys[#keys]
end

local function ends(keys)
    return keys[#keys - 1]
end

local driver = CreateFrame("Frame")

local function step()
    local now = GetTime()
    local running = false
    for effect, start in pairs(jobGauge.effects) do
        if effect.run(effect, now - start) then
            running = true
        else
            jobGauge.effects[effect] = nil
        end
    end
    if not running then
        driver:SetScript("OnUpdate", nil)
    end
end

local function animate(effect)
    jobGauge.effects[effect] = GetTime()
    driver:SetScript("OnUpdate", step)
end

local function begin(effect)
    effect.run(effect, 0)
    animate(effect)
end

local function halt(effect)
    jobGauge.effects[effect] = nil
end

local function pipIn(effect, t)
    local pip, M = effect.pip, jobGauge.PIP_IN
    local k = curve(M.scale, t)
    pip.lit:SetSize(pip.w * k, pip.h * k)
    pip.lit:SetAlpha(curve(M.alpha, t))
    return t < ends(M.scale)
end

local function pipOut(effect, t)
    local pip, M = effect.pip, jobGauge.PIP_OUT
    local k = curve(M.scale, t)
    pip.burst:SetSize(pip.bw * k, pip.bh * k)
    pip.burst:SetAlpha(curve(M.alpha, t))
    if t < ends(M.alpha) then
        return true
    end
    pip.burst:Hide()
    return false
end

local function slide(pip, dx, dy)
    pip.lit:SetPoint("CENTER", pip.frame, "TOPLEFT", pip.x + dx * T, -(pip.y + dy * T))
end

local function kunaiIn(effect, t)
    local pip, M = effect.pip, jobGauge.KUNAI_IN
    local rest = 1 - math.min(t / M.time, 1)
    slide(pip, M.from[1] * rest, M.from[2] * rest)
    pip.lit:SetAlpha(curve(M.alpha, t))
    return t < M.time
end

local function kunaiOut(effect, t)
    local pip, M = effect.pip, jobGauge.KUNAI_OUT
    local gone = math.min(t / M.time, 1)
    slide(pip, M.to[1] * gone, M.to[2] * gone)
    pip.lit:SetAlpha(1 - gone)
    pip.empty:SetAlpha(curve(M.dark, t))
    if t < ends(M.dark) then
        return true
    end
    pip.lit:Hide()
    return false
end

local function orbIn(effect, t)
    local pip, M = effect.pip, jobGauge.ORB_IN
    pip.lit:SetAlpha(curve(M.lit, t))
    pip.flash:SetAlpha(curve(M.flash, t))
    pip.streak:SetAlpha(curve(M.streak, t))
    pip.streak:SetWidth(jobGauge.PARTS.monkStreak.w * T * curve(M.stretch, t))
    if t < ends(M.flash) then
        return true
    end
    pip.flash:Hide()
    pip.streak:Hide()
    return false
end

local function orbOut(effect, t)
    local pip, M = effect.pip, jobGauge.ORB_OUT
    local warm, ember = math.min(t / ends(M.lit), 1), M.ember
    pip.lit:SetAlpha(curve(M.lit, t))
    pip.lit:SetVertexColor(1 + (ember[1] - 1) * warm, 1 + (ember[2] - 1) * warm, 1 + (ember[3] - 1) * warm)
    pip.burst:SetAlpha(curve(M.glint, t))
    if t < ends(M.lit) then
        return true
    end
    pip.lit:Hide()
    pip.burst:Hide()
    return false
end

local function sweepRun(effect, t)
    local S, sweep = jobGauge.SWEEP, effect.set.sweep
    local lead = S.start + S.speed * t
    for i, texture in ipairs(sweep) do
        local behind = lead - S.start - (i - 0.5) * S.step
        local a = 0
        if behind >= 0 and behind <= S.width then
            a = curve(S.profile, behind)
        end
        texture:SetAlpha(a)
    end
    if lead - S.width < S.start + #sweep * S.step then
        return true
    end
    for _, texture in ipairs(sweep) do
        texture:Hide()
    end
    return false
end

local function washRun(effect, t)
    local keys, wash = jobGauge.ORB_IN.wash, effect.set.wash
    wash:SetAlpha(curve(keys, t))
    if t < ends(keys) then
        return true
    end
    wash:Hide()
    return false
end

local function bloomRun(effect, t)
    local keys, bloom = jobGauge.BLOOM, effect.set.bloom
    local a = curve(keys, t)
    for _, texture in ipairs(bloom) do
        texture:SetAlpha(a)
    end
    if t < ends(keys) then
        return true
    end
    for _, texture in ipairs(bloom) do
        texture:Hide()
    end
    return false
end

local function loopRun(effect, t)
    local set = effect.set
    local loop = set.motion.loop
    if set.count < loop.from or not set.frame:IsVisible() then
        return false
    end
    local a = curve(loop.keys, t % loop.period)
    for i = 1, set.count do
        set.pips[i].shine:SetAlpha(a)
    end
    return true
end

local function sweepOn(set)
    for _, texture in ipairs(set.sweep) do
        texture:Show()
    end
    begin(set.sweeping)
end

local function washOn(set)
    set.wash:Show()
    begin(set.washing)
end

jobGauge.MOTIONS = {
    pip = { gain = pipIn, loss = pipOut, linger = false,
        loop = { from = jobGauge.MAX, period = 1.167, color = jobGauge.WHITE,
            keys = { 0, 0.04, 0.12, 0.18, 0.32, 0.18, 0.92, 0.04, 1.167, 0.04 } } },
    kunai = { gain = kunaiIn, loss = kunaiOut, event = sweepOn, linger = true,
        loop = { from = 1, period = 1, color = jobGauge.WHITE, keys = { 0, 0, 0.5, 0.067, 1, 0 } } },
    orb = { gain = orbIn, loss = orbOut, event = washOn, linger = true,
        loop = { from = jobGauge.MAX, period = 1, color = { 0.21, 0.32, 0.53 }, keys = { 0, 0.35, 0.45, 1, 1, 0.35 } } },
}

local function shine(set)
    local loop = set.motion.loop
    for i, pip in ipairs(set.pips) do
        pip.shine:SetShown(i <= set.count and set.count >= loop.from)
    end
    if set.count >= loop.from and not jobGauge.effects[set.loop] then
        begin(set.loop)
    end
end

local function newPip(frame)
    local pip = { frame = frame, base = newTexture(frame, "BORDER", 0), burst = newTexture(frame, "BORDER", -1),
        empty = newTexture(frame, "ARTWORK", 0), lit = newTexture(frame, "ARTWORK", 1),
        shine = newTexture(frame, "ARTWORK", 2), flash = newTexture(frame, "OVERLAY", 0),
        streak = newTexture(frame, "OVERLAY", 2), x = 0, y = 0, w = 0, h = 0, bw = 0, bh = 0 }
    for _, texture in ipairs({ pip.burst, pip.shine, pip.flash, pip.streak }) do
        texture:SetBlendMode("ADD")
        texture:Hide()
    end
    pip.flash:SetDesaturated(true)
    pip.gain = { pip = pip, run = pipIn }
    pip.loss = { pip = pip, run = pipOut }
    return pip
end

local function newSet(parent)
    local frame = CreateFrame("Frame", nil, parent)
    frame:EnableMouse(false)
    local set = { frame = frame, look = nil, motion = nil, tint = jobGauge.WHITE, count = 0, pips = {}, sweep = nil }
    set.back = newTexture(frame, "BACKGROUND", 0)
    set.wash = newTexture(frame, "BACKGROUND", 1)
    set.top = newTexture(frame, "OVERLAY", 1)
    set.bloom = {}
    for i = 1, jobGauge.BLOOM_LAYERS do
        set.bloom[i] = newTexture(frame, "OVERLAY", 3)
        set.bloom[i]:SetBlendMode("ADD")
        set.bloom[i]:Hide()
    end
    set.wash:SetBlendMode("ADD")
    set.wash:Hide()
    set.wash:SetVertexColor(jobGauge.WASH[1], jobGauge.WASH[2], jobGauge.WASH[3])
    for i = 1, jobGauge.MAX do
        set.pips[i] = newPip(frame)
    end
    set.washing = { set = set, run = washRun }
    set.sweeping = { set = set, run = sweepRun }
    set.blooming = { set = set, run = bloomRun }
    set.loop = { set = set, run = loopRun }
    frame:SetScript("OnShow", function()
        shine(set)
    end)
    return set
end

local function newSweep(frame)
    local sweep, color = {}, jobGauge.SWEEP.color
    for i, slice in ipairs(jobGauge.SWEEP_SLICES) do
        local texture = newTexture(frame, "BORDER", 1)
        crop(texture, slice)
        texture:SetSize(slice.w * T, slice.h * T)
        texture:SetPoint("CENTER", frame, "TOPLEFT", slice.at[1] * T, -slice.at[2] * T)
        texture:SetBlendMode("ADD")
        texture:SetVertexColor(color[1], color[2], color[3])
        texture:Hide()
        sweep[i] = texture
    end
    return sweep
end

local function place(texture, frame, part, x, y, scale)
    local k = scale or 1
    crop(texture, part)
    texture:SetSize(part.w * T * k, part.h * T * k)
    texture:ClearAllPoints()
    texture:SetPoint("CENTER", frame, "TOPLEFT", x * T, -y * T)
end

local function settle(set, pip, on)
    local tint = set.tint
    halt(pip.gain)
    halt(pip.loss)
    pip.lit:SetShown(on)
    pip.lit:SetAlpha(1)
    pip.lit:SetSize(pip.w, pip.h)
    pip.lit:SetVertexColor(tint[1], tint[2], tint[3])
    slide(pip, 0, 0)
    pip.empty:SetShown(set.look.empty ~= nil and not on)
    pip.empty:SetAlpha(1)
    pip.burst:Hide()
    pip.flash:Hide()
    pip.streak:Hide()
end

local function quiet(set)
    halt(set.washing)
    halt(set.sweeping)
    halt(set.blooming)
    halt(set.loop)
    set.wash:Hide()
    for _, texture in ipairs(set.bloom) do
        texture:Hide()
    end
    if set.sweep then
        for _, texture in ipairs(set.sweep) do
            texture:Hide()
        end
    end
end

local function dress(set, key, tint)
    local look = jobGauge.LOOKS[key]
    local P, frame = jobGauge.PARTS, set.frame
    local motion = jobGauge.MOTIONS[look.motion]
    quiet(set)
    set.look, set.motion, set.tint = look, motion, tint
    frame:SetSize(look.w * T, look.h * T)

    if look.back then
        place(set.back, frame, P[look.back], look.backAt[1], look.backAt[2])
        place(set.wash, frame, P[look.back], look.backAt[1], look.backAt[2])
    end
    set.back:SetShown(look.back ~= nil)
    if look.top then
        place(set.top, frame, P[look.top], look.topAt[1], look.topAt[2])
    end
    set.top:SetShown(look.top ~= nil)
    if look.bloom then
        for _, texture in ipairs(set.bloom) do
            place(texture, frame, P[look.bloom], look.bloomAt[1], look.bloomAt[2], jobGauge.BLOOM_SCALE)
        end
    end
    if look.sweep and not set.sweep then
        set.sweep = newSweep(frame)
    end

    local color = motion.loop.color
    for i, pip in ipairs(set.pips) do
        local x, y = look.spots[i][1], look.spots[i][2]
        local lit = P[look.lit]
        pip.x, pip.y, pip.w, pip.h = x * T, y * T, lit.w * T, lit.h * T
        pip.gain.run, pip.loss.run = motion.gain, motion.loss
        if look.base then
            place(pip.base, frame, P[look.base], x, y)
        end
        pip.base:SetShown(look.base ~= nil)
        if look.empty then
            place(pip.empty, frame, P[look.empty], x, y)
        end
        place(pip.lit, frame, lit, x, y)
        place(pip.shine, frame, P[look.shine], x, y)
        pip.shine:SetVertexColor(color[1], color[2], color[3])
        pip.shine:Hide()
        if look.burst then
            local burst, shift = P[look.burst], look.burstShift or jobGauge.STILL
            place(pip.burst, frame, burst, x + shift[1], y + shift[2])
            pip.burst:SetVertexColor(tint[1], tint[2], tint[3])
            pip.bw, pip.bh = burst.w * T, burst.h * T
        end
        if look.flash then
            place(pip.flash, frame, P[look.flash], x, y)
        end
        if look.streak then
            place(pip.streak, frame, P[look.streak], x, y)
        end
        settle(set, pip, false)
    end
    set.count = -1
end

local function gain(set, pip)
    local look = set.look
    pip.flash:SetShown(look.flash ~= nil)
    pip.streak:SetShown(look.streak ~= nil)
    begin(pip.gain)
end

local function lose(set, pip)
    pip.lit:SetShown(set.motion.linger)
    pip.burst:SetShown(set.look.burst ~= nil)
    begin(pip.loss)
end

local function event(set, count)
    local motion = set.motion
    if motion.event then
        motion.event(set)
    end
    if count == jobGauge.MAX and set.look.bloom then
        for _, texture in ipairs(set.bloom) do
            texture:Show()
        end
        begin(set.blooming)
    end
end

local function light(set, count, still)
    local look = set.look
    if count == set.count then
        shine(set)
        return
    end
    local moving = not still and set.count >= 0
    for i, pip in ipairs(set.pips) do
        local on, was = i <= count, i <= set.count
        if on ~= was then
            settle(set, pip, on)
            if moving and on then
                gain(set, pip)
            elseif moving then
                lose(set, pip)
            end
        end
    end
    if moving and count > set.count then
        event(set, count)
    end
    if look.backEmpty then
        crop(set.back, jobGauge.PARTS[count > 0 and look.back or look.backEmpty])
    end
    set.count = count
    shine(set)
end

local function span(texture, frame, x, y, w, h)
    texture:SetSize(w, h)
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -y)
end

local function fitBar(bar, width)
    local B, L, p, frame = jobGauge.BAR, xiv.Layout, bar.p, bar.frame
    frame:SetHeight(L.snap(jobGauge.PARTS.lbFrame.h * T, p))
    L.fitStrip(bar.rim, frame, p)
    L.fitStrip(bar.shine, frame, p)

    local left, top = L.snap(B.inset * T, p), L.snap(B.top * T, p)
    local tall, gap = L.snap(B.window * T, p), L.line(B.gap * T, p)
    local inner = width - 2 * left
    span(bar.window, frame, left, top, inner, tall)

    local step = (inner + gap) / jobGauge.MAX
    local x = left
    for i, c in ipairs(bar.cells) do
        local after = L.snap(left + i * step, p)
        local wide = after - gap - x
        span(c.track, frame, x, top, wide, tall)
        span(c.full, frame, x, top, wide, tall)
        span(c.glow, frame, x, top, wide, tall)
        if bar.seams[i] then
            span(bar.seams[i], frame, x + wide, top, gap, tall)
        end
        x = after
    end
end

local function pulse(effect, t)
    local bar, P = effect.bar, jobGauge.PULSE
    if bar.count <= 0 or not bar.frame:IsVisible() then
        return false
    end
    local a = curve(P.keys, t % P.period)
    for i = 1, bar.count do
        bar.cells[i].glow:SetAlpha(a)
    end
    return true
end

local function spent(effect, t)
    local textures, keys = effect.bar.spend, jobGauge.SPEND
    local a = curve(keys, t)
    for _, texture in ipairs(textures) do
        texture:SetAlpha(a)
    end
    if t < ends(keys) then
        return true
    end
    for _, texture in ipairs(textures) do
        texture:Hide()
    end
    return false
end

local function throb(bar)
    if bar.count > 0 and not jobGauge.effects[bar.pulsing] then
        begin(bar.pulsing)
    end
end

local function newBar()
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:EnableMouse(false)
    frame:Hide()
    local bar = { frame = frame, p = 1, count = -1, cells = {}, seams = {} }
    local P, A, seam = jobGauge.PARTS, jobGauge.PULSE_ADD, jobGauge.SEAM
    bar.rim = xiv.Layout.newStrip(frame, "OVERLAY", P.lbFrame, cut, 0)
    local shine = xiv.Layout.newStrip(frame, "OVERLAY", P.lbFrame, cut, 1)
    bar.shine = shine
    bar.window = frame:CreateTexture(nil, "ARTWORK", nil, 2)
    bar.window:SetColorTexture(1, 1, 1)
    bar.spend = { shine.left, shine.center, shine.right, bar.window }
    for _, texture in ipairs(bar.spend) do
        texture:SetBlendMode("ADD")
        texture:Hide()
    end
    for i = 1, jobGauge.MAX do
        local cell = { track = newTexture(frame, "BACKGROUND", 0), full = newTexture(frame, "BORDER", 0),
            glow = frame:CreateTexture(nil, "ARTWORK", nil, 0) }
        crop(cell.track, P.lbTrack)
        crop(cell.full, P.lbFull)
        cell.full:Hide()
        cell.glow:SetColorTexture(0, A, A)
        cell.glow:SetBlendMode("ADD")
        cell.glow:Hide()
        bar.cells[i] = cell
    end
    for i = 1, jobGauge.MAX - 1 do
        bar.seams[i] = frame:CreateTexture(nil, "ARTWORK", nil, 1)
        bar.seams[i]:SetColorTexture(seam[1], seam[2], seam[3])
    end
    bar.pulsing = { bar = bar, run = pulse }
    bar.spending = { bar = bar, run = spent }
    frame:SetScript("OnSizeChanged", function(_, width)
        fitBar(bar, width)
    end)
    frame:SetScript("OnShow", function()
        throb(bar)
    end)
    return bar
end

local function lightBar(bar, count, still)
    for i, cell in ipairs(bar.cells) do
        cell.full:SetShown(i <= count)
        cell.glow:SetShown(i <= count)
    end
    if not still and count < bar.count then
        for _, texture in ipairs(bar.spend) do
            texture:Show()
        end
        begin(bar.spending)
    end
    bar.count = count
    throb(bar)
end

local function fitGlow(bar, width, height)
    local NP = xiv.Nameplates
    local L, p, inset = xiv.Layout, bar.p, NP.FRAME.inset * NP.HR
    local side, rise = L.snap(inset, p), L.snap(inset * height / NP.BAR.h, p)
    local cap, tall = L.snap(jobGauge.PLATE_GLOW_CAP * NP.HR, p), height + 2 * rise
    span(bar.rims[1], bar.frame, -side, -rise, cap, tall)
    span(bar.rims[2], bar.frame, cap - side, -rise, width + 2 * side - 2 * cap, tall)
    span(bar.rims[3], bar.frame, width + side - cap, -rise, cap, tall)
end

local function fitPlain(bar, width, height)
    local TB, frame = xiv.TargetBar, bar.frame
    local line, inset = xiv.Layout.line(1, bar.p), 0
    if bar.edges then
        inset = line
        TB.fitEdges(bar.edges, frame, line)
        for i, step in ipairs(TB.SHADE) do
            TB.inset(bar.shades[i], frame, -TB.snap(bar, step[1]))
        end
    end
    TB.inset(bar.track, frame, inset)
    TB.inset(bar.flash, frame, inset)

    local tall = height - 2 * inset
    local step = (width - 2 * inset + line) / jobGauge.MAX
    local x = inset
    for i, c in ipairs(bar.cells) do
        local after = TB.snap(bar, inset + i * step)
        local wide = after - line - x
        span(c.full, frame, x, inset, wide, tall)
        span(c.glow, frame, x, inset, wide, tall)
        if bar.seams[i] then
            span(bar.seams[i], frame, x + wide, inset, line, tall)
        end
        x = after
    end
    if bar.skin == jobGauge.PLATE then
        fitGlow(bar, width, height)
    end
end

local function newPlain(skin)
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:EnableMouse(false)
    frame:Hide()
    local bar = { frame = frame, skin = skin, p = 1, count = -1, rims = {}, shades = {}, cells = {}, seams = {} }
    if skin == jobGauge.PLATE then
        local NP = xiv.Nameplates
        local F, A, cap = NP.FRAME, NP.ART_SIZE, jobGauge.PLATE_GLOW_CAP
        local slices = { { F.x, cap }, { F.x + cap, F.w - 2 * cap }, { F.x + F.w - cap, cap } }
        for i, slice in ipairs(slices) do
            local rim = frame:CreateTexture(nil, "BACKGROUND")
            rim:SetTexture(NP.ART)
            rim:SetTexCoord(slice[1] / A.w, (slice[1] + slice[2]) / A.w, F.y / A.h, (F.y + F.h) / A.h)
            bar.rims[i] = rim
        end
    else
        for i in ipairs(xiv.TargetBar.SHADE) do
            bar.shades[i] = frame:CreateTexture(nil, "BACKGROUND", nil, -i)
        end
        bar.edges = xiv.TargetBar.newEdges(frame, "ARTWORK")
    end

    bar.track = frame:CreateTexture(nil, "BORDER", nil, 0)
    local A = jobGauge.PULSE_ADD
    for i = 1, jobGauge.MAX do
        local cell = { full = frame:CreateTexture(nil, "BORDER", nil, 1), glow = frame:CreateTexture(nil, "BORDER", nil, 2) }
        cell.full:Hide()
        cell.glow:SetColorTexture(A, A, A)
        cell.glow:SetBlendMode("ADD")
        cell.glow:Hide()
        bar.cells[i] = cell
    end
    for i = 1, jobGauge.MAX - 1 do
        bar.seams[i] = frame:CreateTexture(nil, "BORDER", nil, 3)
    end
    bar.flash = frame:CreateTexture(nil, "OVERLAY")
    bar.flash:SetColorTexture(1, 1, 1)
    bar.flash:SetBlendMode("ADD")
    bar.flash:Hide()
    bar.spend = { bar.flash }

    bar.pulsing = { bar = bar, run = pulse }
    bar.spending = { bar = bar, run = spent }
    frame:SetScript("OnSizeChanged", function(_, width, height)
        fitPlain(bar, width, height)
    end)
    frame:SetScript("OnShow", function()
        throb(bar)
    end)
    return bar
end

local function paintPlain(bar, style)
    local colors = jobGauge.PLAIN_COLORS[style]
    local c, seam = colors[bar.skin], colors.plate.frame
    local fill = c.fill
    if bar.skin == jobGauge.PLATE then
        local track = xiv.Nameplates.TRACK
        fill = c.core
        bar.track:SetColorTexture(track[1], track[2], track[3], track[4])
        for _, rim in ipairs(bar.rims) do
            rim:SetVertexColor(seam[1], seam[2], seam[3])
        end
    else
        bar.track:SetColorTexture(c.track[1], c.track[2], c.track[3])
        for i, shade in ipairs(bar.shades) do
            shade:SetColorTexture(c.shade[1], c.shade[2], c.shade[3], xiv.TargetBar.SHADE[i][2])
        end
        for _, edge in pairs(bar.edges) do
            edge:SetVertexColor(c.outline[1], c.outline[2], c.outline[3])
        end
    end
    for _, cell in ipairs(bar.cells) do
        cell.full:SetColorTexture(fill[1], fill[2], fill[3])
    end
    for _, texture in ipairs(bar.seams) do
        texture:SetColorTexture(seam[1], seam[2], seam[3])
    end
end

local holder = CreateFrame("Frame", "XIVForeverJobGauge", xiv.Layout.shell("jobGauge"))
holder:SetFrameStrata("LOW")
holder:EnableMouse(false)
holder:Hide()
jobGauge.holder = holder
local main = newSet(holder)
main.frame:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
jobGauge.main = main

jobGauge.rows = { target = newSet(UIParent), plate = newSet(UIParent), param = newSet(UIParent) }
for _, row in pairs(jobGauge.rows) do
    row.frame:Hide()
end
jobGauge.bars = { target = newBar(), plate = newBar() }
jobGauge.plains = { target = newPlain("target"), plate = newPlain(jobGauge.PLATE) }

local listener = CreateFrame("Frame")

local function lookFor(class)
    local style = xiv.setting("jobGaugeStyle")
    if style == jobGauge.CLASS then
        return jobGauge.BY_CLASS[class]
    end
    return style
end

local function pipsFor(style)
    local pips = xiv.setting("jobGaugePips")
    if pips == jobGauge.BY_STYLE then
        return jobGauge.SIMPLE[style]
    end
    return pips
end

local function mainLook(class)
    local style = lookFor(class)
    if xiv.setting("jobGaugeMode") == "simple" then
        return pipsFor(style), jobGauge.TINT[style]
    end
    return style, jobGauge.WHITE
end

local function combo()
    local _, token = UnitPowerType("player")
    return xiv.isSecret(token) or token == jobGauge.CAT
end

function jobGauge.owned(class)
    return jobGauge.BY_CLASS[class] ~= nil
end

function jobGauge.has()
    return jobGauge.class == "ROGUE" or jobGauge.class == "DRUID" and combo()
end

local function read()
    return xiv.ask(GetComboPoints, "player", "target") or 0
end

local function lookOf(key)
    return xiv.setting(jobGauge.ROW_LOOK[key])
end

local function pipped(look)
    return look ~= jobGauge.LIMIT and look ~= jobGauge.PLAIN
end

local function shapeFor(key, style)
    local look = lookOf(key)
    if look == jobGauge.SAME or not pipped(look) then
        return pipsFor(style)
    end
    return look
end

local function rowGap(key)
    return xiv.setting(jobGauge.ROW_GAP[key])
end

local function targetPlate()
    local plate = C_NamePlate.GetNamePlateForUnit("target")
    if not plate then
        return nil
    end
    local view = xiv.Nameplates.views[plate]
    if not view or not view.unit then
        return nil
    end
    return view
end

local function seenHeight(row)
    local seen = row.look.seen
    return (seen[4] - seen[2]) * T
end

local function rowScale(key)
    return xiv.setting(jobGauge.ROW_SIZE[key]) / 100
end

local function placeTargetRow(row)
    local s = rowScale("target")
    local seen = row.look.seen
    local gauge = xiv.TargetBar.target.gauge.frame
    row.frame:SetParent(xiv.TargetBar.target.holder)
    row.frame:SetScale(s)
    row.frame:ClearAllPoints()
    row.frame:SetPoint("TOPLEFT", gauge, "BOTTOMLEFT", -seen[1] * T, -rowGap("target") / s + seen[2] * T)
end

local function placePlateRow(row, view)
    local s = rowScale("plate")
    local seen = row.look.seen
    local left, right = seen[1] * T, (jobGauge.CELL - seen[3]) * T
    local y = -rowGap("plate") / s + seen[2] * T
    local bar = view.bar.frame

    row.frame:SetParent(bar)
    row.frame:SetScale(s)
    row.frame:ClearAllPoints()
    local align = xiv.setting("comboPlateAlign")
    if align == jobGauge.LEFT then
        row.frame:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", -left, y)
    elseif align == jobGauge.RIGHT then
        row.frame:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", right, y)
    else
        row.frame:SetPoint("TOP", bar, "BOTTOM", (right - left) / 2, y)
    end
end

local function placeParamRow(row, mode)
    local s = rowScale("param")
    local seen = row.look.seen
    local tp = xiv.ParameterBar.live.gauges.tp
    row.frame:SetParent(tp.frame)
    row.frame:SetScale(s)
    row.frame:ClearAllPoints()
    if mode == jobGauge.UNDER then
        row.frame:SetPoint("LEFT", tp.label.fs, "RIGHT", jobGauge.GAP / s - seen[1] * T, 0)
        return
    end
    row.frame:SetPoint("LEFT", tp.frame, "RIGHT", jobGauge.GAP / s - seen[1] * T, 0)
end

local function barHeight()
    local seen = jobGauge.BAR.seen
    return (seen[2] - seen[1]) * T
end

local function underGauge(bar, gauge, s, gap)
    bar.frame:SetScale(s)
    bar.p = xiv.Layout.pixels(bar.frame)
    local y = -xiv.Layout.snap(gap / s - jobGauge.BAR.seen[1] * T, bar.p)
    bar.frame:ClearAllPoints()
    bar.frame:SetPoint("TOPLEFT", gauge, "BOTTOMLEFT", 0, y)
    bar.frame:SetPoint("TOPRIGHT", gauge, "BOTTOMRIGHT", 0, y)
    fitBar(bar, gauge:GetWidth() / s)
end

local function underPlain(bar, gauge, key, align)
    bar.p = xiv.Layout.pixels(bar.frame)
    local snap = xiv.TargetBar.snap
    local width = snap(bar, gauge:GetWidth() * xiv.setting(jobGauge.ROW_WIDTH[key]) / 100)
    local height = snap(bar, gauge:GetHeight() * rowScale(key))
    local side = jobGauge.SIDE[align]
    bar.frame:SetSize(width, height)
    bar.frame:ClearAllPoints()
    bar.frame:SetPoint("TOP" .. side, gauge, "BOTTOM" .. side, 0, -snap(bar, rowGap(key)))
    fitPlain(bar, width, height)
end

local function placePlateBar(bar, view)
    bar.frame:SetParent(view.bar.frame)
    underGauge(bar, view.bar.frame, rowScale("plate"), rowGap("plate"))
end

local function placePlatePlain(bar, view)
    bar.frame:SetParent(view.bar.frame)
    underPlain(bar, view.bar.frame, "plate", xiv.setting("comboPlateAlign"))
end

local function placeTargetPlain()
    local TB = xiv.TargetBar.target
    local bar = jobGauge.plains.target
    bar.frame:SetParent(TB.holder)
    underPlain(bar, TB.gauge.frame, "target", jobGauge.LEFT)
end

local function targetDrop(tall, on)
    if not on then
        return 0
    end
    local TB = xiv.TargetBar
    local below = TB.SLOT.y - TB.BAR.h
    return math.max(0, rowGap("target") + tall + jobGauge.GAP - below)
end

local function setDrop(drop)
    local target = xiv.TargetBar.target
    if target.drop == drop then
        return
    end
    target.drop = drop
    xiv.TargetBar.layout()
end

local function placeTarget(on)
    local look, s = lookOf("target"), rowScale("target")
    local TB = xiv.TargetBar.target
    local gauge, gap = TB.gauge.frame, rowGap("target")
    if look == jobGauge.LIMIT then
        local bar = jobGauge.bars.target
        setDrop(targetDrop(barHeight() * s, on))
        bar.frame:SetParent(TB.holder)
        underGauge(bar, gauge, s, gap)
        return
    end
    if look == jobGauge.PLAIN then
        setDrop(targetDrop(gauge:GetHeight() * s, on))
        placeTargetPlain()
        return
    end
    local row = jobGauge.rows.target
    setDrop(targetDrop(seenHeight(row) * s, on))
    placeTargetRow(row)
end

local function hangCast(view, tall)
    local last = jobGauge.hung
    if last and last ~= view then
        xiv.Nameplates.hang(last, 0)
    end
    jobGauge.hung = view
    if view then
        xiv.Nameplates.hang(view, rowGap("plate") + tall)
    end
end

local function showPlateRow()
    local row, bar, plain = jobGauge.rows.plate, jobGauge.bars.plate, jobGauge.plains.plate
    local view = xiv.setting("comboPlate") and xiv.Nameplates.on and jobGauge.has() and targetPlate()
    if not view then
        row.frame:Hide()
        bar.frame:Hide()
        plain.frame:Hide()
        hangCast(nil, 0)
        return
    end
    local look, s = lookOf("plate"), rowScale("plate")
    if look == jobGauge.LIMIT then
        placePlateBar(bar, view)
        hangCast(view, barHeight() * s)
    elseif look == jobGauge.PLAIN then
        placePlatePlain(plain, view)
        hangCast(view, view.bar.frame:GetHeight() * s)
    else
        placePlateRow(row, view)
        hangCast(view, seenHeight(row) * s)
    end
    row.frame:SetShown(pipped(look))
    bar.frame:SetShown(look == jobGauge.LIMIT)
    plain.frame:SetShown(look == jobGauge.PLAIN)
end

function jobGauge.chimeKey(key)
    if key == jobGauge.BY_STYLE then
        return jobGauge.CHIME[lookFor(jobGauge.class)]
    end
    return key
end

local function sound(key)
    if key == jobGauge.SILENT or not xiv.setting("sounds") then
        return
    end
    PlaySoundFile(xiv.soundPath(xiv.SOUND_BY_KEY[key]), "SFX")
end

local function chime(count)
    local full = jobGauge.chimeKey(xiv.setting("comboSound"))
    if count == jobGauge.MAX and full ~= jobGauge.SILENT then
        sound(full)
        return
    end
    sound(xiv.setting("comboPointSound"))
end

local function update(still)
    local count = read()
    if not still and count > jobGauge.heard then
        chime(count)
    end
    jobGauge.heard = count

    if holder:IsShown() then
        local shown = count
        if count == 0 and GetTime() < jobGauge.previewUntil then
            shown = jobGauge.SAMPLE
        end
        light(main, shown, still)
    end
    for _, row in pairs(jobGauge.rows) do
        if row.frame:IsShown() then
            light(row, count, still)
        end
    end
    for _, bar in pairs(jobGauge.bars) do
        if bar.frame:IsShown() then
            lightBar(bar, count, still)
        end
    end
    for _, bar in pairs(jobGauge.plains) do
        if bar.frame:IsShown() then
            lightBar(bar, count, still)
        end
    end
end

local function listen(on)
    listener:UnregisterAllEvents()
    if not on then
        return
    end
    for _, event in ipairs(jobGauge.UNIT_EVENTS) do
        pcall(listener.RegisterUnitEvent, listener, event, "player")
    end
end

function jobGauge.layout()
    xiv.Layout.place(holder, "jobGauge")
    holder:SetAlpha(1 - xiv.setting("jobGaugeAlpha") / 100)
end

xiv.Layout.add("jobGauge", holder)

local function show()
    local has = jobGauge.has()
    local previewing = GetTime() < jobGauge.previewUntil
    holder:SetShown(xiv.setting("jobGauge") and (has or previewing))

    local rows, look = jobGauge.rows, lookOf("target")
    local onTarget = xiv.setting("comboTarget") and xiv.TargetBar.shows() and has
    rows.target.frame:SetShown(onTarget and pipped(look))
    jobGauge.bars.target.frame:SetShown(onTarget and look == jobGauge.LIMIT)
    jobGauge.plains.target.frame:SetShown(onTarget and look == jobGauge.PLAIN)
    local mode = xiv.setting("comboParam")
    local onParam = mode ~= "off" and xiv.ParameterBar.shows() and has
    rows.param.frame:SetShown(onParam)
    xiv.ParameterBar.valueRight(onParam and mode == jobGauge.UNDER)
    showPlateRow()
    update(true)
end

local function stop()
    holder:Hide()
    for _, row in pairs(jobGauge.rows) do
        row.frame:Hide()
    end
    for _, bar in pairs(jobGauge.bars) do
        bar.frame:Hide()
    end
    for _, bar in pairs(jobGauge.plains) do
        bar.frame:Hide()
    end
    setDrop(0)
    xiv.ParameterBar.valueRight(false)
    listen(false)
end

function jobGauge.refresh()
    local _, class = UnitClass("player")
    jobGauge.class = class
    if not jobGauge.owned(class) then
        stop()
        return
    end

    dress(main, mainLook(class))
    local style = lookFor(class)
    local tint = jobGauge.TINT[style]
    for key, row in pairs(jobGauge.rows) do
        dress(row, shapeFor(key, style), tint)
    end
    for _, bar in pairs(jobGauge.plains) do
        paintPlain(bar, style)
    end
    holder:SetSize(main.look.w * T, main.look.h * T)
    jobGauge.layout()

    placeTarget(xiv.setting("comboTarget") and xiv.TargetBar.shows())
    local mode = xiv.setting("comboParam")
    if mode ~= "off" then
        placeParamRow(jobGauge.rows.param, mode)
    end
    listen(true)
    show()
end

function jobGauge.changed()
    jobGauge.refresh()
end

function jobGauge.preview()
    jobGauge.previewUntil = GetTime() + jobGauge.PREVIEW
    jobGauge.refresh()
    C_Timer.After(jobGauge.PREVIEW, jobGauge.refresh)
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetPoint("CENTER", stage, "CENTER")
    local set = newSet(root)
    set.frame:SetPoint("TOPLEFT", root, "TOPLEFT", 0, 0)
    return { root = root, set = set }
end

function jobGauge.sample(stage)
    local _, class = UnitClass("player")
    if not xiv.setting("jobGauge") or not jobGauge.owned(class) then
        return nil
    end
    local panel = jobGauge.panel
    if not panel then
        panel = newPanel(stage)
        jobGauge.panel = panel
    end

    dress(panel.set, mainLook(class))
    light(panel.set, jobGauge.SAMPLE)
    local look = panel.set.look
    local width, height = look.w * T, look.h * T

    local P = jobGauge.PANEL
    local unit = holder:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit),
        (stage:GetHeight() - 2 * P.pad) / (height * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local root = panel.root
    root:SetSize(width, height)
    root:SetScale(zoom * unit)
    return root, zoom
end

listener:SetScript("OnEvent", function(_, event, _, kind)
    if event == "UNIT_DISPLAYPOWER" then
        show()
        return
    end
    if kind == jobGauge.COMBO then
        update()
    end
end)

local function retarget()
    if not jobGauge.owned(jobGauge.class) then
        return
    end
    showPlateRow()
    update(true)
end

NamePlateDriverFrame:HookScript("OnEvent", function(_, event, unit)
    if event ~= "NAME_PLATE_UNIT_ADDED" and event ~= "NAME_PLATE_UNIT_REMOVED" then
        return
    end
    if UnitIsUnit(unit, "target") then
        retarget()
    end
end)

local function adoptBar()
    local db = xiv.db()
    if db.comboBar then
        db.comboTargetLook = db.comboTargetLook or jobGauge.LIMIT
        db.comboPlateLook = db.comboPlateLook or jobGauge.LIMIT
    end
    db.comboBar = nil
end

xiv.TargetBar.target.gauge.frame:HookScript("OnSizeChanged", function()
    if jobGauge.owned(jobGauge.class) and lookOf("target") == jobGauge.PLAIN then
        placeTargetPlain()
    end
end)

xiv.onLoad(function()
    adoptBar()
    jobGauge.refresh()
end)

xiv.on("PLAYER_TARGET_CHANGED", retarget)
xiv.on("COMBO_TARGET_CHANGED", retarget)
xiv.on("PLAYER_ENTERING_WORLD", jobGauge.refresh)
xiv.on("UI_SCALE_CHANGED", jobGauge.layout)
xiv.on("DISPLAY_SIZE_CHANGED", jobGauge.layout)
