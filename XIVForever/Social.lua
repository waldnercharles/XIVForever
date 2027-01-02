local _, xiv = ...

local tr = xiv.text

local social = {}
xiv.Social = social

social.PREFIX = "social"
social.BOX = { width = 662, height = 548 }
social.TABS = { left = 46, right = 616, overlap = 6, top = 44, shoulder = { 29, 633, y = 56 } }
social.BAR = { x = 12, y = 26, content = 71 }
social.TAG = { right = 594, y = 23, size = 12, icon = 20, gap = 4 }
social.SEARCH = { x = 18, y = 74, width = 220, height = 24 }
social.FILTER = { x = 256, y = 86, size = 28, reset = { x = 9, y = 9 } }
social.ONLINE = { x = 640, y = 86, size = 12 }
social.FOOT = { x = 13, y = 490, width = 636 }
social.BUTTONS = { x = 14, y = 503, width = 140, gap = 4, pad = 32 }
social.LISTS = { "FriendsList", "RecentAlliesList", "FriendRequestsList" }
social.FEATURED = { x = 18, y = 104, width = 618, rows = 1, row = 378 }
social.ORDER = { [SocialUITabType.RaidList] = 1, [SocialUITabType.Friends] = 2, [SocialUITabType.RecentAllies] = 3, [SocialUITabType.QuickJoin] = 4,
    [SocialUITabType.FriendRequests] = 5, [SocialUITabType.RecruitAFriend] = 6 }
social.NAMES = { [SocialUITabType.RaidList] = tr("Party Members"), [SocialUITabType.FriendRequests] = tr("Requests") }

local W, G, F, L, K = xiv.Window, xiv.GameWindow, xiv.Field, xiv.CardList, xiv.WindowKeys
local frame, skin = nil, nil
local tabs, shown = {}, {}
local pages, sheets = {}, {}
local tag, online = nil, nil
local keys, prompts = nil, nil
local searches, actions = {}, {}
local onCard, picked = false, nil

local function padStyle()
    return InputUtil.IsGamepadUIEnabled()
end

local function signal()
    if not frame:IsShown() then
        return
    end
    if not padStyle() or xiv.SocialSides.asking() then
        prompts.row:Hide()
        return
    end
    if xiv.Ask.shown() then
        K.dropTabs(keys)
        G.showPrompts(prompts, xiv.Ask.prompts())
        return
    end
    K.holdTabs(keys)
    local menu = onCard or xiv.PartyPage.onSeat()
    G.showPrompts(prompts, { { keys = { "PAD1" }, text = menu and tr("Options") or ACTION_LABEL_SELECT }, { keys = { "PAD2" }, text = CLOSE } })
end

local function enterCard(row)
    if not row.page.kind.class then
        return
    end
    onCard, picked = true, row
    K.aim(keys, row.card)
    signal()
end

local function leaveCard()
    onCard = false
    K.drop(keys)
    signal()
end

local function seatMenu()
    L.seatMenu(picked.face, picked.page.kind.class)
end

local function newTab(button)
    for _, region in ipairs({ button:GetRegions() }) do
        xiv.park(region, xiv.hiddenParent)
    end
    local tab = G.newTab(button)
    button:HookScript("OnEnter", function()
        if not button.disabledReason then
            GameTooltip:Hide()
        end
    end)
    G.keepFromCursor(button)
    tabs[button] = tab
    return tab
end

local function byOrder(a, b)
    return social.ORDER[a.kind] < social.ORDER[b.kind]
end

local function nameOf(tab)
    local name = social.NAMES[tab.kind] or tab.parent.tabData.tabName
    local waiting = tab.kind == SocialUITabType.FriendRequests and BNGetNumFriendInvites() or 0
    return waiting > 0 and name .. " (" .. waiting .. ")" or name
end

local function linkTabs(selected)
    local before, after = nil, nil
    for index, tab in ipairs(shown) do
        if tab.parent:IsEnabled() and index < selected then
            before = tab.parent
        elseif tab.parent:IsEnabled() and index > selected and not after then
            after = tab.parent
        end
    end
    K.link(keys, before, after)
