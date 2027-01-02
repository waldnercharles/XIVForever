local _, xiv = ...

local tr = xiv.text

local list = {}
xiv.SocialList = list

list.CARD = { base = 70, room = 1071.5 }
list.ANSWER = { size = 22, right = 8, gap = 6 }

list.PRESENCE = {
    [Enum.SocialUIPresenceType.Unknown] = "offline",
    [Enum.SocialUIPresenceType.Online] = "online",
    [Enum.SocialUIPresenceType.Offline] = "offline",
    [Enum.SocialUIPresenceType.Away] = "away",
    [Enum.SocialUIPresenceType.Busy] = "busy",
    [Enum.SocialUIPresenceType.AppearOffline] = "offline",
}

local W, G, L = xiv.Window, xiv.GameWindow, xiv.CardList

local function paintFriend(row, data)
    local account = data.accountInfo
    local game = account.gameAccountInfo
    local online, plays = game.isOnline, FriendsListUtil.IsPlayingWoW(game)
    local place = account.lastOnlineTime > 0 and FriendsListUtil.GetRelativeTimeText(account.lastOnlineTime) or PLAYER_OFFLINE
    if online then
        place = FriendsListUtil.ShouldShowRichPresenceOnly(account) and game.richPresence or game.areaName
    end

    row.key = account.bnetAccountID
    W.setSocial(row.status, list.PRESENCE[SocialUIUtil.GetPresenceTypeForBattleNetAccountInfo(account)])
    row.texts.name:SetText(FriendsListUtil.GetFriendAccountNameText(account))
    row.texts.character:SetText(plays and FriendsListUtil.GetFormattedCharacterName(account) or "")
    L.paintClass(row, plays and game.classFilename or nil, game.characterLevel, online)
    row.texts.place:SetText(place or "")
    row.texts.note:SetText(account.note or "")
    return online
end

local function paintAlly(row, data)
    local who, state, met = data.characterData, data.stateData, data.interactionData
    local class, last = C_CreatureInfo.GetClassInfo(who.classID), met.interactions[1]

    row.key = who.guid
    W.setSocial(row.status, list.PRESENCE[RecentAlliesUtil.GetBestSocialUIPresenceTypeForStateData(state)])
    row.texts.name:SetText(RecentAlliesUtil.GetBestDisplayNameForCharacter(who))
    L.paintClass(row, class and class.classFile, who.level, state.isOnline)
    row.texts.place:SetText(state.currentLocation or "")
    row.texts.met:SetText(last and last.description or "")
    row.texts.note:SetText(met.note or "")
    return state.isOnline
end

local ASKS = {
    [Enum.BattleNetFriendLevel.RealID] = SOCIAL_UI_FRIEND_REQUESTS_CARD_REAL_ID_LABEL,
    [Enum.BattleNetFriendLevel.BattleTag] = SOCIAL_UI_FRIEND_REQUESTS_CARD_BATTLE_NET_LABEL,
    [Enum.BattleNetFriendLevel.Title] = SOCIAL_UI_FRIEND_REQUESTS_CARD_TITLE_LABEL,
}

local function paintRequest(row, data)
    local invite = C_BattleNet.GetFriendInviteInfo(data.inviteIndex)
    local sent = invite and invite.creationTimestamp or 0

    row.key = data.inviteIndex
    row.texts.name:SetText(invite and invite.accountName or "")
    row.texts.kind:SetText(invite and ASKS[invite.friendLevel] or "")
    row.texts.sent:SetText(sent > 0 and string.format(SOCIAL_UI_FRIEND_REQUESTS_CARD_TIMESTAMP_FORMAT, FriendsListUtil.GetRelativeTimeText(sent)) or "")
    return true
end

local function dressAnswers(row)
    local A, card = list.ANSWER, row.card
    local accept, decline = card.AcceptButton, card.DeclineButton
    xiv.park(accept.Text, xiv.hiddenParent)
    for name, button in pairs({ check = accept, cross = decline }) do
        G.quiet(button)
        G.lightRound(button, W.deal(button, "ARTWORK", name))
    end

    local function seat()
        for index, button in ipairs({ decline, accept }) do
            button:SetScale(1 / row.page.scale)
            button:SetSize(A.size, A.size)
            button:ClearAllPoints()
            button:SetPoint("RIGHT", row.face, "RIGHT", -A.right - (index - 1) * (A.size + A.gap), 0)
        end
    end
    hooksecurefunc(card, "LayoutScaledContent", seat)
    row.seat = seat
    seat()

    local D = SMART_NAV_INPUT_DIRECTION
    G.steerCursor(card, D.RIGHT, accept)
    G.steerCursor(accept, D.LEFT, card)
    G.steerCursor(accept, D.RIGHT, decline)
    G.steerCursor(decline, D.LEFT, accept)
    G.steerCursor(decline, D.RIGHT, true)
end

local function kept(card)
    return { [card.AcceptButton] = true, [card.DeclineButton] = true }
end

local function read(node)
    return node:GetData()
end

local function skips(data)
    return data.isSpacer
end

local function head(data, node)
    return data.headerText, true, node:IsCollapsed()
end

local function waits(content)
    return content.LoadingSpinner:IsShown() or content.FriendsDisabledText:IsShown()
end

list.KINDS = {
    FriendsList = { paint = paintFriend, mixin = "FriendsListSocialCardMixin", class = 334, empty = tr("No friends to show."), columns = {
        { key = "name", title = NAME, x = 27, width = 139, size = 14 },
        { key = "character", title = tr("Character"), x = 172, width = 156, size = 14 },
        { key = "place", title = tr("Location"), x = 404, width = 112, size = 12 },
        { key = "note", title = LABEL_NOTE, x = 522, width = 92, size = 12 },
    } },
    RecentAlliesList = { paint = paintAlly, mixin = "RecentAlliesSocialCardMixin", class = 196, empty = tr("No recent allies to show."), columns = {
        { key = "name", title = NAME, x = 27, width = 163, size = 14 },
        { key = "place", title = tr("Location"), x = 266, width = 114, size = 12 },
        { key = "met", title = tr("Last Together"), x = 386, width = 134, size = 12 },
        { key = "note", title = LABEL_NOTE, x = 526, width = 88, size = 12 },
    } },
    FriendRequestsList = { paint = paintRequest, kept = kept, new = dressAnswers, empty = tr("No friend requests."), columns = {
        { key = "name", title = NAME, x = 27, width = 159, size = 14 },
        { key = "kind", title = tr("Request"), x = 192, width = 232, size = 12 },
        { key = "sent", title = tr("Received"), x = 430, width = 112, size = 12 },
    } },
}

for _, kind in pairs(list.KINDS) do
    kind.read, kind.skips, kind.head, kind.waits = read, skips, head, waits
    kind.status = kind.class ~= nil
    kind.scale = function(V)
        local C = list.CARD
        local tall = kind.mixin and _G[kind.mixin].GetActiveBaseHeight() or C.base
        return V.rows * V.row / (C.room * TextSizeManager:GetScale() * tall / C.base)
    end
end
