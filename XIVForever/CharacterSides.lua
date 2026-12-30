local _, xiv = ...

local tr = xiv.text

local sides = {}
xiv.CharacterSides = sides

sides.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
sides.SOFT = { 160 / 255, 160 / 255, 160 / 255 }
sides.ART = { "stats", "sets", "titles", "pets" }
sides.TILE = { size = 32, y = 6, pitch = 30, lit = 0.35 }
sides.TEXT = { gap = 2, head = { y = 12, size = 12 }, name = { y = 26.5, size = 14, width = 170 } }
sides.BEST = { x = 270 }
sides.UPDATE = { x = 300, off = 0.4 }
sides.SHOULDER = { y = 40, out = 1 }

local W, G = xiv.Window, xiv.GameWindow
local face = nil
local head, name = nil, nil
local update, best = nil, nil
local last = nil
local shoulders = nil
local right = 0

local function tabAt(index)
    return _G["PaperDollSidebarTab" .. index]
end

local function dressTile(button, art)
    local T = sides.TILE
    local tile = { normal = W.figure(button, "ARTWORK", art), lit = W.figure(button, "HIGHLIGHT", art) }
    tile.lit:SetBlendMode("ADD")
    tile.lit:SetAlpha(T.lit)
    button:SetSize(T.size, T.size)
    tile.normal:SetAllPoints(button)
    tile.lit:SetAllPoints(button)
    return tile
end

local function dressSide(index)
    local button = tabAt(index)
    for _, region in ipairs({ button:GetRegions() }) do
        region:SetAlpha(0)
    end
    dressTile(button, sides.ART[index])
    local ring = W.figure(button, "OVERLAY", "chosen")
    ring:SetAllPoints(button)
    button:SetCheckedTexture(ring)
end

local function placeSides()
    local T, x = sides.TILE, 0
    for index = 1, #sides.ART do
        local button = tabAt(index)
        if button:IsShown() then
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT", face, "TOPLEFT", x, -T.y)
            x = x + T.pitch
        end
    end

    right = x + T.size - T.pitch
    local left = right + sides.TEXT.gap
    head:SetPoint("LEFT", face, "TOPLEFT", left, -sides.TEXT.head.y)
    name:SetPoint("LEFT", face, "TOPLEFT", left, -sides.TEXT.name.y)
    name:SetWidth(sides.BEST.x - left)
end

local function showShoulders()
    local P, shown = sides.SHOULDER, PaperDollFrame.TabIndicators:IsShown() and not xiv.BestGear.shown()
    shoulders.LEFT.frame:SetShown(shown)
    shoulders.RIGHT.frame:SetShown(shown)
    G.placeShoulder(shoulders.LEFT, "TOPLEFT", -P.out, P.y)
    G.placeShoulder(shoulders.RIGHT, "TOPLEFT", right + P.out, P.y)
end

local function wornSet()
    for _, id in ipairs(C_EquipmentSet.GetEquipmentSetIDs()) do
        local _, _, _, worn = C_EquipmentSet.GetEquipmentSetInfo(id)
        if worn then
            return id, true
        end
    end
    if last and C_EquipmentSet.GetEquipmentSetInfo(last) then
        return last, false
    end
    return nil, false
end

local function paint()
    local id, worn = wornSet()
    last = id
    name:SetText(id and C_EquipmentSet.GetEquipmentSetInfo(id) or tr("No gear set"))
    W.ink(name, id and sides.CREAM or sides.SOFT)
    update:SetShown(id ~= nil)
    update:SetEnabled(not worn)
    update:SetAlpha(worn and sides.UPDATE.off or 1)
end

local function save()
    local id = last
    local title = C_EquipmentSet.GetEquipmentSetInfo(id)
    xiv.Ask.open({ owner = CharacterFrame, face = face:GetParent(), back = update, text = tr("Update the gear set %1 with the gear you're wearing now?", title),
        yes = function()
            xiv.GearBest.update(id)
        end })
end

local function newTile(art, x, run, tip)
    local button = CreateFrame("Button", nil, face)
    dressTile(button, art)
    button:SetPoint("TOPLEFT", face, "TOPLEFT", x, -sides.TILE.y)
    button:SetScript("OnClick", run)
    button:SetScript("OnEnter", function()
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetText(tip)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", GameTooltip_Hide)
    return button
end

function sides.best()
    return best
end

function sides.update()
    return update
end

function sides.tab(index)
    return tabAt(index)
end

function sides.arrange()
    placeSides()
    showShoulders()
    paint()
end

function sides.dress(parent)
    local X = sides.TEXT
    face = parent
    for index = 1, #sides.ART do
        dressSide(index)
    end
    local title = xiv.capitals(tr("Gear set"))
    head = W.text(face, "LEFT", X.head.size, sides.SOFT, xiv.labelFont("MiedingerMedium.ttf", title))
    head:SetText(title)
    name = W.text(face, "LEFT", X.name.size, sides.CREAM)

    best = newTile("best", sides.BEST.x, function()
        xiv.BestGear.open(best)
    end, tr("Recommended Gear"))
    update = newTile("update", sides.UPDATE.x, save, tr("Update gear set"))
    update:SetMotionScriptsWhileDisabled(true)

    PaperDollFrame.TabIndicators:SetAlpha(0)
    shoulders = G.newShoulders(face, PaperDollFrame.TabIndicators, showShoulders)
    hooksecurefunc("PaperDollFrame_UpdateSidebarTabs", placeSides)
    for _, event in ipairs({ "EQUIPMENT_SETS_CHANGED", "PLAYER_EQUIPMENT_CHANGED" }) do
        xiv.on(event, function()
            if face:IsVisible() then
                paint()
            end
        end)
    end
    xiv.on("EQUIPMENT_SWAP_FINISHED", function(_, completed, id)
        if completed then
            last = id
        end
    end)
end
