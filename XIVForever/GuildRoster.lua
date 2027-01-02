local _, xiv = ...

local tr = xiv.text

local roster = {}
xiv.GuildRoster = roster

roster.CARD = 20
roster.WIDE = { x = 172, y = 177, width = 628, rows = 11, row = 25 }
roster.SIDE = { x = 647, y = 154, width = 155, rows = 13, row = 23, bar = 5 }
roster.CROWN = { size = 14, gap = 4 }
roster.CANCEL = { size = 20, right = 6 }
roster.RECIPES = { right = 8 }
roster.NOTE = { beside = 76, alone = 142 }
roster.OFFLINE = { x = 176, y = 476 }
roster.SHOWN = { x = 400, y = 470, width = 140 }
roster.PRESENCE = {
    [Enum.ClubMemberPresence.Unknown] = "offline",
    [Enum.ClubMemberPresence.Online] = "online",
    [Enum.ClubMemberPresence.OnlineMobile] = "online",
    [Enum.ClubMemberPresence.Offline] = "offline",
    [Enum.ClubMemberPresence.Away] = "away",
    [Enum.ClubMemberPresence.Busy] = "busy",
}
roster.CROWNS = { [Enum.ClubRoleIdentifier.Owner] = "LeaderIcon", [Enum.ClubRoleIdentifier.Leader] = "LeaderIcon", [Enum.ClubRoleIdentifier.Moderator] = "AssistantIcon" }
roster.COPIED = { place = "Zone", rank = "Rank", note = "Note", extra = "GuildInfo" }
roster.SORTS = { name = "name", zone = "place", role = "rank", guildRankOrder = "rank", memberNote = "note" }

local W, G, L = xiv.Window, xiv.GameWindow, xiv.CardList
local content, wide, side = nil, nil, nil
local headers, dressed = {}, {}

local function itsMember(element)
    return element.memberInfo or element.invitationInfo and element.invitationInfo.invitee
end

local function head(element)
    local member = element.memberInfo
    if element.invitationHeaderCount then
        return string.format(COMMUNITIES_MEMBER_LIST_PENDING_INVITE_HEADER, element.invitationHeaderCount), false, false
    elseif member and member.professionHeaderId then
        return C_TradeSkillUI.GetTradeSkillDisplayName(member.professionHeaderId), true, member.professionHeaderCollapsed
    end
    return nil
end

local function kept(card)
    return { [card.ProfessionHeader] = true, [card.CancelInvitationButton] = true, [card.SelfDeafenButton] = true, [card.SelfMuteButton] = true,
        [card.MemberMuteButton] = true }
end

local function over(card)
    return card.ProfessionHeader
end

local function copyTexts(row)
    for key, name in pairs(roster.COPIED) do
        local label, source = row.texts[key], row.card[name]
        if source:IsShown() then
            label:SetText(source:GetText())
        else
            label:SetText("")
        end
    end
end

local function paintCrown(row, icon)
    local C, name = roster.CROWN, row.texts.name
    local taken = icon and C.size + C.gap or 0
    row.crown:SetShown(icon ~= nil)
    name:SetWidth(row.nameWidth - taken)
    if icon then
        row.crown:SetTexture("Interface\\GroupFrame\\UI-Group-" .. icon)
        row.crown:SetPoint("LEFT", name, "LEFT", math.min(name:GetWidth(), name:GetUnboundedStringWidth()) + C.gap, 0)
    end
end

local function paintHidden(row, member)
    row.key = member
    row.texts.name:SetText(member.name)
    row.status:Hide()
    paintCrown(row, nil)
    if row.class then
        L.paintClass(row, nil, nil, true)
        copyTexts(row)
    end
    return true
end

local function paint(row, element)
    local member = itsMember(element)
    if xiv.isSecret(member.name) or xiv.isSecret(member.memberId) or xiv.isSecret(member.presence) then
        return paintHidden(row, member)
    end

    local asked = element.invitationInfo ~= nil
    local presence = roster.PRESENCE[member.presence] or "offline"
    local online = asked or presence ~= "offline"
    row.key = member.memberId
    row.status:SetShown(not asked)
    W.setSocial(row.status, presence)
    row.texts.name:SetText(member.name)
    paintCrown(row, not asked and roster.CROWNS[member.role] or nil)
    if row.class then
        local class = member.classID and C_CreatureInfo.GetClassInfo(member.classID)
        L.paintClass(row, class and class.classFile, member.level, online)
        copyTexts(row)
    end
    return online
end

local function dressHeader(header)
    for _, region in ipairs({ header:GetRegions() }) do
        region:SetAlpha(0)
    end
    local recipes = header.AllRecipes
    recipes:ClearAllPoints()
    recipes:SetPoint("RIGHT", header, "RIGHT", -roster.RECIPES.right, 0)
end

local function dressCancel(row)
    local C, button = roster.CANCEL, row.card.CancelInvitationButton
    G.quiet(button)
    button.Icon:SetAlpha(0)
    G.lightRound(button, W.deal(button, "ARTWORK", "cross"))
    row.seat = function()
        button:SetScale(1 / row.page.scale)
        button:SetSize(C.size, C.size)
        button:ClearAllPoints()
        button:SetPoint("RIGHT", row.face, "RIGHT", -C.right, 0)
    end
    row.seat()
end

