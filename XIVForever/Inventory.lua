local _, xiv = ...

local tr = xiv.text

local inventory = {}
xiv.Inventory = inventory

inventory.OTHER = "Baganator"
inventory.PREFIX = "bags"
inventory.KEYS = KEYRING_CONTAINER
inventory.REAGENTS = Enum.BagIndex.ReagentBag
inventory.TABS = {
    { bag = 0, label = "1" }, { bag = 1, label = "2" }, { bag = 2, label = "3" }, { bag = 3, label = "4" },
    { bag = 4, label = "5" }, { bag = inventory.REAGENTS, icon = "crystal" }, { bag = inventory.KEYS, icon = "pouch" },
}
inventory.LEAST_ROWS = 4
inventory.LAYOUTS = {
    one = { pages = 1, columns = 5, margin = 19, gap = 0, top = 68, foot = 74, count = 18, money = 44.5, right = 14,
        tabs = { left = 13, right = 203, overlap = 10 } },
    two = { pages = 2, columns = 10, margin = 19, gap = 8, top = 72, foot = 72, count = 8, money = 36.5, right = 18,
        tabs = { left = 11, right = 493, overlap = 10 } },
    all = { pages = 0, columns = 10, margin = 19, gap = 8, top = 72, foot = 76, count = 12, money = 40.5, right = 18,
        tabs = { left = 11, right = 493, overlap = 10 } },
    plain = { pages = 0, columns = 10, margin = 19, gap = 8, top = 44, foot = 76, count = 12, money = 40.5, right = 18 },
}
inventory.PAGES = {
    [1] = { [0] = { 1, 0 }, [1] = { 2, 0 }, [2] = { 3, 0 }, [3] = { 4, 0 }, [4] = { 5, 0 }, [inventory.REAGENTS] = { 6, 0 },
        [inventory.KEYS] = { 7, 0 } },
    [2] = { [0] = { 1, 0 }, [1] = { 1, 1 }, [2] = { 2, 0 }, [3] = { 2, 1 }, [4] = { 3, 0 }, [inventory.REAGENTS] = { 3, 1 },
        [inventory.KEYS] = { 4, 0 } },
}
inventory.SYMBOLS = { [0x1] = "arrows", [0x2] = "bullets", [0x4] = "shard", [0x8] = "leather", [0x10] = "ink", [0x20] = "herbs",
    [0x40] = "gem", [0x80] = "gears", [0x200] = "ore", [0x400] = "mining", [0x8000] = "fish", [0x10000] = "food" }
inventory.TOKENS_GAP = 2
inventory.FIND = "PADBACK"
inventory.LEAVE = "PAD2"
inventory.SEARCH_FOOTER = "ContainerFrameBagItemSearchBoxFooterinputLegend"
inventory.COG = { key = "PADFORWARD", button = "XIVForeverBagsSettings",
    macro = "/click InputFunctionBindingButton_" .. GAMEPAD_FACE_TOP .. " LeftButton 1" }
inventory.TAB_HIDDEN = { "icon", "Count", "FreeSlots", "searchOverlay", "ItemContextOverlay" }

local W, G, S, groups, cursor = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.ItemGroups, xiv.SlotCursor
local frame = nil
local skin = nil
local keyTab = nil
local tabs = {}
local slots = {}
for _, tab in ipairs(inventory.TABS) do
    slots[tab.bag] = {}
end
local seen = {}
local blanks = { used = 0 }
local page = 0
local here = 0
local marked = nil
local regrouping = false
local spot = nil
local cogFrom = nil

local function padStyle()
    return InputUtil.IsGamepadUIEnabled()
end

local function spec()
    if not padStyle() then
        return inventory.LAYOUTS.plain
    end
    return inventory.LAYOUTS[xiv.setting("bagsLayout")]
end

local function collapsed(bag)
    local button = GamepadBagBar:GetBagButton(bag)
    return button ~= nil and button.isCollapsed == true
end

local function special(tab)
    if tab.icon or not tab.usable then
        return nil
    end
    local _, family = C_Container.GetContainerNumFreeSlots(tab.bag)
    return inventory.SYMBOLS[family]
end

local function usable(bag)
    if bag == inventory.KEYS then
        return GetCVarBool("showKeyring")
    end
    return C_Container.GetContainerNumSlots(bag) > 0
end

local function onPage(L, bag)
    if L.pages == 0 then
        return not collapsed(bag)
    end
    local pages = inventory.PAGES[L.pages]
    return pages[bag][1] == pages[page][1]
end

