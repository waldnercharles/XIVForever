local _, xiv = ...

local tr = xiv.text

local party = {}
xiv.PartyPage = party

party.CLAIM = "party-page"
party.HOVER = "XIVForeverPartyHover"
party.PRESS = "XIVForeverPartyPress"
party.EVENTS = { "GROUP_ROSTER_UPDATE", "PARTY_LEADER_CHANGED", "PLAYER_ROLES_ASSIGNED", "UNIT_LEVEL", "UNIT_CONNECTION", "UNIT_NAME_UPDATE",
    "PLAYER_GUILD_UPDATE", "ZONE_CHANGED_NEW_AREA", "READY_CHECK", "READY_CHECK_CONFIRM" }
party.HOLD = 3
party.LINGER = 0.2
party.LIFT = 20
party.TITLE = { x = 17, y = 84, size = 12 }
party.COUNT = { x = 640, y = 516, raid = 86 }
party.LINES = { x = 13, width = 636, party = 112, raid = 98 }
party.HEADS = { y = 104, size = 12 }
party.ROWS = { x = 18, y = 119, width = 616, height = 24, most = 5, band = { x = 2, y = 1, width = 612, height = 22 }, mark = { x = 3, y = 2, size = 20 },
    name = { x = 27, width = 192, size = 14 }, class = { x = 224, y = 2, size = 20 }, level = { x = 245, size = 14 },
    place = { x = 298, width = 148, size = 12 }, guild = { x = 452, width = 160, size = 12 } }
party.GROUPS = { x = 18, y = 106, across = 4, pitch = 157, drop = 180, width = 150, height = 158, title = { x = 4, y = 11, size = 12 }, line = 20, top = 28 }
party.SEATS = { width = 150, height = 24, pitch = 26, most = 5, band = { x = 0, y = 0, width = 150, height = 24 }, mark = { x = 126, y = 2, size = 20 },
    name = { x = 28, width = 78, size = 13 }, class = { x = 4, y = 2, size = 20 }, duty = { x = 108, y = 4, size = 16 },
    field = { x = 2, y = 1, width = 146, height = 22, cap = 6, alpha = 0.35 } }
party.DUTIES = { MAINTANK = "RaidFrame-Icon-MainTank", MAINASSIST = "RaidFrame-Icon-MainAssist" }
party.DEAD = { 1, 0.35, 0.3 }
party.SELF = { 232 / 255, 168 / 255, 58 / 255 }
party.ASSIST = { right = 568, y = 86, box = 16, gap = 6, size = 12 }
party.BUTTONS = { y = 503, gap = 4, leave = { x = 14, width = 120 }, convert = { x = 138, width = 140 }, check = { x = 282, width = 120 }, info = { x = 406, width = 110 } }
party.COVER = { y = 76, height = 412 }
party.DIMMED = 0.5

local W, G, J, L = xiv.Window, xiv.GameWindow, xiv.JobIcons, xiv.CardList
local skin, content, sheet = nil, nil, nil
local heads, title, count = nil, nil, nil
local lines = {}
local rows = {}
local groups = {}
local buttons = {}
local hover, press, tag = nil, nil, nil
local keys = {}
local queued, holding, wasRaid = false, false, false
local lit, aimed, held = nil, nil, nil

local function canMove()
    return IsInRaid() and not InCombatLockdown() and (UnitIsGroupLeader("player") or UnitIsGroupAssistant("player"))
end

local function uncover()
    if lit or InCombatLockdown() then
        return
    end
    if sheet:IsVisible() and Menu.GetManager():GetOpenMenu() then
        C_Timer.After(party.LINGER, uncover)
        return
    end
    hover:Hide()
end

local function arm(seat)
    if InCombatLockdown() or xiv.Ask.shown() then
        return
    end
    local pad = InputUtil.IsGamepadUIEnabled()
    local button = pad and press or hover
    local left, bottom, width, height = seat.button:GetRect()
    local scale = seat.button:GetEffectiveScale() / UIParent:GetEffectiveScale()
    aimed = seat
    button:SetAttribute("unit", seat.unit)
    button:ClearAllPoints()
    button:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left * scale, bottom * scale)
    button:SetSize(width * scale, height * scale)
    button:Show()
    if pad then
        xiv.Binds.claim(party.CLAIM, keys, false, true, false, true)
    end
end

local function enter(seat)
    lit = seat
    W.showBand(seat.band, true)
    GameTooltip:SetOwner(seat.button, "ANCHOR_RIGHT")
    GameTooltip:SetUnit(seat.unit)
    GameTooltip:Show()
    xiv.SlotCursor.dockBeside(sheet, seat.button, GameTooltip)
    arm(seat)
    party.signal()
