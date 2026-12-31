local _, xiv = ...

local mapParty = {}
xiv.MapParty = mapParty

local mapWindow = xiv.MapWindow
local minimap = xiv.Minimap
local paper = xiv.PaperMap
local worldMap = xiv.WorldMap

mapParty.EVENTS = { "GROUP_ROSTER_UPDATE", "UNIT_CONNECTION", "PLAYER_ENTERING_WORLD" }
mapParty.AIM = 13
mapParty.CROWD = 9
mapParty.RING = 28
mapParty.XIV = { mate = "mate", ally = "ally", chevron = "mateChevron" }
mapParty.CLASS = { mate = "paleMate", ally = "paleAlly", chevron = "paleChevron" }

mapParty.mates = {}
mapParty.count = 0
mapParty.aimed = nil

local layer = CreateFrame("Frame", nil, mapWindow.view)
layer:SetAllPoints()
layer:SetFrameLevel(mapWindow.view:GetFrameLevel() + mapWindow.LEVELS.party)

local function apart(x, y, toX, toY)
    return math.sqrt((toX - x) ^ 2 + (toY - y) ^ 2) * mapWindow.zoom
end

local function name(mate)
    GameTooltip:SetOwner(mate.pin, "ANCHOR_RIGHT")
    for index = 1, mapParty.count do
        local other = mapParty.mates[index]
        if other.x and apart(mate.x, mate.y, other.x, other.y) < mapParty.CROWD then
            GameTooltip:AddLine(NameUtil.FormatUnitNameForDisplay(other.unit), other.r, other.g, other.b)
        end
    end
    GameTooltip:Show()
end

local function unname(pin)
    if GameTooltip:IsOwned(pin) then
        GameTooltip:Hide()
    end
end

local function forget(pin)
    mapParty.aimed = nil
    unname(pin)
end

local function newMate()
    local mate = { unit = nil, x = nil, y = nil, r = 1, g = 1, b = 1, pin = CreateFrame("Frame", nil, layer),
        mark = minimap.newMark(mapParty.XIV.chevron, minimap.LAYERS.party) }
    local pin = mate.pin
    pin.icon = pin:CreateTexture(nil, "ARTWORK")
    pin.icon:SetAllPoints()
    paper.loose(pin.icon)
    pin:SetScript("OnEnter", function()
        name(mate)
    end)
    pin:SetScript("OnLeave", unname)
    pin:SetScript("OnHide", forget)
    pin:SetMouseClickEnabled(false)
    return mate
end

local function classColor(unit)
    if not xiv.setting("mapPartyClass") then
        return nil
    end
    local _, class = UnitClass(unit)
    if class == nil or xiv.isSecret(class) then
        return nil
    end
    return RAID_CLASS_COLORS[class]
end

local function paint(mate, own)
    local look, color = mapParty.XIV, classColor(mate.unit)
    mate.r, mate.g, mate.b = 1, 1, 1
    if color then
        look, mate.r, mate.g, mate.b = mapParty.CLASS, color.r, color.g, color.b
    end

    local part = own and look.mate or look.ally
    paper.art(mate.pin.icon, part)
    paper.fit(mate.pin, part)
    paper.art(mate.mark.icon, part)
    mate.mark.icon:SetSize(mapParty.RING, mapParty.RING)
    minimap.dress(mate.mark.arrow, look.chevron)
    mate.pin.icon:SetVertexColor(mate.r, mate.g, mate.b)
    mate.mark.icon:SetVertexColor(mate.r, mate.g, mate.b)
    mate.mark.arrow:SetVertexColor(mate.r, mate.g, mate.b)
end

local function take(unit, own)
    mapParty.count = mapParty.count + 1
    local mate = mapParty.mates[mapParty.count]
    if mate == nil then
        mate = newMate()
        mapParty.mates[mapParty.count] = mate
    end
    mate.unit, mate.mark.tracked, mate.mark.plain = unit, own, xiv.setting("minimapPartyDots")
    paint(mate, own)
end

function mapParty.gather()
    local raid = IsInRaid()
    local most, token = MAX_PARTY_MEMBERS, "party"
    if raid then
        most, token = MAX_RAID_MEMBERS, "raid"
    end

    if mapParty.aimed then
        forget(mapParty.aimed.pin)
    end
    mapParty.count = 0
    for index = 1, IsInGroup() and most or 0 do
        local unit = token .. index
        if UnitExists(unit) and xiv.ask(UnitIsConnected, unit) and not xiv.ask(UnitIsUnit, unit, "player") then
            take(unit, not raid or xiv.ask(UnitInSubgroup, unit) == true)
        end
    end
    for index = mapParty.count + 1, #mapParty.mates do
        mapParty.mates[index].pin:Hide()
        minimap.hideMark(mapParty.mates[index].mark)
    end
end

local function locate(unit, zone)
    local x, y, _, instance = UnitPosition(unit)
    if x == nil or xiv.isSecret(x) then
        return nil
    end
    return worldMap.spot(zone, instance, x, y)
end

local function underCrosshair(zone)
    local target = mapWindow.aimed
    if not mapWindow.active or mapWindow.flight or (target and (target.id or target.landmark)) then
        return nil
    end
    local best, reach = nil, mapParty.AIM
    for index = 1, mapParty.count do
        local mate = mapParty.mates[index]
        local distance = mate.x and apart(mapWindow.cx, mapWindow.cy, mate.x, mate.y) or reach
        if distance < reach then
            best, reach = mate, distance
        end
    end
    if best then
        local x, y = locate("player", zone)
        if x and apart(mapWindow.cx, mapWindow.cy, x, y) <= reach then
            return nil
        end
    end
    return best
end

function mapParty.place()
    if mapParty.count == 0 then
        return
    end
    local zone, zoom = nil, mapWindow.zoom
    if mapWindow.world == nil then
        zone = mapWindow.zone
    end
    local left, top = mapWindow.WIDTH / 2 - mapWindow.cx * zoom, mapWindow.HEIGHT / 2 - mapWindow.cy * zoom
    for index = 1, mapParty.count do
        local mate = mapParty.mates[index]
        mate.x, mate.y = locate(mate.unit, zone)
        mate.pin:SetShown(mate.x ~= nil)
        if mate.x then
            mate.pin:SetPoint("CENTER", mapWindow.view, "TOPLEFT", left + mate.x * zoom, -(top + mate.y * zoom))
        end
    end

    local aimed = underCrosshair(zone)
    if aimed ~= mapParty.aimed then
        if mapParty.aimed then
            unname(mapParty.aimed.pin)
        end
        mapParty.aimed = aimed
        if aimed then
            name(aimed)
        end
    end
end

function mapParty.follow(zone, px, py, scale)
    for index = 1, mapParty.count do
        local mate = mapParty.mates[index]
        local mark = mate.mark
        mark.x, mark.y = locate(mate.unit, zone)
        if mark.x then
            minimap.placeMark(mark, px, py, scale, minimap.reach)
        else
            minimap.hideMark(mark)
        end
    end
end

function mapParty.leave()
    for index = 1, mapParty.count do
        minimap.hideMark(mapParty.mates[index].mark)
    end
end

for _, event in ipairs(mapParty.EVENTS) do
    xiv.on(event, mapParty.gather)
end
