local _, xiv = ...

local money = {}
xiv.Money = money

money.GIL = "%s gil"

function money.coins(copper)
    local gold = math.floor(copper / 10000)
    local silver = math.floor(copper / 100) % 100
    local rest = copper % 100
    local text = ""
    if gold > 0 then
        text = gold .. "g"
    end
    if silver > 0 then
        text = text .. (text ~= "" and " " or "") .. silver .. "s"
    end
    if rest > 0 then
        text = text .. (text ~= "" and " " or "") .. rest .. "c"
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
