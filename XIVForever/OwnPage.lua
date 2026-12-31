local _, xiv = ...

local tr = xiv.text

local ownPage = {}
xiv.OwnPage = ownPage

ownPage.TILE = "XIVForeverOwn_"
ownPage.CLAIM = "own-page"
ownPage.showing = nil

local own, T = xiv.OwnActions, xiv.TileList
local book, face, stage, board = nil, nil, nil, nil
local list, dock = nil, nil
local rows = {}
local entries = {}
local onChange = nil
local claimed = ""

local function indexOf(key)
    for index, category in ipairs(own.CATEGORIES) do
        if category.key == key then
            return index
        end
    end
    return 0
end

function ownPage.categories()
    return xiv.Crossbar.enabled and own.CATEGORIES or {}
end

function ownPage.category()
    return own.CATEGORIES[indexOf(ownPage.showing)]
end

local function padStyle()
    return InputUtil.IsGamepadUIEnabled()
end

local function current()
    return padStyle() and entries[SmartNavigation.currentButton]
end

local function paint(entry)
    local row, detail = rows[entry.key], own.detail(entry)
    xiv.SpellTile.paintOwn(row, own.icon(entry), detail and entry.label .. "\n" .. detail or entry.label, not own.usable(entry),
        own.amount(entry))
    row.Button:SetAttribute("macrotext", own.text(entry))
end

local function newRow(entry)
    local row = xiv.SpellTile.newOwn(list.view.sheet, face, dock, ownPage.TILE .. entry.key, function(button)
        own.tooltip(button, entry, "ANCHOR_RIGHT")
    end)
    local button = row.Button
    button:RegisterForClicks("AnyUp")
    button:RegisterForDrag("LeftButton")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("type1", "macro")
    button:SetScript("OnDragStart", function()
        own.startDrag(entry.key, nil)
    end)
    button:SetScript("OnDragStop", own.stopDrag)
    button:HookScript("OnClick", function(_, pressed)
        if pressed == "RightButton" and entry.category == "items" then
            ownPage.choose()
        end
    end)
    entries[button] = entry
    return row
end

