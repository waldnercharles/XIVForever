local dir = arg[1]
local failed = false

local function check(name, good)
    if not good then
        failed = true
        print("FAIL " .. name)
    end
end

NAME, LABEL_NOTE, PLAYER_OFFLINE = "Name", "Note", "Offline"
SOCIAL_UI_FRIEND_REQUESTS_CARD_REAL_ID_LABEL = "Real ID"
SOCIAL_UI_FRIEND_REQUESTS_CARD_BATTLE_NET_LABEL = "BattleTag"
SOCIAL_UI_FRIEND_REQUESTS_CARD_TITLE_LABEL = "World of Warcraft"
SOCIAL_UI_FRIEND_REQUESTS_CARD_TIMESTAMP_FORMAT = "%s ago"
Enum = {
    SocialUIPresenceType = { Unknown = 0, Online = 1, Offline = 2, Away = 3, Busy = 4, AppearOffline = 5 },
    BattleNetFriendLevel = { RealID = 1, BattleTag = 2, Title = 3 },
}
C_CreatureInfo = { GetClassInfo = function(id) return id == 5 and { classFile = "PRIEST" } or nil end }
SocialUIUtil = { GetPresenceTypeForBattleNetAccountInfo = function(account)
    return account.gameAccountInfo.isOnline and Enum.SocialUIPresenceType.Online or Enum.SocialUIPresenceType.Offline
end }
RecentAlliesUtil = {
    GetBestSocialUIPresenceTypeForStateData = function(state) return state.isOnline and Enum.SocialUIPresenceType.Busy or Enum.SocialUIPresenceType.Offline end,
    GetBestDisplayNameForCharacter = function(who) return who.name end,
}
FriendsListUtil = {
    IsPlayingWoW = function(game) return game.clientProgram == "WoW" end,
    GetRelativeTimeText = function(at) return at .. " s" end,
    ShouldShowRichPresenceOnly = function(account) return account.gameAccountInfo.clientProgram ~= "WoW" end,
    GetFriendAccountNameText = function(account) return account.accountName end,
    GetFormattedCharacterName = function(account) return account.gameAccountInfo.characterName end,
}
local invites = {
    { accountName = "Kestrel", friendLevel = 2, creationTimestamp = 60 },
    { accountName = "Anneke", friendLevel = 1, creationTimestamp = 0 },
}
C_BattleNet = { GetFriendInviteInfo = function(index) return invites[index] end }

local status = nil
local xiv = {
    text = function(word) return word end,
    StablePage = { CREAM = {}, FAINT = {} },
    Window = { setSocial = function(_, name) status = name end },
    GameWindow = {},
    JobIcons = { of = function(class) return class end, glyph = function(icon) return icon end, paint = function(icon, job) icon.job = job end, show = function(icon, shown) icon.shown = shown end },
}
assert(loadfile(dir .. "/CardList.lua"))("XIVForever", xiv)
assert(loadfile(dir .. "/SocialList.lua"))("XIVForever", xiv)
local list, cards = xiv.SocialList, xiv.CardList

local function rowOf(kind)
    local texts = { level = { SetText = function(self, text) self.text = text end } }
    for _, column in ipairs(kind.columns) do
        texts[column.key] = { SetText = function(self, text) self.text = text end }
    end
    return { texts = texts, class = { SetAlpha = function(self, alpha) self.alpha = alpha end, art = { SetAlpha = function() end } } }
end

local function told(name, data)
    local kind = list.KINDS[name]
    local row = rowOf(kind)
    return row, kind.paint(row, data)
end

local function friend(game, last)
    return { accountInfo = { bnetAccountID = 7, accountName = "Marisol", note = "Heals", lastOnlineTime = last, gameAccountInfo = game } }
end

local row, online = told("FriendsList", friend({ isOnline = true, clientProgram = "WoW", characterName = "Brightwyn", classFilename = "PRIEST", characterLevel = 27, areaName = "Duskwood" }, 0))
check("a friend in the game shows their character, class, level and zone", online and status == "online" and row.texts.character.text == "Brightwyn"
    and row.class.job == "PRIEST" and row.texts.level.text == 27 and row.texts.place.text == "Duskwood" and row.texts.note.text == "Heals")
row, online = told("FriendsList", friend({ isOnline = true, clientProgram = "App", richPresence = "Battle.net App" }, 0))
check("a friend in another program shows what they are doing and no class", online and row.texts.character.text == "" and not row.class.shown
    and row.texts.level.text == "" and row.texts.place.text == "Battle.net App")
