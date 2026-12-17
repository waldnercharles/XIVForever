local _, xiv = ...

local trails = {}
xiv.Trails = trails

trails.HOLD = 0.25
trails.DRAIN = 0.23
trails.GROW = 0.25
trails.WHITE = "Interface\\Buttons\\WHITE8X8"
trails.ART = xiv.MEDIA .. "Textures\\Trails"
trails.ART_WIDTH = 512
trails.ART_HEIGHT = 128
trails.ART_SCALE = 0.5
trails.ORANGE = { x = 0, y = 0, w = 296, h = 16, top = 0, bottom = 0, left = 0, right = 0 }
trails.CYAN = { x = 0, y = 16, w = 296, h = 16, top = 0, bottom = 0, left = 0, right = 0 }
trails.TARGET_GLOW = { x = 0, y = 36, w = 16, h = 62, top = 31, bottom = 21, left = 4, right = 4 }
trails.PARTY_GLOW = { x = 20, y = 36, w = 20, h = 88, top = 41, bottom = 37, left = 4, right = 4 }
trails.LOOKS = {
    parameter = { loss = trails.ORANGE, gain = trails.CYAN },
    party = { loss = trails.PARTY_GLOW, gain = trails.PARTY_GLOW },
    target = { loss = trails.TARGET_GLOW },
}

trails.pending = {}
trails.count = 0

local IMMEDIATE = Enum.StatusBarInterpolation.Immediate
local REMAINING = Enum.StatusBarTimerDirection.RemainingTime

local function newBar(owner)
    local bar = CreateFrame("StatusBar", nil, owner)
    bar:SetStatusBarTexture(trails.WHITE)
    bar:SetStatusBarColor(0, 0, 0, 0)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    return bar
end

local function newClip(holder, level)
    local clip = CreateFrame("Frame", nil, holder)
    clip:SetClipsChildren(true)
    clip:SetFrameLevel(level)
    return clip
end

local function crop(texture, left, right, y, h)
    texture:SetTexture(trails.ART)
    texture:SetTexCoord(left / trails.ART_WIDTH, right / trails.ART_WIDTH, y / trails.ART_HEIGHT,
        (y + h) / trails.ART_HEIGHT)
end

local function glow(owner, left, right, y, h)
    local texture = owner:CreateTexture(nil, "ARTWORK")
    texture:SetBlendMode("ADD")
    crop(texture, left, right, y, h)
    return texture
end

local function newBox(owner)
    local level = owner:GetFrameLevel()
    local clip = CreateFrame("Frame", nil, owner)
    clip:SetClipsChildren(true)
    clip:SetFrameLevel(level)
    local box = CreateFrame("Frame", nil, clip)
    box:SetAllPoints(clip)
    box:SetFrameLevel(level)
    return clip, box
end

local function band(owner, body, edge, piece, y, h)
    local scale = trails.ART_SCALE
    local column = piece.x + piece.left + (piece.w - piece.left - piece.right) / 2

    local middle = glow(body, column, column, y, h)

    local cap = glow(owner, piece.x + piece.w - piece.right, piece.x + piece.w, y, h)
    cap:SetPoint("TOPLEFT", middle, "TOPRIGHT", 0, 0)
    cap:SetPoint("BOTTOMRIGHT", middle, "BOTTOMRIGHT", piece.right * scale, 0)

    local fade = glow(edge, piece.x, piece.x + piece.left, y, h)
    fade:SetPoint("TOPLEFT", middle, "TOPLEFT", 0, 0)
    fade:SetPoint("BOTTOMRIGHT", middle, "BOTTOMLEFT", piece.left * scale, 0)

    return middle
end

local function span(owner, bound, left, leftPoint, right, piece, under)
    if piece.top == 0 then
        local core = owner:CreateTexture(nil, "ARTWORK")
        core:SetPoint("TOPLEFT", left, leftPoint, 0, 0)
        core:SetPoint("BOTTOMRIGHT", right, "BOTTOMRIGHT", 0, 0)
        crop(core, piece.x, piece.x + piece.w, piece.y, piece.h)
        return
    end

    local scale = trails.ART_SCALE
    local bodyClip, body = newBox(owner)
    bodyClip:SetPoint("TOPLEFT", left, leftPoint, piece.left * scale, piece.top * scale)
    bodyClip:SetPoint("BOTTOMRIGHT", bound, "BOTTOMRIGHT", 0, 0)
    local edgeClip, edge = newBox(owner)
    edgeClip:SetPoint("TOPLEFT", left, leftPoint, 0, piece.top * scale)
    edgeClip:SetPoint("BOTTOMRIGHT", right, "BOTTOMRIGHT", 0, -piece.bottom * scale)

    local coreY = piece.y + piece.top
    local coreRows = piece.h - piece.top - piece.bottom
    local belowY = coreY + coreRows

    local core = band(owner, body, edge, piece, coreY, coreRows)
    core:SetPoint("TOPLEFT", left, leftPoint, 0, 0)
    core:SetPoint("BOTTOMRIGHT", right, "BOTTOMRIGHT", 0, 0)

    local above = band(owner, body, edge, piece, piece.y, piece.top)
    above:SetPoint("BOTTOMLEFT", core, "TOPLEFT", 0, 0)
    above:SetPoint("TOPRIGHT", core, "TOPRIGHT", 0, piece.top * scale)

    local below = band(owner, body, edge, piece, belowY, piece.bottom)
    below:SetPoint("TOPLEFT", core, "BOTTOMLEFT", 0, 0)
    below:SetPoint("BOTTOMRIGHT", core, "BOTTOMRIGHT", 0, -piece.bottom * scale)

    if under then
        local fill = edge:CreateTexture(nil, "BACKGROUND")
        fill:SetTexture(trails.WHITE)
        fill:SetPoint("TOPLEFT", core, "TOPLEFT", 0, 0)
        fill:SetPoint("BOTTOMRIGHT", core, "BOTTOMLEFT", piece.left * scale, 0)
        return fill
    end
