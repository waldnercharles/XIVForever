local _, xiv = ...

local tr = xiv.text

local letter = {}
xiv.Letter = letter

letter.PREFIX = "mail"
letter.GAP = 4
letter.TITLE = 440
letter.SHEET = { file = "Mail", w = 512, h = 256, stamp = { size = 96, pitch = 100, y = 0 }, icon = { size = 64, pitch = 66, y = 100 } }
letter.STAMPS = { gift = 0, letter = 1, money = 2, official = 3, mark = 4 }
letter.ICONS = { gift = 0, letter = 1, money = 2, official = 3 }
letter.READ = { gift = 4, letter = 5, money = 2, official = 6 }
letter.INK = { 0.2, 0.2, 0.2 }
letter.DUE = { 0.62, 0.1, 0.08 }
letter.LIGHT = { 1, 1, 1 }
letter.SHORT = { 1, 0.35, 0.3 }
letter.BOX = { width = 512, height = 380 }
letter.PAPER = { x = 14, y = 28, width = 488, height = 256, file = "Paper", w = 1024, h = 512, art = { 0, 976, 0, 512 } }
letter.STAMP = { size = 48, x = 26, y = 37 }
letter.MARK = { size = 48, x = -6, y = 76 }
letter.TEXT = { x = 75, y = 52, width = 380, height = 182, size = 14, leading = 1, bar = 464 }
letter.SIGN = { right = 455, y = 246, size = 12 }
letter.BILL = { pitch = 20, gap = 8 }
letter.SLOTS = { x = 49, y = 280, few = 5, pitch = 45, many = 9, narrow = 46, most = 18, height = 46 }
letter.MONEY = { x = 277, y = 278, width = 176, height = 32, pile = 32, right = 176, middle = 16, size = 14, row = 36, lit = 1.25,
    gil = 130, unit = { x = 134, middle = 17, size = 12 } }
letter.BUTTONS = { y = 332, width = 130, 90, 223, 356 }
letter.REPORT = { right = 44, y = 6, pad = 28 }
letter.PARKED = { "OpenMailSenderLabel", "OpenMailSubjectLabel", "OpenMailSubject", "OpenMailAttachmentText", "OpenMailCancelButton",
    "OpenMailInvoiceFrame" }

local W, G, S, cursor = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.SlotCursor
local frame = nil
local skin = nil
local cells = {}
local lines = {}

local function cutSheet(parent, layer, group, index, sublevel)
    local sheet, x = letter.SHEET, group.pitch * index
    return W.cut(parent, layer, sheet.file, sheet.w, sheet.h, { x, x + group.size, group.y, group.y + group.size }, sublevel)
end

local function aimSheet(texture, group, index)
    local sheet, x = letter.SHEET, group.pitch * index
    texture:SetTexCoord(x / sheet.w, (x + group.size) / sheet.w, group.y / sheet.h, (group.y + group.size) / sheet.h)
end

function letter.newIcon(parent, layer)
    return cutSheet(parent, layer, letter.SHEET.icon, letter.ICONS.letter)
end

function letter.setIcon(texture, mail)
    local kind = letter.kind(mail)
    aimSheet(texture, letter.SHEET.icon, (mail.read and letter.READ or letter.ICONS)[kind])
    texture:SetDesaturated(mail.read and kind == "money")
end

function letter.describe(index)
    local package, stationery, sender, subject, money, cod, days, items, read, _, copied, reply, official = GetInboxHeaderInfo(index)
    return { index = index, icon = package and not official and package or stationery, sender = sender or UNKNOWN, subject = subject or "",
        money = money, cod = cod, days = days, items = items or 0, read = read, copied = copied, reply = reply, official = official }
end

function letter.from(mail)
    if mail.official then
        return "staff"
    elseif mail.reply or mail.sender == UnitName("player") then
        return "player"
    end
    return "world"
end

function letter.kind(mail)
    if mail.official then
        return "official"
    elseif mail.items > 0 then
        return "gift"
    elseif mail.money > 0 then
        return "money"
    end
    return "letter"
end

