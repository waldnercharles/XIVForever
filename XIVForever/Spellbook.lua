local _, xiv = ...

local tr = xiv.text

local spellbook = {}
xiv.Spellbook = spellbook

spellbook.PREFIX = "spellbook"
spellbook.FOOTER = "spellsFrameFooter"
spellbook.SEARCH_FOOTER = "SpellBookFrameSearchBoxFooterinputLegend"
spellbook.COMPACT = "spellBookMinimize"
spellbook.WIDTH = 970
spellbook.HEIGHT = 512
spellbook.WALL = { x = 200, y = 34, height = 464 }
spellbook.GROUP = { x = 12, y = 38, width = 182, height = 33, pitch = 25, text = 10, size = 20, middle = 19.5, alpha = 178 / 255, lit = 0.35 }
spellbook.ICONS = { x = 10, size = 26, pitch = 31, text = 43 }
spellbook.BAR = { x = 206, y = 40, height = 50, cap = 15, text = 14, size = 19 }
spellbook.KEYS = { x = 103, y = 484, reach = 20, size = 20 }

local W, G, T, B, page, ownPage = xiv.Window, xiv.GameWindow, xiv.TileList, xiv.ClassBadge, xiv.SpellPage, xiv.OwnPage
local frame, book = nil, nil
local skin = nil
local host, stage = nil, nil
local badge = nil
local bar = nil
local groups = {}
local lit = {}
local keys = {}
local rows = {}

local function columns()
    return xiv.setting("spellbookColumns") == "two" and 2 or 3
end

local function keepCompact()
    xiv.setTempCVar(spellbook.COMPACT, "1")
end

local function hideRegions(part)
    for _, region in ipairs({ part:GetRegions() }) do
        region:SetAlpha(0)
    end
end

local function nameOf(group)
    if group.art then
        return group.label
    elseif group.skillLineIndex then
        return C_SpellBook.GetSpellBookSkillLineInfo(group.skillLineIndex).name
    end
    return group:GetName()
end

local function newGroup()
    local group = { band = W.band(host, 1, W.GOLD_BAND), text = W.text(host, "LEFT", spellbook.GROUP.size, B.GOLD),
        picture = CreateFrame("Frame", nil, host), icon = nil, tab = nil }
    group.picture:SetSize(spellbook.ICONS.size, spellbook.ICONS.size)
    group.icon = xiv.ItemSlot.newRowIcon(group.picture, group.picture:CreateTexture(nil, "BORDER"))
    return group
end

local function withIcons()
    return xiv.setting("spellbookIcons")
end

local function textLeft()
    return withIcons() and spellbook.ICONS.text or spellbook.GROUP.text
end

local function pitch()
    return withIcons() and spellbook.ICONS.pitch or spellbook.GROUP.pitch
end

local function fitGroup(group)
    local room = spellbook.GROUP.width - textLeft()
    group.text:SetTextScale(1)
    local wide = group.text:GetUnboundedStringWidth()
    if wide > room then
        group.text:SetTextScale(room / wide)
    end
end

local function paintBand(group)
    local P = spellbook.GROUP
    local hot, chosen = lit[group.tab], nil
    if group.own then
        chosen = ownPage.showing == group.own
    else
        chosen = not ownPage.showing and group.tab:IsSelected()
    end
    W.showBand(group.band, chosen or hot)
    for _, part in pairs(group.band) do
        part:SetAlpha(chosen and P.alpha or P.lit)
    end
end

local function paintBands()
    for _, group in ipairs(groups) do
        if group.text:IsShown() then
            paintBand(group)
        end
    end
end

local function dressTab(tab, ours)
    if lit[tab] ~= nil then
        return
    end
    lit[tab] = false
    tab:SetAlpha(0)
    if not ours then
        tab:HookScript("OnMouseUp", ownPage.close)
    end
    tab:HookScript("OnEnter", function()
        lit[tab] = true
        GameTooltip:Hide()
        paintBands()
    end)
    tab:HookScript("OnLeave", function()
        lit[tab] = false
        paintBands()
    end)
