local dir = arg[1]
local failed = false

local function check(label, cond)
    print((cond and "ok   " or "FAIL ") .. label)
    if not cond then
        failed = true
    end
end

BACKPACK_CONTAINER = 0
NUM_BAG_SLOTS = 4
Enum = {
    ItemQuality = { Poor = 0, Common = 1 },
    BagSlotFlags = { ExcludeJunkSell = 64 },
}

local bags = {}
local ignored = {}
local backpackIgnored = false
local prices = {}
local used = {}
local repairs = 0
local money = 0
local repairCost = 0
local canRepair = true
local needed = {}

local function item(id, quality, stack, extra)
    local info = { itemID = id, hyperlink = "item:" .. id, quality = quality, stackCount = stack or 1,
        isLocked = false, hasNoValue = false }
    for key, value in pairs(extra or {}) do
        info[key] = value
    end
    return info
end

local function fill(layout)
    bags = {}
    for index = 0, NUM_BAG_SLOTS do
        bags[index] = { size = 0 }
    end
    for index, contents in pairs(layout) do
        bags[index] = contents
    end
end

C_Container = {
    GetBackpackSellJunkDisabled = function() return backpackIgnored end,
    GetBagSlotFlag = function(index, flag)
        assert(flag == Enum.BagSlotFlags.ExcludeJunkSell)
        return ignored[index] == true
    end,
    GetContainerNumSlots = function(index) return bags[index].size end,
    GetContainerItemInfo = function(index, slot) return bags[index][slot] end,
    UseContainerItem = function(index, slot)
        local info = bags[index][slot]
        info.isLocked = true
        used[#used + 1] = index .. ":" .. slot
    end,
}

C_Item = {
    GetItemInfo = function(link)
        local id = tonumber(link:match("item:(%d+)"))
        if prices[id] == nil then
            return nil
        end
        return "name", link, 0, 1, 1, "Junk", "Junk", 20, "", 0, prices[id]
    end,
}

local tickers = {}
C_Timer = {
    NewTicker = function(seconds, fn)
        local t = { seconds = seconds, fn = fn }
        t.Cancel = function() t.cancelled = true end
        tickers[#tickers + 1] = t
        return t
    end,
}

local function live()
    local t = tickers[#tickers]
    if t and not t.cancelled then
        return t
    end
    return nil
end

local function tick()
    live().fn()
end

CanMerchantRepair = function() return canRepair end
GetRepairAllCost = function() return repairCost, repairCost > 0 end
GetMoney = function() return money end
RepairAllItems = function(guild)
    assert(guild == nil)
    repairs = repairs + 1
    money = money - repairCost
    repairCost = 0
end

Polestar = { API = { IsItemNeeded = function(id) return needed[id] == true end } }

local function answer()
    for index = 0, NUM_BAG_SLOTS do
        for slot = 1, bags[index].size do
            local info = bags[index][slot]
            if info and info.isLocked then
                money = money + prices[info.itemID] * info.stackCount
                bags[index][slot] = nil
            end
        end
    end
end

local settings = { sellGreys = false, autoRepair = false }
local said = {}
local handlers = {}
local ns = {}
ns.setting = function(key) return settings[key] end
ns.on = function(event, fn) handlers[event] = fn end
ns.say = function(text) said[#said + 1] = text end
ns.Money = { text = function(copper) return copper .. "c" end }

assert(loadfile(dir .. "/Words.lua"))("XIVForever", ns)
local chunk = assert(loadfile(dir .. "/Merchant.lua"))
chunk("XIVForever", ns)
local merchant = ns.Merchant

local function fire(event)
    handlers[event](event)
end

local function reset()
    used = {}
    said = {}
    tickers = {}
    repairs = 0
end

prices = { [1] = 10, [2] = 25, [3] = 500, [4] = 7, [5] = 40, [6] = 3, [7] = 1, [8] = 2 }

local function junkBags()
    fill({
        [0] = { size = 4, item(1, 0, 3), item(3, 1), item(2, 0), item(5, 0, 1, { hasNoValue = true }) },
        [1] = { size = 6, item(4, 0), nil, item(6, 0, 5), item(7, 0), item(8, 0), item(1, 0) },
        [2] = { size = 3, item(2, 0), item(4, 0), item(9, 0) },
        [3] = { size = 2, item(1, 0), item(2, 0) },
    })
end

junkBags()
money = 0
repairCost = 300
fire("MERCHANT_SHOW")
check("with both settings off a merchant sells and repairs nothing", #used == 0 and repairs == 0 and #said == 0
    and #tickers == 0)

settings.sellGreys = true
ignored[3] = true
reset()
fire("MERCHANT_SHOW")
check("Sell grey items sells the first few greys at once", #used == merchant.PER_STEP
    and used[1] == "0:1" and used[2] == "0:3" and used[3] == "1:1" and used[6] == "1:5")
check("and leaves the rest to a ticker", live() ~= nil and live().seconds == merchant.STEP)

bags[2][1] = item(2, 1)
tick()
check("the next step sells the rest, reading each slot again before selling it", #used == 8
    and used[7] == "1:6" and used[8] == "2:2")
check("a grey with no price yet, a bag set to ignore Sell Junk and non-grey items are left", bags[2][3].isLocked == false
    and bags[3][1].isLocked == false and bags[0][2].isLocked == false and bags[0][4].isLocked == false)
tick()
check("it waits while the sales are still on their way", #said == 0 and live() ~= nil)

answer()
tick()
check("then says how many grey items went and what they brought", said[1] == "sold 14 grey items for 97c."
    and live() == nil)
check("Repair gear off leaves the gear alone", repairs == 0)

ignored[3] = nil
settings.autoRepair = true
junkBags()
money = 0
repairCost = 100
reset()
fire("MERCHANT_SHOW")
tick()
answer()
tick()
check("Repair gear waits for the sale, so its money pays for the repair", repairs == 1 and money == 57
    and said[1] == "sold 17 grey items for 157c." and said[2] == "repaired your gear for 100c.")

junkBags()
needed[6] = true
reset()
fire("MERCHANT_SHOW")
tick()
check("a grey Polestar says a quest still needs stays", bags[1][3].isLocked == false and #used == 10)
needed[6] = nil

fill({ [0] = { size = 2, item(2, 0) } })
reset()
fire("MERCHANT_SHOW")
answer()
tick()
check("one grey item reads in the singular", said[1] == "sold 1 grey item for 25c.")

fill({})
money = 50
repairCost = 80
reset()
fire("MERCHANT_SHOW")
check("with no greys the repair comes at once, and too little money only says so", #tickers == 0 and repairs == 0
    and said[1] == "repairs cost 80c, more than you have.")

settings.sellGreys = false
money = 500
reset()
fire("MERCHANT_SHOW")
check("Repair gear works with Sell grey items off", repairs == 1 and money == 420
    and said[1] == "repaired your gear for 80c.")

repairCost = 60
canRepair = false
reset()
fire("MERCHANT_SHOW")
check("a merchant who doesn't repair leaves the gear alone", repairs == 0 and #said == 0)
canRepair = true

repairCost = 0
reset()
fire("MERCHANT_SHOW")
check("gear that needs no repair costs nothing and says nothing", repairs == 0 and #said == 0)

settings.sellGreys = true
junkBags()
repairCost = 40
reset()
fire("MERCHANT_SHOW")
answer()
fire("MERCHANT_CLOSED")
check("walking away mid-sale stops it and says what went, without repairing", live() == nil and #used == 6
    and said[1] == "sold 12 grey items for 80c." and repairs == 0)
fire("MERCHANT_CLOSED")
check("closing again says nothing more", #said == 1)

junkBags()
reset()
fire("MERCHANT_SHOW")
local first = live()
fire("MERCHANT_SHOW")
check("a merchant opening mid-sale starts over and skips the sales still on their way", first.cancelled
    and live() ~= first and #used == 11)

if failed then
    os.exit(1)
end
print("ALL PASSED")