local function newMember(row)
    local C, card, page = roster.CROWN, row.card, row.page
    row.nameWidth = page.kind.columns[1].width
    row.crown = row.face:CreateTexture(nil, "OVERLAY")
    row.crown:SetSize(C.size, C.size)
    if not dressed[card] then
        dressed[card] = true
        dressHeader(card.ProfessionHeader)
        dressCancel(row)
    end
    hooksecurefunc(card, "SetExpanded", function()
        if page.live then
            card:SetWidth(page.view.width / page.scale)
        end
    end)
    if row.class then
        hooksecurefunc(card, "RefreshExpandedColumns", function()
            if page.live and row.element == card:GetElementData() then
                copyTexts(row)
            end
        end)
    end
end

local function newKind(view, columns, empty)
    return { read = L.itself, skips = L.never, head = head, kept = kept, over = over, paint = paint, new = newMember, view = view, columns = columns,
        status = true, class = nil, empty = empty, menu = nil,
        waits = function(list)
            return list.Spinner:IsShown()
        end,
        scale = function(V)
            return V.row / roster.CARD
        end }
end

local function dressHeadButton(button)
    for _, region in ipairs({ button:GetRegions() }) do
        region:SetAlpha(0)
    end
    headers[button] = { title = nil }
    button:HookScript("OnEnter", function()
        W.ink(headers[button].title, L.CREAM)
    end)
    button:HookScript("OnLeave", function()
        W.ink(headers[button].title, L.FAINT)
    end)
end

local function columnOf(key)
    for _, column in ipairs(wide.kind.columns) do
        if column.key == key then
            return column.x, column.width
        end
    end
end

local function spotOf(attribute)
    local C, class = L.CLASS, wide.kind.class
    if attribute == "classID" then
        return "class", class, C.level.x
    elseif attribute == "level" then
        return "class", class + C.level.x, C.level.x * 2
    end
    local key = roster.SORTS[attribute] or "extra"
    return key, columnOf(key)
end

local function fitNote(width)
    for _, column in ipairs(wide.kind.columns) do
        if column.key == "note" then
            column.width = width
        end
    end
    for _, row in pairs(wide.rows) do
        row.texts.note:SetWidth(width)
    end
end

local function layoutHeads(display, columns, extra)
    local V, middle = roster.WIDE, roster.WIDE.y - L.HEADS.above
    for _, title in pairs(wide.titles) do
        title:Hide()
    end
    for button in display.columnHeaders:EnumerateActive() do
        if not headers[button] then
            dressHeadButton(button)
        end
        local info = columns[button:GetID()] or extra
        local key, x, width = spotOf(info.attribute)
        local title = wide.titles[key]
        title:Show()
        headers[button].title = title
        button:ClearAllPoints()
        button:SetPoint("LEFT", wide.sheet, "TOPLEFT", V.x + x, -middle)
        button:SetWidth(width)
        button:SetText("")
    end
    fitNote(extra and roster.NOTE.beside or roster.NOTE.alone)
    wide.titles.extra:SetText(extra and (extra.attribute == "achievementPoints" and tr("Points") or extra.title) or "")
end

local function turn()
    local expanded = content.expandedDisplay == true
    if wide.live ~= expanded then
        L.turn(expanded and side or wide, false)
        L.turn(expanded and wide or side, true)
    end
end

local function newSheet(face)
    local sheet = CreateFrame("Frame", nil, content)
    sheet:SetAllPoints(face)
    return sheet
end

local function dressFoot(frame)
    local check = content.ShowOfflineButton
    xiv.park(check.Text, xiv.hiddenParent)
    xiv.Forms.check(check)
    xiv.Forms.checkLabel(check, COMMUNITIES_MEMBER_LIST_SHOW_OFFLINE, L.CREAM)
    check:ClearAllPoints()
    check:SetPoint("TOPLEFT", wide.sheet, "TOPLEFT", roster.OFFLINE.x, -roster.OFFLINE.y)

    local S = roster.SHOWN
    for _, button in ipairs({ frame.GuildMemberListDropdown, frame.CommunityMemberListDropdown }) do
        xiv.Forms.putDrop(xiv.Forms.drop(button), wide.sheet, S.x, S.y, S.width)
    end
end

function roster.first()
    for _, card in ipairs(wide.found) do
        if wide.rows[card] and wide.rows[card].face:IsShown() then
            return card
        end
    end
    return nil
end

function roster.dress(frame, face, calls)
    content = frame.MemberList
    xiv.park(content.MemberCount, xiv.hiddenParent)
    content.WatermarkFrame:SetAlpha(0)
    content.InsetFrame:SetAlpha(0)
    content.ScrollBar.Background:SetAlpha(0)
    for _, region in ipairs({ content.ColumnDisplay:GetRegions() }) do
        region:SetAlpha(0)
    end

    local wideKind = newKind(roster.WIDE, {
        { key = "name", title = NAME, x = 27, width = 172, size = 14 },
        { key = "place", title = tr("Location"), x = 272, width = 110, size = 12 },
        { key = "rank", title = RANK, x = 388, width = 84, size = 12 },
        { key = "note", title = LABEL_NOTE, x = 478, width = roster.NOTE.beside, size = 12 },
        { key = "extra", title = "", x = 560, width = 66, size = 12 },
    }, tr("No members to show."))
    wideKind.class, wideKind.menu = 202, 202
    local sideKind = newKind(roster.SIDE, { { key = "name", title = "", x = 25, width = 130, size = 12 } }, "")
    sideKind.headless, sideKind.menu = true, 0

    wide = L.dress(content, newSheet(face), wideKind, calls)
    L.turn(wide, false)
    side = L.dress(content, newSheet(face), sideKind, calls)
    dressFoot(frame)
    hooksecurefunc(content.ColumnDisplay, "LayoutColumns", layoutHeads)
    hooksecurefunc(content, "SetExpandedDisplay", turn)
end