end

local function leave(seat)
    W.showBand(seat.band, false)
    GameTooltip:Hide()
    if lit == seat then
        lit = nil
        xiv.Binds.release(party.CLAIM)
        uncover()
        party.signal()
    end
end

local function letGo()
    local from = held
    held = nil
    hover:SetScript("OnUpdate", nil)
    tag.frame:Hide()
    if not canMove() then
        return
    end
    for index, group in ipairs(groups) do
        for _, seat in ipairs(group.seats) do
            if seat.index and seat.index ~= from.index and seat.button:IsMouseOver() then
                if index ~= from.group then
                    SwapRaidSubgroup(from.index, seat.index)
                end
                return
            end
        end
        if index ~= from.group and group.used < party.SEATS.most and group.frame:IsMouseOver() then
            SetRaidSubgroup(from.index, index)
            return
        end
    end
end

local function follow()
    local x, y = GetCursorPosition()
    local scale = tag.frame:GetEffectiveScale()
    tag.frame:ClearAllPoints()
    tag.frame:SetPoint("LEFT", UIParent, "BOTTOMLEFT", x / scale + 16, y / scale)
end

local function pickUp()
    if not lit or not lit.index or not canMove() then
        return
    end
    held = { index = lit.index, group = lit.group }
    W.showTag(tag, lit.name:GetText(), "LEFT", UIParent, "BOTTOMLEFT", 0, 0)
    follow()
    hover:SetScript("OnUpdate", follow)
end

local function newSecure(name, template, clicks)
    local button = CreateFrame("Button", name, UIParent, template)
    button:RegisterForClicks(clicks)
    button:Hide()
    return button
end

local function newSecures()
    hover = newSecure(party.HOVER, "SecureUnitButtonTemplate", "AnyUp")
    hover:SetFrameStrata("DIALOG")
    hover:SetPropagateMouseMotion(true)
    hover:SetAttribute("*type1", "target")
    hover:SetAttribute("*type2", "togglemenu")
    hover:RegisterForDrag("LeftButton")
    hover:SetScript("OnDragStart", pickUp)
    hover:SetScript("OnDragStop", letGo)

    press = newSecure(party.PRESS, "SecureActionButtonTemplate", "AnyDown")
    press:EnableMouse(false)
    press:SetAttribute("type", "togglemenu")
    press:SetAttribute("useOnKeyDown", true)
    press:SetScript("PostClick", function()
        L.seatMenu(press, aimed.index and party.SEATS.width or party.ROWS.class.x)
    end)
    for _, variant in ipairs(xiv.Pad.allVariants(GAMEPAD_FACE_BOTTOM)) do
        keys[variant] = party.PRESS
    end

    tag = W.newTag(UIParent, 0)
    tag.frame:SetFrameStrata("TOOLTIP")
    tag.frame:Hide()
end

local function newLabel(button, place, height)
    local label = W.text(button, "LEFT", place.size, L.CREAM)
    label:SetPoint("LEFT", button, "TOPLEFT", place.x, -height / 2)
    if place.width then
        label:SetWidth(place.width)
    end
    return label
end

local function newSeat(parent, look)
    local button = CreateFrame("Button", nil, parent)
    local seat = { button = button, band = W.band(button, xiv.RowList.BAND, W.GOLD_BAND), mark = W.social(button, "ARTWORK", "member"),
        ready = button:CreateTexture(nil, "OVERLAY"), class = J.new(button, "ARTWORK", look.class.size), name = newLabel(button, look.name, look.height),
        unit = nil, index = nil, group = nil }
    W.layoutBand(seat.band, button, look.band.x, look.band.y, look.band.width, look.band.height)
    W.showBand(seat.band, false)
    W.put(seat.mark, button, look.mark.x, look.mark.y, look.mark.size, look.mark.size)
    seat.ready:SetAllPoints(seat.mark)
    seat.class:SetPoint("TOPLEFT", button, "TOPLEFT", look.class.x, -look.class.y)

    button:SetScript("OnEnter", function()
        enter(seat)
    end)
    button:SetScript("OnLeave", function()
        leave(seat)
    end)
    button:Hide()
    return seat
end