row, online = told("FriendsList", friend({ isOnline = false, clientProgram = "" }, 90))
check("a friend who is away shows when they were last online", not online and status == "offline" and row.texts.place.text == "90 s")
row = told("FriendsList", friend({ isOnline = false, clientProgram = "" }, 0))
check("or that they are offline, when the game does not know", row.texts.place.text == "Offline")

local function ally(isOnline, met)
    return { characterData = { guid = "a", name = "Torvin", classID = 5, level = 30 }, stateData = { isOnline = isOnline, currentLocation = isOnline and "Ashenvale" or nil },
        interactionData = { note = "", interactions = met } }
end
row, online = told("RecentAlliesList", ally(true, { { description = "Traded" }, { description = "Whispered" } }))
check("an ally shows the newest thing you did together", online and status == "busy" and row.texts.met.text == "Traded" and row.texts.place.text == "Ashenvale" and row.class.alpha == 1)
row, online = told("RecentAlliesList", ally(false, {}))
check("an ally who is offline dims their class", not online and row.texts.met.text == "" and row.texts.place.text == "" and row.class.alpha == cards.CLASS.off)

row = told("FriendRequestsList", { inviteIndex = 1 })
check("a request shows who sent it, its kind and its age", row.texts.name.text == "Kestrel" and row.texts.kind.text == "BattleTag" and row.texts.sent.text == "60 s ago")
row = told("FriendRequestsList", { inviteIndex = 2 })
check("a request without a date leaves it out", row.texts.kind.text == "Real ID" and row.texts.sent.text == "")
row = told("FriendRequestsList", { inviteIndex = 3 })
check("a request that is gone leaves its row empty", row.texts.name.text == "" and row.texts.kind.text == "")

for name, kind in pairs(list.KINDS) do
    local spans = {}
    for _, column in ipairs(kind.columns) do
        spans[#spans + 1] = { column.x, column.x + column.width }
    end
    if kind.class then
        spans[#spans + 1] = { kind.class, kind.class + cards.CLASS.level.x + 20 }
    end
    table.sort(spans, function(a, b) return a[1] < b[1] end)
    for index = 2, #spans do
        check(name .. " keeps its columns apart", spans[index - 1][2] <= spans[index][1])
    end
    check(name .. " keeps its columns inside the row", spans[#spans][2] <= cards.VIEW.width)
end

GetTime = function() return 1 end
xiv.Window.showBand = function() end
xiv.Window.ink = function() end

local shown, painted, rebuilds = {}, {}, 0
local page

local function newCard(element)
    local card = { ClearAllPoints = function() end, SetWidth = function() end, SetPoint = function(self, _, _, _, _, y) self.y = y end }
    card.GetElementData = function() return element end
    card.GetOrderIndex = function() return element end
    page.rows[card] = { page = page, card = card, texts = {}, face = { Show = function() end, Hide = function() end } }
    return card
end

local function fill(first)
    for index, card in pairs(shown) do
        card.GetElementData, card.GetOrderIndex, shown[index] = nil, nil, nil
    end
    for index = 1, 4 do
        shown[index] = newCard(first + index)
    end
end

page = { live = true, rows = {}, heads = {}, found = {}, elements = {}, scale = 1, view = { rows = 15, row = 24, width = 600 }, empty = { SetShown = function() end },
    changed = function() page.told = (page.told or 0) + 1 end,
    box = { EnumerateFrames = function() return ipairs(shown) end, GetScrollPercentage = function() return 0 end },
    kind = { read = cards.itself, skips = cards.never, head = cards.never, waits = cards.never, paint = function(_, element)
        painted[element] = true
        if rebuilds > 0 then
            rebuilds = rebuilds - 1
            fill(element + 10)
            cards.replace(page)
        end
        return true
    end } }

local function settled()
    for index, card in ipairs(shown) do
        if not painted[card.GetElementData()] or card.y ~= -(index - 1) * 24 then
            return false
        end
    end
    return page.placing == nil
end

fill(0)
cards.replace(page)
check("a list lays its rows out once", settled() and page.told == 1)
rebuilds = 1
cards.replace(page)
check("a list the game rebuilds while it is laid out ends with the new rows in place", settled() and page.told == 2)
rebuilds = 2
cards.replace(page)
check("also when it is rebuilt twice", settled() and page.told == 3)
rebuilds = math.huge
cards.replace(page)
check("a list that never holds still is let go", page.placing == nil and page.told == 4)

if failed then
    os.exit(1)
end
print("ok")
