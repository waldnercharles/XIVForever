local _, xiv = ...

local tr = xiv.text

local page = {}
xiv.SpellPage = page

page.TALL = 20000
page.LIST = { x = 198, y = 92, height = 399, thumb = 948, thumbWidth = 8, step = 64 }
page.INSET = 8
page.ROOM = 742
page.TILE = { x = 4, pitch = 254, row = 64 }
page.NOTE = { x = 14, y = 15, height = 30, size = 14, color = { 0.8, 0.8, 0.8 } }
page.PART = { x = 14, y = 15, height = 34, size = 16, line = { x = 10, y = 20, alpha = 0.5 } }
page.GAP = 8
page.SLACK = 12
page.GLOW = 14

local W, L = xiv.Window, xiv.ListView
local book, face, view = nil, nil, nil
local note = nil
local parts = {}
local lessons = {}
local spots = {}
local columns = 3
local showing = nil
local dock = nil

local function newPart()
    local P = page.PART
    local part = { text = W.text(view.sheet, "LEFT", P.size, xiv.Spellbook.GOLD), line = W.line(view.sheet, "BORDER") }
    W.tintSlices(part.line, 1, 1, 1, P.line.alpha)
    return part
end

local function showPart(part, shown)
    part.text:SetShown(shown)
    W.showSlices(part.line, shown)
end

local function placePart(index, title, y)
    local P = page.PART
    local part = parts[index] or newPart()
    parts[index] = part
    W.font(part.text, P.size, xiv.labelFont("Cinzel-Regular.ttf", title))
    part.text:SetText(title)
    part.text:ClearAllPoints()
    part.text:SetPoint("LEFT", view.sheet, "TOPLEFT", page.INSET + P.x, -(y + P.y))
    W.layoutLine(part.line, view.sheet, page.INSET + P.line.x, y + P.line.y, page.width(columns) - 2 * P.line.x, 1)
    showPart(part, true)
    return y + P.height
end

local function placeRows(rows, top, y)
    local T, S = page.TILE, xiv.SpellTile.SIZE
    for index, row in ipairs(rows) do
        local column, line = (index - 1) % columns, math.floor((index - 1) / columns)
        local at = y + line * T.row
        xiv.SpellTile.dress(row, face, dock)
        if xiv.GameWindow.free(row) then
            W.put(row, view.sheet, page.INSET + T.x + column * T.pitch, at, S.width, S.height)
        end
        spots[row.Button] = { top = line == 0 and top or at - page.GLOW, bottom = at + S.height + page.GLOW }
    end
    return y + math.ceil(#rows / columns) * T.row
end

local function placeNote(shown)
    note:SetShown(shown)
    return shown and page.NOTE.height or 0
end

local function isPassive(data)
    return data.templateKey == "SPELL" and C_SpellBook.IsSpellBookItemPassive(data.slotIndex, data.spellBank)
end

local function searched()
    local groups = {}
    for _, row in book.PagedSpellsFrame:EnumerateFrames() do
        local data = row:GetElementData()
        if data.templateKey == "HEADER" then
            groups[#groups + 1] = { title = data.text, rows = {} }
        else
            local rows = groups[#groups].rows
            rows[#rows + 1] = row
        end
    end
    return groups
end

local function listed()
    local spells = {}
    for _, row in book.PagedSpellsFrame:EnumerateFrames() do
        local info = row.spellBookItemInfo
        if info and info.spellID then
            spells[info.spellID] = true
        end
    end
    return spells
end

local function unlearned()
    local active = book:GetActiveCategoryMixin()
    local there = listed()
    local rows, count = {}, #lessons
    for _, lesson in ipairs(xiv.SpellLessons.of(active and active.skillLineIndex)) do
        if not there[lesson.spell] then
            local index = #rows + 1
            lessons[index] = lessons[index] or xiv.SpellTile.newLesson(view.sheet, face, dock)
            xiv.SpellTile.showLesson(lessons[index], lesson)
            rows[index] = lessons[index]
        end
    end
    if #lessons > count then
        SmartNavigation:RefreshButtonGroups(PlayerSpellsFrame)
    end
    return { title = TRADESKILL_UNLEARNED_RECIPE_HEADER, rows = rows }
end

local function sorted()
    local active, passive = { title = nil, rows = {} }, { title = SPELL_PASSIVE, rows = {} }
    for _, row in book.PagedSpellsFrame:EnumerateFrames() do
        local data = row:GetElementData()
        if data.templateKey ~= "HEADER" then
            local rows = isPassive(data) and passive.rows or active.rows
            rows[#rows + 1] = row
        end
    end
    return { active, passive, unlearned() }
end

local function hideHeaders()
    for _, row in book.PagedSpellsFrame:EnumerateFrames() do
        if row:GetElementData().templateKey == "HEADER" then
            row:SetAlpha(0)
        end
    end
end

function page.arrange()
    hideHeaders()
    for _, row in ipairs(lessons) do
        row:Hide()
    end
    spots = {}
    local searching = book:IsInSearchResultsMode()
    local groups = searching and searched() or sorted()
    local y, used, bottom = placeNote(not searching and #groups[1].rows > 0), 0, 0
    for _, group in ipairs(groups) do
        if #group.rows > 0 then
            local top = y
            if group.title then
                used = used + 1
                y = placePart(used, group.title, y)
            end
            y = placeRows(group.rows, used <= 1 and top <= page.NOTE.height and 0 or top, y) + page.GAP
            bottom = y - page.SLACK
        end
    end
    for index = used + 1, #parts do
        showPart(parts[index], false)
    end

    local now = searching and "search" or book:GetTab()
    if now ~= showing then
        showing = now
        view.offset = 0
    end
    L.fit(view, bottom)
end

function page.follow()
    local spot = spots[SmartNavigation.currentButton]
    if spot and InputUtil.IsGamepadUIEnabled() then
        L.reveal(view, spot.top, spot.bottom)
    end
end

function page.width(count)
    return page.ROOM - (3 - count) * page.TILE.pitch
end

function page.resize(count)
    local B, less = view.box, (3 - count) * page.TILE.pitch
    columns = count
    B.width, B.thumb = page.INSET + page.width(count), page.LIST.thumb - less
    if xiv.GameWindow.free(view.sheet) then
        view.clip:SetSize(B.width, B.height)
        view.sheet:SetSize(B.width, B.height)
    end
end

function page.dress(frame, host, parent, tooltip)
    local B, N = page.LIST, page.NOTE
    book, face, dock = frame, host, tooltip
    view = L.new(parent, { x = B.x, y = B.y, width = page.INSET + page.ROOM, height = B.height, thumb = B.thumb, thumbWidth = B.thumbWidth, step = B.step })
    note = W.text(view.sheet, "LEFT", N.size, N.color)
    note:SetPoint("LEFT", view.sheet, "TOPLEFT", page.INSET + N.x, -N.y)
    note:SetText(tr("List of actions that can be assigned to the hotbar."))

    local first = book.PagedSpellsFrame.ViewFrames[1]
    first:SetParent(view.sheet)
    first:ClearAllPoints()
    first:SetPoint("TOPLEFT", view.sheet, "TOPLEFT")
    first:SetHeight(page.TALL)
    hooksecurefunc(first, "Layout", page.arrange)
    hooksecurefunc(SmartNavigation, "SelectButton", page.follow)
end
