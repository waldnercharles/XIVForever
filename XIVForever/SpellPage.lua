local _, xiv = ...

local tr = xiv.text

local page = {}
xiv.SpellPage = page

page.TALL = 20000
page.first = nil

local T = xiv.TileList
local book, face, list = nil, nil, nil
local lessons = {}
local dock = nil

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
            lessons[index] = lessons[index] or xiv.SpellTile.newLesson(list.view.sheet, face, dock)
            xiv.SpellTile.showLesson(lessons[index], lesson)
            rows[index] = lessons[index]
        end
    end
    if #lessons > count then
        SmartNavigation:RefreshButtonGroups(PlayerSpellsFrame)
    end
    return { title = TRADE_SKILLS_UNLEARNED_TAB, rows = rows }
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

local function dressRows(groups)
    page.first = nil
    for _, group in ipairs(groups) do
        for _, row in ipairs(group.rows) do
            xiv.SpellTile.dress(row, face, dock)
            page.first = page.first or row.Button
        end
    end
end

function page.arrange()
    hideHeaders()
    for _, row in ipairs(lessons) do
        row:Hide()
    end
    local searching = book:IsInSearchResultsMode()
    local groups = searching and searched() or sorted()
    dressRows(groups)
    T.lay(list, groups, not searching and #groups[1].rows > 0, searching and "search" or book:GetTab())
end

function page.resize(count)
    T.resize(list, count)
end

function page.dress(frame, host, parent, tooltip)
    book, face, dock = frame, host, tooltip
    list = T.new(parent, tr("List of actions that can be assigned to the hotbar."))

    local first, sheet = book.PagedSpellsFrame.ViewFrames[1], list.view.sheet
    first:SetParent(sheet)
    first:ClearAllPoints()
    first:SetPoint("TOPLEFT", sheet, "TOPLEFT")
    first:SetHeight(page.TALL)
    hooksecurefunc(first, "Layout", page.arrange)
    hooksecurefunc(SmartNavigation, "SelectButton", function()
        T.follow(list)
    end)
end
