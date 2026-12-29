local _, xiv = ...

local tr = xiv.text

local mail = {}
xiv.Mail = mail

mail.PREFIX = "mail"
mail.ROOM = 100
mail.INBOX, mail.EDITOR = 1, 2
mail.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
mail.WHITE = { 1, 1, 1 }
mail.SOFT = { 0.8, 0.8, 0.8 }
mail.FAINT = { 160 / 255, 160 / 255, 160 / 255 }
mail.SHORT = { 1, 0.35, 0.3 }
mail.WASH = { 193 / 255, 134 / 255, 66 / 255 }
mail.READ = 0.7
mail.LIT = { one = 22 / 255, both = 30 / 255 }
mail.BOX = { width = 348, height = 449 }
mail.TABS = { left = 12, right = 14, overlap = 10, top = 37 }
mail.LINE = { x = 10, top = 59, foot = 389 }
mail.LIST = { x = 12, y = 65, empty = 220 }
mail.ROW = { width = 312, height = 46, band = 40, left = 46, right = 304, top = 11.5, bottom = 30, small = 12, size = 14, room = 256, gap = 8,
    icon = { x = 11, y = 4, size = 32 }, dash = { y = 38, height = 8, period = 6 } }
mail.PAGE = { size = 12, x = 174, y = 418, reach = 34, key = 22, arrow = 10, off = 0.35 }
mail.TAKE = { x = 14, y = 404, width = 112 }
mail.COUNT = { x = 324, y = 418 }
mail.FULL = { x = -44, y = 20, size = 12 }

local W, G, S, cursor = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.SlotCursor
local letter, editor = xiv.Letter, xiv.LetterEditor
local frame, inbox = nil, nil
local skin, page = nil, nil
local rows = {}
local tabs = {}
local arrows = {}

local function newWash(button)
    local wash = button:CreateTexture(nil, "BACKGROUND")
    wash:SetColorTexture(mail.WASH[1], mail.WASH[2], mail.WASH[3])
    W.put(wash, button, 0, 0, mail.ROW.width, mail.ROW.band)
    wash:SetAlpha(0)
    return wash
end

local function paintWash(row)
    local alpha = 0
    if row.open and row.over then
        alpha = mail.LIT.both
    elseif row.open or row.over then
        alpha = mail.LIT.one
    end
    row.wash:SetAlpha(alpha)
end

local function dressRow(index)
    local R, name = mail.ROW, "MailItem" .. index
    local item = _G[name]
    local button = item.Button
    for _, region in ipairs({ item:GetRegions() }) do
        xiv.park(region, xiv.hiddenParent)
    end
    xiv.park(_G[name .. "ExpireTime"], xiv.hiddenParent)
    for _, region in ipairs({ button:GetRegions() }) do
        if region ~= button.Icon then
            xiv.park(region, xiv.hiddenParent)
        end
    end

    local row = {
        item = item,
        button = button,
        icon = letter.newIcon(button, "ARTWORK"),
        game = S.newRowIcon(button, button.Icon),
        wash = newWash(button),
        open = false,
        over = false,
        sender = W.text(button, "LEFT", R.small, mail.CREAM),
        left = W.text(button, "RIGHT", R.small, mail.WHITE),
        subject = W.text(button, "LEFT", R.size, mail.WHITE),
        owed = W.text(button, "RIGHT", R.small, mail.WHITE),
        dash = W.tiled(button, "ARTWORK", "Dashes", "REPEAT", "CLAMP"),
    }
    W.put(row.icon, button, R.icon.x, R.icon.y, R.icon.size, R.icon.size)
    W.put(row.dash, button, 0, R.dash.y, R.width, R.dash.height)
    row.dash:SetTexCoord(0, R.width / R.dash.period, 0, 1)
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

local function placeRow(row, index)
    local L, R = mail.LIST, mail.ROW
    W.put(row.item, page, L.x, L.y + (index - 1) * R.height, R.width, R.height)
    W.put(row.button, row.item, 0, 0, R.width, R.height)
    S.placeRowIcon(row.game, row.button, R.icon.y, R.icon.size, R.icon.x)
end

local function timeLeft(days)
    if days >= 1 then
        return string.format(DAYS_ABBR, math.floor(days))
    end
    return SecondsToTime(math.floor(days * 24 * 60 * 60))
end

local function dimmed(color, read)
    local shade = read and mail.READ or 1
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

