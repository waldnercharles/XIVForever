local _, xiv = ...

local tr = xiv.text

local editor = {}
xiv.LetterEditor = editor

editor.SLOTS = 12
editor.FEW = 7
editor.ACROSS = 5
editor.SOFT = { 0.8, 0.8, 0.8 }
editor.SHORT = { 1, 0.35, 0.3 }
editor.BOX = { width = 498, height = 515, row = 45 }
editor.LABEL = { x = 50, size = 12, name = 78, subject = 128, body = 178 }
editor.FIELD = { x = 50, width = 398, height = 28, pad = 5, name = 86, subject = 136 }
editor.BODY = { x = 50, y = 186, width = 398, height = 186, side = 10, top = 8, bar = 7, size = 12, leading = 2 }
editor.ATTACH = { x = 50, y = 376, pitch = 45 }
editor.MONEY = { x = 280, y = 376, pile = 31.7, field = 26, width = 130, height = 32, size = 14, coins = 28 }
editor.RADIO = { x = 280, 433, 453, size = 16, gap = 6, height = 20, lit = 0.35 }
editor.FOOT = { middle = 479, left = 50, size = 12, error = 495 }
editor.SEND = { x = 346, y = 465, width = 128 }
editor.PURSE = { size = 14, y = 22, gil = 424, coins = 454, x = 426, top = 6, pile = 32 }
editor.PARKED = { "SendMailCostMoneyFrame", "SendMailMoneyInset", "SendMailMoneyBg", "SendMailMoneyFrame", "SendMailCancelButton",
    "SendMailMoneyText" }

local W, G, S, M, cursor = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.MoneyField, xiv.SlotCursor
local frame = nil
local page = nil
local slots = {}
local icons = {}
local radios = {}

local function shownSlots()
    return slots[editor.FEW + 1]:IsShown() and editor.SLOTS or editor.FEW
end

local function down()
    return (math.ceil(shownSlots() / editor.ACROSS) - 2) * editor.BOX.row
end

function editor.size()
    return editor.BOX.width, editor.BOX.height + down()
end

local function paintSlot(button, index)
    local normal = button:GetNormalTexture()
    if normal then
        normal:SetAlpha(0)
    end
    if not HasSendMailItem(index) then
        S.paintEmpty(button)
        return
    end
    local _, _, texture, count, quality = GetSendMailItem(index)
    icons[index]:SetTexture(texture or "Interface\\Icons\\INV_Misc_QuestionMark")
    S.paintLoose(button, quality, count or 1)
end

local function layoutSlots()
    local A = editor.ATTACH
    for index, button in ipairs(slots) do
        local at = index - 1
        S.place(button, page.face, A.x + at % editor.ACROSS * A.pitch, A.y + math.floor(at / editor.ACROSS) * A.pitch)
        paintSlot(button, index)
    end
end

local function layoutBody()
    local B, scroll = editor.BODY, SendMailScrollFrame
    local width, height, bar = B.width - 2 * B.side, B.height - 2 * B.top, scroll.ScrollBar:GetWidth()
    W.put(page.body, page.face, B.x, B.y, B.width, B.height)
    W.put(scroll, page.face, B.x + B.side, B.y + B.top, width, height)
    W.put(scroll.ScrollBar, page.face, B.x + B.width - B.bar - bar / 2, B.y + B.top, bar, height)
    SendMailScrollChildFrame:SetSize(width, height)
    SendMailBodyEditBox:SetSize(width, height)
end

local function paintRadios()
    local R = editor.RADIO
    for index, radio in ipairs(radios) do
        local button = radio.button
        W.font(radio.label, editor.LABEL.size)
        W.ink(radio.label, button:IsEnabled() and G.MONEY.color or G.BUTTON.off)
        radio.on:SetShown(button:GetChecked())
        button:SetSize(R.size + R.gap + radio.label:GetStringWidth(), R.height)
        button:ClearAllPoints()
        button:SetPoint("LEFT", page.face, "TOPLEFT", R.x, -R[index])
    end
end

local function layoutMoney()
    local L, pad, gil = editor.MONEY, W.FIELD_PAD, xiv.setting("money") == "gil"
    local height = gil and L.height or L.coins
    local x, y = L.x + (gil and L.field or 0) + pad, L.y + (L.height - height) / 2 + pad
    SendMailMoney:ClearAllPoints()
    SendMailMoney:SetPoint("TOPLEFT", page.face, "TOPLEFT", x, -y)
    M.layout(page.sum, "TOPLEFT", height - 2 * pad, L.width - 2 * pad, true)
    page.heap:SetShown(gil)
    paintRadios()
