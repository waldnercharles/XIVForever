local _, xiv = ...

local tr = xiv.text

local layout = {}
xiv.Layout = layout

layout.UI_HEIGHT = 768
layout.CLEAR_GAP = 12
layout.EDGE = 24
layout.CORNER_GAP = 24
layout.TEXEL = 0.5
layout.VERSION = 3
layout.POINTS = {
    { value = "TOPLEFT", label = tr("Top left") },
    { value = "TOP", label = tr("Top") },
    { value = "TOPRIGHT", label = tr("Top right") },
    { value = "LEFT", label = tr("Left") },
    { value = "CENTER", label = tr("Center") },
    { value = "RIGHT", label = tr("Right") },
    { value = "BOTTOMLEFT", label = tr("Bottom left") },
    { value = "BOTTOM", label = tr("Bottom") },
    { value = "BOTTOMRIGHT", label = tr("Bottom right") },
}
layout.SIDES = {
    TOPLEFT = { -1, 1 }, TOP = { 0, 1 }, TOPRIGHT = { 1, 1 },
    LEFT = { -1, 0 }, CENTER = { 0, 0 }, RIGHT = { 1, 0 },
    BOTTOMLEFT = { -1, -1 }, BOTTOM = { 0, -1 }, BOTTOMRIGHT = { 1, -1 },
}
layout.AT_SIDES = {}
for point, side in pairs(layout.SIDES) do
    layout.AT_SIDES[side[1]] = layout.AT_SIDES[side[1]] or {}
    layout.AT_SIDES[side[1]][side[2]] = point
end
layout.PREFIXES = { "xhb", "xhbWXL", "xhbWXR", "target", "focus", "status", "party", "castBar", "param", "exp", "rested" }
layout.OLD_KEYS = { "statusRight", "statusTop", "xhbButton", "xhbButtonGap", "xhbDiamondGap", "xhbSideGap",
    "xhbTopSpread", "xhbTopRise" }
