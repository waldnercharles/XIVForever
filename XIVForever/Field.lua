local _, xiv = ...

local field = {}
xiv.Field = field

field.TEXT = { size = 12, drop = 0.75, color = { 1, 1, 1 }, hint = { 0.64, 0.63, 0.63 } }
field.LENS = { left = 6, w = 16, h = 16, gap = 3, shade = 1, middle = 15 / 32 }
field.CLEAR = { room = 22, icon = 10, right = 6, inset = 3 }
field.SEARCH = { width = 150, height = 20, y = 10 }
field.SLACK = 0.01
field.FACES = {
    ["AxisRegular.ttf"] = { rise = 0.88, cap = 0.768 },
    ["NotoSans-Medium.ttf"] = { rise = 0.785, cap = 0.524 },
    ["NotoSansSC-Medium.ttf"] = { rise = 0.801, cap = 0.506 },
    ["NotoSansTC-Medium.ttf"] = { rise = 0.801, cap = 0.506 },
    ["NotoSansKR-Medium.ttf"] = { rise = 0.801, cap = 0.506 },
}

local W = xiv.Window

local function round(value)
    return math.floor(value + 0.5)
end

function field.face(path)
    local face = field.FACES[string.match(path, "[^\\]+$")]
    assert(face)
    return face
end

function field.textTop(face, rows, height, drop)
    return round(height / 2 + drop - round(face.rise * rows) + face.cap * rows / 2) - 0.5
end

function field.plate(box, holder)
    local plate = { back = W.field(holder, "BACKGROUND", "field"), ring = W.field(holder, "BORDER", "fieldFocus") }
    local function focus(on)
        for _, piece in ipairs(plate.ring) do
            piece:SetShown(on)
        end
    end
    box:HookScript("OnEditFocusGained", function()
        focus(true)
    end)
    box:HookScript("OnEditFocusLost", function()
        focus(false)
    end)
    focus(false)
    return plate
end

local function drawPlate(f, x, y, width, height)
    local p = f.p
    local pad, cap = round(W.FIELD_PAD * p), round(W.FIELD_CAP * p)
    for _, art in ipairs({ f.plate.back, f.plate.ring }) do
        W.layoutInset(art, f.box, x - pad / p, y - pad / p, (width + 2 * pad) / p, (height + 2 * pad) / p, cap / (W.FIELD_CAP * p))
    end
end

local function drawText(f, x, y, width, height)
    local p, box, hint = f.p, f.box, f.hint
    local rows = round(field.TEXT.size * p)
    local top = field.textTop(field.face(W.FONT), rows, height, field.TEXT.drop * p)
    local left, right = round(f.left * p) - 0.5, round(f.right * p)
    box:SetTextInsets(x + left / p, box:GetWidth() - x - (width - right) / p, y + top / p, box:GetHeight() - y - (top + rows) / p)
    if hint then
        hint:ClearAllPoints()
        hint:SetPoint("TOPLEFT", box, "TOPLEFT", x + left / p, -(y + top / p))
        hint:SetSize((width - left - round(f.hintRight * p)) / p, rows / p)
    end
end

local function drawMark(f, mark, x, y, width, height)
    local p = f.p
    local w, h = round(mark.w * p), round(mark.h * p)
    local left = mark.left and round(mark.left * p) or width - round(mark.right * p) - w
    local top = round(height / 2 - mark.middle * h)
    local shift = mark.shift > 0 and math.max(1, round(mark.shift * p)) or 0
    mark.region:SetSize(w / p, h / p)
    mark.region:ClearAllPoints()
    mark.region:SetPoint("TOPLEFT", f.box, "TOPLEFT", x + (left + shift) / p, -(y + (top + shift) / p))
end

local function drawClear(f, x, y, width, height)
    local C, p, button = field.CLEAR, f.p, f.box.clearButton
    local icon = round(C.icon * p)
    local left, top = width - round(C.right * p) - icon, round((height - icon) / 2)
    button.Icon:SetSize(icon / p, icon / p)
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", f.box, "TOPLEFT", x + left / p - C.inset, -(y + top / p - C.inset))
end