function letter.tipMoney(title, copper, short)
    GameTooltip:AddLine(title, nil, nil, nil, true)
    local color = short and copper > GetMoney() and RED_FONT_COLOR or HIGHLIGHT_FONT_COLOR
    GameTooltip:AddLine(xiv.Money.text(copper), color.r, color.g, color.b)
end

local function onPaper(parent, justify, size)
    local label = W.text(parent, justify, size, letter.INK)
    label:SetShadowColor(0, 0, 0, 0)
    return label
end

local function newLine(index)
    local parent = skin.bill
    local line = { left = onPaper(parent, "LEFT", letter.TEXT.size), right = onPaper(parent, "RIGHT", letter.TEXT.size) }
    lines[index] = line
    return line
end

local function saleLines(invoice, total)
    return {
        { left = SALE_PRICE_COLON, copper = invoice.bid },
        { left = DEPOSIT_COLON, copper = invoice.deposit, sign = "+ " },
        { left = AUCTION_HOUSE_CUT_COLON, copper = invoice.cut, sign = "- ", color = letter.DUE },
        { left = AMOUNT_RECEIVED_COLON, copper = total, gap = true, rule = true },
    }
end

local function describeInvoice(id)
    local kind, item, player, bid, _, deposit, cut, _, hour, minute, count, commerce = GetInboxInvoiceInfo(id)
    if not kind then
        return nil
    end
    return { buying = kind == "buyer", waiting = kind == "seller_temp_invoice", player = player, bid = bid, deposit = deposit, cut = cut,
        hour = hour, minute = minute, open = commerce, item = count and count > 1 and string.format(AUCTION_MAIL_ITEM_STACK, item, count) or item }
end

