local _, xiv = ...

local tr = xiv.text

local mapWindow = {}
xiv.MapWindow = mapWindow

local paper = xiv.PaperMap
local worldMap = xiv.WorldMap

mapWindow.WIDTH = 1016
mapWindow.HEIGHT = 716
mapWindow.FIT = 1850
mapWindow.ZOOM_MIN = 0.9
mapWindow.ZOOM_MAX = 4
mapWindow.ZOOM_STEP = 1.2
mapWindow.WORLD_MAX = 12
mapWindow.WORLD_NEAR = 1.6
mapWindow.WORLD_EDGE = { from = 1.6, to = 8 }
mapWindow.WORLD_NAMES = 1.25
mapWindow.WORLD_PIN = 0.7
mapWindow.WORLD_BLANK = { 22 / 255, 16 / 255, 10 / 255 }
mapWindow.WORLD_REACH = 9
mapWindow.CLOSEST = 0.2
mapWindow.PAPER_AT = { full = 11, none = 17 }
mapWindow.BLEND = { from = 0.3, leave = 0.74, full = 0.75, enter = 0.76, rate = 9, done = 0.01 }
mapWindow.CROSSING = 0.15
mapWindow.CITY = { from = 0.8, to = 1 }
mapWindow.NEAR = { zoom = 1.6, own = 1.2, shades = 6 }
mapWindow.WHEEL = { rate = 14, done = 0.002 }
mapWindow.PAGES = 3
mapWindow.LEVELS = { ground = 2, focus = 10, city = 16, areas = 18, route = 21, names = 22, offers = 23, pins = 24, party = 27, marks = 28, ribbon = 29, top = 32, hints = 33, tools = 34, corners = 35 }
mapWindow.CLICK = 4
mapWindow.DETAIL_AT = 0.75
mapWindow.RIM = {
    cut = { left = 44, right = 44, top = 58, bottom = 54 },
    out = { left = 5, right = 5, top = 3, bottom = 9 },
    edge = 8, join = 2,
}
mapWindow.PAPER = { x = 1, top = 20, bottom = 1 }
mapWindow.MARGIN = { x = 16, y = 36 }
mapWindow.MARKER = 32
mapWindow.FADE_RATE = 6
mapWindow.TEXT_SIZE = 14
mapWindow.TEXT_COLOR = { 238 / 255, 232 / 255, 214 / 255 }
mapWindow.LINES = { { x = 56, base = 50 }, { x = 56, base = 76.6 }, { x = 61, base = 94 }, { x = 61, base = 115.6 } }
mapWindow.OPENERS = { x = 41.6, y = { 43.8, 70.1, 92.4 }, hit = 24, scale = 1.2 }
mapWindow.CURSOR_AT = { right = 26.7, beside = 10, base = 21.1 }
mapWindow.PLAYER_LIFT = 2.7
mapWindow.AXIS = "%s: %d"
mapWindow.SHADE = { x = 1, y = 20, width = 306, height = 105 }
mapWindow.CLOSE = { x = 10.3, y = 10.3, ring = 18, size = 28 }
mapWindow.GRIP = { x = 4.2, y = 5.1, hit = 22, least = 0.5, most = 1.5, speed = 0.6 }
mapWindow.MOVER = { body = 20, log = 50 }
mapWindow.BAND = { rise = 21, height = 31, out = 6, size = 14, color = { 222 / 255, 246 / 255, 1 } }
mapWindow.TOOL_X = 13.8
mapWindow.TOOL_HIT = 20
mapWindow.TOOL_GLOW = 0.35
mapWindow.TOOL_DIM = 0.33
mapWindow.CENTERED = 3
mapWindow.TOOLS = {
    { key = "world", part = "toolRegion", y = 14.1, label = tr("World Map") },
    { key = "rise", part = "toolWhole", y = 35.9, label = tr("Up One Level") },
    { key = "home", part = "toolHome", y = 57.9, label = tr("Center on You") },
    { key = "fade", part = "toolFade", y = 82.1, label = tr("Fade While Moving"), setting = "mapMoveFade", off = 0 },
    { key = "journal", part = "toolJournal", y = 106.3, label = tr("Journal"), setting = "mapLog" },
    { key = "icons", part = "toolIcons", y = 130.5, label = tr("Map Icons"), setting = "mapIcons" },
    { key = "names", part = "toolNames", y = 154.7, label = tr("Place Names"), setting = "mapNames" },
    { key = "lock", part = "toolOpen", lit = "toolLocked", y = 178.1, label = tr("Keep the Map Open"), setting = "mapLock" },
    { key = "closer", part = "zoomIn", y = 202.3, label = tr("Zoom In"), shaded = true },
    { key = "farther", part = "zoomOut", y = 304.2, label = tr("Zoom Out"), shaded = true },
}
mapWindow.GRIP_STOP = #mapWindow.TOOLS + 1
mapWindow.TAG = { gap = 6, over = 2, level = 2 }
mapWindow.TRACK = { top = 212, height = 84, inset = 6 }
mapWindow.HAND = 24
mapWindow.HAND_X = 3
mapWindow.CURSOR_COLOR = { 199 / 255, 197 / 255, 197 / 255 }
mapWindow.PLAYER_COLOR = { 232 / 255, 226 / 255, 215 / 255 }
mapWindow.TITLES = {
    eorzean = { font = xiv.MEDIA .. "Fonts\\AugmentedNeoEorzean.ttf", size = 41, width = 400, lower = 0 },
    plain = { font = xiv.wordFont("Jupiter Pro Regular.otf"), size = 34, width = 330, lower = 4 },
}
mapWindow.WORLD_TITLE = { x = 1010, width = 150, color = { 98 / 255, 26 / 255, 20 / 255 }, eorzean = { size = 34, y = 128 },
    plain = { size = 32, y = 131 } }
mapWindow.LATIN = xiv.LOCALE_FONT == nil and GetLocale() ~= "ruRU"
mapWindow.PLACE_FONT = xiv.wordFont("AxisOblique.ttf")
mapWindow.PLACE_SIZE = 19.5
mapWindow.EXIT_SIZE = 14
mapWindow.LAND_SIZE = 24
mapWindow.WORLD_SIZE = 12
mapWindow.LABEL_RINGS = { { r = 1, a = 1 }, { r = 1.6, a = 0.25 } }
mapWindow.LABEL_GAP = 4
mapWindow.LABEL_MARGIN = 6
mapWindow.LABEL_LEFT = 34
mapWindow.PLACE_NAMES = 5
mapWindow.PIN = 32
mapWindow.PIN_PICKED = 1.35
mapWindow.LOG_WIDTH = 453
mapWindow.FLY = { curve = 1.42, speed = 1.2, least = 0.35, most = 2.4, quest = 2.5, still = 0.5 }
mapWindow.PAD = { pan = 760, zoom = 1.6, dead = 0.18, settle = 0.35, snap = 24, pull = 10, step = 1.5 }
mapWindow.STICKS = { Movement = { x = 0, y = 0 }, Camera = { x = 0, y = 0 } }
mapWindow.CLAIM = "paperMap"
mapWindow.BACK_CLAIM = "paperMap-back"
mapWindow.RELEASE = "XIVForeverMapRelease"
mapWindow.CROSS = 0.5
mapWindow.EXIT_AIM = { pad = 6, reach = 30 }
mapWindow.FLAG = { reach = 24, x = 0.38, y = 0.33 }
mapWindow.HINT = { h = 18, glyph = 19, size = 12, gap = 4.5, spread = 7, pad = 7, below = 1, alpha = 0.8,
    color = { 0.94, 0.94, 0.94 } }
mapWindow.HINTS = {
    scroll = { key = "PADLSTICKAXIS", label = tr("Scroll") },
    zoom = { key = "PADRSTICKAXIS", label = tr("Zoom In/Out") },
    closer = { key = "PAD1", label = tr("Zoom In") },
    pick = { key = "PAD1", label = tr("Pick") },
    select = { key = "PAD1", label = tr("Details") },
    open = { key = "PAD1", label = tr("Open") },
    press = { key = "PAD1", label = tr("Confirm") },
    way = { key = "PAD1", label = tr("Go Here") },
    zones = { key = "PAD4", label = tr("Choose Zone") },
    floors = { key = "PAD4", label = tr("Choose Floor") },
    flag = { key = "PADLSTICK", label = tr("Waypoint") },
    menu = { key = "PAD3", label = tr("Quest Menu") },
    quests = { key = "DIRPADVERTICAL", label = tr("Quests") },
    choose = { key = "DIRPADVERTICAL", label = tr("Choose") },
    tools = { key = "PADDLEFT", label = tr("Tools") },
    details = { key = "PADDRIGHT", label = tr("Details") },
    home = { key = "PADRSTICK", label = tr("Center on You") },
    read = { key = "PADRSTICKAXIS", label = tr("Scroll") },
    move = { key = "DIRPAD", label = tr("Choose") },
    size = { key = "PADLSTICKAXIS", label = tr("Resize") },
    back = { key = "PAD2", label = tr("Back") },
    switch = { hud = true, label = tr("Switch") },
    more = { key = "PADLSHOULDER", label = tr("More") },
    options = { key = "PAD3", label = tr("Menu") },
}
mapWindow.HINT_SETS = {
    all = { "scroll", "zoom", "closer", "zones", "flag", "menu", "quests", "tools", "details", "home", "switch" },
    map = { "closer", "quests", "details", "more" },
    floors = { "closer", "floors", "quests", "details", "more" },
    quest = { "select", "pick", "menu", "more" },
    picked = { "select", "menu", "flag", "more" },
    place = { "open", "flag", "more" },
    landmark = { "way", "flag", "more" },
    dungeon = { "way", "options", "flag", "more" },
    tool = { "press", "choose", "back" },
    grip = { "size", "choose", "back" },
    reading = { "press", "read", "move", "back" },
}
mapWindow.HINT_MOST = 11
mapWindow.OPEN_ZOOM = 2
mapWindow.PLACE_COLORS = { core = { 255 / 255, 252 / 255, 246 / 255 }, edge = { 30 / 255, 26 / 255, 20 / 255 } }
mapWindow.EXIT_COLORS = { core = { 140 / 255, 219 / 255, 222 / 255 }, edge = { 36 / 255, 48 / 255, 44 / 255 } }
mapWindow.AIMED_COLOR = { 150 / 255, 176 / 255, 1 }
mapWindow.EXIT_UPRIGHT = 0.6
mapWindow.EXIT_GAP = 10
mapWindow.EXIT_BELOW = 34
mapWindow.EXIT_BACK = 40
mapWindow.STAIRS_DROP = 14
mapWindow.DOOR_DROP = 11
mapWindow.DOOR_SPACE = mapWindow.LABEL_GAP + 1
mapWindow.PLACE_FIELDS = 3
mapWindow.EXIT_FIELDS = 5

BINDING_NAME_XIVFOREVER_MAP = tr("Open map")

mapWindow.ui = nil
mapWindow.zone = nil
mapWindow.world = nil
mapWindow.land = nil
mapWindow.tall = paper.ZONE_PX
mapWindow.page = nil
mapWindow.pages = {}
mapWindow.anchorX = 0
mapWindow.anchorY = 0
mapWindow.under = {}
mapWindow.around = {}
mapWindow.crossing = nil
mapWindow.crossedAt = 0
mapWindow.roamed = false
mapWindow.cityAlpha = 0
mapWindow.cityUi = nil
mapWindow.nameAlpha = 1
mapWindow.readAt = { x = nil, y = nil }
mapWindow.aimX = nil
mapWindow.aimY = nil
mapWindow.aimZoom = nil
mapWindow.zoom = 1
mapWindow.cx = paper.ZONE_PX / 2
mapWindow.cy = paper.ZONE_PX / 2
mapWindow.drag = nil
mapWindow.tiles = nil
mapWindow.labelSets = { world = {}, zone = {} }
mapWindow.labels = mapWindow.labelSets.zone
mapWindow.labelCount = 0
mapWindow.labelSheet = nil
mapWindow.labelZoom = nil
mapWindow.labelWidth = nil
mapWindow.pinZoom = nil
mapWindow.here = nil
mapWindow.wasHere = nil
mapWindow.pins = {}
mapWindow.pinCount = 0
mapWindow.picked = nil
mapWindow.pointed = nil
mapWindow.flight = nil
mapWindow.listed = false
mapWindow.active = false
mapWindow.stillAt = nil
mapWindow.aimed = nil
mapWindow.tool = nil
mapWindow.hovered = nil
mapWindow.stretching = false
mapWindow.released = false
mapWindow.gameFocus = false
mapWindow.backTarget = nil
mapWindow.sliding = false
mapWindow.wheel = 0
mapWindow.dressed = true
mapWindow.grip = nil
mapWindow.move = nil
mapWindow.x = 0
mapWindow.y = 0
mapWindow.linked = false
mapWindow.regions = nil
mapWindow.zoneNamed = nil
mapWindow.left = nil
mapWindow.reading = false
mapWindow.hintsHeld = false
mapWindow.returning = false
mapWindow.escapePending = false

local root = CreateFrame("Frame", "XIVForeverMapWindow", UIParent)
root:SetFrameStrata("HIGH")
root:SetToplevel(true)
root:Hide()
root:SetIsFrameBuffer(true)
mapWindow.root = root

local body = CreateFrame("Frame", nil, root)
mapWindow.body = body

local view = CreateFrame("Frame", nil, root)
view:SetPoint("TOPLEFT", body, "TOPLEFT", mapWindow.PAPER.x, -mapWindow.PAPER.top)
view:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", -mapWindow.PAPER.x, mapWindow.PAPER.bottom)
mapWindow.view = view
view:SetClipsChildren(true)
view:EnableMouse(true)
view:EnableMouseWheel(true)

local blank = view:CreateTexture(nil, "BACKGROUND")
blank:SetAllPoints()
blank:SetColorTexture(mapWindow.WORLD_BLANK[1], mapWindow.WORLD_BLANK[2], mapWindow.WORLD_BLANK[3])

mapWindow.ground = xiv.MapGround.newView(view, view:GetFrameLevel() + mapWindow.LEVELS.ground)

mapWindow.dungeonSheet = xiv.DungeonMap.newSheet(view, view:GetFrameLevel() + mapWindow.LEVELS.ground)

local worldPage = { ui = nil, zone = nil, tiles = {}, tiled = false, frame = CreateFrame("Frame", nil, view) }
worldPage.frame:SetFrameLevel(view:GetFrameLevel() + 1)
worldPage.whole = worldPage.frame:CreateTexture(nil, "ARTWORK")
worldPage.whole:SetAllPoints()
paper.loose(worldPage.whole)
worldPage.title = CreateFrame("Frame", nil, worldPage.frame)
worldPage.title:SetPoint("TOPLEFT")
worldPage.title:SetSize(paper.ZONE_PX, paper.ZONE_PX)
worldPage.text = worldPage.title:CreateFontString(nil, "OVERLAY")
worldPage.text:SetWordWrap(false)
mapWindow.worldPage = worldPage

for index = 1, mapWindow.PAGES do
    mapWindow.pages[index] = xiv.MapFocus.newPage(view, mapWindow.LEVELS.focus, mapWindow.LEVELS.ribbon)
    xiv.MapFocus.setOrder(mapWindow.pages[index], index)
end

mapWindow.city = xiv.MapGround.newCity(view, view:GetFrameLevel() + mapWindow.LEVELS.city)

local areaLayer = CreateFrame("Frame", nil, view)
areaLayer:SetAllPoints()
areaLayer:SetFrameLevel(view:GetFrameLevel() + mapWindow.LEVELS.areas)
mapWindow.shadeViews = {}
for index = 1, mapWindow.NEAR.shades do
    mapWindow.shadeViews[index] = xiv.QuestAreas.newView(areaLayer, "TOPLEFT", 1, nil, false)
end
mapWindow.shades = mapWindow.shadeViews[1]
mapWindow.shades.ahead = true

mapWindow.canvas = CreateFrame("Frame", nil, view)
mapWindow.canvas:SetSize(1, 1)

local names = CreateFrame("Frame", nil, view)
names:SetAllPoints()
names:SetFrameLevel(view:GetFrameLevel() + mapWindow.LEVELS.names)

local pinLayer = CreateFrame("Frame", nil, view)
pinLayer:SetAllPoints()
pinLayer:SetFrameLevel(view:GetFrameLevel() + mapWindow.LEVELS.pins)

local marks = CreateFrame("Frame", nil, view)
marks:SetAllPoints()
marks:SetFrameLevel(view:GetFrameLevel() + mapWindow.LEVELS.marks)

local cone = marks:CreateTexture(nil, "ARTWORK")
paper.art(cone, "cone")
paper.loose(cone)

local marker = marks:CreateTexture(nil, "OVERLAY")
paper.art(marker, "marker")
paper.loose(marker)