end

local function ownTab(category)
    if not rows[category.key] then
        local row = CreateFrame("Button", "XIVForeverOwnTab_" .. category.key, host)
        row:SetScript("OnClick", function()
            ownPage.open(category.key)
        end)
        SmartNavigation_MarkFrameIgnored(row)
        rows[category.key] = row
    end
    return rows[category.key]
end

local function pictureOf(category, tab)
    if category.art then
        return category.art
    elseif category:GetSpellBank() == Enum.SpellBookSpellBank.Pet then
        return GetPetIcon() or tab.Icon:GetTexture()
    end
    return tab.Icon:GetTexture()
end

local function placePicture(group, category, y)
    local I = spellbook.ICONS
    group.picture:SetShown(withIcons())
    if withIcons() then
        group.picture:ClearAllPoints()
        group.picture:SetPoint("LEFT", host, "TOPLEFT", spellbook.GROUP.x + I.x, -y)
        xiv.ItemSlot.placeRowIcon(group.icon, group.picture, 0, I.size)
        xiv.ItemSlot.paintRowIcon(group.icon, pictureOf(category, group.tab))
    end
end

local function placeGroup(index, category, tab)
    local P = spellbook.GROUP
    local y = P.y + (index - 1) * pitch()
    local group = groups[index] or newGroup()
    groups[index] = group
    group.tab, group.own = tab, category.art and category.key
    B.letters(group.text, P.size, nameOf(category))
    fitGroup(group)
    group.text:ClearAllPoints()
    group.text:SetPoint("LEFT", host, "TOPLEFT", P.x + textLeft(), -(y + P.middle))
    placePicture(group, category, y + P.middle)
    W.layoutBand(group.band, host, P.x, y, P.width, P.height)
    group.text:Show()
    paintBand(group)

    dressTab(tab, group.own)
    if G.free(tab) then
        W.put(tab, host, P.x, y + P.middle - pitch() / 2, P.width, pitch())
    end
end

local function writeHeading()
    local active = ownPage.category() or book:GetActiveCategoryMixin()
    B.letters(bar.text, spellbook.BAR.size, active and nameOf(active) or SEARCH)
end

local function arrangeGroups()
    local count = 0
    for _, category in ipairs(book.categoryMixins) do
        local tab = book.CategoryTabSystem:GetTabButton(category:GetTabID())
        if category:IsAvailable() then
            count = count + 1
            placeGroup(count, category, tab)
        end
    end
    for _, category in ipairs(ownPage.categories()) do
        count = count + 1
        placeGroup(count, category, ownTab(category))
    end
    for index = count + 1, #groups do
        groups[index].text:Hide()
        groups[index].picture:Hide()
        W.showBand(groups[index].band, false)
    end
    writeHeading()
end

local function placeKeys()
    local K = spellbook.KEYS
    for side, key in pairs({ [-1] = keys.previous, [1] = keys.next }) do
        G.fitKey(key, K.size)
        key.frame:ClearAllPoints()
        key.frame:SetPoint("CENTER", host, "TOPLEFT", K.x + side * K.reach, -K.y)
    end
    G.placeRound(book.SettingsDropdown, host, 1)
end

local function arrangeTop()
    placeKeys()
    B.arrange(badge, skin, book.SearchBox, B.player())
end

local function settle()
    C_Timer.After(0, function()
        arrangeTop()
        for _, group in ipairs(groups) do
            fitGroup(group)
        end
    end)
end

function spellbook.revise(entries)
    for _, entry in ipairs(entries) do
        if ownPage.showing and entry.text == CONTEXT_ACTION_LABEL_CAST then
            entry.text, entry.dim = USE, false
        elseif ownPage.showing and entry.text == CONTEXT_ACTION_LABEL_BIND_TO_GAMEPAD_ACTION_BAR then
            entry.dim = false
        end
    end
    return xiv.PlayerSpells.withHints(entries)
end

