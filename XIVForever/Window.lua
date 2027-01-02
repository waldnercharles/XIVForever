local _, xiv = ...

local window = {}
xiv.Window = window

window.TEXTURES = xiv.MEDIA .. "Textures\\Window\\"
window.ATLAS_W = 512
window.ATLAS_H = 256
window.PARTS = {
    topLeft = { 0, 32, 0, 128 },
    topRight = { 32, 64, 0, 128 },
    bottomLeft = { 64, 96, 0, 64 },
    bottomRight = { 96, 128, 0, 64 },
    close = { 64, 120, 64, 120 },
    tile = { 128, 224, 0, 96 },
    glow = { 224, 368, 0, 144 },
    inset = { 368, 420, 0, 48 },
    line = { 368, 432, 48, 56 },
    button = { 0, 200, 144, 200 },
    backdrop = { 208, 336, 144, 192 },
    pouch = { 440, 484, 52, 96 },
    crystal = { 440, 484, 98, 142 },
    minus = { 0, 56, 200, 256 },
    plus = { 60, 116, 200, 256 },
    number = { 120, 168, 200, 248 },
}
window.SYMBOL = { x = 344, y = 144, size = 32, columns = 5 }
window.SYMBOLS = { arrows = 0, bullets = 1, shard = 2, leather = 3, ink = 4, herbs = 5, gem = 6, gears = 7, ore = 8, mining = 9,
    fish = 10, food = 11 }