for _, prefix in ipairs(layout.PREFIXES) do
    for _, key in ipairs({ "At", "X", "Y" }) do
        layout.OLD_KEYS[#layout.OLD_KEYS + 1] = prefix .. key
    end
end

layout.frames = {}
layout.shells = {}
layout.obstacles = {}

function layout.pixels(frame)
    local _, height = GetPhysicalScreenSize()
    return frame:GetEffectiveScale() * height / layout.UI_HEIGHT
end

function layout.snap(units, p)
    return math.floor(units * p + 0.5) / p
end

function layout.line(units, p)
    return math.max(1, math.floor(units * p + 0.5)) / p
end

function layout.align(frame, side)
    local p = layout.pixels(frame)
    local edge = side == "RIGHT" and frame:GetRight() or frame:GetLeft()
    local top = frame:GetTop()
    local point, relative, relativePoint, x, y = frame:GetPoint(1)
    frame:SetPoint(point, relative, relativePoint, x + layout.snap(edge, p) - edge, y + layout.snap(top, p) - top)
end

function layout.scale(prefix)
    local k = xiv.setting(prefix .. "Scale") / 100
    assert(k > 0)
    return k
end

local mover = CreateFrame("Frame")
mover:Hide()

function layout.touch()
    mover:Show()
end

function layout.whenMoved(run)
    mover:SetScript("OnUpdate", function()
        mover:Hide()
        run()
    end)
end

function layout.anchor(frame, prefix, k)
    local point = xiv.setting(prefix .. "At")
    frame:ClearAllPoints()
    frame:SetPoint(point, UIParent, point, xiv.setting(prefix .. "X") / k, xiv.setting(prefix .. "Y") / k)
    layout.touch()
end

function layout.place(frame, prefix)
    local k = layout.scale(prefix)
    frame:SetScale(k)
    layout.anchor(frame, prefix, k)
    return k
end

function layout.newStrip(owner, layer, piece, crop, sublevel)
    return { piece = piece, crop = crop, left = owner:CreateTexture(nil, layer, nil, sublevel),
        center = owner:CreateTexture(nil, layer, nil, sublevel), right = owner:CreateTexture(nil, layer, nil, sublevel) }
end

function layout.fitStrip(strip, holder, p)
    local T, piece, crop = layout.TEXEL, strip.piece, strip.crop
    local x, y = layout.snap(piece.cellX * T, p), layout.snap(piece.cellY * T, p)
    local cap, tall = layout.snap(piece.cap * T, p), layout.snap(piece.h * T, p)
    local left, center, right = strip.left, strip.center, strip.right

    crop(left, piece.x, piece.y, cap / T, tall / T)
    left:SetPoint("TOPLEFT", holder, "TOPLEFT", x, -y)
    left:SetSize(cap, tall)
    crop(right, piece.x + piece.w - cap / T, piece.y, cap / T, tall / T)
    right:SetPoint("TOPRIGHT", holder, "TOPRIGHT", -x, -y)
    right:SetSize(cap, tall)
    crop(center, piece.x + piece.cap, piece.y, piece.w - 2 * piece.cap, tall / T)
    center:SetPoint("TOPLEFT", left, "TOPRIGHT", 0, 0)
    center:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT", 0, 0)
end

function layout.span(point, axis, step)
    local side = layout.SIDES[point][axis]
    local size = axis == 1 and UIParent:GetWidth() or UIParent:GetHeight()
    if side == 0 then
        local half = math.floor(size / 2 / step) * step
        return -half, half
    end
    local full = math.floor(size / step) * step
    if side < 0 then
        return 0, full
    end
    return -full, 0
end

function layout.range(prefix, axis, step)
    return function()
        return layout.span(xiv.setting(prefix .. "At"), axis, step)
    end
end

function layout.fixed(point, axis, step)
    return function()
        return layout.span(point, axis, step)
    end
end

function layout.add(prefix, frame)
    layout.frames[prefix] = frame
end

function layout.shell(prefix)
    local shell = CreateFrame("Frame", nil, UIParent)
    shell:SetAllPoints()
    layout.shells[prefix] = shell
    return shell
end

local function overlaps(frame, region)
    local scale = UIParent:GetEffectiveScale()
    local k = frame:GetEffectiveScale() / scale
    local left, bottom, width, height = frame:GetRect()

    local r = region:GetEffectiveScale() / scale
    local rLeft, rBottom, rWidth, rHeight = region:GetRect()

    return left * k < (rLeft + rWidth) * r and rLeft * r < (left + width) * k
        and bottom * k < (rBottom + rHeight) * r and rBottom * r < (bottom + height) * k
end

function layout.yieldTo(region)
    for prefix, shell in pairs(layout.shells) do
        local frame = layout.frames[prefix]
        shell:SetAlpha((region and frame:IsVisible() and overlaps(frame, region)) and 0 or 1)
    end
end

function layout.clearOf(frame, prefix, obstacle)
    if not obstacle:IsVisible() then
        return
    end
    local scale = UIParent:GetEffectiveScale()
    local k = frame:GetEffectiveScale() / scale
    local left, bottom, width, height = frame:GetRect()

    local o = obstacle:GetEffectiveScale() / scale
    local oLeft, oBottom, oWidth, oHeight = obstacle:GetRect()

    local across = math.min((left + width) * k, (oLeft + oWidth) * o) - math.max(left * k, oLeft * o)
    local top = (bottom + height) * k
    if across <= 0 or top <= oBottom * o or bottom * k >= (oBottom + oHeight) * o then
        return
    end

    local drop = top - oBottom * o + layout.CLEAR_GAP
    local point = xiv.setting(prefix .. "At")
    frame:SetPoint(point, UIParent, point, xiv.setting(prefix .. "X") / k, (xiv.setting(prefix .. "Y") - drop) / k)
end

function layout.obstruct(region, counts, above, below)
    layout.obstacles[#layout.obstacles + 1] = { region = region, counts = counts or region.IsShown, above = above or 0,
        below = below or 0 }
end

local found = { [0] = { far = layout.EDGE, top = layout.EDGE } }

local function findObstacles(point)
    local side = layout.SIDES[point]
    local wide, high = UIParent:GetWidth(), UIParent:GetHeight()
    local scale = UIParent:GetEffectiveScale()
    local edge, gap = layout.EDGE, layout.CORNER_GAP

    local count = 0
    for _, obstacle in ipairs(layout.obstacles) do
        local region = obstacle.region
        local left, bottom, width, height = region:GetRect()
        if left and obstacle.counts(region) then
            local k = region:GetEffectiveScale() / scale
            left, bottom = left * k, (bottom - obstacle.below) * k
            width, height = width * k, (height + obstacle.above + obstacle.below) * k

            obstacle.near = (side[1] < 0 and left or wide - left - width) - gap
            obstacle.far = math.max(edge, obstacle.near + width + 2 * gap)
            obstacle.low = (side[2] < 0 and bottom or high - bottom - height) - gap
            obstacle.top = math.max(edge, obstacle.low + height + 2 * gap)

            count = count + 1
            found[count] = obstacle
        end
    end
    return count
end

local function isFree(count, x, y, w, h)
    for i = 1, count do
        local o = found[i]
        if x < o.far and x + w > o.near and y < o.top and y + h > o.low then
            return false
        end
    end
    return true
end

local function roomAt(count, x, y, least, band)
    local far = UIParent:GetWidth() - layout.EDGE
    for i = 1, count do
        local o = found[i]
        if y < o.top and y + band > o.low and o.near - x >= least then
            far = math.min(far, o.near)
        end
    end
    return far - x
end

function layout.settle(point, least, line, band)
    local count = findObstacles(point)
    local lastX = UIParent:GetWidth() - layout.EDGE - least
    local lastY = UIParent:GetHeight() - layout.EDGE - line

    local bestX, bestY, best = layout.EDGE, layout.EDGE, math.huge
    for i = 0, count do
        local x = found[i].far
        for j = 0, count do
            local y = found[j].top
            local cost = x * x + 4 * y * y
            if cost < best and x <= lastX and y <= lastY and isFree(count, x, y, least, line) then
                bestX, bestY, best = x, y, cost
            end
        end
    end
    return bestX, bestY, roomAt(count, bestX, bestY, least, band)
end

local function pointOf(left, bottom, width, height, point)
    local side = layout.SIDES[point]
    return left + width * (side[1] + 1) / 2, bottom + height * (side[2] + 1) / 2
end

local function third(fraction)
    if fraction < 1 / 3 then
        return -1
    end
    if fraction > 2 / 3 then
        return 1
    end
    return 0
end

function layout.nearest(frame)
    local k = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local left, bottom, width, height = frame:GetRect()
    local x = (left + width / 2) * k / UIParent:GetWidth()
    local y = (bottom + height / 2) * k / UIParent:GetHeight()
    return layout.AT_SIDES[third(x)][third(y)]
end

function layout.reanchor(prefix)
    local frame = layout.frames[prefix]
    local point = xiv.setting(prefix .. "At")
    local left, bottom, width, height = frame:GetRect()
    if left == nil then
        xiv.Options.set(prefix .. "X", 0)
        xiv.Options.set(prefix .. "Y", 0)
        return
    end

    local k = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local fx, fy = pointOf(left * k, bottom * k, width * k, height * k, point)
    local sx, sy = pointOf(0, 0, UIParent:GetWidth(), UIParent:GetHeight(), point)
    xiv.Options.set(prefix .. "X", fx - sx)
    xiv.Options.set(prefix .. "Y", fy - sy)
end

xiv.onLoad(function()
    local db = xiv.db()
    if db.layoutVersion == layout.VERSION then
        return
    end
    for _, key in ipairs(layout.OLD_KEYS) do
        db[key] = nil
    end
    db.layoutVersion = layout.VERSION
end)
