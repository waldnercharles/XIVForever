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
slot.QUEST = { 1, 0.79, 0.2 }
slot.FRESH = { low = 0.15, high = 0.6, time = 0.9 }
slot.HIDDEN = { "Count", "IconBorder", "Highlight", "BagIndicator", "EmptyBagIcon", "NewItemTexture", "BattlepayItemTexture",
    "flash", "SlotHighlightTexture", "AnimIcon" }

slot.skins = {}
slot.totals = {}
slot.fade = UIParent.SetAlpha

local W = xiv.Window

local function onTile(texture, button)
    texture:SetPoint("TOPLEFT", button, "TOPLEFT", -slot.TILE_X, slot.TILE_Y)
    texture:SetSize(slot.TILE, slot.TILE)
    return texture
end

local function art(button, layer, rect, sublevel)
    local F, view = xiv.CrossbarView.FRAME, xiv.CrossbarView
    local texture = button:CreateTexture(nil, layer, nil, sublevel or 0)
    texture:SetTexture(view.TEXTURES .. F.file)
    texture:SetTexCoord(rect[1] / F.w, rect[2] / F.w, rect[3] / F.h, rect[4] / F.h)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
    return onTile(texture, button)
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

local function fitRegions(button, mask)
    button.icon:ClearAllPoints()
    button.icon:SetAllPoints(button)
    button.icon:AddMaskTexture(mask)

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

function slot.dress(button, face, place)
    local skin = slot.skins[button]
    if skin then
        return skin
    end

    local F = xiv.CrossbarView.FRAME
    button:SetSize(slot.ICON, slot.ICON)
    slot.hideGameArt(button)

    local mask = button:CreateMaskTexture()
    skin = {
        face = face,
        place = place,
        bag = nil,
        id = nil,
        item = nil,
        count = nil,
        mask = mask,
        empty = W.item(button, "BACKGROUND", "empty"),
        frame = art(button, "ARTWORK", F.frame, -8),
        ring = onTile(W.item(button, "OVERLAY", "ring", 1), button),
        fresh = art(button, "OVERLAY", F.flash, 2),
        mark = wash(button, "OVERLAY", mask, { 1, 1, 1 }, slot.LIFT),
        lit = wash(button, "HIGHLIGHT", mask, slot.LIT, slot.LIT[4]),
        focus = art(button, "HIGHLIGHT", F.glow, 4),
    }
    mask:SetTexture(xiv.CrossbarView.MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(skin.frame)

    skin.empty:SetPoint("TOPLEFT", button, "TOPLEFT", -slot.ICON_X, slot.ICON_Y)
    skin.empty:SetSize(slot.CELL, slot.CELL)
    skin.pulse = pulse(skin.fresh)
    skin.ring:Hide()
    skin.fresh:Hide()
    skin.mark:Hide()

    skin.focus:ClearAllPoints()
    skin.focus:SetPoint("CENTER", button, "CENTER", 0, slot.ICON * 0.01)
    skin.focus:SetSize(slot.GLOW, slot.GLOW)

    fitRegions(button, skin.mask)
    slot.skins[button] = skin
    return skin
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

local function qualityEdge(quality)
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
    return qualityEdge(item.quality)
end

local function paintFresh(skin, fresh)
    if fresh == skin.fresh:IsShown() then
        return
    end
    skin.fresh:SetShown(fresh)
    if fresh then
        skin.pulse:Play()
    else
        skin.pulse:Stop()
    end
end

function slot.paintNew(button)
    local skin = slot.skins[button]
    paintFresh(skin, slot.item(button) ~= nil and xiv.setting("itemNew") and C_NewItems.IsNewItem(skin.bag, skin.id))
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

local function paintCount(button, skin, item)
    local count = slot.totals[button] or item and item.stackCount or 0
    writeCount(button, skin, count, count > 1 or item == nil and count > 0)
end

local function paintFrame(button, skin, filled, color)
    skin.empty:SetShown(not filled)
    skin.frame:SetShown(filled)
    skin.lit:SetShown(filled)
    skin.ring:SetShown(color ~= nil)
    if color then
        skin.ring:SetVertexColor(color[1], color[2], color[3])
    end

    button.icon:SetAlpha(filled and 1 or 0)
    if filled then
        local c = slot.CROP
        button.icon:SetTexCoord(c, 1 - c, c, 1 - c)
    end
end

function slot.paintLoose(button, quality, count)
    local skin = slot.skins[button]
    paintFrame(button, skin, true, qualityEdge(quality))
    writeCount(button, skin, count, count > 1)
end

function slot.paint(button)
    local skin, item = slot.skins[button], slot.item(button)
    local filled = item ~= nil
    skin.item = item and item.itemID
    paintFrame(button, skin, filled, filled and edge(skin, item) or nil)
    slot.paintNew(button)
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