local function paintTabs(L)
    for _, tab in ipairs(tabs) do
        local on = tab.bag == here
        if L.pages > 0 then
            on = onPage(L, tab.bag)
        end
        G.paintTab(tab, tab.usable and on, tab.usable and onPage(L, tab.bag) or L.pages > 0 and tab.usable)
    end
end

local function stepInto(bag)
    if here ~= bag then
        here = bag
        paintTabs(spec())
    end
end

local function gather()
    for _, tab in ipairs(inventory.TABS) do
        wipe(slots[tab.bag])
    end
    for _, button in frame:EnumerateValidItems() do
        if not S.skins[button] then
            S.dress(button, skin.face, "bags")
            button:HookScript("OnEnter", inventory.enterSlot)
        end
        local bag = button:GetBagID()
        S.locate(button, bag, button:GetID())
        button:ClearAllPoints()
        S.mark(button, bag == marked)
        slots[bag][button:GetID()] = button
    end
end

local function enterBlank(blank)
    if blank.bag then
        inventory.turn(blank.bag)
    end
end

local function putBlank(L, bag, column, row)
    if not (InCombatLockdown() and padStyle()) then
        return
    end
    blanks.used = blanks.used + 1
    local blank = blanks[blanks.used]
    if not blank then
        blank = CreateFrame("Button", nil, skin.face)
        blank:SetSize(S.ICON, S.ICON)
        blank:EnableMouse(false)
        blank:SetScript("OnEnter", enterBlank)
        blanks[blanks.used] = blank
    end
    blank.bag = bag
    S.put(blank, skin.face, L, column, row)
    blank:Show()
end

local function dropBlanks()
    for index = blanks.used + 1, #blanks do
        blanks[index]:Hide()
    end
end

local function openSlots()
    local list = {}
    for _, tab in ipairs(inventory.TABS) do
        if not collapsed(tab.bag) then
            tAppendAll(list, slots[tab.bag])
        end
    end
    return list
end

local function sorted(L)
    return L.pages == 0 and xiv.setting("itemCategories")
end

