local _, xiv = ...

local tr = xiv.text

local sent = {}
xiv.SentMail = sent

sent.CLAIM = "mail-sent"
sent.CLOSE, sent.DELETE = "XIVForeverSentClose", "XIVForeverSentDelete"
sent.LEVEL = 40
sent.GAP = 4
sent.MOST = 20
sent.BOX = { width = 484, height = 378 }
sent.SOFT = { 0.8, 0.8, 0.8 }
sent.FAINT = { 160 / 255, 160 / 255, 160 / 255 }
sent.LINES = { { 10, 33, 464 }, { 10, 326, 464 } }
sent.VIEW = { x = 14, y = 40, width = 448, height = 284, thumb = 462, thumbWidth = 8, step = 24 }
sent.ENTRY = { height = 24, middle = 12, icon = { x = 6, y = 3, width = 28, height = 20 }, text = 34, room = 288, right = 442, size = 12,
    band = { y = 2, height = 22, alpha = 214 / 255 } }
sent.ITEM = { height = 20, middle = 10, icon = { x = 34, y = 0, width = 20, height = 20 }, text = 54, room = 388 }
sent.EMPTY = { width = 420, y = 182, size = 14 }
sent.BUTTON = { x = 182, y = 334, width = 120 }
sent.COUNT = { x = 468, y = 347 }

local W, G, S, listView, L = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.ListView, xiv.Layout
local panel = nil
local skin = nil
local view = nil
local opener = nil
local pending = nil
local rows = {}
local lines = {}
local open = {}

local function padStyle()
    return InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
end

local function aim(button)
    if padStyle() then
        SmartNavigation:SetTargetButtonForFrame(MailFrame, button)
    end
end

local function records()
    local db = xiv.charDB()
    db.sentMail = db.sentMail or {}
    return db.sentMail
end

local function note(recipient, subject)
    local record = { to = recipient, subject = subject, at = time(), items = {}, money = GetSendMailMoney(), cod = GetSendMailCOD() }
    for index = 1, ATTACHMENTS_MAX_SEND do
        if HasSendMailItem(index) then
            local name, _, _, count, quality = GetSendMailItem(index)
            table.insert(record.items, { name = name, link = GetSendMailItemLink(index), count = count, quality = quality })
        end
    end
    pending = record
end

local function describeTime(at)
    local now = date("*t", at)
    return FormatShortDate(now.day, now.month, now.year) .. " " .. GameTime_GetFormattedTime(now.hour, now.min, true)
end

local function moneyLine(record)
    if record.cod > 0 then
        return COD .. " " .. xiv.Money.signed(record.cod, sent.ENTRY.size, sent.SOFT)
    elseif record.money > 0 then
        return xiv.Money.signed(record.money, sent.ENTRY.size, sent.SOFT)
    end
    return nil
end

