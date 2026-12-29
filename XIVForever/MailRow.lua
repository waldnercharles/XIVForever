local _, xiv = ...

local mailRow = {}
xiv.MailRow = mailRow

mailRow.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
mailRow.WHITE = { 1, 1, 1 }
mailRow.SHORT = { 1, 0.35, 0.3 }
mailRow.WASH = { 193 / 255, 134 / 255, 66 / 255 }
mailRow.READ = 0.7
mailRow.LIT = { one = 22 / 255, both = 30 / 255 }
mailRow.BOX = { width = 312, height = 46, band = 40, left = 46, right = 304, top = 11.5, bottom = 30, small = 12, size = 14, gap = 8 }
mailRow.ICON = { x = 11, y = 4, size = 32 }
mailRow.DASH = { y = 38, height = 8, period = 6 }

local W, S, cursor, letter = xiv.Window, xiv.ItemSlot, xiv.SlotCursor, xiv.Letter

local function paintWash(row)
    local alpha = 0
    if row.open and row.over then
        alpha = mailRow.LIT.both
    elseif row.open or row.over then
        alpha = mailRow.LIT.one
    end
    row.wash:SetAlpha(alpha)
end

local function newWash(button)
    local wash = button:CreateTexture(nil, "BACKGROUND")
    wash:SetColorTexture(mailRow.WASH[1], mailRow.WASH[2], mailRow.WASH[3])
    W.put(wash, button, 0, 0, mailRow.BOX.width, mailRow.BOX.band)
    wash:SetAlpha(0)
    return wash
end

function mailRow.new(button, icon)
    local R, I, D = mailRow.BOX, mailRow.ICON, mailRow.DASH
    local row = {
        button = button,
        icon = letter.newIcon(button, "ARTWORK"),
        game = S.newRowIcon(button, icon),
        wash = newWash(button),
        open = false,
        over = false,
        sender = W.text(button, "LEFT", R.small, mailRow.CREAM),
        left = W.text(button, "RIGHT", R.small, mailRow.WHITE),
        subject = W.text(button, "LEFT", R.size, mailRow.WHITE),
        owed = W.text(button, "RIGHT", R.small, mailRow.WHITE),
        dash = W.tiled(button, "ARTWORK", "Dashes", "REPEAT", "CLAMP"),
    }
    W.put(row.icon, button, I.x, I.y, I.size, I.size)
    W.put(row.dash, button, 0, D.y, R.width, D.height)
    row.dash:SetTexCoord(0, R.width / D.period, 0, 1)
    row.sender:SetPoint("LEFT", button, "TOPLEFT", R.left, -R.top)
    row.left:SetPoint("RIGHT", button, "TOPLEFT", R.right, -R.top)
    row.subject:SetPoint("LEFT", button, "TOPLEFT", R.left, -R.bottom)
    row.owed:SetPoint("RIGHT", button, "TOPLEFT", R.right, -R.bottom)

    button:HookScript("OnEnter", function()
        row.over = true
        paintWash(row)
    end)
    for _, script in ipairs({ "OnLeave", "OnHide" }) do
        button:HookScript(script, function()
            row.over = false
            paintWash(row)
        end)
    end
    return row
end

function mailRow.place(row, parent, x, y)
    local R, I = mailRow.BOX, mailRow.ICON
    W.put(row.button, parent, x, y, R.width, R.height)
    S.placeRowIcon(row.game, row.button, I.y, I.size, I.x)
end

local function timeLeft(days)
    if days >= 1 then
        return string.format(DAYS_ABBR, math.floor(days))
    end
    return SecondsToTime(math.floor(days * 24 * 60 * 60))
end

local function dimmed(color, read)
    local shade = read and mailRow.READ or 1
    return { color[1] * shade, color[2] * shade, color[3] * shade }
end

local function paintIcon(row, entry)
    local game = xiv.setting("mailIcons") == "wow"
    row.icon:SetShown(not game)
    for _, layer in ipairs(row.game.layers) do
        layer:SetShown(game)
    end
    row.game.frame:SetShown(game)
    if game then
        S.paintRowIcon(row.game, entry.icon)
    else
        letter.setIcon(row.icon, entry)
    end
end

function mailRow.paint(row, entry, open)
    local R = mailRow.BOX
    paintIcon(row, entry)
    row.open = open
    paintWash(row)
    row.sender:SetText(entry.sender)
    W.ink(row.sender, dimmed(mailRow.CREAM, entry.read))
    row.left:SetText(timeLeft(entry.days))
    W.ink(row.left, dimmed(entry.days < 1 and mailRow.SHORT or mailRow.WHITE, entry.read))
    row.sender:SetWidth(R.right - R.left - R.gap - row.left:GetStringWidth())

    local color = entry.cod > GetMoney() and mailRow.SHORT or mailRow.CREAM
    row.owed:SetText(entry.cod > 0 and COD .. " " .. xiv.Money.signed(entry.cod, R.small, color) or "")
    W.ink(row.owed, color)
    local owed = entry.cod > 0 and row.owed:GetStringWidth() + R.gap or 0
    row.subject:SetText(entry.subject)
    W.ink(row.subject, dimmed(mailRow.WHITE, entry.read))
    row.subject:SetWidth(R.right - R.left - owed)
end

local function tipParcel(button, index, entry)
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    if entry.items == 1 then
        GameTooltip:SetInboxItem(index)
    elseif entry.items > 1 then
        GameTooltip:AddLine(MAIL_MULTIPLE_ITEMS .. " (" .. entry.items .. ")")
    end
    if entry.money > 0 then
        letter.tipMoney(ENCLOSED_MONEY, entry.money)
    elseif entry.cod > 0 then
        letter.tipMoney(COD_AMOUNT, entry.cod, true)
    end
end

function mailRow.tip(button, index, face, ours)
    local entry = letter.describe(index)
    local priced = entry.money > 0 or entry.cod > 0
    if ours or priced and xiv.setting("money") == "gil" then
        tipParcel(button, index, entry)
    end
    if entry.items == 0 and entry.money == 0 then
        GameTooltip:AddLine(entry.subject, 1, 1, 1, true)
    end
    GameTooltip:AddDoubleLine(InboxItemCanDelete(index) and TIME_UNTIL_DELETED or TIME_UNTIL_RETURNED, timeLeft(entry.days),
        nil, nil, nil, 1, 1, 1)
    GameTooltip:Show()
    cursor.dockBeside(face, button, GameTooltip)
end
