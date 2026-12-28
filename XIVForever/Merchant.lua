local _, xiv = ...

local tr = xiv.text

local merchant = {}
xiv.Merchant = merchant

merchant.STEP = 0.2
merchant.PER_STEP = 6

local selling = false
local ticker = nil
local bag = 0
local slot = 0
local size = 0
local sold = {}
local held = 0
local count = 0
local earned = 0

local function skipsBag(index)
    if index == BACKPACK_CONTAINER then
        return C_Container.GetBackpackSellJunkDisabled()
    end
    return C_Container.GetBagSlotFlag(index, Enum.BagSlotFlags.ExcludeJunkSell)
end

local function nextBag()
    bag = bag + 1
    slot = 0
    size = 0
    if bag <= NUM_BAG_SLOTS and not skipsBag(bag) then
        size = C_Container.GetContainerNumSlots(bag)
    end
end

local function greyAt(index, at)
    local info = C_Container.GetContainerItemInfo(index, at)
    if info == nil or info.quality ~= Enum.ItemQuality.Poor or info.hasNoValue or info.isLocked then
        return 0, 0
    end
    if Polestar and Polestar.API.IsItemNeeded(info.itemID) then
        return 0, 0
    end
    local price = select(11, C_Item.GetItemInfo(info.hyperlink)) or 0
    return price * info.stackCount, info.stackCount
end

local function waiting()
    for i = 1, held, 2 do
        local info = C_Container.GetContainerItemInfo(sold[i], sold[i + 1])
        if info ~= nil and info.isLocked then
            return true
        end
    end
    return false
end

local function stop()
    if ticker then
        ticker:Cancel()
        ticker = nil
    end
    selling = false
end

local function report()
    if count == 0 then
        return
    end
    local money = xiv.Money.text(earned)
    xiv.say(count == 1 and tr("sold 1 grey item for %1.", money) or tr("sold %1 grey items for %2.", count, money))
end

local function repair()
    if not xiv.setting("autoRepair") or not CanMerchantRepair() then
        return
    end
    local cost, can = GetRepairAllCost()
    if not can or cost == 0 then
        return
    end
    if GetMoney() < cost then
        xiv.say(tr("repairs cost %1, more than you have.", xiv.Money.text(cost)))
        return
    end
    RepairAllItems()
    xiv.say(tr("repaired your gear for %1.", xiv.Money.text(cost)))
end

local function step()
    local n = 0
    while n < merchant.PER_STEP and bag <= NUM_BAG_SLOTS do
        if slot == size then
            nextBag()
        else
            slot = slot + 1
            local value, stack = greyAt(bag, slot)
            if value > 0 then
                C_Container.UseContainerItem(bag, slot)
                sold[held + 1] = bag
                sold[held + 2] = slot
                held = held + 2
                count = count + stack
                earned = earned + value
                n = n + 1
            end
        end
    end

    if bag <= NUM_BAG_SLOTS or waiting() then
        return
    end
    stop()
    report()
    repair()
end

xiv.on("MERCHANT_SHOW", function()
    stop()
    held, count, earned = 0, 0, 0
    if not xiv.setting("sellGreys") then
        repair()
        return
    end

    selling = true
    bag = BACKPACK_CONTAINER - 1
    nextBag()
    step()
    if selling then
        ticker = C_Timer.NewTicker(merchant.STEP, step)
    end
end)

xiv.on("MERCHANT_CLOSED", function()
    if selling then
        stop()
        report()
    end
end)
