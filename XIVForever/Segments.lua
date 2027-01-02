local _, xiv = ...

local segments = {}
xiv.Segments = segments

segments.HEIGHT = 30
segments.ART = { { name = "pillLeft", left = 16, right = 8 }, { name = "pillMiddle", left = 3, right = 3 }, { name = "pillRight", left = 8, right = 16 } }
segments.RING = { left = 2, top = 3, wide = 4, height = 35, cap = 8 }
segments.TEXT = { size = 12, middle = 14, pad = 20, on = { 1, 1, 1 }, off = { 0.8, 0.8, 0.8 } }
segments.LIT = 0.3

local W = xiv.Window

local function newArt(button, layer, shape, lit)
    local rect, edge, art = W.CRAFT[shape.name .. (lit and "On" or "")], W.TEXELS, { shape = shape }
    local first, last = rect[1] + shape.left * edge, rect[2] - shape.right * edge
    art.left = W.cut(button, layer, "Craft", W.CRAFT_W, W.CRAFT_H, { rect[1], first, rect[3], rect[4] })
    art.middle = W.cut(button, layer, "Craft", W.CRAFT_W, W.CRAFT_H, { first, last, rect[3], rect[4] })
    art.right = W.cut(button, layer, "Craft", W.CRAFT_W, W.CRAFT_H, { last, rect[2], rect[3], rect[4] })
    return art
end

local function newPart(button, shape)
    local part = { button = button, off = newArt(button, "ARTWORK", shape), on = newArt(button, "ARTWORK", shape, true),
        lit = newArt(button, "HIGHLIGHT", shape), label = W.text(button, "CENTER", segments.TEXT.size, segments.TEXT.off) }
    W.blendSlices(part.lit, "ADD")
    W.tintSlices(part.lit, 1, 1, 1, segments.LIT)
    return part
end

function segments.dress(face, buttons)
    local group = { face = face, ring = W.craftNine(face, "OVERLAY", "ring", segments.RING.cap), parts = {} }
    for index, button in ipairs(buttons) do
        local shape = index == 1 and 1 or index == #buttons and 3 or 2
        group.parts[index] = newPart(button, segments.ART[shape])
    end
    return group
end

function segments.new(face, clicks)
    local buttons = {}
    for index, click in ipairs(clicks) do
        buttons[index] = CreateFrame("Button", nil, face)
        buttons[index]:SetScript("OnClick", click)
    end
    return segments.dress(face, buttons)
end

function segments.light(part, on)
    W.showSlices(part.on, on)
    W.showSlices(part.off, not on)
    W.ink(part.label, on and segments.TEXT.on or segments.TEXT.off)
end

local function layoutArt(art, button, width)
    local shape, height = art.shape, segments.HEIGHT
    W.put(art.left, button, 0, 0, shape.left, height)
    W.put(art.middle, button, shape.left, 0, width - shape.left - shape.right, height)
    W.put(art.right, button, width - shape.right, 0, shape.right, height)
end

function segments.layout(group, x, y, widths)
    local R, left = segments.RING, x
    for index, part in ipairs(group.parts) do
        local width = widths[index]
        W.put(part.button, group.face, left, y, width, segments.HEIGHT)
        for _, art in ipairs({ part.off, part.on, part.lit }) do
            layoutArt(art, part.button, width)
        end
        part.label:SetPoint("CENTER", part.button, "TOPLEFT", width / 2, -segments.TEXT.middle)
        left = left + width
    end
    W.layoutInset(group.ring, group.face, x - R.left, y - R.top, left - x + R.wide, R.height, 1)
    return left
end

function segments.ring(group, index)
    local R, part = segments.RING, group.parts[index].button
    W.layoutInset(group.ring, part, -R.left, -R.top, part:GetWidth() + R.wide, R.height, 1)
end

function segments.textWidths(group, least)
    local widths = {}
    for index, part in ipairs(group.parts) do
        widths[index] = math.max(least, math.ceil(part.label:GetStringWidth()) + 2 * segments.TEXT.pad)
    end
    return widths
end
