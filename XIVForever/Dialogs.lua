local _, xiv = ...

local tr = xiv.text

local dialogs = {}
xiv.Dialogs = dialogs

dialogs.PREFIX = "dialogs"
dialogs.COUNT = 4
dialogs.BOX = { width = 400, side = 28, top = 22, bottom = 22, text = 14, sub = 12, leading = 0.28, color = { 1, 1, 1 }, soft = { 0.8, 0.8, 0.8 },
    warm = { 238 / 255, 225 / 255, 197 / 255 } }
dialogs.ALERT = { width = 440, side = 68, size = 36, x = 40, least = 34 }
dialogs.CROSS = { width = 424, side = 40 }
dialogs.GAP = { text = 8, piece = 12, buttons = 24, line = 12, bar = 18 }
dialogs.BUTTON = { width = 140, many = 120, gap = 32, tight = 12, pad = 16 }
dialogs.GLYPH = { size = 19, gap = 5, row = 24, done = 0.3 }
dialogs.ENTRY = { width = 240, height = 28, pad = 8 }
dialogs.COINS = { height = 20, pad = 6, coin = 18 }
dialogs.ITEM = { gap = 10, width = 230 }

dialogs.skins = {}
dialogs.labels = {}

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot

local function alignLabel(label)
    local shift = label.key and label.key.frame:IsShown() and (label.wide + dialogs.GLYPH.gap) / 2 or 0
    local text = label.button:GetFontString()
    text:ClearAllPoints()
    text:SetPoint("CENTER", label.button, "CENTER", shift, G.BUTTON.lift)
    if label.key then
        label.key.frame:ClearAllPoints()
        label.key.frame:SetPoint("RIGHT", text, "LEFT", -dialogs.GLYPH.gap, 0)
    end
end

local function dressIcons(dialog)
    for _, icon in pairs(dialog.gamepadIcons or {}) do
        local label = dialogs.labels[icon:GetParent()]
        if not label.key then
            label.key = G.newKey(icon, icon.mappedButtonKey)
        end
        label.wide = G.fitKey(label.key, dialogs.GLYPH.size)
    end
end

local function dressPulse(button)
    local rect, flash = W.PARTS.button, button.Flash
    flash:SetTexture(W.TEXTURES .. "Parts")
    flash:SetTexCoord(rect[1] / W.ATLAS_W, rect[2] / W.ATLAS_W, rect[3] / W.ATLAS_H, rect[4] / W.ATLAS_H)
    flash:ClearAllPoints()
    flash:SetAllPoints(button)
end

local function dressButton(dialog, button)
    dressPulse(button)
    local label = { dialog = dialog, button = button, skin = G.dressButton(button), key = nil, wide = 0, want = 0 }
    dialogs.labels[button] = label
    return label
end

