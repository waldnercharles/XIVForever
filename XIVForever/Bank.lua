local _, xiv = ...

local tr = xiv.text

local bank = {}
xiv.Bank = bank

bank.PREFIX = "bank"
bank.LAYOUT = { columns = 10, margin = 19, gap = 8, top = 72, bare = 44, foot = 95, line = 48, count = 39, money = 67.5,
    right = 18, tabs = { left = 11, right = 493, overlap = 8 } }
bank.LINE = { x = 14, width = 476 }
bank.BAGS = { top = 8, pitch = 37 }
bank.BUY = { x = 8, middle = 69, text = 67.5, gap = 8, width = 150, size = 12, color = { 0.8, 0.8, 0.8 }, short = { 1, 0.35, 0.3 } }
bank.PAGE_HIDDEN = { "Background", "Icon", "SelectedTexture", "TabGlow", "HighlightTexture" }
bank.SLOT_HIDDEN = { "Background", "HighlightTexture" }

local W, G, S, groups, cursor = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.ItemGroups, xiv.SlotCursor
local frame = nil
local panel = nil
local skin = nil
local pages = {}
local shown = {}
local slots = {}
local regrouping = false
local spot = nil

local function dockTip(button)
    cursor.dockTip(button, GameTooltip)
end

local function dressSlot(button)
    if not S.skins[button] then
        S.dress(button, skin.face, "bank")
        S.parkKeys(button, bank.SLOT_HIDDEN)
        hooksecurefunc(button, "Refresh", bank.onSlot)
        button:HookScript("OnEnter", dockTip)
    end
    S.locate(button, button:GetBankTabID(), button:GetContainerSlotID())
end

