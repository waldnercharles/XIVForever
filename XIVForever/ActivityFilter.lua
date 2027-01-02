local _, xiv = ...

local tr = xiv.text

local filter = {}
xiv.ActivityFilter = filter

filter.BOX = { width = 380, height = 440, level = 60, title = { y = 20, size = 14 }, lines = { x = 12, top = 38, foot = 390 } }
filter.VIEW = { x = 14, y = 46, width = 342, height = 336, thumb = 360, thumbWidth = 8, step = 24 }
filter.LOOK = { row = 24, head = 24, gap = 0, band = { x = 0, y = 0, width = 340, height = 23 } }
filter.CHECK = { x = 6, inset = 20, size = 16, gap = 8, part = 0.45 }
filter.NAME = { size = 13, right = 268 }
filter.LEVEL = { x = 336, size = 12 }
filter.BUTTONS = { y = 399, find = { x = 196, width = 168 }, none = { x = 16, width = 120, drop = 4 } }
filter.HARD = { 1, 0.35, 0.3 }
filter.CLAIM = "activity-filter"
filter.BACK, filter.FIND, filter.NONE = "XIVForeverActivityBack", "XIVForeverActivityFind", "XIVForeverActivityNone"

local W, G, R, L = xiv.Window, xiv.GameWindow, xiv.RowList, xiv.CardList
local cover, panel, list = nil, nil, nil
local find, none = nil, nil
local now = nil

function filter.fits(low, high, level)
    return (low == 0 or low <= level) and (high == 0 or high >= level)
end

