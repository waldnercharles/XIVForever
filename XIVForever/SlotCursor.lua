local _, xiv = ...

local cursor = {}
xiv.SlotCursor = cursor

cursor.NAME = { size = 14, height = 24, pad = 8, over = 4, gap = 2, level = 40, color = { 1, 1, 1 } }
cursor.TIP = { gap = 4, room = 300, hand = 34 }
cursor.KEY = "PAD3"
cursor.STORE = "XIVForeverStoreButton"
cursor.watchers = {}

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot
local names = {}
local store = nil
local target = nil
local docked = { tooltip = nil, owner = nil, side = nil, space = 0, face = nil, y = 0, gap = 0, watching = false, placing = false }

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

local function newName(face)
    local N = cursor.NAME
    local name = { frame = W.child("Frame", face) }
    name.frame:SetFrameLevel(face:GetFrameLevel() + N.level)
    name.frame:SetClampedToScreen(true)
    name.frame:SetClampRectInsets(-N.over, N.over, 0, 0)
    name.back = W.name(name.frame, "BACKGROUND")
    name.label = W.label(name.frame, "CENTER")
    name.label:SetPoint("CENTER")
    W.font(name.label, N.size)
    name.label:SetTextColor(N.color[1], N.color[2], N.color[3])
    return name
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
        name = newName(skin.face)
        names[skin.face] = name
    end
    name.label:SetText(item.itemName)
    local width = name.label:GetStringWidth() + 2 * N.pad
    name.frame:SetSize(width, N.height)
    name.frame:ClearAllPoints()
    name.frame:SetPoint("BOTTOM", button, "TOP", 0, N.gap)
    W.layoutInset(name.back, name.frame, -N.over, 0, width + 2 * N.over, N.height, 1)
    name.frame:Show()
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
    return before, after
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

local function dockComparisons()
    local tooltip = docked.tooltip
    if not tooltip or docked.placing or TooltipComparisonManager.tooltip ~= tooltip or tooltip:GetOwner() ~= docked.owner then
        return
    end
    docked.placing = true
    local k = tooltip:GetEffectiveScale() / UIParent:GetEffectiveScale()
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

local function dock(tooltip, button, face, side, space)
    local top = button:GetTop() * button:GetEffectiveScale() - face:GetTop() * face:GetEffectiveScale()
    local y, gap = top / tooltip:GetEffectiveScale(), gapFor(button, face, side)
    tooltip:SetAnchorType("ANCHOR_NONE", 0, 0)
    tooltip:ClearAllPoints()
    if side == "LEFT" then
        tooltip:SetPoint("TOPRIGHT", face, "TOPLEFT", -gap, y)
    else
        tooltip:SetPoint("TOPLEFT", face, "TOPRIGHT", gap, y)
    end
    docked.tooltip, docked.owner, docked.side, docked.space, docked.face, docked.y, docked.gap = tooltip, tooltip:GetOwner(), side, space, face, y, gap
    dockComparisons()
end

function cursor.dockBeside(face, button, tooltip)
    watchComparisons(tooltip)
    local need, before, after = cursor.TIP.room, room(face)
    if before >= need then
        dock(tooltip, button, face, "LEFT", before)
    elseif after >= need then
        dock(tooltip, button, face, "RIGHT", after)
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