local flagMark = marks:CreateTexture(nil, "ARTWORK", nil, 1)
paper.art(flagMark, "flag")
paper.loose(flagMark)
flagMark:Hide()
mapWindow.flagMark = flagMark

local top = CreateFrame("Frame", nil, root)
top:SetAllPoints()
top:SetFrameLevel(root:GetFrameLevel() + mapWindow.LEVELS.top)

local shade = top:CreateTexture(nil, "BACKGROUND")
paper.art(shade, "shade")
shade:SetPoint("TOPLEFT", body, "TOPLEFT", mapWindow.SHADE.x, -mapWindow.SHADE.y)
shade:SetSize(mapWindow.SHADE.width, mapWindow.SHADE.height)

local function newLine(color)
    local line = top:CreateFontString(nil, "OVERLAY")
    line:SetShadowColor(0, 0, 0, 0.9)
    line:SetShadowOffset(1, -1)
    line:SetTextColor(color[1], color[2], color[3])
    return line
end

local lines = {}
mapWindow.lines = lines
for index = 1, 4 do
    lines[index] = newLine(mapWindow.TEXT_COLOR)
    lines[index]:SetJustifyH("LEFT")
end

local cursorText = paper.readout(top, body, mapWindow.CURSOR_COLOR)
mapWindow.cursorText = cursorText
local playerText = paper.readout(marks, view, mapWindow.PLAYER_COLOR)
paper.shadeReadout(playerText)
mapWindow.playerText = playerText

local rim = {}
mapWindow.rim = rim

local band = {}
for _, part in ipairs({ "bandLeft", "bandMiddle", "bandRight" }) do
    band[part] = top:CreateTexture(nil, "BACKGROUND")
    paper.art(band[part], part)
end
local bandText = newLine(mapWindow.BAND.color)
mapWindow.bandText = bandText

local cross = top:CreateTexture(nil, "OVERLAY")
cross:SetPoint("CENTER", view, "CENTER")
paper.art(cross, "crosshair")
cross:Hide()
mapWindow.cross = cross

local sticks = CreateFrame("Frame", nil, UIParent)
sticks:SetFrameStrata("TOOLTIP")
sticks:Hide()
sticks:EnableGamePadStick(true)
sticks:SetScript("OnGamePadStick", function(_, name, x, y)
    local stick = mapWindow.STICKS[name]
    if stick then
        stick.x, stick.y = x, y
    end
    return false
end)
mapWindow.sticks = sticks

local hintBar = CreateFrame("Frame", nil, root)
hintBar:SetFrameLevel(root:GetFrameLevel() + mapWindow.LEVELS.hints)
hintBar:Hide()
mapWindow.hintBar = hintBar

local function newHint()
    return { glyph = hintBar:CreateTexture(nil, "ARTWORK"), label = hintBar:CreateFontString(nil, "OVERLAY") }
end

local hints = {}
mapWindow.hints = hints
for index = 1, mapWindow.HINT_MOST do
    hints[index] = newHint()
end

local function fit()
    if mapWindow.world then
        return mapWindow.WIDTH / paper.ZONE_PX
    end
    return mapWindow.WIDTH / mapWindow.FIT
end

local function rimPiece(name, u0, u1, v0, v1, x, y, width, height)
    local texture = rim[name]
    if texture == nil then
        texture = top:CreateTexture(nil, "ARTWORK")
        texture:SetTexture(paper.ART)
        paper.loose(texture)
        rim[name] = texture
    end
    texture:SetTexCoord(u0 / paper.ART_W, u1 / paper.ART_W, v0 / paper.ART_H, v1 / paper.ART_H)
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", root, "TOPLEFT", x, -y)
    texture:SetSize(width, height)
    texture:Show()
end

local function layoutRim(side)
    for _, texture in pairs(rim) do
        texture:Hide()
    end
    local unit, cut, out = paper.UNIT, mapWindow.RIM.cut, mapWindow.RIM.out
    local rect, plain = paper.PARTS.rim, paper.PARTS.rimCorner
    local width, height = root:GetWidth(), root:GetHeight()
    local x0, x1 = -out.left, width + out.right
    local y0, y1 = -out.top, height + out.bottom
    local cl, cr = cut.left * unit, cut.right * unit
    local strip, low = cut.top * unit, cut.bottom * unit
    local bare = (plain[4] - plain[3]) * unit

    local u0, u1, u2, u3 = rect[1], rect[1] + cut.left, rect[2] - cut.right, rect[2]
    local v0, v1, v2, v3 = rect[3], rect[3] + cut.top, rect[4] - cut.bottom, rect[4]
    local leftTop, rightTop = side < 0 and bare or strip, side > 0 and bare or strip

    rimPiece("left", u0, u1, v1, v2, x0, y0 + leftTop, cl, y1 - low - y0 - leftTop)
    rimPiece("right", u2, u3, v1, v2, x1 - cr, y0 + rightTop, cr, y1 - low - y0 - rightTop)
    rimPiece("bottomLeft", u0, u1, v2, v3, x0, y1 - low, cl, low)
    rimPiece("bottom", u1, u2, v2, v3, x0 + cl, y1 - low, x1 - x0 - cl - cr, low)
    rimPiece("bottomRight", u2, u3, v2, v3, x1 - cr, y1 - low, cr, low)

    if side >= 0 then
        rimPiece("topLeft", u0, u1, v0, v1, x0, y0, cl, strip)
    else
        rimPiece("topLeft", plain[1], plain[2], plain[3], plain[4], x0, y0, cl, bare)
    end
    if side <= 0 then
        rimPiece("topRight", u2, u3, v0, v1, x1 - cr, y0, cr, strip)
    else
        rimPiece("topRight", plain[2], plain[1], plain[3], plain[4], x1 - cr, y0, cr, bare)
    end

    local from, to = x0 + cl, x1 - cr
    if side > 0 then
        to = body:GetWidth()
        rimPiece("journal", plain[2] - mapWindow.RIM.edge, plain[2] - 1, plain[3], plain[4], to, y0, x1 - cr - to, bare)
        rimPiece("divider", u2, u3, v1, v2, to + out.right - cr, mapWindow.RIM.join, cr, height - mapWindow.RIM.join - mapWindow.PAPER.bottom)
    elseif side < 0 then
        from = width - body:GetWidth()
        rimPiece("journal", plain[2] - mapWindow.RIM.edge, plain[2] - 1, plain[3], plain[4], x0 + cl, y0, from - x0 - cl, bare)
        rimPiece("divider", u0, u1, v1, v2, from - out.left, mapWindow.RIM.join, cl, height - mapWindow.RIM.join - mapWindow.PAPER.bottom)
    end
    rimPiece("top", u1, u2, v0, v1, from, y0, to - from, strip)
    if side ~= 0 then
        rim.divider:SetDrawLayer("ARTWORK", 1)
    end
end

local tools = CreateFrame("Frame", nil, root)
tools:SetAllPoints()
tools:SetFrameLevel(root:GetFrameLevel() + mapWindow.LEVELS.tools)
mapWindow.tools = tools

local corners = CreateFrame("Frame", nil, root)
corners:SetAllPoints()
corners:SetFrameLevel(root:GetFrameLevel() + mapWindow.LEVELS.corners)

local function hideTip(owner)
    if GameTooltip:IsOwned(owner) then
        GameTooltip:Hide()
    end
end

local function nameTool()
    local T, tag, index = mapWindow.TAG, mapWindow.tag, mapWindow.hovered or mapWindow.tool
    if index == nil then
        if tag then
            tag.frame:Hide()
        end
        return
    end

    if tag == nil then
        tag = xiv.Window.newTag(corners, T.level)
        mapWindow.tag = tag
    end
    if index == mapWindow.GRIP_STOP then
        xiv.Window.showTag(tag, tr("Resize"), "BOTTOMRIGHT", mapWindow.gripButton, "TOPRIGHT", 0, T.over)
    else
        xiv.Window.showTag(tag, mapWindow.TOOLS[index].label, "LEFT", mapWindow.toolButtons[index], "RIGHT", T.gap, 0)
    end
end

function mapWindow.nameOnHover(button, index)
    local function leave()
        if mapWindow.hovered == index then
            mapWindow.hovered = nil
            nameTool()
        end
    end

    button:SetScript("OnEnter", function()
        mapWindow.hovered = index
        nameTool()
    end)
    button:SetScript("OnLeave", leave)
    button:SetScript("OnHide", leave)
end

local function piece(button, layer, part, scale)
    local texture = button:CreateTexture(nil, layer)
    texture:SetPoint("CENTER")
    paper.art(texture, part)
    paper.fit(texture, part, scale)
    return texture
end

local function newTool(spec, index)
    local button = CreateFrame("Button", nil, tools)
    button:SetPoint("CENTER", body, "TOPLEFT", mapWindow.TOOL_X, -spec.y)
    button:SetSize(mapWindow.TOOL_HIT, mapWindow.TOOL_HIT)
    if spec.shaded then
        piece(button, "BORDER", "zoomShade")
    end
    button.face = piece(button, "ARTWORK", spec.part)
    button.glow = piece(button, "HIGHLIGHT", spec.part)
    button.glow:SetBlendMode("ADD")
    button.glow:SetAlpha(mapWindow.TOOL_GLOW)
    button.on = piece(button, "OVERLAY", "toolOn")
    button.on:Hide()
    mapWindow.nameOnHover(button, index)
    button:SetScript("OnClick", function()
        mapWindow.press(index)
    end)
    return button
end

local toolButtons = {}
local toolNamed = {}
mapWindow.toolButtons = toolButtons
mapWindow.toolNamed = toolNamed
for index, spec in ipairs(mapWindow.TOOLS) do
    toolButtons[index] = newTool(spec, index)
    toolNamed[spec.key] = toolButtons[index]
end

local function toolOn(spec)
    if spec.setting == nil then
        return false
    end
    if spec.off ~= nil then
        return xiv.setting(spec.setting) ~= spec.off
    end
    return xiv.setting(spec.setting)
end

local function placeToolHand()
    local index = mapWindow.tool
    if mapWindow.hand == nil then
        mapWindow.hand = xiv.Window.hand(corners, mapWindow.HAND, 2)
    end
    mapWindow.hand:SetShown(index ~= nil)
    if index then
        mapWindow.hand:ClearAllPoints()
        mapWindow.hand:SetPoint("RIGHT", toolButtons[index] or mapWindow.gripButton, "CENTER", mapWindow.HAND_X - mapWindow.TOOL_X, 0)
    end
    nameTool()
end

local function drawTools()
    for index, spec in ipairs(mapWindow.TOOLS) do
        local button, on = toolButtons[index], toolOn(spec)
        if spec.lit then
            paper.art(button.face, on and spec.lit or spec.part)
            paper.art(button.glow, on and spec.lit or spec.part)
        elseif spec.setting then
            button.on:SetShown(on)
        end
    end
    placeToolHand()
end

local track = CreateFrame("Button", nil, tools)
track:SetPoint("TOP", body, "TOPLEFT", mapWindow.TOOL_X, -mapWindow.TRACK.top)
track:SetSize(mapWindow.TOOL_HIT, mapWindow.TRACK.height)
mapWindow.track = track

local rail = track:CreateTexture(nil, "ARTWORK")
rail:SetPoint("CENTER")
rail:SetSize(paper.size("track") * paper.UNIT, mapWindow.TRACK.height)
paper.art(rail, "track")

local handle = piece(track, "OVERLAY", "handle")
mapWindow.handle = handle

track:SetScript("OnMouseDown", function()
    mapWindow.sliding = true
end)
track:SetScript("OnMouseUp", function()
    mapWindow.sliding = false
end)

local function zoneFit()
    return mapWindow.WIDTH / mapWindow.FIT
end

local function worldView()
    if mapWindow.world then
        return mapWindow.cx, mapWindow.cy, mapWindow.zoom
    end
    local scale, x, y = worldMap.link(mapWindow.zone)
    if scale == nil then
        return nil
    end
    return (mapWindow.cx - x) / scale, (mapWindow.cy - y) / scale, mapWindow.zoom * scale
end

local function zoneView(zone, wx, wy, zoom)
    local scale, x, y = worldMap.link(zone)
    return x + wx * scale, y + wy * scale, zoom / scale
end

local function under()
    local U = mapWindow.under
    local x, y = mapWindow.cx + mapWindow.anchorX / mapWindow.zoom, mapWindow.cy + mapWindow.anchorY / mapWindow.zoom
    if x ~= U.x or y ~= U.y or mapWindow.zoom ~= U.zoom then
        U.x, U.y, U.zoom = x, y, mapWindow.zoom
        U.ui = worldMap.focusAt(x, y, mapWindow.zoom / zoneFit())
    end
    return U.ui
end

local function closestZoom(zone)
    return math.max(mapWindow.ZOOM_MAX, zone.span / paper.ZONE_PX / mapWindow.CLOSEST)
end

local function zoomRange()
    if mapWindow.world then
        local ui = under()
        local zone = ui and rawget(_G, "XIVForeverMaps")[ui]
        if zone then
            return fit(), closestZoom(zone) * worldMap.link(zone)
        end
        return fit(), mapWindow.ZOOM_MAX * mapWindow.WORLD_REACH
    end
    local scale, most = worldMap.link(mapWindow.zone), closestZoom(mapWindow.zone)
    if mapWindow.zone.dungeon then
        return mapWindow.WIDTH / paper.ZONE_PX, most
    elseif scale then
        return mapWindow.WIDTH / paper.ZONE_PX / scale, most
    end
    return fit() * mapWindow.ZOOM_MIN, most
end

local function atLeast()
    return mapWindow.zoom <= zoomRange() * 1.001
end

local function atTop()
    if mapWindow.world then
        return atLeast()
    end
    return worldMap.sheet() == nil
end

local function dim(button, spent)
    local shade = spent and mapWindow.TOOL_DIM or 1
    button.face:SetVertexColor(shade, shade, shade)
end

local function drawTrack()
    local T, least, most = mapWindow.TRACK, zoomRange()
    dim(toolNamed.closer, mapWindow.zoom >= most * 0.999)
    dim(toolNamed.farther, atLeast() and atTop())
    dim(toolNamed.world, atTop())
    dim(toolNamed.rise, atTop())
    local t = math.log(mapWindow.zoom / least) / math.log(most / least)
    handle:ClearAllPoints()
    handle:SetPoint("CENTER", track, "BOTTOM", 0, T.inset + t * (T.height - 2 * T.inset))
end

local function trackZoom()
    local T, least, most = mapWindow.TRACK, zoomRange()
    local _, y = GetCursorPosition()
    local t = (y / track:GetEffectiveScale() - track:GetBottom() - T.inset) / (T.height - 2 * T.inset)
    return least * (most / least) ^ math.max(0, math.min(1, t))
end

local openers = {}
mapWindow.openers = openers
for index, menu in ipairs({ "regionMenu", "zoneMenu", "floorMenu" }) do
    local opener = CreateFrame("Button", nil, tools)
    opener:SetPoint("CENTER", body, "TOPLEFT", mapWindow.OPENERS.x, -mapWindow.OPENERS.y[index])
    opener:SetSize(mapWindow.OPENERS.hit, mapWindow.OPENERS.hit)
    piece(opener, "ARTWORK", "opener", mapWindow.OPENERS.scale)
    local glow = piece(opener, "HIGHLIGHT", "opener", mapWindow.OPENERS.scale)
    glow:SetBlendMode("ADD")
    glow:SetAlpha(mapWindow.TOOL_GLOW)
    opener:SetScript("OnClick", function()
        mapWindow[menu](opener)
    end)
    openers[index] = opener
end

local close = CreateFrame("Button", nil, corners)
close:SetPoint("CENTER", root, "TOPRIGHT", -mapWindow.CLOSE.x, -mapWindow.CLOSE.y)
close:SetSize(mapWindow.CLOSE.size, mapWindow.CLOSE.size)
close:SetScript("OnClick", function()
    root:Hide()
end)
mapWindow.close = close

local closeRing = close:CreateTexture(nil, "BORDER")
closeRing:SetPoint("TOPLEFT", close, "CENTER", -mapWindow.CLOSE.ring, mapWindow.CLOSE.ring)
paper.art(closeRing, "closeRing")
paper.fit(closeRing, "closeRing")

function mapWindow.roomScale(width, height)
    local M = mapWindow.MARGIN
    return math.min(UIParent:GetWidth() / (width + 2 * M.x), UIParent:GetHeight() / (height + 2 * M.y))
end