local function draw(f)
    local p = f.p
    local x, y = (round(f.x) - f.x) / p, (f.y - round(f.y)) / p
    local width, height = round(f.width * p), round(f.height * p)
    drawPlate(f, x, y, width, height)
    drawText(f, x, y, width, height)
    for _, mark in ipairs(f.marks) do
        drawMark(f, mark, x, y, width, height)
    end
    if f.box.clearButton then
        drawClear(f, x, y, width, height)
    end
end

local function keepSize(f)
    local box = f.box
    if math.abs(box:GetWidth() - f.width) > field.SLACK or math.abs(box:GetHeight() - f.height) > field.SLACK then
        if xiv.GameWindow.free(box) then
            box:SetSize(f.width, f.height)
        end
        f.stale = true
    end
end

function field.settle(f)
    if f.width == 0 then
        return
    end
    keepSize(f)
    local left, top = f.box:GetLeft(), f.box:GetTop()
    if not left then
        return
    end
    local p = xiv.Layout.pixels(f.box)
    local x, y = left * p, top * p
    if f.stale or p ~= f.p or math.abs(x - f.x) > field.SLACK or math.abs(y - f.y) > field.SLACK then
        f.p, f.x, f.y, f.stale = p, x, y, false
        draw(f)
    end
end

function field.new(box, left, right, hint)
    local T = field.TEXT
    hint = hint or box.Instructions
    local f = { box = box, hint = hint, plate = field.plate(box, box), marks = {}, left = left, right = right, hintRight = right, width = 0, height = 0,
        p = 0, x = 0, y = 0, stale = true }
    W.font(box, T.size)
    box:SetTextColor(T.color[1], T.color[2], T.color[3])
    if hint then
        W.font(hint, T.size)
        hint:SetTextColor(T.hint[1], T.hint[2], T.hint[3])
    end

    local watch = CreateFrame("Frame", nil, box)
    watch:SetScript("OnUpdate", function()
        field.settle(f)
    end)
    return f
end

function field.pads(f, left, right)
    f.left, f.right, f.hintRight, f.stale = left, right, right, true
end

function field.mark(f, region, spec, shift)
    local mark = { region = region, w = spec.w, h = spec.h, left = spec.left, right = spec.right, middle = spec.middle or 0.5, shift = shift or 0 }
    f.marks[#f.marks + 1] = mark
    f.stale = true
    return mark
end

function field.search(box)
    local L, C = field.LENS, field.CLEAR
    for _, piece in ipairs({ box.Left, box.Middle, box.Right, box.searchIcon }) do
        piece:SetAlpha(0)
    end
    box.Instructions:SetText(SEARCH)

    local f = field.new(box, L.left + L.w + L.gap, C.room)
    f.hintRight = L.gap
    local shade, lens = W.item(box, "ARTWORK", "lens", -1), W.item(box, "ARTWORK", "lens")
    shade:SetVertexColor(0, 0, 0)
    field.mark(f, shade, L, L.shade)
    field.mark(f, lens, L)
    return f
end

function field.layout(f, width, height)
    f.width, f.height, f.stale = width, height, true
    field.settle(f)
end

function field.put(f, parent, x, y, width, height)
    local pad = W.FIELD_PAD
    f.box:ClearAllPoints()
    f.box:SetPoint("TOPLEFT", parent, "TOPLEFT", x + pad, -(y + pad))
    field.layout(f, width - 2 * pad, height - 2 * pad)
end

function field.seat(f, face, left, right)
    local S = field.SEARCH
    f.box:ClearAllPoints()
    f.box:SetPoint("TOPRIGHT", face, "TOPLEFT", right, -S.y)
    field.layout(f, math.min(S.width, right - left), S.height)
end