local function newRows()
    local R = party.ROWS
    for index = 1, R.most do
        local row = newSeat(sheet, R)
        W.put(row.button, sheet, R.x, R.y + (index - 1) * R.height, R.width, R.height)
        row.level = newLabel(row.button, R.level, R.height)
        row.place = newLabel(row.button, R.place, R.height)
        row.guild = newLabel(row.button, R.guild, R.height)
        rows[index] = row
    end
end

local function newGroup(index)
    local P, S = party.GROUPS, party.SEATS
    local frame = CreateFrame("Frame", nil, sheet)
    W.put(frame, sheet, P.x + (index - 1) % P.across * P.pitch, P.y + math.floor((index - 1) / P.across) * P.drop, P.width, P.height)
    local group = { frame = frame, seats = {}, used = 0 }
    local label = W.text(frame, "LEFT", P.title.size, L.FAINT)
    label:SetPoint("LEFT", frame, "TOPLEFT", P.title.x, -P.title.y)
    label:SetText(string.format(GROUP_NUMBER, index))
    W.layoutLine(W.line(frame, "BORDER"), frame, 0, P.line, P.width, 1)

    for place = 1, S.most do
        local y = P.top + (place - 1) * S.pitch
        local field = W.socialNine(frame, "BACKGROUND", "seat", S.field.cap)
        W.layoutInset(field, frame, S.field.x, y + S.field.y, S.field.width, S.field.height, 1)
        for _, piece in ipairs(field) do
            piece:SetAlpha(S.field.alpha)
        end
        local seat = newSeat(frame, S)
        W.put(seat.button, frame, 0, y, S.width, S.height)
        seat.duty = seat.button:CreateTexture(nil, "ARTWORK")
        W.put(seat.duty, seat.button, S.duty.x, S.duty.y, S.duty.size, S.duty.size)
        seat.field, seat.group = field, index
        group.seats[place] = seat
    end
    return group
end

local function newHeads()
    local H, R = party.HEADS, party.ROWS
    heads = CreateFrame("Frame", nil, sheet)
    heads:SetAllPoints(sheet)
    for _, head in ipairs({ { NAME, R.name }, { tr("Location"), R.place }, { GUILD, R.guild } }) do
        local label = W.text(heads, "LEFT", H.size, L.FAINT)
        label:SetPoint("LEFT", sheet, "TOPLEFT", R.x + head[2].x, -H.y)
        label:SetText(head[1])
    end
    local class = W.text(heads, "CENTER", H.size, L.FAINT)
    class:SetPoint("CENTER", sheet, "TOPLEFT", R.x + R.level.x, -H.y)
    class:SetText(tr("Class/Level"))
end

local function newLine(y)
    local X, line = party.LINES, W.line(sheet, "ARTWORK")
    W.layoutLine(line, sheet, X.x, y, X.width, 1)
    return line
end

local function dressAssist()
    local A = party.ASSIST
    local button = content.AllAssistCheckButton
    xiv.park(button.Icon, xiv.hiddenParent)
    xiv.park(button.AllText, xiv.hiddenParent)
    xiv.Forms.check(button)

    local label = W.text(button, "RIGHT", A.size, L.CREAM)
    label:SetPoint("RIGHT", sheet, "TOPLEFT", A.right, -A.y)
    label:SetText(ALL_ASSIST_LABEL_LONG)
    button:ClearAllPoints()
    button:SetPoint("RIGHT", label, "LEFT", -A.gap, 0)
end

local function askLeave()
    xiv.Ask.open({ owner = SocialUIFrame, face = skin.face, back = buttons.leave.button,
        text = IsInRaid() and tr("Leave the raid?") or tr("Leave the party?"), yes = C_PartyInfo.LeaveParty, watch = party.signal })
end

local function dressGame(button, place)
    local art = G.dressButton(button)
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", sheet, "TOPLEFT", place.x, -party.BUTTONS.y)
    G.layoutButton(art, place.width)
    return art
end

local function newOwn(text, place, run)
    local art = G.newButton(sheet, text, { x = place.x, y = party.BUTTONS.y, width = place.width }, false, run)
    SmartNavigation_ClearIgnoreStatus(art.button)
    return art
end

local function newButtons()
    local B = party.BUTTONS
    buttons.leave = newOwn(PARTY_LEAVE, B.leave, askLeave)
    buttons.party = newOwn(CONVERT_TO_PARTY, B.convert, C_PartyInfo.ConvertToParty)
    buttons.check = newOwn(READY_CHECK, B.check, C_PartyInfo.DoReadyCheck)
    buttons.raid = dressGame(content.ConvertToRaidButton, B.convert)
    buttons.info = dressGame(content.RaidInfoButton, B.info)
end