local function dressCoins(frame)
    local fields = {}
    for _, box in ipairs({ frame.gold, frame.silver, frame.copper }) do
        for _, region in ipairs({ box:GetRegions() }) do
            if region:GetObjectType() == "Texture" and region ~= box.texture then
                region:SetAlpha(0)
            end
        end
        box:SetTextInsets(dialogs.COINS.pad, dialogs.COINS.coin, 0, 0)
        fields[#fields + 1] = { box = box, field = G.dressField(box) }
    end
    return fields
end

local function paintSequence(sequence, keys)
    for index, icon in ipairs(sequence.sequenceButtons) do
        if keys[index] then
            keys[index].frame:SetAlpha(icon.DisabledTexture:IsShown() and dialogs.GLYPH.done or 1)
        end
    end
end

local function dressSequence(sequence)
    local keys = {}
    for index, icon in ipairs(sequence.sequenceButtons) do
        keys[index] = G.newKey(icon, icon.mappedButtonKey)
        G.fitKey(keys[index], dialogs.GLYPH.row)
    end
    for _, name in ipairs({ "ProcessButton", "ResetButtons" }) do
        hooksecurefunc(sequence, name, function()
            paintSequence(sequence, keys)
        end)
    end
    return keys
end

local function dress(dialog)
    local skin = G.dressPanel(dialog, dialog.BG, { dialog.BG.Top, dialog.BG.Bottom, dialog.FrameGlow, dialog.Separator, dialog.MoneyFrame })
    G.dressClose(skin, dialog.CloseButton)

    skin.buttons = {}
    for index, button in ipairs(dialog:GetButtons()) do
        skin.buttons[index] = dressButton(dialog, button)
    end
    skin.extra = dressButton(dialog, dialog.ExtraButton)
    skin.line = W.line(skin.face, "ARTWORK")

    dialog.EditBox.NineSlice:SetAlpha(0)
    dialog.EditBox:SetTextInsets(dialogs.ENTRY.pad, dialogs.ENTRY.pad, 0, 0)
    G.dressHint(dialog.EditBox, dialogs.ENTRY.pad, dialogs.ENTRY.pad)
    skin.entry = G.dressField(dialog.EditBox)
    skin.coins = dressCoins(dialog.MoneyInputFrame)
    skin.keys = dressSequence(dialog.GamepadSequence)

    skin.money = W.label(skin.face, "CENTER")
    W.font(skin.money, dialogs.BOX.text)
    skin.money:SetTextColor(unpack(dialogs.BOX.warm))

    dialog.ItemFrame.NameFrame:SetAlpha(0)
    S.dress(dialog.ItemFrame.Item, skin.face)

    dialogs.skins[dialog] = skin
end

local function put(box, region, gap, height)
    if box.used then
        box.y = box.y + gap
    end
    region:ClearAllPoints()
    region:SetPoint("TOP", box.dialog, "TOP", 0, -box.y)
    box.y = box.y + height
    box.used = true
end

local function writeText(box, label, size, color)
    W.font(label, size)
    label:SetTextColor(color[1], color[2], color[3])
    label:SetSpacing(math.floor(size * dialogs.BOX.leading + 0.5))
    label:SetWidth(box.room)
    put(box, label, dialogs.GAP.text, label:GetStringHeight())
end

local function putConfirm(box, dialog)
    local ask = dialog.ConfirmText:GetText() or ""
    if ask ~= "" and string.find(dialog.Text:GetText(), ask, 1, true) then
        dialog.ConfirmText:SetText("")
    elseif ask ~= "" then
        writeText(box, dialog.ConfirmText, dialogs.BOX.sub, dialogs.BOX.warm)
    end
end

local function count(item)
    return item.Count:IsShown() and tonumber(item.Count:GetText()) or 1
end

local function putItem(box, frame)
    local I = dialogs.ITEM
    W.font(frame.Text, dialogs.BOX.text)
    frame.Text:SetWidth(0)
    local name = math.min(I.width, math.ceil(frame.Text:GetStringWidth()))
    local width = S.ICON + I.gap + name
    put(box, frame, dialogs.GAP.piece, S.ICON)
    frame:SetSize(width, S.ICON)

    local left = (box.width - width) / 2
    frame.Item:ClearAllPoints()
    frame.Item:SetPoint("TOPLEFT", box.dialog, "TOPLEFT", left, S.ICON - box.y)
    frame.Text:ClearAllPoints()
    frame.Text:SetPoint("TOPLEFT", box.dialog, "TOPLEFT", left + S.ICON + I.gap, S.ICON - box.y)
    frame.Text:SetSize(name, S.ICON)

    local link = frame.link or frame.Item:GetItemLink()
    S.paintLoose(frame.Item, link and C_Item.GetItemQualityByID(link), count(frame.Item))
end

local function putMoney(box, skin)
    skin.money:SetText(xiv.Money.signed(box.dialog.MoneyFrame.staticMoney or 0, dialogs.BOX.text, dialogs.BOX.warm))
    put(box, skin.money, dialogs.GAP.piece, dialogs.BOX.text)
end

local function putCoins(box, skin)
    local frame, C = box.dialog.MoneyInputFrame, dialogs.COINS
    put(box, frame, dialogs.GAP.piece, C.height)
    for _, entry in ipairs(skin.coins) do
        G.layoutField(entry.field, entry.box, entry.box:GetWidth(), C.height)
    end
end

local function putEntry(box, skin)
    local entry, E = box.dialog.EditBox, dialogs.ENTRY
    local width = math.min(box.room, math.max(E.width, box.dialog.dialogInfo.editBoxWidth or 0))
    put(box, entry, dialogs.GAP.piece, E.height)
    G.layoutField(skin.entry, entry, width, E.height)
end

local function measureButtons(skin)
    local B, list, widest = dialogs.BUTTON, {}, 0
    for _, label in ipairs(skin.buttons) do
        if label.button:IsShown() then
            local glyph = label.key and label.wide + dialogs.GLYPH.gap or 0
            label.want = math.ceil(label.button:GetFontString():GetStringWidth() + glyph) + 2 * B.pad
            widest = math.max(widest, label.want)
            list[#list + 1] = label
        end
    end

    list.each = math.max(#list > 2 and B.many or B.width, widest)
    list.gap = B.gap
    list.width = #list * list.each + (#list - 1) * list.gap
    if list.width > dialogs.BOX.width - 2 * dialogs.BOX.side then
        list.gap = B.tight
        list.width = #list * list.each + (#list - 1) * list.gap
    end
    return list
end

local function putButtons(box, list)
    local holder = box.dialog.ButtonContainer
    box.y = box.y + dialogs.GAP.buttons
    holder:ClearAllPoints()
    holder:SetPoint("TOPLEFT", box.dialog, "TOPLEFT", (box.width - list.width) / 2, -box.y)
    for index, label in ipairs(list) do
        G.layoutButton(label.skin, list.each)
        label.button:ClearAllPoints()
        label.button:SetPoint("TOPLEFT", holder, "TOPLEFT", (index - 1) * (list.each + list.gap), 0)
        alignLabel(label)
    end
    box.y = box.y + G.BUTTON.h
end

local function putExtra(box, skin)
    local B, gap = dialogs.BUTTON, dialogs.GAP.line
    box.y = box.y + gap
    W.layoutLine(skin.line, skin.face, dialogs.BOX.side, box.y, box.width - 2 * dialogs.BOX.side, 1)
    box.y = box.y + W.LINE_H

    local label = skin.extra
    local glyph = label.key and label.wide + dialogs.GLYPH.gap or 0
    put(box, label.button, gap, G.BUTTON.h)
    G.layoutButton(label.skin, math.max(B.width, math.ceil(label.button:GetFontString():GetStringWidth() + glyph) + 2 * B.pad))
    alignLabel(label)
end

local function shape(dialog, list)
    local B, spec = dialogs.BOX, dialogs.BOX
    if dialog.AlertIcon:IsShown() then
        spec = dialogs.ALERT
    elseif dialog.CloseButton:IsShown() then
        spec = dialogs.CROSS
    end
    local inserted = dialog.insertedFrame and dialog.insertedFrame:GetWidth() or 0
    return math.max(spec.width, list.width + 2 * B.side, math.ceil(inserted) + 2 * B.side), spec.side
end

local function placeAlert(box, tall)
    local A = dialogs.ALERT
    local icon = box.dialog.AlertIcon
    icon:SetSize(A.size, A.size)
    icon:ClearAllPoints()
    icon:SetPoint("CENTER", box.dialog, "TOPLEFT", A.x, -math.max(A.least, dialogs.BOX.top + tall / 2))
end

local function putItemAndNote(box, info)
    local dialog, B = box.dialog, dialogs.BOX
    local first = info.itemFrameAboveSubtext and dialog.ItemFrame:IsShown()
    if first then
        putItem(box, dialog.ItemFrame)
    end
    if dialog.SubText:IsShown() then
        writeText(box, dialog.SubText, B.sub, B.soft)
    end
    if not first and dialog.ItemFrame:IsShown() then
        putItem(box, dialog.ItemFrame)
    end
end

local function putPieces(box, skin, info)
    local dialog, gap = box.dialog, dialogs.GAP.piece
    if dialog.insertedFrame then
        put(box, dialog.insertedFrame, gap, dialog.insertedFrame:GetHeight())
    end
    if dialog.MoneyFrame:IsShown() then
        putMoney(box, skin)
    end
    if dialog.MoneyInputFrame:IsShown() then
        putCoins(box, skin)
    end
    if dialog.Dropdown:IsShown() then
        put(box, dialog.Dropdown, gap, dialog.Dropdown:GetHeight())
    end
    if dialog.EditBox:IsShown() then
        putEntry(box, skin)
    end
    if dialog.GamepadSequence:IsShown() then
        put(box, dialog.GamepadSequence, gap, dialogs.GLYPH.row)
        paintSequence(dialog.GamepadSequence, skin.keys)
    end
end

local function arrange(dialog)
    local skin, info, B = dialogs.skins[dialog], dialog.dialogInfo, dialogs.BOX
    dressIcons(dialog)
    local list = measureButtons(skin)
    local width, side = shape(dialog, list)
    local box = { dialog = dialog, width = width, room = width - 2 * side, y = B.top, used = false }

    writeText(box, dialog.Text, B.text, B.color)
    if info.requiresConfirmation then
        putConfirm(box, dialog)
    end
    putItemAndNote(box, info)
    if dialog.AlertIcon:IsShown() then
        placeAlert(box, box.y - B.top)
    end
    putPieces(box, skin, info)
    if #list > 0 then
        putButtons(box, list)
    end

    W.showSlices(skin.line, dialog.ExtraButton:IsShown())
    if dialog.ExtraButton:IsShown() then
        putExtra(box, skin)
    end
    if dialog.ProgressBarSpacer:IsShown() then
        box.y = box.y + dialogs.GAP.bar
    end

    skin.money:SetShown(dialog.MoneyFrame:IsShown())
    skin.cross:SetShown(dialog.CloseButton:IsShown())
    G.placeClose(skin)
    G.layoutPanel(skin, width, math.ceil(box.y + B.bottom))
    xiv.Layout.align(dialog, "LEFT")
end

local function answersUnfocused(label)
    local dialog, button = label.dialog, label.button
    return xiv.Popups.CONFIRM[dialog.which] and dialog:IsShown() and button == dialog:GetButton1() and button:IsEnabled()
end

local function onIcon(icon)
    local label = dialogs.labels[icon:GetParent()]
    if not label or not label.key then
        return
    end
    if InputUtil.IsGamepadUIEnabled() and answersUnfocused(label) then
        icon:Show()
        label.dialog:SetAlpha(1)
    end
    alignLabel(label)
end

local function onMoney(frame)
    for dialog, skin in pairs(dialogs.skins) do
        if dialog:IsShown() and (frame == dialog.MoneyFrame or frame == dialog.MoneyFrame:GetName()) then
            skin.money:SetText(xiv.Money.signed(dialog.MoneyFrame.staticMoney, dialogs.BOX.text, dialogs.BOX.warm))
        end
    end
end

function dialogs.apply()
    for dialog in pairs(dialogs.skins) do
        dialog:SetScale(xiv.Layout.scale(dialogs.PREFIX))
        if dialog:IsShown() then
            arrange(dialog)
        end
    end
end

function dialogs.needs()
    if xiv.setting("dialogs") ~= "ffxiv" then
        return tr("Off while %1 is set to Default.", tr("Pop-ups"))
    end
    return nil
end

function dialogs.setup()
    if dialogs.needs() then
        return
    end
    for index = 1, dialogs.COUNT do
        local dialog = _G["StaticPopup" .. index]
        dress(dialog)
        hooksecurefunc(dialog, "Layout", arrange)
    end
    dialogs.apply()
    hooksecurefunc(GamepadMode, "UpdateGamepadIconAnchor", onIcon)
    hooksecurefunc("MoneyFrame_Update", onMoney)
    xiv.watchFonts(dialogs.apply)
end

xiv.on("PLAYER_LOGIN", dialogs.setup)
