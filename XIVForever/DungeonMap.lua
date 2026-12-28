local _, xiv = ...

local dungeon = {}
xiv.DungeonMap = dungeon

local paper = xiv.PaperMap

dungeon.FILES = "Interface\\AddOns\\XIVForever_Maps\\Dungeons\\"
dungeon.TONES = dungeon.FILES .. "tones"
dungeon.REGION = -1
dungeon.TILES = 4
dungeon.DRAWN = 49
dungeon.TURN = 0.18
dungeon.PLACE_FIELDS = 3
dungeon.LINK_FIELDS = 4
dungeon.STAIRS = { [0] = "stairsDown", [1] = "stairsUp" }
dungeon.inside = nil
dungeon.rooms = {}

local function newTiles(sheet)
    local tiles = {}
    for index = 1, dungeon.TILES ^ 2 do
        tiles[index] = sheet.frame:CreateTexture(nil, "ARTWORK")
        paper.loose(tiles[index])
    end
    return tiles
end

function dungeon.newSheet(parent, level)
    local sheet = { frame = CreateFrame("Frame", nil, parent), zone = nil, zoom = nil, alpha = 1, stairs = {}, links = {} }
    sheet.frame:SetFrameLevel(level)
    sheet.frame:Hide()
    sheet.front, sheet.back = newTiles(sheet), newTiles(sheet)
    sheet.paper = sheet.frame:CreateTexture(nil, "OVERLAY")
    sheet.paper:SetAllPoints()
    paper.loose(sheet.paper)
    return sheet
end

local function dress(sheet, zone)
    for index, tile in ipairs(sheet.front) do
        local drawn = string.byte(zone.grid, index) == dungeon.DRAWN
        local file = drawn and zone.map .. "_" .. zone.floor .. "_" .. index - 1 or "blank"
        tile:SetTexture(dungeon.FILES .. file, "CLAMP", "CLAMP", "TRILINEAR")
        tile:SetDrawLayer("ARTWORK", 1)
        sheet.back[index]:SetDrawLayer("ARTWORK", 0)
    end
end

local function reveal(sheet, alpha)
    sheet.alpha = alpha
    for index, tile in ipairs(sheet.front) do
        tile:SetAlpha(alpha)
        tile:Show()
        sheet.back[index]:SetShown(alpha < 1)
    end
end

local function newStairs(sheet)
    local stairs = sheet.frame:CreateTexture(nil, "OVERLAY", nil, 1)
    paper.loose(stairs)
    return stairs
end

local function loadStairs(sheet, ui)
    local all = rawget(_G, "XIVForeverMapLabels")
    sheet.links = all and all[ui] and all[ui].links or {}
    local count = #sheet.links / dungeon.LINK_FIELDS
    for index = 1, count do
        local stairs = sheet.stairs[index] or newStairs(sheet)
        local part = dungeon.STAIRS[sheet.links[index * dungeon.LINK_FIELDS]]
        sheet.stairs[index] = stairs
        paper.art(stairs, part)
        paper.fit(stairs, part)
        stairs:Show()
    end
    for index = count + 1, #sheet.stairs do
        sheet.stairs[index]:Hide()
    end
end

local function stretch(sheet, zoom)
    local side = paper.ZONE_PX * zoom / dungeon.TILES
    sheet.zoom = zoom
    sheet.frame:SetSize(paper.ZONE_PX * zoom, paper.ZONE_PX * zoom)
    for _, tiles in ipairs({ sheet.front, sheet.back }) do
        for index, tile in ipairs(tiles) do
            tile:ClearAllPoints()
            tile:SetPoint("TOPLEFT", sheet.frame, "TOPLEFT", (index - 1) % dungeon.TILES * side, -math.floor((index - 1) / dungeon.TILES) * side)
            tile:SetSize(side, side)
        end
    end
    for index = 1, #sheet.links / dungeon.LINK_FIELDS do
        local at = (index - 1) * dungeon.LINK_FIELDS
        sheet.stairs[index]:ClearAllPoints()
        sheet.stairs[index]:SetPoint("CENTER", sheet.frame, "TOPLEFT", sheet.links[at + 2] * zoom, -sheet.links[at + 3] * zoom)
    end
end

function dungeon.place(sheet, ui, zone, x, y, zoom)
    if sheet.zone ~= zone then
        local turning = sheet.zone ~= nil
        sheet.zone, sheet.zoom = zone, nil
        sheet.front, sheet.back = sheet.back, sheet.front
        sheet.paper:SetTexture(dungeon.FILES .. "paper", "CLAMP", "CLAMP", "TRILINEAR")
        dress(sheet, zone)
        reveal(sheet, turning and 0 or 1)
        loadStairs(sheet, ui)
    end
    if sheet.zoom ~= zoom then
        stretch(sheet, zoom)
    end
    sheet.frame:ClearAllPoints()
    sheet.frame:SetPoint("TOPLEFT", sheet.frame:GetParent(), "CENTER", -x * zoom, y * zoom)
    sheet.frame:Show()
end

function dungeon.fade(sheet, elapsed)
    if sheet.alpha < 1 then
        reveal(sheet, math.min(1, sheet.alpha + elapsed / dungeon.TURN))
    end
end

function dungeon.drop(sheet)
    if sheet.zone then
        sheet.zone = nil
        sheet.frame:Hide()
    end
end

function dungeon.first(ui, zone)
    return zone.floors and zone.floors[1] or ui
end

function dungeon.floorName(ui)
    local zone = rawget(_G, "XIVForeverMaps")[ui]
    return zone.text and _G[zone.text] or paper.areaName(zone.named)
end

function dungeon.aligned(zone, other)
    return zone.dungeon ~= nil and zone.map == other.map and zone.top == other.top and zone.left == other.left and zone.span == other.span
end

local function nameRooms(floors)
    local rooms = {}
    for _, ui in ipairs(floors) do
        local places = rawget(_G, "XIVForeverMapLabels")[ui].places
        for at = 1, #places, dungeon.PLACE_FIELDS do
            local name = paper.areaName(places[at])
            if name then
                rooms[name] = rooms[name] or { first = ui }
                rooms[name][ui] = true
            end
        end
    end
    dungeon.rooms = rooms
end

local function roomHere()
    return dungeon.rooms[GetMinimapZoneText()] or dungeon.rooms[GetSubZoneText()]
end

local function follow()
    local room = dungeon.inside and roomHere()
    if room and not room[dungeon.inside] then
        dungeon.inside = room.first
    end
end

local function locate()
    local maps, ui = rawget(_G, "XIVForeverMaps"), -select(8, GetInstanceInfo())
    local zone = maps and maps[ui]
    if zone == nil then
        dungeon.inside, dungeon.rooms = nil, {}
        return
    end
    if dungeon.inside == nil or maps[dungeon.inside].map ~= zone.map then
        dungeon.inside = ui
        nameRooms(zone.floors or {})
    end
    follow()
end

function dungeon.choose(ui)
    local maps = rawget(_G, "XIVForeverMaps")
    if dungeon.inside and maps[ui].map == maps[dungeon.inside].map and roomHere() == nil then
        dungeon.inside = ui
    end
end

xiv.on("PLAYER_ENTERING_WORLD", locate)
xiv.on("ZONE_CHANGED_NEW_AREA", locate)
xiv.on("ZONE_CHANGED", follow)
xiv.on("ZONE_CHANGED_INDOORS", follow)
