local _, xiv = ...

local steer = {}
xiv.CharacterCursor = steer

steer.LEFT = { "Head", "Neck", "Shoulder", "Back", "Chest", "Shirt", "Tabard", "Wrist" }
steer.RIGHT = { "Hands", "Waist", "Legs", "Feet", "Finger0", "Finger1", "Trinket0", "Trinket1" }
steer.TOP = 130
steer.PITCH = 47
steer.HALF = 185
steer.PET = 4

local G = xiv.GameWindow
local D = SMART_NAV_INPUT_DIRECTION
local rows = {}
local below = {}
local twins = {}

local function slot(name)
    return _G["Character" .. name .. "Slot"]
end

local function usable()
    return InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
end

local function welcome(frame)
    if frame.smartNavigationIgnored then
        SmartNavigation_ClearIgnoreStatus(frame)
    end
end

local function steerTabs()
    local sides, shown = xiv.CharacterSides, {}
    for index = 1, #sides.ART do
        if sides.tab(index):IsShown() then
            shown[#shown + 1] = sides.tab(index)
        end
    end

    local best, update = sides.best(), sides.update()
    local saved = update:IsShown() and update
    for index, tab in ipairs(shown) do
        G.steerCursor(tab, D.UP, true)
        G.steerCursor(tab, D.DOWN, slot("MainHand"))
        G.steerCursor(tab, D.RIGHT, shown[index + 1] or best)
        if index > 1 then
            G.steerCursor(tab, D.LEFT, shown[index - 1])
        end
    end
    G.steerCursor(update, D.UP, true)
    G.steerCursor(update, D.RIGHT, true)
    G.steerCursor(update, D.DOWN, slot("SecondaryHand"))
    G.steerCursor(update, D.LEFT, best)
    G.steerCursor(best, D.UP, true)
    G.steerCursor(best, D.RIGHT, saved or true)
    G.steerCursor(best, D.DOWN, slot("SecondaryHand"))
    G.steerCursor(best, D.LEFT, shown[#shown] or true)
    G.steerCursor(slot("MainHand"), D.UP, shown[1] or true)
    G.steerCursor(slot("SecondaryHand"), D.UP, saved or best)
end

local function steerPet()
    local mood = PetPaperDollPetHappinessInfo
    for index = 1, #xiv.CharacterSides.ART do
        G.steerCursor(xiv.CharacterSides.tab(index), D.DOWN, mood:IsShown() and mood or true)
    end
    G.steerCursor(mood, D.UP, xiv.CharacterSides.tab(steer.PET))
    G.steerCursor(mood, D.RIGHT, true)
    G.steerCursor(mood, D.DOWN, true)
end

local function steerHands()
    local main, off, ranged, ammo = slot("MainHand"), slot("SecondaryHand"), slot("Ranged"), slot("Ammo")
    local left, right = ranged:IsShown() and ranged or main, ammo:IsShown() and ammo or ranged:IsShown() and ranged or off
    G.steerCursor(main, D.DOWN, slot(steer.LEFT[1]))
    G.steerCursor(main, D.RIGHT, off)
    G.steerCursor(off, D.DOWN, slot(steer.RIGHT[1]))
    G.steerCursor(off, D.LEFT, main)
    G.steerCursor(off, D.RIGHT, true)
    G.steerCursor(slot(steer.LEFT[1]), D.UP, main)
    G.steerCursor(slot(steer.RIGHT[1]), D.UP, off)
    G.steerCursor(slot(steer.LEFT[8]), D.DOWN, left)
    G.steerCursor(slot(steer.LEFT[8]), D.RIGHT, left)
    G.steerCursor(slot(steer.RIGHT[8]), D.DOWN, right)
    G.steerCursor(slot(steer.RIGHT[8]), D.LEFT, right)

    G.steerCursor(ranged, D.UP, slot(steer.LEFT[8]))
    G.steerCursor(ranged, D.LEFT, slot(steer.LEFT[8]))
    G.steerCursor(ranged, D.DOWN, main)
    G.steerCursor(ranged, D.RIGHT, ammo:IsShown() and ammo or slot(steer.RIGHT[8]))
    G.steerCursor(ammo, D.UP, slot(steer.RIGHT[8]))
    G.steerCursor(ammo, D.LEFT, ranged)
    G.steerCursor(ammo, D.DOWN, off)
    G.steerCursor(ammo, D.RIGHT, slot(steer.RIGHT[8]))
end

local function middle(frame)
    local host = CharacterFrame.LeftPaneHost
    local x, y = frame:GetCenter()
    if not x or not host:GetLeft() then
        return nil
    end
    return x - host:GetLeft(), host:GetTop() - y
end

local function besidePet()
    return PetPaperDollPetHappinessInfo:IsShown() and PetPaperDollPetHappinessInfo or xiv.CharacterSides.tab(steer.PET)
end

local function beside(column, y)
    if xiv.CharacterPet.shown() then
        return besidePet()
    end
    local index = math.floor((y - steer.TOP) / steer.PITCH + 0.5) + 1
    return slot(column[math.max(1, math.min(#column, index))])
end

local function nearestRow(y)
    local best, far = below[1] or true, math.huge
    for _, row in ipairs(rows) do
        local x, at = middle(row)
        local edge = x and x + row:GetWidth() / 2 > steer.HALF
        if edge and math.abs(at - y) < far then
            best, far = row, math.abs(at - y)
        end
    end
    return best
end

function steer.away()
    return PaperDollFrame.TabIndicators:IsShown()
end

local function steerColumn()
    if xiv.CharacterPet.shown() then
        G.steerCursor(PetPaperDollPetHappinessInfo, D.LEFT, nearestRow(steer.TOP))
        G.steerCursor(xiv.CharacterSides.tab(1), D.LEFT, nearestRow(0))
        return
    end
    G.steerCursor(xiv.CharacterSides.tab(1), D.LEFT, nearestRow(0))
    for index, name in ipairs(steer.LEFT) do
        G.steerCursor(slot(name), D.LEFT, nearestRow(steer.TOP + (index - 1) * steer.PITCH))
    end
    G.steerCursor(slot("MainHand"), D.LEFT, nearestRow(0))
end

local function steerRows()
    local away = steer.away()
    for _, row in ipairs(rows) do
        local x, y = middle(row)
        if x then
            local wide = row:GetWidth() > steer.HALF
            if x < steer.HALF or wide then
                G.steerCursor(row, D.LEFT, beside(steer.RIGHT, y))
            end
            if x > steer.HALF or wide then
                G.steerCursor(row, D.RIGHT, away or beside(steer.LEFT, y))
            end
        end
    end
end

local function steerBelow()
    for index, button in ipairs(below) do
        G.steerCursor(button, D.LEFT, below[index - 1] or slot(steer.RIGHT[#steer.RIGHT]))
        G.steerCursor(button, D.RIGHT, below[index + 1] or slot(steer.LEFT[#steer.LEFT]))
        G.steerCursor(button, D.UP, rows[#rows] or true)
        G.steerCursor(button, D.DOWN, true)
    end
    if below[1] then
        for index, row in ipairs(rows) do
            G.steerCursor(row, D.UP, rows[index - 1] or true)
            G.steerCursor(row, D.DOWN, rows[index + 1] or below[1])
        end
    end
end

local function steerTwins()
    for index, row in ipairs(twins) do
        local _, y = middle(row)
        if y then
            G.steerCursor(row, D.LEFT, beside(steer.RIGHT, y))
            G.steerCursor(row, D.RIGHT, true)
            G.steerCursor(row, D.UP, twins[index - 1] or true)
            G.steerCursor(row, D.DOWN, twins[index + 1] or true)
        end
    end
end

local function steerPage()
    steerRows()
    steerBelow()
    steerTwins()
    steerColumn()
end

function steer.rows(list, buttons, theirs)
    rows, below, twins = list, buttons, theirs
    if usable() then
        steerPage()
    end
end

function steer.arrange()
    if not usable() then
        return
    end
    welcome(PaperDollSidebarTabs)
    for index = 1, #xiv.CharacterSides.ART do
        welcome(xiv.CharacterSides.tab(index))
    end
    steerTabs()
    steerHands()
    if xiv.CharacterPet.shown() then
        steerPet()
    end
    steerPage()
end

function steer.start()
    local enchanting = ItemButtonUtil.GetItemContext() == ItemButtonUtil.ItemContextEnum.Enchanting
    if InputUtil.IsGamepadUIEnabled() and PaperDollItemsFrame:IsVisible() and not enchanting then
        SmartNavigation:SetTargetButtonForFrame(CharacterFrame, slot(steer.LEFT[1]))
    end
end

local function crossOver()
    local held = SmartNavigation:GetCurrentButton()
    for index, row in ipairs(rows) do
        if row == held and twins[index] then
            SmartNavigation:SetTargetButtonForFrame(CharacterFrame, twins[index])
            return
        end
    end
end

function steer.watch()
    PaperDollFrame.TabIndicators:HookScript("OnShow", function()
        crossOver()
        if usable() then
            steerPage()
        end
    end)
    PaperDollFrame.TabIndicators:HookScript("OnHide", function()
        if usable() then
            steerPage()
        end
    end)
    hooksecurefunc(CharacterFrame, "UpdateSmartNavFocus", steer.start)
    hooksecurefunc("PaperDollFrame_UpdateSidebarTabs", steer.arrange)
end
