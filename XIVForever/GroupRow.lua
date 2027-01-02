local _, xiv = ...

local tr = xiv.text

local group = {}
xiv.GroupRow = group

group.ROLES = { { key = "TANK", chip = "T" }, { key = "HEALER", chip = "H" }, { key = "DAMAGER", chip = "D" } }
group.MIXED = { [0] = "none", "T", "H", "TH", "D", "TD", "HD", "THD" }
group.SEATS = 5
group.NAMES = 3
group.ROW = { height = 48, icon = { x = 4, y = 8, size = 32 }, title = { x = 42, y = 15, size = 14, width = 280 }, note = { y = 33, size = 12, width = 364 } }
group.CHIP = { x = 330, y = 5, width = 16, height = 20, pitch = 14, wide = 24, check = { x = 1, y = 2, size = 16 }, count = { y = 33, size = 12 } }
group.LEVEL = { x = 414, size = 14, width = 62 }
group.MARK = { x = 414, y = 25, size = 16, pitch = 19 }
group.LEADER = { x = 480, name = { x = 44, width = 92, size = 14 } }
group.OWN = { height = 52 / 72 * 48, middle = 17, delist = { right = 10, size = 22 } }
group.HEAD = { height = 24, x = 24, size = 12 }
group.SHADE = { 49 / 255, 60 / 255 }
group.BAND = { x = 2, y = 1, width = 4, height = 2 }
group.TITLE = { 121 / 255, 199 / 255, 236 / 255 }
group.COMMENT = { 159 / 255, 159 / 255, 159 / 255 }
group.OFF = { 0.4, 0.4, 0.4 }
group.STYLES = { [Enum.LFGEntryGeneralPlaystyle.Learning] = "|cff5be2ff", [Enum.LFGEntryGeneralPlaystyle.FunRelaxed] = "|cff5be2ff",
    [Enum.LFGEntryGeneralPlaystyle.FunSerious] = "|cffffc240", [Enum.LFGEntryGeneralPlaystyle.Expert] = "|cffffc240" }

local W, G, L, J, T = xiv.Window, xiv.GameWindow, xiv.CardList, xiv.JobIcons, xiv.GroupTiles

function group.mixed(tank, healer, damage)
    return group.MIXED[(tank and 1 or 0) + (healer and 2 or 0) + (damage and 4 or 0)]
end

