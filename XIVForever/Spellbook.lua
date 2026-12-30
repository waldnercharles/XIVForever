local _, xiv = ...

local tr = xiv.text

local spellbook = {}
xiv.Spellbook = spellbook

spellbook.PREFIX = "spellbook"
spellbook.ADDON = "Blizzard_PlayerSpells"
spellbook.GOLD = { 216 / 255, 187 / 255, 125 / 255 }
spellbook.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
spellbook.LOAD_AFTER = 1
spellbook.COMPACT = "spellBookMinimize"
spellbook.WIDTH = 970
spellbook.HEIGHT = 512
spellbook.WALL = { x = 200, y = 34, height = 464 }
spellbook.GROUP = { x = 12, y = 38, width = 182, height = 33, pitch = 25, text = 10, size = 20, middle = 16.5, press = 4, alpha = 178 / 255, lit = 0.35 }
spellbook.BAR = { x = 206, y = 40, height = 50, cap = 15, text = 14, size = 19 }
spellbook.SEARCH = { gap = 18, key = 18, space = 5, width = 150, title = 110, least = 100 }
spellbook.JOB = { gap = 10, y = 19.5, size = 23, icon = 30, space = 2 }
spellbook.LEVEL = { y = 22, size = 12, gap = 4 }
spellbook.KEYS = { x = 103, y = 484, reach = 20, size = 20 }
spellbook.GEAR = { key = 18, gap = 3 }

local W, G, page = xiv.Window, xiv.GameWindow, xiv.SpellPage
local frame, book = nil, nil
local skin = nil
local outer = {}
local host = nil
local badge = nil
local bar = nil
local groups = {}
local lit = {}
local keys = {}
local prompted = false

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

local function letters(label, size, text)
    W.font(label, size, xiv.labelFont("Cinzel-Regular.ttf", text))
    label:SetText(text)
end

local function nameOf(group)
    if group.skillLineIndex then
        return C_SpellBook.GetSpellBookSkillLineInfo(group.skillLineIndex).name
    end
    return group:GetName()
end

local function newGroup()
    return { band = W.band(host, 1, W.GOLD_BAND), text = W.text(host, "LEFT", spellbook.GROUP.size, spellbook.GOLD), tab = nil }
end

local function fitGroup(group)
    local P = spellbook.GROUP
    group.text:SetTextScale(1)
    local wide = group.text:GetUnboundedStringWidth()
    if wide > P.width - P.text then
        group.text:SetTextScale((P.width - P.text) / wide)
    end
end

local function paintBand(group)
    local P = spellbook.GROUP
    local chosen, hot = group.tab:IsSelected(), lit[group.tab]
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

local function dressTab(tab)
    if lit[tab] ~= nil then
        return
    end
    lit[tab] = false
    tab:SetAlpha(0)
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

local function placeGroup(index, category, tab)
    local P = spellbook.GROUP
    local y = P.y + (index - 1) * P.pitch
    local group = groups[index] or newGroup()
    groups[index] = group
    group.tab = tab
    letters(group.text, P.size, nameOf(category))
    fitGroup(group)
    group.text:ClearAllPoints()
    group.text:SetPoint("LEFT", host, "TOPLEFT", P.x + P.text, -(y + P.middle))
    W.layoutBand(group.band, host, P.x, y, P.width, P.height)
    group.text:Show()
    paintBand(group)

    dressTab(tab)
    W.put(tab, host, P.x, y + P.press, P.width, P.pitch)
end

local function writeHeading()
    local active = book:GetActiveCategoryMixin()
    letters(bar.text, spellbook.BAR.size, active and nameOf(active) or SEARCH)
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
    for index = count + 1, #groups do
        groups[index].text:Hide()
        W.showBand(groups[index].band, false)
    end
    writeHeading()
end

local function writeBadge(right)
    local J, V, name, class = spellbook.JOB, spellbook.LEVEL, UnitClass("player")
    letters(badge.name, J.size, name)
    badge.name:SetPoint("RIGHT", host, "TOPLEFT", right, -J.y)
    xiv.JobIcons.paint(badge.icon, xiv.JobIcons.glyph(xiv.JobIcons.of(class)), nil, class, "icon")
    xiv.JobIcons.show(badge.icon, true)

    local level = xiv.capitals(string.format(UNIT_LEVEL_TEMPLATE, UnitLevel("player")))
    W.font(badge.level, V.size, xiv.labelFont("MiedingerMedium.ttf", level))
    badge.level:SetText(level)
    local left = right - badge.name:GetStringWidth() - J.space - J.icon
    badge.icon:SetPoint("TOPLEFT", host, "TOPLEFT", left, -(J.y - J.icon / 2))
    badge.level:SetPoint("RIGHT", host, "TOPLEFT", left - V.gap, -V.y)
    return left