function spellbook.arrange()
    local A, count = spellbook.BAR, columns()
    G.layout(skin, spellbook.WIDTH - (3 - count) * T.TILE.pitch, spellbook.HEIGHT, SPELLBOOK)
    W.layoutSlices(bar.art, host, A.x, A.y, T.width(count), A.height, 1)
    page.resize(count)
    ownPage.resize(count)
    arrangeGroups()
    arrangeTop()
    page.arrange()
end

local function dockTip(button, tooltip)
    if InputUtil.IsGamepadUIEnabled() then
        xiv.SlotCursor.dockBeside(skin.face, button, tooltip)
    end
end

local function dressHost()
    local A, K = spellbook.BAR, spellbook.WALL
    host = CreateFrame("Frame", nil, book)
    host:SetAllPoints(skin.face)
    stage = CreateFrame("Frame", nil, host)
    stage:SetAllPoints(host)
    W.wall(host, "BORDER", K.x, K.y, K.height)
    bar = { art = W.spellSlices(host, "BACKGROUND", "bar", A.cap), text = W.text(host, "LEFT", A.size, B.CREAM) }
    bar.text:SetPoint("LEFT", host, "TOPLEFT", A.x + A.text, -(A.y + A.height / 2))
    badge = B.new(host)
end

local function dressTools()
    hideRegions(book.SearchBoxIcon)
    hideRegions(book.SettingsTopFaceIcon)
    keys.previous = G.newKey(book.PreviousCategoryIcon, book.PreviousCategoryIcon.mappedButtonKey)
    keys.next = G.newKey(book.NextCategoryIcon, book.NextCategoryIcon.mappedButtonKey)
    hideRegions(book.SettingsDropdown)
    G.dressRound(book.SettingsDropdown, host, "gear")
    book.HelpPlateButton:SetAlpha(0)
    book.HelpPlateButton:EnableMouse(false)
    xiv.park(book.PagedSpellsFrame.PagingControls, xiv.hiddenParent)
    xiv.park(frame.MaximizeMinimizeButton, xiv.hiddenParent)
end

function spellbook.view()
    return PlayerSpellsFrame.SpellBookFrame
end

function spellbook.dress(window)
    frame, book = window, window.SpellBookFrame
    skin = G.newSkin(frame, book)
    G.addTitle(skin)
    G.addTitleLine(skin)
    G.loosen(skin)
    hideRegions(book)
    dressHost()
    dressTools()
    host:SetScript("OnShow", settle)
    xiv.SpellSearch.dress(book.SearchPreviewContainer, book.SearchBox)
    xiv.SpellFlyout.dress(skin, dockTip)
    page.dress(book, skin.face, stage, dockTip)
    ownPage.dress(book, skin.face, stage, dockTip, function()
        arrangeGroups()
        xiv.PlayerSpells.refreshPrompts(spellbook)
    end)

    hooksecurefunc(book, "UpdateAttic", arrangeTop)
    hooksecurefunc(book, "ResizeSearchBox", arrangeTop)
    hooksecurefunc(book, "OnActiveCategoryChanged", arrangeGroups)
    hooksecurefunc(book, "UpdateAllSpellData", arrangeGroups)
    hooksecurefunc(book.CategoryTabSystem, "Layout", arrangeGroups)
    return skin
end

function spellbook.needs()
    if xiv.setting("spellbook") ~= "ffxiv" then
        return tr("Change %1 from Default to use this setting.", tr("Spellbook"))
    end
    return nil
end

local function keepColumns(value)
    xiv.store("spellbookColumns", value)
    xiv.PlayerSpells.apply()
end

local function onLogin()
    if not spellbook.needs() then
        keepCompact()
        EventRegistry:RegisterCallback("PlayerSpellsFrame.OnManualMinimize", function() keepColumns("two") end, spellbook)
        EventRegistry:RegisterCallback("PlayerSpellsFrame.OnManualMaximize", function() keepColumns("three") end, spellbook)
    end
end

xiv.on("PLAYER_LOGIN", onLogin)
