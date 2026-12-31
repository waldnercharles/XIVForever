local _, xiv = ...

local paper = {}
xiv.PaperMap = paper

paper.ZONES = "Interface\\AddOns\\XIVForever_Maps\\Zones\\"
paper.RIBBON = "Interface\\AddOns\\XIVForever_Maps\\ribbon"
paper.EXIT = "Interface\\AddOns\\XIVForever_Maps\\exit"
paper.BARE = "Interface\\AddOns\\XIVForever_Maps\\Ground\\blank"
paper.ART = xiv.MEDIA .. "Textures\\Map"
paper.ART_W = 1024
paper.ART_H = 512
paper.PARTS = {
    ring = { 0, 344, 0, 347 },
    rim = { 348, 624, 0, 279 },
    rimCorner = { 0, 44, 464, 510 },
    cone = { 628, 803, 0, 177 },
    marker = { 808, 872, 140, 204 },
    N = { 808, 854, 40, 97 },
    W = { 858, 903, 40, 90 },
    E = { 908, 937, 40, 84 },
    S = { 942, 971, 40, 85 },
    zoomOut = { 808, 844, 100, 136 },
    zoomIn = { 848, 884, 100, 136 },
    home = { 348, 404, 290, 338 },
    letter = { 404, 460, 290, 338 },
    signal3 = { 460, 516, 290, 338 },
    signal2 = { 516, 572, 290, 338 },
    signal1 = { 572, 628, 290, 338 },
    signal0 = { 628, 684, 290, 338 },
    badge = { 684, 740, 290, 338 },
    sun = { 744, 802, 290, 353 },
    crosshair = { 880, 947, 140, 198 },
    zone = { 0, 844, 360, 404 },
    groupLeft = { 0, 20, 408, 464 },
    groupMiddle = { 20, 76, 408, 464 },
    groupRight = { 76, 96, 408, 464 },
    disc = { 100, 148, 408, 451 },
    toolRegion = { 152, 200, 408, 456 },
    toolWhole = { 204, 252, 408, 456 },
    toolHome = { 256, 304, 408, 456 },
    toolFade = { 308, 356, 408, 456 },
    toolJournal = { 464, 512, 462, 510 },
    toolIcons = { 360, 408, 408, 456 },
    toolNames = { 412, 460, 408, 456 },
    toolOpen = { 464, 512, 408, 456 },
    toolLocked = { 516, 564, 408, 456 },
    toolOn = { 568, 620, 408, 460 },
    grip = { 624, 672, 408, 456 },
    handle = { 676, 726, 408, 444 },
    closeRing = { 730, 802, 408, 485 },
    cog = { 806, 850, 408, 454 },
    flag = { 806, 870, 457, 511 },
    cogRing = { 880, 932, 432, 486 },
    zoomShade = { 936, 982, 432, 482 },
    textShade = { 708, 860, 206, 244 },
    chevron = { 712, 752, 252, 284 },
    mateChevron = { 756, 796, 252, 284 },
    mate = { 964, 996, 104, 136 },
    ally = { 964, 996, 144, 176 },
    paleChevron = { 804, 844, 252, 284 },
    paleMate = { 860, 892, 252, 284 },
    paleAlly = { 640, 672, 257, 289 },
    shade = { 312, 458, 456, 512 },
    commandMap = { 48, 92, 466, 510 },
    commandSigns = { 96, 140, 466, 510 },
    commandTimers = { 144, 188, 466, 510 },
    commandCountdown = { 192, 236, 466, 510 },
    commandSystem = { 240, 284, 466, 510 },
    stairsUp = { 852, 916, 304, 368 },
    stairsDown = { 924, 988, 304, 368 },
    dungeon = { 856, 904, 376, 424 },
    raid = { 912, 960, 376, 424 },
    landmark = { 968, 996, 376, 408 },
    track = { 1010, 1022, 0, 173 },
    opener = { 640, 696, 200, 256 },
    bandLeft = { 900, 948, 200, 298 },
    bandMiddle = { 948, 956, 200, 298 },
    bandRight = { 956, 1004, 200, 298 },
}
paper.CONE_APEX = { 20 / 175, 155 / 177 }
paper.CONE_BACK = 16.5
paper.BLANK = { 205 / 255, 190 / 255, 150 / 255 }
paper.ZONE_PX = 2048
paper.TILE_PX = 1024
paper.FONT = xiv.Window.FONT
paper.FONT_BOLD = xiv.wordFont("AxisMedium.ttf")
paper.UNIT = 0.5
paper.READOUT = {
    size = 17.6, small = 0.835, gap = 0.27, runs = 6,
    shade = { width = 244, height = 38, x = -0.45 },
}

function paper.size(part)
    local rect = paper.PARTS[part]
    return rect[2] - rect[1], rect[4] - rect[3]
end

function paper.art(texture, part)
    local rect = paper.PARTS[part]
    texture:SetTexture(paper.ART, "CLAMP", "CLAMP", "TRILINEAR")
    texture:SetTexCoord(rect[1] / paper.ART_W, rect[2] / paper.ART_W, rect[3] / paper.ART_H, rect[4] / paper.ART_H)
end

function paper.image(part)
    local rect = paper.PARTS[part]
    return { texture = paper.ART,
        coords = { rect[1] / paper.ART_W, rect[2] / paper.ART_W, rect[3] / paper.ART_H, rect[4] / paper.ART_H } }
end

function paper.fit(texture, part, scale)
    local w, h = paper.size(part)
    local unit = paper.UNIT * (scale or 1)
    texture:SetSize(w * unit, h * unit)