end

local function roomFor(right)
    local F = spellbook.SEARCH
    local key = InputUtil.IsGamepadUIEnabled() and keys.search.frame:GetWidth() + F.space or 0
    return right - F.gap - F.title - key
end

local function placeSearch(left)
    local F, V, box = spellbook.SEARCH, spellbook.LEVEL, book.SearchBox
    local right = left - V.gap - badge.level:GetStringWidth()
    G.fitKey(keys.search, F.key)
    badge.level:SetShown(roomFor(right) >= F.least)
    if not badge.level:IsShown() then
        right = left
    end
    skin.field = skin.field or G.dressSearch(box)
    box:ClearAllPoints()
    box:SetPoint("TOPRIGHT", host, "TOPLEFT", right - F.gap, -G.SEARCH.y)
    G.layoutField(skin.field, box, math.min(F.width, roomFor(right)), G.SEARCH.height)
    keys.search.frame:ClearAllPoints()
    keys.search.frame:SetPoint("RIGHT", box, "LEFT", -F.space, 0)
end

local function placeKeys()
    local K, V = spellbook.KEYS, spellbook.GEAR
    for side, key in pairs({ [-1] = keys.previous, [1] = keys.next }) do
        G.fitKey(key, K.size)
        key.frame:ClearAllPoints()
        key.frame:SetPoint("CENTER", host, "TOPLEFT", K.x + side * K.reach, -K.y)
    end
    G.placeRound(book.SettingsDropdown, host, 1)
    G.fitKey(keys.settings, V.key)
    keys.settings.frame:ClearAllPoints()
    keys.settings.frame:SetPoint("RIGHT", book.SettingsDropdown, "LEFT", -V.gap, 0)
end

local function arrangeTop()
    local R, V, key = G.ROUND, spellbook.GEAR, keys.settings.frame
    placeKeys()
    local right = skin.face:GetWidth() - R.x - R.size / 2
    if InputUtil.IsGamepadUIEnabled() then
        right = right - V.gap - key:GetWidth()
    end
    placeSearch(writeBadge(right - spellbook.JOB.gap))
end

local function settle()
    C_Timer.After(0, function()
        arrangeTop()
        for _, group in ipairs(groups) do
            fitGroup(group)
        end
    end)
end

local function dressPrompts()
    if prompted or not frame.spellsFrameFooter then
        return
    end
    prompted = true
    G.dressPrompts(skin, frame.spellsFrameFooter.inputLegend, G.same)
    G.dressOverPrompts(skin, frame.SpellBookFrameSearchBoxFooterinputLegend)
end

local function arrangeBook()
    local B, count = spellbook.BAR, columns()
    local width = spellbook.WIDTH - (3 - count) * page.TILE.pitch
    G.layout(skin, width, spellbook.HEIGHT, SPELLBOOK)
    W.layoutSlices(bar.art, host, B.x, B.y, page.width(count), B.height, 1)
    page.resize(count)
    arrangeGroups()
    arrangeTop()
    page.arrange()
end

local function keepPlace()
    if G.free(frame) then
        SetUIPanelAttribute(frame, "area", "left")
        SetUIPanelAttribute(frame, "width", skin.face:GetWidth())
    end
end

local function showGameFrame(shown)
    for part, alpha in pairs(outer) do
        part:SetAlpha(shown and alpha or 0)
    end
    skin.face:SetAlpha(shown and 0 or 1)
    if shown and InputUtil.IsGamepadUIEnabled() then
        skin.close:Hide()
    end
end

local function arrange()
    if book:IsShown() then
        arrangeBook()
    else
        G.layout(skin, frame.talentsWidth, frame.talentsHeight, "")
    end
    showGameFrame(not book:IsShown())
    G.rescale(frame, spellbook.PREFIX)
    keepPlace()
    dressPrompts()
end

local function dockTip(button, tooltip)
    if InputUtil.IsGamepadUIEnabled() then
        xiv.SlotCursor.dockBeside(skin.face, button, tooltip)
    end
end