local function billLines(invoice)
    local buying = invoice.buying
    local list = { { left = (buying and ITEM_PURCHASED_COLON or ITEM_SOLD_COLON) .. " " .. invoice.item } }
    if not invoice.open then
        local player = invoice.player or (buying and AUCTION_HOUSE_MAIL_MULTIPLE_SELLERS or AUCTION_HOUSE_MAIL_MULTIPLE_BUYERS)
        list[2] = { left = (buying and SOLD_BY_COLON or PURCHASED_BY_COLON) .. " " .. player }
    end

    local sums = nil
    if buying then
        sums = { { left = AMOUNT_PAID_COLON, copper = invoice.bid } }
    else
        local total = invoice.bid + invoice.deposit - invoice.cut
        sums = saleLines(invoice, total)
        if invoice.waiting then
            sums = { { left = AUCTION_INVOICE_PENDING_FUNDS_COLON, copper = total },
                { left = AUCTION_INVOICE_FUNDS_NOT_YET_SENT, gap = true },
                { left = string.format(AUCTION_INVOICE_FUNDS_DELAY, GameTime_GetFormattedTime(invoice.hour, invoice.minute, true)) } }
        end
    end
    sums[1].gap = true
    for _, line in ipairs(sums) do
        list[#list + 1] = line
    end
    return list
end

local function writeLine(line, entry, y)
    local T, color = letter.TEXT, entry.color or letter.INK
    line.left:SetText(entry.left)
    line.left:ClearAllPoints()
    line.left:SetPoint("LEFT", skin.bill, "TOPLEFT", 0, -y)
    line.left:SetWidth(entry.copper and 0 or T.width)
    line.right:SetText(entry.copper and (entry.sign or "") .. xiv.Money.signed(entry.copper, T.size, color) or "")
    line.right:ClearAllPoints()
    line.right:SetPoint("RIGHT", skin.bill, "TOPLEFT", T.width, -y)
    W.ink(line.right, color)
end

local function paintBill(id)
    local invoice = select(5, GetInboxText(id)) and describeInvoice(id) or nil
    skin.bill:SetShown(invoice ~= nil)
    if not invoice then
        return
    end

    local B, list = letter.BILL, billLines(invoice)
    local y = B.pitch / 2
    skin.rule:Hide()
    for index, entry in ipairs(list) do
        y = y + (entry.gap and B.gap or 0)
        writeLine(lines[index] or newLine(index), entry, y)
        if entry.rule then
            W.put(skin.rule, skin.bill, 0, y - (B.pitch + B.gap) / 2, letter.TEXT.width, 1)
            skin.rule:Show()
        end
        y = y + B.pitch
    end
    for index, line in ipairs(lines) do
        line.left:SetShown(list[index] ~= nil)
        line.right:SetShown(list[index] ~= nil)
    end
    skin.bill:SetHeight(y)
end

local function slotButtons()
    local buttons = {}
    for _, button in ipairs(frame.activeAttachmentButtons or {}) do
        if button ~= OpenMailMoneyButton then
            buttons[#buttons + 1] = button
        end
    end
    return buttons
end

local function paintSlot(button, id)
    if button == OpenMailLetterButton then
        S.paintLoose(button, nil, 1)
        return
    end
    local _, _, _, count, quality = GetInboxItem(id, button:GetID())
    S.paintLoose(button, quality, count or 1)
end

local function layoutSlots(buttons, id)
    local L = letter.SLOTS
    local many = #buttons > L.few
    local columns, pitch = many and L.many or L.few, many and L.narrow or L.pitch
    local rows = math.max(1, math.ceil(#buttons / columns))
    for index = 1, L.most do
        local x = L.x + (index - 1) % columns * pitch
        local y = L.y + math.floor((index - 1) / columns) * L.height
        local button = buttons[index]
        local filled = button ~= nil and button:IsShown()
        if button then
            S.place(button, skin.face, x, y)
        end
        if filled then
            paintSlot(button, id)
        end
        W.put(cells[index], skin.face, x, y, S.CELL, S.CELL)
        cells[index]:SetShown(index <= columns * rows and not filled)
    end
    return columns, (rows - 1) * L.height, many
end

local function inkMoney(color)
    W.ink(skin.amount, color)
    W.ink(skin.unit, color)
end

local function layoutMoney(mail, down, many)
    local M = letter.MONEY
    local owed, gil = mail.cod > 0, xiv.setting("money") == "gil"
    local shown = owed or mail.money > 0
    local y = M.y + down + (many and letter.SLOTS.height or 0)
    local color = owed and mail.cod > GetMoney() and letter.SHORT or letter.LIGHT
    local copper = owed and mail.cod or mail.money
    local text = gil and xiv.Money.count(copper) or xiv.Money.text(copper)

    W.put(skin.purse, skin.face, M.x, y, M.width, M.height)
    skin.purse:SetShown(shown)
    skin.amount:SetText(owed and COD .. "  " .. text or text)
    skin.amount:SetPoint("RIGHT", skin.purse, "TOPLEFT", gil and M.gil or M.right, -M.middle)
    skin.unit:SetShown(gil)
    inkMoney(color)
    skin.pile:SetShown(gil and not owed)
    OpenMailMoneyButton:ClearAllPoints()
    OpenMailMoneyButton:SetPoint("TOPLEFT", skin.purse, "TOPLEFT", 0, 0)
    OpenMailMoneyButton:SetSize(M.width, M.height)
    return down + (many and shown and M.row or 0)
end

local function layoutButtons(down)
    local B = letter.BUTTONS
    for index, art in ipairs({ skin.take, skin.drop, skin.reply }) do
        G.layoutButton(art, B.width)
        art.button:ClearAllPoints()
        art.button:SetPoint("TOPLEFT", skin.face, "TOPLEFT", B[index], -(B.y + down))
        art.button:Show()
    end
end

local function layoutReport()
    local R, button = letter.REPORT, frame.ReportSpamButton
    local width = button:GetFontString():GetStringWidth() + R.pad
    G.layoutButton(skin.report, width)
    button:ClearAllPoints()
    button:SetPoint("TOPRIGHT", skin.face, "TOPRIGHT", -R.right, -R.y)
    return button:IsShown() and width or 0
end

local function linkSlots(buttons, columns, below)
    local D = SMART_NAV_INPUT_DIRECTION
    local money = OpenMailMoneyButton:IsShown() and OpenMailMoneyButton or nil
    local open = {}
    for index, button in ipairs(buttons) do
        if button:IsShown() then
            open[#open + 1] = { button = button, up = buttons[index - columns], down = buttons[index + columns] }
        end
    end

    for index, entry in ipairs(open) do
        local before, after = open[index - 1], open[index + 1]
        G.steerCursor(entry.button, D.LEFT, before and before.button or true)
        G.steerCursor(entry.button, D.RIGHT, after and after.button or money or true)
        G.steerCursor(entry.button, D.UP, entry.up and entry.up:IsShown() and entry.up or true)
        G.steerCursor(entry.button, D.DOWN, entry.down and entry.down:IsShown() and entry.down or below or true)
    end

    local last = open[#open] and open[#open].button
    if money then
        G.steerCursor(money, D.LEFT, last or true)
        G.steerCursor(money, D.RIGHT, true)
        G.steerCursor(money, D.UP, last or true)
        G.steerCursor(money, D.DOWN, below or true)
    end
    return open[1] and open[1].button or money
end

local function linkCursor(buttons, columns)
    local D, below = SMART_NAV_INPUT_DIRECTION, {}
    for _, art in ipairs({ skin.take, skin.drop, skin.reply }) do
        if art.button:IsEnabled() then
            below[#below + 1] = art.button
        end
    end

    local first = linkSlots(buttons, columns, below[1])
    for index, button in ipairs(below) do
        G.steerCursor(button, D.UP, first or true)
        G.steerCursor(button, D.DOWN, true)
        G.steerCursor(button, D.LEFT, below[index - 1] or true)
        G.steerCursor(button, D.RIGHT, below[index + 1] or true)
    end
end

local function same(entries)
    return entries
end

local function dressPrompts()
    if not skin.prompted and frame.gamepadFooter then
        skin.prompted = true
        G.dressPrompts(skin, frame.gamepadFooter.inputLegend, same)
    end
end

local function placeText()
    local T, scroll = letter.TEXT, frame.ScrollFrame
    W.put(scroll, skin.face, T.x, T.y, T.width, T.height)
    OpenMailScrollChildFrame:SetSize(T.width, T.height)
    W.put(scroll.ScrollBar, skin.face, T.bar, T.y, scroll.ScrollBar:GetWidth(), T.height)
end

local function arrange()
    if not frame:IsValidMailID() then
        return
    end

    local id = InboxFrame.openMailID
    local mail, buttons = letter.describe(id), slotButtons()
    aimSheet(skin.stamp, letter.SHEET.stamp, letter.STAMPS[letter.kind(mail)])
    skin.sign:SetText(mail.sender)
    paintBill(id)

    local columns, down, many = layoutSlots(buttons, id)
    down = layoutMoney(mail, down, many)
    skin.take.button:SetEnabled(mail.cod == 0 and (mail.items > 0 or mail.money > 0))
    layoutButtons(down)

    G.layout(skin, letter.BOX.width, letter.BOX.height + down, mail.subject)
    skin.title:SetWidth(letter.TITLE - layoutReport())
    G.rescale(frame, letter.PREFIX)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", MailFrame, "TOPRIGHT", letter.GAP, 0)
    placeText()
    linkCursor(buttons, columns)
    dressPrompts()
end

local function takeAll()
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    AutoLootMailItem(InboxFrame.openMailID)
end

local function fontBody()
    local T = letter.TEXT
    xiv.loadFont(W.FONT)
    OpenMailBodyText:SetFont("P", W.FONT, T.size, "")
    OpenMailBodyText:SetTextColor("P", letter.INK[1], letter.INK[2], letter.INK[3])
    OpenMailBodyText:SetSpacing("P", T.leading)
end

local function dressPaper()
    local P, M, N = letter.PAPER, letter.STAMP, letter.MARK
    local stamps = letter.SHEET.stamp
    local paper = W.cut(skin.face, "BORDER", P.file, P.w, P.h, P.art)
    W.put(paper, skin.face, P.x, P.y, P.width, P.height)
    skin.stamp = cutSheet(skin.face, "ARTWORK", stamps, letter.STAMPS.letter)
    W.put(skin.stamp, skin.face, M.x, M.y, M.size, M.size)
    W.put(cutSheet(skin.face, "ARTWORK", stamps, letter.STAMPS.mark, 1), skin.face, N.x, N.y, N.size, N.size)

    skin.sign = onPaper(skin.face, "RIGHT", letter.SIGN.size)
    skin.sign:SetPoint("RIGHT", skin.face, "TOPLEFT", letter.SIGN.right, -letter.SIGN.y)
end

local function dressText()
    local T, scroll = letter.TEXT, frame.ScrollFrame
    OpenStationeryBackgroundLeft:SetAlpha(0)
    OpenStationeryBackgroundRight:SetAlpha(0)
    OpenMailBodyText:ClearAllPoints()
    OpenMailBodyText:SetPoint("TOPLEFT", OpenMailScrollChildFrame, "TOPLEFT", 0, 0)
    OpenMailBodyText:SetWidth(T.width)
    fontBody()

    skin.bill = CreateFrame("Frame", nil, OpenMailScrollChildFrame)
    skin.bill:SetPoint("TOPLEFT", OpenMailScrollChildFrame, "TOPLEFT", 0, 0)
    skin.bill:SetSize(T.width, 1)
    skin.rule = skin.bill:CreateTexture(nil, "ARTWORK")
    skin.rule:SetColorTexture(letter.INK[1], letter.INK[2], letter.INK[3], 0.5)
    G.dressScroll(scroll.ScrollBar)
end

local function dressMoney()
    local M, button = letter.MONEY, OpenMailMoneyButton
    skin.purse = CreateFrame("Frame", nil, frame)
    skin.amount = W.text(skin.purse, "RIGHT", M.size, letter.LIGHT)
    skin.unit = W.text(skin.purse, "LEFT", M.unit.size, letter.LIGHT)
    skin.unit:SetText(strtrim(string.format(xiv.Money.GIL, "")))
    skin.unit:SetPoint("LEFT", skin.purse, "TOPLEFT", M.unit.x, -M.unit.middle)
    skin.pile = G.pile(skin.purse, M.pile)
    skin.pile:SetPoint("TOPLEFT", skin.purse, "TOPLEFT", 0, 0)

    S.hideGameArt(button)
    button.icon:SetAlpha(0)
    button:HookScript("OnEnter", function()
        skin.pile:SetVertexColor(M.lit, M.lit, M.lit)
        inkMoney(G.MONEY.color)
    end)
    button:HookScript("OnLeave", function()
        skin.pile:SetVertexColor(1, 1, 1)
        inkMoney(letter.LIGHT)
    end)
end

local function newTake()
    local button = CreateFrame("Button", nil, frame)
    button:SetNormalFontObject("GameFontNormal")
    button:SetText(tr("Take All"))
    button:SetScript("OnClick", takeAll)
    return button
end

local function tipSlot(button, index)
    if frame.cod and xiv.setting("money") == "gil" then
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetInboxItem(InboxFrame.openMailID, index)
        letter.tipMoney(COD_AMOUNT, frame.cod, true)
        GameTooltip:Show()
    end
    cursor.dockBeside(skin.face, button, GameTooltip)
end

local function dress()
    skin = G.dress(frame, G.frameArt(frame))
    for _, name in ipairs(letter.PARKED) do
        xiv.park(_G[name], xiv.hiddenParent)
    end
    OpenMailSender:SetAlpha(0)
    OpenMailSender:EnableMouse(false)

    dressPaper()
    dressText()
    dressMoney()
    for index = 1, letter.SLOTS.most do
        cells[index] = W.item(skin.face, "BORDER", "empty")
    end
    S.dress(OpenMailLetterButton, skin.face)
    for _, button in ipairs(frame.OpenMailAttachments) do
        S.dress(button, skin.face)
    end

    skin.take, skin.drop, skin.reply = G.dressButton(newTake()), G.dressButton(frame.DeleteButton), G.dressButton(frame.ReplyButton)
    skin.report = G.dressButton(frame.ReportSpamButton)
    G.layoutPanel(skin, letter.BOX.width, letter.BOX.height)
end

function letter.apply()
    if frame:IsShown() then
        arrange()
    end
end

function letter.setup()
    frame = OpenMailFrame
    dress()
    hooksecurefunc(frame, "Update", arrange)
    hooksecurefunc("OpenMailAttachment_OnEnter", tipSlot)
    xiv.watchFonts(function(path)
        if path == W.FONT then
            fontBody()
        end
    end)
end