local function groupsOf(key)
    local groups = {}
    for _, group in ipairs(own.groups[key]) do
        local shown = { title = group.title, rows = {} }
        for _, entry in ipairs(group.rows) do
            if own.offered(entry) then
                rows[entry.key] = rows[entry.key] or newRow(entry)
                shown.rows[#shown.rows + 1] = rows[entry.key]
            end
        end
        if #shown.rows > 0 then
            groups[#groups + 1] = shown
        end
    end
    return groups
end

local function noteOf(category)
    if category.key == "items" and padStyle() then
        return tr("Each button uses the best item in your bags. Press %1 to choose what it uses.", xiv.Pad.describe("PADFORWARD"))
    end
    return category.note
end

local function lay()
    local groups = groupsOf(ownPage.showing)
    for button, entry in pairs(entries) do
        button:GetParent():SetShown(entry.category == ownPage.showing)
        if entry.category == ownPage.showing then
            paint(entry)
        end
    end
    list.note:SetText(noteOf(ownPage.category()))
    T.lay(list, groups, true, ownPage.showing)
    return groups[1].rows[1].Button
end

local function aim(button)
    if padStyle() then
        SmartNavigation:RefreshButtonGroups(PlayerSpellsFrame)
        SmartNavigation:SetTargetButtonForFrame(PlayerSpellsFrame, button)
    end
end

local function atLast()
    if book:IsInSearchResultsMode() or #ownPage.categories() == 0 then
        return false
    end
    local last = nil
    for _, category in ipairs(book.categoryMixins) do
        if category:IsAvailable() then
            last = category:GetTabID()
        end
    end
    return book:GetTab() == last
end

local function wantedKeys()
    if not book:IsVisible() or not padStyle() or InCombatLockdown() or xiv.CrossbarEdit.active or not xiv.Binds.uiFocused()
        or SmartNavigation:GetActiveFrame() ~= PlayerSpellsFrame then
        return {}
    elseif not ownPage.showing then
        return atLast() and { PADRSHOULDER = "XIVForeverOwnNext" } or {}
    end
    local entry = current()
    return { PADLSHOULDER = "XIVForeverOwnPrevious", PADRSHOULDER = "XIVForeverOwnNext",
        PAD1 = entry and ownPage.TILE .. entry.key, PAD3 = entry and "XIVForeverOwnPlace",
        PADFORWARD = ownPage.showing == "items" and "XIVForeverOwnChoose" or nil }
end

function ownPage.sync()
    local keys, names = wantedKeys(), {}
    for key, target in pairs(keys) do
        names[#names + 1] = key .. ">" .. target
    end
    table.sort(names)
    local text = table.concat(names, " ")
    if text == claimed then
        return
    end
    claimed = text
    if text == "" then
        xiv.Binds.release(ownPage.CLAIM)
    else
        xiv.Binds.claim(ownPage.CLAIM, keys, false, true, false, true)
    end
end

local function changed()
    onChange()
    ownPage.sync()
end

function ownPage.refresh()
    if ownPage.showing and not InCombatLockdown() then
        lay()
    end
end

function ownPage.open(key)
    if InCombatLockdown() or ownPage.showing == key then
        return
    end
    ownPage.showing, own.watched = key, true
    own.scan()
    local first = lay()
    stage:Hide()
    board:Show()
    aim(first)
    changed()
end

function ownPage.close()
    if not ownPage.showing then
        return
    end
    ownPage.showing, own.watched = nil, false
    board:Hide()
    stage:Show()
    if book:IsVisible() then
        aim(xiv.SpellPage.first)
    end
    changed()
end

function ownPage.step(way)
    local index = indexOf(ownPage.showing) + way
    if index > #own.CATEGORIES then
        xiv.Sounds.blocked()
        return
    end
    xiv.Sounds.cursor()
    if index == 0 then
        ownPage.close()
    else
        ownPage.open(own.CATEGORIES[index].key)
    end
end

function ownPage.resize(count)
    if xiv.GameWindow.free(board) then
        T.resize(list, count)
        ownPage.refresh()
    end
end

function ownPage.choose()
    GameTooltip:Hide()
    xiv.Menu.openTab("items")
end

local function keyButton(name, onClick)
    local button = CreateFrame("Button", name, UIParent)
    button:RegisterForClicks("AnyDown")
    button:SetScript("OnClick", onClick)
end

function ownPage.dress(frame, host, gameList, tooltip, changedPage)
    book, face, stage, dock, onChange = frame, host, gameList, tooltip, changedPage
    board = CreateFrame("Frame", nil, stage:GetParent())
    board:SetAllPoints(stage)
    board:Hide()
    list = T.new(board, "")

    keyButton("XIVForeverOwnPrevious", function() ownPage.step(-1) end)
    keyButton("XIVForeverOwnNext", function() ownPage.step(1) end)
    keyButton("XIVForeverOwnPlace", function()
        local entry = current()
        if entry then
            xiv.CrossbarEdit.placeOwn(entry)
            ownPage.sync()
        end
    end)

    keyButton("XIVForeverOwnChoose", ownPage.choose)

    hooksecurefunc(SmartNavigation, "SelectButton", function()
        if ownPage.showing then
            T.follow(list)
        end
        ownPage.sync()
    end)
    hooksecurefunc(SmartNavigation, "SetActiveFrame", ownPage.sync)
    hooksecurefunc(book, "OnActiveCategoryChanged", function()
        ownPage.close()
        ownPage.sync()
    end)
    book.SearchBox:HookScript("OnEditFocusGained", ownPage.close)
    book:HookScript("OnShow", ownPage.sync)
    book:HookScript("OnHide", function()
        ownPage.close()
        ownPage.sync()
    end)
    xiv.Crossbar.onChange(ownPage.sync)
    xiv.Binds.onCommit(ownPage.sync)
    xiv.on("PLAYER_REGEN_DISABLED", ownPage.close)
    xiv.on("PLAYER_REGEN_ENABLED", ownPage.sync)
end
