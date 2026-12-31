local dir = arg[1]
local failed = false
local noop = function() end

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

local methods, newObject = {}, nil
local meta = { __index = function(object, name)
    if methods[name] then
        return methods[name]
    elseif type(name) ~= "string" or not string.find(name, "^%u") then
        return nil
    end
    for _, verb in ipairs({ "Set", "Clear", "Enable", "Create", "Register" }) do
        if string.sub(name, 1, #verb) == verb then
            return noop
        end
    end
    local child = newObject(name)
    rawset(object, name, child)
    return child
end }
function newObject(name) return setmetatable({ name = name, shown = true, scripts = {} }, meta) end
function methods:SetShown(shown) self.shown = shown and true or false end
function methods:IsShown() return self.shown end
function methods:IsVisible() return self.shown end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetText(text) self.text = text end
function methods:GetText() return self.text end
function methods:SetAlpha(alpha) self.alpha = alpha end
function methods:SetScale(scale) self.scale = scale end
function methods:GetWidth() return 220 end
function methods:GetStringWidth() return self.text and 8 * #self.text or 0 end
function methods:SetTextScale(scale) self.textScale = scale end
function methods:GetHeight() return 280 end
function methods:GetRegions() end
function methods:GetUpperShadowTexture() return self.Upper end
function methods:GetLowerShadowTexture() return self.Lower end
function methods:CreateTexture() return newObject("texture") end
function methods:HookScript(script, fn) self.scripts[script] = fn end
function CreateFrame() return newObject("made") end

local settings = { trade = "ffxiv", loot = "ffxiv", money = "coins", tradeGil = true }
local handlers, hooks, links, inked, stood, parked = {}, {}, {}, {}, {}, {}
function hooksecurefunc(owner, name, fn)
    if fn then
        hooks[name] = fn
    else
        hooks[owner] = name
    end
end
GameTooltip = newObject("tooltip")
function GameTooltip:IsOwned() return false end
function GetUnitName() return "Tinsie" end
TRADE, ITEMS, TRADEFRAME_ENCHANT_SLOT_LABEL, TRADEFRAME_NOT_MODIFIED_TEXT = "Trade", "Items", "Will not be traded", "Not enchanted"
Enum = { LootSlotType = { Money = 2, Item = 1 } }
LootFrameElementMixin = {}
TradeFrame, LootFrame = newObject("TradeFrame"), newObject("LootFrame")
for id = 1, 7 do
    for _, side in ipairs({ "TradePlayerItem", "TradeRecipientItem" }) do
        _G[side .. id] = newObject(side .. id)
        _G[side .. id .. "ItemButton"] = newObject(side .. id .. "ItemButton")
    end
end
for _, coin in ipairs({ "Gold", "Silver", "Copper" }) do
    _G["TradePlayerInputMoneyFrame" .. coin] = newObject(coin)
end
TradeFrameTradeButton, TradeFrameCancelButton = newObject("accept"), newObject("cancel")
local offered = { [1] = { "Rune", "rune", 8, 2, nil }, [7] = { "Sword", "sword", 1, 3, nil } }
local wanted = { [7] = { "Axe", "axe", 1, 4, true, "Crusader" } }
function GetTradePlayerItemInfo(id) return unpack(offered[id] or {}, 1, 5) end
function GetTradeTargetItemInfo(id) return unpack(wanted[id] or {}, 1, 6) end
function GetPlayerTradeMoney() return 10203 end
function GetTargetTradeMoney() return 500 end

local slots, glow = {}, {}
local function text() return newObject("text") end
local words, piles = {}, {}
local function writing()
    words[#words + 1] = newObject("words")
    return words[#words]
end
local function said(what)
    for _, label in ipairs(words) do
        if label.shown and label.text == what then
            return true
        end
    end
    return false
end
function BreakUpLargeNumbers(number) return tostring(number) end
local function linkRow(row, above, below)
    for index, button in ipairs(row) do
        links[button] = { left = row[index - 1], right = row[index + 1], up = above[index] or above[#above], down = below[index] or below[#below] }
    end
end
GetLootSlotLink = function(slot) return "loot" .. slot end
local arrows = {}
local ns = {
    MEDIA = "", hiddenParent = newObject("hidden"),
    text = function(format, ...)
        local values = { ... }
        return (string.gsub(format, "%%(%d)", function(index) return values[tonumber(index)] end))
    end,
    setting = function(key) return settings[key] end,
    on = function(event, fn) handlers[event] = handlers[event] or {}; table.insert(handlers[event], fn) end,
    park = function(part) parked[part] = true end,
    Appearance = { NUMBER = "number" },
    Money = { text = function(copper) return copper .. " " .. settings.money end },
    Obtained = { countCoins = function(words) return tonumber(string.match(words, "%d+")) * 10000 end },
    Layout = { scale = function() return 1 end, pixels = function() return 1 end, snap = function(units) return units end, align = noop },
    GlowText = { new = function() return { fs = newObject("glow") } end, paint = noop, set = noop, show = function(glowText, shown) glow[glowText] = shown end },
    WindowCursor = { standFor = function(box, spot) stood[box] = spot end },
    SlotCursor = { dockBeside = noop },
    ItemSlot = { paintUpgrade = function(button, link) arrows[button] = link end, dress = noop, place = noop, qualityColor = function(quality) return quality and quality > 1 and { quality } or nil end,
        paintLoose = function(button, quality, count) slots[button] = { quality = quality, count = count } end,
        paintEmpty = function(button) slots[button] = "empty" end },
    Window = { LINE_H = 4, GOLD_BAND = {}, TITLE = {}, text = writing, label = text, deal = text, band = text, line = text, put = noop, layoutLine = noop, layoutBand = noop,
        layoutFrame = noop, write = noop, showBand = function(band, shown) band.shown = shown end,
        ink = function(label, color, alpha) inked[label] = { color = color, alpha = alpha } end },
    GameWindow = { TITLE = { x = 0, y = 0 }, addTitleLine = noop, linkRow = linkRow, dress = function(frame) return { frame = frame, face = newObject("face"), close = newObject("close") } end,
        dressPanel = function() return { face = newObject("face"), close = newObject("close"), window = {} } end,
        dressClose = noop, placeClose = noop, dressScroll = noop, watchScrollHint = noop, dressPrompts = noop, frameArt = noop, shift = noop, keepFromCursor = noop,
        pile = function()
            piles[#piles + 1] = newObject("pile")
            return piles[#piles]
        end, layout = noop, rescale = noop, layoutButton = noop, dressButton = noop },
}
assert(loadfile(dir .. "/Trade.lua"))("XIVForever", ns)
assert(loadfile(dir .. "/Loot.lua"))("XIVForever", ns)
for _, fn in ipairs(handlers.PLAYER_LOGIN) do
    fn()
end

hooks.TradeFrame_Update()
eq("your offered stack keeps its count", slots[TradePlayerItem1ItemButton].count, 8)
eq("a slot without an item is empty", slots[TradePlayerItem2ItemButton], "empty")
eq("the other side's item shows its quality", slots[TradeRecipientItem7ItemButton].quality, 4)
offered[2] = { "Bar", "bar", 20, 1, nil }
hooks.TradeFrame_UpdatePlayerItem(2)
eq("an item you add appears", slots[TradePlayerItem2ItemButton].count, 20)

eq("the other side's gold, silver and copper", said("0") and said("5"), true)
eq("no gil while money is in coins", piles[1].shown or piles[2].shown, false)
settings.money = "gil"
ns.Trade.apply()
eq("in gil your offer has its total", said("10203 gil"), true)
eq("and so does theirs", said("500 gil"), true)
eq("their coins stay beside it", said("5"), true)
eq("with a pile of gil on both sides", piles[1].shown and piles[2].shown, true)
local function scaleOf(what)
    for _, label in ipairs(words) do
        if label.text == what then
            return label.textScale
        end
    end
end
eq("a short total keeps its size", scaleOf("500 gil"), 1)
local before = GetTargetTradeMoney
function GetTargetTradeMoney() return 999990000 end
ns.Trade.apply()
eq("a long total shrinks to fit", scaleOf("999990000 gil"), ns.Trade.MONEY.room / (8 * 13))
GetTargetTradeMoney = before
settings.tradeGil = false
ns.Trade.apply()
eq("coins alone when you turn gil off", said("10203 gil") or said("500 gil") or piles[1].shown or piles[2].shown, false)
eq("the gil setting is on offer while money is in gil", ns.Trade.gilNeeds(), nil)
settings.money, settings.tradeGil = "coins", true
ns.Trade.apply()
eq("and says why it's off otherwise", ns.Trade.gilNeeds(), "Change Money from Gold, silver, copper to use this setting.")

eq("your last slot says its item isn't traded", said("Will not be traded"), true)
offered[7], wanted[7] = nil, nil
hooks.TradeFrame_UpdatePlayerItem(7)
hooks.TradeFrame_UpdateTargetItem(7)
eq("without an item there's only the sign", said("Will not be traded"), false)
eq("the warning sign on Trade is gone", TradeFrameTradeButton.WarningIcon.alpha, 0)

local first, last = links[TradePlayerItem1ItemButton], links[TradePlayerItem7ItemButton]
eq("down from your first slot is the gold box", first.down, TradePlayerInputMoneyFrameGold)
eq("down from your last slot is the copper box", last.down, TradePlayerInputMoneyFrameCopper)
eq("down from the gold box is the other side", links[TradePlayerInputMoneyFrameGold].down, TradeRecipientItem3ItemButton)
eq("down from there is Trade", links[TradeRecipientItem3ItemButton].down, TradeFrameTradeButton)
eq("and Cancel on the right", links[TradeRecipientItem7ItemButton].down, TradeFrameCancelButton)
eq("the hand has a spot to stand for each coin box", stood[TradePlayerInputMoneyFrameSilver] ~= nil, true)

local checks = 0
for _, shown in pairs(glow) do
    checks = checks + (shown and 1 or 0)
end
eq("nobody has accepted yet", checks, 0)
hooks.TradeFrame_SetAcceptState(1, 0)
for _, shown in pairs(glow) do
    checks = checks + (shown and 1 or 0)
end
eq("one side accepting marks one side", checks, 1)

local function row(words, kind, info, quality)
    local made = newObject("row")
    made.Item.icon = newObject("icon")
    made.Text.text = words
    made.GetSlotIndex = function() return kind end
    made.GetQuality = function() return quality end
    made.info = info
    return made
end
local current
function GetLootSlotInfo() return nil, nil, current.info[1], nil, nil, current.info[2] end
function GetLootSlotType() return current.money and Enum.LootSlotType.Money or Enum.LootSlotType.Item end

local function paint(made)
    local before = {}
    for label in pairs(inked) do
        before[label] = true
    end
    current = made
    hooks.Init(made)
    for label in pairs(inked) do
        if not before[label] then
            made.label = label
        end
    end
    return made.label
end

local coins = row("106 Gold", 1, { 0, false }, nil)
coins.money = true
local label = paint(coins)
eq("money reads the way you chose", label.text, "1060000 coins")
eq("and keeps the game's coins", coins.Item.icon.alpha, 1)
settings.money = "gil"
ns.Loot.apply()
eq("changing the setting repaints it", label.text, "1060000 gil")
eq("with a pile of gil for its icon", coins.Item.icon.alpha, 0)

local rune = row("Demonic Rune", 2, { 8, false }, 3)
label = paint(rune)
eq("an item reads as its name", label.text, "Demonic Rune")
eq("in its quality's color", inked[label].color[1], 3)
eq("with its count", slots[rune.Item].count, 8)
local held = row("Headcage", 3, { 1, true }, 4)
label = paint(held)
eq("an item still being rolled for is faint", inked[label].alpha, ns.Loot.ROW.off)

settings.loot, settings.trade = "game", "game"
eq("on Default the sizes say why they're off", ns.Loot.needs() ~= nil and ns.Trade.needs() ~= nil, true)

print(failed and "deals: FAILED" or "deals: ok")
os.exit(failed and 1 or 0)