function filter.suited(category)
    local found, kept, level = C_LFGList.GetAvailableActivities(category), {}, UnitLevel("player")
    if GetCVarBool("disableSuggestedLevelActivityFilter") then
        return found
    end
    for _, activity in ipairs(found) do
        local info = C_LFGList.GetActivityInfoTable(activity)
        if filter.fits(info.minLevelSuggestion, info.maxLevelSuggestion, level) then
            kept[#kept + 1] = activity
        end
    end
    return #kept > 0 and kept or found
end

local function byRank(a, b)
    if a.rank ~= b.rank then
        return a.rank > b.rank
    elseif a.high ~= b.high then
        return a.high == 0 or (b.high ~= 0 and a.high > b.high)
    elseif a.low ~= b.low then
        return a.low > b.low
    end
    return strcmputf8i(a.name, b.name) < 0
end

local function inGroup(category, id)
    local entries = {}
    for _, activity in ipairs(C_LFGList.GetAvailableActivities(category, id)) do
        local info = C_LFGList.GetActivityInfoTable(activity)
        entries[#entries + 1] = { activity = activity, name = xiv.GroupRow.activityName(info), low = info.minLevelSuggestion, high = info.maxLevelSuggestion,
            rank = info.orderIndex }
    end
    table.sort(entries, byRank)
    return entries
end

local function byPlace(a, b)
    if a.rank ~= b.rank then
        return a.rank < b.rank
    end
    return strcmputf8i(a.name, b.name) < 0
end

local function gather(category)
    local entries, groups = inGroup(category, 0), {}
    for _, id in ipairs(C_LFGList.GetAvailableActivityGroups(category)) do
        local name, rank = C_LFGList.GetActivityGroupInfo(id)
        groups[#groups + 1] = { name = name, rank = rank, whole = inGroup(category, id) }
    end
    table.sort(groups, byPlace)

    for _, group in ipairs(groups) do
        entries[#entries + 1] = group
        for _, entry in ipairs(group.whole) do
            entry.group = group
            entries[#entries + 1] = entry
        end
    end
    return entries
end

local function pickedIn(entry)
    if not entry.whole then
        return now.picked[entry.activity] and 1 or 0, 1
    end
    local count = 0
    for _, member in ipairs(entry.whole) do
        count = count + (now.picked[member.activity] and 1 or 0)
    end
    return count, #entry.whole
end

local function paintCheck(slot, entry)
    local count, most = pickedIn(entry)
    slot.mark:SetShown(count > 0)
    slot.mark:SetAlpha(count == most and 1 or filter.CHECK.part)
end

local function repaint()
    for _, slot in ipairs(list.rows) do
        if slot.entry then
            paintCheck(slot, slot.entry)
        end
    end
    none.button:SetEnabled(next(now.picked) ~= nil)
end

local function toggle(slot)
    local entry = slot.entry
    local members = entry.whole or { entry }
    local on = pickedIn(entry) < #members
    for _, member in ipairs(members) do
        now.picked[member.activity] = on or nil
    end
    PlaySound(on and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    repaint()
end

local function newRow(slot)
    local C, draw, part, button = filter.CHECK, xiv.MenuView.draw, xiv.MenuView.PARTS.check, slot.button
    slot.box, slot.mark = draw.image(button, "ARTWORK", part, part.box), draw.image(button, "OVERLAY", part, part.on)
    slot.box:SetSize(C.size, C.size)
    slot.mark:SetAllPoints(slot.box)
    slot.name = W.text(button, "LEFT", filter.NAME.size, L.CREAM)
    slot.name:SetPoint("LEFT", slot.box, "RIGHT", C.gap, 0)
    slot.name:SetPoint("RIGHT", button, "LEFT", filter.NAME.right, 0)
    slot.level = W.text(button, "RIGHT", filter.LEVEL.size, L.FAINT)
    slot.level:SetPoint("RIGHT", button, "LEFT", filter.LEVEL.x, 0)
end

local function paintRow(slot, entry)
    local C, level = filter.CHECK, UnitLevel("player")
    local color = L.CREAM
    if entry.activity and entry.low > level then
        color = filter.HARD
    elseif entry.activity and entry.high > 0 and entry.high < level then
        color = L.OFF
    end
    slot.box:SetPoint("LEFT", slot.button, "LEFT", C.x + (entry.group and C.inset or 0), 0)
    slot.name:SetText(entry.name)
    W.ink(slot.name, color)
    slot.level:SetText(entry.activity and xiv.GroupRow.levels(entry.low, entry.high) or "")
    paintCheck(slot, entry)
end

local function ignore()
end

local function finish()
    local asked = now
    cover:Hide()
    if InputUtil.IsGamepadUIEnabled() and not InCombatLockdown() then
        SmartNavigation:SetTargetButtonForFrame(asked.owner, asked.back)
    end
end

function filter.close()
    if now then
        finish()
    end
end

local function apply()
    local run, picked = now.apply, now.picked
    finish()
    run(picked)
end

local function clear()
    wipe(now.picked)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    repaint()
end

local function build()
    local B, V = filter.BOX, filter.BUTTONS
    cover = CreateFrame("Frame")
    cover:EnableMouse(true)
    cover:EnableMouseWheel(true)
    cover:Hide()
    cover:SetScript("OnHide", function()
        local watch = now.watch
        now = nil
        cover:Hide()
        xiv.Binds.release(filter.CLAIM)
        watch()
    end)
    G.newPresser(cover, filter.BACK, filter.close)
    G.newPresser(cover, filter.FIND, apply)
    G.newPresser(cover, filter.NONE, clear)

    panel = CreateFrame("Frame", nil, cover)
    panel:EnableMouse(true)
    panel:SetPoint("CENTER")
    local skin = G.dressPanel(panel, panel, {})
    G.layoutPanel(skin, B.width, B.height)
    local title = W.text(skin.face, "CENTER", B.title.size, L.CREAM)
    title:SetPoint("CENTER", skin.face, "TOP", 0, -B.title.y)
    title:SetText(tr("Choose activities"))
    for _, y in ipairs({ B.lines.top, B.lines.foot }) do
        W.layoutLine(W.line(skin.face, "ARTWORK"), skin.face, B.lines.x, y, B.width - 2 * B.lines.x, 1)
    end

    local look = filter.LOOK
    look.new, look.paint, look.click, look.enter, look.tip = newRow, paintRow, toggle, ignore, ignore
    list = R.new(panel, filter.VIEW, look)
    find = G.newButton(skin.face, SEARCH, { x = V.find.x, y = V.y, width = V.find.width }, true, apply)
    none = G.newButton(skin.face, tr("Clear"), { x = V.none.x, y = V.y + V.none.drop, width = V.none.width }, false, clear)
    for _, art in ipairs({ find, none }) do
        SmartNavigation_ClearIgnoreStatus(art.button)
    end
    local D = SMART_NAV_INPUT_DIRECTION
    G.steerCursor(none.button, D.RIGHT, find.button)
    G.steerCursor(find.button, D.LEFT, none.button)
    list.below = find.button
end

function filter.shown()
    return now ~= nil
end

function filter.prompts()
    return { { keys = { "PAD1" }, text = ACTION_LABEL_SELECT }, { keys = { "PAD3" }, text = SEARCH },
        { keys = { "PAD4" }, text = tr("Clear"), dim = not none.button:IsEnabled() }, { keys = { "PAD2" }, text = CANCEL } }
end

local function firstOf(entries)
    local level, any = UnitLevel("player"), next(now.picked) ~= nil
    for _, entry in ipairs(entries) do
        if entry.activity and any and now.picked[entry.activity] then
            return entry
        elseif entry.activity and not any and filter.fits(entry.low, entry.high, level) then
            return entry
        end
    end
    return entries[1]
end

function filter.open(asked)
    if not cover then
        build()
    end
    now = { owner = asked.owner, back = asked.back, apply = asked.apply, watch = asked.watch, picked = CopyTable(asked.picked) }
    cover:SetParent(asked.face)
    cover:SetAllPoints(asked.face)
    cover:SetFrameLevel(asked.face:GetFrameLevel() + filter.BOX.level)
    panel:SetFrameLevel(cover:GetFrameLevel() + 1)
    cover:Show()
    xiv.Layout.align(panel, "LEFT")

    R.fill(list, gather(asked.category))
    local first = firstOf(list.entries)
    xiv.ListView.scroll(list.view, list.tops[math.max(1, first.index - 1)])
    repaint()
    xiv.Binds.claim(filter.CLAIM, { PAD1 = G.PRESS, PAD2 = filter.BACK, PAD3 = filter.FIND, PAD4 = filter.NONE, ESCAPE = filter.BACK }, false, true, false, true)
    asked.watch()
    if InputUtil.IsGamepadUIEnabled() and not InCombatLockdown() then
        SmartNavigation:RefreshButtonGroups(asked.owner)
        SmartNavigation:SetTargetButtonForFrame(asked.owner, R.button(list, first))
    end
end