end

local function paintTabs()
    if not frame.selectedTab then
        return
    end
    wipe(shown)
    for button in frame:EnumerateTabs() do
        local tab = tabs[button] or newTab(button)
        tab.kind = button.tabData.tabType
        shown[#shown + 1] = tab
    end
    table.sort(shown, byOrder)
    for _, tab in ipairs(shown) do
        tab.label:SetText(nameOf(tab))
    end
    G.layoutTabs(skin.face, shown, social.TABS)

    local selected = 1
    for index, tab in ipairs(shown) do
        local on = tab.kind == frame.selectedTab
        G.paintTab(tab, on, tab.parent:IsEnabled())
        if on then
            selected = index
        end
    end
    linkTabs(selected)
end

local function paintTag()
    local T, button = social.TAG, frame.BattleNetBar.ControlsContainer
    local connected = BNConnected()
    tag.label:SetShown(BNFeaturesEnabled())
    tag.label:SetText(connected and BNet_GetBattleTagSelf() or SOCIAL_UI_BATTLE_NET_UNAVAILABLE_NOTICE)
    W.ink(tag.label, connected and L.CREAM or L.FAINT)
    W.setSocial(tag.icon, connected and xiv.SocialList.PRESENCE[SocialUIUtil.GetPresenceTypeSelf()] or "offline")
    button.OnlineStatusDropdown:SetSize(T.icon, T.icon)
end

local function dressTag()
    local T, bar = social.TAG, frame.BattleNetBar
    local controls = bar.ControlsContainer
    local status, display, menu = controls.OnlineStatusDropdown, controls.PersonalBattleTagDisplay, controls.BattleNetMenuButton
    bar.Background:SetAlpha(0)
    controls.BattleNetBackground:SetAlpha(0)
    xiv.park(menu.Icon, xiv.hiddenParent)
    G.dressRound(menu, skin.face, "gear")

    tag = { label = W.text(skin.face, "RIGHT", T.size, L.CREAM), icon = W.social(status, "ARTWORK", "online") }
    tag.label:SetPoint("RIGHT", skin.face, "TOPLEFT", T.right, -T.y)
    for _, part in ipairs({ status.Background, status.Arrow, status.Text }) do
        xiv.park(part, xiv.hiddenParent)
    end
    status:ClearAllPoints()
    status:SetPoint("RIGHT", tag.label, "LEFT", -T.gap, 0)
    G.lightRound(status, tag.icon)

    xiv.park(display.DisplayText, xiv.hiddenParent)
    for _, button in ipairs({ display.CopyBattleTagToClipboardButton, display.BattleNetUnavailableNoticeButton }) do
        for _, region in ipairs({ button:GetRegions() }) do
            region:SetAlpha(0)
        end
        button:ClearAllPoints()
        button:SetAllPoints(tag.label)
        button:HookScript("OnEnter", function()
            tag.label:SetAlpha(0.7)
        end)
        button:HookScript("OnLeave", function()
            tag.label:SetAlpha(1)
        end)
    end
    hooksecurefunc(controls, "FullRefresh", paintTag)
end

local function dressFilter(content, sheet)
    local X, S = social.FILTER, social.SEARCH
    local box, filter = content.FilterBar.SearchBar, content.FilterBar.SearchFilterDropdown
    box.Background:SetAlpha(0)
    box.searchIcon:SetAlpha(0)
    searches[#searches + 1] = { field = F.search(box), sheet = sheet, filter = filter }
    xiv.park(filter.Background, xiv.hiddenParent)
    xiv.park(filter.Text, xiv.hiddenParent)
    G.lightRound(filter, W.social(filter, "ARTWORK", "filter"))
    filter.ResetButton:ClearAllPoints()
    filter.ResetButton:SetPoint("CENTER", filter, "CENTER", X.reset.x, X.reset.y)
    F.put(searches[#searches].field, sheet, S.x, S.y, S.width, S.height)

    local D = SMART_NAV_INPUT_DIRECTION
    G.steerCursor(box, D.RIGHT, filter)
    G.steerCursor(filter, D.LEFT, box)
    G.steerCursor(filter, D.UP, frame.BattleNetBar.ControlsContainer.OnlineStatusDropdown)
    G.steerCursor(box, D.UP, frame.BattleNetBar.ControlsContainer.OnlineStatusDropdown)
end

local function placeFilters()
    local X, S = social.FILTER, social.SEARCH
    for _, search in ipairs(searches) do
        F.put(search.field, search.sheet, S.x, S.y, S.width, S.height)
        search.filter:SetSize(X.size, X.size)
        search.filter:ClearAllPoints()
        search.filter:SetPoint("CENTER", search.sheet, "TOPLEFT", X.x, -X.y)
    end
end

local function placeActions()
    local B = social.BUTTONS
    for _, row in ipairs(actions) do
        local x = B.x
        for _, art in ipairs(row) do
            local width = math.max(B.width, art.button:GetFontString():GetUnboundedStringWidth() + B.pad)
            G.layoutButton(art, width)
            G.centerLabel(art)
            art.button:ClearAllPoints()
            art.button:SetPoint("TOPLEFT", row.sheet, "TOPLEFT", x, -B.y)
            x = x + width + B.gap
        end
    end
end

local function friendTarget(account)
    local index = BNGetFriendIndex(account.bnetAccountID)
    return index and FriendsListUtil.GetBattleNetFriendGameAccountInfoIfExactlyOneDirectInviteTargetExists(index)
end

local function invite(page)
    local data = page.subject
    if data.characterData then
        C_PartyInfo.InviteUnit(data.characterData.fullName)
        return
    end
    local target = friendTarget(data.accountInfo)
    if target then
        FriendsListUtil.InviteOrRequestToJoin(target.playerGuid, target.gameAccountID)
    end
end

local function whisper(page)
    local data = page.subject
    if data.characterData then
        ChatFrameUtil.SendTell(data.characterData.fullName)
    else
        ChatFrameUtil.SendBNetTell(FriendsListUtil.GetFriendAccountNameText(data.accountInfo))
    end
end

local function paintOnline()
    local total, here = BNGetNumFriends()
    online:SetText(tr("Online: %1/%2", here, total))
end

local function paintActions(page)
    if not page.invite then
        return
    end
    local data = page.subject
    local here = data ~= nil and (data.stateData or data.accountInfo.gameAccountInfo).isOnline
    page.whisper.button:SetEnabled(here)
    page.invite.button:SetEnabled(here and (data.characterData ~= nil or friendTarget(data.accountInfo) ~= nil))
end

local function newAction(sheet, text, run)
    local B = social.BUTTONS
    local art = G.newButton(sheet, text, { x = B.x, y = B.y, width = B.width }, false, run)
    SmartNavigation_ClearIgnoreStatus(art.button)
    return art
end

local function newSheet(content)
    local X, sheet = social.FOOT, CreateFrame("Frame", nil, content)
    sheet:SetAllPoints(skin.face)
    W.layoutLine(W.line(sheet, "ARTWORK"), sheet, X.x, X.y, X.width, 1)
    sheets[content] = sheet
    return sheet
end

local function dressContacts(content)
    local sheet = newSheet(content)
    content.TopDivider:SetAlpha(0)
    content.BottomDivider:SetAlpha(0)
    dressFilter(content, sheet)
    actions[#actions + 1] = { sheet = sheet, G.dressButton(content.ActionButton) }
    return sheet
end

local function dressList(name)
    local content = frame[name]
    local sheet, page = dressContacts(content), nil
    page = L.dress(content, sheet, xiv.SocialList.KINDS[name], { enter = enterCard, leave = leaveCard, changed = function()
        if page then
            paintActions(page)
        end
        if name == "FriendsList" then
            paintOnline()
        end
    end })
    pages[name] = page
    if not page.kind.class then
        return
    end

    local row = actions[#actions]
    page.invite = newAction(sheet, tr("Invite to Party"), function()
        invite(page)
    end)
    page.whisper = newAction(sheet, WHISPER, function()
        whisper(page)
    end)
    row[2], row[3] = page.invite, page.whisper
    paintActions(page)
end

local function dressQuickJoin(content)
    local X, sheet = social.FEATURED, dressContacts(content)
    content.ScrollBox:ClearAllPoints()
    W.put(content.ScrollBox, sheet, X.x, X.y, X.width, X.row)
    L.dressBar(content.ScrollBar, sheet, X)
end

local function firstButton()
    if frame.selectedTab == SocialUITabType.RaidList then
        return xiv.PartyPage.first()
    end
    for _, page in pairs(pages) do
        if page.content:IsShown() then
            for _, card in ipairs(page.found) do
                if not card:GetElementData():GetData().headerText then
                    return card
                end
            end
            return page.content.FilterBar:IsShown() and page.content.FilterBar.SearchBar or page.content.ActionButton
        end
    end
    return nil
end

local function aim()
    if not frame:IsShown() or not padStyle() or InCombatLockdown() or xiv.Ask.shown() then
        return
    end
    local button = firstButton()
    if button then
        SmartNavigation:SetTargetButtonForFrame(frame, button)
    end
end

local function dress()
    local B, X = social.BOX, social.BAR
    skin = G.dress(frame, G.frameArt(frame))
    frame:SetSize(B.width, B.height)
    frame.BattleNetBar:ClearAllPoints()
    frame.BattleNetBar:SetPoint("TOPLEFT", frame, "TOPLEFT", X.x, -X.y)
    keys = K.new("Social", skin, social.TABS.shoulder, seatMenu)
    prompts = G.newPrompts(skin, skin.face)
    dressTag()

    for _, name in ipairs(social.LISTS) do
        dressList(name)
    end
    online = W.text(sheets[frame.FriendsList], "RIGHT", social.ONLINE.size, L.FAINT)
    online:SetPoint("RIGHT", sheets[frame.FriendsList], "TOPLEFT", social.ONLINE.x, -social.ONLINE.y)
    if frame.QuickJoinFrame then
        dressQuickJoin(frame.QuickJoinFrame)
    end
    xiv.PartyPage.dress(skin, frame.RaidFrame, newSheet(frame.RaidFrame), { signal = signal, turn = aim })
    xiv.SocialSides.dress(frame, skin.face, signal)
    hooksecurefunc(frame, "RefreshTabStates", paintTabs)
end

function social.apply()
    if skin then
        G.rescale(frame, social.PREFIX)
        xiv.SocialSides.scale(xiv.Layout.scale(social.PREFIX))
    end
end

local function open()
    G.layout(skin, social.BOX.width, social.BOX.height, tr("Social"))
    social.apply()
    placeFilters()
    placeActions()
    K.showShoulders(keys)
    onCard = false
    signal()
end

local function close()
    K.close(keys)
end

function social.needs()
    if xiv.setting("social") ~= "ffxiv" then
        return tr("Change %1 from Default to use this setting.", tr("Social"))
    end
    return nil
end

local function setup()
    if social.needs() then
        return
    end

    frame = SocialUIFrame
    dress()
    social.apply()
    frame:HookScript("OnShow", open)
    frame:HookScript("OnHide", close)
    for content in pairs(sheets) do
        content:HookScript("OnShow", function()
            C_Timer.After(0, aim)
        end)
    end
    EventRegistry:RegisterCallback("TextSizeManager.OnTextScaleUpdated", function()
        placeFilters()
        placeActions()
    end, social)
    for _, event in ipairs({ "BN_FRIEND_INVITE_ADDED", "BN_FRIEND_INVITE_REMOVED", "BN_FRIEND_INVITE_LIST_INITIALIZED" }) do
        xiv.on(event, paintTabs)
    end
end

xiv.on("PLAYER_LOGIN", setup)
