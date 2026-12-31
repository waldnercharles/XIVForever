local _, xiv = ...

local slot = {}
xiv.ItemSlot = slot

slot.CELL = 44
slot.PITCH = 46
slot.ICON = 40
slot.ICON_X = 2
slot.ICON_Y = 3
slot.TILE = 48
slot.TILE_X = 4
slot.TILE_Y = 3
slot.CROP = 0.06
slot.GLOW = 72
slot.FAR = 500
slot.BLOCK = 5
slot.BLOCK_ROWS = 7
slot.BLOCK_GAP = 4
slot.LIFT = 0.16
slot.LIT = { 250 / 255, 249 / 255, 239 / 255, 0.28 }
slot.COUNT = { size = 12, x = -0.3, y = -1, most = 9999, layer = 5,
    rings = { { key = "shade", r = 1, a = 0.5, dirs = { { 1, -1 }, { 0, -1 }, { 1, 0 } } },
        { key = "shade", r = 1, a = 0.2, dirs = { { -1, 0 }, { 0, 1 }, { 1.5, -2 }, { 2, -1 } } } },
    palette = { core = { 1, 1, 1 }, shade = { 0, 0, 0 } } }
slot.ROW = { frame = "RowFrame", mask = "RowMask", tile = 1.2, x = 0.1, y = 0.075, art = 0.75,
    blend = { { -1, -1 }, { 1, 1 }, { 1, -1 }, { -1, 1 } } }
slot.TOOL_OFF = 0.55
slot.QUEST = { 1, 0.79, 0.2 }
slot.UPGRADE = { x = -5.5, y = 5, layer = 4 }
slot.FRESH = { low = 0.15, high = 0.6, time = 0.9 }
slot.HIDDEN = { "Count", "IconBorder", "Highlight", "BagIndicator", "EmptyBagIcon", "NewItemTexture", "BattlepayItemTexture",
    "flash", "SlotHighlightTexture", "AnimIcon" }

slot.skins = {}
slot.totals = {}
slot.fade = UIParent.SetAlpha

local W = xiv.Window

local function onTile(texture, button, scale)
    texture:SetPoint("TOPLEFT", button, "TOPLEFT", -slot.TILE_X * scale, slot.TILE_Y * scale)
    texture:SetSize(slot.TILE * scale, slot.TILE * scale)
    return texture
end

local function art(button, layer, rect, sublevel, scale)
    local F, view = xiv.CrossbarView.FRAME, xiv.CrossbarView
    local texture = button:CreateTexture(nil, layer, nil, sublevel)
    texture:SetTexture(view.TEXTURES .. F.file)
    texture:SetTexCoord(rect[1] / F.w, rect[2] / F.w, rect[3] / F.h, rect[4] / F.h)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
    return onTile(texture, button, scale)
end

local function wash(button, layer, mask, color, alpha)
    local texture = button:CreateTexture(nil, layer, nil, 3)
    texture:SetColorTexture(color[1], color[2], color[3], alpha)
    texture:SetAllPoints(button)
    texture:AddMaskTexture(mask)
    return texture
end

local function pulse(texture)
    local F = slot.FRESH
    local group = texture:CreateAnimationGroup()
    group:SetLooping("BOUNCE")
    local fade = group:CreateAnimation("Alpha")
    fade:SetFromAlpha(F.low)
    fade:SetToAlpha(F.high)
    fade:SetDuration(F.time)
    fade:SetSmoothing("IN_OUT")
    return group
end

