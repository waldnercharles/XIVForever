local _, xiv = ...

local tr = xiv.text

local mail = {}
xiv.Mail = mail

mail.PREFIX = "mail"
mail.ROOM = 100
mail.INBOX, mail.EDITOR = 1, 2
mail.SOFT = { 0.8, 0.8, 0.8 }
mail.FAINT = { 160 / 255, 160 / 255, 160 / 255 }
mail.SHORT = { 1, 0.35, 0.3 }
mail.BOX = { width = 348, height = 449 }
mail.TABS = { left = 12, right = 14, overlap = 10, top = 37 }
mail.LINE = { x = 10, top = 59, foot = 389 }
mail.LIST = { x = 12, y = 65, empty = 220 }
mail.PAGE = { size = 12, x = 174, y = 418, reach = 34, key = 22, arrow = 10, off = 0.35 }
mail.TAKE = { x = 14, y = 404, width = 112 }
mail.COUNT = { x = 324, y = 418 }
mail.FULL = { x = -44, y = 20, size = 12 }

local W, G = xiv.Window, xiv.GameWindow
local letter, editor, mailRow, list, sent = xiv.Letter, xiv.LetterEditor, xiv.MailRow, xiv.MailList, xiv.SentMail
local frame, inbox = nil, nil
local skin, page = nil, nil
local foot = nil
local reprompt = nil
local rows = {}
local tabs = {}
local arrows = {}

local function dressRow(index)
    local name = "MailItem" .. index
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

    local row = mailRow.new(button, button.Icon)
    row.item = item
    return row
end

local function placeRow(row, index)
    local L, R = mail.LIST, mailRow.BOX
    W.put(row.item, page, L.x, L.y + (index - 1) * R.height, R.width, R.height)
    mailRow.place(row, row.item, 0, 0)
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

local function arrangePage()
    for index, row in ipairs(rows) do
        placeRow(row, index)
        if row.button:IsShown() then
            mailRow.paint(row, letter.describe(row.button.index), inbox.openMailID == row.button.index)
        end
    end
    paintFoot()
    G.chainRows(openRows(), {})
end

local function showOpenAll(listed)
    local button, visible = inbox.OpenAllMail, not listed and not InputUtil.IsGamepadUIEnabled()
    button:Show()
    button:SetAlpha(visible and 1 or 0)
    button:EnableMouse(visible)
    if not InCombatLockdown() then
        if visible then
            SmartNavigation_ClearIgnoreStatus(button)
        else
            G.keepFromCursor(button)
        end
    end
end

local function arrangeInbox()
    if not inbox:IsVisible() then
        return
    end
    page:SetShown(not list.shown())
    showOpenAll(list.shown())
    if list.shown() then
        G.paintPages(arrows, mail.PAGE, false)
        list.update()
    else
        arrangePage()
    end
end

local function writing()
    return frame.activeSubFrame == SendMailFrame
end

local function listing()
    return list.shown() and not writing()
end

