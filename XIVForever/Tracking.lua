local _, xiv = ...

local tracking = {}
xiv.Tracking = tracking

tracking.OUTSIDE = { 700 / 3, 200, 500 / 3, 400 / 3, 100, 200 / 3 }
tracking.INSIDE = { 150, 120, 90, 60, 40, 25 }
tracking.SHOWN = 0.81
tracking.AWAY = 1000

tracking.home = nil
tracking.ground = nil
tracking.scale = nil

local function reachable()
    return not (InCombatLockdown() and Minimap:IsProtected())
end

local function radii()
    if C_Minimap.GetViewRadius() < tracking.OUTSIDE[Minimap:GetZoom() + 1] - 1 then
        return tracking.INSIDE
    end
    return tracking.OUTSIDE
end

local function drawGround(on)
    if on == tracking.ground then
        return
    end
    tracking.ground = on
    C_Minimap.SetDrawGroundTextures(on)
    C_Minimap.SetIgnoreRotateMinimap(not on)
    if on then
        C_Minimap.ClearMinimapInsetInfo()
        Minimap:SetAlpha(tracking.home.alpha)
    else
        C_Minimap.SetMinimapInsetInfo(0, 360, tracking.AWAY)
        Minimap:SetAlpha(0)
    end
end

local function hush()
    local home = tracking.home
    if Minimap:GetNumChildren() == home.count then
        return
    end
    home.count = Minimap:GetNumChildren()
    for _, child in ipairs({ Minimap:GetChildren() }) do
        if home.children[child] == nil then
            home.children[child] = { alpha = child:GetAlpha(), mouse = child:IsMouseEnabled() }
            child:SetAlpha(0)
            child:EnableMouse(false)
        end
    end
end

function tracking.hold(frame, level, ground)
    if tracking.home == nil then
        if not reachable() then
            return false
        end
        tracking.home = { parent = Minimap:GetParent(), strata = Minimap:GetFrameStrata(), level = Minimap:GetFrameLevel(),
            spot = { Minimap:GetPoint(1) }, scale = Minimap:GetScale(), alpha = Minimap:GetAlpha(), zoom = {}, children = {}, count = 0 }
        Minimap:EnableMouse(false)
        Minimap:EnableMouseWheel(false)
        Minimap:SetParent(frame)
        Minimap:SetFrameLevel(level)
        Minimap:ClearAllPoints()
        Minimap:SetPoint("CENTER", frame, "CENTER")
    end
    drawGround(ground)
    if reachable() then
        hush()
    end
    return true
end

function tracking.step(level)
    local kept, steps = tracking.home.zoom, radii()
    if kept[steps] == nil then
        kept[steps] = Minimap:GetZoom()
    end
    if Minimap:GetZoom() ~= level then
        Minimap:SetZoom(level)
    end
end

function tracking.seat(reach, icons)
    local scale = 2 * reach / Minimap:GetWidth()
    if scale == tracking.scale or not reachable() then
        return
    end
    tracking.scale = scale
    Minimap:SetScale(scale)
    Minimap:SetIconScale(icons / scale)
end

function tracking.closest(most)
    local steps = radii()
    return steps[#steps] / most
end

function tracking.follow(yards, most, icons)
    local steps = radii()
    local level = #steps - 1
    for index, radius in ipairs(steps) do
        if radius / yards - most < 0.01 then
            level = index - 1
            break
        end
    end
    tracking.step(level)

    local reach = C_Minimap.GetViewRadius() / yards
    tracking.seat(reach, icons)
    return reach * tracking.SHOWN
end

function tracking.release()
    local home = tracking.home
    if home == nil or not reachable() then
        return
    end
    drawGround(true)
    for child, was in pairs(home.children) do
        child:SetAlpha(was.alpha)
        child:EnableMouse(was.mouse)
    end

    local outside, inside = home.zoom[tracking.OUTSIDE], home.zoom[tracking.INSIDE]
    if outside then
        SetCVar("minimapZoom", outside)
    end
    if inside then
        SetCVar("minimapInsideZoom", inside)
    end
    Minimap:SetZoom(home.zoom[radii()] or Minimap:GetZoom())

    Minimap:SetParent(home.parent)
    Minimap:SetFrameStrata(home.strata)
    Minimap:SetFrameLevel(home.level)
    Minimap:SetScale(home.scale)
    Minimap:SetIconScale(1)
    Minimap:ClearAllPoints()
    Minimap:SetPoint(unpack(home.spot, 1, 5))
    Minimap:EnableMouse(true)
    Minimap:EnableMouseWheel(true)
    tracking.home, tracking.scale, tracking.ground = nil, nil, nil
end

xiv.on("PLAYER_LOGOUT", tracking.release)