local function totals(counts)
    local chips = {}
    for _, role in ipairs(group.ROLES) do
        if counts[role.key] > 0 then
            chips[#chips + 1] = { chip = role.chip, filled = false, count = counts[role.key] }
        end
    end
    if counts.NOROLE > 0 then
        chips[#chips + 1] = { chip = "none", filled = false, count = counts.NOROLE }
    end
    return chips
end

local function seats(counts, members, most, expects)
    local chips, open = {}, most - members
    local function add(chip, count, filled)
        for _ = 1, count do
            chips[#chips + 1] = { chip = chip, filled = filled, count = nil }
        end
    end
    for _, role in ipairs(group.ROLES) do
        local wanted = expects and math.min(open, counts[role.key .. "_REMAINING"]) or 0
        add(role.chip, counts[role.key], true)
        add(role.chip, wanted, false)
        open = open - wanted
    end
    add("none", counts.NOROLE, true)
    add("none", open, false)
    return chips
end

function group.chips(counts, members, most, expects, roles)
    if members == 1 and roles then
        return { { chip = group.mixed(roles.tank, roles.healer, roles.dps), filled = false, count = nil } }
    elseif most >= members and most <= group.SEATS then
        return seats(counts, members, most, expects)
    end
    return totals(counts)
end

function group.levels(low, high)
    if low == 0 and high == 0 then
        return ""
    elseif low == high or high == 0 then
        return tostring(low)
    end
    return math.max(1, low) .. " - " .. high
end

function group.activityName(info)
    return info.shortName ~= "" and info.shortName or info.fullName
end

local function wider(low, high, info)
    local from, to = info.minLevelSuggestion, info.maxLevelSuggestion
    if from > 0 and (low == 0 or from < low) then
        low = from
    end
    return low, math.max(high, to)
end

function group.describe(activities)
    local about = { category = 0, names = {}, low = 0, high = 0, most = 0, expects = false }
    for _, activity in ipairs(activities) do
        local info = C_LFGList.GetActivityInfoTable(activity)
        if info then
            if #about.names < group.NAMES then
                about.names[#about.names + 1] = group.activityName(info)
            end
            about.category = about.category == 0 and info.categoryID or about.category
            about.low, about.high = wider(about.low, about.high, info)
            about.most = math.max(about.most, info.maxNumPlayers)
            about.expects = about.expects or info.useDungeonRoleExpectations
        end
    end
    return about
end

function group.title(about, count)
    local names = table.concat(about.names, PLAYER_LIST_DELIMITER)
    return count > #about.names and names .. PLAYER_LIST_DELIMITER .. "…" or names
end

function group.note(style, comment)
    local color = group.STYLES[style]
    return color and color .. "[" .. GetGeneralPlaystyleString(style) .. "]|r " .. comment or comment
end

local function newChip(row)
    local C, face = group.CHIP, row.face
    local chip = { art = W.finder(face, "ARTWORK", "none"), check = W.finder(face, "OVERLAY", "check"), count = W.text(face, "CENTER", C.count.size, L.CREAM) }
    return chip
end

local function seatChip(row, chip, x)
    local C, face = group.CHIP, row.face
    W.put(chip.art, face, x, C.y, C.width, C.height)
    W.put(chip.check, face, x + C.check.x, C.y + C.check.y, C.check.size, C.check.size)
    chip.count:ClearAllPoints()
    chip.count:SetPoint("CENTER", face, "TOPLEFT", x + C.width / 2, -C.count.y)
end

local function paintChips(row, chips, off)
    local C = group.CHIP
    local pitch = chips[1] and chips[1].count and C.wide or C.pitch
    for index, seat in ipairs(chips) do
        local chip = row.chips[index] or newChip(row)
        row.chips[index] = chip
        seatChip(row, chip, C.x + (index - 1) * pitch)
        W.setFinder(chip.art, seat.chip)
        chip.art:SetDesaturated(off)
        chip.art:SetAlpha(off and 0.5 or 1)
        chip.count:SetText(seat.count or "")
        chip.art:Show()
        chip.check:SetShown(seat.filled)
    end
    for index = #chips + 1, #row.chips do
        local chip = row.chips[index]
        chip.art:Hide()
        chip.check:Hide()
        chip.count:SetText("")
    end
    row.note:SetWidth(pitch == C.wide and group.ROW.title.width or group.ROW.note.width)
end

local function newText(face, spec, color, y)
    local label = W.text(face, "LEFT", spec.size, color)
    label:SetMaxLines(1)
    label:SetWidth(spec.width)
    label:SetPoint("LEFT", face, "TOPLEFT", spec.x, -y)
    return label
end

function group.newRow(face, width)
    local R, B, M, V, N = group.ROW, group.BAND, group.MARK, group.LEVEL, group.LEADER
    local row = { face = face, shade = face:CreateTexture(nil, "BACKGROUND"), band = W.band(face, xiv.RowList.BAND, W.GOLD_BAND), chips = {} }
    row.shade:SetAllPoints(face)
    row.shade:SetColorTexture(1, 1, 1)
    W.layoutBand(row.band, face, B.x, B.y, width - B.width, R.height - B.height)
    W.showBand(row.band, false)

    row.icon = W.finder(face, "ARTWORK", "custom")
    W.put(row.icon, face, R.icon.x, R.icon.y, R.icon.size, R.icon.size)
    row.title = newText(face, R.title, group.TITLE, R.title.y)
    row.note = newText(face, { x = R.title.x, width = R.note.width, size = R.note.size }, group.COMMENT, R.note.y)
    row.levels = newText(face, V, L.CREAM, R.title.y)
    row.sprout = W.finder(face, "ARTWORK", "sprout")
    row.voice = face:CreateTexture(nil, "ARTWORK")
    row.voice:SetAtlas("UI-ChatIcon-Discord")
    for index, mark in ipairs({ row.sprout, row.voice }) do
        W.put(mark, face, M.x + (index - 1) * M.pitch, M.y, M.size, M.size)
    end

    row.class = J.new(face, "ARTWORK", L.CLASS.size)
    row.class:SetPoint("LEFT", face, "TOPLEFT", N.x, -R.title.y)
    row.texts = { level = W.text(face, "LEFT", L.CLASS.level.size, L.CREAM) }
    row.texts.level:SetPoint("LEFT", face, "TOPLEFT", N.x + L.CLASS.level.x, -R.title.y)
    row.leader = newText(face, { x = N.x + N.name.x, width = N.name.width, size = N.name.size }, L.CREAM, R.title.y)
    return row
end

function group.seatOwn(row, own)
    local R, O = group.ROW, group.OWN
    local drop = own and R.icon.y + R.icon.size / 2 - O.middle or 0
    W.put(row.icon, row.face, R.icon.x, R.icon.y - drop, R.icon.size, R.icon.size)
    row.title:SetPoint("LEFT", row.face, "TOPLEFT", R.title.x, -(R.title.y - drop))
    row.note:SetPoint("LEFT", row.face, "TOPLEFT", R.title.x, -(R.note.y - drop))
    row.title:SetWidth(own and R.note.width or R.title.width)
end

local function paintLeader(row, leader, name, off)
    L.paintClass(row, leader and leader.classFilename, leader and leader.level, not off)
    row.leader:SetText(name or "")
end

function group.paint(row, result, order)
    local info = C_LFGList.GetSearchResultInfo(result)
    local about, off, own = group.describe(info.activityIDs), info.isDelisted, info.hasSelf
    local leader = C_LFGList.GetSearchResultLeaderInfo(result)
    local gray = group.SHADE[order % 2 + 1]

    row.shade:SetVertexColor(gray, gray, gray)
    group.seatOwn(row, own)
    W.setFinder(row.icon, T.art(about.category))
    row.icon:SetDesaturated(off)
    row.title:SetText(own and LFG_SELF_LISTING or group.title(about, #info.activityIDs))
    W.ink(row.title, off and group.OFF or own and L.CREAM or group.TITLE)
    row.note:SetText(own and group.title(about, #info.activityIDs) or group.note(info.generalPlaystyle, info.comment))
    W.ink(row.note, off and group.OFF or group.COMMENT)
    row.levels:SetText(own and "" or group.levels(about.low, about.high))
    W.ink(row.levels, off and group.OFF or L.CREAM)

    local counts = C_LFGList.GetSearchResultMemberCounts(result)
    paintChips(row, not own and counts and group.chips(counts, info.numMembers, about.most, about.expects, leader and leader.lfgRoles) or {}, off)
    row.sprout:SetShown(not own and info.newPlayerFriendly == true)
    row.voice:SetShown(not own and info.voiceMode == Enum.LFGEntryVoiceMode.Discord)
    J.show(row.class, not own)
    if own then
        row.texts.level:SetText("")
        row.leader:SetText("")
    else
        paintLeader(row, leader, info.leaderName, off)
        W.ink(row.texts.level, off and group.OFF or L.CREAM)
        W.ink(row.leader, off and group.OFF or L.CREAM)
    end
    return info
end