end

local function layoutFoot()
    local F, B, price = editor.FOOT, editor.SEND, GetSendMailPrice()
    local color = price > GetMoney() and editor.SHORT or editor.SOFT
    page.postage:SetText(SEND_MAIL_COST .. " " .. xiv.Money.signed(price, F.size, color))
    W.ink(page.postage, color)
    page.postage:ClearAllPoints()
    page.postage:SetPoint("LEFT", page.face, "TOPLEFT", F.left, -(F.middle + down()))
    SendMailErrorText:ClearAllPoints()
    SendMailErrorText:SetPoint("LEFT", page.face, "TOPLEFT", F.left, -(F.error + down()))

    local send = page.send.button
    G.layoutButton(page.send, B.width)
    send:ClearAllPoints()
    send:SetPoint("TOPLEFT", page.face, "TOPLEFT", B.x, -(B.y + down()))
    SendMailFrameLockSendMail:ClearAllPoints()
    SendMailFrameLockSendMail:SetPoint("TOPLEFT", slots[1], "TOPLEFT", -8, 8)
    SendMailFrameLockSendMail:SetPoint("BOTTOMRIGHT", page.face, "BOTTOMRIGHT", -8, 8)
end

local function slotRows()
    local rows = {}
    for index = 1, shownSlots() do
        local at = math.ceil(index / editor.ACROSS)
        rows[at] = rows[at] or {}
        table.insert(rows[at], slots[index])
    end
    return rows
end