local function paintMark(seat, rank)
    if holding then
        return
    end
    local status = GetReadyCheckStatus(seat.unit)
    if status then
        seat.ready:SetAtlas(xiv.PartyList.READY[status])
    end
    seat.ready:SetShown(status ~= nil)
    seat.mark:SetShown(status == nil and rank ~= nil)
    if rank then
        W.setSocial(seat.mark, rank)
    end
end

local function paintSeat(seat, member)
    seat.unit, seat.index = member.unit, member.index
    local color = not member.online and L.OFF or member.dead and party.DEAD or L.CREAM
    local icon = J.of(member.class)
    if icon then
        J.paint(seat.class, member.index and icon or J.glyph(icon))
        local alpha = member.online and 1 or L.CLASS.off
        seat.class:SetAlpha(alpha)
        seat.class.art:SetAlpha(alpha)
    end
    J.show(seat.class, icon ~= nil)
    seat.name:SetText(member.name)
    W.ink(seat.name, color)
    paintMark(seat, member.rank)
    seat.button:Show()
    return color
end

local function zoneOf(unit)
    local map = C_Map.GetBestMapForUnit(unit)
    local info = map and C_Map.GetMapInfo(map)
    return info and info.name or ""
end

local function partyMember(unit)
    local _, class = UnitClass(unit)
    return { unit = unit, index = nil, name = UnitName(unit), class = class, online = UnitIsConnected(unit), dead = UnitIsDeadOrGhost(unit),
        rank = not IsInGroup() and "member" or UnitIsGroupLeader(unit) and "leader" or "member" }
end

