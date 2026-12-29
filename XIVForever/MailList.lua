local _, xiv = ...

local tr = xiv.text

local list = {}
xiv.MailList = list

list.CLAIM = "mail-list"
list.NEXT, list.PREV = "XIVMailF", "XIVMailB"
list.LETTER, list.INBOX = "XIVForeverMailNew", "XIVForeverMailInbox"
list.BEFORE, list.AFTER = "XIVForeverMailTabBefore", "XIVForeverMailTabAfter"
list.WRITE = "PAD4"
list.BOX = { width = 348, height = 544 }
list.FAINT = { 160 / 255, 160 / 255, 160 / 255 }
list.LINE = { x = 10, top = 84, foot = 488 }
list.NEW = { x = 14, y = 36, width = 100 }
list.ROUND = { y = 33, size = 28, sent = 116, all = 146, filter = 302, off = 0.4 }
list.TABS = { left = 12, right = 334, overlap = 10, top = 61, icon = 16, at = { 0, 13 }, badge = 16, badgeAt = { 7, 5 }, count = 99,
    middle = 12, keys = 65.5 }
list.VIEW = { x = 12, y = 90, width = 312, height = 396, thumb = 324, thumbWidth = 8, step = 46 }
list.HEAD = { width = 310, height = 24, left = 24, right = 16, text = 25, middle = 12, size = 12, color = { 0, 0, 0 } }
list.EMPTY = { y = 288, size = 14, width = 280 }
list.COUNT = { x = 324, y = 520 }
list.TRIAL = { x = 14, y = 520, width = 220 }
list.SHEET = { file = "MailList", w = 512, h = 128 }
list.ART = {
    left = { 0, 48, 0, 48 }, middle = { 48, 432, 0, 48 }, right = { 432, 464, 0, 48 },
    sent = { 0, 56, 50, 106 }, all = { 58, 114, 50, 106 }, filter = { 116, 172, 50, 106 }, filterOn = { 174, 230, 50, 106 },
    player = { 232, 264, 50, 82 }, world = { 266, 298, 50, 82 }, staff = { 300, 332, 50, 82 }, badge = { 334, 374, 50, 90 },
    letter = { 376, 432, 50, 90 }, parcel = { 434, 490, 50, 90 }, bag = { 232, 272, 86, 126 }, coin = { 274, 314, 86, 126 },
}
list.FROM = { "player", "world", "staff" }

local W, G, letter, mailRow, listView = xiv.Window, xiv.GameWindow, xiv.Letter, xiv.MailRow, xiv.ListView
local inbox = nil
local skin = nil
local attic = nil
local holder = nil
local view = nil
local tools = {}
local tabs = {}
local rows = {}
local heads = {}
local shown = {}
local on = false
local tab = 1
local unopened = false
local settled = false
local kept = { index = 0, fresh = false }
local fresh = {}
local place = nil
local spot = 1
local claimed = nil

function list.cut(parent, layer, name, sublevel)
    local sheet = list.SHEET
    return W.cut(parent, layer, sheet.file, sheet.w, sheet.h, list.ART[name], sublevel)
end

local function padStyle()
    return InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
end

local function aim(button)
    if padStyle() then
        SmartNavigation:SetTargetButtonForFrame(MailFrame, button)
    end
end