local function gather()
    wipe(slots)
    for button in panel:EnumerateValidItems() do
        dressSlot(button)
        button:ClearAllPoints()
        slots[#slots + 1] = button
    end
    table.sort(slots, function(a, b)
        if a:GetBankTabID() ~= b:GetBankTabID() then
            return a:GetBankTabID() < b:GetBankTabID()
        end
        return a:GetContainerSlotID() < b:GetContainerSlotID()
    end)
end

local function topRow()
    local top = {}
    for _, button in ipairs(slots) do
        if button:IsShown() then
            local y = select(5, button:GetPoint())
            if not top.y or y > top.y then
                top = { y = y }
            end
            if y == top.y then
                top[#top + 1] = button
            end
        end
    end
    return top
end

local function across(button)
    return (select(4, button:GetPoint()) + S.ICON / 2) / frame:GetWidth()
end

local function under(top, share)
    local nearest = top[1]
    for _, button in ipairs(top) do
        if math.abs(across(button) - share) < math.abs(across(nearest) - share) then
            nearest = button
        end
    end
    return nearest
end

local function steerTabs(top)
    local D = SMART_NAV_INPUT_DIRECTION
    for index, tab in ipairs(shown) do
        G.steerCursor(tab.parent, D.LEFT, index == 1 or shown[index - 1].parent)
        G.steerCursor(tab.parent, D.RIGHT, index == #shown or shown[index + 1].parent)
        G.steerCursor(tab.parent, D.UP, frame.BankItemSearchBox)
        G.steerCursor(tab.parent, D.DOWN, under(top, (index - 0.5) / #shown))
    end
    G.steerCursor(panel.AutoSortButton, D.DOWN, #shown > 1 and shown[#shown].parent or nil)
end

local function steer()
    local UP, DOWN = SMART_NAV_INPUT_DIRECTION.UP, SMART_NAV_INPUT_DIRECTION.DOWN
    local top = topRow()
    steerTabs(top)
    for _, button in ipairs(slots) do
        G.steerCursor(button, UP, nil)
    end
    G.widenBelow(slots, true)
    if #shown > 1 then
        for _, button in ipairs(top) do
            G.steerCursor(button, UP, shown[math.ceil(across(button) * #shown)].parent)
        end
    end
    for button in frame.itemButtonBagPool:EnumerateActive() do
        G.widenCursor(button, UP, true)
        G.widenCursor(button, DOWN, true)
    end
end

local function canBuy()
    return C_Bank.FetchNextPurchasableBankTabData(panel:GetActiveBankType()) ~= nil and panel.PurchaseButton:IsShown()
end

local function layoutSlots(L)
    local list = groups.fold(slots)
    groups.clear(skin.face)
    if xiv.setting("itemCategories") and #list > 0 then
        return groups.layout(groups.sort(list), skin.face, L)
    end

    for index, button in ipairs(list) do
        S.put(button, skin.face, L, (index - 1) % L.columns, math.floor((index - 1) / L.columns))
    end
    return S.depth(L, math.max(1, math.ceil(#list / L.columns)))
end

local function layoutBags(L, bottom)
    local B = bank.BAGS
    local index = 0
    for button in frame.itemButtonBagPool:EnumerateActive() do
        index = button.bagSlotID - 2
        local k = button:GetScale()
        S.place(button, skin.face, (L.margin + index * B.pitch) / k, (bottom + B.top) / k)
    end
end

local function layoutButtons(list, middle)
    local B = bank.BUY
    local x = B.x
    for _, entry in ipairs(list) do
        G.layoutButton(entry, B.width)
        entry.button:ClearAllPoints()
        entry.button:SetPoint("LEFT", skin.face, "TOPLEFT", x, -middle)
        x = x + B.width + B.gap
    end
    return x
end

local function layoutBuy(bottom)
    local middle = bottom + bank.BUY.middle
    local buying = canBuy()
    skin.cost:SetShown(buying)
    if not buying then
        layoutButtons(skin.moves, middle)
        return
    end

    local x = layoutButtons({ skin.buy }, middle)
    skin.cost:ClearAllPoints()
    skin.cost:SetPoint("LEFT", skin.face, "TOPLEFT", x, -(bottom + bank.BUY.text))
end

local function paintFooter()
    local used, room = 0, 0
    for _, tab in ipairs(C_Bank.FetchPurchasedBankTabData(panel:GetActiveBankType())) do
        local size = C_Container.GetContainerNumSlots(tab.ID)
        room = room + size
        used = used + size - C_Container.GetContainerNumFreeSlots(tab.ID)
    end
    local stored = C_Bank.DoesBankTypeSupportMoneyTransfer(panel:GetActiveBankType())
    G.writeFooter(skin.footer, used, room, stored and C_Bank.FetchDepositedMoney(panel:GetActiveBankType()) or GetMoney())

    local nextTab = C_Bank.FetchNextPurchasableBankTabData(panel:GetActiveBankType())
    if nextTab then
        local B = bank.BUY
        local color = nextTab.canAfford and B.color or B.short
        skin.cost:SetText(xiv.Money.signed(nextTab.tabCost, B.size, color))
        skin.cost:SetTextColor(color[1], color[2], color[3])
    end
end

local function place()
    local k = math.min(xiv.Layout.scale(bank.PREFIX), (UIParent:GetHeight() - G.SCREEN_GAP) / frame:GetHeight())
    frame:SetScale(k)
end

local function arrange()
    if not frame:IsShown() then
        return
    end

    local L = bank.LAYOUT
    gather()
    local bottom = layoutSlots({ columns = L.columns, margin = L.margin, gap = L.gap, top = #shown > 1 and L.top or L.bare })
    for _, button in ipairs(slots) do
        S.paint(button)
    end
    local width, height = S.width(L), bottom + L.foot
    layoutBuy(bottom)
    G.layout(skin, width, height, BANK)
    W.layoutLine(skin.line, skin.face, bank.LINE.x, bottom + L.line, bank.LINE.width, 1)
    panel:SetSize(width, height)
    layoutBags(L, bottom)
    G.layoutFooter(skin.footer, skin.face, L, bottom)
    G.layoutSearch(skin, frame.BankItemSearchBox, 1)
    paintFooter()
    place()
    steer()
    cursor.update()
end

local function regroup()
    regrouping = false
    if frame:IsShown() then
        arrange()
        if InputUtil.IsGamepadUIEnabled() and not InCombatLockdown() then
            SmartNavigation:RefreshButtonGroups(frame)
            cursor.returnTo(frame, spot, slots)
        end
    end
end

function bank.onSlot(button)
    if groups.active() and not regrouping then
        regrouping = true
        spot = cursor.spot(skin.face)
        C_Timer.After(0, regroup)
    end
    S.paint(button)
    cursor.update()
end

local function showHints()
    local nav, list = SmartNavigation, {}
    if nav.currentButton and nav.activeInfo and nav.activeInfo.frame == frame then
        if cursor.hasItem() then
            list[#list + 1] = { keys = { "PAD1" }, text = ACTION_LABEL_SELECT }
        end
        list[#list + 1] = cursor.storeHint()
        list[#list + 1] = { keys = { "PAD2" }, text = CursorHasItem() and FRAME_ACTION_BACK or FRAME_ACTION_CLOSE }
    end
    G.showPrompts(skin.prompts, list)
end

local function startOnSlot()
    if frame:IsShown() and not InCombatLockdown() then
        SmartNavigation:SetTargetButtonForFrame(frame, slots[1])
    end
end

local function onShow()
    if InputUtil.IsGamepadUIEnabled() then
        C_Timer.After(0, startOnSlot)
    end
end

local function dressPage(parent)
    local tab = G.newTab(parent)
    S.parkKeys(parent, bank.PAGE_HIDDEN)
    pages[parent] = tab
    return tab
end

local function onPages()
    wipe(shown)
    for parent in frame.bankPageTabPool:EnumerateActive() do
        local tab = pages[parent] or dressPage(parent)
        local on = parent.bankType == panel:GetActiveBankType() and parent.pageNumber == (panel.currentPage or 1)
        tab.label:SetText(parent.pageNumber)
        tab.order = parent.bankType * 100 + parent.pageNumber
        G.paintTab(tab, on, true)
        shown[#shown + 1] = tab
    end
    table.sort(shown, function(a, b)
        return a.order < b.order
    end)
    if #shown == 1 then
        shown[1].parent:Hide()
        return
    end
    G.layoutTabs(skin.face, shown, bank.LAYOUT.tabs)
    steer()
end

local function paintBag(button)
    S.locate(button, button:GetBagAndSlot())
    S.paint(button)
end

local function onBags()
    for button in frame.itemButtonBagPool:EnumerateActive() do
        if not S.skins[button] then
            S.dress(button, skin.face)
            S.parkKeys(button, bank.SLOT_HIDDEN)
            hooksecurefunc(button, "SetItemLocation", paintBag)
            button:HookScript("OnEnter", dockTip)
        end
        paintBag(button)
    end
end

local function onBagGlow(_, bag, lit)
    for button in panel:EnumerateValidItems() do
        if button:GetBankTabID() == bag then
            S.mark(button, lit)
        end
    end
end

local function plainRegions()
    local list = {}
    for _, region in ipairs({ frame:GetRegions() }) do
        list[#list + 1] = region
    end
    return list
end

local function dress()
    local hidden = plainRegions()
    for _, part in ipairs({ frame.NineSlice, frame.PortraitContainer, frame.TitleContainer, frame.FrameGlow, panel.NineSlice,
        panel.EdgeShadows, panel.MoneyDisplay, panel.MoneyFrame.Border, panel.MoneyFrame.MoneyDisplay }) do
        hidden[#hidden + 1] = part
    end
    skin = G.dress(frame, hidden)
    skin.footer = G.newFooter(skin.face)
    skin.cost = W.label(skin.face, "LEFT")
    W.font(skin.cost, bank.BUY.size)
    skin.buy = G.dressButton(panel.PurchaseButton)
    skin.moves = { G.dressButton(panel.MoneyFrame.DepositButton), G.dressButton(panel.MoneyFrame.WithdrawButton) }
    skin.line = W.line(skin.face, "ARTWORK")
    skin.prompts = G.newPrompts(skin, skin.face)
    G.dressRound(panel.AutoSortButton, skin.face, "sort")
    G.keepFromCursor(panel.MoneyDisplay)
    G.keepFromCursor(panel.MoneyFrame.MoneyDisplay)
end

function bank.apply()
    if skin and frame:IsShown() then
        arrange()
        onBags()
    end
end

function bank.needs()
    if xiv.setting("bank") ~= "ffxiv" then
        return tr("Off while %1 is set to Default.", tr("Bank"))
    end
    return xiv.Inventory.needs()
end

function bank.setup()
    if bank.needs() then
        return
    end
    frame, panel = BankFrame, BankPanel
    dress()
    cursor.setup()
    cursor.watch(showHints)

    frame:HookScript("OnShow", onShow)
    hooksecurefunc(frame, "RefreshPageTabs", onPages)
    hooksecurefunc(frame, "RefreshBagButtons", onBags)
    hooksecurefunc(panel, "GenerateItemSlotsForSelectedTab", arrange)
    hooksecurefunc(panel, "ToggleButtonGlowForItemsOfBankBag", onBagGlow)
    hooksecurefunc(panel, "Clean", bank.apply)
    hooksecurefunc(panel.MoneyDisplay, "Refresh", bank.apply)
    xiv.on("PLAYER_MONEY", bank.apply)
end

xiv.on("PLAYER_LOGIN", bank.setup)
