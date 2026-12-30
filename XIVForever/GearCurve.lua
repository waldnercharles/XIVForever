local _, xiv = ...

local curve = {}
xiv.GearCurve = curve

curve.LEVELS = { first = 5, step = 5, count = 19 }
curve.REACH = 5
curve.FAR = 15
curve.SUITED = 0.9
curve.STIFFNESS = 8
curve.LEAST = 0.04
curve.RUN = 200
curve.NOTHING = 0.01
curve.ARMOR = { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2 }
curve.HANDS = { main = 1, one = 2, off = 3, two = 4 }

local nearness = {}
for away = 0, curve.FAR do
    nearness[away] = math.exp(-(away / curve.REACH) ^ 2 / 2)
end

local function worth(text, prices)
    local total = 0
    for letter, amount in string.gmatch(text, "(%a)(%-?[%d.]+)") do
        local price = prices[letter]
        if price then
            total = total + price * amount
        end
    end
    return total
end

local function pricesOf(weights, hand)
    local prices = {}
    for letter, name in pairs(xiv.GEAR_STATS) do
        prices[letter] = weights[name]
    end
    prices[xiv.GEAR_SPEED] = hand and weights[hand]
    return prices
end

local PLAIN = { { worth = 0, share = 1 } }

local function endingsOf(prices)
    return setmetatable({}, { __index = function(known, index)
        local count, shares, list = 0, {}, {}
        for text in string.gmatch(xiv.GEAR_SUFFIXES[index], "%S+") do
            local value = worth(text, prices)
            count = count + 1
            shares[value] = (shares[value] or 0) + 1
        end
        for value, times in pairs(shares) do
            list[#list + 1] = { worth = value, share = times / count }
        end
        known[index] = list
        return list
    end })
end

local function byValue(a, b)
    return a.value < b.value
end

local function merge(left, right)
    local both, i, j = {}, 1, 1
    for index = 1, #left + #right do
        if index % curve.RUN == 0 then
            xiv.Background.breathe()
        end
        if not right[j] or left[i] and not byValue(right[j], left[i]) then
            both[index] = left[i]
            i = i + 1
        else
            both[index] = right[j]
            j = j + 1
        end
    end
    return both
end

local function sorted(items)
    local runs = {}
    for first = 1, #items, curve.RUN do
        local run = { unpack(items, first, math.min(#items, first + curve.RUN - 1)) }
        table.sort(run, byValue)
        runs[#runs + 1] = run
        xiv.Background.breathe()
    end
    local at = 1
    while at < #runs do
        runs[#runs + 1] = merge(runs[at], runs[at + 1])
        at = at + 2
    end
    return runs[#runs] or items
end

local function read(groups, class, weights, hand)
    local prices, items = pricesOf(weights, hand), {}
    local endings, breathe = endingsOf(prices), xiv.Background.breathe
    for _, group in ipairs(groups) do
        for level, set, points, mask, body in string.gmatch(xiv.GEAR_ITEMS[group] or "", "(%d+)%*?(%d*)x?(%d*)!?(%x*):(%S*)") do
            breathe()
            if mask == "" or bit.band(tonumber(mask, 16), bit.lshift(1, class.id)) > 0 then
                local base, size = worth(body, prices), tonumber(points) or 0
                for _, ending in ipairs(set == "" and PLAIN or endings[tonumber(set)]) do
                    items[#items + 1] = { level = tonumber(level), value = base + size * ending.worth, share = ending.share }
                end
            end
        end
    end
    return sorted(items)
end

local function nearOf(item, level)
    return item.share * (nearness[math.abs(item.level - level)] or 0)
end

local function suited(items, level)
    xiv.Background.breathe()
    local total, run = 0, 0
    for _, item in ipairs(items) do
        total = total + nearOf(item, level)
    end
    for _, item in ipairs(items) do
        run = run + nearOf(item, level)
        if run > 0 and run >= curve.SUITED * total then
            return math.max(0, item.value)
        end
    end
    return 0
end

local function armorGroups(kind, most)
    local groups = {}
    for armor = 0, most do
        groups[#groups + 1] = kind .. "." .. armor
    end
    return groups
end

local function handGroups(hands, kinds)
    local groups = {}
    for _, hand in ipairs(hands) do
        for kind in pairs(kinds) do
            groups[#groups + 1] = "h" .. hand .. "." .. kind
        end
    end
    return groups
end

local function rangedGroups(kinds)
    local groups = {}
    for kind in pairs(kinds) do
        groups[#groups + 1] = "r" .. kind
    end
    return groups
end

local function solve(rows, size)
    for i = 1, size do
        for j = i + 1, size do
            local factor = rows[j][i] / rows[i][i]
            for k = i, size + 1 do
                rows[j][k] = rows[j][k] - factor * rows[i][k]
            end
        end
    end
    local found = {}
    for i = size, 1, -1 do
        local rest = rows[i][size + 1]
        for j = i + 1, size do
            rest = rest - rows[i][j] * found[j]
        end
        found[i] = rest / rows[i][i]
    end
    return found
end

local function smooth(values)
    local size, rows = #values, {}
    for i = 1, size do
        rows[i] = {}
        for j = 1, size do
            rows[i][j] = i == j and 1 or 0
        end
        rows[i][size + 1] = values[i]
    end
    local bend = { 1, -2, 1 }
    for i = 0, size - 3 do
        for j = 1, 3 do
            for k = 1, 3 do
                rows[i + j][i + k] = rows[i + j][i + k] + curve.STIFFNESS * bend[j] * bend[k]
            end
        end
    end
    return solve(rows, size)
end

local function wardrobe(class, weights)
    local H, armor = curve.HANDS, {}
    for kind, count in ipairs(curve.ARMOR) do
        armor[kind] = { items = read(armorGroups(kind, class.armor), class, weights), count = count }
    end
    return {
        armor = armor,
        main = read(handGroups({ H.main, H.one }, class.held), class, weights, "MainHandDps"),
        off = read(handGroups(class.both and { H.off, H.one } or { H.off }, class.held), class, weights, "OffHandDps"),
        two = read(handGroups({ H.two }, class.long), class, weights, "MainHandDps"),
        ranged = read(rangedGroups(class.ranged), class, weights, "RangedDps"),
    }
end

local function outfit(clothes, level)
    local total = suited(clothes.ranged, level)
    for _, part in ipairs(clothes.armor) do
        total = total + part.count * suited(part.items, level)
    end
    return total + math.max(suited(clothes.main, level) + suited(clothes.off, level), suited(clothes.two, level))
end

function curve.of(className, weights)
    local L, marks = curve.LEVELS, {}
    local clothes = wardrobe(xiv.GEAR_CLASSES[className], weights)
    for index = 1, L.count do
        marks[index] = math.log(math.max(curve.NOTHING, outfit(clothes, L.first + (index - 1) * L.step)))
    end
    marks = smooth(marks)
    for index = 2, #marks do
        marks[index] = math.max(marks[index], marks[index - 1] + curve.LEAST)
    end
    for index, mark in ipairs(marks) do
        marks[index] = math.exp(mark)
    end
    return marks
end

function curve.levelOf(value, marks)
    local L = curve.LEVELS
    if value <= marks[1] then
        return L.first * math.max(0, value) / marks[1]
    end
    local index = 1
    while index < #marks - 1 and value > marks[index + 1] do
        index = index + 1
    end
    return L.first + (index - 1 + (value - marks[index]) / (marks[index + 1] - marks[index])) * L.step
end