do
    local grip = CreateFrame("Button", nil, corners)
    grip:SetPoint("CENTER", root, "BOTTOMRIGHT", -mapWindow.GRIP.x, mapWindow.GRIP.y)
    grip:SetSize(mapWindow.GRIP.hit, mapWindow.GRIP.hit)
    piece(grip, "ARTWORK", "grip")
    mapWindow.nameOnHover(grip, mapWindow.GRIP_STOP)
    mapWindow.gripButton = grip

    local function screenCursor()
        local x, y = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        return x / scale - UIParent:GetWidth() / 2, y / scale - UIParent:GetHeight() / 2
    end

    function mapWindow.placeAt(scale, x, y)
        local roomX = (UIParent:GetWidth() - root:GetWidth() * scale) / 2
        local roomY = (UIParent:GetHeight() - root:GetHeight() * scale) / 2
        mapWindow.x, mapWindow.y = math.max(-roomX, math.min(roomX, x)), math.max(-roomY, math.min(roomY, y))
        root:SetScale(scale)
        root:ClearAllPoints()
        root:SetPoint("CENTER", UIParent, "CENTER", mapWindow.x / scale, mapWindow.y / scale)
    end

    local function keepPlace()
        xiv.store("mapX", math.floor(mapWindow.x + 0.5))
        xiv.store("mapY", math.floor(mapWindow.y + 0.5))
        xiv.QuestPage.draw()
    end

    local function keepSize(size, x, y)
        mapWindow.placeAt(size / 100, x, y)
        xiv.store("mapScale", size)
        keepPlace()
    end

    grip:SetScript("OnMouseDown", function()
        local x, y = screenCursor()
        local halfX, halfY = root:GetWidth() * root:GetScale() / 2, root:GetHeight() * root:GetScale() / 2
        local left, top = mapWindow.x - halfX, mapWindow.y + halfY
        mapWindow.grip = { left = left, top = top, x = x - left - 2 * halfX, y = y - top + 2 * halfY }
    end)

    function mapWindow.dragGrip()
        local G, held = mapWindow.GRIP, mapWindow.grip
        local width, height = root:GetWidth(), root:GetHeight()
        local x, y = screenCursor()
        local across, down = x - held.x - held.left, held.top - y + held.y
        local scale = (across * width + down * height) / (width * width + height * height)

        local roomX = (UIParent:GetWidth() / 2 - held.left) / width
        local roomY = (UIParent:GetHeight() / 2 + held.top) / height
        scale = math.max(G.least, math.min(G.most, roomX, roomY, mapWindow.roomScale(width, height), scale))
        mapWindow.placeAt(scale, held.left + width * scale / 2, held.top - height * scale / 2)
    end

    grip:SetScript("OnMouseUp", function()
        local held = mapWindow.grip
        mapWindow.grip = nil
        if held then
            local size = math.floor(root:GetScale() * 100 + 0.5)
            keepSize(size, held.left + root:GetWidth() * size / 200, held.top - root:GetHeight() * size / 200)
        end
    end)

    function mapWindow.endStretch()
        if mapWindow.stretching then
            mapWindow.stretching = false
            keepSize(math.floor(root:GetScale() * 100 + 0.5), mapWindow.x, mapWindow.y)
        end
    end

    function mapWindow.stretch(x, y, elapsed)
        local grow = math.abs(x) > math.abs(y) and x or -y
        if grow == 0 then
            mapWindow.endStretch()
            return
        end

        local G = mapWindow.GRIP
        local scale = root:GetScale() * math.exp(grow * G.speed * elapsed)
        scale = math.max(G.least, math.min(G.most, mapWindow.roomScale(root:GetWidth(), root:GetHeight()), scale))
        mapWindow.stretching = true
        mapWindow.placeAt(scale, mapWindow.x, mapWindow.y)
    end

    local function newMover()
        local mover = CreateFrame("Frame", nil, corners)
        mover:SetFrameLevel(root:GetFrameLevel() + mapWindow.LEVELS.top)
        mover:EnableMouse(true)
        mover:SetScript("OnMouseDown", function()
            local x, y = screenCursor()
            mapWindow.move = { x = mapWindow.x - x, y = mapWindow.y - y }
        end)
        mover:SetScript("OnMouseUp", function()
            if mapWindow.move then
                mapWindow.move = nil
                keepPlace()
            end
        end)
        return mover
    end

    mapWindow.movers = { body = newMover(), log = newMover() }

    function mapWindow.dragMover()
        local x, y = screenCursor()
        mapWindow.placeAt(root:GetScale(), mapWindow.move.x + x, mapWindow.move.y + y)
    end
end

function mapWindow.logSide()
    if not xiv.setting("mapLog") then
        return 0
    end
    if xiv.setting("mapLogSide") == "left" then
        return -1
    end
    return 1
end

function mapWindow.fitScale(width, height)
    return math.min(xiv.setting("mapScale") / 100, mapWindow.roomScale(width, height))
end

local function placeText()
    for index, line in ipairs(lines) do
        local at = mapWindow.LINES[index]
        xiv.Window.font(line, mapWindow.TEXT_SIZE)
        xiv.Window.base(line, body, at.x, at.base, mapWindow.TEXT_SIZE)
    end

    local C = mapWindow.CURSOR_AT
    paper.layoutReadout(cursorText, {
        size = mapWindow.TEXT_SIZE, axis = mapWindow.AXIS, slanted = true,
        face = xiv.loadFont(mapWindow.PLACE_FONT) and mapWindow.PLACE_FONT or paper.FONT,
        to = "TOPRIGHT", x = -(mapWindow.logSide() > 0 and C.beside or C.right), base = C.base, align = 1,
    })
    paper.layoutReadout(playerText, {
        size = mapWindow.TEXT_SIZE, axis = mapWindow.AXIS, to = "BOTTOM", x = 0, base = -mapWindow.PLAYER_LIFT, align = 0.5,
        shadeRise = 2,
    })
end

local function placeBand()
    local B = mapWindow.BAND
    local y = B.rise + B.height / 2
    local cap = paper.size("bandLeft") * paper.UNIT
    for _, texture in pairs(band) do
        texture:ClearAllPoints()
        texture:SetHeight(B.height)
    end
    band.bandLeft:SetWidth(cap)
    band.bandLeft:SetPoint("TOPLEFT", root, "TOPLEFT", -B.out, y)
    band.bandRight:SetWidth(cap)
    band.bandRight:SetPoint("TOPRIGHT", root, "TOPRIGHT", B.out, y)
    band.bandMiddle:SetPoint("TOPLEFT", root, "TOPLEFT", cap - B.out, y)
    band.bandMiddle:SetPoint("TOPRIGHT", root, "TOPRIGHT", B.out - cap, y)

    xiv.Window.font(bandText, B.size)
    bandText:ClearAllPoints()
    bandText:SetPoint("CENTER", root, "TOP", 0, B.rise)
end

local function drawBand()
    local id = mapWindow.picked
    local on = id ~= nil and C_QuestLog.GetLogIndexForQuestID(id) ~= nil
    for _, texture in pairs(band) do
        texture:SetShown(on)
    end
    bandText:SetShown(on)
    if on then
        bandText:SetText(C_QuestLog.GetTitleForQuestID(id))
    end
end

local function layoutMovers(side)
    local M, movers = mapWindow.MOVER, mapWindow.movers
    movers.body:ClearAllPoints()
    movers.body:SetPoint("TOPLEFT", body, "TOPLEFT")
    movers.body:SetPoint("TOPRIGHT", body, "TOPRIGHT")
    movers.body:SetHeight(M.body)

    movers.log:SetShown(side ~= 0)
    movers.log:ClearAllPoints()
    if side < 0 then
        movers.log:SetPoint("TOPLEFT", root, "TOPLEFT")
        movers.log:SetPoint("TOPRIGHT", body, "TOPLEFT")
    else
        movers.log:SetPoint("TOPLEFT", body, "TOPRIGHT")
        movers.log:SetPoint("TOPRIGHT", root, "TOPRIGHT")
    end
    movers.log:SetHeight(M.log)
end

function mapWindow.layout()
    local P, side = mapWindow.PAPER, mapWindow.logSide()
    local width, height = mapWindow.WIDTH + 2 * P.x, mapWindow.HEIGHT + P.top + P.bottom
    local whole = width
    if side ~= 0 then
        whole = width + mapWindow.LOG_WIDTH
    end
    root:SetSize(whole, height)
    mapWindow.placeAt(mapWindow.fitScale(whole, height), xiv.setting("mapX"), xiv.setting("mapY"))
    body:SetSize(width, height)
    body:ClearAllPoints()
    body:SetPoint(side < 0 and "TOPRIGHT" or "TOPLEFT")
    layoutMovers(side)
    layoutRim(side)
    placeText()
    placeBand()
    drawBand()
    drawTools()

    local H = mapWindow.HINT
    paper.fit(cross, "crosshair", mapWindow.CROSS / paper.UNIT)
    if mapWindow.hintPill == nil then
        mapWindow.hintPill = xiv.Window.backdrop(hintBar, "BACKGROUND")
        xiv.Window.close(close, "ARTWORK"):SetAllPoints()
    end
    hintBar:ClearAllPoints()
    hintBar:SetPoint("TOP", root, "BOTTOM", 0, -H.below)
    for _, slot in ipairs(hints) do
        xiv.Window.font(slot.label, H.size)
        slot.label:SetTextColor(H.color[1], H.color[2], H.color[3])
    end
end

local function newLabel()
    local label = { copies = {}, dressed = false }
    label.text = names:CreateFontString(nil, "OVERLAY")
    label.text:SetWordWrap(false)
    return label
end

local function labelSize(label)
    if label.land then
        return mapWindow.LAND_SIZE * xiv.setting("mapPlaceSize") / 100
    end
    if label.exit or label.door then
        local size = mapWindow.world and mapWindow.WORLD_SIZE or mapWindow.EXIT_SIZE
        return size * xiv.setting("mapExitSize") / 100
    end
    return mapWindow.PLACE_SIZE * xiv.setting("mapPlaceSize") / 100
end

local function labelFont(label)
    if not label.exit and not label.door and xiv.loadFont(mapWindow.PLACE_FONT) then
        return mapWindow.PLACE_FONT
    end
    return paper.FONT
end

local function fontLabel(label)
    local size, path = labelSize(label), labelFont(label)
    label.wide = 0
    xiv.Window.font(label.text, size, path)
    if label.dressed then
        for _, copy in ipairs(label.copies) do
            xiv.Window.font(copy.fs, size, path)
        end
    end
end