window.ITEMS_SIZE = 256
window.ITEMS = {
    empty = { 0, 88, 0, 88 },
    ring = { 92, 188, 0, 96 },
    sort = { 192, 248, 0, 56 },
    gear = { 124, 180, 112, 168 },
    name = { 184, 248, 112, 160 },
    lens = { 192, 224, 60, 92 },
    gil = { 228, 250, 60, 108 },
    field = { 0, 48, 92, 140 },
    fieldFocus = { 52, 100, 92, 140 },
    keys = { 0, 102, 142, 194 },
    hints = { 0, 120, 198, 254 },
    next = { 124, 180, 172, 228 },
    prev = { 180, 124, 172, 228 },
    point = { 184, 208, 164, 188 },
    list = { 188, 252, 190, 254 },
}
window.DEALS_W = 512
window.DEALS_H = 256
window.DEALS = {
    chosen = { 0, 128, 0, 128 },
    rolled = { 128, 256, 0, 128 },
    panel = { 256, 336, 0, 80 },
    band = { 336, 464, 0, 64 },
    bar = { 336, 464, 64, 96 },
    track = { 336, 464, 96, 128 },
    tick = { 256, 300, 82, 118 },
    check = { 0, 72, 128, 192 },
    never = { 80, 136, 128, 176 },
    cross = { 144, 188, 128, 172 },
}
window.FIGURES_SIZE = 512
window.FIGURES = {
    person = { 0, 48, 0, 48 },
    dots = { 48, 96, 0, 48 },
    sword = { 96, 144, 0, 48 },
    shield = { 144, 192, 0, 48 },
    spark = { 192, 240, 0, 48 },
    bag = { 240, 288, 0, 48 },
    star = { 288, 336, 0, 48 },
    reset = { 336, 384, 0, 48 },
    mainHand = { 0, 64, 48, 112 },
    offHand = { 64, 128, 48, 112 },
    head = { 128, 192, 48, 112 },
    chest = { 192, 256, 48, 112 },
    hands = { 256, 320, 48, 112 },
    waist = { 320, 384, 48, 112 },
    legs = { 384, 448, 48, 112 },
    feet = { 0, 64, 112, 176 },
    ears = { 64, 128, 112, 176 },
    neck = { 128, 192, 112, 176 },
    wrist = { 192, 256, 112, 176 },
    ring = { 256, 320, 112, 176 },
    crystal = { 320, 384, 112, 176 },
    gauge = { 0, 192, 176, 200 },
    hp = { 0, 176, 204, 220 },
    mp = { 0, 176, 220, 236 },
    tp = { 0, 176, 236, 252 },
    blue = { 0, 176, 252, 268 },
    purple = { 0, 176, 268, 284 },
    whole = { 448, 464, 56, 136 },
    worn = { 464, 480, 56, 136 },
    back = { 448, 464, 144, 240 },
    trough = { 464, 480, 144, 240 },
    panel = { 192, 224, 176, 208 },
    badge = { 228, 292, 176, 240 },
    chosen = { 296, 360, 176, 240 },
    picture = { 364, 436, 176, 248 },
    sets = { 0, 64, 288, 352 },
    update = { 64, 128, 288, 352 },
    titles = { 128, 192, 288, 352 },
    stats = { 192, 256, 288, 352 },
    pets = { 256, 320, 288, 352 },
    equipped = { 320, 370, 288, 344 },
    missing = { 376, 432, 288, 344 },
    edit = { 432, 480, 288, 336 },
    cross = { 0, 48, 352, 400 },
    check = { 48, 88, 352, 384 },
    pill = { 96, 128, 352, 368 },
    pale = { 96, 128, 372, 388 },
    groove = { 132, 156, 352, 376 },
    slot = { 160, 328, 352, 368 },
    level = { 160, 328, 368, 384 },
    fold = { 0, 96, 400, 456 },
    closed = { 96, 144, 400, 448 },
    open = { 144, 192, 400, 448 },
    best = { 192, 256, 400, 464 },
    arrow = { 260, 332, 400, 448 },
    mainKind = { 0, 40, 466, 506 },
    offKind = { 42, 82, 466, 506 },
    rangedKind = { 84, 124, 466, 506 },
    headKind = { 126, 166, 466, 506 },
    neckKind = { 168, 208, 466, 506 },
    shoulderKind = { 210, 250, 466, 506 },
    backKind = { 252, 292, 466, 506 },
    chestKind = { 294, 334, 466, 506 },
    wristKind = { 336, 376, 466, 506 },
    handsKind = { 378, 418, 466, 506 },
    waistKind = { 420, 460, 466, 506 },
    legsKind = { 462, 502, 466, 506 },
    feetKind = { 336, 376, 400, 440 },
    ringKind = { 378, 418, 400, 440 },
    trinketKind = { 420, 460, 400, 440 },
    tankRole = { 332, 372, 355, 395 },
    healerRole = { 374, 414, 355, 395 },
    meleeRole = { 416, 456, 355, 395 },
    rangedRole = { 458, 498, 355, 395 },
    magicRole = { 462, 502, 400, 440 },
}
window.PIECES_W = 256
window.PIECES_H = 128
window.PIECES = {
    shoulders = { 0, 64, 0, 64 },
    cloak = { 64, 128, 0, 64 },
    shirt = { 128, 192, 0, 64 },
    tabard = { 192, 256, 0, 64 },
    ranged = { 0, 64, 64, 128 },
    ammo = { 64, 128, 64, 128 },
}
window.SPELLS_SIZE = 128
window.SPELLS = {
    tile = { 0, 56, 0, 56 },
    arrow = { 12, 38, 60, 108 },
    wall = { 0, 8, 60, 124 },
    bar = { 60, 124, 0, 100 },
}
window.TALENTS_W = 128
window.TALENTS_H = 64
window.TALENTS = {
    spark = { 8, 56, 8, 56 },
    down = { head = { 60, 88, 2, 26 }, shaft = { 60, 88, 38, 46 } },
    across = { head = { 96, 120, 2, 30 }, shaft = { 104, 112, 34, 62 } },
}
window.CRAFT_W = 512
window.CRAFT_H = 512
window.CRAFT = {
    pillLeft = { 0, 50, 0, 64 },
    pillRight = { 52, 102, 0, 64 },
    pillLeftOn = { 104, 154, 0, 64 },
    pillRightOn = { 156, 206, 0, 64 },
    pillMiddle = { 208, 228, 0, 64 },
    pillMiddleOn = { 230, 250, 0, 64 },
    ring = { 252, 300, 0, 52 },
    gold = { 304, 464, 0, 72 },
    divider = { 466, 482, 0, 72 },
    chevron = { 486, 504, 0, 28 },
    stairs = { 0, 40, 74, 114 },
    stairsOn = { 42, 82, 74, 114 },
    cart = { 84, 124, 74, 114 },
    cartOn = { 126, 166, 74, 114 },
    list = { 168, 208, 74, 114 },
    listOn = { 210, 250, 74, 114 },
    check = { 252, 288, 74, 110 },
    never = { 290, 326, 74, 110 },
    row = { 328, 456, 74, 118 },
    cog = { 0, 56, 120, 176 },
    rune = { 58, 114, 120, 176 },
    seal = { 116, 172, 120, 176 },
    pelt = { 174, 230, 120, 176 },
    gauge = { 232, 360, 120, 152 },
    quality = { 232, 360, 154, 178 },
    progress = { 232, 360, 180, 204 },
    amount = { 362, 490, 120, 144 },
    block = { 362, 382, 148, 172 },
    blockOff = { 384, 404, 148, 172 },
    dot = { 406, 446, 148, 188 },
    synthesis = { 0, 80, 208, 288 },
    touch = { 82, 162, 208, 288 },
    mend = { 164, 244, 208, 288 },
    observe = { 246, 326, 208, 288 },
}
window.STABLE_W = 512
window.STABLE_H = 128
window.STABLE = {
    back = { 0, 232, 0, 24 },
    loyalty = { 0, 232, 26, 42 },
    mood = { 0, 232, 44, 60 },
    exp = { 0, 64, 64, 84 },
    trough = { 68, 132, 64, 84 },
    horn = { 256, 312, 0, 56 },
    house = { 314, 370, 0, 56 },
    well = { 372, 428, 0, 56 },
    spark = { 430, 478, 0, 48 },
}
window.SOCIAL_W = 256
window.SOCIAL_H = 128
window.SOCIAL = {
    online = { 0, 40, 0, 40 },
    offline = { 42, 82, 0, 40 },
    busy = { 84, 124, 0, 40 },
    away = { 126, 166, 0, 40 },
    leader = { 168, 208, 0, 40 },
    member = { 210, 250, 0, 40 },
    fold = { 0, 32, 42, 74 },
    filter = { 34, 90, 42, 98 },
    seat = { 92, 124, 42, 74 },
}
window.FINDER_W = 512
window.FINDER_H = 256
window.FINDER = {
    dungeon = { 0, 64, 0, 64 },
    raid = { 66, 130, 0, 64 },
    quest = { 132, 196, 0, 64 },
    battle = { 198, 262, 0, 64 },
    custom = { 264, 328, 0, 64 },
    tank = { 330, 394, 0, 64 },
    healer = { 396, 460, 0, 64 },
    damage = { 0, 64, 66, 130 },
    sprout = { 66, 130, 66, 130 },
    T = { 132, 164, 66, 106 },
    D = { 164, 196, 66, 106 },
    TD = { 196, 228, 66, 106 },
    HD = { 228, 260, 66, 106 },
    H = { 132, 164, 106, 146 },
    none = { 164, 196, 106, 146 },
    TH = { 196, 228, 106, 146 },
    THD = { 228, 260, 106, 146 },
    picked = { 264, 336, 66, 138 },
    check = { 338, 370, 66, 98 },
    refresh = { 0, 56, 190, 246 },
    plus = { 58, 114, 190, 246 },
    pencil = { 116, 172, 190, 246 },
    note = { 174, 230, 190, 246 },
}
window.PANEL_CAP = 15
window.BAND_CAP = 24
window.TOOLS = { all = 0, one = 1, guild = 2, junk = 3 }
window.TOOL = { size = 64, width = 256 }
window.TEXELS = 2
window.CORNER = 16
window.TOP = 64
window.BOTTOM = 32
window.REPEAT = 32
window.LINE_H = 4
window.LINE_CAP = 12
window.INSET_CAP = 6
window.FIELD_CAP = 10
window.FIELD_PAD = 4
window.HINTS_CAP = 20
window.NAME_CAP = 11
window.BUTTON_CAP = 16
window.BACKDROP_CAP = 16
window.CLOSE = 28
window.TILE = 48
window.ICON = 40
window.ICON_X = 4
window.ICON_Y = 3
window.FLASH_Y = 4
window.GLOW = 72
window.GLOW_OUT = 12
window.SECTION = 80
window.SECTION_COLUMNS = 3
window.SECTIONS_W = 256
window.INNER = 8
window.FONT = xiv.wordFont("AxisRegular.ttf")
window.FONT_TITLE = xiv.wordFont("TrumpGothicMedium.ttf")
window.DESCENT = { body = 0.08, title = 0.17, digits = 0.26 }
window.TAG = { size = 14, height = 24, pad = 8, over = 4, color = { 1, 1, 1 } }
window.TITLE = { size = 23, x = 6.5, base = 24.6, face = "title", color = { 0.8, 0.8, 0.8 } }
window.HEAD = {
    cap = 10, height = 28, disc = { x = 12.3, y = 13.8 },
    title = { size = 14, x = 23.2, base = 18.5, color = { 216 / 255, 216 / 255, 216 / 255 } },
    count = { size = 23, x = -13.7, base = 21, point = "BOTTOMRIGHT", face = "title", color = { 168 / 255, 151 / 255, 126 / 255 } },
}
window.BAND = { left = { 0.5, 32, 44.5, 87.5 }, rest = { 32, 127.5, 44.5, 87.5 }, cap = 16 }
window.GOLD_BAND = { left = { 0.5, 32, 0.5, 43.5 }, rest = { 32, 127.5, 0.5, 43.5 } }
window.THUMB = 40
window.MENU_ROWS = 7