local function dressHost()
    local B, K = spellbook.BAR, spellbook.WALL
    host = CreateFrame("Frame", nil, book)
    host:SetAllPoints(skin.face)
    W.wall(host, "BORDER", K.x, K.y, K.height)
    bar = { art = W.spellSlices(host, "BACKGROUND", "bar", B.cap), text = W.text(host, "LEFT", B.size, spellbook.CREAM) }
    bar.text:SetPoint("LEFT", host, "TOPLEFT", B.x + B.text, -(B.y + B.height / 2))
    badge = { icon = xiv.JobIcons.new(host, "ARTWORK", spellbook.JOB.icon), level = W.text(host, "RIGHT", spellbook.LEVEL.size, spellbook.CREAM),
        name = W.text(host, "RIGHT", spellbook.JOB.size, spellbook.GOLD) }
end

local function dressTools()
    keys.search = G.newKey(book.SearchBoxIcon, book.SearchBoxIcon.mappedButtonKey)
    keys.settings = G.newKey(book.SettingsTopFaceIcon, book.SettingsTopFaceIcon.mappedButtonKey)
    keys.previous = G.newKey(book.PreviousCategoryIcon, book.PreviousCategoryIcon.mappedButtonKey)
    keys.next = G.newKey(book.NextCategoryIcon, book.NextCategoryIcon.mappedButtonKey)
    hideRegions(book.SettingsDropdown)
    G.dressRound(book.SettingsDropdown, host, "gear")
    book.HelpPlateButton:SetAlpha(0)
    book.HelpPlateButton:EnableMouse(false)
    xiv.park(book.PagedSpellsFrame.PagingControls, xiv.hiddenParent)
    xiv.park(frame.MaximizeMinimizeButton, xiv.hiddenParent)
end

local function dress()
    frame, book = PlayerSpellsFrame, PlayerSpellsFrame.SpellBookFrame
    local parts = G.frameArt(frame)
    for _, part in ipairs(parts) do
        outer[part] = part:GetAlpha()
    end
    for _, texture in ipairs({ frame.CloseButton:GetNormalTexture(), frame.CloseButton:GetPushedTexture(), frame.CloseButton:GetHighlightTexture() }) do
        outer[texture] = texture:GetAlpha()
    end
    skin = G.dress(frame, parts)
    G.addTitleLine(skin)
    G.loosen(skin)
    hideRegions(book)
    dressHost()
    dressTools()
    host:SetScript("OnShow", settle)
    xiv.SpellSearch.dress(book.SearchPreviewContainer, book.SearchBox)
    xiv.SpellFlyout.dress(skin, dockTip)
    page.dress(book, skin.face, host, dockTip)

    hooksecurefunc(frame, "UpdateSize", arrange)
    hooksecurefunc(frame, "UpdateFrameTitle", arrange)
    hooksecurefunc(frame, "SetTabMinimized", keepPlace)
    hooksecurefunc(book, "UpdateAttic", arrangeTop)
    hooksecurefunc(book, "ResizeSearchBox", arrangeTop)
    hooksecurefunc(book, "OnActiveCategoryChanged", arrangeGroups)
    hooksecurefunc(book, "UpdateAllSpellData", arrangeGroups)
    hooksecurefunc(book.CategoryTabSystem, "Layout", arrangeGroups)
    xiv.on("PLAYER_LEVEL_CHANGED", arrange)
    xiv.on("PLAYER_REGEN_ENABLED", arrange)
end

local function dressWhenFree()
    if skin or InCombatLockdown() or PlayerSpellsFrame:IsShown() then
        return
    end
    dress()
end

local function onLoaded()
    dressWhenFree()
    if not skin then
        xiv.on("PLAYER_REGEN_ENABLED", dressWhenFree)
        PlayerSpellsFrame:HookScript("OnHide", dressWhenFree)
    end
end

function spellbook.apply()
    if skin then
        arrange()
    end
end

function spellbook.keepColumns(value)
    xiv.store("spellbookColumns", value)
    spellbook.apply()
end

function spellbook.needs()
    if xiv.setting("spellbook") ~= "ffxiv" then
        return tr("Off while %1 is set to Default.", tr("Spellbook"))
    end
    return nil
end

local function loadEarly()
    if not InCombatLockdown() then
        C_AddOns.LoadAddOn(spellbook.ADDON)
    end
end

function spellbook.setup()
    if not spellbook.needs() then
        keepCompact()
        EventRegistry:RegisterCallback("PlayerSpellsFrame.OnManualMinimize", function() spellbook.keepColumns("two") end, spellbook)
        EventRegistry:RegisterCallback("PlayerSpellsFrame.OnManualMaximize", function() spellbook.keepColumns("three") end, spellbook)
        EventUtil.ContinueOnAddOnLoaded(spellbook.ADDON, onLoaded)
        C_Timer.After(spellbook.LOAD_AFTER, loadEarly)
    end
end

xiv.on("PLAYER_LOGIN", spellbook.setup)