local function addCopies(label)
    for ring, spec in ipairs(mapWindow.LABEL_RINGS) do
        for _, dir in ipairs(xiv.GlowText.DIRS) do
            local copy = names:CreateFontString(nil, "ARTWORK")
            copy:SetDrawLayer("ARTWORK", ring)
            copy:SetWordWrap(false)
            copy:SetPoint("CENTER", label.text, "CENTER", dir[1] * spec.r, dir[2] * spec.r)
            label.copies[#label.copies + 1] = { fs = copy, a = spec.a }
        end
    end
end

local function dressLabel(label)
    label.dressed = true
    if #label.copies == 0 then
        addCopies(label)
    end
    fontLabel(label)
    local text, edge = label.text:GetText(), label.edge
    for _, copy in ipairs(label.copies) do
        copy.fs:SetText(text)
        copy.fs:SetTextColor(edge[1], edge[2], edge[3], copy.a)
    end
end

local function showLabel(label, on)
    if label.on == on then
        return
    end
    label.on = on
    if on and not label.dressed then
        dressLabel(label)
    end
    label.text:SetShown(on)
    for _, copy in ipairs(label.copies) do
        copy.fs:SetShown(on)
    end
end

local function setLabel(label, text, colors)
    label.dressed, label.color, label.edge = false, colors.core, colors.edge
    fontLabel(label)
    label.text:SetText(text)
    label.text:SetTextColor(colors.core[1], colors.core[2], colors.core[3])
end

local function lightLabel(label, on)
    local color = on and mapWindow.AIMED_COLOR or label.color
    label.text:SetTextColor(color[1], color[2], color[3])
end

local function nameZones()
    local named = {}
    for ui, zone in pairs(rawget(_G, "XIVForeverMaps")) do
        local info = zone.dungeon == nil and C_Map.GetMapInfo(ui)
        if info then
            named[info.name] = ui
        end
    end
    mapWindow.zoneNamed = named
end

local function takeLabel(x, y)
    mapWindow.labelCount = mapWindow.labelCount + 1
    local label = mapWindow.labels[mapWindow.labelCount]
    if label == nil then
        label = newLabel()
        mapWindow.labels[mapWindow.labelCount] = label
    end
    label.x, label.y = x, y
    label.arrowX, label.arrowY = x, y
    label.exit, label.door, label.ui, label.land, label.near = false, false, nil, nil, nil
    label.point, label.on, label.drop = "CENTER", nil, 0
    return label
end

local function addPlace(name, x, y, near)
    local label = takeLabel(x, y)
    label.near = near
    setLabel(label, name, mapWindow.PLACE_COLORS)
end

local function addExit(name, x, y, dx, dy)
    local label = takeLabel(x, y)
    label.exit = true
    label.ui = mapWindow.zoneNamed[name]
    label.point = "TOP"
    if dy < -mapWindow.EXIT_UPRIGHT then
        label.point = "BOTTOM"
        label.y = y - mapWindow.EXIT_GAP
    elseif dy > mapWindow.EXIT_UPRIGHT then
        label.y = y + mapWindow.EXIT_GAP
    else
        label.x = x - dx * mapWindow.EXIT_BACK
        label.y = y + mapWindow.EXIT_BELOW
    end
    setLabel(label, name, mapWindow.EXIT_COLORS)
end

local function addStairs(ui, x, y)
    local label = takeLabel(x, y)
    label.exit, label.ui = true, ui
    label.point, label.drop = "TOP", mapWindow.STAIRS_DROP
    setLabel(label, xiv.DungeonMap.floorName(ui), mapWindow.EXIT_COLORS)
end

function mapWindow.nameDoors(list, named)
    local entrances, first = xiv.Entrances, mapWindow.labelCount + 1
    for at = 1, #list, entrances.FIELDS do
        local kind, id = list[at], list[at + 1]
        if entrances.instance(kind) and not named[id] then
            named[id] = true
            local name = entrances.name(kind, id)
            named[name] = true
            local label = takeLabel(paper.texel(mapWindow.zone, list[at + 2], list[at + 3]))
            label.door, label.ui = true, entrances.map(kind, id)
            label.point, label.drop = "TOP", mapWindow.DOOR_DROP
            for index = first, mapWindow.labelCount - 1 do
                local other = mapWindow.labels[index]
                if other.x == label.x and other.y == label.y then
                    label.drop = other.drop + labelSize(other) + mapWindow.DOOR_SPACE
                end
            end
            setLabel(label, name, mapWindow.EXIT_COLORS)
        end
    end
end

local function loadWorldLabels(sheet)
    for _, part in pairs(sheet.parts) do
        local label = takeLabel(part.x, part.y)
        label.land = part
        setLabel(label, C_Map.GetMapInfo(part.ui).name, mapWindow.PLACE_COLORS)
    end
    local zones = sheet.zones
    for at = 1, #zones, mapWindow.PLACE_FIELDS do
        local info = C_Map.GetMapInfo(zones[at])
        if info then
            local label = takeLabel(zones[at + 1], zones[at + 2])
            label.exit, label.ui = true, zones[at]
            setLabel(label, info.name, mapWindow.EXIT_COLORS)
        end
    end
end

local function nearby(x, y)
    local margin, size = worldMap.REACH * paper.ZONE_PX, paper.ZONE_PX
    return x > -margin and x < size + margin and y > -margin and y < size + margin
end

local function loadNearLabels(near, entry)
    local places = entry and entry.places or {}
    for at = 1, #places, mapWindow.PLACE_FIELDS do
        local x, y = near.x + places[at + 1] * near.scale, near.y + places[at + 2] * near.scale
        local name = nearby(x, y) and C_Map.GetAreaInfo(places[at])
        if name and name ~= "" then
            addPlace(name, x, y, near)
        end
    end
end

local function loadZoneLabels(ui)
    if mapWindow.zoneNamed == nil then
        nameZones()
    end
    local all = rawget(_G, "XIVForeverMapLabels")
    local entry = all and all[ui]
    if entry == nil then
        return
    end

    local exits, places = entry.exits, entry.places
    for at = 1, #exits, mapWindow.EXIT_FIELDS do
        local name = C_Map.GetAreaInfo(exits[at])
        if name ~= nil and name ~= "" then
            addExit(name, exits[at + 1], exits[at + 2], exits[at + 3], exits[at + 4])
        end
    end
    local links = entry.links or {}
    for at = 1, #links, xiv.DungeonMap.LINK_FIELDS do
        addStairs(links[at], links[at + 1], links[at + 2])
    end
    local named = {}
    if xiv.setting("mapIcons") and xiv.setting("mapDungeons") then
        local listed, learned = xiv.Entrances.lists(ui)
        mapWindow.nameDoors(listed, named)
        mapWindow.nameDoors(learned, named)
    end
    for at = 1, #places, mapWindow.PLACE_FIELDS do
        local name = paper.areaName(places[at])
        if name ~= nil and name ~= "" and not named[name] then
            addPlace(name, places[at + 1], places[at + 2], nil)
        end
    end
    for _, near in ipairs(mapWindow.around) do
        loadNearLabels(near, all[near.ui])
    end
end

local function loadLabels()
    for index = 1, mapWindow.labelCount do
        showLabel(mapWindow.labels[index], false)
    end
    mapWindow.labelZoom = nil
    if mapWindow.world == nil then
        mapWindow.labels, mapWindow.labelCount = mapWindow.labelSets.zone, 0
        loadZoneLabels(mapWindow.ui)
        return
    end
    mapWindow.labels = mapWindow.labelSets.world
    if mapWindow.labelSheet == mapWindow.world then
        mapWindow.labelCount = #mapWindow.labels
        return
    end
    mapWindow.labelSheet, mapWindow.labelCount = mapWindow.world, 0
    loadWorldLabels(mapWindow.world)
end

local function afar()
    return mapWindow.zoom < fit() * mapWindow.WORLD_NAMES
end

local function labelBox(label)
    if label.wide == 0 then
        label.wide = label.text:GetUnboundedStringWidth()
    end
    local w, h = label.wide, labelSize(label)
    local x, y = label.x * mapWindow.zoom, label.y * mapWindow.zoom
    if label.point == "TOP" then
        y = y + h / 2 + label.drop
    elseif label.point == "BOTTOM" then
        y = y - h / 2
    end
    return x, y, w, h
end

local function inward(at, half, low, high)
    local want = math.max(low + half, math.min(high - half, at))
    return at + math.max(-2 * half, math.min(2 * half, want - at))
end

local function labelSpot(label)
    local x, y, w, h = labelBox(label)
    if label.exit and mapWindow.world == nil then
        local left = mapWindow.WIDTH / 2 - mapWindow.cx * mapWindow.zoom
        local top = mapWindow.HEIGHT / 2 - mapWindow.cy * mapWindow.zoom
        local m = mapWindow.LABEL_MARGIN
        x = inward(left + x, w / 2, mapWindow.LABEL_LEFT, mapWindow.WIDTH - m) - left
        y = inward(top + y, h / 2, m, mapWindow.HEIGHT - m) - top
    end
    return x, y, w, h
end

local function roomFor(q)
    if xiv.setting("mapAllNames") then
        return math.huge
    end
    return math.floor(mapWindow.PLACE_NAMES * q ^ 2 + 0.5)
end

local function declutter()
    local gap = mapWindow.world and 0 or mapWindow.LABEL_GAP
    local q = mapWindow.zoom / fit()
    local lands, room, exits = false, 0, true
    if mapWindow.world then
        lands = afar()
    else
        room = roomFor(q)
        exits = xiv.setting("mapBeyond") == "hide" or xiv.MapFocus.nearness(q) > 0.5
        for _, near in ipairs(mapWindow.around) do
            near.room = near.close and roomFor(q * near.scale) or 0
        end
    end
    local kept = {}
    for index = 1, mapWindow.labelCount do
        local label = mapWindow.labels[index]
        local x, y, w, h = labelBox(label)
        local near = label.near
        local free = label.door or label.exit and exits or not label.exit and (near and near.room or room) > 0
        if mapWindow.world then
            free = (label.land ~= nil) == lands
        end
        if free then
            for _, other in ipairs(kept) do
                if math.abs(x - other[1]) * 2 < w + other[3] + 2 * gap and math.abs(y - other[2]) * 2 < h + other[4] + 2 * gap then
                    free = false
                    break
                end
            end
        end
        if free then
            kept[#kept + 1] = { x, y, w, h }
            if near then
                near.room = near.room - 1
            elseif not label.exit and not label.door then
                room = room - 1
            end
        end
        label.free = free
        if free and (mapWindow.world or not label.exit) then
            label.text:ClearAllPoints()
            label.text:SetPoint("CENTER", mapWindow.canvas, "TOPLEFT", x, -y)
        end
    end
    mapWindow.labelZoom = mapWindow.zoom
    mapWindow.labelWidth = mapWindow.labelCount > 0 and mapWindow.labels[1].text:GetUnboundedStringWidth() or nil
end

local function placeLabels()
    if mapWindow.labelZoom ~= mapWindow.zoom then
        declutter()
    end
    local left = mapWindow.WIDTH / 2 - mapWindow.cx * mapWindow.zoom
    local top = mapWindow.HEIGHT / 2 - mapWindow.cy * mapWindow.zoom
    local named = xiv.setting("mapNames")
    for index = 1, mapWindow.labelCount do
        local label = mapWindow.labels[index]
        if label.exit and label.free and mapWindow.world == nil then
            local x, y = labelSpot(label)
            label.text:ClearAllPoints()
            label.text:SetPoint("CENTER", view, "TOPLEFT", left + x, -(top + y))
        end
        showLabel(label, named and label.free)
    end
end

local function mapPoint(zone, x, y)
    local east = zone.left - x / paper.ZONE_PX * zone.span
    local north = zone.top - y / paper.ZONE_PX * zone.span
    return (zone.west - east) / zone.width, (zone.north - north) / zone.height
end

local function pinEnter(pin)
    if pin.id == mapWindow.picked and (xiv.QuestPage.shown() or xiv.setting("mapLog")) then
        return
    end
    GameTooltip:SetOwner(pin, "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink(GetQuestLink(pin.id))
    GameTooltip:Show()
end

function mapWindow.hidePickedTip()
    for index = 1, mapWindow.pinCount do
        local pin = mapWindow.pins[index]
        if pin.id == mapWindow.picked then
            hideTip(pin)
        end
    end
end

local function pinLeave(pin)
    mapWindow.point(nil)
    hideTip(pin)
end

local function pinClick(pin)
    mapWindow.select(pin.id, false)
end

local function newPin()
    local pin = CreateFrame("Button", nil, pinLayer)
    pin.mark = pin:CreateTexture(nil, "ARTWORK")
    pin.mark:SetAllPoints()
    pin.mark:SetTexture(xiv.DutyList.MARKS, nil, nil, "TRILINEAR")
    pin:SetScript("OnEnter", function()
        mapWindow.point(pin.id)
        pinEnter(pin)
    end)
    pin:SetScript("OnLeave", pinLeave)
    pin:SetScript("OnClick", pinClick)
    return pin
end

function mapWindow.mark(texture, id, going)
    local art = xiv.NPC_ART.quest
    local state = going or "offer"
    if C_QuestLog.IsComplete(id) then
        state = "report"
    end
    local cell = art.cells[xiv.QuestMarks.kind(id)][state]
    texture:SetTexCoord(cell[1] / art.width, (cell[1] + art.cell) / art.width, cell[2] / art.height,
        (cell[2] + art.cell) / art.height)
end

local function depth(ui, zoom)
    return zoom / worldMap.link(rawget(_G, "XIVForeverMaps")[ui]) / zoneFit()
end

local function blendAt(q)
    local B = mapWindow.BLEND
    local t = math.max(0, math.min(1, math.log(q / B.from) / math.log(B.full / B.from)))
    return t * t * (3 - 2 * t)
end

local function pinScale()
    if mapWindow.world == nil then
        return 1
    end
    local ui = under()
    local near = ui and blendAt(depth(ui, mapWindow.zoom)) or 0
    return mapWindow.WORLD_PIN + (1 - mapWindow.WORLD_PIN) * near
end

local function sizePins()
    local scale = pinScale()
    for index = 1, mapWindow.pinCount do
        local pin = mapWindow.pins[index]
        local size = mapWindow.PIN * scale
        if pin.id == mapWindow.picked then
            size = size * mapWindow.PIN_PICKED
        end
        pin:SetSize(size, size)
        pin:SetFrameLevel(pinLayer:GetFrameLevel() + (pin.id == mapWindow.picked and 2 or 1))
    end
end

local function takePin(id, x, y)
    mapWindow.pinCount = mapWindow.pinCount + 1
    local pin = mapWindow.pins[mapWindow.pinCount]
    if pin == nil then
        pin = newPin()
        mapWindow.pins[mapWindow.pinCount] = pin
    end
    pin.id, pin.x, pin.y = id, x, y
    mapWindow.mark(pin.mark, id, "next")
    pin:Show()
end

local function loadWorldPins()
    local maps = rawget(_G, "XIVForeverMaps")
    for index = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(index)
        if not info.isHeader and not info.isHidden then
            local map, x, y = xiv.DutyList.questPoint(info.questID)
            local zone = map and maps[map]
            if zone then
                takePin(info.questID, worldMap.point(zone.map, zone.north - y * zone.height, zone.west - x * zone.width))
            end
        end
    end
end

local function loadZonePins()
    local taken = {}
    for _, poi in ipairs(C_QuestLog.GetQuestsOnMap(mapWindow.ui) or {}) do
        taken[poi.questID] = true
        takePin(poi.questID, paper.texel(mapWindow.zone, poi.x, poi.y))
    end
    for _, near in ipairs(mapWindow.around) do
        for _, poi in ipairs(C_QuestLog.GetQuestsOnMap(near.ui) or {}) do
            local x, y = paper.texel(near.zone, poi.x, poi.y)
            x, y = near.x + x * near.scale, near.y + y * near.scale
            if not taken[poi.questID] and nearby(x, y) then
                taken[poi.questID] = true
                takePin(poi.questID, x, y)
            end
        end
    end
end

local function loadPins()
    mapWindow.pinCount, mapWindow.pinZoom, mapWindow.aimX = 0, nil, nil
    if xiv.setting("mapIcons") then
        if mapWindow.world then
            loadWorldPins()
        elseif mapWindow.zone.dungeon == nil then
            loadZonePins()
        end
    end
    for index = mapWindow.pinCount + 1, #mapWindow.pins do
        mapWindow.pins[index]:Hide()
    end
    sizePins()
    xiv.MapMarks.load()
    xiv.MapRoute.load()
end

local function placePins()
    local zoom = mapWindow.zoom
    if zoom == mapWindow.pinZoom then
        return
    end
    mapWindow.pinZoom = zoom
    for index = 1, mapWindow.pinCount do
        local pin = mapWindow.pins[index]
        pin:ClearAllPoints()
        pin:SetPoint("CENTER", mapWindow.canvas, "TOPLEFT", pin.x * zoom, -pin.y * zoom)
    end
end

local function shadeFor(ui, used)
    for _, shade in ipairs(mapWindow.shadeViews) do
        if shade.ui == ui and not used[shade] then
            used[shade] = true
            return shade
        end
    end
    return nil
end

local function spareShade(used)
    for _, shade in ipairs(mapWindow.shadeViews) do
        if not used[shade] then
            used[shade] = true
            return shade
        end
    end
    return nil
end

function mapWindow.assignShades(ui)
    local used = {}
    local mine = shadeFor(ui, used)
    for _, near in ipairs(mapWindow.around) do
        near.shade = near.inView and shadeFor(near.ui, used) or nil
    end
    mine = mine or spareShade(used)
    for _, near in ipairs(mapWindow.around) do
        if mine == nil and near.shade then
            mine, near.shade = near.shade, nil
        end
    end
    for _, near in ipairs(mapWindow.around) do
        if near.inView and near.shade == nil then
            near.shade = spareShade(used)
        end
    end
    for _, shade in ipairs(mapWindow.shadeViews) do
        shade.ahead = shade == mine
        if not used[shade] then
            xiv.QuestAreas.load(shade, shade.ui, "off", nil)
        end
    end
    mapWindow.shades = mine
end

local function loadAreas()
    local shown = mapWindow.world == nil and mapWindow.zone.dungeon == nil and xiv.setting("mapIcons")
    local how, id = shown and xiv.setting("mapAreas") or "off", mapWindow.pointed or mapWindow.picked
    mapWindow.assignShades(mapWindow.ui)
    xiv.QuestAreas.load(mapWindow.shades, mapWindow.ui, how, id)
    for _, near in ipairs(mapWindow.around) do
        if near.shade then
            xiv.QuestAreas.load(near.shade, near.ui, how, id)
        end
    end
end

local function placeAreas()
    if mapWindow.world then
        return
    end
    local zoom, wide, tall = mapWindow.zoom, mapWindow.WIDTH, mapWindow.HEIGHT
    local left, top = wide / 2 - mapWindow.cx * zoom, tall / 2 - mapWindow.cy * zoom
    xiv.QuestAreas.place(mapWindow.shades, left, -top, zoom, wide, tall)
    for _, near in ipairs(mapWindow.around) do
        if near.shade then
            xiv.QuestAreas.place(near.shade, left + near.x * zoom, -(top + near.y * zoom), zoom * near.scale, wide, tall)
        end
    end
end

local function measureNear()
    local zoom, changed = mapWindow.zoom, false
    local beyond, q = xiv.setting("mapBeyond") ~= "hide", zoom / zoneFit()
    local wide, tall = mapWindow.WIDTH / 2 / zoom, mapWindow.HEIGHT / 2 / zoom
    for _, near in ipairs(mapWindow.around) do
        local size = paper.ZONE_PX * near.scale
        local inView = beyond and math.abs(near.x + size / 2 - mapWindow.cx) < size * worldMap.HALF + wide
            and math.abs(near.y + size / 2 - mapWindow.cy) < size * worldMap.HALF + tall
        local close = beyond and q >= mapWindow.NEAR.zoom and q * near.scale >= mapWindow.NEAR.own
        changed = changed or inView ~= near.inView or (inView and close) ~= near.marked
        near.inView, near.close, near.marked = inView, close, inView and close
    end
    return changed
end

function mapWindow.point(id)
    if id ~= mapWindow.pointed then
        mapWindow.pointed = id
        loadAreas()
        placeAreas()
    end
end

local function flagAt()
    if mapWindow.world == nil and mapWindow.zone.dungeon == nil then
        local at = C_Map.GetUserWaypointPositionForMap(mapWindow.ui)
        if at then
            return paper.texel(mapWindow.zone, at:GetXY())
        end
    end
    local point = C_Map.GetUserWaypoint()
    local zone = point and rawget(_G, "XIVForeverMaps")[point.uiMapID]
    if zone == nil then
        return nil
    end
    local at = point.position
    local x, y = zone.north - at.y * zone.height, zone.west - at.x * zone.width
    if mapWindow.world then
        return worldMap.point(zone.map, x, y)
    elseif zone.map ~= mapWindow.zone.map then
        return nil
    end
    local u, v = paper.uv(mapWindow.zone, x, y)
    return u * paper.ZONE_PX, v * paper.ZONE_PX
end

local function placeFlag()
    local x, y = flagAt()
    flagMark:SetShown(x ~= nil)
    if x == nil then
        return
    end
    local w, h = paper.size("flag")
    w, h = w * paper.UNIT, h * paper.UNIT
    flagMark:SetSize(w, h)
    flagMark:ClearAllPoints()
    flagMark:SetPoint("CENTER", view, "TOPLEFT",
        mapWindow.WIDTH / 2 + (x - mapWindow.cx) * mapWindow.zoom + w * mapWindow.FLAG.x,
        -(mapWindow.HEIGHT / 2 + (y - mapWindow.cy) * mapWindow.zoom) + h * mapWindow.FLAG.y)
end

function mapWindow.titleStyle()
    if mapWindow.LATIN and xiv.setting("mapTitle") == "eorzean" then
        return mapWindow.TITLES.eorzean
    end
    return mapWindow.TITLES.plain
end

local function fitTitle(page)
    if page ~= worldPage then
        xiv.MapFocus.title(page)
        return
    end
    local style, W = mapWindow.titleStyle(), mapWindow.WORLD_TITLE
    local at = style == mapWindow.TITLES.eorzean and W.eorzean or W.plain
    page.text:SetTextColor(W.color[1], W.color[2], W.color[3])
    page.text:ClearAllPoints()
    page.text:SetPoint("CENTER", page.title, "TOPLEFT", W.x, -at.y)
    xiv.MapFocus.write(page.text, page.ui, style.font, at.size, W.width)
end

local function loadSheet(page, ui, zone)
    page.ui, page.zone, page.tiled = ui, zone, false
    page.whole:SetTexture(paper.zoneTexture(ui), "CLAMP", "CLAMP", "TRILINEAR")
    for _, texture in ipairs(page.tiles) do
        texture:Hide()
    end
    fitTitle(page)
end

local function loadTiles(page)
    page.tiled = true
    local cols, rows = page.zone.tiles, page.zone.rows or page.zone.tiles
    for row = 0, rows - 1 do
        for col = 0, cols - 1 do
            local index = row * cols + col + 1
            local texture = page.tiles[index]
            if texture == nil then
                texture = page.frame:CreateTexture(nil, "ARTWORK", nil, 1)
                paper.loose(texture)
                page.tiles[index] = texture
            end
            texture:SetTexture(paper.tileTexture(page.ui, row, col), "CLAMP", "CLAMP", "TRILINEAR")
        end
    end
end

local function placeSheet(page, cx, cy, zoom)
    local width, height = mapWindow.WIDTH / 2, mapWindow.HEIGHT / 2
    page.frame:SetSize(paper.ZONE_PX * zoom, paper.ZONE_PX * zoom)
    page.frame:ClearAllPoints()
    page.frame:SetPoint("TOPLEFT", view, "TOPLEFT", width - cx * zoom, cy * zoom - height)
    page.title:SetScale(zoom)

    local detail = zoom > mapWindow.DETAIL_AT
    if detail and not page.tiled then
        loadTiles(page)
    end
    if not page.tiled then
        return
    end
    local halfW, halfH = width / zoom, height / zoom
    local cols, rows = page.zone.tiles, page.zone.rows or page.zone.tiles
    local step = paper.ZONE_PX / cols
    for row = 0, rows - 1 do
        for col = 0, cols - 1 do
            local texture = page.tiles[row * cols + col + 1]
            local seen = detail and (col + 1) * step > cx - halfW and col * step < cx + halfW
                and (row + 1) * step > cy - halfH and row * step < cy + halfH
            if seen then
                texture:ClearAllPoints()
                texture:SetPoint("TOPLEFT", page.frame, "TOPLEFT", col * step * zoom, -row * step * zoom)
                texture:SetSize(step * zoom, step * zoom)
            end
            texture:SetShown(seen)
        end
    end
end

local function look(page)
    if page == mapWindow.page then
        page.cx, page.cy = mapWindow.cx, mapWindow.cy
        return mapWindow.zoom
    end
    local zoom = nil
    page.cx, page.cy, zoom = zoneView(page.zone, worldView())
    return zoom
end

local function placeCity()
    local city = mapWindow.city
    city.frame:SetShown(mapWindow.cityAlpha > 0)
    if mapWindow.cityAlpha == 0 then
        return
    end
    local cx, cy, zoom = mapWindow.cx, mapWindow.cy, mapWindow.zoom
    if mapWindow.cityUi ~= mapWindow.ui then
        cx, cy, zoom = zoneView(rawget(_G, "XIVForeverMaps")[mapWindow.cityUi], worldView())
    end
    xiv.MapGround.placeCity(city, mapWindow.cityUi, cx, cy, zoom)
    city.frame:SetAlpha(mapWindow.cityAlpha)
end

function mapWindow.centre()
    if mapWindow.world then
        local part, x, y, instance = worldMap.ground(mapWindow.cx, mapWindow.cy)
        return instance, x, y, part.span / paper.ZONE_PX / mapWindow.zoom
    end
    local zone = mapWindow.zone
    local yards = zone.span / paper.ZONE_PX
    return zone.map, zone.top - mapWindow.cy * yards, zone.left - mapWindow.cx * yards, yards / mapWindow.zoom
end

local function placePages()
    if mapWindow.zone.dungeon then
        mapWindow.ground.frame:Hide()
        mapWindow.city.frame:Hide()
        worldPage.frame:Hide()
        xiv.DungeonMap.place(mapWindow.dungeonSheet, mapWindow.ui, mapWindow.zone, mapWindow.cx, mapWindow.cy, mapWindow.zoom)
        xiv.MapFocus.place(mapWindow.pages, look, zoneFit())
        return
    end

    xiv.DungeonMap.drop(mapWindow.dungeonSheet)
    local P, map, x, y, u = mapWindow.PAPER_AT, mapWindow.centre()
    local wx, wy, zoom = worldView()
    local paperAlpha = 1
    if wx ~= nil then
        paperAlpha = math.max(0, math.min(1, math.log(P.none / u) / math.log(P.none / P.full)))
    end
    if paperAlpha > 0 then
        xiv.MapGround.place(mapWindow.ground, map, x, y, u, mapWindow.WIDTH, mapWindow.HEIGHT)
    end
    mapWindow.ground.frame:SetAlpha(paperAlpha)
    mapWindow.ground.frame:SetShown(paperAlpha > 0)

    local painted = paperAlpha < 1 and worldPage.zone ~= nil
    worldPage.frame:SetShown(painted)
    if painted then
        placeSheet(worldPage, wx, wy, zoom)
    end
    xiv.MapFocus.place(mapWindow.pages, look, zoneFit())
    placeCity()
end

local function placeCanvas()
    placePages()
    if mapWindow.world == nil and measureNear() then
        loadAreas()
        xiv.MapMarks.load()
        mapWindow.labelZoom = nil
    end
    mapWindow.canvas:ClearAllPoints()
    mapWindow.canvas:SetPoint("TOPLEFT", view, "TOPLEFT", mapWindow.WIDTH / 2 - mapWindow.cx * mapWindow.zoom,
        mapWindow.cy * mapWindow.zoom - mapWindow.HEIGHT / 2)
    placeLabels()
    placePins()
    placeAreas()
    placeFlag()
    xiv.MapMarks.place()
    xiv.MapRoute.place()
    drawTrack()
    names:SetAlpha(mapWindow.nameAlpha)
    areaLayer:SetAlpha(mapWindow.nameAlpha)
    areaLayer:SetShown(mapWindow.world == nil)
end

local function raisePage(page)
    if page.order == #mapWindow.pages then
        return
    end
    for _, other in ipairs(mapWindow.pages) do
        if other.order > page.order then
            xiv.MapFocus.setOrder(other, other.order - 1)
        end
    end
    xiv.MapFocus.setOrder(page, #mapWindow.pages)
end

local function claimPage(ui)
    local zone, best = rawget(_G, "XIVForeverMaps")[ui], nil
    for _, page in ipairs(mapWindow.pages) do
        if page.ui == ui then
            page.zone = zone
            raisePage(page)
            return page
        end
        if page ~= mapWindow.page and (best == nil or page.alpha < best.alpha) then
            best = page
        end
    end
    best.alpha = 0
    xiv.MapFocus.load(best, ui, zone)
    raisePage(best)
    return best
end

function mapWindow.lookAround()
    mapWindow.around = {}
    if mapWindow.world or xiv.setting("mapBeyond") == "hide" then
        return
    end
    for index, near in ipairs(worldMap.around(mapWindow.ui)) do
        mapWindow.around[index] = near
        near.inView, near.close, near.marked, near.shade = false, false, false, nil
    end
    measureNear()
end

local function activate(page, cx, cy, zoom)
    if mapWindow.aimed and (mapWindow.aimed.id or mapWindow.aimed.landmark) then
        hideTip(mapWindow.aimed)
    end
    mapWindow.aimed, mapWindow.land, mapWindow.pointed = nil, nil, nil
    mapWindow.page = page
    mapWindow.ui, mapWindow.zone = page.ui, page.zone
    mapWindow.world = page == worldPage and page.zone or nil
    mapWindow.tall = page.zone.tall or paper.ZONE_PX
    mapWindow.title, mapWindow.crossing = page.text, nil
    mapWindow.cx, mapWindow.cy, mapWindow.zoom = cx, cy, zoom
    page.since = GetTime()
    mapWindow.lookAround()
    loadLabels()
    loadPins()
    loadAreas()
end

local function loadWorld()
    local sheet = worldMap.sheet()
    if sheet ~= worldPage.zone then
        worldPage.zone = nil
        if sheet then
            loadSheet(worldPage, worldMap.UI, sheet)
        end
    end
end

local function groundPoint(x, y)
    local wx, wy = x, y
    if mapWindow.world == nil then
        local scale, left, top = worldMap.link(mapWindow.zone)
        if scale == nil or worldMap.UNDER[mapWindow.ui] then
            return mapWindow.ui, mapPoint(mapWindow.zone, x, y)
        end
        wx, wy = (x - left) / scale, (y - top) / scale
    end
    local ui = worldMap.zoneAt(wx, wy)
    if ui == nil and mapWindow.world then
        return nil
    elseif ui == nil then
        return mapWindow.ui, mapPoint(mapWindow.zone, x, y)
    end
    local _, north, west = worldMap.ground(wx, wy)
    local zone = rawget(_G, "XIVForeverMaps")[ui]
    return ui, (zone.west - west) / zone.width, (zone.north - north) / zone.height
end

local function setFlag(x, y)
    if mapWindow.zone.dungeon then
        xiv.Sounds.blocked()
        return
    end
    local fx, fy = flagAt()
    if fx then
        local dx, dy = (fx - x) * mapWindow.zoom, (fy - y) * mapWindow.zoom
        if dx * dx + dy * dy < mapWindow.FLAG.reach ^ 2 then
            C_Map.ClearUserWaypoint()
            xiv.Sounds.back()
            return
        end
    end
    local ui, u, v = groundPoint(x, y)
    if ui == nil or not C_Map.CanSetUserWaypointOnMap(ui) then
        xiv.Sounds.blocked()
        return
    end
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(ui, u, v))
    xiv.Sounds.accept()
end

local function cursor()
    local x, y = GetCursorPosition()
    local scale = view:GetEffectiveScale()
    return x / scale - view:GetLeft() - mapWindow.WIDTH / 2, view:GetTop() - y / scale - mapWindow.HEIGHT / 2
end

function mapWindow.keepOnPage()
    local halfW, halfH = mapWindow.WIDTH / 2 / mapWindow.zoom, mapWindow.HEIGHT / 2 / mapWindow.zoom
    mapWindow.cx = math.max(halfW, math.min(paper.ZONE_PX - halfW, mapWindow.cx))
    mapWindow.cy = math.max(halfH, math.min(paper.ZONE_PX - halfH, mapWindow.cy))
end

function mapWindow.worldFit()
    return mapWindow.WIDTH / paper.ZONE_PX
end

function mapWindow.margin(half, size, closeness)
    local E = mapWindow.WORLD_EDGE
    local over = math.max(0, math.min(1, (closeness - E.from) / (E.to - E.from)))
    return math.min(half / closeness * (1 - over * over * (3 - 2 * over)), size / 2)
end

function mapWindow.pull(at, was, half, size, closeness, before)
    local margin, former = mapWindow.margin(half, size, closeness), mapWindow.margin(half, size, before)
    local kept = (closeness - 1) / (before - 1)
    local low = margin - math.max(0, former - was) * kept
    local high = size - margin + math.max(0, was - size + former) * kept
    return math.max(low, math.min(high, at))
end

local function clamp(wasX, wasY, wasZoom)
    if mapWindow.zone.dungeon then
        mapWindow.keepOnPage()
        return
    end
    local scale, x, y = 1, 0, 0
    if mapWindow.world == nil then
        scale, x, y = worldMap.link(mapWindow.zone)
    end
    local left, top, right, bottom = 0, 0, paper.ZONE_PX, mapWindow.tall
    if scale then
        left, top, right, bottom = x, y, x + paper.ZONE_PX * scale, y + worldMap.sheet().tall * scale
    end
    local cx = math.max(math.min(left, wasX), math.min(math.max(right, wasX), mapWindow.cx))
    local cy = math.max(math.min(top, wasY), math.min(math.max(bottom, wasY), mapWindow.cy))

    local least = mapWindow.worldFit()
    local closeness, before = math.max(1, mapWindow.zoom * (scale or 0) / least), math.max(1, wasZoom * (scale or 0) / least)
    if closeness < before then
        local halfW, halfH = mapWindow.WIDTH / 2 / least, mapWindow.HEIGHT / 2 / least
        cx = x + scale * mapWindow.pull((cx - x) / scale, (wasX - x) / scale, halfW, paper.ZONE_PX, closeness, before)
        cy = y + scale * mapWindow.pull((cy - y) / scale, (wasY - y) / scale, halfH, worldMap.sheet().tall, closeness, before)
    end
    mapWindow.cx, mapWindow.cy = cx, cy
end

local function zoomWithin(zoom)
    local least, most = zoomRange()
    if mapWindow.world and under() == nil then
        most = math.max(mapWindow.WORLD_MAX, mapWindow.zoom)
    end
    return math.max(least, math.min(most, zoom))
end

local function asinh(x)
    local a = math.abs(x)
    local r = math.log(a + math.sqrt(a * a + 1))
    if x < 0 then
        return -r
    end
    return r
end

local function cosh(x)
    local e = math.exp(x)
    return (e + 1 / e) / 2
end

local function sinh(x)
    local e = math.exp(x)
    return (e - 1 / e) / 2
end

local function tanh(x)
    return 1 - 2 / (math.exp(2 * x) + 1)
end

function mapWindow.flightPath(x0, y0, w0, x1, y1, w1)
    local rho = mapWindow.FLY.curve
    local dx, dy = x1 - x0, y1 - y0
    local d = math.sqrt(dx * dx + dy * dy)
    local path = { x0 = x0, y0 = y0, w0 = w0, w1 = w1, dx = dx, dy = dy, d = d }
    if d < mapWindow.FLY.still then
        path.length = math.abs(math.log(w1 / w0)) / rho
        return path
    end
    local k = rho * rho * d
    local r0 = -asinh((w1 * w1 - w0 * w0 + k * k) / (2 * w0 * k))
    local r1 = -asinh((w1 * w1 - w0 * w0 - k * k) / (2 * w1 * k))
    path.r0 = r0
    path.length = (r1 - r0) / rho
    return path
end

function mapWindow.flightAt(path, s)
    if path.r0 == nil then
        local t = 1
        if path.length > 0 then
            t = s / path.length
        end
        return path.x0 + t * path.dx, path.y0 + t * path.dy, path.w0 * (path.w1 / path.w0) ^ t
    end
    local rho = mapWindow.FLY.curve
    local c = cosh(path.r0)
    local along = path.w0 / (rho * rho * path.d) * (c * tanh(rho * s + path.r0) - sinh(path.r0))
    return path.x0 + along * path.dx, path.y0 + along * path.dy, path.w0 * c / cosh(rho * s + path.r0)
end

local function ease(x)
    local t = x
    for _ = 1, 5 do
        t = t - (((t - 0.75) * t + 0.75) * t - x) / ((3 * t - 1.5) * t + 0.75)
    end
    return ((-1.7 * t + 2.4) * t + 0.3) * t
end

local function worldHeader()
    local world = C_Map.GetMapInfo(worldMap.UI).name
    lines[1]:SetText(mapWindow.land and C_Map.GetMapInfo(mapWindow.land.ui).name or world)
    lines[2]:SetText("--")
    lines[3]:SetText("> --")
    lines[4]:SetText("> --")
end

local function regionOf(ui, zone)
    if zone.dungeon then
        return xiv.DungeonMap.REGION
    end
    local info = C_Map.GetMapInfo(ui)
    return info and info.parentMapID
end

local function regionName(id)
    if id == xiv.DungeonMap.REGION then
        return DUNGEONS
    end
    local info = id and C_Map.GetMapInfo(id)
    return info and info.name or ""
end

local function zoneHeader()
    local name = paper.mapName(mapWindow.ui)
    lines[1]:SetText(regionName(regionOf(mapWindow.ui, mapWindow.zone)))
    lines[2]:SetText(name)
    local sub, spot = "", ""
    if mapWindow.ui == mapWindow.here then
        sub, spot = GetSubZoneText(), GetMinimapZoneText()
    end
    if mapWindow.zone.floors then
        spot, sub = spot ~= "" and spot or sub, xiv.DungeonMap.floorName(mapWindow.ui)
    end
    lines[3]:SetText("> " .. ((sub ~= "" and sub ~= name) and sub or "--"))
    lines[4]:SetText("> " .. ((spot ~= "" and spot ~= sub and spot ~= name) and spot or "--"))
end

local function header()
    openers[3]:SetShown(mapWindow.zone.floors ~= nil)
    if mapWindow.world then
        worldHeader()
    else
        zoneHeader()
    end
    fitTitle(mapWindow.page)
end

local function watchLand()
    local land = nil
    if not afar() then
        land = worldMap.land(mapWindow.cx)
    end
    if land ~= mapWindow.land then
        mapWindow.land = land
        header()
    end
end

local function placeMarker(zone, x, y)
    local fu, fv = paper.uv(zone, x, y)
    local sx = mapWindow.WIDTH / 2 + (fu * paper.ZONE_PX - mapWindow.cx) * mapWindow.zoom
    local sy = -(mapWindow.HEIGHT / 2 + (fv * paper.ZONE_PX - mapWindow.cy) * mapWindow.zoom)
    local facing = GetPlayerFacing() or 0
    marker:SetSize(mapWindow.MARKER, mapWindow.MARKER)
    marker:SetRotation(facing)
    marker:ClearAllPoints()
    marker:SetPoint("CENTER", view, "TOPLEFT", sx, sy)
    local dx, dy = paper.cone(cone, paper.UNIT, xiv.CameraYaw.angle(facing))
    cone:ClearAllPoints()
    cone:SetPoint("CENTER", view, "TOPLEFT", sx + dx, sy + dy)
end

local function centered(zone, x, y)
    local fu, fv = paper.uv(zone, x, y)
    local reach = mapWindow.CENTERED / mapWindow.zoom
    return math.abs(fu * paper.ZONE_PX - mapWindow.cx) < reach and math.abs(fv * paper.ZONE_PX - mapWindow.cy) < reach
end

local function showCursor()
    if mapWindow.world or mapWindow.zone.dungeon then
        return
    end
    local ox, oy = 0, 0
    if not xiv.GameSettings.gamepad() and view:IsMouseOver() then
        ox, oy = cursor()
    end
    local x, y, at = mapWindow.cx + ox / mapWindow.zoom, mapWindow.cy + oy / mapWindow.zoom, mapWindow.readAt
    if x ~= at.x or y ~= at.y or mapWindow.ui ~= at.ui or not cursorText.placed then
        at.x, at.y, at.ui = x, y, mapWindow.ui
        local _, u, v = groundPoint(x, y)
        paper.showReadout(cursorText, u * 100, v * 100)
    end
end

local function glyph(texture, key, size)
    local V = xiv.MenuView
    local cell = V.CELLS[key]
    texture:SetTexture(V.TEXTURES .. (V.GLYPH_FILES[xiv.Pad.style()] or V.GLYPH_FILES.Letters))
    texture:SetTexCoord(cell[1] / V.GLYPH_TEXTURE_W, (cell[1] + cell[3]) / V.GLYPH_TEXTURE_W, cell[2] / V.GLYPH_TEXTURE_H,
        (cell[2] + cell[4]) / V.GLYPH_TEXTURE_H)
    local width = size * cell[3] / cell[4]
    texture:SetSize(width, size)
    return width
end

local function hintKey(hint)
    if not hint.hud then
        return hint.key
    end
    return xiv.MenuView.CELLS[xiv.Pad.HUD] and xiv.Pad.HUD
end

local function hintSet()
    local sets, aimed = mapWindow.HINT_SETS, mapWindow.aimed
    if mapWindow.reading then
        return sets.reading
    elseif mapWindow.tool == mapWindow.GRIP_STOP then
        return sets.grip
    elseif mapWindow.tool then
        return sets.tool
    elseif xiv.setting("mapHints") == "all" or mapWindow.hintsHeld then
        return sets.all
    elseif mapWindow.listed and mapWindow.picked then
        return sets.picked
    elseif aimed == nil then
        return mapWindow.zone.floors and sets.floors or sets.map
    elseif aimed.landmark then
        return aimed.entrance and xiv.Entrances.map(aimed.entrance, aimed.from) and sets.dungeon or sets.landmark
    elseif aimed.id == nil then
        return sets.place
    elseif aimed.id == mapWindow.picked then
        return sets.picked
    end
    return sets.quest
end

local function drawHints()
    local H = mapWindow.HINT
    local x, set, shown = H.pad, hintSet(), 0
    for index, slot in ipairs(hints) do
        local hint = mapWindow.HINTS[set[index]]
        if hint == mapWindow.HINTS.zones and mapWindow.zone.floors then
            hint = mapWindow.HINTS.floors
        end
        local key = hint and hintKey(hint)
        if (hint == mapWindow.HINTS.details and not xiv.QuestPage.available())
            or (hint == mapWindow.HINTS.select and xiv.QuestPage.place() == nil)
            or (hint == mapWindow.HINTS.pick and xiv.QuestPage.place() ~= nil)
            or (hint == mapWindow.HINTS.flag and mapWindow.zone.dungeon) then
            key = nil
        end
        slot.glyph:SetShown(key ~= nil)
        slot.label:SetShown(key ~= nil)
        if key then
            if shown > 0 then
                x = x + H.spread
            end
            shown = shown + 1
            local width = glyph(slot.glyph, key, H.glyph)
            slot.glyph:ClearAllPoints()
            slot.glyph:SetPoint("LEFT", hintBar, "LEFT", x, 0)
            slot.label:SetText(hint.label)
            slot.label:ClearAllPoints()
            slot.label:SetPoint("LEFT", hintBar, "LEFT", x + width + H.gap, 0)
            x = x + width + H.gap + slot.label:GetUnboundedStringWidth()
        end
    end
    x = x + H.pad
    hintBar:SetSize(x, H.h)
    xiv.Window.layoutSlices(mapWindow.hintPill, hintBar, 0, 0, x, H.h, 1)
    xiv.Window.tintSlices(mapWindow.hintPill, 0, 0, 0, H.alpha)
    xiv.Window.showSlices(mapWindow.hintPill, true)
end

local function dressCursor()
    cursorText.frame:SetShown(mapWindow.dressed and mapWindow.world == nil and mapWindow.zone.dungeon == nil)
end

local function arrive()
    local drag = mapWindow.drag
    if drag then
        drag.ox, drag.oy = cursor()
        drag.cx, drag.cy, drag.moved = mapWindow.cx, mapWindow.cy, true
    end
    header()
    dressCursor()
    if mapWindow.active then
        drawHints()
    end
end

function mapWindow.unlist()
    if mapWindow.listed then
        mapWindow.listed = false
        mapWindow.redrawHints()
    end
end

local function draw(ui, zone)
    mapWindow.unlist()
    mapWindow.flight, mapWindow.anchorX, mapWindow.anchorY = nil, 0, 0
    loadWorld()
    for _, page in ipairs(mapWindow.pages) do
        page.alpha = 0
    end
    local page = worldPage
    if ui ~= worldMap.UI then
        page = claimPage(ui)
        page.alpha = 1
    end
    activate(page, paper.ZONE_PX / 2, (zone.tall or paper.ZONE_PX) / 2, 1)
    mapWindow.zoom, mapWindow.nameAlpha, mapWindow.roamed = fit(), 1, false
    mapWindow.cityUi = worldMap.UNDER[ui] and ui or mapWindow.cityUi
    mapWindow.cityAlpha = worldMap.UNDER[ui] and 1 or 0
    xiv.MapGround.drop(mapWindow.ground)
    placeCanvas()
    arrive()
end

local function enter(ui)
    local cx, cy, zoom = zoneView(rawget(_G, "XIVForeverMaps")[ui], worldView())
    if mapWindow.world then
        mapWindow.nameAlpha = 0
    end
    activate(claimPage(ui), cx, cy, zoom)
    arrive()
end

local function leave()
    local cx, cy, zoom = worldView()
    mapWindow.nameAlpha = 0
    activate(worldPage, cx, cy, zoom)
    watchLand()
    arrive()
end

local function settle()
    local B, flight = mapWindow.BLEND, mapWindow.flight
    local to = flight and flight.to
    if mapWindow.world == nil then
        if worldMap.link(mapWindow.zone) == nil or mapWindow.zoom >= zoneFit() * B.leave then
            return
        end
        local wx, wy, zoom = worldView()
        local ui = worldMap.focusAt(wx, wy, zoom / zoneFit())
        if to == nil and ui and ui ~= mapWindow.ui and depth(ui, zoom) >= B.enter then
            enter(ui)
            return
        end
        leave()
    end
    local ui = to or under()
    if ui and depth(ui, mapWindow.zoom) >= B.enter then
        enter(ui)
    end
end

local function setView(cx, cy, zoom)
    mapWindow.unlist()
    local wasX, wasY, wasZoom = mapWindow.cx, mapWindow.cy, mapWindow.zoom
    mapWindow.cx, mapWindow.cy, mapWindow.zoom, mapWindow.roamed = cx, cy, zoom, true
    clamp(wasX, wasY, wasZoom)
    settle()
    if mapWindow.world then
        watchLand()
    end
    placeCanvas()
end

local function watchFocus()
    if mapWindow.world or mapWindow.flight or not mapWindow.roamed or worldMap.link(mapWindow.zone) == nil then
        mapWindow.crossing = nil
        return
    end
    local at, x, y, zoom = mapWindow.under, worldView()
    if x ~= at.x or y ~= at.y or zoom ~= at.zoom then
        at.x, at.y, at.zoom, at.ui = x, y, zoom, worldMap.focusAt(x, y, zoom / zoneFit())
    end
    if at.ui == nil or at.ui == mapWindow.ui then
        mapWindow.crossing = nil
    elseif at.ui ~= mapWindow.crossing then
        mapWindow.crossing, mapWindow.crossedAt = at.ui, GetTime()
    elseif GetTime() - mapWindow.crossedAt >= mapWindow.CROSSING then
        enter(at.ui)
        placeCanvas()
    end
end

function mapWindow.zoomBy(step, ox, oy)
    mapWindow.flight, mapWindow.anchorX, mapWindow.anchorY = nil, ox, oy
    local zoom = zoomWithin(mapWindow.zoom * step)
    setView(mapWindow.cx + ox / mapWindow.zoom - ox / zoom, mapWindow.cy + oy / mapWindow.zoom - oy / zoom, zoom)
end

view:SetScript("OnMouseWheel", function(_, delta)
    mapWindow.wheel = mapWindow.wheel + delta * math.log(mapWindow.ZOOM_STEP)
end)

local function turnWheel(elapsed)
    local W, left = mapWindow.WHEEL, mapWindow.wheel
    local step = left * math.min(1, elapsed * W.rate)
    if math.abs(left) < W.done then
        step = left
    end
    mapWindow.wheel = left - step

    local ox, oy = cursor()
    mapWindow.zoomBy(math.exp(step), ox, oy)
end

function mapWindow.easeOut(elapsed)
    local _, most = zoomRange()
    local zoom = mapWindow.zoom + (most - mapWindow.zoom) * math.min(1, elapsed * mapWindow.BLEND.rate)
    if zoom < most * 1.001 then
        zoom = most
    end
    mapWindow.zoom = zoom
    placeCanvas()
end

local function takeOff(from, to, spec)
    mapWindow.unlist()
    local path = mapWindow.flightPath(from[1], from[2], mapWindow.WIDTH / from[3], to[1], to[2], mapWindow.WIDTH / to[3])
    local speed = mapWindow.FLY.speed * xiv.setting("mapFlySpeed") / 100
    spec.path, spec.start = path, GetTime()
    spec.time = math.max(mapWindow.FLY.least, math.min(mapWindow.FLY.most, path.length / speed))
    mapWindow.anchorX, mapWindow.anchorY = 0, 0
    mapWindow.flight = spec
end

function mapWindow.flyTo(cx, cy, zoom)
    zoom = zoomWithin(zoom)
    if not xiv.setting("mapFly") then
        mapWindow.flight, mapWindow.anchorX, mapWindow.anchorY = nil, 0, 0
        setView(cx, cy, zoom)
        return
    end
    local wx, wy, wide = worldView()
    if wx == nil then
        takeOff({ mapWindow.cx, mapWindow.cy, mapWindow.zoom }, { cx, cy, zoom }, {})
        return
    end
    local tx, ty, tall = cx, cy, zoom
    if mapWindow.world == nil then
        local scale, x, y = worldMap.link(mapWindow.zone)
        tx, ty, tall = (cx - x) / scale, (cy - y) / scale, zoom * scale
    end
    takeOff({ wx, wy, wide }, { tx, ty, tall }, { world = true, to = mapWindow.world == nil and mapWindow.ui or nil })
end

local function fly()
    local flight = mapWindow.flight
    local t = math.min(1, (GetTime() - flight.start) / flight.time)
    local x, y, w = mapWindow.flightAt(flight.path, ease(t) * flight.path.length)
    local zoom = mapWindow.WIDTH / w
    if flight.world and mapWindow.world == nil then
        x, y, zoom = zoneView(mapWindow.zone, x, y, zoom)
    end
    mapWindow.cx, mapWindow.cy, mapWindow.zoom = x, y, zoom
    if flight.world then
        settle()
    elseif mapWindow.zone.dungeon then
        mapWindow.keepOnPage()
    end
    if t >= 1 then
        mapWindow.flight = nil
        if flight.to and flight.to ~= mapWindow.ui then
            enter(flight.to)
        end
        mapWindow.roamed = false
    end
    placeCanvas()
end

function mapWindow.travel(ui, cx, cy, zoom)
    if ui == mapWindow.ui then
        mapWindow.flyTo(cx, cy, zoom)
        return
    end
    local zone = rawget(_G, "XIVForeverMaps")[ui]
    local wx, wy, wide = worldView()
    local scale, x, y = worldMap.link(zone)
    if not xiv.setting("mapFly") or wx == nil or scale == nil then
        draw(ui, zone)
        mapWindow.flyTo(cx, cy, zoom)
        return
    end
    zoom = math.max(zoneFit(), math.min(closestZoom(zone), zoom))
    takeOff({ wx, wy, wide }, { (cx - x) / scale, (cy - y) / scale, zoom * scale }, { world = true, to = ui })
end

function mapWindow.show(ui)
    local zone, cx, cy, zoom = rawget(_G, "XIVForeverMaps")[ui], mapWindow.cx, mapWindow.cy, mapWindow.zoom
    if zone.dungeon then
        xiv.DungeonMap.choose(ui)
    end
    if ui ~= mapWindow.ui and xiv.DungeonMap.aligned(mapWindow.zone, zone) then
        draw(ui, zone)
        setView(cx, cy, zoom)
        return
    end
    if xiv.setting("mapFly") then
        mapWindow.travel(ui, paper.ZONE_PX / 2, paper.ZONE_PX / 2, zoneFit())
        return
    end
    draw(ui, zone)
end

local function ascend(wx, wy, zoom)
    local x, y, wide = worldView()
    if mapWindow.world == nil and xiv.setting("mapFly") and x ~= nil then
        takeOff({ x, y, wide }, { wx, wy, zoom }, { world = true })
        return
    end
    if mapWindow.world == nil then
        draw(worldMap.UI, worldMap.sheet())
    end
    mapWindow.flyTo(wx, wy, zoom)
end

local function near(wx, wy)
    local size = worldMap.sheet().tall
    if not xiv.GameSettings.gamepad() then
        local halfW, halfH = mapWindow.WIDTH / 2 / mapWindow.worldFit(), mapWindow.HEIGHT / 2 / mapWindow.worldFit()
        local side, over = mapWindow.margin(halfW, paper.ZONE_PX, mapWindow.WORLD_NEAR), mapWindow.margin(halfH, size, mapWindow.WORLD_NEAR)
        wx = math.max(side, math.min(paper.ZONE_PX - side, wx))
        wy = math.max(over, math.min(size - over, wy))
    end
    return wx, wy, mapWindow.worldFit() * mapWindow.WORLD_NEAR
end

function mapWindow.overview()
    local sheet = worldMap.sheet()
    if sheet == nil then
        xiv.Sounds.blocked()
        return
    end
    ascend(paper.ZONE_PX / 2, sheet.tall / 2, mapWindow.worldFit())
end

function mapWindow.rise()
    if atTop() then
        xiv.Sounds.blocked()
        return
    end
    local wx, wy, zoom = worldView()
    if wx == nil or zoom < mapWindow.worldFit() * mapWindow.WORLD_NEAR * 1.05 then
        mapWindow.overview()
        return
    end
    ascend(near(wx, wy))
end

function mapWindow.pick(id)
    mapWindow.picked, mapWindow.pointed = id, nil
    local map, x, y = xiv.QuestFacts.goal(id)
    local zone = map and rawget(_G, "XIVForeverMaps")[map]
    if zone then
        local px, py = paper.texel(zone, x, y)
        local zoom = zoneFit() * mapWindow.FLY.quest
        if map == mapWindow.ui then
            zoom = math.max(mapWindow.zoom, zoom)
        end
        mapWindow.travel(map, px, py, zoom)
    end
    sizePins()
    loadAreas()
    placeAreas()
    xiv.QuestAreas.shine(mapWindow.shadeViews, zone and map or mapWindow.ui, id)
    drawBand()
    if xiv.setting("mapLog") then
        mapWindow.hidePickedTip()
    end
    xiv.Minimap.expire()
    xiv.QuestPage.picked()
    xiv.MapLog.draw()
    mapWindow.redrawHints()
end

function mapWindow.select(id, reading)
    if id ~= mapWindow.picked then
        mapWindow.pick(id)
    end
    if xiv.QuestPage.available() then
        xiv.Sounds.accept()
        xiv.QuestPage.show()
        if reading then
            mapWindow.read(true)
        end
    end
end

function mapWindow.whereabouts()
    local ui, zone, x, y = paper.where()
    if ui == nil and xiv.DungeonMap.inside then
        ui = xiv.DungeonMap.inside
        zone = rawget(_G, "XIVForeverMaps")[ui]
    end
    return ui, zone, x, y
end

function mapWindow.home()
    local ui, zone, x, y = mapWindow.whereabouts()
    if ui == nil then
        return
    elseif x == nil then
        mapWindow.show(ui)
        return
    end
    local u, v = paper.uv(zone, x, y)
    local zoom = zoneFit()
    if ui == mapWindow.ui then
        zoom = mapWindow.zoom
    elseif xiv.setting("mapOpen") ~= "zone" then
        zoom = zoom * mapWindow.OPEN_ZOOM
    end
    mapWindow.travel(ui, u * paper.ZONE_PX, v * paper.ZONE_PX, zoom)
end

local function openView(ui)
    local how, left = xiv.setting("mapOpen"), mapWindow.left
    if ui == nil or how == "zone" then
        return
    elseif how == "last" and left and left.here == ui then
        if left.ui ~= mapWindow.ui then
            draw(left.ui, left.ui == worldMap.UI and worldMap.sheet() or rawget(_G, "XIVForeverMaps")[left.ui])
        end
        setView(left.cx, left.cy, left.zoom)
        mapWindow.roamed = false
        return
    end
    local _, zone, x, y = paper.where()
    if zone == nil then
        return
    end
    local u, v = paper.uv(zone, x, y)
    setView(u * paper.ZONE_PX, v * paper.ZONE_PX, zoneFit() * mapWindow.OPEN_ZOOM)
    mapWindow.roamed = false
end

function mapWindow.keepPick()
    local picked = mapWindow.picked
    if picked == nil or C_QuestLog.GetLogIndexForQuestID(picked) == nil then
        mapWindow.picked = xiv.QuestPage.first()
    end
end

local function aimedPin()
    local best, reach = nil, mapWindow.PAD.snap
    for index = 1, mapWindow.pinCount do
        local pin = mapWindow.pins[index]
        local dx = (pin.x - mapWindow.cx) * mapWindow.zoom
        local dy = (pin.y - mapWindow.cy) * mapWindow.zoom
        local distance = math.sqrt(dx * dx + dy * dy)
        if distance < reach then
            best, reach = pin, distance
        end
    end
    return best or xiv.MapMarks.nearest(reach)
end

local function namedAt(x, y)
    local E = mapWindow.EXIT_AIM
    for index = 1, mapWindow.labelCount do
        local label = mapWindow.labels[index]
        if label.ui or label.land then
            local lx, ly, w, h = labelSpot(label)
            if label.text:IsShown() and math.abs(lx - x) < w / 2 + E.pad and math.abs(ly - y) < h / 2 + E.pad then
                return label
            end
            local dx, dy = label.arrowX * mapWindow.zoom - x, label.arrowY * mapWindow.zoom - y
            if mapWindow.world == nil and not label.door and dx * dx + dy * dy < E.reach * E.reach then
                return label
            end
        end
    end
    return nil
end

local function placeAt(x, y)
    local label = namedAt(x * mapWindow.zoom, y * mapWindow.zoom)
    if label or mapWindow.world == nil then
        return label
    end
    local ui = worldMap.zoneAt(x, y)
    if ui == nil then
        return nil
    end
    local land = afar() and worldMap.land(x) or nil
    for index = 1, mapWindow.labelCount do
        label = mapWindow.labels[index]
        if (land and label.land == land) or (land == nil and label.ui == ui) then
            return label
        end
    end
    return nil
end

local function aim(target)
    if target == mapWindow.aimed then
        return
    end
    local last = mapWindow.aimed
    if last and (last.id or last.landmark) then
        hideTip(last)
    elseif last then
        lightLabel(last, false)
    end
    mapWindow.aimed = target
    if target and target.id and target.id ~= mapWindow.picked then
        mapWindow.point(target.id)
    elseif last and last.id and last.id == mapWindow.pointed then
        mapWindow.point(nil)
    end
    if target and target.id then
        pinEnter(target)
    elseif target and target.landmark then
        xiv.MapMarks.enter(target)
    elseif target then
        lightLabel(target, true)
    end
    if mapWindow.active then
        drawHints()
    end
end

local function aimAt(x, y, pins)
    if x == mapWindow.aimX and y == mapWindow.aimY and mapWindow.zoom == mapWindow.aimZoom then
        return
    end
    mapWindow.aimX, mapWindow.aimY, mapWindow.aimZoom = x, y, mapWindow.zoom
    aim(pins and aimedPin() or placeAt(x, y))
end

local function openPlace(label)
    xiv.Sounds.accept()
    if label.land then
        mapWindow.flyTo(near(label.land.x, label.land.y))
    else
        mapWindow.show(label.ui)
    end
end

view:SetScript("OnMouseDown", function(_, button)
    if button == "RightButton" then
        mapWindow.rise()
    elseif button == "LeftButton" then
        mapWindow.flight = nil
        local ox, oy = cursor()
        mapWindow.anchorX, mapWindow.anchorY = 0, 0
        if IsControlKeyDown() then
            setFlag(mapWindow.cx + ox / mapWindow.zoom, mapWindow.cy + oy / mapWindow.zoom)
            return
        end
        mapWindow.drag = { ox = ox, oy = oy, cx = mapWindow.cx, cy = mapWindow.cy }
    end
end)

view:SetScript("OnMouseUp", function()
    local drag = mapWindow.drag
    mapWindow.drag = nil
    if drag == nil then
        return
    end
    local ox, oy = cursor()
    if not drag.moved and math.abs(ox - drag.ox) < mapWindow.CLICK and math.abs(oy - drag.oy) < mapWindow.CLICK then
        local label = placeAt(mapWindow.cx + ox / mapWindow.zoom, mapWindow.cy + oy / mapWindow.zoom)
        if label then
            openPlace(label)
        end
    end
end)

local function point()
    if mapWindow.drag or mapWindow.flight then
        return
    end
    if not view:IsMouseOver() then
        mapWindow.aimX = nil
        aim(nil)
        return
    end
    local ox, oy = cursor()
    aimAt(mapWindow.cx + ox / mapWindow.zoom, mapWindow.cy + oy / mapWindow.zoom, false)
end

local function pull(elapsed)
    local pin = mapWindow.aimed
    if pin == nil or not (pin.id or pin.landmark) or mapWindow.flight then
        return
    end
    local dx, dy = pin.x - mapWindow.cx, pin.y - mapWindow.cy
    if dx * dx + dy * dy < 0.25 then
        return
    end
    local k = math.min(1, elapsed * mapWindow.PAD.pull)
    mapWindow.cx, mapWindow.cy = mapWindow.cx + dx * k, mapWindow.cy + dy * k
    placeCanvas()
end

local function push(stick)
    local dead = mapWindow.PAD.dead
    local tilt = math.sqrt(stick.x * stick.x + stick.y * stick.y)
    if tilt < dead then
        return 0, 0
    end
    local force = ((tilt - dead) / (1 - dead)) ^ 2 / tilt
    return stick.x * force, stick.y * force
end

local function steer(elapsed)
    local state = C_GamePad.GetDeviceMappedState()
    if state == nil then
        return
    end
    local linked = state.buttons[xiv.Pad.index("PADLSHOULDER")] and state.buttons[xiv.Pad.index("PADRSHOULDER")]
    if linked and not mapWindow.linked then
        setFlag(mapWindow.cx, mapWindow.cy)
    end
    mapWindow.linked = linked
    local held = state.buttons[xiv.Pad.index("PADLSHOULDER")] == true
    if held ~= mapWindow.hintsHeld then
        mapWindow.hintsHeld = held
        drawHints()
    end

    local P = mapWindow.PAD
    local panX, panY = push(mapWindow.STICKS.Movement)
    local _, zoom = push(mapWindow.STICKS.Camera)
    if mapWindow.reading then
        xiv.QuestPage.turn(-zoom * elapsed)
        zoom = 0
    elseif mapWindow.tool == mapWindow.GRIP_STOP then
        mapWindow.stretch(panX, panY, elapsed)
        panX, panY = 0, 0
    end
    if panX == 0 and panY == 0 and zoom == 0 then
        aimAt(mapWindow.cx, mapWindow.cy, true)
        pull(elapsed)
        return
    end

    mapWindow.flight, mapWindow.anchorX, mapWindow.anchorY = nil, 0, 0
    zoom = zoomWithin(mapWindow.zoom * math.exp(zoom * P.zoom * elapsed))
    setView(mapWindow.cx + panX * P.pan * elapsed / zoom, mapWindow.cy - panY * P.pan * elapsed / zoom, zoom)
    aimAt(mapWindow.cx, mapWindow.cy, true)
end

local function byName(a, b)
    return a.name < b.name
end

local function buildRegions()
    local regions, found = {}, {}
    for ui, zone in pairs(rawget(_G, "XIVForeverMaps")) do
        local id = not zone.same and ui == xiv.DungeonMap.first(ui, zone) and regionOf(ui, zone)
        if id then
            local region = found[id]
            if region == nil then
                region = { id = id, name = regionName(id), zones = {} }
                found[id] = region
                regions[#regions + 1] = region
            end
            region.zones[#region.zones + 1] = { ui = ui, name = paper.mapName(ui) }
        end
    end
    table.sort(regions, byName)
    for _, region in ipairs(regions) do
        table.sort(region.zones, byName)
    end
    mapWindow.regions = regions
end

local function zoneItems(region)
    local items, first = {}, xiv.DungeonMap.first(mapWindow.ui, mapWindow.zone)
    for index, zone in ipairs(region.zones) do
        items[index] = { label = zone.name, current = zone.ui == first, run = function()
            mapWindow.show(zone.ui)
        end }
    end
    return items
end

local function openMenu(anchor, items, drop)
    xiv.HudMenu.open(anchor, items, nil, { drop = drop, pad = mapWindow.active })
end

local function regionHere()
    if mapWindow.world then
        return worldMap.land(mapWindow.cx).ui
    end
    return regionOf(mapWindow.ui, mapWindow.zone)
end

function mapWindow.regionMenu(anchor)
    if mapWindow.regions == nil then
        buildRegions()
    end
    local items = {}
    if worldMap.sheet() then
        items[1] = { label = C_Map.GetMapInfo(worldMap.UI).name, current = mapWindow.world ~= nil, run = mapWindow.overview }
    end
    local here = mapWindow.world == nil and regionHere()
    for _, region in ipairs(mapWindow.regions) do
        items[#items + 1] = { label = region.name, current = region.id == here, submenu = function()
            return zoneItems(region)
        end }
    end
    openMenu(anchor, items, true)
end

function mapWindow.zoneMenu(anchor)
    if mapWindow.regions == nil then
        buildRegions()
    end
    local here = regionHere()
    for _, region in ipairs(mapWindow.regions) do
        if region.id == here then
            openMenu(anchor, zoneItems(region), true)
        end
    end
end

function mapWindow.floorMenu(anchor)
    if mapWindow.regions == nil then
        buildRegions()
    end
    local items = {}
    for index, ui in ipairs(mapWindow.zone.floors) do
        items[index] = { label = xiv.DungeonMap.floorName(ui), current = ui == mapWindow.ui, run = function()
            mapWindow.show(ui)
        end }
    end
    for _, region in ipairs(mapWindow.regions) do
        if region.id == xiv.DungeonMap.REGION then
            items[#items + 1] = { label = region.name, submenu = function()
                return zoneItems(region)
            end }
        end
    end
    openMenu(anchor, items, true)
end

local function questMenu()
    if mapWindow.aimed and mapWindow.aimed.entrance then
        openMenu(mapWindow.aimed, xiv.MapMarks.menu(mapWindow.aimed), false)
        return
    end
    local id, anchor = mapWindow.picked, openers[2]
    if mapWindow.aimed and mapWindow.aimed.id then
        id = mapWindow.aimed.id
    end
    for index = 1, mapWindow.pinCount do
        if mapWindow.pins[index].id == id then
            anchor = mapWindow.pins[index]
        end
    end
    local items = id and xiv.DutyList.menuFor({ kind = "quest", id = id }) or {}
    if #items == 0 then
        xiv.Sounds.blocked()
        return
    end
    openMenu(anchor, items, false)
end

local function syncEscape()
    if InCombatLockdown() then
        mapWindow.escapePending = true
        return
    end
    mapWindow.escapePending = false
    ClearOverrideBindings(root)
    if root:IsShown() and not xiv.setting("mapLock") then
        SetOverrideBindingClick(root, true, "ESCAPE", "XIVForeverMapEscape", "LeftButton")
    end
end

function mapWindow.applyTools()
    if not root:IsShown() then
        mapWindow.expect()
        return
    end
    drawTools()
    loadPins()
    placePins()
    loadAreas()
    placeAreas()
    loadLabels()
    placeLabels()
    syncEscape()
end

local function flip(spec)
    local value = xiv.setting(spec.setting)
    if spec.off == nil then
        value = not value
    elseif value == spec.off then
        value = xiv.DEFAULTS[spec.setting]
    else
        value = spec.off
    end
    xiv.store(spec.setting, value)
    if spec.key == "journal" then
        mapWindow.relayout()
    else
        mapWindow.applyTools()
    end
end

function mapWindow.press(index)
    local spec = mapWindow.TOOLS[index]
    if spec.setting then
        xiv.Sounds.accept()
        flip(spec)
    elseif spec.key == "world" then
        mapWindow.overview()
    elseif spec.key == "rise" then
        mapWindow.rise()
    elseif spec.key == "home" then
        mapWindow.home()
    elseif spec.key == "closer" then
        mapWindow.flyTo(mapWindow.cx, mapWindow.cy, mapWindow.zoom * mapWindow.PAD.step)
    elseif atLeast() then
        mapWindow.rise()
    else
        mapWindow.flyTo(mapWindow.cx, mapWindow.cy, mapWindow.zoom / mapWindow.PAD.step)
    end
end

function mapWindow.read(on)
    mapWindow.reading = on
    xiv.QuestPage.focus(on)
    drawHints()
end

local function selectTool(index)
    if mapWindow.reading then
        mapWindow.read(false)
    end
    mapWindow.endStretch()
    mapWindow.tool, mapWindow.hovered = index, nil
    xiv.Sounds.cursor()
    placeToolHand()
    drawHints()
    if index == nil then
        xiv.QuestPage.takePad()
    end
end

local function act()
    local aimed = mapWindow.aimed
    if mapWindow.reading then
        xiv.QuestPage.confirm()
    elseif mapWindow.tool == mapWindow.GRIP_STOP then
        selectTool(nil)
    elseif mapWindow.tool then
        mapWindow.press(mapWindow.tool)
    elseif mapWindow.picked and (mapWindow.listed or (aimed and aimed.id == mapWindow.picked)) then
        if xiv.QuestPage.available() then
            mapWindow.select(mapWindow.picked, true)
        else
            questMenu()
        end
    elseif aimed == nil then
        mapWindow.flyTo(mapWindow.cx, mapWindow.cy, mapWindow.zoom * mapWindow.PAD.step)
    elseif aimed.landmark then
        xiv.MapMarks.act(aimed)
    elseif aimed.id == nil then
        openPlace(aimed)
    else
        mapWindow.select(aimed.id, true)
    end
end

local function questOrder()
    if xiv.setting("mapLog") then
        return xiv.MapLog.quests()
    end
    local ids = {}
    for index = 1, mapWindow.pinCount do
        ids[index] = mapWindow.pins[index].id
    end
    return ids
end

local function stepQuest(delta)
    local ids = questOrder()
    local count = #ids
    if count == 0 then
        return
    end
    local at = 0
    for index, id in ipairs(ids) do
        if id == mapWindow.picked then
            at = index
        end
    end
    if at == 0 then
        at = delta > 0 and 1 or count
    else
        at = (at - 1 + delta) % count + 1
    end
    mapWindow.pick(ids[at])
    mapWindow.listed = true
    mapWindow.redrawHints()
end

local function step(delta)
    if mapWindow.reading then
        xiv.QuestPage.move(0, delta)
        return
    elseif mapWindow.tool then
        selectTool((mapWindow.tool - 1 + delta) % mapWindow.GRIP_STOP + 1)
        return
    end
    stepQuest(delta)
end

local function padButton(name, click)
    local button = CreateFrame("Button", "XIVForeverMap" .. name, UIParent)
    button:RegisterForClicks("AnyDown")
    button:SetScript("OnClick", click)
    return button
end

local function hold()
end

mapWindow.padButtons = {
    PAD1 = padButton("Act", act),
    PAD2 = padButton("Close", function()
        mapWindow.back()
    end),
    PAD3 = padButton("Menu", questMenu),
    PAD4 = padButton("Zones", function()
        if mapWindow.zone.floors then
            mapWindow.floorMenu(openers[3])
        else
            mapWindow.zoneMenu(openers[2])
        end
    end),
    PADLSHOULDER = padButton("Hold", hold),
    PADRSHOULDER = padButton("Link", hold),
    PADLSTICK = padButton("Waypoint", function()
        setFlag(mapWindow.cx, mapWindow.cy)
    end),
    PADRSTICK = padButton("Home", mapWindow.home),
    PADDUP = padButton("Up", function()
        step(-1)
    end),
    PADDDOWN = padButton("Down", function()
        step(1)
    end),
    PADDLEFT = padButton("Tools", function()
        if not mapWindow.reading then
            selectTool(mapWindow.tool or 1)
        elseif not xiv.QuestPage.move(-1, 0) then
            xiv.QuestPage.leave()
            xiv.Sounds.back()
        end
    end),
    PADDRIGHT = padButton("Leave", function()
        if mapWindow.reading then
            xiv.QuestPage.move(1, 0)
        elseif mapWindow.tool then
            selectTool(nil)
        elseif xiv.QuestPage.available() then
            mapWindow.select(mapWindow.picked, true)
        else
            xiv.Sounds.blocked()
        end
    end),
}
padButton("Escape", function()
    root:Hide()
end)

local function claimBack()
    local leave = xiv.Pad.HUD == xiv.Binds.FOCUS_KEY and xiv.Binds.windowsUp() and not xiv.Binds.uiFocused()
    local target = leave and xiv.Binds.GAME or mapWindow.RELEASE
    if xiv.Pad.HUD == "" or target == mapWindow.backTarget then
        return
    end
    mapWindow.backTarget = target
    xiv.Binds.claim(mapWindow.BACK_CLAIM, { [xiv.Pad.HUD] = target }, false, false, false, true)
end

local function claimPad()
    local keys = {}
    for key, button in pairs(mapWindow.padButtons) do
        for _, variant in ipairs(xiv.Pad.allVariants(key)) do
            keys[variant] = button:GetName()
        end
    end
    xiv.Binds.claim(mapWindow.CLAIM, keys, false, false, false, true)
end

local function setActive(on)
    if mapWindow.active == on then
        return
    end
    mapWindow.active = on
    cross:SetShown(on)
    hintBar:SetShown(on)
    for _, stick in pairs(mapWindow.STICKS) do
        stick.x, stick.y = 0, 0
    end
    sticks:SetShown(on)
    xiv.Keybinds.restZoom(on)
    xiv.MapLog.draw()
    if on then
        xiv.DutyNav.leave()
        drawHints()
        claimPad()
        claimBack()
        return
    end
    mapWindow.backTarget = nil
    xiv.Binds.release(mapWindow.BACK_CLAIM)
    xiv.Binds.release(mapWindow.CLAIM)
    aim(nil)
    mapWindow.endStretch()
    mapWindow.tool = nil
    mapWindow.hintsHeld = false
    if mapWindow.reading then
        mapWindow.read(false)
    end
    placeToolHand()
end

function mapWindow.release()
    if xiv.HudMenu.isOpen() then
        xiv.HudMenu.close()
    end
    mapWindow.released = true
    xiv.Sounds.leaveHud()
    setActive(false)
end

function mapWindow.focus()
    xiv.DutyNav.leave()
    mapWindow.released = false
    xiv.Sounds.switch()
end

function mapWindow.holds(region)
    while region and not region:IsForbidden() do
        if region == root then
            return true
        end
        region = region:GetParent()
    end
    return false
end

function mapWindow.clicked(region)
    if not root:IsShown() or not xiv.GameSettings.gamepad() or xiv.Binds.inFight or xiv.HudMenu.isOpen() then
        return
    end
    if mapWindow.holds(region) then
        if mapWindow.released then
            mapWindow.focus()
        end
        return
    end
    if mapWindow.active then
        mapWindow.release()
    end
    mapWindow.released = true
end

function mapWindow.back()
    if mapWindow.tool then
        selectTool(nil)
    elseif mapWindow.reading then
        xiv.QuestPage.leave()
        xiv.Sounds.back()
    elseif xiv.QuestPage.close() then
        xiv.Sounds.back()
    elseif xiv.setting("mapLock") then
        mapWindow.release()
    else
        root:Hide()
    end
end

function mapWindow.waiting()
    return root:IsShown()
end

padButton("Release", mapWindow.release)
padButton("Focus", mapWindow.focus)

function mapWindow.expect()
    local ui = paper.where()
    if ui == nil or root:IsShown() then
        return
    end
    local how, left, zoom = xiv.setting("mapOpen"), mapWindow.left, zoneFit()
    if how == "last" and left and left.here == ui and left.ui == ui then
        zoom = left.zoom
    elseif how ~= "zone" then
        zoom = zoom * mapWindow.OPEN_ZOOM
    end
    xiv.QuestFacts.prepare()
    mapWindow.around = {}
    mapWindow.assignShades(ui)
    xiv.QuestAreas.load(mapWindow.shades, ui, xiv.setting("mapIcons") and xiv.setting("mapAreas") or "off", mapWindow.picked)
    xiv.QuestAreas.place(mapWindow.shades, 0, 0, zoom, mapWindow.WIDTH, mapWindow.HEIGHT)
end

root:SetScript("OnHide", function()
    mapWindow.sliding, mapWindow.drag, mapWindow.wheel = false, nil, 0
    mapWindow.grip, mapWindow.move = nil, nil
    mapWindow.left = { here = mapWindow.here, ui = mapWindow.ui, cx = mapWindow.cx, cy = mapWindow.cy, zoom = mapWindow.zoom }
    setActive(false)
    syncEscape()
    xiv.DutyNav.refresh()
    mapWindow.expect()
end)

local function dress(on)
    if mapWindow.dressed == on then
        return
    end
    mapWindow.dressed = on
    tools:SetShown(on)
    shade:SetShown(on)
    dressCursor()
    for _, line in ipairs(lines) do
        line:SetShown(on)
    end
end

local function watchGame()
    local focused = xiv.Binds.uiFocused()
    if (focused and not mapWindow.gameFocus) or xiv.DutyNav.active() then
        mapWindow.released = true
    end
    mapWindow.gameFocus = focused
end

local function watchPad(moving)
    if moving then
        mapWindow.stillAt = nil
    elseif mapWindow.stillAt == nil then
        mapWindow.stillAt = GetTime()
    end
    local still = mapWindow.stillAt ~= nil and GetTime() - mapWindow.stillAt >= mapWindow.PAD.settle
    if xiv.GameSettings.gamepad() then
        watchGame()
        setActive(still and not mapWindow.released and not xiv.Binds.inFight)
        dress(mapWindow.active)
        if mapWindow.active then
            claimBack()
        end
    else
        setActive(false)
        dress(still or root:IsMouseOver())
    end
end

local function standingOn()
    local instance, x, y = paper.standing()
    if instance == nil then
        return nil
    end
    if mapWindow.world then
        return mapWindow.world.parts[instance], x, y
    end
    if instance ~= mapWindow.zone.map then
        return nil
    end
    return mapWindow.zone, x, y
end

local function placePlayer(ui, zone, x, y)
    local on, sx, sy = standingOn()
    marker:SetShown(on ~= nil)
    cone:SetShown(on ~= nil)
    if on then
        placeMarker(on, sx, sy)
    end
    xiv.MapRoute.trim()

    local coordinates = x ~= nil and ui == mapWindow.ui
    playerText.frame:SetShown(coordinates)
    toolNamed.home.on:SetShown(coordinates and centered(zone, x, y))
    if coordinates then
        paper.showReadout(playerText, paper.coords(zone, x, y))
    end
end

local function easeTo(from, to, elapsed)
    local B = mapWindow.BLEND
    local alpha = from + (to - from) * math.min(1, elapsed * B.rate)
    if math.abs(to - alpha) < B.done then
        return to
    end
    return alpha
end

function mapWindow.cityGoal()
    local C = mapWindow.CITY
    if mapWindow.world or not worldMap.UNDER[mapWindow.ui] then
        return 0
    end
    local t = math.max(0, math.min(1, (mapWindow.zoom / zoneFit() - C.from) / (C.to - C.from)))
    return t * t * (3 - 2 * t)
end

local function blendPages(elapsed)
    local chosen = mapWindow.world == nil and mapWindow.page or nil
    local covering, moved = chosen and chosen.alpha < 1, false
    for _, page in ipairs(mapWindow.pages) do
        local want = page == chosen and 1 or 0
        if page.alpha ~= want and (page == chosen or not covering) then
            page.alpha, moved = easeTo(page.alpha, want, elapsed), true
        end
    end

    local goal = mapWindow.cityGoal()
    if mapWindow.cityAlpha ~= goal then
        if goal > 0 then
            mapWindow.cityUi = mapWindow.ui
        end
        mapWindow.cityAlpha, moved = easeTo(mapWindow.cityAlpha, goal, elapsed), true
    end
    if mapWindow.nameAlpha < 1 then
        mapWindow.nameAlpha = easeTo(mapWindow.nameAlpha, 1, elapsed)
        names:SetAlpha(mapWindow.nameAlpha)
        areaLayer:SetAlpha(mapWindow.nameAlpha)
    end
    if moved or (chosen and xiv.MapFocus.announcing(chosen)) then
        xiv.MapFocus.place(mapWindow.pages, look, zoneFit())
        placeCity()
    end
    xiv.MapGround.fade(mapWindow.ground, elapsed)
    xiv.DungeonMap.fade(mapWindow.dungeonSheet, elapsed)
    if mapWindow.world then
        sizePins()
    end
end

local function update(_, elapsed)
    if mapWindow.flight then
        fly()
    end
    if mapWindow.drag then
        local ox, oy = cursor()
        local drag = mapWindow.drag
        setView(drag.cx - (ox - drag.ox) / mapWindow.zoom, drag.cy - (oy - drag.oy) / mapWindow.zoom, mapWindow.zoom)
    end
    if mapWindow.sliding then
        mapWindow.zoomBy(trackZoom() / mapWindow.zoom, 0, 0)
    end
    if mapWindow.wheel ~= 0 then
        turnWheel(elapsed)
    elseif mapWindow.world == nil and mapWindow.flight == nil and mapWindow.zoom > closestZoom(mapWindow.zone) * 1.001 then
        mapWindow.easeOut(elapsed)
    end
    watchFocus()
    if mapWindow.grip then
        mapWindow.dragGrip()
    elseif mapWindow.move then
        mapWindow.dragMover()
    end

    local ui, zone, x, y = mapWindow.whereabouts()
    if ui ~= mapWindow.here then
        mapWindow.wasHere = mapWindow.here or mapWindow.wasHere
        mapWindow.here = ui
        local followed = mapWindow.ui == mapWindow.wasHere
        if ui ~= nil and followed and xiv.setting("mapOpen") == "zone" then
            mapWindow.show(ui)
        elseif ui ~= nil and followed then
            mapWindow.home()
        end
        header()
    end
    if mapWindow.labelCount > 0 and mapWindow.labels[1].text:GetUnboundedStringWidth() ~= mapWindow.labelWidth then
        for index = 1, mapWindow.labelCount do
            mapWindow.labels[index].wide = 0
        end
        mapWindow.labelZoom = nil
        placeLabels()
    end
    if mapWindow.world then
        watchLand()
    end
    placePlayer(ui, zone, x, y)
    showCursor()

    local moving = IsPlayerMoving()
    watchPad(moving)
    if mapWindow.active and not xiv.HudMenu.isOpen() then
        steer(elapsed)
    elseif not xiv.GameSettings.gamepad() then
        point()
    end
    blendPages(elapsed)
    xiv.MapParty.place()

    local want = 1
    if moving then
        want = 1 - xiv.setting("mapMoveFade") / 100
    end
    local alpha = root:GetAlpha()
    root:SetAlpha(alpha + (want - alpha) * math.min(1, elapsed * mapWindow.FADE_RATE))
end

root:SetScript("OnUpdate", update)

function mapWindow.open()
    local ui, zone = mapWindow.whereabouts()
    mapWindow.here, mapWindow.wasHere = ui, nil
    if ui == nil then
        ui, zone = worldMap.UI, worldMap.sheet()
    end
    if zone == nil then
        xiv.say(tr("There's no map for this place."))
        return
    end
    mapWindow.returning, mapWindow.listed = false, false
    xiv.QuestFacts.prepare()
    mapWindow.keepPick()
    mapWindow.layout()
    draw(ui, zone)
    openView(mapWindow.here)
    root:SetAlpha(1)
    mapWindow.stillAt = GetTime() - mapWindow.PAD.settle
    mapWindow.released = false
    mapWindow.gameFocus = xiv.Binds.uiFocused()
    root:Show()
    syncEscape()
    xiv.DutyNav.refresh()
    xiv.MapLog.draw()
end

function mapWindow.retitle()
    if root:IsShown() then
        header()
    end
end

function mapWindow.relayout()
    if root:IsShown() then
        mapWindow.layout()
        xiv.MapLog.draw()
    end
end

function mapWindow.refreshPins()
    if root:IsShown() then
        mapWindow.keepPick()
        loadPins()
        placePins()
        loadAreas()
        placeAreas()
        drawBand()
    else
        mapWindow.expect()
    end
end

function mapWindow.reframe()
    if root:IsShown() then
        mapWindow.lookAround()
        loadLabels()
        loadPins()
        loadAreas()
        placeCanvas()
    end
end

function mapWindow.redrawHints()
    if mapWindow.active then
        drawHints()
    end
end

function mapWindow.restyle()
    for _, set in pairs(mapWindow.labelSets) do
        for _, label in ipairs(set) do
            fontLabel(label)
        end
    end
    mapWindow.labelZoom = nil
    if root:IsShown() then
        placeLabels()
    end
end

function mapWindow.letGo()
    return mapWindow.released and xiv.GameSettings.gamepad() and not xiv.Binds.inFight
end

function mapWindow.toggle()
    if not root:IsShown() then
        mapWindow.open()
    elseif mapWindow.letGo() then
        mapWindow.focus()
    else
        root:Hide()
    end
end

function mapWindow.openLog(id)
    if not xiv.setting("mapLog") then
        xiv.store("mapLog", true)
        mapWindow.relayout()
    end
    if not root:IsShown() then
        mapWindow.open()
    elseif mapWindow.letGo() then
        mapWindow.focus()
    end
    if not root:IsShown() then
        return
    end

    if mapWindow.tool then
        selectTool(nil)
    end
    local quest = id
    if quest == nil and mapWindow.picked == nil then
        quest = xiv.MapLog.quests()[1]
    end
    if quest then
        mapWindow.pick(quest)
    end
    mapWindow.listed = mapWindow.picked ~= nil
    if id then
        mapWindow.select(id, xiv.GameSettings.gamepad() and not xiv.Binds.inFight)
    end
    mapWindow.redrawHints()
end

function mapWindow.toggleLog()
    if root:IsShown() and mapWindow.listed and not mapWindow.letGo() then
        root:Hide()
        return
    end
    mapWindow.openLog()
end

xiv.watchFonts(function(path)
    local titled = path == mapWindow.TITLES.eorzean.font or path == mapWindow.TITLES.plain.font
    if (path == paper.FONT or path == paper.FONT_BOLD or titled or path == mapWindow.PLACE_FONT) and root:IsShown() then
        mapWindow.layout()
        header()
        if worldPage.zone then
            fitTitle(worldPage)
        end
        mapWindow.restyle()
    end
end)

local function areaChanged()
    if root:IsShown() then
        header()
    else
        mapWindow.expect()
    end
end

xiv.on("PLAYER_ENTERING_WORLD", mapWindow.expect)
xiv.on("ZONE_CHANGED", areaChanged)
xiv.on("ZONE_CHANGED_INDOORS", areaChanged)
xiv.on("ZONE_CHANGED_NEW_AREA", areaChanged)
xiv.on("QUEST_LOG_UPDATE", mapWindow.refreshPins)
xiv.on("QUEST_POI_UPDATE", mapWindow.refreshPins)
xiv.on("UI_SCALE_CHANGED", mapWindow.relayout)
xiv.on("DISPLAY_SIZE_CHANGED", mapWindow.relayout)

xiv.on("USER_WAYPOINT_UPDATED", function()
    if root:IsShown() then
        placeFlag()
    end
end)

xiv.on("GLOBAL_REGION_MOUSE_DOWN", function(_, region)
    mapWindow.clicked(region)
end)

xiv.on("PLAYER_REGEN_DISABLED", function()
    mapWindow.released = true
    setActive(false)
    if root:IsShown() and xiv.setting("mapFightHide") then
        root:Hide()
        mapWindow.returning = true
    end
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if mapWindow.returning then
        mapWindow.returning = false
        root:Show()
        mapWindow.relayout()
        mapWindow.refreshPins()
        xiv.DutyNav.refresh()
    end
    if mapWindow.escapePending then
        syncEscape()
    end
end)
