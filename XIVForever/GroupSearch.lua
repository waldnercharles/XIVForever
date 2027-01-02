local _, xiv = ...

local tr = xiv.text

local search = {}
xiv.GroupSearch = search

search.VIEW = { x = 18, y = 138, width = 618, rows = 1, row = 346 }
search.HEADS = { y = 124, line = 132 }
search.ROUND = { x = 626, y = 94, size = 28, gap = 16 }
search.EMPTY = { y = 250, size = 14, width = 460 }
search.FOOT = { y = 503, gold = 499, invite = { x = 14, width = 170 }, tell = { x = 190, width = 150 } }
search.COUNT = { x = 552, y = 505, width = 90, height = 24, size = 14, refresh = { x = 534, y = 517, size = 28 } }
search.HIDDEN = { "CategoryDropdown", "ActivityDropdown", "RefreshButton", "SearchingSpinner", "OptionsButton", "SendMessageButton", "GroupInviteButton",
    "NoResultsFound", "Inset" }

local W, G, L, R, T, A = xiv.Window, xiv.GameWindow, xiv.CardList, xiv.GroupRow, xiv.GroupTiles, xiv.ActivityFilter
local content, sheet, calls = nil, nil, nil
local scale = 1
local rows, heads = {}, {}
local categories = {}
local tiles, name = {}, nil
local funnel, refresh, count, empty = nil, nil, nil, nil
local invite, tell = nil, nil
local category, picked = 0, {}
local waiting, failed = false, false
local chosen, subject = nil, nil

local function busy()
    return waiting or content.searching
end

local function locked()
    return C_ChatInfo.InChatMessagingLockdown()
end

