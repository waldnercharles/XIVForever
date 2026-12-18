local _, xiv = ...

local rested = {}
xiv.Rested = rested

rested.TEXTURE = xiv.MEDIA .. "Textures\\Rested"
rested.COORDS = { 0, 23 / 32, 0, 24 / 32 }
rested.ASPECT = 23 / 24
rested.SIZE = 24
rested.AT_BAR = { x = 16, y = -8.3 }
rested.PREVIEW = 3
rested.PANEL = { pad = 16, zoom = 3 }

rested.previewUntil = 0
rested.panel = nil

local function newMoon(frame)
    local moon = frame:CreateTexture(nil, "ARTWORK")
    moon:SetAllPoints(frame)
    moon:SetTexture(rested.TEXTURE)
    moon:SetTexCoord(rested.COORDS[1], rested.COORDS[2], rested.COORDS[3], rested.COORDS[4])
    return moon
end

local shell = xiv.Layout.shell("rested")
local frame = CreateFrame("Frame", "XIVForeverRested", shell)
frame:SetFrameStrata("MEDIUM")
frame:EnableMouse(false)
frame:Hide()
rested.frame = frame
newMoon(frame)

local function moonSize(unit)
    local size = rested.SIZE * xiv.setting("restedSize") / 100 * unit
    return size * rested.ASPECT, size
end

local function attached()
    local bar = xiv.ExpBar
    return bar.on and bar.live.holder:IsShown()
end

function rested.layout()
    frame:ClearAllPoints()
    if attached() then
        local holder = xiv.ExpBar.live.holder
        frame:SetParent(holder)
        frame:SetSize(moonSize(1))
        frame:SetPoint("CENTER", holder, "RIGHT", rested.AT_BAR.x, rested.AT_BAR.y)
        return
    end

    frame:SetParent(shell)
    frame:SetSize(moonSize(xiv.Layout.unit()))
    xiv.Layout.anchor(frame, "rested", 1)
end

function rested.refresh()
    rested.layout()
    local shown = xiv.setting("restedMoon") and (IsResting() or GetTime() < rested.previewUntil)
    frame:SetShown(shown and true or false)
end

function rested.preview()
    rested.previewUntil = GetTime() + rested.PREVIEW
    rested.refresh()
    C_Timer.After(rested.PREVIEW, rested.refresh)
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetPoint("CENTER", stage, "CENTER")
    return { root = root, moon = newMoon(root) }
end

function rested.sample(stage)
    if not xiv.setting("restedMoon") then
        return nil
    end
    local panel = rested.panel
    if not panel then
        panel = newPanel(stage)
        rested.panel = panel
    end

    local P = rested.PANEL
    local width, height = moonSize(xiv.Layout.unit())
    local unit = frame:GetEffectiveScale() / stage:GetEffectiveScale()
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

xiv.onLoad(rested.refresh)

xiv.Layout.add("rested", frame)
xiv.ExpBar.live.holder:HookScript("OnShow", rested.layout)
xiv.ExpBar.live.holder:HookScript("OnHide", rested.layout)

xiv.on("PLAYER_UPDATE_RESTING", rested.refresh)
xiv.on("PLAYER_ENTERING_WORLD", rested.refresh)
xiv.on("UI_SCALE_CHANGED", rested.layout)
xiv.on("DISPLAY_SIZE_CHANGED", rested.layout)
