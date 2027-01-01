local _, xiv = ...

local cursor = {}
xiv.SlotCursor = cursor

cursor.NAME = { gap = 2, level = 40 }
cursor.TIP = { gap = 4, room = 300, hand = 34, tab = 22 }
cursor.KEY = "PAD3"
cursor.STORE = "XIVForeverStoreButton"
cursor.watchers = {}

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot
local names = {}
local store = nil
local target = nil
local docked = { tooltip = nil, owner = nil, side = nil, space = 0, face = nil, y = 0, top = 0, gap = 0, stacked = false, watching = false, placing = false }

local function padStyle()
    return InputUtil.IsGamepadUIEnabled()
end

local function current()
    local button = SmartNavigation.currentButton
    local skin = S.skins[button]
    if skin and skin.bag and button:IsVisible() then
        return button, skin, S.item(button)
    end
    return nil
end

local function showName(button, skin, item)
    for face, name in pairs(names) do
        name.frame:Hide()
        xiv.ItemGroups.dodge(face, nil)
    end
    if not item then
        return
    end

    local N, name = cursor.NAME, names[skin.face]
    if not name then
        name = W.newTag(skin.face, N.level)
        names[skin.face] = name
    end
    W.showTag(name, item.itemName, "BOTTOM", button, "TOP", 0, N.gap)
    xiv.ItemGroups.dodge(skin.face, name.frame)
end

local function atBank(skin, item)
    return item ~= nil and skin.place ~= nil and BankFrame:IsShown() and not CursorHasItem()
end

local function assertStore()
    SetOverrideBindingClick(store, true, cursor.KEY, cursor.STORE, "RightButton")
end

local function aimStore(button)
    if InCombatLockdown() or button == target then
        return
    end
    target = button
    if button then
        store:SetAttribute("clickbutton", button)
        assertStore()
    else
        ClearOverrideBindings(store)
    end
end

local function newStore()
    store = CreateFrame("Button", cursor.STORE, UIParent, "SecureActionButtonTemplate")
    store:RegisterForClicks("AnyDown")
    store:SetAttribute("useOnKeyDown", true)
    store:SetAttribute("type", "click")
end