local P, I = window.PARTS, window.ITEMS
local snap = xiv.Layout.snap

local function crisp(texture)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
end

local function place(region, parent, x, y)
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
end

function window.cut(parent, layer, name, w, h, rect, sublevel)
    local texture = parent:CreateTexture(nil, layer, nil, sublevel or 0)
    texture:SetTexture(window.TEXTURES .. name)
    texture:SetTexCoord(rect[1] / w, rect[2] / w, rect[3] / h, rect[4] / h)
    crisp(texture)
    return texture
end

local function atlas(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Parts", window.ATLAS_W, window.ATLAS_H, rect, sublevel)
end

local function items(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Items", window.ITEMS_SIZE, window.ITEMS_SIZE, rect, sublevel)
end

local function deals(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Deals", window.DEALS_W, window.DEALS_H, rect, sublevel)
end

local function figures(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Character", window.FIGURES_SIZE, window.FIGURES_SIZE, rect, sublevel)
end

local function pieces(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Slots", window.PIECES_W, window.PIECES_H, rect, sublevel)
end

local function spells(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Spells", window.SPELLS_SIZE, window.SPELLS_SIZE, rect, sublevel)
end

local function talents(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Talents", window.TALENTS_W, window.TALENTS_H, rect, sublevel)
end

local function craft(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Craft", window.CRAFT_W, window.CRAFT_H, rect, sublevel)
end

local function stable(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Stable", window.STABLE_W, window.STABLE_H, rect, sublevel)
end

local function social(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Social", window.SOCIAL_W, window.SOCIAL_H, rect, sublevel)
end

local function finder(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Finder", window.FINDER_W, window.FINDER_H, rect, sublevel)
end

local function tiled(parent, layer, name, across, down, sublevel)
    local texture = parent:CreateTexture(nil, layer, nil, sublevel or 0)
    texture:SetTexture(window.TEXTURES .. name, across, down)
    crisp(texture)
    return texture
end

local function sized(region, parent, x, y, width, height)
    place(region, parent, x, y)
    region:SetSize(math.max(0.01, width), math.max(0.01, height))
end
window.put = sized
window.tiled = tiled

function window.frame(parent, layer, sublevel)
    return {
        topLeft = atlas(parent, layer, P.topLeft, sublevel),
        top = tiled(parent, layer, "WindowTop", "REPEAT", "CLAMP", sublevel),
        topRight = atlas(parent, layer, P.topRight, sublevel),
        left = tiled(parent, layer, "WindowLeft", "CLAMP", "REPEAT", sublevel),
        fill = tiled(parent, layer, "WindowFill", "REPEAT", "REPEAT", sublevel),
        right = tiled(parent, layer, "WindowRight", "CLAMP", "REPEAT", sublevel),
        bottomLeft = atlas(parent, layer, P.bottomLeft, sublevel),
        bottom = tiled(parent, layer, "WindowBottom", "REPEAT", "CLAMP", sublevel),
        bottomRight = atlas(parent, layer, P.bottomRight, sublevel),
    }
end

function window.layoutFrame(frame, parent, x, y, width, height, unit, pixels)
    local corner = window.CORNER * unit
    local top = window.TOP * unit
    local bottom = window.BOTTOM * unit
    local x2, x3, x4 = x + corner, x + width - corner, x + width
    local y2, y3, y4 = y + top, y + height - bottom, y + height
    if pixels then
        x, x2, x3, x4 = snap(x, pixels), snap(x2, pixels), snap(x3, pixels), snap(x4, pixels)
        y, y2, y3, y4 = snap(y, pixels), snap(y2, pixels), snap(y3, pixels), snap(y4, pixels)
    end
    local across = (x3 - x2) / (window.REPEAT * unit)
    local down = (y3 - y2) / (window.REPEAT * unit)

    sized(frame.topLeft, parent, x, y, x2 - x, y2 - y)
    sized(frame.top, parent, x2, y, x3 - x2, y2 - y)
    sized(frame.topRight, parent, x3, y, x4 - x3, y2 - y)
    sized(frame.left, parent, x, y2, x2 - x, y3 - y2)
    sized(frame.fill, parent, x2, y2, x3 - x2, y3 - y2)
    sized(frame.right, parent, x3, y2, x4 - x3, y3 - y2)
    sized(frame.bottomLeft, parent, x, y3, x2 - x, y4 - y3)
    sized(frame.bottom, parent, x2, y3, x3 - x2, y4 - y3)
    sized(frame.bottomRight, parent, x3, y3, x4 - x3, y4 - y3)

    frame.top:SetTexCoord(0, across, 0, 1)
    frame.bottom:SetTexCoord(0, across, 0, 1)
    frame.left:SetTexCoord(0, 1, 0, down)
    frame.right:SetTexCoord(0, 1, 0, down)
    frame.fill:SetTexCoord(0, across, 0, down)
end

function window.panel(parent, layer, sublevel)
    return {
        top = tiled(parent, layer, "WindowTop", "REPEAT", "CLAMP", sublevel),
        fill = tiled(parent, layer, "WindowFill", "REPEAT", "REPEAT", sublevel),
    }
end

function window.layoutPanel(panel, parent, x, y, width, height, unit)
    local step = window.REPEAT * unit
    local top = (window.TOP - window.INNER) * unit
    sized(panel.top, parent, x, y, width, top)
    sized(panel.fill, parent, x, y + top, width, height - top)
    panel.top:SetTexCoord(0, width / step, window.INNER / window.TOP, 1)
    panel.fill:SetTexCoord(0, width / step, 0, (height - top) / step)
end

function window.showFrame(frame, shown)
    for _, texture in pairs(frame) do
        texture:SetShown(shown)
    end
end

local function slices(cut, parent, layer, rect, cap, sublevel)
    local left, right, top, bottom = rect[1], rect[2], rect[3], rect[4]
    local texels = cap * window.TEXELS
    return {
        left = cut(parent, layer, { left, left + texels, top, bottom }, sublevel),
        middle = cut(parent, layer, { left + texels, right - texels, top, bottom }, sublevel),
        right = cut(parent, layer, { right - texels, right, top, bottom }, sublevel),
        cap = cap,
    }
end

function window.layoutSlices(slice, parent, x, y, width, height, unit)
    local cap = math.min(width / 2, slice.cap * unit)
    sized(slice.left, parent, x, y, cap, height)
    sized(slice.middle, parent, x + cap, y, width - 2 * cap, height)
    sized(slice.right, parent, x + width - cap, y, cap, height)
end

function window.showSlices(slice, shown)
    slice.left:SetShown(shown)
    slice.middle:SetShown(shown)
    slice.right:SetShown(shown)
end

function window.tintSlices(slice, r, g, b, a)
    slice.left:SetVertexColor(r, g, b, a)
    slice.middle:SetVertexColor(r, g, b, a)
    slice.right:SetVertexColor(r, g, b, a)
end

function window.blendSlices(slice, mode)
    slice.left:SetBlendMode(mode)
    slice.middle:SetBlendMode(mode)
    slice.right:SetBlendMode(mode)
end

function window.line(parent, layer, sublevel)
    return slices(atlas, parent, layer, P.line, window.LINE_CAP, sublevel)
end

function window.layoutLine(line, parent, x, y, width, unit)
    window.layoutSlices(line, parent, x, y, width, window.LINE_H * unit, unit)
end

function window.button(parent, layer, sublevel)
    return slices(atlas, parent, layer, P.button, window.BUTTON_CAP, sublevel)
end

function window.backdrop(parent, layer, sublevel)
    return slices(atlas, parent, layer, P.backdrop, window.BACKDROP_CAP, sublevel)
end

function window.hints(parent, layer, sublevel)
    return slices(items, parent, layer, I.hints, window.HINTS_CAP, sublevel)
end

function window.close(parent, layer, sublevel)
    return atlas(parent, layer, P.close, sublevel)
end

function window.icon(parent, layer, name, sublevel)
    return atlas(parent, layer, P[name], sublevel)
end

function window.item(parent, layer, name, sublevel)
    return items(parent, layer, I[name], sublevel)
end

function window.child(kind, parent)
    local frame = CreateFrame(kind)
    frame:SetParent(parent)
    return frame
end

function window.deal(parent, layer, name, sublevel)
    return deals(parent, layer, window.DEALS[name], sublevel)
end

function window.dealBand(parent, layer, sublevel)
    return slices(deals, parent, layer, window.DEALS.band, window.BAND_CAP, sublevel)
end

function window.figure(parent, layer, name, sublevel)
    return figures(parent, layer, window.FIGURES[name], sublevel)
end

function window.setFigure(texture, name)
    local rect, size = window.FIGURES[name], window.FIGURES_SIZE
    texture:SetTexCoord(rect[1] / size, rect[2] / size, rect[3] / size, rect[4] / size)
end

function window.figureSlices(parent, layer, name, cap, sublevel)
    return slices(figures, parent, layer, window.FIGURES[name], cap, sublevel)
end

function window.piece(parent, layer, name, sublevel)
    return pieces(parent, layer, window.PIECES[name], sublevel)
end

function window.spellArt(parent, layer, name, sublevel)
    return spells(parent, layer, window.SPELLS[name], sublevel)
end

function window.spellSlices(parent, layer, name, cap, sublevel)
    return slices(spells, parent, layer, window.SPELLS[name], cap, sublevel)
end

function window.craft(parent, layer, name, sublevel)
    return craft(parent, layer, window.CRAFT[name], sublevel)
end

function window.craftCoords(name)
    local rect = window.CRAFT[name]
    return { rect[1] / window.CRAFT_W, rect[2] / window.CRAFT_W, rect[3] / window.CRAFT_H, rect[4] / window.CRAFT_H }
end

function window.setCraft(texture, name)
    texture:SetTexCoord(unpack(window.craftCoords(name)))
end

function window.craftSlices(parent, layer, name, cap, sublevel)
    return slices(craft, parent, layer, window.CRAFT[name], cap, sublevel)
end

function window.stable(parent, layer, name, sublevel)
    return stable(parent, layer, window.STABLE[name], sublevel)
end

function window.cropStable(texture, name, share)
    local rect = window.STABLE[name]
    texture:SetTexCoord(rect[1] / window.STABLE_W, (rect[1] + (rect[2] - rect[1]) * share) / window.STABLE_W,
        rect[3] / window.STABLE_H, rect[4] / window.STABLE_H)
end

function window.stableSlices(parent, layer, name, cap, sublevel)
    return slices(stable, parent, layer, window.STABLE[name], cap, sublevel)
end

function window.social(parent, layer, name, sublevel)
    return social(parent, layer, window.SOCIAL[name], sublevel)
end

function window.setSocial(texture, name)
    local rect = window.SOCIAL[name]
    texture:SetTexCoord(rect[1] / window.SOCIAL_W, rect[2] / window.SOCIAL_W, rect[3] / window.SOCIAL_H, rect[4] / window.SOCIAL_H)
end

function window.finder(parent, layer, name, sublevel)
    return finder(parent, layer, window.FINDER[name], sublevel)
end

function window.setFinder(texture, name)
    local rect = window.FINDER[name]
    texture:SetTexCoord(rect[1] / window.FINDER_W, rect[2] / window.FINDER_W, rect[3] / window.FINDER_H, rect[4] / window.FINDER_H)
end

function window.wall(parent, layer, x, y, height)
    local rect, cap = window.SPELLS.wall, window.LINE_CAP
    local texels, width = cap * window.TEXELS, window.LINE_H
    local top, bottom = rect[3] + texels, rect[4] - texels
    local first = spells(parent, layer, { rect[1], rect[2], rect[3], top })
    local middle = spells(parent, layer, { rect[1], rect[2], top, bottom })
    local last = spells(parent, layer, { rect[1], rect[2], bottom, rect[4] })
    sized(first, parent, x, y, width, cap)
    sized(middle, parent, x, y + cap, width, height - 2 * cap)
    sized(last, parent, x, y + height - cap, width, cap)
    return { first, middle, last }
end

function window.talentArt(parent, layer, name, sublevel)
    return talents(parent, layer, window.TALENTS[name], sublevel)
end

function window.link(parent, layer, name)
    local rects = window.TALENTS[name]
    return { head = talents(parent, layer, rects.head), shaft = talents(parent, layer, rects.shaft) }
end

function window.turnLink(link, name, turned)
    local rect = window.TALENTS[name].head
    local left, right, top, bottom = rect[1], rect[2], rect[3], rect[4]
    if turned and name == "down" then
        top, bottom = bottom, top
    elseif turned then
        left, right = right, left
    end
    link.head:SetTexCoord(left / window.TALENTS_W, right / window.TALENTS_W, top / window.TALENTS_H, bottom / window.TALENTS_H)
end

function window.setTool(texture, name)
    local T = window.TOOL
    local x = window.TOOLS[name] * T.size
    texture:SetTexture(window.TEXTURES .. "Tools", nil, nil, "TRILINEAR")
    texture:SetTexCoord(x / T.width, (x + T.size) / T.width, 0, 1)
    crisp(texture)
end

function window.symbol(parent, layer, sublevel)
    return atlas(parent, layer, P.pouch, sublevel)
end

function window.setSymbol(texture, name)
    local M, index = window.SYMBOL, window.SYMBOLS[name]
    local x, y = M.x + index % M.columns * M.size, M.y + math.floor(index / M.columns) * M.size
    texture:SetTexCoord(x / window.ATLAS_W, (x + M.size) / window.ATLAS_W, y / window.ATLAS_H, (y + M.size) / window.ATLAS_H)
end

local function nine(cut, parent, layer, rect, cap, sublevel)
    local texels = cap * window.TEXELS
    local xs = { rect[1], rect[1] + texels, rect[2] - texels, rect[2] }
    local ys = { rect[3], rect[3] + texels, rect[4] - texels, rect[4] }
    local pieces = { cap = cap }
    for row = 1, 3 do
        for col = 1, 3 do
            pieces[#pieces + 1] = cut(parent, layer, { xs[col], xs[col + 1], ys[row], ys[row + 1] }, sublevel)
        end
    end
    return pieces
end

function window.inset(parent, layer, sublevel)
    return nine(atlas, parent, layer, P.inset, window.INSET_CAP, sublevel)
end

function window.field(parent, layer, name, sublevel)
    return nine(items, parent, layer, I[name], window.FIELD_CAP, sublevel)
end

function window.dealPanel(parent, layer, sublevel)
    return nine(deals, parent, layer, window.DEALS.panel, window.PANEL_CAP, sublevel)
end

function window.figureNine(parent, layer, name, cap, sublevel)
    return nine(figures, parent, layer, window.FIGURES[name], cap, sublevel)
end

function window.spellNine(parent, layer, name, cap, sublevel)
    return nine(spells, parent, layer, window.SPELLS[name], cap, sublevel)
end

function window.craftNine(parent, layer, name, cap, sublevel)
    return nine(craft, parent, layer, window.CRAFT[name], cap, sublevel)
end

function window.socialNine(parent, layer, name, cap, sublevel)
    return nine(social, parent, layer, window.SOCIAL[name], cap, sublevel)
end

function window.number(parent, layer, sublevel)
    return nine(atlas, parent, layer, P.number, window.FIELD_CAP, sublevel)
end

function window.name(parent, layer, sublevel)
    return nine(items, parent, layer, I.name, window.NAME_CAP, sublevel)
end

function window.layoutInset(pieces, parent, x, y, width, height, unit)
    local cap = pieces.cap * unit
    local xs = { x, x + cap, x + width - cap }
    local ws = { cap, width - 2 * cap, cap }
    local ys = { y, y + cap, y + height - cap }
    local hs = { cap, height - 2 * cap, cap }
    local index = 0
    for row = 1, 3 do
        for col = 1, 3 do
            index = index + 1
            sized(pieces[index], parent, xs[col], ys[row], ws[col], hs[row])
        end
    end
end

local function section(parent, layer, index, sublevel)
    local texture = parent:CreateTexture(nil, layer, nil, sublevel or 0)
    texture:SetTexture(window.TEXTURES .. "Sections")
    local size = window.SECTION / window.SECTIONS_W
    local col = (index - 1) % window.SECTION_COLUMNS
    local row = math.floor((index - 1) / window.SECTION_COLUMNS)
    texture:SetTexCoord(col * size, (col + 1) * size, row * size, (row + 1) * size)
    crisp(texture)
    return texture
end

function window.tile(parent, icon)
    local tile = {}
    tile.icon = section(parent, "ARTWORK", icon, 0)
    tile.flash = section(parent, "ARTWORK", icon, 1)
    tile.flash:SetBlendMode("ADD")
    tile.frame = atlas(parent, "ARTWORK", P.tile, 2)
    tile.glow = atlas(parent, "ARTWORK", P.glow, 3)
    return tile
end

function window.layoutTile(tile, parent, x, y, unit)
    local icon = window.ICON * unit
    sized(tile.icon, parent, x + window.ICON_X * unit, y + window.ICON_Y * unit, icon, icon)
    sized(tile.flash, parent, x + window.ICON_X * unit, y + window.FLASH_Y * unit, icon, icon)
    sized(tile.frame, parent, x, y, window.TILE * unit, window.TILE * unit)
    local out = window.GLOW_OUT * unit
    sized(tile.glow, parent, x - out, y - out, window.GLOW * unit, window.GLOW * unit)
end

function window.font(text, size, path)
    path = path or window.FONT
    if not xiv.loadFont(path) then
        path = STANDARD_TEXT_FONT
    end
    text:SetFont(path, size, "")
end

function window.base(text, parent, x, base, size, point, face)
    text:ClearAllPoints()
    text:SetPoint(point or "BOTTOMLEFT", parent, "TOPLEFT", x, -(base + window.DESCENT[face or "body"] * size))
end

function window.label(parent, justify)
    local label = parent:CreateFontString(nil, "OVERLAY")
    label:SetJustifyH(justify or "LEFT")
    label:SetWordWrap(false)
    label:SetShadowColor(0, 0, 0, 0.85)
    label:SetShadowOffset(1, -1)
    return label
end

function window.ink(label, color, alpha)
    label:SetTextColor(color[1], color[2], color[3], alpha or 1)
end

function window.text(parent, justify, size, color, path)
    local label = window.label(parent, justify)
    window.font(label, size, path)
    window.ink(label, color)
    return label
end

function window.newTag(parent, level)
    local T, tag = window.TAG, { frame = window.child("Frame", parent) }
    tag.frame:SetFrameLevel(parent:GetFrameLevel() + level)
    tag.frame:SetClampedToScreen(true)
    tag.frame:SetClampRectInsets(-T.over, T.over, 0, 0)
    tag.back = window.name(tag.frame, "BACKGROUND")
    tag.label = window.text(tag.frame, "CENTER", T.size, T.color)
    tag.label:SetPoint("CENTER")
    return tag
end

function window.showTag(tag, text, point, beside, relative, x, y)
    local T = window.TAG
    tag.label:SetText(text)
    local width = tag.label:GetStringWidth() + 2 * T.pad
    tag.frame:SetSize(width, T.height)
    tag.frame:ClearAllPoints()
    tag.frame:SetPoint(point, beside, relative, x, y)
    window.layoutInset(tag.back, tag.frame, -T.over, 0, width + 2 * T.over, T.height, 1)
    tag.frame:Show()
end

function window.write(label, parent, spec, text, x, y)
    local color = spec.color
    window.font(label, spec.size, spec.face == "title" and window.FONT_TITLE or window.FONT)
    label:SetText(text)
    label:SetTextColor(color[1], color[2], color[3])
    window.base(label, parent, (x or 0) + spec.x, (y or 0) + spec.base, spec.size, spec.point, spec.face)
end

local function mapArt(parent, layer, part)
    local texture = parent:CreateTexture(nil, layer)
    xiv.PaperMap.art(texture, part)
    crisp(texture)
    return texture
end

function window.head(parent)
    return {
        left = mapArt(parent, "BORDER", "groupLeft"),
        middle = mapArt(parent, "BORDER", "groupMiddle"),
        right = mapArt(parent, "BORDER", "groupRight"),
        disc = mapArt(parent, "ARTWORK", "disc"),
        title = window.label(parent),
        count = window.label(parent, "RIGHT"),
    }
end

function window.layoutHead(head, parent, x, y, width, title, count)
    local H = window.HEAD
    sized(head.left, parent, x, y, H.cap, H.height)
    sized(head.middle, parent, x + H.cap, y, width - 2 * H.cap, H.height)
    sized(head.right, parent, x + width - H.cap, y, H.cap, H.height)

    xiv.PaperMap.fit(head.disc, "disc")
    head.disc:ClearAllPoints()
    head.disc:SetPoint("CENTER", parent, "TOPLEFT", x + H.disc.x, -(y + H.disc.y))

    window.write(head.title, parent, H.title, title, x, y)
    window.write(head.count, parent, H.count, count, x + width, y)
end

local function menuArt(parent, layer, part, rect, sublevel)
    return xiv.MenuView.draw.image(parent, layer, part, rect, sublevel)
end

function window.band(parent, alpha, look)
    local list, B = xiv.MenuView.PARTS.list, look or window.BAND
    local band = { left = menuArt(parent, "BORDER", list, B.left), rest = menuArt(parent, "BORDER", list, B.rest) }
    band.left:SetAlpha(alpha)
    band.rest:SetAlpha(alpha)
    return band
end

function window.showBand(band, shown)
    band.left:SetShown(shown)
    band.rest:SetShown(shown)
end

function window.layoutBand(band, parent, x, y, width, height)
    local cap = window.BAND.cap
    sized(band.left, parent, x, y, cap, height)
    sized(band.rest, parent, x + cap, y, width - cap, height)
end

function window.handWidth(height)
    local rect = xiv.MenuView.PARTS.cursor.rect
    return height * (rect[2] - rect[1]) / (rect[4] - rect[3])
end

function window.hand(parent, height, sublevel)
    local part = xiv.MenuView.PARTS.cursor
    local hand = menuArt(parent, "OVERLAY", part, part.rect, sublevel)
    hand:SetSize(window.handWidth(height), height)
    return hand
end

function window.thumb(parent)
    local part = xiv.MenuView.PARTS.scroll
    return xiv.MenuView.draw.verticalThree(parent, "OVERLAY", part, part.rect, part.cap)
end

function window.layoutThumb(thumb, parent, x, y, width, room, part, at, least)
    local draw = xiv.MenuView.draw
    draw.showVertical(thumb, part < 1)
    if part < 1 then
        local size = math.max(least or window.THUMB, room * part)
        draw.layoutVertical(thumb, parent, x, y + (room - size) * at, width, size)
    end
end