local function paintRow(row)
    if not row.button:IsShown() then
        return
    end

    local R, entry = mail.ROW, letter.describe(row.button.index)
    paintIcon(row, entry)
    row.open = inbox.openMailID == row.button.index
    paintWash(row)
    row.sender:SetText(entry.sender)
    W.ink(row.sender, dimmed(mail.CREAM, entry.read))
    row.left:SetText(timeLeft(entry.days))
    W.ink(row.left, dimmed(entry.days < 1 and mail.SHORT or mail.WHITE, entry.read))
    row.sender:SetWidth(R.right - R.left - R.gap - row.left:GetStringWidth())

    local color = entry.cod > GetMoney() and mail.SHORT or mail.CREAM
    row.owed:SetText(entry.cod > 0 and COD .. " " .. xiv.Money.signed(entry.cod, R.small, color) or "")
    W.ink(row.owed, color)
    local owed = entry.cod > 0 and row.owed:GetStringWidth() + R.gap or 0
    row.subject:SetText(entry.subject)
    W.ink(row.subject, dimmed(mail.WHITE, entry.read))
    row.subject:SetWidth(R.right - R.left - owed)
end

local function openRows()
    local open = {}
    for _, row in ipairs(rows) do
        if row.button:IsShown() then
            open[#open + 1] = row.button
        end
    end
    return open
end

local function paintFoot()
    local count, total = GetInboxNumItems()
    local pages = math.max(1, math.ceil(count / #rows))
    xiv.GlowText.set(page.count, total .. "/" .. mail.ROOM)
    page.at:SetText(inbox.pageNum .. "/" .. pages)
    page.at:SetShown(pages > 1)
    G.paintPages(arrows, mail.PAGE, pages > 1)
    page.empty:SetShown(count == 0)
end

local function arrangeInbox()
    if not inbox:IsVisible() then
        return
    end
    for index, row in ipairs(rows) do
        placeRow(row, index)
        paintRow(row)
    end
    paintFoot()
    G.chainRows(openRows(), {})
end

local function writing()
    return frame.activeSubFrame == SendMailFrame
end

local function layoutTabs()
    local shown, T = {}, mail.TABS
    for index, tab in ipairs(tabs) do
        if tab.parent:IsShown() then
            shown[#shown + 1] = tab
        end
        G.paintTab(tab, index == (writing() and mail.EDITOR or mail.INBOX), true)
    end
    local right = frame:GetWidth() - T.right
    G.layoutTabs(skin.face, shown, { left = T.left, right = #shown > 1 and right or right / 2, overlap = T.overlap, top = T.top })
end

local function showShoulders()
    G.showShoulders(skin, frame.TabIndicators:IsShown())
end

local function same(entries)
    return entries
end

local function dressPrompts()
    if not skin.prompted and inbox.gamepadFooter and SendMailFrame.gamepadFooter then
        skin.prompted = true
        G.dressPrompts({ face = skin.face }, inbox.gamepadFooter.inputLegend, same)
        G.dressPrompts({ face = skin.face }, SendMailFrame.gamepadFooter.inputLegend, same)
    end
end

local function arrange()
    if not frame:IsShown() then
        return
    end

    local width, height = mail.BOX.width, mail.BOX.height
    if writing() then
        width, height = editor.size()
    end
    G.layout(skin, width, height, tr("Moogle Delivery Service"))
    G.rescale(frame, mail.PREFIX)
    W.layoutLine(skin.line, skin.face, mail.LINE.x, mail.LINE.top, width - 2 * mail.LINE.x, 1)
    layoutTabs()
    showShoulders()
    dressPrompts()
    arrangeInbox()
    editor.arrange()
end

local function dressInbox()
    local P, C, E = mail.PAGE, mail.COUNT, mail.TAKE
    page = CreateFrame("Frame", nil, inbox)
    page:SetAllPoints(skin.face)
    for _, region in ipairs({ inbox:GetRegions() }) do
        region:SetAlpha(0)
    end
    for index = 1, INBOXITEMS_TO_DISPLAY do
        rows[index] = dressRow(index)
    end

    W.layoutLine(W.line(page, "ARTWORK"), page, mail.LINE.x, mail.LINE.foot, mail.BOX.width - 2 * mail.LINE.x, 1)
    arrows = G.dressPages(page, P, { prev = inbox.PrevPageButton, next = inbox.NextPageButton, prevKey = inbox.PageTurnIndicatorLeft,
        nextKey = inbox.PageTurnIndicatorRight })
    page.at = W.text(page, "CENTER", P.size, mail.SOFT)
    page.at:SetPoint("CENTER", page, "TOPLEFT", P.x, -P.y)
    page.count = G.newCount(page)
    page.count.fs:SetPoint("RIGHT", page, "TOPLEFT", C.x, -C.y)
    page.empty = W.text(page, "CENTER", mail.ROW.size, mail.FAINT)
    page.empty:SetText(tr("You have no letters."))
    page.empty:SetPoint("CENTER", page, "TOPLEFT", mail.BOX.width / 2, -mail.LIST.empty)

    G.layoutButton(G.dressButton(inbox.OpenAllMail), E.width)
    inbox.OpenAllMail:ClearAllPoints()
    inbox.OpenAllMail:SetPoint("TOPLEFT", page, "TOPLEFT", E.x, -E.y)
end

local function dressWarning()
    local F = mail.FULL
    for _, region in ipairs({ InboxTooMuchMail:GetRegions() }) do
        if region ~= InboxTooMuchMailText then
            region:SetAlpha(0)
        end
    end
    W.font(InboxTooMuchMailText, F.size)
    W.ink(InboxTooMuchMailText, mail.SHORT)
    InboxTooMuchMailText:ClearAllPoints()
    InboxTooMuchMailText:SetPoint("RIGHT", InboxTooMuchMail, "RIGHT", 0, 0)
    InboxTooMuchMail:SetSize(InboxTooMuchMailText:GetStringWidth(), F.size)
    InboxTooMuchMail:ClearAllPoints()
    InboxTooMuchMail:SetPoint("RIGHT", skin.face, "TOPRIGHT", F.x, -F.y)
    frame.trialError:ClearAllPoints()
    frame.trialError:SetPoint("CENTER", skin.face, "TOP", mail.BOX.width / 4, -(mail.TABS.top + G.TAB.middle))
    frame.trialError:SetWidth(mail.BOX.width / 2)
end

local function dress()
    skin = G.dress(frame, G.frameArt(frame, frame.trialError))
    skin.line = W.line(skin.face, "ARTWORK")
    tabs = { G.dressTab(MailFrameTab1, INBOX, layoutTabs), G.dressTab(MailFrameTab2, SENDMAIL, layoutTabs) }
    G.dressShoulders(skin, showShoulders)
    G.watchScrollHint()
    G.layoutPanel(skin, mail.BOX.width, mail.BOX.height)
    dressInbox()
    dressWarning()
    editor.dress(skin.face)
end

local function tipLetter(button)
    local entry = letter.describe(button.index)
    if xiv.setting("money") == "gil" and (entry.money > 0 or entry.cod > 0) then
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        if entry.items == 1 then
            GameTooltip:SetInboxItem(button.index)
        elseif entry.items > 1 then
            GameTooltip:AddLine(MAIL_MULTIPLE_ITEMS .. " (" .. entry.items .. ")")
        end
        if entry.money > 0 then
            letter.tipMoney(ENCLOSED_MONEY, entry.money)
        else
            letter.tipMoney(COD_AMOUNT, entry.cod, true)
        end
    elseif entry.items == 0 and entry.money == 0 then
        GameTooltip:AddLine(entry.subject, 1, 1, 1, true)
    end
    GameTooltip:AddDoubleLine(InboxItemCanDelete(button.index) and TIME_UNTIL_DELETED or TIME_UNTIL_RETURNED, timeLeft(entry.days),
        nil, nil, nil, 1, 1, 1)
    GameTooltip:Show()
    cursor.dockBeside(skin.face, button, GameTooltip)
end

function mail.apply()
    if skin then
        arrange()
        letter.apply()
    end
end

function mail.needs()
    if xiv.setting("mail") ~= "ffxiv" then
        return tr("Off while %1 is set to Default.", tr("Mail"))
    end
    return nil
end

function mail.setup()
    if mail.needs() then
        return
    end
    frame, inbox = MailFrame, InboxFrame
    dress()
    letter.setup()

    hooksecurefunc("MailFrameTab_OnClick", arrange)
    hooksecurefunc("SendMailFrame_Update", arrange)
    hooksecurefunc("InboxFrameItem_OnEnter", tipLetter)
    hooksecurefunc(inbox, "Update", arrangeInbox)
    xiv.on("PLAYER_MONEY", arrangeInbox)
end

xiv.on("PLAYER_LOGIN", mail.setup)
