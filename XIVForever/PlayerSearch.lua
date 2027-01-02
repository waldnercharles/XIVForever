local _, xiv = ...

local tr = xiv.text

local players = {}
xiv.PlayerSearch = players

players.TALL = 69
players.FIELD = { x = 18, y = 74, width = 300, height = 24 }
players.FIND = { x = 326, y = 72, width = 100 }
players.FILTER = { x = 448, y = 86, size = 28, reset = { x = 9, y = 9 } }
players.FOUND = { x = 640, y = 86, size = 12 }
players.FOOT = { y = 503, invite = { x = 14, width = 150 }, tell = { x = 168, width = 140 } }

local W, G, F, L = xiv.Window, xiv.GameWindow, xiv.Field, xiv.CardList
local content, sheet, page = nil, nil, nil
local field, filter, find, found = nil, nil, nil, nil
local invite, tell = nil, nil

local function read(element)
    return element.info
end

local function paint(row, data)
    row.key = data.fullName
    row.texts.name:SetText(data.fullName)
    L.paintClass(row, data.filename, data.level, true)
    row.texts.race:SetText(data.raceStr)
    row.texts.place:SetText(data.area)
    row.texts.guild:SetText(data.fullGuildName)
    return true
end

players.KIND = {
    class = 176, status = false, empty = tr("Search for players by name, level, class or zone."), paint = paint, read = read, skips = L.never, head = L.never, waits = L.never,
    columns = {
        { key = "name", title = NAME, x = 8, width = 162, size = 14 },
        { key = "race", title = RACE, x = 244, width = 88, size = 12 },
        { key = "place", title = tr("Location"), x = 338, width = 132, size = 12 },
        { key = "guild", title = GUILD, x = 476, width = 138, size = 12 },
    },
    scale = function(V)
        return V.row / players.TALL
    end,
}

local function paintActions()
    local other = page.subject ~= nil and page.subject.fullName ~= GetUnitName("player")
    invite.button:SetEnabled(other)
    tell.button:SetEnabled(other)
end

local function changed()
    found:SetText(tr("Players Found: %1", (select(2, C_FriendList.GetNumWhoResults()))))
    if page then
        paintActions()
    end
end

function players.place()
    local S, X, B = players.FIELD, players.FILTER, players.FIND
    F.put(field, sheet, S.x, S.y, S.width, S.height)
    filter:SetSize(X.size, X.size)
    filter:ClearAllPoints()
    filter:SetPoint("CENTER", sheet, "TOPLEFT", X.x, -X.y)
    find.button:ClearAllPoints()
    find.button:SetPoint("TOPLEFT", sheet, "TOPLEFT", B.x, -B.y)
end

local function dressTop()
    local box, button, X = content.EditBox, content.WhoSearch, players.FILTER
    field, filter = F.search(box), content.FilterDropdown
    for _, frame in ipairs({ box, button }) do
        frame:SetFrameStrata(content:GetFrameStrata())
        frame:SetFrameLevel(sheet:GetFrameLevel() + 2)
    end
    xiv.park(button.Icon, xiv.hiddenParent)
    button:SetNormalFontObject("GameFontNormal")
    button:SetText(SEARCH)
    find = G.dressButton(button)
    G.layoutButton(find, players.FIND.width)

    xiv.park(filter.Background, xiv.hiddenParent)
    xiv.park(filter.Text, xiv.hiddenParent)
    G.lightRound(filter, W.social(filter, "ARTWORK", "filter"))
    filter.ResetButton:ClearAllPoints()
    filter.ResetButton:SetPoint("CENTER", filter, "CENTER", X.reset.x, X.reset.y)
    found = W.text(sheet, "RIGHT", players.FOUND.size, L.FAINT)
    found:SetPoint("RIGHT", sheet, "TOPLEFT", players.FOUND.x, -players.FOUND.y)
end

local function newFoot()
    local P = players.FOOT
    invite = G.newButton(sheet, tr("Invite to Party"), { x = P.invite.x, y = P.y, width = P.invite.width }, false, function()
        C_PartyInfo.InviteUnit(page.subject.fullName)
    end)
    tell = G.newButton(sheet, WHISPER, { x = P.tell.x, y = P.y, width = P.tell.width }, false, function()
        ChatFrameUtil.SendTell(page.subject.fullName)
    end)
    for _, art in ipairs({ invite, tell }) do
        SmartNavigation_ClearIgnoreStatus(art.button)
    end
end

function players.button()
    return page.found[1] or content.EditBox
end

function players.dress(own, face, calls)
    content, sheet = own, face
    xiv.park(content.WhoFrameTotals, xiv.hiddenParent)
    dressTop()
    newFoot()
    page = L.dress(content, sheet, players.KIND, { enter = calls.enter, leave = calls.leave, changed = changed })
    page.empty:Show()
    players.place()
    changed()
    content:HookScript("OnShow", players.place)
    return page
end
