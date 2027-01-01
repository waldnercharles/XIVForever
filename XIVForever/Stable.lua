local _, xiv = ...

local tr = xiv.text

local stable = {}
xiv.Stable = stable

stable.PREFIX = "stable"
stable.CLAIM = "stable"
stable.EVENTS = { "PET_STABLE_UPDATE", "SPELLS_CHANGED", "UNIT_PET", "UNIT_NAME_UPDATE", "PLAYER_MONEY" }
stable.PARKED = { "diet", "expBar", "purchaseButton", "BottomDividerFrame", "TopDividerFrame" }
stable.BOX = { width = 432, height = 516 }
stable.CURRENT = 1
stable.HEADS = { x = 24, width = 222, current = 140, stabled = 222 }
stable.ROWS = { 170, 252, 298 }
stable.ROW = { x = 40, width = 206, height = 44, icon = 40, text = { x = 52, width = 152 }, name = { y = 14, middle = 21, size = 14 }, note = { y = 31, size = 12 },
    band = { x = 46, y = 2, width = 160, height = 40 } }
stable.FOOT = { x = 10, y = 450 }
stable.PURSE = { size = 14, y = 476, gil = 150, coins = 190, x = 152, top = 460, pile = 32 }
stable.BUTTON = { x = 272, y = 458, width = 142 }
stable.DEEDS = { take = tr("Take Out"), stable = tr("Stable"), buy = tr("Buy") }
stable.SHORT = { 1, 0.35, 0.3 }

stable.rows = {}

local W, G, S, P = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.StablePage
local frame = nil
local skin = nil
local reprompt = nil
local rows = stable.rows
local pets = {}
local owned = 0
local chosen = stable.CURRENT
local queued = false

local function gather()
    owned = C_StableInfo.GetNumStableSlots()
    for slot = 1, #stable.ROWS do
        pets[slot] = C_StableInfo.GetStablePetInfo(slot) or false
    end
end

local function freeStall()
    for slot = stable.CURRENT + 1, stable.CURRENT + owned do
        if not pets[slot] then
            return slot
        end
    end
    return nil
end

local function deed(slot)
    local current = pets[stable.CURRENT] ~= false
    if slot > stable.CURRENT + owned then
        return "buy", slot == stable.CURRENT + owned + 1 and C_StableInfo.GetNextStableSlotCost() <= GetMoney()
    elseif slot == stable.CURRENT then
        return "stable", current and freeStall() ~= nil
    elseif pets[slot] then
        return "take", true
    end
    return "stable", current
end

local function subject()
    if pets[chosen] then
        return chosen
    end
    for slot = 1, #pets do
        if pets[slot] then
            return slot
        end
    end
    return nil
end

local function signal()
    if reprompt then
        reprompt()
    end
end