local function gather()
    lines = {}
    for _, record in ipairs(records()) do
        local money = moneyLine(record)
        lines[#lines + 1] = { record = record, parcel = #record.items > 0 or money ~= nil }
        if open[record] then
            for _, item in ipairs(record.items) do
                lines[#lines + 1] = { record = record, item = item }
            end
            if money then
                lines[#lines + 1] = { record = record, money = money }
            end
        end
    end
end

local function showTip(row)
    local line = row.line
    if line.money then
        return
    end
    GameTooltip:SetOwner(row.button, "ANCHOR_RIGHT")
    if line.item then
        GameTooltip:SetHyperlink(line.item.link)
    else
        GameTooltip:SetText(line.record.subject ~= "" and line.record.subject or line.record.to)
        if not InputUtil.IsGamepadUIEnabled() then
            GameTooltip:AddLine(tr("Right-click to delete this entry."), 1, 1, 1)
        end
    end
    GameTooltip:Show()
    xiv.SlotCursor.dockBeside(skin.face, row.button, GameTooltip)
end

local function aimIcon(row, name, box)
    local sheet, rect = xiv.MailList.SHEET, xiv.MailList.ART[name]
    row.icon:SetTexCoord(rect[1] / sheet.w, rect[2] / sheet.w, rect[3] / sheet.h, rect[4] / sheet.h)
    W.put(row.icon, row.button, box.x, box.y, box.width, box.height)
end

local function putText(row, box, text, color)
    row.text:ClearAllPoints()
    row.text:SetPoint("LEFT", row.button, "TOPLEFT", box.text, -box.middle)
    row.text:SetWidth(box.room)
    row.text:SetText(text)
    W.ink(row.text, color)
end

local function paintRow(row, line, y)
    local E, I = sent.ENTRY, sent.ITEM
    local box = line.record and not line.item and not line.money and E or I
    row.line, row.y = line, y
    W.put(row.button, view.sheet, 0, y, sent.VIEW.width, box.height)
    row.right:SetText(box == E and describeTime(line.record.at) or "")
    if line.item then
        aimIcon(row, "bag", I.icon)
        putText(row, I, line.item.name .. (line.item.count > 1 and " ×" .. line.item.count or ""), S.qualityColor(line.item.quality) or sent.SOFT)
    elseif line.money then
        aimIcon(row, "coin", I.icon)
        putText(row, I, line.money, sent.SOFT)
    else
        aimIcon(row, line.parcel and "parcel" or "letter", E.icon)
        putText(row, E, line.record.to, sent.SOFT)
    end
    W.layoutBand(row.band, row.button, 0, box == E and E.band.y or 0, sent.VIEW.width, box == E and E.band.height or I.height)
    row.button:Show()
    return y + box.height
end

local function linkCursor()
    local chain = {}
    for index = 1, #lines do
        chain[index] = rows[index].button
    end
    G.chainRows(chain, { skin.leave.button })
end

local function ask(row)
    if not row or xiv.Ask.shown() then
        return
    end
    local record = row.line.record
    xiv.Ask.open({ owner = MailFrame, face = skin.face, back = row.button, text = tr("Delete this entry?"), yes = function()
        tDeleteItem(records(), record)
        open[record] = nil
        sent.update()
        aim(#lines > 0 and rows[math.min(row.index, #lines)].button or skin.leave.button)
    end })
end

local function toggle(record)
    open[record] = not open[record] or nil
    PlaySound(open[record] and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    sent.update()
end

local function newRow(index)
    local E, button = sent.ENTRY, CreateFrame("Button", nil, view.sheet)
    local row = { index = index, button = button, line = nil, y = 0, band = W.band(button, E.band.alpha, W.GOLD_BAND),
        icon = xiv.MailList.cut(button, "ARTWORK", "letter"), text = W.text(button, "LEFT", E.size, sent.SOFT),
        right = W.text(button, "RIGHT", E.size, sent.SOFT) }
    row.right:SetPoint("RIGHT", button, "TOPLEFT", E.right, -E.middle)
    W.showBand(row.band, false)

    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnEnter", function()
        if padStyle() and SmartNavigation.currentButton == button then
            listView.reveal(view, row.y, row.y + button:GetHeight())
        end
        W.showBand(row.band, true)
        showTip(row)
    end)
    button:SetScript("OnLeave", function()
        W.showBand(row.band, false)
        GameTooltip:Hide()
    end)
    button:SetScript("OnClick", function(_, key)
        if key == "RightButton" then
            ask(row)
        elseif row.line.parcel then
            toggle(row.line.record)
        end
    end)
    rows[index] = row
    return row
end

local function newKey(name, press)
    local button = CreateFrame("Button", name, panel)
    button:RegisterForClicks("AnyDown")
    button:SetScript("OnClick", press)
    return button
end

local function leave()
    if xiv.Ask.shown() then
        xiv.Ask.cancel()
    else
        sent.close()
    end
end

local function askCurrent()
    for index = 1, #lines do
        if rows[index].button == SmartNavigation.currentButton then
            ask(rows[index])
        end
    end
end

local function newLeave()
    local B, button = sent.BUTTON, CreateFrame("Button", nil, panel)
    button:SetNormalFontObject("GameFontNormal")
    button:SetText(tr("Close"))
    local art = G.dressButton(button)
    G.layoutButton(art, B.width)
    button:SetPoint("TOPLEFT", skin.face, "TOPLEFT", B.x, -B.y)
    button:SetScript("OnClick", sent.close)
    return art
end

local function build(face)
    local B, E, C = sent.BOX, sent.EMPTY, sent.COUNT
    panel = CreateFrame("Frame", nil, MailFrame)
    panel:SetFrameLevel(MailFrame:GetFrameLevel() + sent.LEVEL)
    panel:SetSize(B.width, B.height)
    panel:SetPoint("TOPLEFT", face, "TOPRIGHT", sent.GAP, 0)
    panel:EnableMouse(true)

    skin = G.dressPanel(panel, panel, {})
    G.addTitleLine(skin)
    skin.title = W.label(skin.face)
    G.dressClose(skin, newKey(sent.CLOSE, leave))
    newKey(sent.DELETE, askCurrent)
    for _, line in ipairs(sent.LINES) do
        W.layoutLine(W.line(skin.face, "ARTWORK"), skin.face, line[1], line[2], line[3], 1)
    end
    view = listView.new(panel, sent.VIEW)
    skin.leave = newLeave()
    skin.empty = W.text(skin.face, "CENTER", E.size, sent.FAINT)
    skin.empty:SetWordWrap(true)
    skin.empty:SetWidth(E.width)
    skin.empty:SetPoint("CENTER", skin.face, "TOPLEFT", B.width / 2, -E.y)
    skin.empty:SetText(tr("The last %1 letters this character sends are listed here, with the date, the recipient and what was attached. The text isn't kept.",
        sent.MOST))
    skin.count = G.newCount(skin.face)
    skin.count.fs:SetPoint("RIGHT", skin.face, "TOPLEFT", C.x, -C.y)
end

local function finish()
    if pending then
        table.insert(records(), 1, pending)
        records()[sent.MOST + 1] = nil
        pending = nil
        sent.update()
    end
end

local function drop()
    pending = nil
end

function sent.shown()
    return panel ~= nil and panel:IsShown()
end

function sent.face()
    return skin.face
end

function sent.prompts()
    return { { keys = { "PAD1" }, text = tr("Select") }, { keys = { "PAD3" }, text = DELETE, dim = #lines == 0 },
        { keys = { "PAD2" }, text = tr("Back") } }
end

function sent.update()
    if not sent.shown() then
        return
    end

    gather()
    local y, made = 0, #rows
    for index, line in ipairs(lines) do
        y = paintRow(rows[index] or newRow(index), line, y)
    end
    for index = #lines + 1, #rows do
        rows[index].button:Hide()
    end
    listView.fit(view, y)
    skin.empty:SetShown(#lines == 0)
    xiv.GlowText.set(skin.count, #records() .. "/" .. sent.MOST)
    linkCursor()
    if #rows > made and InputUtil.IsGamepadUIEnabled() then
        SmartNavigation:RefreshButtonGroups(MailFrame)
    end
end

function sent.open()
    if InCombatLockdown() then
        return
    end

    local first = panel == nil
    if first then
        build(xiv.Mail.face())
    end
    open = {}
    panel:Show()
    L.align(panel, "LEFT")
    G.layout(skin, sent.BOX.width, sent.BOX.height, tr("Sent Letter History"))
    listView.scroll(view, 0)
    sent.update()
    xiv.Binds.claim(sent.CLAIM, { PAD2 = sent.CLOSE, ESCAPE = sent.CLOSE, PAD3 = sent.DELETE }, false, true, false, true)
    xiv.Mail.refocus()
    if padStyle() then
        SmartNavigation:RefreshButtonGroups(MailFrame)
        aim(#lines > 0 and rows[1].button or skin.leave.button)
    end
end

function sent.close()
    if not sent.shown() then
        return
    end
    xiv.Ask.cancel()
    panel:Hide()
    GameTooltip:Hide()
    xiv.Binds.release(sent.CLAIM)
    xiv.Mail.refocus()
    if MailFrame:IsShown() then
        aim(opener)
    end
end

function sent.toggle(button)
    opener = button
    if sent.shown() then
        sent.close()
    else
        sent.open()
    end
end

function sent.setup()
    hooksecurefunc("SendMail", note)
    OpenMailFrame:HookScript("OnShow", sent.close)
    MailFrame:HookScript("OnHide", sent.close)
    xiv.on("MAIL_SEND_SUCCESS", finish)
    xiv.on("MAIL_FAILED", drop)
    xiv.on("PLAYER_REGEN_DISABLED", sent.close)
end
