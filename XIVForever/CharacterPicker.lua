local _, xiv = ...

local picker = {}
xiv.CharacterPicker = picker

picker.PAD = 9
picker.PITCH = 46
picker.CAP = 16
picker.GAP = 4
picker.TURN = 40
picker.RING = 52
picker.ARROW = { size = 14, width = 14, height = 40, shift = 1, tight = { MainHand = -7 } }
picker.LEFTWARD = { SecondaryHand = true, Hands = true, Waist = true, Legs = true, Feet = true, Finger0 = true, Finger1 = true, Trinket0 = true, Trinket1 = true }
picker.UPWARD = { Ranged = true }

local S = xiv.ItemSlot
local draw = xiv.MenuView.draw
local panel, ring = nil, nil

local function nameOf(slot)
    return string.match(slot:GetName(), "^Character(.*)Slot$")
end

local function paintItem(button)
    S.dress(button, EquipmentFlyoutFrame)
    if button.location >= EQUIPMENTFLYOUT_FIRST_SPECIAL_LOCATION then
        S.paintLoose(button, nil, 0)
        S.paintUpgrade(button, nil)
        return
    end
    local _, _, _, count, _, _, _, _, _, _, _, _, quality = EquipmentManager_GetItemInfoByLocation(button.location)
    S.paintLoose(button, quality, count or 0)
    S.paintUpgrade(button, xiv.GearScore.linkAt(button.location), button.id)
end

local function placeItems(holder)
    local shown = 0
    for index, button in ipairs(EquipmentFlyoutFrame.buttons) do
        if button:IsShown() then
            shown = index
            paintItem(button)
            local column, row = (index - 1) % EQUIPMENTFLYOUT_ITEMS_PER_ROW, math.floor((index - 1) / EQUIPMENTFLYOUT_ITEMS_PER_ROW)
            S.place(button, holder, picker.PAD + column * picker.PITCH, picker.PAD + row * picker.PITCH)
        end
    end
    return shown
end

local function placeHolder(holder, slot)
    local name, gap = nameOf(slot), picker.GAP + S.ICON_X
    holder:ClearAllPoints()
    if picker.UPWARD[name] then
        holder:SetPoint("BOTTOM", slot, "TOP", 0, gap)
    elseif picker.LEFTWARD[name] then
        holder:SetPoint("TOPRIGHT", slot, "TOPLEFT", -gap, picker.PAD + S.ICON_Y)
    else
        holder:SetPoint("TOPLEFT", slot, "TOPRIGHT", gap, picker.PAD + S.ICON_Y)
    end
end

local function arrange()
    local flyout = EquipmentFlyoutFrame
    local slot, holder = flyout.button, flyout.buttonFrame
    local ours = xiv.CharacterGear.slots[slot] ~= nil
    draw.showNine(panel, ours)
    ring:SetShown(ours)
    for index = 1, holder.numBGs do
        holder["bg" .. index]:SetAlpha(ours and 0 or 1)
    end
    flyout.Highlight:SetAlpha(ours and 0 or 1)
    flyout.NavigationFrame.BottomBackground:SetAlpha(ours and 0 or 1)
    if not ours then
        return
    end

    local shown = placeItems(holder)
    local columns, rows = math.min(shown, EQUIPMENTFLYOUT_ITEMS_PER_ROW), math.ceil(shown / EQUIPMENTFLYOUT_ITEMS_PER_ROW)
    local width = 2 * picker.PAD + columns * picker.PITCH - (picker.PITCH - S.CELL)
    local height = 2 * picker.PAD + rows * picker.PITCH - (picker.PITCH - S.CELL)
    holder:SetSize(width, height)
    placeHolder(holder, slot)
    draw.layoutNine(panel, holder, 0, 0, width, height + (flyout.NavigationFrame:IsShown() and picker.TURN or 0))
    ring:ClearAllPoints()
    ring:SetPoint("CENTER", slot, "CENTER")
end

local function dressArrow(slot)
    local A, button = picker.ARROW, slot.popoutButton
    if not button then
        return
    end
    local part, name = xiv.MenuView.PARTS.drop, nameOf(slot)
    for _, getter in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture" }) do
        button[getter](button):SetAlpha(0)
    end
    local shift = A.tight[name] or A.shift
    local art = draw.image(button, "ARTWORK", part, part.arrow)
    art:SetSize(A.size, A.size)
    art:SetPoint("CENTER")
    art:SetRotation(picker.UPWARD[name] and math.pi or picker.LEFTWARD[name] and -math.pi / 2 or math.pi / 2)

    local function place()
        local pad = InputUtil.IsGamepadUIEnabled()
        button:SetAlpha(pad and 0 or 1)
        button:EnableMouse(not pad)
        button:ClearAllPoints()
        if picker.UPWARD[name] then
            button:SetSize(A.height, A.width)
            button:SetPoint("BOTTOM", slot, "TOP", 0, shift)
        elseif picker.LEFTWARD[name] then
            button:SetSize(A.width, A.height)
            button:SetPoint("RIGHT", slot, "LEFT", -shift, 0)
        else
            button:SetSize(A.width, A.height)
            button:SetPoint("LEFT", slot, "RIGHT", shift, 0)
        end
    end
    button:HookScript("OnShow", place)
    button:HookScript("OnEnter", function()
        place()
        art:SetVertexColor(1.25, 1.25, 1.25)
    end)
    button:HookScript("OnLeave", function()
        place()
        art:SetVertexColor(1, 1, 1)
    end)
end

function picker.dress()
    local flyout = EquipmentFlyoutFrame
    panel = draw.nineSlice(flyout.buttonFrame, "BACKGROUND", xiv.MenuView.PARTS.frame, picker.CAP)
    ring = xiv.Window.figure(flyout, "OVERLAY", "chosen")
    ring:SetSize(picker.RING, picker.RING)
    for slot in pairs(xiv.CharacterGear.slots) do
        dressArrow(slot)
    end
    hooksecurefunc("EquipmentFlyout_UpdateItems", arrange)
end