local function rowButton(index)
    if #shown > 0 then
        return rows[math.min(index, #shown)].button
    end
    return tools.new.button:IsShown() and tools.new.button or tools.sent
end

local function tipWords(button, words)
    button:HookScript("OnEnter", function()
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetText(words)
        GameTooltip:Show()
    end)
    button:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

local function newPresser(name, parent, target)
    local button = CreateFrame("Button", name, parent, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyUp")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("type", "click")
    button:SetAttribute("clickbutton", target)
    return button
end

local function placeTool(button, x, art)
    local R = list.ROUND
    W.put(button, holder, x, R.y, R.size, R.size)
    G.lightRound(button, art)
end

local function newTools()
    local N, R = list.NEW, list.ROUND
    local new = newPresser(list.LETTER, holder, MailFrameTab2)
    new:SetNormalFontObject("GameFontNormal")
    new:SetText(xiv.sense("New", "letter"))
    tools.new = G.dressButton(new)
    G.layoutButton(tools.new, N.width)
    new:SetPoint("TOPLEFT", holder, "TOPLEFT", N.x, -N.y)

    tools.sent = newPresser(nil, holder, OpenMailFrame.CloseButton)
    placeTool(tools.sent, R.sent, list.cut(tools.sent, "ARTWORK", "sent"))
    tipWords(tools.sent, tr("Sent Letter History"))
    tools.sent:HookScript("OnClick", xiv.SentMail.toggle)

    tools.all = newPresser(nil, holder, inbox.OpenAllMail)
    placeTool(tools.all, R.all, list.cut(tools.all, "ARTWORK", "all"))
    tipWords(tools.all, OPEN_ALL_MAIL_BUTTON)

    tools.filter = CreateFrame("Button", nil, holder)
    tools.off, tools.on = list.cut(tools.filter, "ARTWORK", "filter"), list.cut(tools.filter, "ARTWORK", "filterOn")
    placeTool(tools.filter, R.filter, tools.off)
    G.lightRound(tools.filter, tools.on)
    tipWords(tools.filter, tr("Display only unread letters or packages."))
    tools.filter:SetScript("OnClick", function()
        unopened = not unopened
        PlaySound(unopened and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
        list.update()
    end)
end

local function choose(index)
    if index == tab then
        return
    end
    tab, settled = index, true
    listView.scroll(view, 0)
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    list.update()
    aim(rowButton(1))
end

local function newTurn(name, step)
    local button = CreateFrame("Button", name, holder)
    button:RegisterForClicks("AnyDown")
    button:SetScript("OnClick", function()
        choose((tab - 1 + step) % #tabs + 1)
    end)
end

local function newTabs()
    local T, names = list.TABS, { player = tr("Letters from Players"), world = tr("Purchases & Rewards"), staff = tr("Letters from GMs") }
    for index, from in ipairs(list.FROM) do
        local button = CreateFrame("Button", nil, holder)
        local art = G.newTab(button)
        art.icon, art.at = list.cut(button, "OVERLAY", from), T.at
        art.icon:SetSize(T.icon, T.icon)
        art.badge = list.cut(button, "OVERLAY", "badge", 1)
        art.badge:SetSize(T.badge, T.badge)
        art.count = G.newCount(button)
        art.count.fs:SetPoint("RIGHT", button, "TOPLEFT", T.count, -T.middle)
        tipWords(button, names[from])
        button:SetScript("OnClick", function()
            choose(index)
        end)
        G.keepFromCursor(button)
        tabs[index] = art
    end
    newTurn(list.BEFORE, -1)
    newTurn(list.AFTER, 1)
end

local function newHead(index)
    local H = list.HEAD
    local head = CreateFrame("Frame", nil, view.sheet)
    head:SetSize(H.width, H.height)
    W.put(list.cut(head, "ARTWORK", "left"), head, 0, 0, H.left, H.height)
    W.put(list.cut(head, "ARTWORK", "middle"), head, H.left, 0, H.width - H.left - H.right, H.height)
    W.put(list.cut(head, "ARTWORK", "right"), head, H.width - H.right, 0, H.right, H.height)
    local text = W.text(head, "LEFT", H.size, H.color)
    text:SetShadowColor(0, 0, 0, 0)
    text:SetPoint("LEFT", head, "TOPLEFT", H.text, -H.middle)
    heads[index] = { frame = head, text = text }
    return heads[index]
end

local function newRow(index)
    local D = SMART_NAV_INPUT_DIRECTION
    local button = CreateFrame("Button", nil, view.sheet, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyUp")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("type", "macro")

    local row = mailRow.new(button, button:CreateTexture(nil, "BORDER"))
    row.entry, row.top, row.y = nil, 0, 0
    rows[index] = row
    button:HookScript("OnEnter", function()
        if padStyle() and SmartNavigation.currentButton == button then
            spot = index
            listView.reveal(view, row.top, row.y + mailRow.BOX.height)
        end
        mailRow.tip(button, row.entry.index, skin.face, true)
    end)
    button:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    button:HookScript("PostClick", function()
        place, settled = index, true
    end)
    G.steerCursor(button, D.LEFT, true)
    G.steerCursor(button, D.RIGHT, true)
    return row
end

local function openText(index)
    local each = INBOXITEMS_TO_DISPLAY
    local turns = math.ceil(index / each) - inbox.pageNum
    local turn = "/click " .. (turns > 0 and list.NEXT or list.PREV) .. "\n"
    return string.rep(turn, math.abs(turns)) .. "/click MailItem" .. (index - 1) % each + 1 .. "Button"
end

local function gather()
    local open, entries = inbox.openMailID or 0, {}
    if open ~= kept.index then
        kept = { index = open, fresh = fresh[open] == true }
    end
    fresh = {}
    for index = 1, GetInboxNumItems() do
        local entry = letter.describe(index)
        entry.from = letter.from(entry)
        entry.fresh = not entry.read or index == kept.index and kept.fresh
        fresh[index] = entry.fresh
        entries[index] = entry
    end
    return entries
end

local function tally(entries)
    local counts = {}
    for index, from in ipairs(list.FROM) do
        counts[index] = { all = 0, fresh = 0 }
        for _, entry in ipairs(entries) do
            if entry.from == from then
                counts[index].all = counts[index].all + 1
                counts[index].fresh = counts[index].fresh + (entry.read and 0 or 1)
            end
        end
    end
    return counts
end

local function settle(counts)
    if settled then
        return
    end
    for _, kind in ipairs({ "fresh", "all" }) do
        for index, count in ipairs(counts) do
            if count[kind] > 0 then
                tab = index
                return
            end
        end
    end
    tab = 1
end

local function sort(entries)
    local groups = { { name = tr("Unopened"), entries = {} }, { name = tr("Opened"), entries = {} } }
    for _, entry in ipairs(entries) do
        local waiting = entry.fresh or entry.items > 0 or entry.money > 0
        if entry.from == list.FROM[tab] and (waiting or not unopened) then
            table.insert(groups[entry.fresh and 1 or 2].entries, entry)
        end
    end
    return groups
end

local function putRow(row, entry, top, y)
    row.entry, row.top, row.y = entry, top, y
    mailRow.place(row, view.sheet, 0, y)
    mailRow.paint(row, entry, inbox.openMailID == entry.index)
    row.button:SetAttribute("macrotext", openText(entry.index))
    row.button:Show()
end

local function layoutList(groups)
    local H, y, headed, made = list.HEAD, 0, 0, #rows
    shown = {}
    for _, group in ipairs(groups) do
        local top = y
        if #group.entries > 0 then
            headed = headed + 1
            local head = heads[headed] or newHead(headed)
            head.text:SetText(group.name)
            head.frame:SetPoint("TOPLEFT", view.sheet, "TOPLEFT", 0, -y)
            head.frame:Show()
            y = y + H.height
        end
        for _, entry in ipairs(group.entries) do
            local at = #shown + 1
            shown[at] = rows[at] or newRow(at)
            putRow(shown[at], entry, top, y)
            y = y + mailRow.BOX.height
            top = y
        end
    end
    for index = headed + 1, #heads do
        heads[index].frame:Hide()
    end
    for index = #shown + 1, #rows do
        rows[index].button:Hide()
    end
    listView.fit(view, y)
    if #rows > made and InputUtil.IsGamepadUIEnabled() then
        SmartNavigation:RefreshButtonGroups(MailFrame)
    end
end

local function paintTabs(counts)
    local T, draw = list.TABS, xiv.MenuView.draw
    G.layoutTabs(holder, tabs, T)
    for index, art in ipairs(tabs) do
        local count = counts[index].fresh
        G.paintTab(art, index == tab, true)
        draw.placeCenter(art.badge, art.parent, art.parent:GetWidth() / 2 + T.badgeAt[1], T.badgeAt[2])
        art.badge:SetShown(count > 0)
        xiv.GlowText.set(art.count, count > 0 and tostring(count) or "")
    end
end

local function paintTools()
    tools.off:SetShown(not unopened)
    tools.on:SetShown(unopened)
    tools.new.button:SetShown(MailFrameTab2:IsShown())
    tools.all:SetEnabled(inbox.OpenAllMail:IsEnabled())
    tools.all:SetAlpha(inbox.OpenAllMail:IsEnabled() and 1 or list.ROUND.off)
end

local function linkCursor()
    local D, bar = SMART_NAV_INPUT_DIRECTION, {}
    for _, button in ipairs({ tools.new.button, tools.sent, tools.all, tools.filter }) do
        if button:IsShown() and button:IsEnabled() then
            bar[#bar + 1] = button
        end
    end
    for index, button in ipairs(bar) do
        G.steerCursor(button, D.UP, true)
        G.steerCursor(button, D.DOWN, #shown > 0 and rows[1].button or true)
        G.steerCursor(button, D.LEFT, bar[index - 1] or true)
        G.steerCursor(button, D.RIGHT, bar[index + 1] or true)
    end
    for index, row in ipairs(shown) do
        G.steerCursor(row.button, D.UP, index > 1 and rows[index - 1].button or bar[1])
        G.steerCursor(row.button, D.DOWN, index < #shown and rows[index + 1].button or true)
    end
end

local function keepCursor()
    if not on or not padStyle() or SmartNavigation:GetActiveFrame() ~= MailFrame or OpenMailFrame:IsShown() then
        return
    end
    if place then
        aim(rowButton(place))
        place = nil
        return
    end
    for index = #shown + 1, #rows do
        if rows[index].button == SmartNavigation.currentButton then
            aim(rowButton(#shown))
        end
    end
end

local function build()
    local C, E, N = list.COUNT, list.EMPTY, list.LINE
    attic = CreateFrame("Frame")
    attic:Hide()
    holder = CreateFrame("Frame", nil, attic)
    holder:SetSize(list.BOX.width, list.BOX.height)
    newPresser(list.NEXT, holder, inbox.NextPageButton)
    newPresser(list.PREV, holder, inbox.PrevPageButton)
    newPresser(list.INBOX, UIParent, MailFrameTab1)
    newTools()
    newTabs()

    view = listView.new(holder, list.VIEW)
    W.layoutLine(W.line(holder, "ARTWORK"), holder, N.x, N.foot, list.BOX.width - 2 * N.x, 1)
    holder.count = G.newCount(holder)
    holder.count.fs:SetPoint("RIGHT", holder, "TOPLEFT", C.x, -C.y)
    holder.empty = W.text(holder, "CENTER", E.size, list.FAINT)
    holder.empty:SetWordWrap(true)
    holder.empty:SetWidth(E.width)
    holder.empty:SetPoint("CENTER", holder, "TOPLEFT", list.BOX.width / 2, -E.y)

    G.watchEnabled(inbox.OpenAllMail, function(enabled)
        settled = settled or not enabled
        if on and not InCombatLockdown() then
            paintTools()
            linkCursor()
        end
    end)
    hooksecurefunc(SmartNavigation, "SetActiveFrame", keepCursor)
end

function list.shown()
    return on
end

local function keysFor()
    if not on or not MailFrame.TabIndicators:IsShown() or xiv.SentMail.shown() then
        return nil
    elseif not holder:IsVisible() then
        return "write"
    end
    return MailFrameTab2:IsShown() and "list" or "read"
end

function list.keys()
    local wanted = keysFor()
    if wanted == claimed then
        return
    end

    claimed = wanted
    if not wanted then
        xiv.Binds.release(list.CLAIM)
        return
    end
    local keys = { PADLSHOULDER = list.INBOX }
    if wanted ~= "write" then
        keys = { PADLSHOULDER = list.BEFORE, PADRSHOULDER = list.AFTER, [list.WRITE] = wanted == "list" and list.LETTER or nil }
    end
    xiv.Binds.claim(list.CLAIM, keys, false, true, false, true)
end

function list.update()
    if not on or not holder:IsVisible() then
        return
    end

    local entries = gather()
    local counts = tally(entries)
    settle(counts)
    layoutList(sort(entries))
    paintTabs(counts)
    paintTools()
    linkCursor()
    holder.empty:SetText(unopened and tr("You have no unopened letters or packages.") or tr("You have no letters."))
    holder.empty:SetShown(#shown == 0)
    xiv.GlowText.set(holder.count, select(2, GetInboxNumItems()) .. "/" .. xiv.Mail.ROOM)
    keepCursor()
end

function list.focus()
    if on and holder:IsVisible() then
        aim(rowButton(spot))
    end
end

function list.arrive()
    if on and holder:IsVisible() and not settled and GetInboxNumItems() > 0 then
        list.update()
        settled = true
        aim(rowButton(1))
    end
end

function list.open()
    settled, unopened, place, spot, tab = false, false, nil, 1, 1
    if on then
        listView.scroll(view, 0)
    end
end

function list.attach()
    if on then
        return
    end
    if not holder then
        build()
    end

    on = true
    for index = 1, INBOXITEMS_TO_DISPLAY do
        xiv.park(_G["MailItem" .. index], xiv.hiddenParent)
    end
    holder:SetParent(inbox)
    holder:SetFrameLevel(inbox:GetFrameLevel() + 2)
    holder:SetPoint("TOPLEFT", skin.face, "TOPLEFT", 0, 0)
    if InputUtil.IsGamepadUIEnabled() then
        SmartNavigation:RefreshButtonGroups(MailFrame)
    end
end

function list.detach()
    if not on then
        return
    end

    local reading = holder:IsVisible()
    for _, row in ipairs(shown) do
        if GameTooltip:IsOwned(row.button) then
            GameTooltip:Hide()
        end
    end
    on = false
    list.keys()
    holder:SetParent(attic)
    holder:ClearAllPoints()
    for index = 1, INBOXITEMS_TO_DISPLAY do
        xiv.unpark(_G["MailItem" .. index])
    end
    if reading and padStyle() then
        SmartNavigation:RefreshButtonGroups(MailFrame)
        aim(MailItem1Button)
    end
end

function list.setup(owner)
    inbox, skin = InboxFrame, owner
end