function cursor.watch(fn)
    cursor.watchers[#cursor.watchers + 1] = fn
end

function cursor.update()
    local button, skin, item = current()
    showName(button, skin, item)
    aimStore(button and atBank(skin, item) and button or nil)
    for _, fn in ipairs(cursor.watchers) do
        fn()
    end
end

function cursor.storeHint()
    if not target then
        return nil
    end
    return { keys = { cursor.KEY }, text = S.skins[target].place == "bank" and WITHDRAW or DEPOSIT }
end

function cursor.hasItem()
    local _, _, item = current()
    return item ~= nil or CursorHasItem()
end

local function middle(button, face)
    local x, y = button:GetCenter()
    return x - face:GetLeft(), y - face:GetTop()
end

function cursor.spot(face)
    local button, skin, item = current()
    if not button or skin.face ~= face then
        return nil
    end
    local x, y = middle(button, face)
    return { button = button, face = face, x = x, y = y, lost = (item and item.itemID) ~= skin.item }
end

function cursor.returnTo(frame, spot, list)
    if not spot or InCombatLockdown() or SmartNavigation.currentButton ~= spot.button then
        return
    end
    if not spot.lost and spot.button:IsShown() then
        return
    end

    local nearest, least = nil, math.huge
    for _, button in ipairs(list) do
        if button:IsShown() then
            local x, y = middle(button, spot.face)
            local away = (x - spot.x) ^ 2 + (y - spot.y) ^ 2
            if away < least then
                nearest, least = button, away
            end
        end
    end
    SmartNavigation:SetTargetButtonForFrame(frame, nearest)
end

local function keepStore(owner, _, key)
    if target and owner ~= store and key == cursor.KEY and not InCombatLockdown() then
        assertStore()
    end
end

local function room(face)
    local k = face:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local left, right = face:GetLeft() * k, face:GetRight() * k
    local before, after = left, UIParent:GetWidth() - right
    for frame, other in pairs(G.skins) do
        if other.face ~= face and frame:IsVisible() then
            local scale = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
            local from, to = other.face:GetLeft() * scale, other.face:GetRight() * scale
            if to <= left then
                before = math.min(before, left - to)
            elseif from >= right then
                after = math.min(after, from - right)
            end
        end
    end
    return before, after, left, UIParent:GetWidth() - right
end

local function putTooltip(y)
    docked.tooltip:ClearAllPoints()
    if docked.side == "LEFT" then
        docked.tooltip:SetPoint("TOPRIGHT", docked.face, "TOPLEFT", -docked.gap, y)
    else
        docked.tooltip:SetPoint("TOPLEFT", docked.face, "TOPRIGHT", docked.gap, y)
    end
end

local function putComparison(shopping, beside, beyond)
    if beyond then
        if docked.side == "LEFT" then
            shopping:SetPoint("TOPLEFT", docked.face, "TOPRIGHT", cursor.TIP.gap + beyond, docked.y)
        else
            shopping:SetPoint("TOPRIGHT", docked.face, "TOPLEFT", -cursor.TIP.gap - beyond, docked.y)
        end
    elseif docked.side == "LEFT" then
        shopping:SetPoint("TOPRIGHT", docked.tooltip, "TOPLEFT", -beside, 0)
    else
        shopping:SetPoint("TOPLEFT", docked.tooltip, "TOPRIGHT", beside, 0)
    end
end

local function stackComparisons(tooltip, k)
    local T, side = cursor.TIP, docked.side == "LEFT" and "RIGHT" or "LEFT"
    local most = UIParent:GetHeight() / k - 2 * T.gap
    local height, beside = tooltip:GetHeight(), 0
    for _, shopping in ipairs(tooltip.shoppingTooltips) do
        if shopping:IsShown() then
            local tall = T.tab + shopping:GetHeight()
            shopping:ClearAllPoints()
            if height + tall <= most then
                shopping:SetPoint("TOP" .. side, tooltip, "TOP" .. side, 0, -height - T.tab)
                height = height + tall
            else
                putComparison(shopping, beside, nil)
                beside = beside + shopping:GetWidth()
            end
        end
    end
    putTooltip(docked.y + math.max(0, height + T.gap - docked.top))
end

local function spreadComparisons(tooltip, k)
    local space, beside, beyond = docked.space / k - docked.gap - tooltip:GetWidth(), 0, 0
    for index = #tooltip.shoppingTooltips, 1, -1 do
        local shopping = tooltip.shoppingTooltips[index]
        if shopping:IsShown() then
            local width = shopping:GetWidth()
            local fits = beside + width <= space
            shopping:ClearAllPoints()
            putComparison(shopping, beside, not fits and beyond or nil)
            beside, beyond = beside + (fits and width or 0), beyond + (fits and 0 or width)
        end
    end
end

local function dockComparisons()
    local tooltip = docked.tooltip
    if not tooltip or docked.placing or TooltipComparisonManager.tooltip ~= tooltip or tooltip:GetOwner() ~= docked.owner then
        return
    end
    docked.placing = true
    local k = tooltip:GetEffectiveScale() / UIParent:GetEffectiveScale()
    if docked.stacked then
        stackComparisons(tooltip, k)
    else
        spreadComparisons(tooltip, k)
    end
    docked.placing = false
end

local function watchComparisons(tooltip)
    if docked.watching then
        return
    end
    docked.watching = true
    for _, shopping in ipairs(tooltip.shoppingTooltips) do
        hooksecurefunc(shopping, "SetPoint", dockComparisons)
    end
end

local function gapFor(button, face, side)
    if side == "RIGHT" or not padStyle() then
        return cursor.TIP.gap
    end
    local inset = button:GetLeft() - face:GetLeft() * face:GetEffectiveScale() / button:GetEffectiveScale()
    return math.max(cursor.TIP.gap, cursor.TIP.hand - inset)
end

local function dock(tooltip, button, face, side, space, stacked)
    local top, k = button:GetTop() * button:GetEffectiveScale(), tooltip:GetEffectiveScale()
    docked.tooltip, docked.owner, docked.side, docked.space, docked.face = tooltip, tooltip:GetOwner(), side, space, face
    docked.y, docked.top = (top - face:GetTop() * face:GetEffectiveScale()) / k, top / k
    docked.gap, docked.stacked = gapFor(button, face, side), stacked
    tooltip:SetAnchorType("ANCHOR_NONE", 0, 0)
    putTooltip(docked.y)
    dockComparisons()
end

function cursor.dockBeside(face, button, tooltip)
    watchComparisons(tooltip)
    local need, before, after, left, right = cursor.TIP.room, room(face)
    if before >= need then
        dock(tooltip, button, face, "LEFT", before, false)
    elseif after >= need then
        dock(tooltip, button, face, "RIGHT", after, false)
    elseif left >= need and (before >= after or right < need) then
        dock(tooltip, button, face, "LEFT", before, true)
    elseif right >= need then
        dock(tooltip, button, face, "RIGHT", after, true)
    end
end

function cursor.dockTip(button, tooltip)
    local skin = S.skins[button]
    if skin and padStyle() then
        cursor.dockBeside(skin.face, button, tooltip)
    end
end

local function onFight()
    if target then
        target = nil
        ClearOverrideBindings(store)
    end
end

function cursor.setup()
    if store then
        return
    end
    newStore()
    hooksecurefunc(SmartNavigation, "SelectButton", cursor.update)
    hooksecurefunc("SetOverrideBindingClick", keepStore)
    hooksecurefunc("ContainerFrameItemButton_CalculateItemTooltipAnchors", cursor.dockTip)
    BankFrame:HookScript("OnShow", cursor.update)
    BankFrame:HookScript("OnHide", cursor.update)
    xiv.on("CURSOR_CHANGED", cursor.update)
    xiv.on("PLAYER_REGEN_DISABLED", onFight)
    xiv.on("PLAYER_REGEN_ENABLED", cursor.update)
end