local function layoutRun(L)
    local list = groups.fold(openSlots())
    for _, button in ipairs(list) do
        S.show(button, true)
    end
    if sorted(L) and #list > 0 then
        return groups.layout(groups.sort(list), skin.face, L)
    end

    for index, button in ipairs(list) do
        S.put(button, skin.face, L, (index - 1) % L.columns, math.floor((index - 1) / L.columns))
    end
    local rows = math.max(1, math.ceil(#list / L.columns))
    for at = #list, rows * L.columns - 1 do
        putBlank(L, nil, at % L.columns, rows - 1)
    end
    return S.depth(L, rows)
end

local function fillPage(L, bag, rows)
    local pages = inventory.PAGES[L.pages]
    local away = pages[bag][1] - pages[page][1]
    for _, tab in ipairs(inventory.TABS) do
        if pages[tab.bag][1] == pages[bag][1] then
            for at = #seen[tab.bag], rows * S.BLOCK - 1 do
                local column = pages[tab.bag][2] * S.BLOCK + at % S.BLOCK
                putBlank(L, bag, column, math.floor(at / S.BLOCK) + away * (rows + 1))
            end
        end
    end
end

local function layoutPages(L)
    local rows = inventory.LEAST_ROWS
    for _, tab in ipairs(inventory.TABS) do
        seen[tab.bag] = groups.fold(slots[tab.bag])
        rows = math.max(rows, math.ceil(#seen[tab.bag] / S.BLOCK))
    end

    local pages = inventory.PAGES[L.pages]
    local filled = nil
    for _, tab in ipairs(inventory.TABS) do
        local away, block = pages[tab.bag][1] - pages[page][1], pages[tab.bag][2]
        for index, button in ipairs(seen[tab.bag]) do
            local at = index - 1
            local row = math.floor(at / S.BLOCK) + away * (rows + 1)
            S.put(button, skin.face, L, block * S.BLOCK + at % S.BLOCK, row)
            S.show(button, away == 0)
        end
        if #seen[tab.bag] > 0 and filled ~= pages[tab.bag][1] then
            filled = pages[tab.bag][1]
            fillPage(L, tab.bag, rows)
        end
    end
    return S.depth(L, rows)
end

local function tokens()
    return ContainerFrameSettingsManager:GetTokenTrackerIfShown(frame)
end

local function layoutTabs(L)
    local pad = padStyle()
    skin.left.frame:SetShown(pad)
    skin.right.frame:SetShown(pad)
    if not pad then
        return
    end

    local shown = {}
    for _, tab in ipairs(tabs) do
        if tab.parent:IsShown() then
            tab.click:SetShown(L.pages > 0)
            if tab.bag == inventory.KEYS and L.pages == 1 then
                G.layoutKeyTab(tab, skin.face)
            else
                shown[#shown + 1] = tab
            end
        end
    end
    G.layoutTabs(skin.face, shown, L.tabs)
    paintTabs(L)
    G.layoutShoulder(skin.left, "LEFT")
    G.layoutShoulder(skin.right, "RIGHT")
end

local function firstShown(bag)
    for _, button in ipairs(slots[bag]) do
        if button:IsShown() then
            return button
        end
    end
    return nil
end

local function linkCursor(L)
    if InCombatLockdown() or not padStyle() then
        return
    end
    local all = {}
    for _, tab in ipairs(tabs) do
        SmartNavigation_AddJumpNavigationOverride(tab.parent, SMART_NAV_INPUT_DIRECTION.DOWN, firstShown(tab.bag))
        tAppendAll(all, slots[tab.bag])
    end
    SmartNavigation:SetUseGridNavigation(frame, not sorted(L))
    G.followRows(all, sorted(L))
end

local function paintFooter()
    local used, room = 0, 0
    for bag = BACKPACK_CONTAINER, NUM_TOTAL_EQUIPPED_BAG_SLOTS do
        local size = C_Container.GetContainerNumSlots(bag)
        room = room + size
        used = used + size - C_Container.GetContainerNumFreeSlots(bag)
    end
    G.writeFooter(skin.footer, used, room, GetMoney())
end

local function arrange()
    local L = spec()
    for _, tab in ipairs(tabs) do
        tab.usable = usable(tab.bag)
        G.showSymbol(tab, special(tab))
    end
    gather()

    blanks.used = 0
    groups.clear(skin.face)
    local bottom = L.pages == 0 and layoutRun(L) or layoutPages(L)
    dropBlanks()
    local tracker = tokens()
    local extra = tracker and tracker:GetHeight() + inventory.TOKENS_GAP or 0

    G.layout(skin, S.width(L), bottom + L.foot + extra, tr("Inventory"))
    layoutTabs(L)
    G.layoutFooter(skin.footer, skin.face, L, bottom)
    linkCursor(L)
end

local function place()
    if frame:IsShown() then
        G.place(frame, inventory.PREFIX, frame:GetWidth(), frame:GetHeight())
    end
end

local function paint()
    for _, button in frame:EnumerateValidItems() do
        S.paint(button)
    end
    paintFooter()
    cursor.update()
end

local function layoutSearch(_, box)
    G.layoutSearch(skin, box, padStyle() and 1 or 2)
end

local function layoutSort()
    if BagItemAutoSortButton:IsShown() then
        G.placeRound(BagItemAutoSortButton, skin.face, 2)
    end
end

local function layoutMoney()
    local L = spec()
    local tracker = tokens()
    local lift = tracker and tracker:GetHeight() + inventory.TOKENS_GAP or 0
    local purse = frame.MoneyFrame
    purse:ClearAllPoints()
    purse:SetPoint("RIGHT", skin.face, "BOTTOMRIGHT", -L.right, L.foot - L.money + lift)
    purse:SetWidth(frame:GetWidth() / 2)
end

local function refreshCursor()
    if not padStyle() then
        return
    end
    if not InCombatLockdown() then
        SmartNavigation:RefreshButtonGroups(frame)
    end
end

function inventory.turn(bag)
    if onPage(spec(), bag) or not usable(bag) then
        return
    end
    page = bag
    arrange()
    place()
    refreshCursor()
end

function inventory.enterSlot(button)
    local bag = button:GetBagID()
    S.paintNew(button)
    if spec().pages > 0 then
        inventory.turn(bag)
        return
    end
    stepInto(bag)
end

local function onBagEnter(_, button)
    local bag = button:GetBagID()
    if spec().pages > 0 then
        if frame:IsShown() and button:GetParent() == GamepadBagBar and not button:IsMouseMotionFocus() then
            inventory.turn(bag)
        end
        return
    end
    stepInto(bag)
    marked = bag
    for _, slot in ipairs(slots[bag]) do
        S.mark(slot, true)
    end
end

local function onBagLeave(_, button)
    marked = nil
    for _, slot in ipairs(slots[button:GetBagID()]) do
        S.mark(slot, false)
    end
end

local function wearable(bag)
    return bag > BACKPACK_CONTAINER
end

local function putIn(click)
    if click.bag == BACKPACK_CONTAINER then
        PutItemInBackpack()
    elseif wearable(click.bag) then
        PutItemInBag(click:GetParent():GetID())
    else
        PutKeyInKeyRing()
    end
end

local function onTabClick(click)
    if CursorHasItem() then
        putIn(click)
    else
        inventory.turn(click.bag)
    end
end

local function onTabDrag(click)
    if wearable(click.bag) then
        PickupBagFromSlot(click:GetParent():GetID())
    end
end

local function newClick(tab)
    local click = CreateFrame("Button", nil, tab.parent)
    click:SetAllPoints()
    click:RegisterForClicks("LeftButtonUp")
    click:RegisterForDrag("LeftButton")
    click:SetScript("OnDragStart", onTabDrag)
    click:SetScript("OnReceiveDrag", putIn)
    click:SetPropagateMouseMotion(true)
    click:SetPassThroughButtons("RightButton")
    click:SetScript("OnClick", onTabClick)
    click.bag = tab.bag
    return click
end

local function dressTab(entry)
    local button = keyTab
    if entry.bag ~= inventory.KEYS then
        button = GamepadBagBar.BagButtonArray[entry.bag + 1]
    end
    S.hideGameArt(button)
    S.parkKeys(button, inventory.TAB_HIDDEN)

    local tab = G.newTab(button)
    tab.bag = entry.bag
    tab.usable = false
    if entry.icon then
        G.tabIcon(tab, entry.icon)
    else
        tab.label:SetText(entry.label)
    end
    tab.click = newClick(tab)
    tabs[#tabs + 1] = tab
end

local function dress()
    skin = G.dress(frame, { frame.NineSlice, frame.Bg, frame.PortraitContainer, frame.TitleContainer, frame.CountContainer,
        frame.MoneyFrame, frame.FrameGlow })
    skin.left = G.newShoulder(skin.face, "PADLSHOULDER")
    skin.right = G.newShoulder(skin.face, "PADRSHOULDER")
    skin.left.frame:SetFrameLevel(frame:GetFrameLevel() + 20)
    skin.right.frame:SetFrameLevel(frame:GetFrameLevel() + 20)

    frame.TitleContainer:ClearAllPoints()
    frame.TitleContainer:SetPoint("TOPLEFT", frame, "TOPLEFT", G.EDGE, -G.EDGE)
    frame.TitleContainer:SetWidth(G.SEARCH.left - G.EDGE)
    frame.PortraitButton.Highlight:SetAlpha(0)
    G.dressRound(frame.PortraitButton, skin.face, "gear")
    G.dressRound(BagItemAutoSortButton, skin.face, "sort")
    xiv.park(frame.SearchBoxIcon, xiv.hiddenParent)

    skin.footer = G.newFooter(skin.face)
    for _, entry in ipairs(inventory.TABS) do
        dressTab(entry)
    end
end

local function idleHint(label)
    if label == CONTEXT_ACTION_LABEL_COLLAPSE or label == CONTEXT_ACTION_LABEL_EXPAND then
        return spec().pages > 0
    end
    return label == CONTEXT_ACTION_LABEL_MANAGE_BAG and keyTab:IsHighlightLocked()
end

local function cogOpens()
    return not CursorHasItem() and not MerchantFrame:IsShown() and not frame.PortraitButton:IsMenuOpen()
end

local function reviseHints(entries)
    local store, list = cursor.storeHint(), {}
    for _, entry in ipairs(entries) do
        if entry.keys[1] == inventory.LEAVE then
            list[#list + 1] = { keys = { inventory.FIND }, text = SEARCH, dim = false }
            if not xiv.Binds.inFight then
                list[#list + 1] = { keys = { inventory.COG.key }, text = SETTINGS, dim = not cogOpens() }
            end
        end
        if not idleHint(entry.text) and not (store and entry.keys[1] == cursor.KEY) then
            list[#list + 1] = entry
        end
    end
    if store then
        table.insert(list, math.min(2, #list + 1), store)
    end
    return list
end

local function dressPrompts()
    if padStyle() and not skin.prompted and frame.gamepadFooter.inputLegend then
        skin.prompted = true
        local relay = G.dressPrompts(skin, frame.gamepadFooter.inputLegend, reviseHints)
        cursor.watch(relay)
        xiv.on("PLAYER_REGEN_DISABLED", relay)
        G.dressOverPrompts(skin, frame[inventory.SEARCH_FOOTER])
    end
end

local function restingSlot()
    local button = SmartNavigation.currentButton
    local dressed = S.skins[button]
    if dressed and dressed.bag and dressed.face == skin.face and button:IsVisible() then
        return button
    end
    for _, slot in ipairs(openSlots()) do
        if slot:IsShown() then
            return slot
        end
    end
    return nil
end

local function aimCog(button)
    if not cogOpens() then
        button:SetAttribute("macrotext", "")
        xiv.Sounds.blocked()
        return
    end

    local cog, D = frame.PortraitButton, SMART_NAV_INPUT_DIRECTION
    cogFrom = restingSlot()
    G.steerCursor(cog, D.UP, cogFrom)
    G.steerCursor(cog, D.DOWN, cogFrom)
    G.steerCursor(cog, D.LEFT, cogFrom)
    G.steerCursor(cog, D.RIGHT, cogFrom)
    SmartNavigation:SetTargetButtonForFrame(frame, cog)
    button:SetAttribute("macrotext", inventory.COG.macro)
end

local function leaveCog()
    local slot = cogFrom
    cogFrom = nil
    if slot and frame:IsShown() and not InCombatLockdown() then
        SmartNavigation:SetTargetButtonForFrame(frame, slot)
    end
end

local function setupCog()
    local C = inventory.COG
    local button = CreateFrame("Button", C.button, UIParent, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyDown")
    button:SetAttribute("useOnKeyDown", true)
    button:SetAttribute("type", "macro")
    button:SetScript("PreClick", aimCog)

    local keys = {}
    for _, variant in ipairs(xiv.Pad.allVariants(C.key)) do
        keys[variant] = C.button
    end
    hooksecurefunc(frame, "FocusGamepad", function()
        xiv.Binds.claim(xiv.Binds.BAGS_SETTINGS, keys, false, true, false, true)
    end)
    hooksecurefunc(frame, "UnfocusGamepad", function()
        xiv.Binds.release(xiv.Binds.BAGS_SETTINGS)
    end)
    hooksecurefunc(frame.PortraitButton, "OnMenuClosed", function()
        C_Timer.After(0, leaveCog)
    end)
end

local function guardCursor()
    G.keepFromCursor(frame.CloseButton)
    G.keepFromCursor(frame.PortraitButton)
    for _, tab in ipairs(tabs) do
        G.keepFromCursor(tab.parent)
        G.keepFromCursor(tab.click)
    end
end

local function topAligned(nav, target, compensate)
    if target == frame and compensate and not InCombatLockdown() then
        nav:SetGridHeightCompensation(frame, false)
        nav:SetUseGridNavigation(frame, not sorted(spec()))
    end
end

function inventory.apply()
    if skin and frame:IsShown() then
        arrange()
        paint()
        place()
        layoutMoney()
        refreshCursor()
    end
end

local function regroup()
    regrouping = false
    if not frame:IsShown() then
        return
    end
    inventory.apply()
    if padStyle() then
        cursor.returnTo(frame, spot, openSlots())
    end
end

local function onItems()
    if groups.active() and not regrouping and frame:IsShown() then
        regrouping = true
        spot = cursor.spot(skin.face)
        C_Timer.After(0, regroup)
    end
    paint()
end

local function afterFight()
    guardCursor()
    if frame:IsShown() and padStyle() then
        SmartNavigation:SetGridHeightCompensation(frame, false)
        inventory.apply()
    end
end

function inventory.needs()
    if C_AddOns.IsAddOnLoaded(inventory.OTHER) then
        return tr("Off while %1 shows your bags.", inventory.OTHER)
    end
    return nil
end

function inventory.needsBags()
    if xiv.setting("bags") ~= "ffxiv" then
        return tr("Change %1 from Default to use this setting.", tr("Bags"))
    end
    return inventory.needs()
end

function inventory.setup()
    if inventory.needsBags() then
        return
    end
    frame = ContainerFrameCombinedBags
    keyTab = GamepadBagBar.BagButtonArray[#GamepadBagBar.BagButtonArray]
    dress()
    cursor.setup()
    guardCursor()
    setupCog()
    frame:HookScript("OnShow", dressPrompts)

    hooksecurefunc(frame, "UpdateItemLayout", arrange)
    hooksecurefunc(frame, "UpdateItems", onItems)
    hooksecurefunc(frame, "SetSearchBoxPoint", layoutSearch)
    hooksecurefunc(frame, "UpdateSearchBox", layoutSort)
    hooksecurefunc(frame, "UpdateCurrencyFrames", layoutMoney)
    hooksecurefunc("UpdateContainerFrameAnchors", place)
    hooksecurefunc(SmartNavigation, "SetGridHeightCompensation", topAligned)
    EventRegistry:RegisterCallback("BagSlot.OnEnter", onBagEnter, inventory)
    EventRegistry:RegisterCallback("BagSlot.OnLeave", onBagLeave, inventory)

    xiv.on("PLAYER_REGEN_ENABLED", afterFight)
    xiv.on("PLAYER_MONEY", paintFooter)
end

xiv.on("PLAYER_LOGIN", inventory.setup)