end

function trails.new(holder, meter, level, look)
    local fillEnd = meter:GetStatusBarTexture()
    local t = { look = look, meter = meter, drainAt = 0, drainEnd = 0, growEnd = 0, prev = 0, queued = false,
        draining = false, drainTime = C_DurationUtil.CreateDuration(), growTime = C_DurationUtil.CreateDuration() }

    local top = newBar(holder)
    top:SetAllPoints(meter)

    local lossClip = newClip(holder, level)
    lossClip:SetPoint("TOPLEFT", fillEnd, "TOPRIGHT", 0, look.loss.top * trails.ART_SCALE)
    lossClip:SetPoint("BOTTOMRIGHT", meter, "BOTTOMRIGHT", look.loss.right * trails.ART_SCALE,
        -look.loss.bottom * trails.ART_SCALE)
    local loss = newBar(lossClip)
    loss:SetPoint("TOPLEFT", fillEnd, "TOPRIGHT", 0, 0)
    loss:SetPoint("BOTTOMRIGHT", top:GetStatusBarTexture(), "BOTTOMRIGHT", 0, 0)
    t.under = span(loss, lossClip, fillEnd, "TOPRIGHT", loss:GetStatusBarTexture(), look.loss, true)
    loss:Hide()
    t.top, t.loss = top, loss

    if not look.gain then
        return t
    end

    local from = newBar(holder)
    from:SetAllPoints(meter)

    local gainClip = newClip(holder, level)
    gainClip:SetPoint("TOPLEFT", meter, "TOPLEFT", 0, look.gain.top * trails.ART_SCALE)
    gainClip:SetPoint("BOTTOMRIGHT", fillEnd, "BOTTOMRIGHT", 0, -look.gain.bottom * trails.ART_SCALE)
    local gain = newBar(gainClip)
    gain:SetReverseFill(true)
    gain:SetPoint("TOPLEFT", from:GetStatusBarTexture(), "TOPRIGHT", 0, 0)
    gain:SetPoint("BOTTOMRIGHT", fillEnd, "BOTTOMRIGHT", 0, 0)
    span(gain, gainClip, gain:GetStatusBarTexture(), "TOPLEFT", fillEnd, look.gain)
    t.from, t.gain = from, gain
    return t
end

local driver = CreateFrame("Frame")
driver:Hide()

local function unqueue(i)
    local pending = trails.pending
    pending[i].queued = false
    pending[i] = pending[trails.count]
    pending[trails.count] = nil
    trails.count = trails.count - 1
end

local function queue(t)
    if t.queued then
        return
    end
    trails.count = trails.count + 1
    trails.pending[trails.count] = t
    t.queued = true
    driver:Show()
end

local function startDrains()
    local now = GetTime()
    local pending = trails.pending

    local i = 1
    while i <= trails.count do
        local t = pending[i]
        if now >= t.drainEnd then
            t.loss:Hide()
            unqueue(i)
        else
            if not t.draining and now >= t.drainAt then
                t.draining = true
                t.drainTime:SetTimeFromStart(t.drainAt, trails.DRAIN)
                t.loss:SetTimerDuration(t.drainTime, IMMEDIATE, REMAINING)
            end
            i = i + 1
        end
    end

    if trails.count == 0 then
        driver:Hide()
    end
end

driver:SetScript("OnUpdate", startDrains)

local function full(bar)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(1)
end

local function empty(bar)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
end

function trails.move(t, max, value)
    local now = GetTime()

    if now >= t.drainEnd then
        t.top:SetMinMaxValues(0, max)
        t.top:SetValue(t.prev)
        full(t.loss)
        if t.under then
            t.under:SetVertexColor(t.meter:GetStatusBarColor())
        end
        t.loss:Show()
        t.draining = false
        t.drainAt = now + trails.HOLD
        t.drainEnd = t.drainAt + trails.DRAIN
        queue(t)
    end

    if t.gain and now >= t.growEnd then
        t.from:SetMinMaxValues(0, max)
        t.from:SetValue(t.prev)
        t.growTime:SetTimeFromStart(now, trails.GROW)
        t.gain:SetTimerDuration(t.growTime, IMMEDIATE, REMAINING)
        t.growEnd = now + trails.GROW
    end

    t.prev = value
end

function trails.reset(t, value)
    if t.queued then
        for i = 1, trails.count do
            if trails.pending[i] == t then
                unqueue(i)
                break
            end
        end
    end

    empty(t.loss)
    t.loss:Hide()
    t.draining = false
    t.drainAt, t.drainEnd = 0, 0
    if t.gain then
        empty(t.gain)
        t.growEnd = 0
    end

    t.prev = value
end