local function blankMask(button)
    local mask = button:CreateMaskTexture()
    mask:SetTexture(xiv.CrossbarView.MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetSize(1, 1)
    mask:SetPoint("BOTTOMRIGHT", button, "TOPLEFT", -slot.FAR, slot.FAR)
    return mask
end

function slot.parkKeys(frame, keys)
    for _, key in ipairs(keys) do
        if frame[key] then
            xiv.park(frame[key], xiv.hiddenParent)
        end
    end
end

function slot.hideGameArt(button)
    slot.parkKeys(button, slot.HIDDEN)

    local mask = blankMask(button)
    for _, getter in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture", "GetHighlightTexture" }) do
        local texture = button[getter](button)
        if texture then
            texture:AddMaskTexture(mask)
        end
    end
end

local function fitRegions(button, icon, mask)
    icon:ClearAllPoints()
    icon:SetAllPoints(button)
    icon:AddMaskTexture(mask)

    for _, key in ipairs({ "searchOverlay", "ItemContextOverlay" }) do
        local overlay = button[key]
        if overlay then
            overlay:AddMaskTexture(mask)
        end
    end

    if button.IconQuestTexture then
        button.IconQuestTexture:ClearAllPoints()
        button.IconQuestTexture:SetAllPoints(button)
    end

    if button.Cooldown then
        button.Cooldown:SetAllPoints(button)
        button.Cooldown:SetSwipeTexture(xiv.CrossbarView.SWIPE)
        button.Cooldown:SetDrawBling(false)
    end
end

local function newFrame(button, scale)
    local F = xiv.CrossbarView.FRAME
    local mask = button:CreateMaskTexture()
    local parts = {
        mask = mask,
        frame = art(button, "ARTWORK", F.frame, -8, scale),
        lit = wash(button, "HIGHLIGHT", mask, slot.LIT, slot.LIT[4]),
        focus = art(button, "HIGHLIGHT", F.glow, 4, scale),
    }
    mask:SetTexture(xiv.CrossbarView.MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(parts.frame)
    parts.focus:ClearAllPoints()
    parts.focus:SetPoint("CENTER", button, "CENTER", 0, slot.ICON * 0.01 * scale)
    parts.focus:SetSize(slot.GLOW * scale, slot.GLOW * scale)
    return parts
end

function slot.newRowIcon(button, icon)
    local R, path = slot.ROW, xiv.MEDIA .. "Textures\\Window\\"
    local art = { icon = icon, layers = { icon }, shift = 0, mask = button:CreateMaskTexture(), frame = button:CreateTexture(nil, "ARTWORK", nil, 1) }
    art.mask:SetTexture(path .. R.mask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE", "TRILINEAR")
    art.frame:SetTexture(path .. R.frame, nil, nil, "TRILINEAR")
    art.frame:SetTexCoord(0, R.art, 0, R.art)
    for index = 2, #R.blend do
        art.layers[index] = button:CreateTexture(nil, "BORDER", nil, index)
        art.layers[index]:SetAllPoints(icon)
        art.layers[index]:SetAlpha(1 / index)
    end
    for _, layer in ipairs(art.layers) do
        layer:AddMaskTexture(art.mask)
    end
    return art
end

function slot.placeRowIcon(art, button, y, size, x)
    local R, p = slot.ROW, xiv.Layout.pixels(button)
    local edge, top = xiv.Layout.snap(size, p), xiv.Layout.snap(y, p)
    art.icon:ClearAllPoints()
    art.icon:SetPoint("TOPLEFT", button, "TOPLEFT", xiv.Layout.snap(x or 0, p), -top)
    art.icon:SetSize(edge, edge)
    art.shift = (1 - 2 * slot.CROP) / (4 * edge * p)
    for _, part in ipairs({ art.mask, art.frame }) do
        part:ClearAllPoints()
        part:SetPoint("TOPLEFT", art.icon, "TOPLEFT", -R.x * edge, R.y * edge)
        part:SetSize(R.tile * edge, R.tile * edge)
    end
end

function slot.showRowIcon(art, shown)
    for _, layer in ipairs(art.layers) do
        layer:SetShown(shown)
    end
    art.frame:SetShown(shown)
end

function slot.paintRowIcon(art, texture)
    local crop = slot.CROP
    local red, green, blue = art.icon:GetVertexColor()
    for index, layer in ipairs(art.layers) do
        local x, y = slot.ROW.blend[index][1] * art.shift, slot.ROW.blend[index][2] * art.shift
        layer:SetTexture(texture)
        layer:SetTexCoord(crop + x, 1 - crop + x, crop + y, 1 - crop + y)
        layer:SetVertexColor(red, green, blue)
        layer:SetDesaturated(art.icon:IsDesaturated())
    end
end

function slot.newArrow(button, icon, size)
    local U, J, k = slot.UPGRADE, xiv.Journal, size / slot.ICON
    local rect, scale = J.PARTS.upgrade, J.TEXEL * k
    local arrow = button:CreateTexture(nil, "OVERLAY", nil, U.layer)
    arrow:SetTexture(J.ART)
    J.coords(arrow, rect, false, 0, 0)
    arrow:SetSize((rect[2] - rect[1]) * scale, (rect[4] - rect[3]) * scale)
    arrow:SetPoint("TOPLEFT", icon, "TOPLEFT", U.x * k, U.y * k)
    arrow:Hide()
    return arrow
end

function slot.dress(button, face, place, icon)
    local skin = slot.skins[button]
    if skin then
        return skin
    end

    button:SetSize(slot.ICON, slot.ICON)
    slot.hideGameArt(button)

    local parts = newFrame(button, 1)
    skin = {
        face = face,
        place = place,
        bag = nil,
        id = nil,
        item = nil,
        count = nil,
        icon = icon or button.icon,
        mask = parts.mask,
        empty = W.item(button, "BACKGROUND", "empty"),
        frame = parts.frame,
        ring = onTile(W.item(button, "OVERLAY", "ring", 1), button, 1),
        fresh = art(button, "OVERLAY", xiv.CrossbarView.FRAME.flash, 2, 1),
        mark = wash(button, "OVERLAY", parts.mask, { 1, 1, 1 }, slot.LIFT),
        lit = parts.lit,
        focus = parts.focus,
    }

    skin.empty:SetPoint("TOPLEFT", button, "TOPLEFT", -slot.ICON_X, slot.ICON_Y)
    skin.empty:SetSize(slot.CELL, slot.CELL)
    skin.pulse = pulse(skin.fresh)
    skin.ring:Hide()
    skin.fresh:Hide()
    skin.mark:Hide()

    fitRegions(button, skin.icon, skin.mask)
    slot.skins[button] = skin
    return skin
end

function slot.dressTool(button, icon, size)
    for _, region in ipairs({ button:GetRegions() }) do
        if region ~= icon then
            region:SetAlpha(0)
        end
    end
    slot.hideGameArt(button)

    local parts = newFrame(button, size / slot.ICON)
    icon:ClearAllPoints()
    icon:SetPoint("CENTER", button, "CENTER")
    icon:SetSize(size, size)
    icon:AddMaskTexture(parts.mask)
    xiv.GameWindow.watchEnabled(button, function(enabled)
        local shade = enabled and 1 or slot.TOOL_OFF
        icon:SetVertexColor(shade, shade, shade)
    end)
end

function slot.locate(button, bag, id)
    local skin = slot.skins[button]
    skin.bag, skin.id = bag, id
end

function slot.item(button)
    local skin = slot.skins[button]
    return C_Container.GetContainerItemInfo(skin.bag, skin.id)
end

function slot.startsQuest(skin)
    local info = C_Container.GetContainerItemQuestInfo(skin.bag, skin.id)
    return info.questID ~= nil and not info.isActive
end

function slot.qualityColor(quality)
    if xiv.setting("itemQuality") and quality and quality >= Enum.ItemQuality.Uncommon then
        local color = ColorManager.GetColorDataForBagItemQuality(quality)
        return { xiv.Appearance.soften({ color.r, color.g, color.b }) }
    end
    return nil
end

local function edge(skin, item)
    if xiv.setting("itemQuest") then
        local quest = C_Container.GetContainerItemQuestInfo(skin.bag, skin.id)
        if quest.isQuestItem or quest.questID then
            return slot.QUEST
        end
    end
    return slot.qualityColor(item.quality)
end

function slot.flash(button, on)
    local skin = slot.skins[button]
    if on == skin.fresh:IsShown() then
        return
    end
    skin.fresh:SetShown(on)
    if on then
        skin.pulse:Play()
    else
        skin.pulse:Stop()
    end
end

function slot.paintNew(button)
    local skin = slot.skins[button]
    slot.flash(button, slot.item(button) ~= nil and xiv.setting("itemNew") and C_NewItems.IsNewItem(skin.bag, skin.id))
end

local function newCount(button)
    local C, glow = slot.COUNT, xiv.GlowText
    local count = glow.new(button, W.FONT, C.size, C.rings, xiv.Appearance.NUMBER)
    count.fs:SetDrawLayer("OVERLAY", C.layer)
    glow.justify(count, "RIGHT", "BOTTOM")
    glow.paint(count, C.palette)
    count.fs:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", C.x, C.y)
    return count
end

function slot.amount(count)
    if count > slot.COUNT.most then
        return math.floor(count / 1000) .. "k"
    end
    return tostring(count)
end

local function writeCount(button, skin, count, shown)
    if shown then
        skin.count = skin.count or newCount(button)
        xiv.GlowText.set(skin.count, slot.amount(count))
    end
    if skin.count then
        xiv.GlowText.show(skin.count, shown)
    end
end

function slot.number(button, count)
    writeCount(button, slot.skins[button], count, count ~= nil)
end

local function paintCount(button, skin, item)
    local count = slot.totals[button] or item and item.stackCount or 0
    writeCount(button, skin, count, count > 1 or item == nil and count > 0)
end

local function paintRing(skin, color)
    skin.ring:SetShown(color ~= nil)
    if color then
        skin.ring:SetVertexColor(color[1], color[2], color[3])
    end
end

local function paintFrame(skin, filled, color)
    skin.empty:SetShown(not filled)
    skin.frame:SetShown(filled)
    skin.lit:SetShown(filled)
    paintRing(skin, color)

    skin.icon:SetAlpha(filled and 1 or 0)
    if filled then
        local c = slot.CROP
        skin.icon:SetTexCoord(c, 1 - c, c, 1 - c)
    end
end

function slot.paintLoose(button, quality, count)
    local skin = slot.skins[button]
    paintFrame(skin, true, slot.qualityColor(quality))
    writeCount(button, skin, count, count > 1)
end

function slot.paintTile(button, color, alpha)
    local skin = slot.skins[button]
    paintFrame(skin, true, color)
    skin.icon:SetAlpha(alpha)
    skin.frame:SetAlpha(alpha)
end

function slot.paintUpgrade(button, link, only)
    local skin = slot.skins[button]
    local shown = xiv.GearScore.raises(link, only)
    if shown and not skin.upgrade then
        skin.upgrade = slot.newArrow(button, skin.icon, slot.ICON)
    end
    if skin.upgrade then
        skin.upgrade:SetShown(shown)
    end
end

function slot.paintEmpty(button)
    local skin = slot.skins[button]
    paintFrame(skin, false, nil)
    writeCount(button, skin, 0, false)
end

function slot.paint(button)
    local skin, item = slot.skins[button], slot.item(button)
    local filled = item ~= nil
    skin.item = item and item.itemID
    paintFrame(skin, filled, filled and edge(skin, item) or nil)
    slot.paintNew(button)
    slot.paintUpgrade(button, item and item.hyperlink)
    paintCount(button, skin, item)

    local quest = button.IconQuestTexture
    if quest and quest:IsShown() then
        quest:SetAlpha(filled and slot.startsQuest(skin) and 1 or 0)
    end
end

function slot.place(button, parent, x, y)
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", parent, "TOPLEFT", x + slot.ICON_X, -(y + slot.ICON_Y))
end

local function span(count)
    return count * slot.PITCH - (slot.PITCH - slot.CELL)
end

function slot.width(L)
    return 2 * L.margin + span(L.columns) + L.gap
end

function slot.depth(L, rows)
    return L.top + span(rows) + math.floor((rows - 1) / slot.BLOCK_ROWS) * slot.BLOCK_GAP
end

function slot.left(L, column)
    return L.margin + column * slot.PITCH + (column >= slot.BLOCK and L.gap or 0)
end

function slot.put(button, face, L, column, row)
    local y = L.top + row * slot.PITCH + math.floor(row / slot.BLOCK_ROWS) * slot.BLOCK_GAP
    slot.place(button, face, slot.left(L, column), y)
end

function slot.show(button, shown)
    slot.fade(button, shown and 1 or 0)
    button:EnableMouse(shown)
end

function slot.mark(button, shown)
    local skin = slot.skins[button]
    if skin then
        skin.mark:SetShown(shown)
    end
end