local function linkRow(list, above, below, after)
    local D = SMART_NAV_INPUT_DIRECTION
    for index, button in ipairs(list) do
        G.steerCursor(button, D.LEFT, list[index - 1] or true)
        G.steerCursor(button, D.RIGHT, list[index + 1] or after or true)
        G.steerCursor(button, D.UP, above[index] or above[#above] or true)
        G.steerCursor(button, D.DOWN, below[index] or below[#below] or true)
    end
end

local function linkCursor()
    local D, area, rows = SMART_NAV_INPUT_DIRECTION, SendMailScrollFrame.GamepadFocusArea, slotRows()
    local sums, gift, cod = M.boxes(page.sum), radios[1].button, radios[2].button
    local send = { page.send.button:IsEnabled() and page.send.button or nil }
    local last = cod:IsEnabled() and cod or gift

    linkRow({ SendMailNameEditBox }, {}, { SendMailSubjectEditBox })
    linkRow({ SendMailSubjectEditBox }, { SendMailNameEditBox }, { area })
    linkRow({ area }, { SendMailSubjectEditBox }, { slots[1] })
    linkRow(rows[1], { area }, rows[2], sums[1])
    linkRow(rows[2], rows[1], rows[3] or send, gift)
    if rows[3] then
        linkRow(rows[3], rows[2], send)
    end

    linkRow(sums, { area }, { gift })
    linkRow({ gift }, { sums[1] }, last == cod and { cod } or send)
    linkRow({ cod }, { gift }, send)
    linkRow({ page.send.button }, { last }, {})
    G.steerCursor(sums[1], D.LEFT, rows[1][#rows[1]])
    G.steerCursor(gift, D.LEFT, rows[2][#rows[2]])
    G.steerCursor(cod, D.LEFT, rows[2][#rows[2]])
end

function editor.arrange()
    if not frame:IsVisible() then
        return
    end
    layoutSlots()
    layoutBody()
    layoutMoney()
    layoutFoot()
    G.paintPurse(page, editor.PURSE)
    linkCursor()
end

local function hideArt(box)
    for _, region in ipairs({ box:GetRegions() }) do
        local text = region:GetObjectType() == "FontString" and region:GetText()
        if region:GetObjectType() == "Texture" or text == MAIL_TO_LABEL or text == MAIL_SUBJECT_LABEL then
            region:SetAlpha(0)
        end
    end
end

local function newHeading(text, y)
    local L = editor.LABEL
    local label = W.text(page.face, "LEFT", L.size, G.MONEY.color)
    label:SetText(text)
    label:SetPoint("LEFT", page.face, "TOPLEFT", L.x, -y)
end

local function dressEntry(box, y)
    local F = editor.FIELD
    hideArt(box)
    box:SetTextInsets(F.pad, F.pad, 0, 0)
    G.putField(G.dressField(box), box, page.face, F.x, y, F.width, F.height)
end

local function dressBody()
    local B, box = editor.BODY, SendMailBodyEditBox
    SendStationeryBackgroundLeft:SetAlpha(0)
    SendStationeryBackgroundRight:SetAlpha(0)
    page.body = CreateFrame("Frame", nil, page.face)
    SendMailScrollFrame:SetFrameLevel(page.body:GetFrameLevel() + 1)
    local field = G.dressField(box, page.body)
    for _, art in ipairs({ field.back, field.ring }) do
        W.layoutInset(art, page.body, 0, 0, B.width, B.height, 1)
    end
    W.font(box, B.size)
    box:SetSpacing(B.leading)
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", SendMailScrollChildFrame, "TOPLEFT", 0, 0)
    G.dressScroll(SendMailScrollFrame.ScrollBar)
end

local function dressSlots()
    for index = 1, editor.SLOTS do
        local button = _G["SendMailAttachment" .. index]
        for _, region in ipairs({ button:GetRegions() }) do
            region:SetAlpha(0)
        end
        icons[index] = button:CreateTexture(nil, "BORDER")
        S.dress(button, page.face, nil, icons[index])
        slots[index] = button
    end
end

local function dressRadio(button)
    local R, draw, part = editor.RADIO, xiv.MenuView.draw, xiv.MenuView.PARTS.radio
    local label = _G[button:GetName() .. "Text"]
    for _, region in ipairs({ button:GetRegions() }) do
        if region ~= label then
            xiv.park(region, xiv.hiddenParent)
        end
    end
    local off, lit = draw.image(button, "ARTWORK", part, part.off), draw.image(button, "HIGHLIGHT", part, part.off)
    local on = draw.image(button, "OVERLAY", part, part.on)
    lit:SetBlendMode("ADD")
    lit:SetAlpha(R.lit)
    for _, art in ipairs({ off, lit, on }) do
        art:SetSize(R.size, R.size)
        art:SetPoint("LEFT", button, "LEFT", 0, 0)
    end
    label:ClearAllPoints()
    label:SetPoint("LEFT", button, "LEFT", R.size + R.gap, 0)
    return { button = button, label = label, on = on }
end

local function tipSlot(button)
    cursor.dockBeside(page.dock, button, GameTooltip)
end

function editor.dress(face)
    frame = SendMailFrame
    page = { face = CreateFrame("Frame", nil, frame), dock = face }
    page.face:SetAllPoints(face)
    for _, region in ipairs({ frame:GetRegions() }) do
        if region ~= SendMailErrorText and region ~= SendMailErrorCoin then
            region:SetAlpha(0)
        end
    end
    for _, name in ipairs(editor.PARKED) do
        xiv.park(_G[name], xiv.hiddenParent)
    end

    newHeading(tr("Recipient"), editor.LABEL.name)
    newHeading(tr("Subject"), editor.LABEL.subject)
    newHeading(tr("Message"), editor.LABEL.body)
    dressEntry(SendMailNameEditBox, editor.FIELD.name)
    dressEntry(SendMailSubjectEditBox, editor.FIELD.subject)
    dressBody()
    dressSlots()

    W.font(SendMailErrorText, editor.LABEL.size)
    W.ink(SendMailErrorText, editor.SHORT)
    page.sum = M.dress(SendMailMoney)
    W.font(page.sum.box, editor.MONEY.size)
    page.heap = G.pile(page.face, editor.MONEY.pile)
    page.heap:SetPoint("TOPLEFT", page.face, "TOPLEFT", editor.MONEY.x, -editor.MONEY.y)
    radios = { dressRadio(SendMailSendMoneyButton), dressRadio(SendMailCODButton) }

    page.postage = W.text(page.face, "LEFT", editor.FOOT.size, editor.SOFT)
    page.send = G.dressButton(SendMailMailButton)
    G.newPurse(page, editor.PURSE)

    hooksecurefunc("SendMailRadioButton_OnClick", paintRadios)
    hooksecurefunc("SendMailFrame_CanSend", linkCursor)
    hooksecurefunc("SendMailAttachment_OnEnter", tipSlot)
    xiv.on("PLAYER_MONEY", editor.arrange)
end
