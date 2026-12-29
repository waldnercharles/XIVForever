local _, xiv = ...

local tr = xiv.text

local money = {}
xiv.Money = money

money.GIL = tr("%s gil")
money.SIGN = { w = 22 / 36, h = 48 / 36, y = 0 }

function money.coins(copper)
    local gold = math.floor(copper / 10000)
    local silver = math.floor(copper / 100) % 100
    local rest = copper % 100
    local text = ""
    if gold > 0 then
        text = gold .. GOLD_AMOUNT_SYMBOL
    end
    if silver > 0 then
        text = text .. (text ~= "" and " " or "") .. silver .. SILVER_AMOUNT_SYMBOL
    end
    if rest > 0 then
        text = text .. (text ~= "" and " " or "") .. rest .. COPPER_AMOUNT_SYMBOL
    end
    return text
end

function money.count(copper)
    if xiv.setting("money") == "gil" then
        return BreakUpLargeNumbers(copper)
    end
    return money.coins(copper)
end

function money.price(copper)
    if copper >= 10000 and xiv.setting("money") == "coins" then
        return money.coins(copper - copper % 100)
    end
    return money.count(copper)
end

function money.text(copper)
    if xiv.setting("money") == "gil" then
        return string.format(money.GIL, BreakUpLargeNumbers(copper))
    end
    return GetMoneyString(copper, true)
end

function money.signed(copper, size, color)
    if xiv.setting("money") ~= "gil" then
        return money.text(copper)
    end
    local rect, whole, S = xiv.Window.ITEMS.gil, xiv.Window.ITEMS_SIZE, money.SIGN
    local sign = string.format("|T%sItems:%.2f:%.2f:0:%.2f:%d:%d:%d:%d:%d:%d:%d:%d:%d|t", xiv.Window.TEXTURES, size * S.h, size * S.w,
        size * S.y, whole, whole, rect[1], rect[2], rect[3], rect[4], color[1] * 255, color[2] * 255, color[3] * 255)
    return BreakUpLargeNumbers(copper) .. sign
end

local function sellPrice(tooltip, line)
    local price = line.price
    if xiv.setting("money") ~= "gil" or tooltip.isShopping or issecretvalue(price) or not price then
        return false
    end
    local color = HIGHLIGHT_FONT_COLOR
    tooltip:AddLine(SELL_PRICE .. ": " .. money.text(price), color.r, color.g, color.b)
    return true
end

xiv.on("PLAYER_LOGIN", function()
    TooltipDataProcessor.AddLinePreCall(Enum.TooltipDataLineType.SellPrice, sellPrice)
end)