end

function paper.loose(texture)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
end

function paper.zoneTexture(ui)
    return paper.ZONES .. ui
end

function paper.landMask(ui)
    return paper.ZONES .. ui .. "_land"
end

function paper.veilMask(ui)
    return paper.ZONES .. ui .. "_veil"
end

function paper.borderTexture(ui)
    return paper.ZONES .. ui .. "_edge"
end

function paper.tileTexture(ui, row, col)
    return paper.ZONES .. ui .. "_" .. row .. "_" .. col
end

function paper.standing()
    local x, y, _, instance = UnitPosition("player")
    if x == nil or xiv.isSecret(x) then
        return nil
    end
    return instance, x, y
end

function paper.where()
    local maps = rawget(_G, "XIVForeverMaps")
    if maps == nil then
        return nil
    end
    local ui = C_Map.GetBestMapForUnit("player")
    local zone = ui and maps[ui]
    if zone == nil then
        return nil
    end
    local instance, x, y = paper.standing()
    if instance ~= zone.map then
        return nil
    end
    return ui, zone, x, y
end

function paper.areaName(id)
    if type(id) == "string" then
        return id
    end
    return C_Map.GetAreaInfo(id)
end

function paper.mapName(ui)
    local zone = rawget(_G, "XIVForeverMaps")[ui]
    if zone and zone.dungeon then
        return paper.areaName(zone.dungeon)
    end
    local info = C_Map.GetMapInfo(ui)
    return info and info.name or ""
end

function paper.uv(zone, x, y)
    return (zone.left - y) / zone.span, (zone.top - x) / zone.span
end

function paper.texel(zone, mx, my)
    local u, v = paper.uv(zone, zone.north - my * zone.height, zone.west - mx * zone.width)
    return u * paper.ZONE_PX, v * paper.ZONE_PX
end

function paper.coords(zone, x, y)
    return (zone.west - y) / zone.width * 100, (zone.north - x) / zone.height * 100
end

function paper.cone(texture, unit, facing)
    local w, h = paper.size("cone")
    local ax = (paper.CONE_APEX[1] - 0.5) * w * unit
    local ay = (0.5 - paper.CONE_APEX[2]) * h * unit
    local back = paper.CONE_BACK * unit
    local turn = facing + math.pi / 4
    local c, s = math.cos(turn), math.sin(turn)
    texture:SetSize(w * unit, h * unit)
    texture:SetRotation(turn)
    return math.sin(facing) * back - (ax * c - ay * s), -math.cos(facing) * back - (ax * s + ay * c)
end

function paper.readout(parent, anchor, color)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints(anchor)
    local readout = { frame = frame, runs = {}, x = nil, y = nil, placed = false }
    for index = 1, paper.READOUT.runs do
        local run = frame:CreateFontString(nil, "OVERLAY")
        run:SetTextColor(color[1], color[2], color[3])
        run:SetShadowColor(0, 0, 0, 0.9)
        run:SetShadowOffset(1, -1)
        run:SetJustifyH("LEFT")
        run:SetWordWrap(false)
        readout.runs[index] = run
    end
    return readout
end

function paper.shadeReadout(readout)
    local shade = readout.frame:CreateTexture(nil, "BACKGROUND")
    paper.art(shade, "textShade")
    readout.shade = shade
end

function paper.layoutReadout(readout, spec)
    local R = paper.READOUT
    for index, run in ipairs(readout.runs) do
        local part = index % 3
        local size = part == 0 and spec.size * R.small or spec.size
        local face = spec.face
        if part == 2 or (part == 0 and not spec.slanted) then
            face = paper.FONT_BOLD
        end
        xiv.Window.font(run, size, face)
    end
    if readout.shade then
        local scale = spec.size / R.size
        readout.shade:SetSize(R.shade.width * scale, R.shade.height * scale)
        readout.shade:ClearAllPoints()
        readout.shade:SetPoint("CENTER", readout.frame, spec.to, spec.x + R.shade.x * scale, spec.shadeRise - spec.base)
    end
    readout.spec = spec
    readout.placed = false
end

local function placeReadout(readout)
    local spec = readout.spec
    local R = paper.READOUT
    local gap = R.gap * spec.size
    local width = gap
    for _, run in ipairs(readout.runs) do
        width = width + run:GetUnboundedStringWidth()
    end

    local x = spec.x - width * spec.align
    for index, run in ipairs(readout.runs) do
        if index == 4 then
            x = x + gap
        end
        local size = index % 3 == 0 and spec.size * R.small or spec.size
        run:ClearAllPoints()
        run:SetPoint("BOTTOMLEFT", readout.frame, spec.to, x, -(spec.base + xiv.Window.DESCENT.body * size))
        x = x + run:GetUnboundedStringWidth()
    end
    readout.placed = width > gap
end

function paper.showReadout(readout, x, y)
    x, y = math.floor(x * 10 + 0.5), math.floor(y * 10 + 0.5)
    if readout.placed and readout.x == x and readout.y == y then
        return
    end
    readout.x, readout.y = x, y

    local runs, axis = readout.runs, readout.spec.axis
    runs[1]:SetFormattedText(axis, "X", math.floor(x / 10))
    runs[2]:SetText(".")
    runs[3]:SetText(x % 10)
    runs[4]:SetFormattedText(axis, "Y", math.floor(y / 10))
    runs[5]:SetText(".")
    runs[6]:SetText(y % 10)
    placeReadout(readout)
end
