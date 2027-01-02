local _, xiv = ...

local clubs = {}
xiv.GuildClubs = clubs

clubs.CARD = 68
clubs.VIEW = { x = 13, y = 121, width = 145, rows = 12, row = 30, pad = 40, bar = -5 }
clubs.NAME = 116
clubs.ICON = { x = 2, size = 22, emblem = 18, ring = 26 }
clubs.DOT = { right = 8, size = 11, room = 18 }
clubs.MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
clubs.ATLASES = { letter = "communities-icon-invitemail", dot = "communities-icon-notification", back = "communities-guildbanner-background",
    border = "communities-guildbanner-border", blue = "communities-ring-blue", gold = "communities-ring-gold" }

local W, L = xiv.Window, xiv.CardList
local page = nil

function clubs.newCrest(face, size, emblem, seat)
    local A = clubs.ATLASES
    local crest = { back = face:CreateTexture(nil, "BORDER"), emblem = face:CreateTexture(nil, "ARTWORK"), border = face:CreateTexture(nil, "OVERLAY") }
    crest.back:SetAtlas(A.back)
    crest.border:SetAtlas(A.border)
    crest.back:SetSize(size, size)
    crest.border:SetSize(size, size)
    crest.emblem:SetSize(emblem, emblem)
    for _, part in pairs(crest) do
        seat(part)
    end
    return crest
end

function clubs.paintCrest(crest, shown)
    for _, part in pairs(crest) do
        part:SetShown(shown)
    end
    if shown then
        SetLargeGuildTabardTextures("player", crest.emblem, crest.back, crest.border)
    end
end

function clubs.newAvatar(face, size, ring, seat)
    local avatar = { icon = face:CreateTexture(nil, "ARTWORK"), ring = face:CreateTexture(nil, "OVERLAY") }
    avatar.icon:SetSize(size, size)
    avatar.ring:SetSize(ring, ring)
    seat(avatar.icon)
    seat(avatar.ring)
    local mask = face:CreateMaskTexture()
    mask:SetTexture(clubs.MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(avatar.icon)
    avatar.icon:AddMaskTexture(mask)
    return avatar
end

function clubs.paintAvatar(avatar, club)
    avatar.icon:SetShown(club ~= nil)
    avatar.ring:SetShown(club ~= nil)
    if club then
        C_Club.SetAvatarTexture(avatar.icon, club.avatarId, club.clubType)
        avatar.ring:SetAtlas(club.clubType == Enum.ClubType.BattleNet and clubs.ATLASES.blue or clubs.ATLASES.gold)
    end
end

local function copyDot(row)
    local unread = row.card.UnreadNotificationIcon:IsShown()
    row.dot:SetShown(unread)
    row.texts.name:SetWidth(clubs.NAME - (unread and clubs.DOT.room or 0))
end

local function dressRow(row)
    local I, D, V, A, face = clubs.ICON, clubs.DOT, clubs.VIEW, clubs.ATLASES, row.face
    local function seat(part)
        part:SetPoint("CENTER", face, "TOPLEFT", I.x + I.size / 2, -V.row / 2)
    end
    row.crest = clubs.newCrest(face, I.size, I.emblem, seat)
    row.avatar = clubs.newAvatar(face, I.size, I.ring, seat)
    row.signs = { letter = face:CreateTexture(nil, "ARTWORK"), plus = W.finder(face, "ARTWORK", "plus"), lens = W.item(face, "ARTWORK", "lens") }
    row.signs.letter:SetAtlas(A.letter)
    for _, sign in pairs(row.signs) do
        sign:SetSize(I.size, I.size)
        seat(sign)
    end
    row.dot = face:CreateTexture(nil, "OVERLAY")
    row.dot:SetAtlas(A.dot)
    row.dot:SetSize(D.size, D.size)
    row.dot:SetPoint("RIGHT", face, "TOPLEFT", V.width - D.right, -V.row / 2)
    hooksecurefunc(row.card, "Init", function()
        L.repaint(row)
    end)
    hooksecurefunc(row.card, "UpdateUnreadNotification", function()
        copyDot(row)
    end)
end

local function signOf(element, entry)
    if element.setJoinCommunity then
        return "plus"
    elseif not entry then
        return "lens"
    elseif entry.isTicket or entry.isInvitation or entry.isClubFinderInvitation then
        return "letter"
    end
    return nil
end

local function paint(row, element)
    local entry = element.clubInfo
    local sign = signOf(element, entry)
    local guild = not sign and entry.clubType == Enum.ClubType.Guild
    for name, art in pairs(row.signs) do
        art:SetShown(name == sign)
    end
    clubs.paintCrest(row.crest, guild)
    clubs.paintAvatar(row.avatar, not sign and not guild and entry or nil)
    row.texts.name:SetText(row.card.Name:GetText())
    copyDot(row)
    return row.card:IsEnabled()
end

local function picked(row)
    local entry = row.data.clubInfo
    return row.card.Selection:IsShown() and not (entry and entry.isClubFinderInvitation)
end

clubs.KIND = { read = L.itself, skips = L.never, head = L.never, waits = L.never, paint = paint, new = dressRow, picked = picked, headless = true, empty = "",
    menu = clubs.ICON.x + clubs.ICON.size, view = clubs.VIEW, columns = { { key = "name", x = 28, width = clubs.NAME, size = 12 } },
    scale = function(V)
        return V.row / clubs.CARD
    end }

function clubs.card()
    for _, card in ipairs(page.found) do
        local row = page.rows[card]
        if row and picked(row) then
            return card
        end
    end
    return nil
end

function clubs.dress(frame, face, calls)
    local content = frame.CommunitiesList
    for _, region in ipairs({ content:GetRegions() }) do
        region:SetAlpha(0)
    end
    content.FilligreeOverlay:SetAlpha(0)
    content.InsetFrame:SetAlpha(0)

    local sheet = CreateFrame("Frame", nil, content)
    sheet:SetAllPoints(face)
    page = L.dress(content, sheet, clubs.KIND, calls)
end