local function paintParty()
    local units = { "player" }
    for index = 1, GetNumSubgroupMembers() do
        units[#units + 1] = "party" .. index
    end
    for index, row in ipairs(rows) do
        local unit = units[index]
        if unit then
            local color = paintSeat(row, partyMember(unit))
            if index == 1 and color == L.CREAM then
                W.ink(row.name, party.SELF)
            end
            row.level:SetText(UnitLevel(unit))
            row.place:SetText(UnitIsConnected(unit) and zoneOf(unit) or PLAYER_OFFLINE)
            row.guild:SetText(GetGuildInfo(unit) or "")
            for _, label in ipairs({ row.level, row.place, row.guild }) do
                W.ink(label, color)
            end
        else
            row.button:Hide()
        end
    end
    xiv.GlowText.set(count, #units .. "/" .. party.ROWS.most)
end

local function paintRaid()
    for _, group in ipairs(groups) do
        group.used = 0
    end
    for index = 1, GetNumGroupMembers() do
        local unit = "raid" .. index
        local _, rank, number, _, _, class, _, online, dead, duty = GetRaidRosterInfo(index)
        local name = UnitName(unit)
        local group = groups[number]
        group.used = group.used + 1
        local seat = group.seats[group.used]
        if name and seat then
            paintSeat(seat, { unit = unit, index = index, name = name, class = class, online = online, dead = dead,
                rank = rank == 2 and "leader" or rank == 1 and "member" or nil })
            local atlas = party.DUTIES[duty]
            seat.duty:SetShown(atlas ~= nil)
            if atlas then
                seat.duty:SetAtlas(atlas)
            end
        end
    end
    for _, group in ipairs(groups) do
        for place, seat in ipairs(group.seats) do
            local taken = place <= group.used
            if not taken then
                seat.index = nil
                seat.button:Hide()
            end
            for _, piece in ipairs(seat.field) do
                piece:SetShown(not taken)
            end
        end
    end
    xiv.GlowText.set(count, GetNumGroupMembers() .. "/" .. MAX_RAID_MEMBERS)
end

local function paintFrame(raid)
    heads:SetShown(not raid)
    W.showSlices(lines.party, not raid)
    W.showSlices(lines.raid, raid)
    for _, group in ipairs(groups) do
        group.frame:SetShown(raid)
    end
    if raid then
        for _, row in ipairs(rows) do
            row.button:Hide()
        end
    end

    local word = raid and RAID or PARTY
    xiv.GlowText.resize(title, xiv.labelFont("MiedingerMedium.ttf", word), party.TITLE.size, xiv.Appearance.NUMBER)
    xiv.GlowText.set(title, xiv.capitals(word))
    count.fs:ClearAllPoints()
    count.fs:SetPoint("RIGHT", sheet, "TOPLEFT", party.COUNT.x, -(raid and party.COUNT.raid or party.COUNT.y))
end

local function paintButtons(raid)
    local leads = UnitIsGroupLeader("player")
    buttons.leave.button:SetText(raid and tr("Leave Raid") or PARTY_LEAVE)
    buttons.leave.button:SetEnabled(IsInGroup())
    buttons.party.button:SetShown(raid)
    buttons.party.button:SetEnabled(raid and C_PartyInfo.AllowedToDoPartyConversion(false))
    buttons.check.button:SetEnabled(IsInGroup() and (leads or raid and UnitIsGroupAssistant("player")))
end

local function steer(raid)
    local D, foot = SMART_NAV_INPUT_DIRECTION, {}
    for _, art in ipairs({ buttons.leave, raid and buttons.party or buttons.raid, buttons.check, buttons.info }) do
        if art.button:IsEnabled() then
            foot[#foot + 1] = art.button
        end
    end
    if not raid then
        local shown = {}
        for _, row in ipairs(rows) do
            if row.button:IsShown() then
                shown[#shown + 1] = row.button
            end
        end
        G.chainRows(shown, foot)
        return
    end
    for _, group in ipairs(groups) do
        for _, seat in ipairs(group.seats) do
            for _, direction in ipairs({ D.UP, D.DOWN, D.LEFT, D.RIGHT }) do
                G.aimCursor(seat.button, direction, G.REACH)
            end
        end
    end
    for index, button in ipairs(foot) do
        G.steerCursor(button, D.LEFT, foot[index - 1] or true)
        G.steerCursor(button, D.RIGHT, foot[index + 1] or true)
        G.steerCursor(button, D.DOWN, true)
        G.aimCursor(button, D.UP, G.REACH)
    end
end

function party.refresh()
    queued = false
    if not sheet:IsVisible() then
        return
    end
    local raid = IsInRaid()
    local turned = raid ~= wasRaid
    wasRaid = raid
    paintFrame(raid)
    if raid then
        paintRaid()
    else
        paintParty()
    end
    paintButtons(raid)
    steer(raid)
    if lit then
        if lit.button:IsShown() then
            arm(lit)
        else
            leave(lit)
        end
    end
    if turned then
        party.turn()
    end
end

local function queue()
    if not queued and sheet:IsVisible() then
        queued = true
        C_Timer.After(0, party.refresh)
    end
end

local function finishCheck()
    if sheet:IsVisible() then
        holding = true
        C_Timer.After(party.HOLD, function()
            holding = false
            queue()
        end)
    end
end

function party.first()
    return rows[1].button:IsShown() and rows[1].button or groups[1].seats[1].button:IsShown() and groups[1].seats[1].button or nil
end

function party.onSeat()
    return lit ~= nil
end

function party.dress(window, frame, page, calls)
    skin, content, sheet, party.signal, party.turn = window, frame, page, calls.signal, calls.turn
    xiv.park(content.RaidDescription, xiv.hiddenParent)
    for _, part in ipairs({ content.TankFrame, content.HealerFrame, content.DamagerFrame, content.GroupsFrame }) do
        part:SetAlpha(0)
    end
    G.keepFromCursor(content.GroupsFrame)
    content.GroupsFrame:ClearAllPoints()
    content.GroupsFrame:SetAllPoints(content)
    sheet:SetFrameLevel(content:GetFrameLevel() + party.LIFT)
    local C, cover = party.COVER, CreateFrame("Frame", nil, sheet)
    W.put(cover, sheet, 0, C.y, SocialUIFrame:GetWidth(), C.height)
    cover:SetFrameLevel(sheet:GetFrameLevel())
    cover:EnableMouse(true)

    title = G.newCount(sheet, party.TITLE.size)
    title.fs:SetPoint("LEFT", sheet, "TOPLEFT", party.TITLE.x, -party.TITLE.y)
    count = G.newCount(sheet)
    lines.party, lines.raid = newLine(party.LINES.party), newLine(party.LINES.raid)
    newHeads()
    newRows()
    for index = 1, NUM_RAID_GROUPS do
        groups[index] = newGroup(index)
    end
    newSecures()
    newButtons()
    dressAssist()

    for _, event in ipairs(party.EVENTS) do
        xiv.on(event, queue)
    end
    xiv.on("READY_CHECK_FINISHED", finishCheck)
    xiv.on("PLAYER_REGEN_DISABLED", function()
        hover:Hide()
        press:Hide()
    end)
    xiv.on("PLAYER_REGEN_ENABLED", queue)
    sheet:HookScript("OnShow", party.refresh)
    sheet:HookScript("OnHide", function()
        if lit then
            leave(lit)
        end
    end)
end