local function choose(slot)
    chosen = slot
    for index, row in ipairs(rows) do
        W.showBand(row.band, row.lit or index == chosen)
    end

    local about = subject()
    P.paint(about and pets[about], about)
    local kind, ready = deed(chosen)
    skin.act.button:SetText(stable.DEEDS[kind])
    skin.act.button:SetEnabled(ready)
    local skills = P.skillButtons()
    G.steerCursor(rows[#rows].button, SMART_NAV_INPUT_DIRECTION.DOWN, skills[1] or true)
    G.linkRow(skills, { rows[#rows].button }, {})
    signal()
end

local function aim()
    if frame:IsShown() and not xiv.Ask.shown() and InputUtil.IsGamepadUIEnabled() and not InCombatLockdown() then
        SmartNavigation:SetTargetButtonForFrame(frame, rows[chosen].button)
    end
end

local function write(row, name, color, note, ink)
    local L = stable.ROW
    row.name:SetText(name)
    P.squeeze(row.name, L.text.width)
    W.ink(row.name, color)
    row.name:SetPoint("LEFT", row.button, "TOPLEFT", L.text.x, -(note and L.name.y or L.name.middle))
    row.note:SetText(note or "")
    P.squeeze(row.note, L.text.width)
    W.ink(row.note, ink or P.FAINT)
end

local function paintRow(row, slot)
    local info = pets[slot]
    S.showRowIcon(row.icon, info ~= false)
    row.empty:SetShown(not info)
    if info then
        S.paintRowIcon(row.icon, info.icon)
        write(row, info.name, P.CREAM, string.format(UNIT_LEVEL_TEMPLATE, info.level) .. " " .. info.familyName)
    elseif slot == stable.CURRENT then
        write(row, tr("No pet with you"), P.FAINT)
    elseif slot <= stable.CURRENT + owned then
        write(row, tr("Empty stall"), P.FAINT)
    elseif slot == stable.CURRENT + owned + 1 then
        local cost = C_StableInfo.GetNextStableSlotCost()
        local color = cost > GetMoney() and stable.SHORT or P.CREAM
        write(row, tr("Buy this stall"), P.CREAM, xiv.Money.signed(cost, stable.ROW.note.size, color), color)
    else
        write(row, tr("Locked stall"), P.FAINT, tr("Buy the stall above first."))
    end
end

local function refresh()
    queued = false
    if not frame:IsShown() then
        return
    end

    gather()
    for slot, row in ipairs(rows) do
        paintRow(row, slot)
    end
    G.paintPurse(skin, stable.PURSE)
    choose(chosen)
end

local function queue()
    if not queued and frame:IsShown() then
        queued = true
        C_Timer.After(0, refresh)
    end
end

local function buy(slot)
    local cost = xiv.Money.text(C_StableInfo.GetNextStableSlotCost())
    xiv.Ask.open({ owner = frame, face = skin.face, back = rows[slot].button, text = tr("Buy this stall for %1?", cost), yes = C_StableInfo.BuyStableSlot,
        watch = signal })
end

local function move(from, to)
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    C_StableInfo.SetPetSlot(from, to)
end

function stable.act(slot)
    local kind, ready = deed(slot)
    if xiv.Ask.shown() or not ready then
        return
    elseif kind == "buy" then
        buy(slot)
    elseif kind == "take" then
        move(slot, stable.CURRENT)
    else
        local stall = slot == stable.CURRENT and freeStall() or slot
        move(stable.CURRENT, stall)
        chosen = stall
        aim()
    end
end

local function drop(slot)
    local kind, from = GetCursorInfo()
    if kind ~= "pet" then
        return false
    end
    ClearCursor()
    if from ~= slot and slot <= stable.CURRENT + owned then
        move(from, slot)
    end
    return true
end

local function clickRow(slot)
    if drop(slot) then
        return
    elseif InputUtil.IsGamepadUIEnabled() then
        stable.act(slot)
    else
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        choose(slot)
    end
end

local function newRow(slot)
    local L, button = stable.ROW, CreateFrame("Button", nil, skin.face)
    W.put(button, skin.face, L.x, stable.ROWS[slot], L.width, L.height)
    button:SetFrameLevel(frame.modelScene:GetFrameLevel() + 1)
    local row = { button = button, band = W.band(button, xiv.RowList.BAND, W.GOLD_BAND), lit = false, empty = W.item(button, "BORDER", "empty"),
        icon = S.newRowIcon(button, button:CreateTexture(nil, "BORDER")), name = W.text(button, "LEFT", L.name.size, P.CREAM),
        note = W.text(button, "LEFT", L.note.size, P.FAINT) }
    W.layoutBand(row.band, button, L.band.x, L.band.y, L.band.width, L.band.height)
    W.put(row.empty, button, -2, -1, L.height, L.height)
    S.placeRowIcon(row.icon, button, 0, L.icon, 0)
    row.note:SetPoint("LEFT", button, "TOPLEFT", L.text.x, -L.note.y)

    button:RegisterForDrag("LeftButton")
    button:SetScript("OnEnter", function()
        row.lit = true
        if InputUtil.IsGamepadUIEnabled() and slot ~= chosen then
            choose(slot)
        else
            W.showBand(row.band, true)
        end
    end)
    button:SetScript("OnLeave", function()
        row.lit = false
        W.showBand(row.band, slot == chosen)
    end)
    button:SetScript("OnClick", function()
        clickRow(slot)
    end)
    button:SetScript("OnDoubleClick", function()
        stable.act(slot)
    end)
    button:SetScript("OnDragStart", function()
        if pets[slot] then
            C_StableInfo.PickupStablePet(slot)
        end
    end)
    button:SetScript("OnReceiveDrag", function()
        drop(slot)
    end)
    return row
end

local function linkRows()
    local D = SMART_NAV_INPUT_DIRECTION
    for slot, row in ipairs(rows) do
        G.steerCursor(row.button, D.UP, rows[slot - 1] and rows[slot - 1].button or true)
        G.steerCursor(row.button, D.DOWN, rows[slot + 1] and rows[slot + 1].button or true)
        G.steerCursor(row.button, D.LEFT, true)
        G.steerCursor(row.button, D.RIGHT, true)
    end
end

local function revise(entries)
    if xiv.Ask.shown() then
        return xiv.Ask.prompts()
    end
    local kind, ready = deed(chosen)
    local shown = { { keys = { "PAD1" }, text = stable.DEEDS[kind], dim = not ready } }
    for _, entry in ipairs(entries) do
        if entry.keys[1] ~= "PAD1" then
            shown[#shown + 1] = entry
        end
    end
    return shown
end

local function dress()
    local H, F = stable.HEADS, stable.FOOT
    skin = G.dress(frame, G.frameArt(frame))
    for _, key in ipairs(stable.PARKED) do
        xiv.park(frame[key], xiv.hiddenParent)
    end
    for _, part in ipairs({ PetStableCurrentPet, PetStableStabledPet1, PetStableStabledPet2, PetStableMoneyFrame, PetStableCostMoneyFrame }) do
        xiv.park(part, xiv.hiddenParent)
    end
    frame:SetHitRectInsets(0, 0, 0, 0)
    SetUIPanelAttribute(frame, "width", stable.BOX.width)

    P.newHead(skin.face, tr("Current Pet"), H.x, H.current, H.width)
    P.newHead(skin.face, tr("Stabled Pets"), H.x, H.stabled, H.width)
    for slot = 1, #stable.ROWS do
        rows[slot] = newRow(slot)
    end
    linkRows()
    P.dress(skin.face, frame.modelScene)
    W.layoutLine(W.line(skin.face, "ARTWORK"), skin.face, F.x, F.y, stable.BOX.width - 2 * F.x, 1)
    G.newPurse(skin, stable.PURSE)
    skin.act = G.newButton(skin.face, stable.DEEDS.take, stable.BUTTON, true, function()
        stable.act(chosen)
    end)
end

local function open()
    G.layout(skin, stable.BOX.width, stable.BOX.height, STABLES)
    G.rescale(frame, stable.PREFIX)
    P.forget()
    gather()
    chosen = stable.CURRENT
    chosen = subject() or stable.CURRENT
    if InputUtil.IsGamepadUIEnabled() then
        if not reprompt then
            reprompt = G.dressPrompts(skin, frame.footer.inputLegend, revise)
        end
        xiv.Binds.claim(stable.CLAIM, { PAD1 = G.PRESS }, false, true, false, true)
    end
    refresh()
    C_Timer.After(0, aim)
end

local function close()
    xiv.Binds.release(stable.CLAIM)
end

function stable.apply()
    if skin and frame:IsShown() then
        G.rescale(frame, stable.PREFIX)
        refresh()
    end
end

function stable.needs()
    if xiv.setting("stable") ~= "ffxiv" then
        return tr("Change %1 from Default to use this setting.", tr("Pet stable"))
    end
    return nil
end

local function setup()
    if stable.needs() then
        return
    end

    frame = PetStableFrame
    for _, event in ipairs(stable.EVENTS) do
        frame:UnregisterEvent(event)
        xiv.on(event, queue)
    end
    dress()
    frame:HookScript("OnShow", open)
    frame:HookScript("OnHide", close)
end

xiv.on("PLAYER_LOGIN", setup)
