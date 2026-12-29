local _, xiv = ...

local cursor = {}
xiv.SlotCursor = cursor

cursor.NAME = { size = 14, height = 24, pad = 8, over = 4, gap = 2, level = 40, color = { 1, 1, 1 } }
cursor.TIP = { gap = 4, room = 300 }
cursor.KEY = "PAD3"
cursor.STORE = "XIVForeverStoreButton"
cursor.watchers = {}

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot
local names = {}
local store = nil
local target = nil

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
    local name = { frame = CreateFrame("Frame", nil, face) }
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
            local from, to = frame:GetLeft() * scale, frame:GetRight() * scale
            if to <= left then
                before = math.min(before, left - to)
            elseif from >= right then
                after = math.min(after, from - right)
            end
        end
    end
    return before, after
end

local function dock(tooltip, button, face, side)
    local top = button:GetTop() * button:GetEffectiveScale() - face:GetTop() * face:GetEffectiveScale()
    local y, gap = top / tooltip:GetEffectiveScale(), cursor.TIP.gap
    tooltip:SetAnchorType("ANCHOR_NONE", 0, 0)
    tooltip:ClearAllPoints()
    if side == "LEFT" then
        tooltip:SetPoint("TOPRIGHT", face, "TOPLEFT", -gap, y)
    else
        tooltip:SetPoint("TOPLEFT", face, "TOPRIGHT", gap, y)
    end
end

function cursor.dockBeside(face, button, tooltip)
    local need, before, after = cursor.TIP.room, room(face)
    if before >= need then
        dock(tooltip, button, face, "LEFT")
    elseif after >= need then
        dock(tooltip, button, face, "RIGHT")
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
