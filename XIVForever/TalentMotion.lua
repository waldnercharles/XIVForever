local _, xiv = ...

local motion = {}
xiv.TalentMotion = motion

motion.BURST = { size = 72, grow = 1.22, rise = 0.07, fall = 0.42, gold = { 1, 0.86, 0.5 }, green = { 0.5, 1, 0.4 } }
motion.LIGHT = { size = 18, time = 0.28, lap = 4 }
motion.SHAKE = { { 3, 0.04 }, { -6, 0.07 }, { 5, 0.06 }, { -2, 0.05 } }
motion.ROW = 0.05

local W = xiv.Window
local bursts, shakes, lights = {}, {}, {}

local function newBurst(button)
    local B, view = motion.BURST, xiv.CrossbarView
    local F, art = view.FRAME, button:CreateTexture(nil, "OVERLAY", nil, 6)
    art:SetTexture(view.TEXTURES .. F.file)
    art:SetTexCoord(F.glow[1] / F.w, F.glow[2] / F.w, F.glow[3] / F.h, F.glow[4] / F.h)
    art:SetBlendMode("ADD")
    art:SetSize(B.size, B.size)
    art:SetPoint("CENTER", button, "CENTER", 0, 0)
    art:SetAlpha(0)

    local group = art:CreateAnimationGroup()
    local rise, fall, grow = group:CreateAnimation("Alpha"), group:CreateAnimation("Alpha"), group:CreateAnimation("Scale")
    rise:SetFromAlpha(0)
    rise:SetToAlpha(1)
    rise:SetDuration(B.rise)
    fall:SetFromAlpha(1)
    fall:SetToAlpha(0)
    fall:SetStartDelay(B.rise)
    fall:SetDuration(B.fall)
    fall:SetSmoothing("OUT")
    grow:SetScaleFrom(1, 1)
    grow:SetScaleTo(B.grow, B.grow)
    grow:SetDuration(B.rise + B.fall)
    grow:SetSmoothing("OUT")
    return { art = art, group = group }
end

local function newShake(button)
    local group = button:CreateAnimationGroup()
    for index, step in ipairs(motion.SHAKE) do
        local move = group:CreateAnimation("Translation")
        move:SetOffset(step[1], 0)
        move:SetDuration(step[2])
        move:SetOrder(index)
    end
    return group
end

local function newLight(edge)
    local L = motion.LIGHT
    local art = W.talentArt(edge, "OVERLAY", "spark", 3)
    art:SetBlendMode("ADD")
    art:SetSize(L.size, L.size)
    art:SetAlpha(0)
    local group = art:CreateAnimationGroup()
    local move, show = group:CreateAnimation("Translation"), group:CreateAnimation("Alpha")
    move:SetDuration(L.time)
    move:SetSmoothing("IN")
    show:SetFromAlpha(1)
    show:SetToAlpha(1)
    show:SetDuration(L.time)
    local light = { art = art, group = group, move = move, target = nil }
    group:SetScript("OnFinished", function()
        motion.burst(light.target, motion.BURST.gold)
    end)
    return light
end

function motion.burst(button, color)
    bursts[button] = bursts[button] or newBurst(button)
    local burst = bursts[button]
    burst.art:SetVertexColor(color[1], color[2], color[3])
    burst.group:Restart()
end

function motion.shake(button)
    shakes[button] = shakes[button] or newShake(button)
    shakes[button]:Restart()
end

function motion.light(edge, from, to)
    local L = motion.LIGHT
    lights[edge] = lights[edge] or newLight(edge)
    local light = lights[edge]
    local fromX, fromY = from:GetCenter()
    local toX, toY = to:GetCenter()
    light.art:ClearAllPoints()
    local stepX, stepY = toX - fromX, toY - fromY
    local far = math.max(math.abs(stepX), math.abs(stepY))
    local goX, goY = stepX / far, stepY / far
    local start = from:GetWidth() / 2 - L.lap
    light.art:SetPoint("CENTER", from, "CENTER", goX * start, goY * start)
    light.move:SetOffset(goX * (far - 2 * start), goY * (far - 2 * start))
    light.target = to
    light.group:Restart()
end

function motion.sweep(nodes, find)
    for _, learned in ipairs(nodes) do
        C_Timer.After(learned.row * motion.ROW, function()
            local button = find(learned.node)
            if button and button:IsVisible() then
                motion.burst(button, motion.BURST.gold)
            end
        end)
    end
end
