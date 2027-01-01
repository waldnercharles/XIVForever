local _, xiv = ...

local tr = xiv.text

local view = {}
xiv.MenuView = view

view.WIDTH = 2560
view.HEIGHT = 1440
view.LEFT = 160
view.RIGHT = 2400
view.U = 4 / 3
view.WINDOW_X = 188 * view.U
view.WINDOW_Y = 54 * view.U
view.WINDOW_W = 1544 * view.U
view.WINDOW_H = 872 * view.U
view.WINDOW_SHADE = 0.6
view.HOME_SHADE = 0.78
view.HEADER_LINE_X = 10 * view.U
view.HEADER_LINE_Y = 102 * view.U
view.TITLE = tr("XIV Forever Settings")
view.TITLE_X = 206 * view.U
view.TITLE_SIZE = 45.6
view.TITLE_DESCENT = 0.208
view.TITLE_GAP = 10 * view.U
view.TITLE_BASE = view.HEADER_LINE_Y - view.TITLE_GAP
view.TITLE_FALLBACK = 0.8
view.TITLE_COLOR = { 0.8, 0.8, 0.8 }
view.CLOSE_X = 1685 * view.U
view.CLOSE_Y = 61 * view.U
view.CLOSE_SIZE = 42 * view.U
view.CLOSE_GLOW = 0.35
view.TILE_X = 198 * view.U
view.TILE_TOP = 113 * view.U
view.TILE_STEP = 46 * view.U
view.TILE_SIZE = 48 * view.U
view.TILE_NAME_GAP = 14 * view.U
view.TILE_NAME_SIZE = 26
view.TILE_FLASH = 0.29
view.TILE_BAND = 0.55
view.DIVIDER_X = 251 * view.U
view.DIVIDER_NAMES_GAP = 24 * view.U
view.DIVIDER_TOP = 108 * view.U
view.DIVIDER_BOTTOM = 912 * view.U
view.DIVIDER_FADE = 12 * view.U
view.DIVIDER_COLORS = { { 154 / 255, 126 / 255, 105 / 255 }, { 94 / 255, 66 / 255, 45 / 255 } }
view.COLUMN_LABEL_SIZE = 26
view.COLUMN_LABEL_RISE = 1.15
view.COLUMN_LABEL_ABOVE = 0.33
view.COLUMN_LABEL_BELOW = 0.43
view.COLUMN_LABEL_PAD = 0.72
view.COLUMN_LABEL_ALPHA = 0.55
view.CURSOR_LEVEL = 10
view.LABEL_LEVEL = 20
view.ASK_LEVEL = 40
view.LIST_GAP = 68
view.TABS_Y = view.WINDOW_Y + 80
view.TABS_INSET = 40
view.TAB_W = 226
view.TAB_H = 52
view.TAB_OVERLAP = 6
view.TAB_SIZE = 24
view.TAB_MIN_SIZE = 18
view.TAB_EDGE_LEFT = 30
view.TAB_EDGE_RIGHT = 22
view.TAB_PAD = 20
view.TAB_END = 70
view.LIST_TOP_TABS = view.WINDOW_Y + 138
view.LIST_TOP_PLAIN = view.WINDOW_Y + 80
view.FOOTER_LINE_Y = 852 * view.U
view.LIST_BOTTOM = 836 * view.U
view.BUTTON_Y = 867 * view.U
view.BUTTON_UNIT = 1.5 * view.U
view.BUTTONS = { xiv.sense("Default", "button"), tr("Apply"), tr("Close") }
view.BUTTON_DEFAULT = 1
view.BUTTON_APPLY = 2
view.BUTTON_CLOSE = 3
view.BUTTON_W = 120 * view.BUTTON_UNIT
view.BUTTON_H = 28 * view.BUTTON_UNIT
view.BUTTON_GAP = 4 * view.BUTTON_UNIT
view.BUTTON_SIZE = 24
view.AXIS_CAP = 0.77
view.BUTTON_BASELINE = 16.8 * view.BUTTON_UNIT
view.BUTTON_TEXT_Y = view.BUTTON_BASELINE - view.AXIS_CAP / 2 * view.BUTTON_SIZE - 1
view.BUTTON_RIGHT = (1732 - 5.4 - 9.9) * view.U
view.BUTTON_OFF = { 0.475, 0.7 }
view.BUTTON_OFF_TEXT = { 0.5, 0.5, 0.5 }
view.BUTTON_FOCUS = 0.22
view.FOOTER_LINE_INSET = 3 * view.U
view.DEFAULT_INSET = 9 * view.U
view.HELP_SIZE = 26
view.HELP_SMALL = 22
view.HELP_SPACING = 6
view.HELP_MARGIN = 24
view.HELP_LINES = 1.9
view.HINT_BAR_Y = 930 * view.U
view.HINT_BAR_SIDE = 120
view.HINT_BAR_H = 60
view.HINT_BAR_EDGE = 20
view.HINT_BAR_TINT = { 0.25, 0.25, 0.27, 0.92 }
view.HINT_INSET = 160
view.PANEL_GAP = 64
view.PANEL_RIGHT = view.WINDOW_X + view.WINDOW_W - 40
view.COLUMN_STYLES = {
    icons = { room = 600, control = 380 },
    names = { room = 560, control = 360 },
}
view.ROW = 56
view.HEAD_ROW = 38
view.HEAD_TEXT = 22
view.HEAD_SIZE = 18
view.HEAD_RULE_GAP = 16
view.ROW_FRAMES = 24
view.LABEL_X = 52
view.DOT_X = 26
view.LABEL_GAP = 24
view.CONTROL_END = 16
view.STEP_NUMBER = 48
view.STEP_ICON = 84
view.STEP_NAME = 118
view.STEP_FIELDS = 460
view.STEP_GAP = 16
view.SCROLL_GAP = 26
view.PANEL_PAD = 40
view.DETAIL_TITLE_Y = 34
view.DETAIL_TITLE_SIZE = 30
view.DETAIL_RULE_GAP = 12
view.DETAIL_SIZE = 21
view.DETAIL_NAME_W = 170
view.DETAIL_NOTE_SIZE = 20
view.DETAIL_SPACING = 7
view.DETAIL_MIN = 18
view.DETAIL_CLEAR = 16
view.DETAIL_ROWS = 7
view.STAGE_H = 300
view.STAGE_CAPTION = 12
view.STAGE_SHADE = 0.55
view.STAGE_TITLE = tr("Preview")
view.STAGE_TITLE_SIZE = 32
view.ASK_W = 400 * view.BUTTON_UNIT
view.ASK_TOP = 22 * view.BUTTON_UNIT
view.ASK_SIDE = 28 * view.BUTTON_UNIT
view.ASK_TEXT_SIZE = 28
view.ASK_GAP = 24 * view.BUTTON_UNIT
view.ASK_BOTTOM = 22 * view.BUTTON_UNIT
view.ASK_BUTTON_W = 140 * view.BUTTON_UNIT
view.ASK_BUTTON_GAP = 32 * view.BUTTON_UNIT
view.FOOTER_RULE_Y = 1192
view.FOOTER_Y = 1240
view.GLYPH = 40
view.HINT_SIZE = 26
view.HINT_MIN = 18
view.HINT_GAP = 44
view.HINT_GAP_STEP = 3
view.STRIP_GLYPH = 32
view.STRIP_GAP = 32
view.STRIP_INSET = 36
view.VALUE_SIZE = 24
view.ARROW = 14
view.ARROW_HIT = 32
view.TRACK_MAX = 300
view.RANGE_ROOM = 160
view.RANGE_ARROW = 20
view.RANGE_PAD = 3
view.KNOB_INSET = 5
view.BAR_HIT = 32
view.FIELD_BODY = 21.5
view.RING_X = 8
view.RING_Y = 10
view.RING_H = 64
view.BUTTON_BODY = 23.5
view.TEXT_LIFT = 1
view.SET_BOX = 32
view.SET_DIGIT = 2
view.LABEL_SIZE = 26
view.LABEL_SMALL = 22
view.LABEL_SPACING = 7
view.VALUE_MIN = 12
view.FIT_MARGIN = 2
view.PICK_TEXT_ROOM = 96
view.HOME_TITLE_Y = 92
view.HOME_TITLE_SIZE = 30
view.HOME_HELP_X = 70
view.HOME_HELP_Y = 160
view.HOME_HELP_SIZE = 22
view.HOME_HELP_ICON = 40
view.HOME_SHADE_Y = 120
view.HOME_SHADE_H = 230
view.BAND_Y = 262
view.BAND_H = 132
view.PILL_W = 216
view.PILL_H = 56
view.PILL_STEP = 226
view.PILL_RISE = 28
view.PILL_SIZE = 22
view.ITEM_X = 42
view.ITEM_DROP = 98
view.ITEM_STEP = 46
view.ITEM_SIZE = 23
view.ITEM_W = 520
view.ITEM_GLOW_H = 46
view.ITEM_GLOW_PAD = 40
view.MARK = { file = "Aetheryte", size = 38, gap = 30, bob = 1.5, period = 4, glow = 0.45 }
view.HOME_CURSOR_W = 46
view.HOME_CURSOR_H = 39
view.GLOW_OFFSETS = { { 1.3, 0 }, { -1.3, 0 }, { 0, 1.3 }, { 0, -1.3 }, { 0.9, 0.9 }, { -0.9, 0.9 }, { 0.9, -0.9 }, { -0.9, -0.9 } }
view.GLOW_ALPHA = 0.32
view.CREAM = { 0.99, 0.96, 0.9 }
view.AMBER = { 0.72, 0.5, 0.17 }
view.PILL_TEXT = { 0.95, 0.98, 1 }
view.PILL_GLOW = { 0.1, 0.52, 1 }
view.ITEM_PAST = { 0.8, 0.79, 0.76 }
view.ITEM_PAST_GLOW = { 0.22, 0.2, 0.17 }
view.ITEM_PAST_ALPHA = 0.8
view.ITEM_OFF = { 0.56, 0.54, 0.5 }
view.ITEM_OFF_GLOW = { 0.24, 0.2, 0.14 }
view.OFF_ALPHA = 0.45
view.PICK_ROW_H = 52
view.SWATCH = 24
view.SWATCH_EDGE = 2
view.SWATCH_GAP = 12
view.ICON = 40
view.PICK_VISIBLE = xiv.Window.MENU_ROWS
view.STRIP_WIDTH = 1480
view.STRIP_HEIGHT = 156
view.STRIP_TOP = 36
view.STRIP_CONTROL_X = 600
view.STRIP_CONTROL_W = 440
view.GLIDE = 0.09
view.FADE_IN = 0.16
view.FADE_OUT = 0.12
view.SLIDE = 0.14
view.SLIDE_DISTANCE = 48
view.POKE = { period = 0.633, rise = 0.07, fall = 0.313, reach = 0.088 }
view.CURSOR_W = 64
view.CURSOR_H = 54
view.PICK_CURSOR_W = 52
view.PICK_CURSOR_H = 44
view.poking = 1
view.stripBottom = false
view.PULSE_PERIOD = 1.6
view.TEXTURES = xiv.MEDIA .. "Textures\\Menu\\"
view.FONT_BODY = xiv.wordFont("AxisRegular.ttf")
view.FONT_MEDIUM = xiv.wordFont("AxisMedium.ttf")
view.FONT_CAPS = xiv.wordFont("MiedingerMedium.ttf")
view.FONT_TITLE = xiv.wordFont("TrumpGothicMedium.ttf")
view.TEXT = { 0.94, 0.92, 0.88 }
view.MUTED = { 0.62, 0.61, 0.58 }
view.GOLD = { 0.87, 0.76, 0.52 }
view.GOLD_CODE = string.format("|cff%02x%02x%02x", math.floor(view.GOLD[1] * 255 + 0.5), math.floor(view.GOLD[2] * 255 + 0.5),
    math.floor(view.GOLD[3] * 255 + 0.5))
view.BRIGHT = { 1, 0.89, 0.6 }
view.BODY = { 0.86, 0.85, 0.82 }
view.SHADE = { 0.02, 0.025, 0.035 }
view.PARTS = {
    tab = { file = "Tab", w = 256, h = 128, normal = { 0, 176, 0, 52 }, selected = { 0, 176, 52, 104 }, cap = 30 },
    list = { file = "List", w = 128, h = 128, gold = { 0, 128, 0, 44 } },
    check = { file = "Check", w = 64, h = 32, box = { 0, 32, 0, 32 }, on = { 32, 64, 0, 32 } },
    radio = { file = "Radio", w = 64, h = 32, off = { 0, 32, 0, 32 }, on = { 32, 64, 0, 32 } },
    slider = { file = "Slider", w = 128, h = 32, knob = { 0, 32, 0, 32 }, track = { 34, 110, 0, 16 }, fill = { 39, 105, 20, 26 } },
    drop = { file = "DropDown", w = 128, h = 64, field = { 0, 86, 0, 48 }, arrow = { 92, 108, 4, 20 }, cap = 22 },
    input = { file = "Input", w = 256, h = 64, rect = { 0, 48, 0, 48 }, cap = 16, ring = { 160, 224, 0, 64 }, ringCap = 30 },
    button = { file = "Button", w = 256, h = 64, rect = { 0, 200, 0, 56 }, cap = 28 },
    line = { file = "Line", w = 64, h = 8, rect = { 0, 64, 0, 8 }, cap = 10 },
    cursor = { file = "Cursor", w = 128, h = 128, rect = { 20, 108, 30, 104 } },
    frame = { file = "Parts", w = 512, h = 256, rect = { 10, 58, 74, 124 }, cap = 16 },
    box = { file = "Box", w = 64, h = 64, rect = { 0, 64, 0, 64 }, cap = 24 },
    scroll = { file = "Scroll", w = 16, h = 32, rect = { 2, 12, 2, 30 }, cap = 5 },
    main = { file = "MainCross", w = 512, h = 256, blue = { 3, 93, 3, 85 }, gold = { 99, 189, 3, 85 }, cap = 44,
        glow = { 12, 148, 90, 150 }, shade = { 196, 252, 4, 124 }, band = { 260, 268, 5, 75 }, help = { 275, 345, 3, 73 } },
}
view.GLYPH_FILES = { Letters = "ButtonsXbox", Shapes = "ButtonsPS" }
view.GLYPH_TEXTURE_W = 512
view.GLYPH_TEXTURE_H = 256
view.CELLS = {
    PADDUP = { 0, 0, 40, 40 },
    PADDDOWN = { 40, 0, 40, 40 },
    PADDLEFT = { 80, 0, 40, 40 },
    PADDRIGHT = { 120, 0, 40, 40 },
    DIRPADVERTICAL = { 160, 0, 40, 40 },
    DIRPADHORIZONTAL = { 0, 40, 40, 40 },
    DIRPAD = { 40, 40, 40, 40 },
    PAD2 = { 80, 40, 40, 40 },
    PAD1 = { 120, 40, 40, 40 },
    PAD3 = { 160, 40, 40, 40 },
    PAD4 = { 0, 80, 40, 40 },
    PADLSHOULDER = { 40, 80, 40, 40 },
    PADRSHOULDER = { 80, 80, 40, 40 },
    PADLTRIGGER = { 120, 80, 40, 40 },
    PADRTRIGGER = { 160, 80, 40, 40 },
    PADFORWARD = { 0, 120, 108, 40 },
    PADBACK = { 108, 120, 108, 40 },
    PADLSTICKAXIS = { 120, 160, 40, 40 },
    PADRSTICKAXIS = { 160, 160, 40, 40 },
    PADLSTICK = { 120, 200, 40, 40 },
    PADRSTICK = { 160, 200, 40, 40 },
    PADLSTICKVERTICAL = { 0, 160, 56, 40 },
    PADLSTICKHORIZONTAL = { 58, 160, 60, 40 },
    PADRSTICKVERTICAL = { 0, 200, 56, 40 },
    PADRSTICKHORIZONTAL = { 58, 200, 60, 40 },
    PADRSTICKLEFT = { 58, 200, 60, 40 },
    PADRSTICKRIGHT = { 58, 200, 60, 40 },
    ["<right-stick-vertical>"] = { 0, 200, 56, 40 },
    ["<right-stick-horizontal>"] = { 58, 200, 60, 40 },
}
view.handlers = {}
view.rows = {}
view.labels = {}
view.anims = {}
view.tabs = {}
view.pills = {}
view.homeItems = {}
view.tiles = {}
view.nameWidth = 0
view.buttons = {}
view.shadow = 1
view.style = "Letters"