local function pickedList()
    local activities = {}
    for activity in pairs(picked) do
        activities[#activities + 1] = activity
    end
    return activities
end

local function note()
    local activities = pickedList()
    if #activities == 1 then
        return R.activityName(C_LFGList.GetActivityInfoTable(activities[1]))
    elseif #activities > 1 then
        return tr("%1 activities", #activities)
    end
    return GetCVarBool("disableSuggestedLevelActivityFilter") and tr("Every level") or tr("Your level")
end

local function paintTiles()
    local shown = 0
    for index, id in ipairs(categories) do
        T.paint(tiles[index], id, id == category)
        shown = index
    end
    T.write(name, shown, search.ROUND.x - search.ROUND.size, category, category > 0 and T.categoryName(category) or "", category > 0 and note() or "")
    funnel:SetEnabled(category > 0)
    funnel:SetAlpha(category > 0 and 1 or T.OFF)
end

local function emptyText(total)
    if locked() then
        return tr("WoW hides the groups during this fight.")
    elseif busy() then
        return SEARCHING
    elseif category == 0 then
        return tr("Choose a category.")
    elseif failed then
        return LFG_LIST_SEARCH_FAILED
    end
    return total == 0 and tr("No groups found.") or ""
end

local function paintActions()
    local open = subject ~= nil and not subject.isDelisted and subject.leaderName ~= nil
    local leads = not IsInGroup() or UnitIsGroupLeader("player") or UnitIsGroupAssistant("player")
    invite.button:SetEnabled(open and leads and subject.numMembers == 1)
    tell.button:SetEnabled(open)
end

local function refreshState()
    local total = C_LFGList.GetFilteredSearchResults()
    local text = emptyText(total)
    empty:SetText(text)
    content.ScrollBox:SetAlpha(text == "" and 1 or 0)
    count:SetText(text == "" and total or 0)
    refresh:SetEnabled(not busy() and category > 0)
    refresh:SetAlpha(refresh:IsEnabled() and 1 or T.OFF)
    paintTiles()
    paintActions()
end

local function run()
    if busy() or category == 0 then
        return
    end
    local activities = pickedList()
    waiting, failed, chosen, subject = true, false, nil, nil
    C_LFGList.Search(category, 0, 0, nil, false, nil, #activities > 0 and activities or A.suited(category))
    refreshState()
end

local function pick(id)
    if busy() then
        return
    end
    category, picked = id, {}
    run()
end

function search.first()
    if category == 0 and categories[1] then
        pick(categories[1])
    end
end

local function openFilter()
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    A.open({ owner = calls.owner, face = calls.face, back = funnel, category = category, picked = picked, watch = calls.signal, apply = function(activities)
        picked = activities
        run()
    end })
end

local function light(row)
    W.showBand(row.band, row.lit or (chosen ~= nil and row.result == chosen))
end

local function choose(row)
    chosen, subject = row.result, row.info
    for _, other in pairs(rows) do
        light(other)
    end
    paintActions()
end

local function choosable(row)
    return not row.info.hasSelf and not row.info.isDelisted
end

local function newFace(card)
    for _, region in ipairs({ card:GetRegions() }) do
        xiv.park(region, xiv.hiddenParent)
    end
    local face = CreateFrame("Frame", nil, card)
    face:SetAllPoints(card)
    face:SetScale(1 / scale)
    return face
end

local function seatDelist(row)
    local O, button = R.OWN, row.card.DataDisplay.DelistButton
    button:SetScale(1 / scale)
    button:SetSize(O.delist.size, O.delist.size)
    button:ClearAllPoints()
    button:SetPoint("RIGHT", row.face, "RIGHT", -O.delist.right, 0)
end

local function dressDelist(card)
    local display, button = card.DataDisplay, card.DataDisplay.DelistButton
    for _, key in ipairs({ "Comment", "Solo", "RoleCount", "Enumerate", "PlayerCount" }) do
        xiv.park(display[key], xiv.hiddenParent)
    end
    for _, region in ipairs({ button:GetRegions() }) do
        region:SetAlpha(0)
    end
    G.lightRound(button, W.deal(button, "ARTWORK", "cross"))
end

local function newRow(card)
    local row = R.newRow(newFace(card), search.VIEW.width)
    row.card, row.lit, row.result, row.info = card, false, 0, nil
    dressDelist(card)
    seatDelist(row)
    card:HookScript("OnEnter", function()
        row.lit = true
        light(row)
        LFGBrowseSearchEntryTooltip:ClearAllPoints()
        LFGBrowseSearchEntryTooltip:SetPoint("TOPLEFT", calls.face, "TOPRIGHT", 0, 0)
        if choosable(row) then
            if InputUtil.IsGamepadUIEnabled() then
                choose(row)
            end
            calls.enter(row)
        end
    end)
    card:HookScript("OnLeave", function()
        row.lit = false
        light(row)
        calls.leave(row)
    end)
    card:SetScript("PostClick", function()
        if choosable(row) then
            choose(row)
        end
    end)
    for _, direction in ipairs({ SMART_NAV_INPUT_DIRECTION.UP, SMART_NAV_INPUT_DIRECTION.DOWN }) do
        G.aimCursor(card, direction, G.REACH)
    end
    return row
end

local function paint(card)
    if not card:IsShown() or locked() then
        return
    end
    local row = rows[card] or newRow(card)
    rows[card] = row
    row.result = card.resultID
    row.info = R.paint(row, card.resultID, card:GetElementData().data.index)
    if row.result == chosen then
        subject = row.info
    end
    light(row)
end

local function newHead(card)
    local H, F, face = R.HEAD, L.FOLD, newFace(card)
    local head = { fold = W.social(face, "ARTWORK", "fold"), title = W.text(face, "LEFT", H.size, L.FAINT) }
    W.put(head.fold, face, F.x, F.y, F.size, F.size)
    head.title:SetPoint("LEFT", face, "TOPLEFT", H.x, -H.height / 2)
    W.layoutLine(W.line(face, "BORDER"), face, 0, L.GROUP.line, search.VIEW.width, 1)
    card:HookScript("OnEnter", function()
        W.ink(head.title, L.CREAM)
    end)
    card:HookScript("OnLeave", function()
        W.ink(head.title, L.FAINT)
    end)
    card:HookScript("OnClick", function()
        head.fold:SetRotation(card:GetElementData():IsCollapsed() and L.FOLD.shut or 0)
    end)
    return head
end

local function paintHead(card, node)
    local kind = node.data.dividerType
    if not kind then
        return
    end
    local head = heads[card] or newHead(card)
    heads[card] = head
    head.title:SetText(kind == LFGVanillaBrowseDividerType.CategorySolo and LFG_LIST_CATEGORY_SOLO_PLAYERS or LFG_LIST_CATEGORY_GROUPS)
    head.fold:SetRotation(node:IsCollapsed() and L.FOLD.shut or 0)
end

local function seatBox()
    local V, box = search.VIEW, content.ScrollBox
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", sheet, "TOPLEFT", V.x / scale, -V.y / scale)
    box:SetPoint("BOTTOMRIGHT", sheet, "TOPLEFT", (V.x + V.width) / scale, -(V.y + V.row) / scale)
end

local function dressBox()
    local box, seating = content.ScrollBox, false
    scale = R.ROW.height / 72
    box:SetScale(scale)
    seatBox()
    L.dressBar(content.ScrollBar, sheet, search.VIEW)
    hooksecurefunc(box, "SetPoint", function()
        if not seating then
            seating = true
            seatBox()
            seating = false
        end
    end)
    hooksecurefunc("LFGBrowseSearchEntry_Update", paint)
    ScrollUtil.AddInitializedFrameCallback(box, function(_, card, node)
        paintHead(card, node)
    end, search)
end

local function newTitle(text, x, justify)
    local title = W.text(sheet, justify or "LEFT", L.HEADS.size, L.FAINT)
    title:SetPoint(justify or "LEFT", sheet, "TOPLEFT", search.VIEW.x + x, -search.HEADS.y)
    title:SetText(text)
end

local function newHeads()
    local V, H = search.VIEW, search.HEADS
    newTitle(tr("Activity"), R.ROW.title.x)
    newTitle(ROLE, R.CHIP.x)
    newTitle(LEVEL, R.LEVEL.x)
    newTitle(LEADER, R.LEADER.x)
    W.layoutLine(W.line(sheet, "ARTWORK"), sheet, V.x - 5, H.line, V.width + 18, 1)
end

local function newRound(x, y, size, icon, text, click)
    local button = CreateFrame("Button", nil, sheet)
    button:SetSize(size, size)
    button:SetPoint("CENTER", sheet, "TOPLEFT", x, -y)
    G.lightRound(button, icon(button))
    button:SetScript("OnClick", click)
    button:HookScript("OnEnter", function()
        GameTooltip:SetOwner(button, "ANCHOR_TOP")
        GameTooltip:SetText(text)
        GameTooltip:Show()
    end)
    button:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return button
end

local function newFoot()
    local F, C, S = search.FOOT, search.COUNT, search.ROUND
    invite = G.newButton(sheet, tr("Invite to Party"), { x = F.invite.x, y = F.gold, width = F.invite.width }, true, function()
        C_PartyInfo.InviteUnit(subject.leaderName)
    end)
    tell = G.newButton(sheet, SEND_MESSAGE, { x = F.tell.x, y = F.y, width = F.tell.width }, false, function()
        ChatFrameUtil.SendTell(subject.leaderName)
    end)
    for _, art in ipairs({ invite, tell }) do
        SmartNavigation_ClearIgnoreStatus(art.button)
    end

    refresh = newRound(C.refresh.x, C.refresh.y, C.refresh.size, function(button)
        return W.finder(button, "ARTWORK", "refresh")
    end, LFG_LIST_SEARCH_AGAIN, function()
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        run()
    end)
    funnel = newRound(S.x, S.y, S.size, function(button)
        return W.social(button, "ARTWORK", "filter")
    end, LFGBROWSE_ACTIVITY_HEADER_DEFAULT, openFilter)
    W.layoutInset(W.field(sheet, "ARTWORK", "field"), sheet, C.x, C.y, C.width, C.height, 1)
    count = W.text(sheet, "RIGHT", C.size, L.CREAM)
    count:SetPoint("RIGHT", sheet, "TOPLEFT", C.x + C.width - 10, -(C.y + C.height / 2))
end

local function newTiles()
    categories = C_LFGList.GetAvailableCategories()
    for index = #tiles + 1, #categories do
        local button = CreateFrame("Button", nil, sheet)
        local tile = T.dress(button, name)
        T.seat(tile, sheet, index)
        button:SetScript("OnClick", function()
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            pick(tile.category)
        end)
        tiles[index] = tile
    end
    for index, tile in ipairs(tiles) do
        tile.button:SetShown(index <= #categories)
    end
end

local function follow(_, activities)
    local about = activities and R.describe(activities)
    if about and about.category > 0 then
        category, picked = about.category, {}
        for _, activity in ipairs(activities) do
            picked[activity] = true
        end
        refreshState()
    end
end

function search.button()
    for card, row in pairs(rows) do
        if row.info and card:IsVisible() and choosable(row) and card:GetElementData().data.index == 1 then
            return card
        end
    end
    for index, tile in ipairs(tiles) do
        if categories[index] == category then
            return tile.button
        end
    end
    return tiles[1] and tiles[1].button
end

function search.dress(page, own, asked)
    content, sheet, calls = page, own, asked
    for _, key in ipairs(search.HIDDEN) do
        if content[key] then
            xiv.park(content[key], xiv.hiddenParent)
        end
    end
    name = T.newName(sheet)
    newHeads()
    newFoot()
    empty = W.text(sheet, "CENTER", search.EMPTY.size, L.FAINT)
    empty:SetWidth(search.EMPTY.width)
    empty:SetWordWrap(true)
    empty:SetPoint("CENTER", sheet, "TOPLEFT", search.VIEW.x + search.VIEW.width / 2, -search.EMPTY.y)
    newTiles()
    dressBox()

    hooksecurefunc(content, "SetSelectedSearchActivities", follow)
    hooksecurefunc(content, "UpdateResults", refreshState)
    content:HookScript("OnShow", function()
        newTiles()
        refreshState()
    end)
    xiv.on("LFG_LIST_SEARCH_RESULTS_RECEIVED", function()
        waiting = false
        refreshState()
    end)
    xiv.on("LFG_LIST_SEARCH_FAILED", function()
        waiting, failed = false, true
        refreshState()
    end)
    xiv.on("GROUP_ROSTER_UPDATE", paintActions)
    refreshState()
end
