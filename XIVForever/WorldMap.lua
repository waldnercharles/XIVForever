local _, xiv = ...

local worldMap = {}
xiv.WorldMap = worldMap

local paper = xiv.PaperMap

worldMap.UI = 947
worldMap.CITIES = { [1453] = 1429, [1454] = 1411, [1455] = 1426, [1456] = 1412, [1457] = 1438, [1458] = 1420 }
worldMap.UNDER = { [1455] = true, [1458] = true }
worldMap.CITY = { x = 1024, y = 1100, reach = 620, from = 0.9 }
worldMap.HALF = 0.42
worldMap.REACH = 0.35

worldMap.neighbours = {}

function worldMap.sheet()
    return rawget(_G, "XIVForeverMapWorld")
end

function worldMap.point(instance, x, y)
    local part = worldMap.sheet().parts[instance]
    if part == nil then
        return nil
    end
    local u, v = paper.uv(part, x, y)
    return u * paper.ZONE_PX, v * paper.ZONE_PX
end

function worldMap.spot(zone, instance, x, y)
    if zone == nil then
        return worldMap.point(instance, x, y)
    end
    if instance ~= zone.map then
        return nil
    end
    local u, v = paper.uv(zone, x, y)
    return u * paper.ZONE_PX, v * paper.ZONE_PX
end

function worldMap.link(zone)
    local sheet = worldMap.sheet()
    local part = sheet and sheet.parts[zone.map]
    if part == nil then
        return nil
    end
    return part.span / zone.span, (zone.left - part.left) / zone.span * paper.ZONE_PX, (zone.top - part.top) / zone.span * paper.ZONE_PX
end

function worldMap.land(px)
    local best, instance, reach = nil, nil, math.huge
    for map, part in pairs(worldMap.sheet().parts) do
        local distance = math.abs(px - part.x)
        if distance < reach then
            best, instance, reach = part, map, distance
        end
    end
    return best, instance
end

function worldMap.ground(px, py)
    local part, instance = worldMap.land(px)
    return part, part.top - py / paper.ZONE_PX * part.span, part.left - px / paper.ZONE_PX * part.span, instance
end

function worldMap.zoneAt(px, py)
    local part, x, y = worldMap.ground(px, py)
    local u, v = (part.west - y) / part.width, (part.north - x) / part.height
    if u < 0 or u > 1 or v < 0 or v > 1 then
        return nil
    end
    local info = C_Map.GetMapInfoAtPosition(part.ui, u, v)
    if info == nil or rawget(_G, "XIVForeverMaps")[info.mapID] == nil then
        return nil
    end
    return info.mapID
end

local function amid(zone, px, py)
    local C, scale, x, y = worldMap.CITY, worldMap.link(zone)
    return math.abs(x + px * scale - C.x) < C.reach and math.abs(y + py * scale - C.y) < C.reach
end

function worldMap.focusAt(px, py, closeness)
    local ui, maps = worldMap.zoneAt(px, py), rawget(_G, "XIVForeverMaps")
    for city, around in pairs(worldMap.CITIES) do
        local zone = maps[city]
        if zone and (ui == city or (worldMap.UNDER[city] and ui == around and amid(zone, px, py))) then
            if closeness / worldMap.link(zone) >= worldMap.CITY.from then
                return city
            end
            return maps[around] and around or city
        end
    end
    return ui
end

local function meets(a, b)
    local reach = (a.span + b.span) * worldMap.HALF + a.span * worldMap.REACH
    return math.abs(a.top - a.span / 2 - b.top + b.span / 2) < reach and math.abs(a.left - a.span / 2 - b.left + b.span / 2) < reach
end

function worldMap.around(ui)
    local found = worldMap.neighbours[ui]
    if found then
        return found
    end
    found = {}
    local maps = rawget(_G, "XIVForeverMaps")
    local zone = maps[ui]
    if not worldMap.UNDER[ui] and zone.dungeon == nil then
        for other, spec in pairs(maps) do
            if other ~= ui and spec.map == zone.map and not worldMap.UNDER[other] and meets(zone, spec) then
                found[#found + 1] = { ui = other, zone = spec, scale = spec.span / zone.span,
                    x = (zone.left - spec.left) / zone.span * paper.ZONE_PX, y = (zone.top - spec.top) / zone.span * paper.ZONE_PX }
            end
        end
    end
    table.sort(found, function(a, b)
        return a.ui < b.ui
    end)
    worldMap.neighbours[ui] = found
    return found
end