local function layoutTabs()
    local shown, T, hidden = {}, mail.TABS, listing()
    for index, tab in ipairs(tabs) do
        if tab.parent:IsShown() then
            shown[#shown + 1] = tab
        end
        tab.parent:SetAlpha(hidden and 0 or 1)
        tab.parent:EnableMouse(not hidden)
        G.paintTab(tab, index == (writing() and mail.EDITOR or mail.INBOX), true)
    end
    local right = frame:GetWidth() - T.right
    G.layoutTabs(skin.face, shown, { left = T.left, right = #shown > 1 and right or right / 2, overlap = T.overlap, top = T.top })
end

local function showShoulders()
    G.showShoulders(skin, frame.TabIndicators:IsShown() and not sent.shown(), listing() and list.TABS.keys or nil)
    list.keys()
end

local function same(entries)
    return entries
end

local function inboxPrompts(entries)
    if sent.shown() then
        return sent.prompts()
    elseif list.shown() and MailFrameTab2:IsShown() then
        table.insert(entries, #entries, { keys = { list.WRITE }, text = tr("New Letter") })
    end
    return entries
end

local function dressPrompts()
    if not foot and inbox.gamepadFooter and SendMailFrame.gamepadFooter then
        foot = { face = skin.face }
        reprompt = G.dressPrompts(foot, inbox.gamepadFooter.inputLegend, inboxPrompts)
        G.dressPrompts({ face = skin.face }, SendMailFrame.gamepadFooter.inputLegend, same)
    elseif foot then
        reprompt()
    end
end

local function placeWarnings()
    local T, F = list.TRIAL, mail.FULL
    frame.trialError:ClearAllPoints()
    if listing() then
        frame.trialError:SetPoint("LEFT", skin.face, "TOPLEFT", T.x, -T.y)
        frame.trialError:SetWidth(T.width)
    else
        frame.trialError:SetPoint("CENTER", skin.face, "TOP", mail.BOX.width / 4, -(mail.TABS.top + G.TAB.middle))
        frame.trialError:SetWidth(mail.BOX.width / 2)
    end
    InboxTooMuchMailText:ClearAllPoints()
    InboxTooMuchMailText:SetPoint("RIGHT", InboxTooMuchMail, "RIGHT", 0, 0)
    InboxTooMuchMail:SetSize(InboxTooMuchMailText:GetStringWidth(), F.size)
    InboxTooMuchMail:ClearAllPoints()
    InboxTooMuchMail:SetPoint("RIGHT", skin.face, "TOPRIGHT", F.x, -F.y)
end

local function size()
    if writing() then
        return editor.size()
    end
    local box = list.shown() and list.BOX or mail.BOX
    return box.width, box.height
end

local function arrange()
    if not frame:IsShown() then
        return
    end

    local width, height = size()
    G.layout(skin, width, height, tr("Moogle Delivery Service"))
    G.rescale(frame, mail.PREFIX)
    W.layoutLine(skin.line, skin.face, mail.LINE.x, listing() and list.LINE.top or mail.LINE.top, width - 2 * mail.LINE.x, 1)
    layoutTabs()
    placeWarnings()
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
    page.empty = W.text(page, "CENTER", mailRow.BOX.size, mail.FAINT)
    page.empty:SetText(tr("You have no letters."))
    page.empty:SetPoint("CENTER", page, "TOPLEFT", mail.BOX.width / 2, -mail.LIST.empty)

    G.layoutButton(G.dressButton(inbox.OpenAllMail), E.width)
    inbox.OpenAllMail:ClearAllPoints()
    inbox.OpenAllMail:SetPoint("TOPLEFT", page, "TOPLEFT", E.x, -E.y)
end

local function dressWarning()
    for _, region in ipairs({ InboxTooMuchMail:GetRegions() }) do
        if region ~= InboxTooMuchMailText then
            region:SetAlpha(0)
        end
    end
    W.font(InboxTooMuchMailText, mail.FULL.size)
    W.ink(InboxTooMuchMailText, mail.SHORT)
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
    mailRow.tip(button, button.index, skin.face, false)
end

local function turnTo()
    arrange()
    list.focus()
end

local function toPages()
    list.detach()
    arrange()
end

local function toList()
    list.attach()
    arrange()
    list.focus()
end

function mail.face()
    return skin.face
end

function mail.refocus()
    showShoulders()
    dressPrompts()
    if foot then
        G.movePrompts(foot.prompts, sent.shown() and sent.face() or skin.face)
    end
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
    sent.setup()
    list.setup(skin)
    if not InCombatLockdown() then
        list.attach()
    end

    frame:HookScript("OnShow", list.open)
    hooksecurefunc("MailFrameTab_OnClick", turnTo)
    hooksecurefunc("SendMailFrame_Update", arrange)
    hooksecurefunc("InboxFrameItem_OnEnter", tipLetter)
    hooksecurefunc(inbox, "Update", arrangeInbox)
    xiv.on("PLAYER_MONEY", arrangeInbox)
    xiv.on("MAIL_INBOX_UPDATE", list.arrive)
    xiv.on("PLAYER_REGEN_DISABLED", toPages)
    xiv.on("PLAYER_REGEN_ENABLED", toList)
end

xiv.on("PLAYER_LOGIN", mail.setup)