local P = view.PARTS

local function file(part)
    return view.TEXTURES .. part.file
end

local function coords(texture, part, rect)
    texture:SetTexCoord(rect[1] / part.w, rect[2] / part.w, rect[3] / part.h, rect[4] / part.h)
end

local function crisp(texture)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
end

local function image(parent, layer, part, rect, sublevel)
    local texture = parent:CreateTexture(nil, layer or "ARTWORK", nil, sublevel or 0)
    texture:SetTexture(file(part))
    coords(texture, part, rect)
    crisp(texture)
    return texture
end

local function text(parent, font, size, color, justify)
    local label = parent:CreateFontString(nil, "OVERLAY")
    label:SetFont(font, size, "")
    label:SetTextColor(color[1], color[2], color[3])
    label:SetJustifyH(justify or "LEFT")
    label:SetWordWrap(false)
    label:SetShadowColor(0, 0, 0, 0.85)
    label:SetShadowOffset(view.shadow, -view.shadow)
    view.labels[#view.labels + 1] = label
    return label
end

local function paragraph(parent, font, size, color, spacing)
    local label = text(parent, font, size, color)
    label:SetWordWrap(true)
    label:SetJustifyV("TOP")
    label:SetSpacing(spacing or 6)
    return label
end

local function color(label, c, alpha)
    label:SetTextColor(c[1], c[2], c[3], alpha or 1)
end

function view.goldText(text)
    return view.GOLD_CODE .. text .. "|r"
end

local function place(region, parent, x, y)
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
end

local function placeLeft(region, parent, x, cy)
    region:ClearAllPoints()
    region:SetPoint("LEFT", parent, "TOPLEFT", x, -cy)
end

local function placeRight(region, parent, x, cy)
    region:ClearAllPoints()
    region:SetPoint("RIGHT", parent, "TOPLEFT", x, -cy)
end

local function placeCenter(region, parent, x, cy)
    region:ClearAllPoints()
    region:SetPoint("CENTER", parent, "TOPLEFT", x, -cy)
end

local function threeSlice(parent, layer, part, rect, cap, sublevel)
    local slice = {}
    local left, right, top, bottom = rect[1], rect[2], rect[3], rect[4]
    slice.left = image(parent, layer, part, { left, left + cap, top, bottom }, sublevel)
    slice.middle = image(parent, layer, part, { left + cap, right - cap, top, bottom }, sublevel)
    slice.right = image(parent, layer, part, { right - cap, right, top, bottom }, sublevel)
    slice.ratio = cap / (bottom - top)
    return slice
end

local function layoutThree(slice, parent, x, y, width, height)
    local cap = math.min(width / 2, slice.ratio * height)
    place(slice.left, parent, x, y)
    slice.left:SetSize(cap, height)
    place(slice.middle, parent, x + cap, y)
    slice.middle:SetSize(math.max(0.01, width - cap * 2), height)
    place(slice.right, parent, x + width - cap, y)
    slice.right:SetSize(cap, height)
end

local function showThree(slice, shown)
    slice.left:SetShown(shown)
    slice.middle:SetShown(shown)
    slice.right:SetShown(shown)
end

local function tintThree(slice, r, g, b, a)
    slice.left:SetVertexColor(r, g, b, a)
    slice.middle:SetVertexColor(r, g, b, a)
    slice.right:SetVertexColor(r, g, b, a)
end

local function verticalThree(parent, layer, part, rect, cap, sublevel)
    local slice = {}
    local left, right, top, bottom = rect[1], rect[2], rect[3], rect[4]
    slice.top = image(parent, layer, part, { left, right, top, top + cap }, sublevel)
    slice.middle = image(parent, layer, part, { left, right, top + cap, bottom - cap }, sublevel)
    slice.bottom = image(parent, layer, part, { left, right, bottom - cap, bottom }, sublevel)
    slice.ratio = cap / (right - left)
    return slice
end

local function layoutVertical(slice, parent, x, y, width, height)
    local cap = math.min(height / 2, slice.ratio * width)
    place(slice.top, parent, x, y)
    slice.top:SetSize(width, cap)
    place(slice.middle, parent, x, y + cap)
    slice.middle:SetSize(width, math.max(0.01, height - cap * 2))
    place(slice.bottom, parent, x, y + height - cap)
    slice.bottom:SetSize(width, cap)
end

local function showVertical(slice, shown)
    slice.top:SetShown(shown)
    slice.middle:SetShown(shown)
    slice.bottom:SetShown(shown)
end

local function nineSlice(parent, layer, part, edge, sublevel)
    local rect = part.rect
    local cap = part.cap
    local l, r, t, b = rect[1], rect[2], rect[3], rect[4]
    local xs = { l, l + cap, r - cap, r }
    local ys = { t, t + cap, b - cap, b }
    local nine = { edge = edge, pieces = {} }
    for row = 1, 3 do
        for col = 1, 3 do
            nine.pieces[#nine.pieces + 1] = image(parent, layer, part, { xs[col], xs[col + 1], ys[row], ys[row + 1] }, sublevel)
        end
    end
    return nine
end

local function layoutNine(nine, parent, x, y, width, height)
    local e = nine.edge
    local xs = { x, x + e, x + width - e }
    local ws = { e, width - e * 2, e }
    local ys = { y, y + e, y + height - e }
    local hs = { e, height - e * 2, e }
    local index = 0
    for row = 1, 3 do
        for col = 1, 3 do
            index = index + 1
            local piece = nine.pieces[index]
            place(piece, parent, xs[col], ys[row])
            piece:SetSize(math.max(0.01, ws[col]), math.max(0.01, hs[row]))
        end
    end
end

local function showNine(nine, shown)
    for _, piece in ipairs(nine.pieces) do
        piece:SetShown(shown)
    end
end

local function tintNine(nine, r, g, b, a)
    for _, piece in ipairs(nine.pieces) do
        piece:SetVertexColor(r, g, b, a)
    end
end

local function animate(name, from, to, duration, apply, done)
    view.anims[name] = { from = from, to = to, start = GetTime(), duration = duration, apply = apply, done = done }
    apply(from)
end

local function stop(name)
    view.anims[name] = nil
end

function view.padAtlas(key)
    local util = rawget(_G, "InputIconTextureSetUtility")
    if type(util) ~= "table" or type(util.GetNormalActiveInputIconButtonTexture) ~= "function" then
        return nil
    end
    local ok, atlas = pcall(util.GetNormalActiveInputIconButtonTexture, key)
    if ok and type(atlas) == "string" and atlas ~= "" then
        return atlas
    end
    return nil
end

local function makeGlyph(parent)
    local glyph = {}
    glyph.icon = parent:CreateTexture(nil, "OVERLAY")
    crisp(glyph.icon)
    glyph.text = text(parent, view.FONT_MEDIUM, 24, view.TEXT)
    glyph.width = 0
    return glyph
end

local function hideGlyph(glyph)
    glyph.icon:Hide()
    glyph.text:Hide()
end

local function setGlyph(glyph, key, height)
    height = height or view.GLYPH
    local fileName = view.GLYPH_FILES[view.style]
    local cell = view.CELLS[key]
    glyph.text:Hide()
    glyph.icon:SetRotation(0)
    if fileName and cell then
        glyph.icon:SetTexture(view.TEXTURES .. fileName)
        glyph.icon:SetTexCoord(cell[1] / view.GLYPH_TEXTURE_W, (cell[1] + cell[3]) / view.GLYPH_TEXTURE_W,
            cell[2] / view.GLYPH_TEXTURE_H, (cell[2] + cell[4]) / view.GLYPH_TEXTURE_H)
        local scale = height / 40
        glyph.width = cell[3] * scale
        glyph.icon:SetSize(glyph.width, cell[4] * scale)
        glyph.icon:SetVertexColor(1, 1, 1, 1)
        glyph.icon:Show()
        return glyph.width
    end
    local atlas = view.padAtlas(key)
    if atlas and pcall(glyph.icon.SetAtlas, glyph.icon, atlas) then
        local width = height
        local textures = rawget(_G, "C_Texture")
        local info = type(textures) == "table" and type(textures.GetAtlasInfo) == "function" and textures.GetAtlasInfo(atlas) or nil
        if type(info) == "table" and info.width and info.height and info.height > 0 then
            width = height * info.width / info.height
        end
        glyph.icon:SetSize(width * 1.15, height * 1.15)
        glyph.icon:SetVertexColor(1, 1, 1, 1)
        glyph.icon:Show()
        glyph.width = width
        return width
    end
    glyph.icon:Hide()
    glyph.text:SetText(xiv.Pad.keyName(key, view.style))
    glyph.text:Show()
    glyph.width = glyph.text:GetStringWidth()
    return glyph.width
end

local function placeGlyph(glyph, parent, x, cy, alpha)
    placeCenter(glyph.icon, parent, x + glyph.width / 2, cy)
    placeLeft(glyph.text, parent, x, cy)
    glyph.icon:SetAlpha(alpha or 1)
    glyph.text:SetAlpha(alpha or 1)
end

local function emit(action, value, amount)
    local handler = view.handlers.action
    if handler then
        handler(action, value, amount)
    end
end

function view.onAction(fn)
    view.handlers.action = fn
end

function view.resetPointer()
    view.pointerX, view.pointerY = GetCursorPosition()
    view.priorX, view.priorY = view.pointerX, view.pointerY
end

function view.pointerMoved()
    local x, y = GetCursorPosition()
    return x ~= view.priorX or y ~= view.priorY
end

local function fitLabel(label, value, room)
    label:SetFont(view.FONT_BODY, view.LABEL_SIZE, "")
    label:SetWordWrap(false)
    label:SetWidth(0)
    label:SetText(value)
    if label:GetStringWidth() <= room then
        label:SetWidth(room)
        return
    end

    label:SetFont(view.FONT_BODY, view.LABEL_SMALL, "")
    if label:GetStringWidth() <= room then
        label:SetWidth(room)
        return
    end

    label:SetWordWrap(true)
    label:SetSpacing(view.LABEL_SPACING)
    label:SetWidth(room)
end

local function shrink(value, text, most)
    local size = view.VALUE_SIZE
    value:SetFont(view.FONT_BODY, size, "")
    value:SetText(text)
    while size > view.VALUE_MIN and value:GetStringWidth() > most do
        size = size - 1
        value:SetFont(view.FONT_BODY, size, "")
    end
    return value:GetStringWidth() <= most
end

local function fitValue(value, text, room)
    local most = room - view.FIT_MARGIN
    value:SetWidth(0)
    if not shrink(value, text, most) then
        local ending = string.match(text, ": (.+)")
        if ending then
            shrink(value, ending, most)
        end
    end
    value:SetWidth(room)
end

local function makeSwatch(parent)
    local swatch = {}
    swatch.edge = parent:CreateTexture(nil, "OVERLAY")
    swatch.edge:SetColorTexture(0, 0, 0, 1)
    swatch.edge:SetSize(view.SWATCH, view.SWATCH)
    swatch.fill = parent:CreateTexture(nil, "OVERLAY", nil, 1)
    return swatch
end

local function showSwatch(swatch, color, parent, x, cy)
    swatch.edge:SetShown(color ~= nil)
    swatch.fill:SetShown(color ~= nil)
    if color then
        swatch.fill:SetColorTexture(color[1], color[2], color[3], 1)
        xiv.TargetBar.inset(swatch.fill, swatch.edge, xiv.Layout.line(view.SWATCH_EDGE, xiv.Layout.pixels(parent)))
        placeCenter(swatch.edge, parent, x, cy)
    end
end

local function makeIcon(parent)
    local icon = xiv.JobIcons.new(parent, "OVERLAY", view.ICON)
    icon:Hide()
    return icon
end

local function markWidth(item)
    if item.icon then
        return view.ICON
    end
    if item.swatch then
        return view.SWATCH
    end
    return 0
end

local function showMark(holder, item, parent, x, cy)
    showSwatch(holder.swatch, item.swatch, parent, x, cy)
    local icon = item.icon
    if icon then
        xiv.JobIcons.paint(holder.icon, icon)
        placeCenter(holder.icon, parent, x, cy)
    end
    xiv.JobIcons.show(holder.icon, icon ~= nil)
end

local function makeControl(parent)
    local c = {}
    c.swatch = makeSwatch(parent)
    c.icon = makeIcon(parent)
    c.box = image(parent, "ARTWORK", P.check, P.check.box)
    c.box:SetSize(32, 32)
    c.on = image(parent, "ARTWORK", P.check, P.check.on)
    c.on:SetSize(32, 32)
    c.state = text(parent, view.FONT_BODY, view.VALUE_SIZE, view.TEXT)
    c.field = threeSlice(parent, "ARTWORK", P.drop, P.drop.field, P.drop.cap)
    c.glow = nineSlice(parent, "ARTWORK", P.input, 16, 2)
    c.ring = threeSlice(parent, "ARTWORK", P.input, P.input.ring, P.input.ringCap, 2)
    c.arrow = image(parent, "OVERLAY", P.drop, P.drop.arrow)
    c.arrow:SetSize(view.ARROW, view.ARROW)
    c.prev = image(parent, "OVERLAY", P.drop, P.drop.arrow)
    c.prev:SetSize(view.ARROW, view.ARROW)
    c.prev:SetRotation(-math.pi / 2)
    c.prev:SetVertexColor(view.BRIGHT[1], view.BRIGHT[2], view.BRIGHT[3], 1)
    c.next = image(parent, "OVERLAY", P.drop, P.drop.arrow)
    c.next:SetSize(view.ARROW, view.ARROW)
    c.next:SetRotation(math.pi / 2)
    c.next:SetVertexColor(view.BRIGHT[1], view.BRIGHT[2], view.BRIGHT[3], 1)
    c.track = threeSlice(parent, "ARTWORK", P.slider, P.slider.track, 8)
    c.fill = threeSlice(parent, "ARTWORK", P.slider, P.slider.fill, 3, 1)
    c.knob = image(parent, "OVERLAY", P.slider, P.slider.knob)
    c.knob:SetSize(32, 32)
    c.button = threeSlice(parent, "ARTWORK", P.button, P.button.rect, P.button.cap)
    c.value = text(parent, view.FONT_BODY, view.VALUE_SIZE, view.TEXT, "CENTER")
    c.binds = {}
    for slot = 1, 2 do
        local bind = { glyphs = {}, joins = {} }
        bind.field = threeSlice(parent, "ARTWORK", P.drop, P.drop.field, P.drop.cap)
        bind.text = text(parent, view.FONT_BODY, view.VALUE_SIZE, view.TEXT, "CENTER")
        for index = 1, 3 do
            bind.glyphs[index] = makeGlyph(parent)
            bind.joins[index] = text(parent, view.FONT_BODY, 22, view.MUTED, "CENTER")
        end
        c.binds[slot] = bind
    end
    c.sets = {}
    for index = 1, 8 do
        local set = {}
        set.box = image(parent, "ARTWORK", P.check, P.check.box)
        set.box:SetSize(view.SET_BOX, view.SET_BOX)
        set.on = image(parent, "ARTWORK", P.check, P.check.on)
        set.on:SetSize(view.SET_BOX, view.SET_BOX)
        set.number = text(parent, view.FONT_BODY, view.VALUE_SIZE, view.TEXT)
        set.number:SetText(index)
        c.sets[index] = set
    end
    return c
end

local function hideControl(c)
    showSwatch(c.swatch, nil)
    xiv.JobIcons.show(c.icon, false)
    c.box:Hide()
    c.on:Hide()
    c.state:Hide()
    showThree(c.field, false)
    showNine(c.glow, false)
    showThree(c.ring, false)
    c.arrow:Hide()
    c.prev:Hide()
    c.next:Hide()
    showThree(c.track, false)
    showThree(c.fill, false)
    c.knob:Hide()
    showThree(c.button, false)
    c.value:Hide()
    for _, bind in ipairs(c.binds) do
        showThree(bind.field, false)
        bind.text:Hide()
        for index = 1, 3 do
            hideGlyph(bind.glyphs[index])
            bind.joins[index]:Hide()
        end
    end
    for _, set in ipairs(c.sets) do
        set.box:Hide()
        set.on:Hide()
        set.number:Hide()
    end
end

local function layoutBindSlot(bind, parent, binding, x, cy, width, prompt)
    layoutThree(bind.field, parent, x, cy - view.FIELD_BODY, width, 48)
    showThree(bind.field, true)
    bind.text:SetJustifyH("CENTER")
    bind.text:SetWidth(width - 24)
    placeCenter(bind.text, parent, x + width / 2, cy - view.TEXT_LIFT)
    if prompt or binding == "" then
        fitValue(bind.text, prompt or xiv.Controls.UNSET, width - 24)
        color(bind.text, prompt and view.BRIGHT or view.MUTED)
        bind.text:Show()
        return
    end
    local parts = xiv.Controls.parts(binding)
    local count = math.min(3, #parts)
    local widths = {}
    local total = 0
    for index = 1, count do
        local part = parts[index]
        local glyph = bind.glyphs[index]
        if part.key then
            widths[index] = setGlyph(glyph, part.key, 34)
        else
            glyph.icon:Hide()
            glyph.text:SetText(part.text)
            glyph.text:Show()
            glyph.width = glyph.text:GetStringWidth()
            widths[index] = glyph.width
        end
        total = total + widths[index]
        if index > 1 then
            total = total + 22
        end
    end
    local gx = x + width / 2 - total / 2
    for index = 1, count do
        if index > 1 then
            bind.joins[index]:SetText(parts[index].join or "+")
            placeCenter(bind.joins[index], parent, gx + 11, cy - view.TEXT_LIFT)
            bind.joins[index]:Show()
            gx = gx + 22
        end
        placeGlyph(bind.glyphs[index], parent, gx, cy)
        gx = gx + widths[index]
    end
end

local function showRing(c, parent, x, cy, width, capture)
    layoutThree(c.ring, parent, x - view.RING_X, cy - view.FIELD_BODY - view.RING_Y, width + 2 * view.RING_X, view.RING_H)
    tintThree(c.ring, 1, 1, 1, capture and 1 or 0.6)
    showThree(c.ring, true)
end

local function layoutBinding(c, parent, item, x, cy, width)
    local gap = 16
    local half = (width - gap) / 2
    for index, bind in ipairs(c.binds) do
        local prompt = item.capture and item.slot == index and item.capture or nil
        layoutBindSlot(bind, parent, item.cells[index], x + (index - 1) * (half + gap), cy, half, prompt)
    end
    if item.slot then
        showRing(c, parent, x + (item.slot - 1) * (half + gap), cy, half, item.capture)
    end
end

local function stepField(slot)
    local width = (view.controlLeft + view.controlWidth - view.STEP_FIELDS - view.STEP_GAP) / 2
    return view.STEP_FIELDS + (slot - 2) * (width + view.STEP_GAP), width
end

function view.pickerPlace(entry, slot)
    if entry.kind ~= "step" then
        return view.listLeft + view.controlLeft, view.controlWidth
    end
    if slot == 1 then
        return view.listLeft + view.STEP_NAME, view.controlWidth
    end
    local x, width = stepField(slot)
    return view.listLeft + x, width
end

local function layoutStep(c, parent, item, cy)
    local cells = item.entry.cells
    for index, bind in ipairs(c.binds) do
        local x, width = stepField(index + 1)
        layoutThree(bind.field, parent, x, cy - view.FIELD_BODY, width, 48)
        showThree(bind.field, true)
        bind.text:SetJustifyH("CENTER")
        fitValue(bind.text, cells[index] or index == 1 and tr("Always") or "-", width - 32)
        color(bind.text, cells[index] and view.TEXT or view.MUTED)
        placeCenter(bind.text, parent, x + width / 2, cy - view.TEXT_LIFT)
        bind.text:Show()
    end
    if item.moving then
        showRing(c, parent, view.RING_X, cy, view.STEP_FIELDS - 3 * view.RING_X, true)
    elseif item.slot and item.slot > 1 then
        local x, width = stepField(item.slot)
        showRing(c, parent, x, cy, width, true)
    end
end

local function layoutSets(c, parent, item, x, cy, width)
    local cell = width / #c.sets
    local value = tostring(item.value or "")
    for index, set in ipairs(c.sets) do
        local left = x + (index - 1) * cell
        local on = string.find(value, tostring(index), 1, true) ~= nil
        placeCenter(set.box, parent, left + view.SET_BOX / 2, cy)
        placeCenter(set.on, parent, left + view.SET_BOX / 2, cy)
        set.box:SetShown(not on)
        set.on:SetShown(on)
        color(set.number, on and view.TEXT or view.MUTED)
        placeLeft(set.number, parent, left + view.SET_BOX + view.SET_DIGIT, cy - view.TEXT_LIFT)
        set.number:Show()
    end
    if item.slot then
        local set = c.sets[item.slot]
        local width = view.SET_BOX + view.SET_DIGIT + set.number:GetStringWidth() + 30
        layoutNine(c.glow, parent, x + (item.slot - 1) * cell - 10, cy - 28, width, 56)
        tintNine(c.glow, 1, 1, 1, 0.6)
        showNine(c.glow, true)
    end
end

local function layoutControl(c, parent, item, x, cy, width)
    hideControl(c)
    local entry = item.entry
    local kind = entry.kind
    color(c.value, view.TEXT)
    c.value:SetFont(view.FONT_BODY, view.VALUE_SIZE, "")
    if kind == "toggle" then
        local on = item.value == true
        placeCenter(c.box, parent, x + 16, cy)
        placeCenter(c.on, parent, x + 16, cy)
        c.box:SetShown(not on)
        c.on:SetShown(on)
        c.state:SetText(on and tr("On") or tr("Off"))
        color(c.state, on and view.TEXT or view.MUTED)
        placeLeft(c.state, parent, x + 52, cy - view.TEXT_LIFT)
        c.state:Show()
        return
    end
    if kind == "range" then
        local trackWidth = math.min(view.TRACK_MAX, width - view.RANGE_ROOM)
        local inner = trackWidth - 2 * view.KNOB_INSET
        local fraction = 0
        local low, high = xiv.Schema.limits(entry)
        if high > low then
            fraction = (item.value - low) / (high - low)
        end
        fraction = math.max(0, math.min(1, fraction))
        layoutThree(c.track, parent, x, cy - 8, trackWidth, 16)
        showThree(c.track, true)
        if fraction > 0 then
            layoutThree(c.fill, parent, x + view.KNOB_INSET, cy - 3, math.max(6, inner * fraction), 6)
            showThree(c.fill, true)
        end
        placeCenter(c.knob, parent, x + view.KNOB_INSET + inner * fraction, cy)
        c.knob:Show()

        local back = x + trackWidth + view.RANGE_ARROW
        local forward = x + width - view.ARROW / 2
        c.value:SetJustifyH("CENTER")
        fitValue(c.value, item.valueLabel, forward - back - view.ARROW - 2 * view.RANGE_PAD)
        placeCenter(c.value, parent, (back + forward) / 2, cy - view.TEXT_LIFT)
        c.value:Show()
        if item.selected then
            placeCenter(c.prev, parent, back, cy)
            placeCenter(c.next, parent, forward, cy)
            c.prev:Show()
            c.next:Show()
        end
        return
    end
    if kind == "action" then
        layoutThree(c.button, parent, x, cy - view.BUTTON_BODY, width, 56)
        showThree(c.button, true)
        c.value:SetJustifyH("CENTER")
        c.value:SetWidth(width - 48)
        placeCenter(c.value, parent, x + width / 2, cy - view.TEXT_LIFT)
        c.value:SetText(xiv.Schema.button(entry))
        c.value:Show()
        return
    end
    if kind == "chord" then
        layoutBinding(c, parent, item, x, cy, width)
        return
    end
    if kind == "sets" then
        layoutSets(c, parent, item, x, cy, width)
        return
    end
    layoutThree(c.field, parent, x, cy - view.FIELD_BODY, width, 48)
    showThree(c.field, true)
    c.value:SetJustifyH("CENTER")
    local mark = markWidth(item)
    local shift = mark > 0 and (mark + view.SWATCH_GAP) / 2 or 0
    fitValue(c.value, item.valueLabel, width - 96 - 2 * shift)
    placeCenter(c.value, parent, x + width / 2 + shift, cy - view.TEXT_LIFT)
    c.value:Show()
    if mark > 0 then
        local left = x + width / 2 + shift - c.value:GetStringWidth() / 2
        showMark(c, item, parent, left - view.SWATCH_GAP - mark / 2, cy)
    end
    if item.selected and not item.picking then
        placeCenter(c.prev, parent, x + 26, cy)
        placeCenter(c.next, parent, x + width - 26, cy)
        c.prev:Show()
        c.next:Show()
    elseif item.list then
        placeCenter(c.arrow, parent, x + width - 28, cy)
        c.arrow:Show()
    end
end

local function enterRow(self)
    view.hoverRow = self.index
    if not view.sliding and view.pointerMoved() then
        emit("hover", self.index)
    end
end

local function leaveRow(self)
    if view.hoverRow == self.index then
        view.hoverRow = nil
    end
end

local function barFraction(bar)
    local x = GetCursorPosition() / bar:GetEffectiveScale()
    local inner = bar:GetWidth() - 2 * view.KNOB_INSET
    return math.max(0, math.min(1, (x - bar:GetLeft() - view.KNOB_INSET) / inner))
end

local function stopSliding(bar)
    if view.sliding == bar then
        view.sliding = nil
    end
end

local function makeBar(row)
    local bar = CreateFrame("Frame", nil, row)
    bar:SetPoint("LEFT", row.control.track.left, "LEFT")
    bar:SetPoint("RIGHT", row.control.track.right, "RIGHT")
    bar:SetHeight(view.BAR_HIT)
    bar:EnableMouse(true)
    bar.index = row.index
    bar:SetScript("OnEnter", enterRow)
    bar:SetScript("OnLeave", leaveRow)
    bar:SetScript("OnMouseDown", function(self, mouse)
        if mouse == "LeftButton" then
            view.sliding = self
            emit("slide", self.index, barFraction(self))
        end
    end)
    bar:SetScript("OnMouseUp", function(self, mouse)
        stopSliding(self)
        if mouse == "RightButton" then
            emit("back")
        end
    end)
    bar:SetScript("OnHide", stopSliding)
    bar:Hide()
    return bar
end

local function makeArrowHit(row, arrow, step)
    local hit = CreateFrame("Button", nil, row)
    hit:SetSize(view.ARROW_HIT, view.ARROW_HIT)
    hit:SetPoint("CENTER", arrow, "CENTER")
    hit:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    hit.index = row.index
    hit.step = step
    hit:SetScript("OnEnter", enterRow)
    hit:SetScript("OnLeave", leaveRow)
    hit:SetScript("OnClick", function(self, mouse)
        emit(mouse == "RightButton" and "back" or "step", self.index, self.step)
    end)
    hit:Hide()
    return hit
end

local function makeFieldHit(row, slot)
    local bind = row.control.binds[slot - 1]
    local hit = CreateFrame("Button", nil, row)
    hit:SetPoint("LEFT", bind.field.left, "LEFT")
    hit:SetPoint("RIGHT", bind.field.right, "RIGHT")
    hit:SetHeight(view.BAR_HIT)
    hit:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    hit.index = row.index
    hit:SetScript("OnEnter", function(self)
        view.hoverRow = self.index
        if view.pointerMoved() then
            emit("hover", self.index, slot)
        end
    end)
    hit:SetScript("OnLeave", leaveRow)
    hit:SetScript("OnClick", function(self, mouse)
        emit(mouse == "RightButton" and "back" or "click", self.index, slot)
    end)
    hit:Hide()
    return hit
end

local function makeRow(parent, index)
    local row = CreateFrame("Button", nil, parent)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.index = index
    row.section = text(row, view.FONT_CAPS, view.HEAD_SIZE * xiv.CAPS_GROW, view.GOLD)
    row.rule = threeSlice(row, "ARTWORK", P.line, P.line.rect, P.line.cap)
    row.label = text(row, view.FONT_BODY, view.LABEL_SIZE, view.TEXT)
    row.was = text(row, view.FONT_BODY, 22, view.MUTED, "RIGHT")
    row.dot = image(row, "OVERLAY", P.radio, P.radio.on)
    row.dot:SetSize(14, 14)
    row.control = makeControl(row)
    row.bar = makeBar(row)
    row.back = makeArrowHit(row, row.control.prev, -1)
    row.forward = makeArrowHit(row, row.control.next, 1)
    row.number = text(row, view.FONT_BODY, view.VALUE_SIZE, view.GOLD, "RIGHT")
    row.icon = makeIcon(row)
    row.fields = { makeFieldHit(row, 2), makeFieldHit(row, 3) }
    row:SetScript("OnEnter", enterRow)
    row:SetScript("OnLeave", leaveRow)
    row:SetScript("OnClick", function(self, mouse)
        emit(mouse == "RightButton" and "back" or "click", self.index)
    end)
    return row
end

local function makeHint(parent)
    return {
        glyphs = { makeGlyph(parent), makeGlyph(parent) },
        prefix = text(parent, view.FONT_BODY, view.HINT_SIZE, view.MUTED),
        label = text(parent, view.FONT_BODY, view.HINT_SIZE, view.TEXT),
        width = 0,
    }
end

local function hideHint(slot)
    slot.prefix:Hide()
    slot.label:Hide()
    for _, glyph in ipairs(slot.glyphs) do
        hideGlyph(glyph)
    end
end

local function hintWidth(slot, hint, height, size)
    local width = 0
    slot.prefix:SetFont(view.FONT_BODY, size, "")
    slot.label:SetFont(view.FONT_BODY, size, "")
    if hint.prefix then
        slot.prefix:SetText(hint.prefix)
        width = width + slot.prefix:GetStringWidth() + 10
    end
    for index, key in ipairs(hint.keys or {}) do
        width = width + setGlyph(slot.glyphs[index], key, height) + 4
    end
    if #(hint.keys or {}) > 0 then
        width = width + 8
    end
    slot.label:SetText(hint.label or "")
    width = width + slot.label:GetStringWidth()
    slot.width = width
    return width
end

local function placeHint(slot, hint, parent, x, cy)
    local alpha = hint.dim and 0.35 or 1
    if hint.prefix then
        placeLeft(slot.prefix, parent, x, cy)
        slot.prefix:SetAlpha(alpha)
        slot.prefix:Show()
        x = x + slot.prefix:GetStringWidth() + 10
    else
        slot.prefix:Hide()
    end
    local keys = hint.keys or {}
    for index, glyph in ipairs(slot.glyphs) do
        if keys[index] then
            placeGlyph(glyph, parent, x, cy, alpha)
            x = x + glyph.width + 4
        else
            hideGlyph(glyph)
        end
    end
    if #keys > 0 then
        x = x + 8
    end
    placeLeft(slot.label, parent, x, cy)
    slot.label:SetAlpha(alpha)
    slot.label:Show()
end

local function measureHints(slots, hints, height, gap, size)
    local total = 0
    for index = 1, math.min(#hints, #slots) do
        total = total + hintWidth(slots[index], hints[index], height, size)
        if index > 1 then
            total = total + gap
        end
    end
    return total
end

local function fitHints(strips, room, height, gap)
    local size = view.HINT_SIZE
    while size > view.HINT_MIN do
        local total = (#strips - 1) * gap
        for _, strip in ipairs(strips) do
            total = total + measureHints(strip.slots, strip.hints, height, gap, size)
        end
        if total <= room then
            break
        end
        size = size - 1
        gap = gap - view.HINT_GAP_STEP
    end
    return gap, size
end

local function renderHints(slots, hints, parent, x, cy, alignRight, height, gap, size)
    local total = measureHints(slots, hints, height, gap, size)
    local count = math.min(#hints, #slots)
    local cursor = alignRight and (x - total) or x
    for index = 1, count do
        placeHint(slots[index], hints[index], parent, cursor, cy)
        cursor = cursor + slots[index].width + gap
    end
    for index = count + 1, #slots do
        hideHint(slots[index])
    end
end

local function makePicker(parent, name)
    local picker = CreateFrame("Frame", name, parent)
    picker:SetFrameLevel(parent:GetFrameLevel() + 20)
    picker:EnableMouse(true)
    picker.frame = nineSlice(picker, "BACKGROUND", P.frame, 16)
    tintNine(picker.frame, 0.8, 0.8, 0.82, 0.98)
    picker.highlight = image(picker, "BORDER", P.list, P.list.gold)
    picker.cursor = image(picker, "OVERLAY", P.cursor, P.cursor.rect)
    picker.cursor:SetSize(view.PICK_CURSOR_W, view.PICK_CURSOR_H)
    picker.thumb = xiv.Window.thumb(picker)
    picker.rows = {}
    for index = 1, view.PICK_VISIBLE do
        local row = CreateFrame("Button", nil, picker)
        place(row, picker, 12, 12 + (index - 1) * view.PICK_ROW_H)
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row.index = index
        row.label = text(row, view.FONT_BODY, view.VALUE_SIZE, view.TEXT)
        row.swatch = makeSwatch(row)
        row.icon = makeIcon(row)
        row.dot = image(row, "OVERLAY", P.radio, P.radio.on)
        row.dot:SetSize(14, 14)
        row:SetScript("OnEnter", function(self)
            if view.pointerMoved() then
                emit("pickHover", self.index)
            end
        end)
        row:SetScript("OnClick", function(self, mouse)
            emit(mouse == "RightButton" and "back" or "pickClick", self.index)
        end)
        picker.rows[index] = row
    end
    picker:Hide()
    return picker
end

local function makeTab(index)
    local button = CreateFrame("Button", nil, view.page)
    button.normal = threeSlice(button, "BACKGROUND", P.tab, P.tab.normal, P.tab.cap)
    button.selected = threeSlice(button, "BACKGROUND", P.tab, P.tab.selected, P.tab.cap)
    button.label = text(button, view.FONT_MEDIUM, view.TAB_SIZE, view.TEXT, "CENTER")
    button.size = view.TAB_SIZE
    button.index = index
    button:SetScript("OnClick", function(self)
        emit("tab", self.tab)
    end)
    view.tabs[index] = button
    return button
end

local function shadeBand(canvas, top)
    local band = canvas:CreateTexture(nil, "BACKGROUND", nil, -7)
    band:SetPoint("LEFT", UIParent, "LEFT")
    band:SetPoint("RIGHT", UIParent, "RIGHT")
    if top then
        band:SetPoint("TOP", UIParent, "TOP")
    else
        band:SetPoint("BOTTOM", UIParent, "BOTTOM")
    end
    band:SetHeight(260)
    band:SetColorTexture(1, 1, 1, 1)
    local make = rawget(_G, "CreateColor")
    if type(make) == "function" then
        local dark = make(0, 0, 0, 0.55)
        local clear = make(0, 0, 0, 0)
        if top then
            band:SetGradient("VERTICAL", clear, dark)
        else
            band:SetGradient("VERTICAL", dark, clear)
        end
    else
        band:SetColorTexture(0, 0, 0, 0.3)
    end
    return band
end

local function stretchAcross(texture, cy, height)
    texture:ClearAllPoints()
    texture:SetPoint("LEFT", UIParent, "LEFT", 0, view.HEIGHT / 2 - cy)
    texture:SetPoint("RIGHT", UIParent, "RIGHT", 0, view.HEIGHT / 2 - cy)
    texture:SetHeight(height)
end

local function glowText(parent, font, size, justify)
    local label = text(parent, font, size, view.CREAM, justify)
    label.glow = {}
    for index, offset in ipairs(view.GLOW_OFFSETS) do
        local copy = parent:CreateFontString(nil, "ARTWORK")
        copy:SetFont(font, size, "")
        copy:SetJustifyH(justify or "LEFT")
        copy:SetWordWrap(false)
        copy:SetPoint("CENTER", label, "CENTER", offset[1], offset[2])
        label.glow[index] = copy
    end
    return label
end

local function setGlowText(label, value)
    label:SetText(value)
    for _, copy in ipairs(label.glow) do
        copy:SetText(value)
    end
end

local function colorGlow(label, core, edge, alpha)
    alpha = alpha or 1
    label:SetTextColor(core[1], core[2], core[3], alpha)
    label:SetShadowColor(edge[1], edge[2], edge[3], 0.45 * alpha)
    for _, copy in ipairs(label.glow) do
        copy:SetTextColor(edge[1], edge[2], edge[3], view.GLOW_ALPHA * alpha)
    end
end

local function makePill(index)
    local pill = CreateFrame("Button", nil, view.home)
    pill:SetFrameLevel(view.home:GetFrameLevel() + 4)
    pill:SetSize(view.PILL_W, view.PILL_H)
    pill.blue = threeSlice(pill, "ARTWORK", P.main, P.main.blue, P.main.cap)
    pill.gold = threeSlice(pill, "ARTWORK", P.main, P.main.gold, P.main.cap)
    layoutThree(pill.blue, pill, 0, 0, view.PILL_W, view.PILL_H)
    layoutThree(pill.gold, pill, 0, 0, view.PILL_W, view.PILL_H)
    pill.label = glowText(pill, view.FONT_MEDIUM, view.PILL_SIZE, "CENTER")
    placeCenter(pill.label, pill, view.PILL_W / 2, view.PILL_H / 2 - view.TEXT_LIFT)
    pill.index = index
    pill:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    pill:SetScript("OnClick", function(self, mouse)
        emit(mouse == "RightButton" and "back" or "group", self.index)
    end)
    view.pills[index] = pill
    return pill
end

local function bobMark(item, phase)
    local M = view.MARK
    item.mark:SetPoint("CENTER", item.label, "RIGHT", M.gap, M.bob * phase)
    item.markGlow:SetAlpha(item.markAlpha * M.glow * (0.5 + 0.5 * phase))
end

local function makeHomeItem(index)
    local item = CreateFrame("Button", nil, view.homeList)
    item:SetSize(view.ITEM_W, view.ITEM_STEP)
    item.label = glowText(item, view.FONT_MEDIUM, view.ITEM_SIZE)
    placeLeft(item.label, item, 0, view.ITEM_STEP / 2 - view.TEXT_LIFT)
    local M = view.MARK
    item.mark = item:CreateTexture(nil, "ARTWORK")
    item.mark:SetTexture(view.TEXTURES .. M.file)
    item.mark:SetSize(M.size, M.size)
    item.markGlow = item:CreateTexture(nil, "OVERLAY")
    item.markGlow:SetTexture(view.TEXTURES .. M.file)
    item.markGlow:SetBlendMode("ADD")
    item.markGlow:SetAllPoints(item.mark)
    item.markAlpha = 1
    bobMark(item, 0)
    item.index = index
    item:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    item:SetScript("OnEnter", function(self)
        if view.pointerMoved() then
            emit("homeHover", self.index)
        end
    end)
    item:SetScript("OnClick", function(self, mouse)
        emit(mouse == "RightButton" and "back" or "homeClick", self.index)
    end)
    view.homeItems[index] = item
    return item
end

function view.buildHome(canvas)
    local home = CreateFrame("Frame", nil, canvas)
    home:SetSize(view.WIDTH, view.HEIGHT)
    place(home, canvas, 0, 0)
    view.home = home
    view.homeShade = image(canvas, "BACKGROUND", P.main, P.main.shade, -6)
    stretchAcross(view.homeShade, view.HOME_SHADE_Y, view.HOME_SHADE_H)
    view.homeBand = image(home, "BACKGROUND", P.main, P.main.band, -1)
    stretchAcross(view.homeBand, view.BAND_Y, view.BAND_H)
    view.homeTitle = glowText(home, view.FONT_CAPS, view.HOME_TITLE_SIZE, "CENTER")
    setGlowText(view.homeTitle, "XIV FOREVER")
    colorGlow(view.homeTitle, view.CREAM, view.AMBER)
    placeCenter(view.homeTitle, home, view.WIDTH / 2, view.HOME_TITLE_Y)
    view.homeHelpIcon = image(home, "ARTWORK", P.main, P.main.help)
    view.homeHelpIcon:SetSize(view.HOME_HELP_ICON, view.HOME_HELP_ICON)
    view.homeHelp = glowText(home, view.FONT_BODY, view.HOME_HELP_SIZE)
    colorGlow(view.homeHelp, view.CREAM, view.AMBER, 0.92)
    local list = CreateFrame("Frame", nil, home)
    list:SetSize(view.WIDTH, view.HEIGHT)
    place(list, home, 0, 0)
    list:SetFrameLevel(home:GetFrameLevel() + 1)
    view.homeList = list
    view.homeGlow = image(list, "BACKGROUND", P.main, P.main.glow)
    view.homeCursor = image(list, "OVERLAY", P.cursor, P.cursor.rect, 7)
    view.homeCursor:SetSize(view.HOME_CURSOR_W, view.HOME_CURSOR_H)
    home:Hide()
end

local function dividerColumn(parent, rgb)
    local column = {}
    for index = 1, 3 do
        local texture = parent:CreateTexture(nil, "ARTWORK")
        texture:SetColorTexture(1, 1, 1, 1)
        column[index] = texture
    end
    local full = CreateColor(rgb[1], rgb[2], rgb[3], 1)
    local clear = CreateColor(rgb[1], rgb[2], rgb[3], 0)
    column[1]:SetGradient("VERTICAL", full, clear)
    column[2]:SetVertexColor(rgb[1], rgb[2], rgb[3], 1)
    column[3]:SetGradient("VERTICAL", clear, full)
    return column
end

local function layoutDivider(x)
    local fade = view.DIVIDER_FADE
    local middle = view.DIVIDER_BOTTOM - view.DIVIDER_TOP - 2 * fade
    for index, column in ipairs(view.divider) do
        local left = x + (index - 1) * view.U
        place(column[1], view.canvas, left, view.DIVIDER_TOP)
        column[1]:SetSize(view.U, fade)
        place(column[2], view.canvas, left, view.DIVIDER_TOP + fade)
        column[2]:SetSize(view.U, middle)
        place(column[3], view.canvas, left, view.DIVIDER_BOTTOM - fade)
        column[3]:SetSize(view.U, fade)
    end
end

local function flashTiles()
    for index, button in ipairs(view.tiles) do
        local on = index == view.hoverTile or (view.columnFocus and index == view.columnCurrent)
        button.tile.flash:SetAlpha(on and view.TILE_FLASH or 0)
    end
end

local function makeTile(index, icon)
    local button = CreateFrame("Button", nil, view.page)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button.index = index
    button.band = image(button, "BACKGROUND", P.list, P.list.gold)
    button.tile = xiv.Window.tile(button, icon)
    xiv.Window.layoutTile(button.tile, button, 0, 0, view.U)
    button.name = text(button, view.FONT_MEDIUM, view.TILE_NAME_SIZE, view.MUTED)
    placeLeft(button.name, button, view.TILE_SIZE + view.TILE_NAME_GAP, view.TILE_SIZE / 2)
    button:SetScript("OnEnter", function(self)
        view.hoverTile = self.index
        flashTiles()
    end)
    button:SetScript("OnLeave", function(self)
        if view.hoverTile == self.index then
            view.hoverTile = nil
            flashTiles()
        end
    end)
    button:SetScript("OnClick", function(self, mouse)
        emit(mouse == "RightButton" and "back" or "tile", self.index)
    end)
    view.tiles[index] = button
    return button
end

local function makeButton(parent, index, label, action, width)
    local W = xiv.Window
    local button = CreateFrame("Button", nil, parent)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetSize(width, view.BUTTON_H)
    button.art = W.button(button, "ARTWORK", 0)
    W.layoutSlices(button.art, button, 0, 0, width, view.BUTTON_H, view.BUTTON_UNIT)
    button.glow = W.button(button, "ARTWORK", 1)
    W.layoutSlices(button.glow, button, 0, 0, width, view.BUTTON_H, view.BUTTON_UNIT)
    W.blendSlices(button.glow, "ADD")
    W.tintSlices(button.glow, 1, 1, 1, view.BUTTON_FOCUS)
    W.showSlices(button.glow, false)
    button.label = text(button, view.FONT_MEDIUM, view.BUTTON_SIZE, view.TEXT, "CENTER")
    button.label:SetText(label)
    placeCenter(button.label, button, width / 2, view.BUTTON_TEXT_Y)
    button.index = index
    button.x = 0
    button.y = 0
    button:SetScript("OnEnter", function(self)
        if view.pointerMoved() then
            emit(action .. "Hover", self.index)
        end
    end)
    button:SetScript("OnClick", function(self, mouse)
        emit(mouse == "RightButton" and "back" or action, self.index)
    end)
    return button
end

local function placeButton(button, parent, x, y)
    button.x = x
    button.y = y
    place(button, parent, x, y)
end

local function showButton(button, enabled, focused)
    local W = xiv.Window
    if enabled then
        W.tintSlices(button.art, 1, 1, 1, 1)
        color(button.label, view.TEXT)
    else
        local dim = view.BUTTON_OFF[1]
        W.tintSlices(button.art, dim, dim, dim, view.BUTTON_OFF[2])
        color(button.label, view.BUTTON_OFF_TEXT)
    end
    W.showSlices(button.glow, enabled and focused)
end

local function titleFont(label, size)
    if xiv.loadFont(view.FONT_TITLE) then
        label:SetFont(view.FONT_TITLE, size, "")
        return
    end
    label:SetFont(view.FONT_MEDIUM, size * view.TITLE_FALLBACK, "")
end

local function titleText(parent, size)
    local label = parent:CreateFontString(nil, "OVERLAY")
    titleFont(label, size)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
    label:SetTextColor(view.TITLE_COLOR[1], view.TITLE_COLOR[2], view.TITLE_COLOR[3])
    label:SetShadowColor(0.02, 0.02, 0.02, 0.9)
    label:SetShadowOffset(view.U, -view.U)
    return label
end

local function placeBaseline(label, parent, x, base, size)
    label:ClearAllPoints()
    label:SetPoint("BOTTOMLEFT", parent, "TOPLEFT", x, -(base + view.TITLE_DESCENT * size))
end

xiv.loadFont(view.FONT_TITLE)
xiv.watchFonts(function(path)
    if path == view.FONT_TITLE and view.windowTitle then
        titleFont(view.windowTitle, view.TITLE_SIZE)
        titleFont(view.stage.caption, view.STAGE_TITLE_SIZE)
    end
end)

local function buildWindow(page)
    local W = xiv.Window
    view.frame = W.frame(page, "BACKGROUND", -6)
    W.layoutFrame(view.frame, view.canvas, view.WINDOW_X, view.WINDOW_Y, view.WINDOW_W, view.WINDOW_H, view.U)

    view.windowTitle = titleText(page, view.TITLE_SIZE)
    placeBaseline(view.windowTitle, view.canvas, view.TITLE_X, view.TITLE_BASE, view.TITLE_SIZE)
    view.windowTitle:SetText(view.TITLE)

    view.headerLine = W.line(page, "BORDER")
    W.layoutLine(view.headerLine, view.canvas, view.WINDOW_X + view.HEADER_LINE_X, view.HEADER_LINE_Y,
        view.WINDOW_W - 2 * view.HEADER_LINE_X, view.U)

    local close = CreateFrame("Button", nil, page)
    close:SetSize(view.CLOSE_SIZE, view.CLOSE_SIZE)
    place(close, view.canvas, view.CLOSE_X, view.CLOSE_Y)
    close:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    close.art = W.close(close, "ARTWORK")
    close.art:SetAllPoints(close)
    close.glow = W.close(close, "OVERLAY")
    close.glow:SetAllPoints(close)
    close.glow:SetBlendMode("ADD")
    close.glow:SetAlpha(view.CLOSE_GLOW)
    close.glow:Hide()
    close:SetScript("OnEnter", function(self)
        self.glow:Show()
    end)
    close:SetScript("OnLeave", function(self)
        self.glow:Hide()
    end)
    close:SetScript("OnClick", function(_, mouse)
        emit(mouse == "RightButton" and "back" or "closeWindow")
    end)
    view.closeButton = close

    view.divider = { dividerColumn(page, view.DIVIDER_COLORS[1]), dividerColumn(page, view.DIVIDER_COLORS[2]) }

    local floating = CreateFrame("Frame", nil, page)
    floating:SetAllPoints(page)
    floating:SetFrameLevel(page:GetFrameLevel() + view.LABEL_LEVEL)
    view.columnBackdrop = W.backdrop(floating, "OVERLAY", 1)
    W.tintSlices(view.columnBackdrop, 0, 0, 0, view.COLUMN_LABEL_ALPHA)
    view.columnLabel = floating:CreateFontString(nil, "OVERLAY")
    view.columnLabel:SetDrawLayer("OVERLAY", 2)
    view.columnLabel:SetFont(view.FONT_BODY, view.COLUMN_LABEL_SIZE, "")
    view.columnLabel:SetTextColor(view.CREAM[1], view.CREAM[2], view.CREAM[3])
    view.columnLabel:SetShadowColor(0.05, 0.05, 0.06, 0.9)
    view.columnLabel:SetShadowOffset(1, -1)
    view.columnLabel:SetWordWrap(false)

    view.footerLine = W.line(page, "BORDER")
    for index, label in ipairs(view.BUTTONS) do
        view.buttons[index] = makeButton(page, index, label, "button", view.BUTTON_W)
    end
    view.help = text(page, view.FONT_BODY, view.HELP_SIZE, view.BODY, "CENTER")

    view.hintBar = nineSlice(view.canvas, "BACKGROUND", P.frame, view.HINT_BAR_EDGE, -5)
    layoutNine(view.hintBar, view.canvas, view.WINDOW_X + view.HINT_BAR_SIDE, view.HINT_BAR_Y,
        view.WINDOW_W - 2 * view.HINT_BAR_SIDE, view.HINT_BAR_H)
    local tint = view.HINT_BAR_TINT
    tintNine(view.hintBar, tint[1], tint[2], tint[3], tint[4])
end

local function buildPanel(page)
    local panel = CreateFrame("Frame", nil, page)
    panel.inset = xiv.Window.inset(panel, "BACKGROUND")
    view.panel = panel
    view.detailTitle = paragraph(panel, view.FONT_MEDIUM, view.DETAIL_TITLE_SIZE, view.TEXT, 4)
    view.detailRule = threeSlice(panel, "ARTWORK", P.line, P.line.rect, P.line.cap)
    view.detailText = paragraph(panel, view.FONT_BODY, view.DETAIL_SIZE, view.BODY, view.DETAIL_SPACING)
    view.detailValues = {}
    for index = 1, view.DETAIL_ROWS do
        local name = paragraph(panel, view.FONT_MEDIUM, view.DETAIL_SIZE, view.GOLD, 6)
        local body = paragraph(panel, view.FONT_BODY, view.DETAIL_SIZE, view.BODY, 6)
        view.detailValues[index] = { name = name, body = body }
    end
    view.detailNote = paragraph(panel, view.FONT_BODY, view.DETAIL_NOTE_SIZE, view.MUTED, 6)
    local stage = CreateFrame("Frame", nil, panel)
    stage:SetClipsChildren(true)
    stage.shade = stage:CreateTexture(nil, "BACKGROUND")
    stage.shade:SetAllPoints(stage)
    stage.shade:SetColorTexture(view.SHADE[1], view.SHADE[2], view.SHADE[3], view.STAGE_SHADE)
    stage.caption = titleText(panel, view.STAGE_TITLE_SIZE)
    stage.caption:SetText(view.STAGE_TITLE)
    stage:Hide()
    stage.caption:Hide()
    view.stage = stage
end

local function makeCursor(parent)
    local layer = CreateFrame("Frame", nil, parent)
    layer:SetAllPoints(parent)
    layer:SetFrameLevel(parent:GetFrameLevel() + view.CURSOR_LEVEL)
    local cursor = image(layer, "OVERLAY", P.cursor, P.cursor.rect, 7)
    cursor:SetSize(view.CURSOR_W, view.CURSOR_H)
    return cursor
end

local function buildAsk(page)
    local blocker = CreateFrame("Button", nil, page)
    blocker:SetAllPoints(page)
    blocker:SetFrameLevel(page:GetFrameLevel() + view.ASK_LEVEL)
    blocker:RegisterForClicks("RightButtonUp")
    blocker:SetScript("OnClick", function()
        emit("back")
    end)
    blocker:Hide()
    local ask = CreateFrame("Frame", nil, blocker)
    ask:SetFrameLevel(blocker:GetFrameLevel() + 1)
    ask:EnableMouse(true)
    ask.frame = xiv.Window.frame(ask, "BACKGROUND")
    ask.text = paragraph(ask, view.FONT_BODY, view.ASK_TEXT_SIZE, view.TEXT, 8)
    ask.text:SetJustifyH("CENTER")
    ask.text:SetWidth(view.ASK_W - 2 * view.ASK_SIDE)
    ask.buttons = { makeButton(ask, 1, tr("Yes"), "ask", view.ASK_BUTTON_W), makeButton(ask, 2, tr("No"), "ask", view.ASK_BUTTON_W) }
    ask.cursor = makeCursor(ask)
    ask.blocker = blocker
    view.ask = ask
end

local function layoutPanel()
    local panel = view.panel
    local width = view.panelWidth
    local height = view.LIST_BOTTOM - view.listTop
    local inner = width - 2 * view.PANEL_PAD
    place(panel, view.canvas, view.panelLeft, view.listTop)
    panel:SetSize(width, height)
    xiv.Window.layoutInset(panel.inset, panel, 0, 0, width, height, view.U)
    view.detailTitle:SetWidth(inner)
    view.detailText:SetWidth(inner)
    for _, line in ipairs(view.detailValues) do
        line.body:SetWidth(inner - 190)
    end
    view.detailNote:SetWidth(inner)

    local stageTop = height - view.PANEL_PAD - view.STAGE_H
    view.detailEnd = height - view.PANEL_PAD
    view.detailEndStaged = stageTop - view.STAGE_CAPTION - view.STAGE_TITLE_SIZE - view.DETAIL_CLEAR
    place(view.stage, panel, view.PANEL_PAD, stageTop)
    view.stage:SetSize(inner, view.STAGE_H)
    placeBaseline(view.stage.caption, panel, view.PANEL_PAD, stageTop - view.STAGE_CAPTION, view.STAGE_TITLE_SIZE)
end

function view.layoutWindow(style)
    local look = view.COLUMN_STYLES[style]
    local divider = view.DIVIDER_X
    if style == "names" then
        divider = view.TILE_X + view.TILE_SIZE + view.TILE_NAME_GAP + view.nameWidth + view.DIVIDER_NAMES_GAP
    end
    view.columnStyle = style
    view.dividerX = divider
    view.listLeft = divider + view.LIST_GAP
    view.controlLeft = view.LABEL_X + view.LABEL_GAP + look.room
    view.controlWidth = look.control
    view.listRight = view.listLeft + view.controlLeft + view.controlWidth + view.CONTROL_END
    view.panelLeft = view.listRight + view.PANEL_GAP
    view.panelWidth = view.PANEL_RIGHT - view.panelLeft
    view.listTop = view.listTop or view.LIST_TOP_TABS
    layoutDivider(divider)

    local lineLeft = divider + view.FOOTER_LINE_INSET
    xiv.Window.layoutLine(view.footerLine, view.canvas, lineLeft, view.FOOTER_LINE_Y, view.BUTTON_RIGHT - lineLeft, view.U)
    local close = view.BUTTON_RIGHT - view.BUTTON_W
    local apply = close - view.BUTTON_GAP - view.BUTTON_W
    local default = divider + view.DEFAULT_INSET
    placeButton(view.buttons[1], view.canvas, default, view.BUTTON_Y)
    placeButton(view.buttons[2], view.canvas, apply, view.BUTTON_Y)
    placeButton(view.buttons[3], view.canvas, close, view.BUTTON_Y)
    view.helpLeft = default + view.BUTTON_W + view.HELP_MARGIN
    view.helpRight = apply - view.HELP_MARGIN

    view.highlight:SetSize(view.listRight - view.listLeft, view.ROW)
    layoutPanel()
end

function view.build(header)
    if view.canvas then
        return view.canvas
    end
    view.style = xiv.Pad.style()
    local canvas = CreateFrame("Frame", "XIVForeverMenuCanvas", header)
    canvas:SetSize(view.WIDTH, view.HEIGHT)
    canvas:SetPoint("CENTER", UIParent, "CENTER")
    canvas:EnableMouse(true)
    canvas:EnableMouseWheel(true)
    canvas:SetScript("OnMouseWheel", function(self, delta)
        view.sliding = nil
        local left = self:GetRect()
        local x = GetCursorPosition() / self:GetEffectiveScale() - left
        emit("wheel", delta, x < view.listLeft)
    end)
    view.canvas = canvas
    view.shade = canvas:CreateTexture(nil, "BACKGROUND", nil, -8)
    view.shade:SetPoint("TOPLEFT", UIParent, "TOPLEFT")
    view.shade:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT")
    view.shade:SetColorTexture(view.SHADE[1], view.SHADE[2], view.SHADE[3], 1)
    view.topBand = shadeBand(canvas, true)
    view.bottomBand = shadeBand(canvas, false)
    view.footerRule = threeSlice(canvas, "ARTWORK", P.line, P.line.rect, P.line.cap)
    layoutThree(view.footerRule, canvas, view.LEFT, view.FOOTER_RULE_Y, view.RIGHT - view.LEFT, 8)
    view.buildHome(canvas)

    local page = CreateFrame("Frame", nil, canvas)
    page:SetSize(view.WIDTH, view.HEIGHT)
    place(page, canvas, 0, 0)
    view.page = page
    buildWindow(page)
    view.tabLeft = makeGlyph(page)
    view.tabRight = makeGlyph(page)
    view.highlight = image(page, "BORDER", P.list, P.list.gold)
    view.highlight:Hide()
    for index = 1, view.ROW_FRAMES do
        view.rows[index] = makeRow(page, index)
    end
    view.cursor = makeCursor(page)
    view.cursor:Hide()
    view.scrollTrack = page:CreateTexture(nil, "ARTWORK")
    view.scrollTrack:SetColorTexture(1, 1, 1, 0.08)
    view.scrollThumb = xiv.Window.thumb(page)
    buildPanel(page)

    view.footerLeft = {}
    for index = 1, 6 do
        view.footerLeft[index] = makeHint(canvas)
    end
    view.footerRight = {}
    for index = 1, 4 do
        view.footerRight[index] = makeHint(canvas)
    end
    view.picker = makePicker(page, "XIVForeverMenuPicker")
    buildAsk(page)
    view.buildStrip(header)
    view.buildMover(header)
    view.layoutWindow("icons")
    view.setScreen("page")
    return canvas
end

view.MOVER_EDGE = 2
view.MOVER_FILL = 0.12
view.MOVER_LEVEL = 10

function view.buildMover(header)
    local mover = CreateFrame("Frame", "XIVForeverMenuMover", header)
    mover:SetFrameStrata("DIALOG")
    local fill = mover:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints()
    fill:SetColorTexture(view.GOLD[1], view.GOLD[2], view.GOLD[3], view.MOVER_FILL)
    mover.edges = xiv.TargetBar.newEdges(mover, "BORDER")
    for _, edge in pairs(mover.edges) do
        edge:SetVertexColor(view.GOLD[1], view.GOLD[2], view.GOLD[3])
    end
    mover:EnableMouse(true)
    mover:SetScript("OnMouseDown", function()
        xiv.Menu.placeDrag(true)
    end)
    mover:SetScript("OnMouseUp", function()
        xiv.Menu.placeDrag(false)
    end)
    mover:SetScript("OnUpdate", function()
        xiv.Menu.placeDragged()
    end)
    mover:Hide()
    view.mover = mover
end

function view.showMover(frame)
    local mover = view.mover
    if not frame then
        mover:Hide()
        return
    end
    mover:ClearAllPoints()
    mover:SetAllPoints(frame)
    mover:SetFrameLevel(frame:GetFrameLevel() + view.MOVER_LEVEL)
    xiv.TargetBar.fitEdges(mover.edges, mover, xiv.Layout.line(view.MOVER_EDGE, xiv.Layout.pixels(mover)))
    mover:Show()
end

function view.buildStrip(header)
    local strip = CreateFrame("Frame", "XIVForeverMenuStrip", header)
    strip:SetSize(view.STRIP_WIDTH, view.STRIP_HEIGHT)
    strip:SetPoint("TOP", UIParent, "TOP", 0, -view.STRIP_TOP)
    strip.frame = nineSlice(strip, "BACKGROUND", P.frame, 16)
    layoutNine(strip.frame, strip, 0, 0, view.STRIP_WIDTH, view.STRIP_HEIGHT)
    tintNine(strip.frame, 0.72, 0.72, 0.74, 0.95)
    strip.glow = nineSlice(strip, "BORDER", P.input, 16)
    layoutNine(strip.glow, strip, -10, -10, view.STRIP_WIDTH + 20, view.STRIP_HEIGHT + 20)
    showNine(strip.glow, false)
    strip.section = text(strip, view.FONT_CAPS, 20 * xiv.CAPS_GROW, view.GOLD)
    place(strip.section, strip, 36, 18)
    strip.label = text(strip, view.FONT_MEDIUM, 30, view.TEXT)
    strip.label:SetWidth(view.STRIP_CONTROL_X - 36 - 24)
    placeLeft(strip.label, strip, 36, 64)
    strip.was = text(strip, view.FONT_BODY, 22, view.MUTED)
    placeLeft(strip.was, strip, view.STRIP_CONTROL_X + view.STRIP_CONTROL_W + 28, 52)
    strip.control = makeControl(strip)
    strip.rule = threeSlice(strip, "ARTWORK", P.line, P.line.rect, P.line.cap)
    layoutThree(strip.rule, strip, 24, 98, view.STRIP_WIDTH - 48, 8)
    strip.hints = {}
    for index = 1, 6 do
        strip.hints[index] = makeHint(strip)
    end
    strip:Hide()
    view.strip = strip
    view.stripPicker = makePicker(strip, "XIVForeverMenuStripPicker")
end

local function pixelsPerUnit()
    local size = rawget(_G, "GetPhysicalScreenSize")
    if type(size) ~= "function" then
        return 1
    end
    local _, height = size()
    local effective = view.canvas:GetEffectiveScale()
    if type(height) ~= "number" or type(effective) ~= "number" or height <= 0 or effective <= 0 then
        return 1
    end
    return effective * height / 768
end

function view.fit()
    local width = UIParent:GetWidth()
    local height = UIParent:GetHeight()
    local scale = math.min(width / view.WIDTH, height / view.HEIGHT, 1 / view.U)
    if scale <= 0 then
        scale = 1
    end
    view.canvas:SetScale(scale)
    view.strip:SetScale(scale)
    local pixel = pixelsPerUnit()
    view.shadow = math.max(1, math.floor(1.5 * pixel + 0.5)) / pixel
    for _, label in ipairs(view.labels) do
        label:SetShadowOffset(view.shadow, -view.shadow)
    end
end

function view.setStyle(style)
    view.style = style or "Letters"
end

function view.listTopFor(count)
    if count > 1 then
        return view.LIST_TOP_TABS
    end
    return view.LIST_TOP_PLAIN
end

local function measureTabs(tabs, size)
    local total = 0
    for index, tab in ipairs(tabs) do
        local button = view.tabs[index] or makeTab(index)
        if button.size ~= size then
            button.size = size
            button.label:SetFont(view.FONT_MEDIUM, size, "")
        end
        button.label:SetText(tab.label)
        local width = button.label:GetStringWidth()
        if width <= 0 then
            view.tabsUnmeasured = true
        end
        button.need = width + view.TAB_EDGE_LEFT + view.TAB_EDGE_RIGHT + 2 * view.TAB_PAD
        total = total + button.need
    end
    return total
end

function view.renderTabs(tabs, current)
    local count = #tabs
    view.tabList = tabs
    view.tabCurrent = current
    local top = view.listTopFor(count)
    if top ~= view.listTop then
        view.listTop = top
        layoutPanel()
    end
    for _, button in ipairs(view.tabs) do
        button:Hide()
    end
    if count < 2 then
        hideGlyph(view.tabLeft)
        hideGlyph(view.tabRight)
        return
    end

    local x = view.listLeft + view.TABS_INSET
    local room = view.PANEL_RIGHT - view.TAB_END - x + view.TAB_OVERLAP * (count - 1)
    local need = measureTabs(tabs, view.TAB_SIZE)
    if need > room then
        local edges = count * (view.TAB_EDGE_LEFT + view.TAB_EDGE_RIGHT + 2 * view.TAB_PAD)
        local size = math.floor(view.TAB_SIZE * (room - edges) / (need - edges))
        need = measureTabs(tabs, math.max(view.TAB_MIN_SIZE, size))
    end
    local slack = 0
    for index = 1, count do
        slack = slack + math.max(0, view.TAB_W - view.tabs[index].need)
    end
    local keep = 1
    if need >= room then
        keep = 0
    elseif need + slack > room then
        keep = (room - need) / slack
    end

    local cy = view.TABS_Y + view.TAB_H / 2
    local left = setGlyph(view.tabLeft, "PADLSHOULDER", view.GLYPH)
    placeGlyph(view.tabLeft, view.canvas, x - 24 - left, cy)
    for index, tab in ipairs(tabs) do
        local button = view.tabs[index]
        local width = button.need + math.max(0, view.TAB_W - button.need) * keep
        local on = tab.index == current
        place(button, view.canvas, x, view.TABS_Y)
        button:SetSize(width, view.TAB_H)
        layoutThree(button.normal, button, 0, 0, width, view.TAB_H)
        layoutThree(button.selected, button, 0, 0, width, view.TAB_H)
        placeCenter(button.label, button, (width + view.TAB_EDGE_LEFT - view.TAB_EDGE_RIGHT) / 2, view.TAB_H / 2)
        button.tab = tab.index
        showThree(button.normal, not on)
        showThree(button.selected, on)
        button:Show()
        x = x + width - view.TAB_OVERLAP
    end
    setGlyph(view.tabRight, "PADRSHOULDER", view.GLYPH)
    placeGlyph(view.tabRight, view.canvas, x + 30, cy)
end

function view.setScreen(name)
    local home = name == "home"
    view.screen = name
    stop("screen")
    stop("homeFade")
    view.home:SetAlpha(1)
    view.page:SetAlpha(1)
    view.homeList:SetAlpha(1)
    view.home:SetShown(home)
    view.homeShade:SetShown(home)
    view.page:SetShown(not home)
    view.topBand:SetShown(home)
    view.bottomBand:SetShown(home)
    showThree(view.footerRule, home)
    showNine(view.hintBar, not home)
    view.shade:SetAlpha(home and view.HOME_SHADE or view.WINDOW_SHADE)
end

function view.fadeScreen()
    local frame = view.screen == "home" and view.home or view.page
    animate("screen", 0, 1, view.FADE_IN, function(value)
        frame:SetAlpha(value)
    end)
end

local function homeLeft(count)
    return view.WIDTH / 2 - ((count - 1) * view.PILL_STEP + view.PILL_W) / 2
end

local function gap(width)
    return view.POKE.reach * width * (1 - view.poking)
end

local function homeRowY(index)
    return view.BAND_Y + view.ITEM_DROP + (index - view.homeOffset) * view.ITEM_STEP
end

local function positionHomeCursor()
    view.homeCursor:ClearAllPoints()
    view.homeCursor:SetPoint("RIGHT", view.homeList, "TOPLEFT", view.homeX - 6 - gap(view.HOME_CURSOR_W), -(homeRowY(view.homeSelected) + 2))
end

local function placeHomeGlow()
    place(view.homeGlow, view.homeList, view.homeX - view.ITEM_GLOW_PAD, homeRowY(view.homeSelected) - view.ITEM_GLOW_H / 2)
    positionHomeCursor()
end

local function layoutHomeList(offset)
    view.homeOffset = offset
    local top = view.HOME_HELP_Y + view.HOME_HELP_ICON
    for index, item in ipairs(view.homeItems) do
        local cy = homeRowY(index)
        place(item, view.homeList, view.homeX, cy - view.ITEM_STEP / 2)
        item:SetAlpha(cy >= top and 1 or 0)
        item:EnableMouse(cy >= top)
    end
    placeHomeGlow()
end

function view.renderHome(home, jump)
    local count = #home.groups
    local left = homeLeft(count)
    for index, group in ipairs(home.groups) do
        local pill = view.pills[index] or makePill(index)
        local on = index == home.group
        local cy = view.BAND_Y - (on and view.PILL_RISE or 0)
        place(pill, view.home, left + (index - 1) * view.PILL_STEP, cy - view.PILL_H / 2)
        showThree(pill.blue, not on)
        showThree(pill.gold, on)
        setGlowText(pill.label, group.label)
        if on then
            colorGlow(pill.label, view.CREAM, view.AMBER)
        else
            colorGlow(pill.label, view.PILL_TEXT, view.PILL_GLOW)
        end
        pill:Show()
    end
    for index = count + 1, #view.pills do
        view.pills[index]:Hide()
    end
    local helpX = left + view.HOME_HELP_X
    placeCenter(view.homeHelpIcon, view.home, helpX, view.HOME_HELP_Y)
    setGlowText(view.homeHelp, home.help or "")
    placeLeft(view.homeHelp, view.home, helpX + view.HOME_HELP_ICON / 2 + 12, view.HOME_HELP_Y - view.TEXT_LIFT)
    local groupChanged = view.homeGroup ~= home.group
    view.homeGroup = home.group
    view.homeX = left + (home.group - 1) * view.PILL_STEP + view.ITEM_X
    local width = 0
    for index, entry in ipairs(home.items) do
        local item = view.homeItems[index] or makeHomeItem(index)
        local past = index < home.anchor and index ~= home.item
        setGlowText(item.label, entry.label)
        if entry.disabled then
            colorGlow(item.label, view.ITEM_OFF, view.ITEM_OFF_GLOW, past and view.ITEM_PAST_ALPHA or 1)
        elseif past then
            colorGlow(item.label, view.ITEM_PAST, view.ITEM_PAST_GLOW, view.ITEM_PAST_ALPHA)
        else
            colorGlow(item.label, view.CREAM, view.AMBER)
        end
        if index == home.item then
            width = item.label:GetStringWidth()
        end
        item.markAlpha = past and view.ITEM_PAST_ALPHA or 1
        item.mark:SetAlpha(item.markAlpha)
        item.mark:SetShown(entry.mark)
        item.markGlow:SetShown(entry.mark)
        item:Show()
    end
    for index = #home.items + 1, #view.homeItems do
        view.homeItems[index]:Hide()
    end
    view.homeSelected = home.item
    view.homeGlow:SetSize(width + view.ITEM_GLOW_PAD * 2, view.ITEM_GLOW_H)

    local from = view.homeOffset
    if jump or groupChanged or not from then
        stop("homeList")
        layoutHomeList(home.anchor)
    elseif from ~= home.anchor then
        animate("homeList", from, home.anchor, view.GLIDE, layoutHomeList)
    else
        placeHomeGlow()
    end
    if groupChanged and not jump then
        animate("homeFade", 0, 1, view.FADE_IN, function(value)
            view.homeList:SetAlpha(value)
        end)
    end
end

local function positionCursor()
    local x, cy = view.pointX, view.pointY
    if not x then
        if not view.highlightY then
            return
        end
        x, cy = view.listLeft + 6, view.highlightY + view.ROW / 2 + 3
    end
    view.cursor:ClearAllPoints()
    view.cursor:SetPoint("RIGHT", view.canvas, "TOPLEFT", x - gap(view.CURSOR_W), -cy)
end

function view.pointAt(x, cy)
    view.pointX = x
    view.pointY = cy
    view.cursor:Show()
    positionCursor()
end

function view.pointRows()
    view.pointX = nil
    view.cursor:SetShown(view.highlightY ~= nil)
    positionCursor()
end

function view.hideCursor()
    view.cursor:Hide()
end

local function setHighlightY(y)
    view.highlightY = y
    place(view.highlight, view.canvas, view.listLeft, y)
    positionCursor()
end

function view.moveHighlight(index, jump)
    if not index then
        stop("highlight")
        view.highlight:Hide()
        view.highlightIndex = nil
        view.highlightY = nil
        return
    end
    local target = view.rows[index].top
    local from = view.highlightY
    view.highlight:Show()
    if not jump and from and view.highlightIndex and from ~= target and math.abs(target - from) <= view.ROW * 4 then
        animate("highlight", from, target, view.GLIDE, setHighlightY)
    elseif from ~= target or jump then
        stop("highlight")
        setHighlightY(target)
    end
    view.highlightIndex = index
end

function view.rowHeight(item)
    if item.section then
        return view.HEAD_ROW
    end
    return view.ROW
end

local function renderHeading(row, item, width)
    row:SetAlpha(1)
    row.bar:Hide()
    row.back:Hide()
    row.forward:Hide()
    row.section:SetText(xiv.capitals(item.section))
    placeLeft(row.section, row, 20, view.HEAD_TEXT)
    row.section:Show()
    local start = 20 + row.section:GetStringWidth() + view.HEAD_RULE_GAP
    layoutThree(row.rule, row, start, view.HEAD_TEXT - 4, width - start - 20, 8)
    showThree(row.rule, true)
end

local function renderStep(row, item)
    local cy = view.ROW / 2
    local entry = item.entry
    row:SetAlpha(1)
    row.number:SetText(entry.index)
    placeRight(row.number, row, view.STEP_NUMBER, cy - view.TEXT_LIFT)
    row.number:Show()
    xiv.JobIcons.paint(row.icon, entry.icon)
    xiv.JobIcons.desaturate(row.icon, item.off ~= nil)
    placeCenter(row.icon, row, view.STEP_ICON, cy)
    xiv.JobIcons.show(row.icon, true)
    fitLabel(row.label, entry.label, view.STEP_FIELDS - view.STEP_NAME - view.STEP_GAP)
    color(row.label, item.off and view.MUTED or view.TEXT)
    placeLeft(row.label, row, view.STEP_NAME, cy)
    row.label:Show()
    layoutStep(row.control, row, item, cy)
    row.bar:Hide()
    row.back:Hide()
    row.forward:Hide()
end

local function renderSetting(row, item)
    local cy = view.ROW / 2
    row:SetAlpha(item.off and view.OFF_ALPHA or 1)
    color(row.label, view.TEXT)
    local room = view.controlLeft - view.LABEL_X - view.LABEL_GAP
    local tag = item.was and tr("was %1", item.was) or item.login
    if tag then
        row.was:SetText(tag)
        color(row.was, item.was and view.MUTED or view.GOLD)
        placeRight(row.was, row, view.controlLeft - view.LABEL_GAP, cy)
        row.was:Show()
        room = room - row.was:GetStringWidth() - view.LABEL_GAP
    end
    fitLabel(row.label, item.entry.label, math.max(80, room))
    placeLeft(row.label, row, view.LABEL_X, cy)
    row.label:Show()
    if item.changed then
        placeCenter(row.dot, row, view.DOT_X, cy)
        row.dot:Show()
    end
    layoutControl(row.control, row, item, view.controlLeft, cy, view.controlWidth)
    row.bar:SetShown(item.entry.kind == "range")
    row.back:SetShown(row.control.prev:IsShown())
    row.forward:SetShown(row.control.next:IsShown())
end

function view.renderRows(items, jump)
    local selected = nil
    local width = view.listRight - view.listLeft
    local y = view.listTop
    for index, row in ipairs(view.rows) do
        local item = items[index]
        row.section:Hide()
        showThree(row.rule, false)
        row.label:Hide()
        row.was:Hide()
        row.dot:Hide()
        row.number:Hide()
        xiv.JobIcons.show(row.icon, false)
        hideControl(row.control)
        local step = item ~= nil and item.entry ~= nil and item.entry.kind == "step"
        row.fields[1]:SetShown(step)
        row.fields[2]:SetShown(step)
        if not item then
            row:Hide()
        else
            local height = view.rowHeight(item)
            place(row, view.canvas, view.listLeft, y)
            row:SetSize(width, height)
            row.top = y
            row.heading = item.section ~= nil
            row:Show()
            if item.section then
                renderHeading(row, item, width)
            else
                if step then
                    renderStep(row, item)
                else
                    renderSetting(row, item)
                end
                if item.selected then
                    selected = index
                    view.selectedTop = y
                end
            end
            y = y + height
        end
    end
    view.moveHighlight(selected, jump)
end

function view.renderScroll(first, shown, total)
    local top = view.listTop
    local height = view.LIST_BOTTOM - top
    local x = view.listRight + view.SCROLL_GAP
    place(view.scrollTrack, view.canvas, x - 2, top)
    view.scrollTrack:SetSize(4, height)
    view.scrollTrack:SetShown(total > shown)
    xiv.Window.layoutThumb(view.scrollThumb, view.canvas, x - 5, top, 10, height, shown / total,
        (first - 1) / math.max(1, total - shown), 48)
end

function view.renderSample(sample)
    local stage = view.stage
    local frame, zoom = nil, 1
    if sample then
        frame, zoom = sample(stage)
    end
    if view.sampleFrame and view.sampleFrame ~= frame then
        view.sampleFrame:Hide()
    end
    view.sampleFrame = frame
    stage:SetShown(frame ~= nil)
    stage.caption:SetShown(frame ~= nil)
    if not frame then
        return
    end
    frame:Show()
    if zoom > 1 then
        stage.caption:SetText(view.STAGE_TITLE .. "  " .. zoom .. "X")
    else
        stage.caption:SetText(view.STAGE_TITLE)
    end
end

local function sizeDetail(size)
    if view.detailSize == size then
        return
    end
    view.detailSize = size
    view.detailText:SetFont(view.FONT_BODY, size, "")
    for _, line in ipairs(view.detailValues) do
        line.body:SetFont(view.FONT_BODY, size, "")
    end
    view.detailNote:SetFont(view.FONT_BODY, size - view.DETAIL_SIZE + view.DETAIL_NOTE_SIZE, "")
end

local function fitWords(label, text, size, room)
    label:SetFont(view.FONT_MEDIUM, size, "")
    label:SetWidth(0)
    local widest = 0
    for word in string.gmatch(text, "%S+") do
        label:SetText(word)
        widest = math.max(widest, label:GetStringWidth())
    end
    if widest > room - 1 then
        label:SetFont(view.FONT_MEDIUM, math.floor(size * (room - 1) / widest), "")
    end
    label:SetWidth(room)
    label:SetText(text)
end

local function stackDetail(detail, top, brief)
    local panel = view.panel
    local x = view.PANEL_PAD
    local y = top
    if detail.text then
        place(view.detailText, panel, x, y)
        y = y + view.detailText:GetStringHeight() + 24
    end
    for index, line in ipairs(view.detailValues) do
        local value = detail.values[index]
        if value then
            local described = not brief or value.current
            line.body:SetShown(described)
            local room = described and view.DETAIL_NAME_W or view.panelWidth - 2 * view.PANEL_PAD
            fitWords(line.name, value.label, view.detailSize, room)
            place(line.name, panel, x, y)
            place(line.body, panel, x + 190, y)
            local height = line.name:GetStringHeight()
            if described then
                height = math.max(height, line.body:GetStringHeight())
            end
            y = y + height + 18
        end
    end
    place(view.detailNote, panel, x, y)
    return y + view.detailNote:GetStringHeight()
end

function view.renderDetail(detail)
    local panel = view.panel
    if not detail then
        panel:Hide()
        return
    end
    panel:Show()
    local x = view.PANEL_PAD
    local inner = view.panelWidth - 2 * view.PANEL_PAD
    view.detailTitle:SetText(detail.title)
    place(view.detailTitle, panel, x, view.DETAIL_TITLE_Y)
    local top = view.DETAIL_TITLE_Y + view.detailTitle:GetStringHeight() + view.DETAIL_RULE_GAP
    layoutThree(view.detailRule, panel, x, top, inner, 8)
    top = top + 32

    view.detailText:SetShown(detail.text ~= nil)
    view.detailText:SetText(detail.text or "")
    for index, line in ipairs(view.detailValues) do
        local value = detail.values[index]
        line.name:SetShown(value ~= nil)
        line.body:SetShown(value ~= nil)
        if value then
            color(line.name, value.current and view.BRIGHT or view.GOLD)
            line.body:SetText(value.text)
        end
    end
    view.detailNote:SetText(detail.note or "")
    view.renderSample(detail.sample)

    local limit = view.stage:IsShown() and view.detailEndStaged or view.detailEnd
    local brief = false
    local size = view.DETAIL_SIZE
    sizeDetail(size)
    local bottom = stackDetail(detail, top, brief)
    while bottom > limit do
        if size > view.DETAIL_MIN then
            size = size - 1
        elseif not brief and #detail.values > 1 and bottom > limit + view.DETAIL_CLEAR then
            brief = true
            size = view.DETAIL_SIZE
        else
            break
        end
        sizeDetail(size)
        bottom = stackDetail(detail, top, brief)
    end
end

function view.renderFooter(left, right)
    local from, to, cy = view.LEFT, view.RIGHT, view.FOOTER_Y
    if view.screen == "page" then
        from, to = view.WINDOW_X + view.HINT_INSET, view.WINDOW_X + view.WINDOW_W - view.HINT_INSET
        cy = view.HINT_BAR_Y + view.HINT_BAR_H / 2
    end
    left, right = left or {}, right or {}
    local strips = { { slots = view.footerLeft, hints = left }, { slots = view.footerRight, hints = right } }
    local gap, size = fitHints(strips, to - from, view.GLYPH, view.HINT_GAP)
    renderHints(view.footerLeft, left, view.canvas, from, cy, false, view.GLYPH, gap, size)
    renderHints(view.footerRight, right, view.canvas, to, cy, true, view.GLYPH, gap, size)
end

local function layoutTiles(sections, current, focus)
    local names = view.columnStyle == "names"
    local right = view.dividerX - 16 * view.U
    for index, button in ipairs(view.tiles) do
        local on = index == current
        place(button, view.canvas, view.TILE_X, view.TILE_TOP + (index - 1) * view.TILE_STEP)
        if names then
            button:SetSize(right - view.TILE_X, view.TILE_SIZE)
            place(button.band, button, -4 * view.U, view.U)
            button.band:SetSize(right - view.TILE_X + 4 * view.U, view.TILE_STEP - 2 * view.U)
            button.band:SetAlpha(focus and 1 or view.TILE_BAND)
        else
            button:SetSize(view.TILE_SIZE, view.TILE_SIZE)
        end
        button.band:SetShown(names and on)
        button.name:SetShown(names)
        color(button.name, on and view.TEXT or view.MUTED)
        button.tile.glow:SetShown(on)
        button:SetShown(index <= #sections)
    end
end

local function renderColumnLabel(label, current)
    local name = view.columnLabel
    local backdrop = view.columnBackdrop
    name:SetText(label)
    local cap = view.AXIS_CAP * view.COLUMN_LABEL_SIZE
    local cx = view.TILE_X + view.TILE_SIZE / 2
    local base = view.TILE_TOP + (current - 1) * view.TILE_STEP - view.COLUMN_LABEL_RISE * cap
    placeCenter(name, view.canvas, cx, base - cap / 2 - view.TEXT_LIFT)

    local inner = cap * (1 + view.COLUMN_LABEL_ABOVE + view.COLUMN_LABEL_BELOW)
    local height = inner * 4 / 3
    local pad = (height - inner) / 2
    local width = name:GetStringWidth() + 2 * view.COLUMN_LABEL_PAD * cap + 2 * pad
    xiv.Window.layoutSlices(backdrop, view.canvas, cx - width / 2, base - cap - view.COLUMN_LABEL_ABOVE * cap - pad, width,
        height, height / 24)
end

function view.renderColumn(sections, current, focus, style)
    for index, section in ipairs(sections) do
        local button = view.tiles[index] or makeTile(index, section.icon)
        button.name:SetText(section.short)
    end
    local width = 0
    if style == "names" then
        for index = 1, #sections do
            width = math.max(width, view.tiles[index].name:GetStringWidth())
        end
    end
    if style ~= view.columnStyle or width ~= view.nameWidth then
        view.nameWidth = width
        view.layoutWindow(style)
    end

    layoutTiles(sections, current, focus)
    view.columnFocus = focus
    view.columnCurrent = current
    flashTiles()

    local floating = focus and style == "icons"
    view.columnLabel:SetShown(floating)
    xiv.Window.showSlices(view.columnBackdrop, floating)
    if floating then
        renderColumnLabel(sections[current].label, current)
    end
    if focus then
        local cy = view.TILE_TOP + (current - 1) * view.TILE_STEP + view.TILE_SIZE / 2 + 3
        view.pointAt(view.TILE_X + 2.5 * view.U + 4, cy)
    end
end

function view.renderButtons(applyOn, focus)
    for index, button in ipairs(view.buttons) do
        showButton(button, index ~= view.BUTTON_APPLY or applyOn, index == focus)
    end
    if focus then
        local button = view.buttons[focus]
        view.pointAt(button.x + 6, button.y + view.BUTTON_H / 2 + 3)
    end
end

function view.renderHelp(value)
    local help = view.help
    local room = view.helpRight - view.helpLeft
    local first, rest = value:match("^(.-)\n+(.*)$")
    help:SetFont(view.FONT_BODY, view.HELP_SIZE, "")
    help:SetWordWrap(false)
    help:SetWidth(0)
    help:SetText(first or value)
    if help:GetStringWidth() > room then
        help:SetFont(view.FONT_BODY, view.HELP_SMALL, "")
        if help:GetStringWidth() > room * view.HELP_LINES then
            help:SetText("")
            rest = value
        else
            help:SetWordWrap(true)
            help:SetSpacing(view.HELP_SPACING)
        end
    end
    help:SetWidth(room)
    local cy = view.BUTTON_Y + view.BUTTON_BASELINE - view.AXIS_CAP / 2 * view.HELP_SIZE - view.TEXT_LIFT
    placeCenter(help, view.canvas, (view.helpLeft + view.helpRight) / 2, cy)
    return rest
end

local function positionAskCursor()
    local ask = view.ask
    ask.cursor:ClearAllPoints()
    ask.cursor:SetPoint("RIGHT", ask, "TOPLEFT", ask.cursorX - gap(view.CURSOR_W), -ask.cursorY)
end

function view.renderAsk(question)
    local ask = view.ask
    if not question then
        ask.blocker:Hide()
        return
    end
    ask.text:SetText(question.text)
    local height = view.ASK_TOP + ask.text:GetStringHeight() + view.ASK_GAP + view.BUTTON_H + view.ASK_BOTTOM
    ask:SetSize(view.ASK_W, height)
    place(ask, view.canvas, view.WINDOW_X + (view.WINDOW_W - view.ASK_W) / 2, view.WINDOW_Y + (view.WINDOW_H - height) / 2)
    xiv.Window.layoutFrame(ask.frame, ask, 0, 0, view.ASK_W, height, view.U)
    place(ask.text, ask, view.ASK_SIDE, view.ASK_TOP)

    local left = (view.ASK_W - 2 * view.ASK_BUTTON_W - view.ASK_BUTTON_GAP) / 2
    local top = height - view.ASK_BOTTOM - view.BUTTON_H
    for index, button in ipairs(ask.buttons) do
        placeButton(button, ask, left + (index - 1) * (view.ASK_BUTTON_W + view.ASK_BUTTON_GAP), top)
        showButton(button, true, index == question.focus)
    end
    local focused = ask.buttons[question.focus]
    ask.cursorX = focused.x + 6
    ask.cursorY = top + view.BUTTON_H / 2 + 3
    positionAskCursor()
    ask.blocker:Show()
end

local function positionPickCursor(picker)
    if not picker.cursorY then
        return
    end
    picker.cursor:ClearAllPoints()
    picker.cursor:SetPoint("RIGHT", picker, "TOPLEFT", 10 - gap(view.PICK_CURSOR_W), -(picker.cursorY + view.PICK_ROW_H / 2 + 3))
end

local function pickerWidth(frame, picker, width)
    local label = frame.rows[1].label
    label:SetWidth(0)
    local widest = 0
    for _, item in ipairs(picker.items) do
        label:SetText(item.label)
        local mark = markWidth(item)
        local indent = mark > 0 and mark + view.SWATCH_GAP or 0
        widest = math.max(widest, label:GetStringWidth() + indent)
    end
    return math.max(width, widest + view.PICK_TEXT_ROOM)
end

function view.renderPicker(which, picker, x, y, width, flipAt, up)
    local frame = which == "strip" and view.stripPicker or view.picker
    local other = which == "strip" and view.picker or view.stripPicker
    other:Hide()
    if not picker then
        frame:Hide()
        return
    end
    if not picker.width then
        picker.width = pickerWidth(frame, picker, width)
    end
    width = picker.width
    local count = math.min(view.PICK_VISIBLE, #picker.items)
    local height = count * view.PICK_ROW_H + 24
    frame:SetSize(width, height)
    layoutNine(frame.frame, frame, 0, 0, width, height)
    local top = y
    if up then
        top = y - height
    elseif flipAt and y + height > flipAt then
        top = y - 48 - 12 - height
    end
    place(frame, frame:GetParent(), x, top)
    frame.cursorY = nil
    frame.highlight:Hide()
    frame.cursor:Hide()
    xiv.Window.layoutThumb(frame.thumb, frame, width - 16, 12, 6, count * view.PICK_ROW_H, count / #picker.items,
        (picker.first - 1) / math.max(1, #picker.items - count))
    for index, row in ipairs(frame.rows) do
        local item = picker.items[picker.first + index - 1]
        if index <= count and item then
            row:SetSize(width - 24, view.PICK_ROW_H)
            row.label:SetWidth(width - view.PICK_TEXT_ROOM)
            placeCenter(row.dot, row, width - 50, view.PICK_ROW_H / 2)
            row.label:SetText(item.label)
            color(row.label, item.dim and view.MUTED or view.TEXT)
            xiv.JobIcons.desaturate(row.icon, item.dim == true)
            local mark = markWidth(item)
            local indent = mark > 0 and mark + view.SWATCH_GAP or 0
            placeLeft(row.label, row, 22 + indent, view.PICK_ROW_H / 2 - view.TEXT_LIFT)
            showMark(row, item, row, 22 + mark / 2, view.PICK_ROW_H / 2)
            row.dot:SetShown(item.current)
            if picker.first + index - 1 == picker.index then
                frame.cursorY = 12 + (index - 1) * view.PICK_ROW_H
                place(frame.highlight, frame, 12, frame.cursorY)
                frame.highlight:SetSize(width - 24, view.PICK_ROW_H)
                frame.highlight:Show()
                frame.cursor:Show()
                positionPickCursor(frame)
            end
            row:Show()
        else
            row:Hide()
        end
    end
    frame:Show()
end

function view.renderStrip(strip)
    local frame = view.strip
    local room = view.STRIP_CONTROL_X - 36 - 24
    frame.section:SetWidth(0)
    frame.section:SetText(xiv.capitals(strip.section or ""))
    if frame.section:GetStringWidth() > room then
        frame.section:SetText(xiv.capitals(strip.short or ""))
    end
    frame.section:SetWidth(room)
    frame.label:SetText(strip.label or "")
    if strip.item then
        layoutControl(frame.control, frame, strip.item, view.STRIP_CONTROL_X, 52, view.STRIP_CONTROL_W)
    else
        hideControl(frame.control)
    end
    frame.was:SetText(strip.was or "")
    showNine(frame.glow, strip.focused and true or false)
    local hints = strip.hints or {}
    local gap, size = fitHints({ { slots = frame.hints, hints = hints } }, view.STRIP_WIDTH - 2 * view.STRIP_INSET,
        view.STRIP_GLYPH, view.STRIP_GAP)
    renderHints(frame.hints, hints, frame, view.STRIP_WIDTH - view.STRIP_INSET, 128, true, view.STRIP_GLYPH, gap, size)
end

function view.showCanvas(shown, instant)
    local canvas = view.canvas
    if not canvas then
        return
    end
    if not shown then
        stop("canvas")
        canvas:SetAlpha(1)
        canvas:Hide()
        return
    end
    canvas:Show()
    if instant then
        stop("canvas")
        canvas:SetAlpha(1)
        return
    end
    animate("canvas", 0, 1, view.FADE_IN, function(value)
        canvas:SetAlpha(value)
    end)
end

function view.fadeOut(done)
    local canvas = view.canvas
    local strip = view.strip
    stop("strip")
    animate("canvas", 1, 0, view.FADE_OUT, function(value)
        canvas:SetAlpha(value)
        strip:SetAlpha(value)
    end, function()
        canvas:Hide()
        canvas:SetAlpha(1)
        strip:Hide()
        strip:SetAlpha(1)
        if done then
            done()
        end
    end)
end

local function slideStrip(value)
    local strip = view.strip
    local inset = view.STRIP_TOP - (1 - value) * view.SLIDE_DISTANCE
    strip:SetAlpha(value)
    strip:ClearAllPoints()
    if view.stripBottom then
        strip:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, inset)
    else
        strip:SetPoint("TOP", UIParent, "TOP", 0, -inset)
    end
end

function view.showStrip(shown, bottom)
    local strip = view.strip
    if not strip then
        return
    end
    if not shown then
        stop("strip")
        view.stripPicker:Hide()
        strip:Hide()
        return
    end
    view.stripBottom = bottom and true or false
    strip:Show()
    animate("strip", 0, 1, view.SLIDE, slideStrip)
end

function view.stripSide(bottom)
    if view.stripBottom == bottom or not view.strip:IsShown() then
        return
    end
    view.stripBottom = bottom
    animate("strip", 0, 1, view.SLIDE, slideStrip)
end

function view.stripBox(bottom)
    local k = view.strip:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local width, height = view.STRIP_WIDTH * k, view.STRIP_HEIGHT * k
    local base = view.STRIP_TOP * k
    if not bottom then
        base = UIParent:GetHeight() - base - height
    end
    return (UIParent:GetWidth() - width) / 2, base, width, height
end

function view.poke(now)
    local P = view.POKE
    local t = now % P.period
    if t < P.rise then
        return t / P.rise
    end
    return math.max(0, 1 - (t - P.rise) / P.fall)
end

local function bobMarks(now)
    local phase = math.sin(now * 2 * math.pi / view.MARK.period)
    for _, item in ipairs(view.homeItems) do
        if item.mark:IsShown() then
            bobMark(item, phase)
        end
    end
end

local function trackPointer()
    view.priorX, view.priorY = view.pointerX, view.pointerY
    view.pointerX, view.pointerY = GetCursorPosition()
    if view.pointerX == view.priorX and view.pointerY == view.priorY then
        return
    end

    if view.sliding then
        emit("slide", view.sliding.index, barFraction(view.sliding))
        return
    end

    local index = view.hoverRow
    if index and index ~= view.highlightIndex and not view.rows[index].heading then
        emit("hover", index)
    end
end

function view.update()
    local now = GetTime()
    trackPointer()
    local finished = {}
    for name, anim in pairs(view.anims) do
        local t = 1
        if anim.duration > 0 then
            t = math.min(1, math.max(0, (now - anim.start) / anim.duration))
        end
        local eased = 1 - (1 - t) * (1 - t) * (1 - t)
        anim.apply(anim.from + (anim.to - anim.from) * eased)
        if t >= 1 then
            finished[#finished + 1] = name
        end
    end
    for _, name in ipairs(finished) do
        local anim = view.anims[name]
        view.anims[name] = nil
        if anim and anim.done then
            anim.done()
        end
    end
    view.poking = view.poke(now)
    if view.tabsUnmeasured then
        view.tabsUnmeasured = false
        view.renderTabs(view.tabList, view.tabCurrent)
    end
    if view.cursor and view.cursor:IsShown() then
        positionCursor()
    end
    if view.ask and view.ask.blocker:IsShown() then
        positionAskCursor()
    end
    if view.home and view.home:IsShown() and view.homeX then
        positionHomeCursor()
        bobMarks(now)
    end
    if view.picker and view.picker:IsShown() then
        positionPickCursor(view.picker)
    end
    if view.stripPicker and view.stripPicker:IsShown() then
        positionPickCursor(view.stripPicker)
    end
    if view.strip and view.strip:IsShown() and view.strip.glow.pieces[1]:IsShown() then
        tintNine(view.strip.glow, 1, 0.86, 0.55, 0.8 + 0.2 * math.sin(now * 2 * math.pi / view.PULSE_PERIOD))
    end
end

view.draw = {
    image = image, text = text, place = place, placeCenter = placeCenter, placeLeft = placeLeft,
    threeSlice = threeSlice, layoutThree = layoutThree, showThree = showThree,
    verticalThree = verticalThree, layoutVertical = layoutVertical, showVertical = showVertical,
    nineSlice = nineSlice, layoutNine = layoutNine, showNine = showNine, tintNine = tintNine,
    makeGlyph = makeGlyph, setGlyph = setGlyph, placeGlyph = placeGlyph, hideGlyph = hideGlyph,
}
