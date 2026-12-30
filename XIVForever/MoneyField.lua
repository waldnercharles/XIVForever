local _, xiv = ...

local moneyField = {}
xiv.MoneyField = moneyField

moneyField.HEIGHT = 20
moneyField.COIN = { pad = 6, room = 18 }
moneyField.GIL = { width = 156, pad = 8, room = 20, letters = 14, sign = { w = 8.6, h = 18.7, right = 7 }, beside = { w = 11, h = 24, x = 3, room = 3 }, level = 5 }

local W, F = xiv.Window, xiv.Field

local function digits(text)
    return (string.gsub(text, "%D", ""))
end

local function grouped(text)
    local amount = digits(text)
    return amount == "" and "" or BreakUpLargeNumbers(tonumber(amount))
end

local function amount(money)
    return tonumber(digits(money.box:GetText())) or 0
end

local function inGil()
    return xiv.setting("money") == "gil"
end

local function boxes(money)
    return { money.coins.gold, money.coins.silver, money.coins.copper }
end

local function push(money)
    local copper = amount(money)
    local parts = { math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100 }
    money.pushing = true
    for index, box in ipairs(boxes(money)) do
        box:SetText(copper > 0 and parts[index] or "")
    end
    money.pushing = false
end

local function pull(money)
    local copper = MoneyInputFrame_GetCopper(money.coins)
    if not money.pushing and not money.box:HasFocus() and copper ~= amount(money) then
        money.box:SetText(copper > 0 and BreakUpLargeNumbers(copper) or "")
    end
end

local function spotBefore(text, after)
    local spot = #text
    while spot > 0 and after > 0 do
        if string.find(string.sub(text, spot, spot), "%d") then
            after = after - 1
        end
        spot = spot - 1
    end
    return spot
end

local function group(box)
    local text = box:GetText()
    local after = #digits(string.sub(text, box:GetCursorPosition() + 1))
    local clean = grouped(text)
    if clean ~= text then
        box:SetText(clean)
        box:SetCursorPosition(spotBefore(clean, after))
    end
end

local function relayKey(money, script)
    local coins = money.coins
    local from = IsShiftKeyDown() and coins.gold or coins.copper
    local handler = from:GetScript(script)
    money.box:ClearFocus()
    if handler then
        handler(from)
    end
end

local function newGil(money)
    local L, coins = moneyField.GIL, money.coins
    local box = CreateFrame("EditBox", nil, coins:GetParent())
    money.box = box
    box:SetAutoFocus(false)
    box:SetFrameLevel(coins:GetFrameLevel() + L.level)
    box:SetMaxLetters(L.letters)
    box:SetJustifyH("RIGHT")
    money.field = F.new(box, L.pad, L.room)

    local sign = W.item(box, "ARTWORK", "gil")
    sign:SetVertexColor(unpack(F.TEXT.color))
    money.sign = F.mark(money.field, sign, L.sign)

    box:SetScript("OnTextChanged", function(_, typed)
        if typed then
            group(box)
            push(money)
        end
    end)
    box:HookScript("OnEditFocusLost", function()
        pull(money)
    end)
    box:SetScript("OnEscapePressed", box.ClearFocus)
    for _, script in ipairs({ "OnEnterPressed", "OnTabPressed" }) do
        box:SetScript(script, function()
            relayKey(money, script)
        end)
    end
end

local function placeSign(money, beside, width)
    local L, sign = moneyField.GIL, money.sign
    local size = beside and L.beside or L.sign
    sign.w, sign.h = size.w, size.h
    sign.left, sign.right = beside and width + size.x or nil, size.right
    F.pads(money.field, L.pad, beside and size.room or L.room)
end

local function dressCoin(money, box)
    for _, region in ipairs({ box:GetRegions() }) do
        if region:GetObjectType() == "Texture" and region ~= box.texture then
            region:SetAlpha(0)
        end
    end
    money.fields[box] = F.new(box, moneyField.COIN.pad, moneyField.COIN.room)
    box:HookScript("OnTextChanged", function()
        pull(money)
    end)
    box:HookScript("OnEditFocusGained", function()
        if inGil() then
            money.box:SetFocus()
        end
    end)
end

local function reach(box, on)
    box:EnableMouse(on)
    if InCombatLockdown() then
        return
    end
    if on then
        SmartNavigation_ClearIgnoreStatus(box)
    else
        SmartNavigation_MarkFrameIgnored(box)
    end
end

local function show(money)
    local gil = inGil()
    money.coins:SetAlpha(gil and 0 or 1)
    money.box:SetShown(gil and money.coins:IsShown())
end

function moneyField.dress(coins)
    local money = { coins = coins, fields = {}, box = nil, field = nil, sign = nil, gil = nil, pushing = false }
    newGil(money)
    for _, box in ipairs(boxes(money)) do
        dressCoin(money, box)
    end
    for _, script in ipairs({ "OnShow", "OnHide" }) do
        coins:HookScript(script, function()
            show(money)
        end)
    end
    return money
end

function moneyField.layout(money, point, height, width, beside)
    local gil = inGil()
    width = width or moneyField.GIL.width
    placeSign(money, beside, width)
    money.box:ClearAllPoints()
    money.box:SetPoint(point, money.coins, point, 0, 0)
    F.layout(money.field, width, height)
    for box, field in pairs(money.fields) do
        F.layout(field, box:GetWidth(), height)
    end
    if money.gil ~= gil then
        money.gil = gil
        for _, box in ipairs(boxes(money)) do
            reach(box, not gil)
        end
    end
    pull(money)
    show(money)
end

function moneyField.first(money)
    return money.gil and money.box or money.coins.gold
end

function moneyField.boxes(money)
    return money.gil and { money.box } or boxes(money)
end
