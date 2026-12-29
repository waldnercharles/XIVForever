local dir = arg[1]
local now = 100
local frames = {}
local regions = 0
local failed = false

local function newObject(kind, name)
    local o = { kind = kind, name = name, scripts = {}, shown = true, alpha = 1, scale = 1, points = {} }
    setmetatable(o, { __index = function(_, k)
        if type(k) == "string" and k:match("^%u") then
            return function() end
        end
        return nil
    end })
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:GetScript(k) return self.scripts[k] end
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:IsShown() return self.shown end
    function o:SetShown(v) self.shown = v and true or false end
    function o:SetAlpha(a) self.alpha = a end
    function o:SetPoint(p, ...) self.points[p] = { p, ... } end
    function o:ClearAllPoints() self.points = {} end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:SetWidth(w) self.width = w end
    function o:GetWidth() return self.width or 0 end
    function o:GetHeight() return self.height or 0 end
    function o:SetScale(v) self.scale = v end
    function o:GetEffectiveScale() return self.scale end
    function o:GetStringWidth() return #(self.text or "") * (self.size or 0) / 2 end
    function o:CreateTexture() regions = regions + 1 return newObject("Texture") end
    function o:CreateFontString() regions = regions + 1 return newObject("FontString") end
    function o:CreateMaskTexture() regions = regions + 1 return newObject("MaskTexture") end
    function o:SetFont(path, size) self.font, self.size = path, size return true end
    function o:SetText(t) assert(self.kind ~= "FontString" or self.font, "FontString:SetText(): Font not set") self.text = t end
    function o:SetFormattedText(fmt, ...) self.text = string.format(fmt, ...) end
    function o:SetTexture(t) self.texture = t end
    function o:SetColorTexture(r, g, b, a) self.color = { r, g, b, a } end
    function o:RegisterEvent() end
    return o
end

CreateFrame = function(kind, name)
    local o = newObject(kind, name)
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
local screenHeight = 1080
UIParent = newObject("Frame", "UIParent")
function UIParent:GetHeight() return screenHeight end
GetTime = function() return now end
InCombatLockdown = function() return false end
securecallfunction = function(fn, ...) return fn(...) end
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"

LOOT_ITEM = "%s receives loot: %s."
LOOT_ITEM_SELF = "You receive loot: %s."
LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %sx%d."
LOOT_ITEM_PUSHED_SELF = "You receive item: %s."
LOOT_ITEM_PUSHED_SELF_MULTIPLE = "You receive item: %sx%d."
LOOT_ITEM_CREATED_SELF = "You create: %s."
LOOT_ITEM_CREATED_SELF_MULTIPLE = "You create: %sx%d."
YOU_LOOT_MONEY = "You loot %s"
YOU_LOOT_MONEY_GUILD = "You loot %s (%s deposited to guild bank)"
LOOT_MONEY_SPLIT = "Your share of the loot is %s."
GOLD_AMOUNT = "%d Gold"
SILVER_AMOUNT = "%d Silver"
COPPER_AMOUNT = "%d Copper"
COMBATLOG_XPGAIN_FIRSTPERSON = "%s dies, you gain %d experience."
COMBATLOG_XPGAIN_FIRSTPERSON_GROUP = "%s dies, you gain %d experience. (+%d group bonus)"
COMBATLOG_XPGAIN_EXHAUSTION1 = "%s dies, you gain %d experience. (%s exp %s bonus)"
COMBATLOG_XPGAIN_EXHAUSTION1_GROUP = "%s dies, you gain %d experience. (%s exp %s bonus, +%d group bonus)"
COMBATLOG_XPGAIN_EXHAUSTION4 = "%s dies, you gain %d experience. (%s exp %s penalty)"
COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED = "You gain %d experience."
COMBATLOG_XPGAIN_QUEST = "You gain %d experience. (%s exp %s bonus)"

ITEM_QUALITY_COLORS = {
    [0] = { r = 0.62, g = 0.62, b = 0.62 },
    [1] = { r = 1, g = 1, b = 1 },
    [2] = { r = 0.12, g = 1, b = 0 },
    [3] = { r = 0, g = 0.44, b = 0.87 },
    [4] = { r = 0.64, g = 0.21, b = 0.93 },
}
local itemDB = {
    [2589] = { quality = 1, icon = 132889 },
    [118] = { quality = 1, icon = 134829 },
    [2770] = { quality = 1, icon = 134566 },
    [3864] = { quality = 2, icon = 134087 },
    [2934] = { quality = 0, icon = 133972 },
    [7080] = { quality = 3, icon = 134104, uncached = true },
}
for id = 5000, 5011 do itemDB[id] = { quality = 1, icon = id } end
local function itemOf(link) return itemDB[tonumber(link:match("item:(%d+)"))] end
C_Item = {
    GetItemInfo = function(link)
        local d = itemOf(link)
        if not d or d.uncached then return nil end
        return "name", link, d.quality
    end,
    GetItemInfoInstant = function(link)
        local d = itemOf(link)
        if not d then return nil end
        return 1, "type", "sub", "", d.icon, 1, 1
    end,
}
C_CurrencyInfo = { GetCoinIcon = function(amount)
    if amount >= 10000 then return "gold" end
    if amount >= 100 then return "silver" end
    return "copper"
end }
GetMoneyString = function(money)
    return string.format("%dg %ds %dc", math.floor(money / 10000), math.floor(money / 100) % 100, money % 100)
end
BreakUpLargeNumbers = function(n)
    return (string.gsub(string.reverse(string.gsub(string.reverse(tostring(n)), "(%d%d%d)", "%1,")), "^,", ""))
end

secretValue = setmetatable({}, { __secret = true })
issecretvalue = function(v) return type(v) == "table" and getmetatable(v) and getmetatable(v).__secret == true end

local xp, xpMax = 100, 1000
UnitXP = function() return xp end
UnitXPMax = function() return xpMax end

local dl = { QoL = { lootFeed = true, lootFeedItems = true, lootFeedMoney = true } }
local held = {}
local listener = nil
DaylightUI = { API = {
    GetSetting = function(scope, path)
        local h = held[scope .. "." .. path]
        if h then return h.value end
        return (dl[scope] or {})[path]
    end,
    For = function()
        return { Override = function(scope, path, value)
            local h = { key = scope .. "." .. path, value = value }
            held[h.key] = h
            return h
        end }
    end,
    Off = function(h) held[h.key] = nil end,
    On = function(_, fn) listener = fn end,
} }

local fonts = { ["XIV Jupiter Figures"] = "Interface\\AddOns\\XIVForever_Media\\Fonts\\Jupiter Pro Figures.otf" }
local lsm = { Fetch = function(_, _, name) return fonts[name] end }

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end

GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
load("Money.lua")
load("Media.lua")
load("Appearance.lua")
ns.sharedMedia = function() return lsm end
load("Obtained.lua")

local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local holder = _G.XIVForeverObtained
local function tick(seconds)
    now = now + seconds
    local step = holder.scripts.OnUpdate
    if step then step(holder, seconds) end
end
local function run(seconds) for _ = 1, math.floor(seconds / 0.05 + 0.5) do tick(0.05) end end

local O = ns.Obtained
local function newest() return O.blocks[(O.ring - 2) % O.BLOCKS + 1] end
local function live()
    local n = 0
    for _, b in ipairs(O.blocks) do if b.live then n = n + 1 end end
    return n
end
local function rows(b)
    local n = 0
    for _, r in ipairs(b.rows) do if r.frame.shown then n = n + 1 end end
    return n
end
local function link(id, name, quality)
    return string.format("|cnIQ%d:|Hitem:%d::::::::|h[%s]|h|r", quality, id, name)
end
local function loot(id, name, quality, count)
    if count then
        fire("CHAT_MSG_LOOT", string.format(LOOT_ITEM_SELF_MULTIPLE, link(id, name, quality), count))
    else
        fire("CHAT_MSG_LOOT", string.format(LOOT_ITEM_SELF, link(id, name, quality)))
    end
end
local function settle() run(3) end
local function y(b) return b.frame.points.TOPLEFT[5] end

local sellPrice = nil
Enum = Enum or {}
Enum.TooltipDataLineType = { SellPrice = 11 }
TooltipDataProcessor = { AddLinePreCall = function(_, fn) sellPrice = fn end }
SELL_PRICE, HIGHLIGHT_FONT_COLOR = "Sell Price", { r = 1, g = 1, b = 1 }

check("XIV Forever's pop-ups are on by default", ns.DEFAULTS.obtained == "ffxiv")
XIVForeverDB = { obtained = "game", settingsVersion = ns.SETTINGS_VERSION }
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
run(3.1)

check("Default leaves the game's own loot alone, nothing held", held["QoL.lootFeed"] == nil)
loot(2589, "Linen Cloth", 1, 4)
run(0.5)
check("Game's own shows no pop-up", live() == 0 and not O.pending.open)

XIVForeverDB.obtained = "ffxiv"
O.changed()
check("FFXIV with Replace on holds DaylightUI's loot feed off", held["QoL.lootFeed"] and held["QoL.lootFeed"].value == false and ns.daylightHeld("QoL", "lootFeed"))
check("the note says DaylightUI's feed is off", O.note() and O.note():find("off while") ~= nil)

loot(2589, "Linen Cloth", 1, 4)
tick(0.1)
check("loot waits for the rest of the haul", live() == 0 and O.pending.open)
loot(118, "Minor Healing Potion", 1)
fire("CHAT_MSG_MONEY", "You loot 1 Gold, 23 Silver, 45 Copper")
run(0.25)
local b = newest()
check("items arriving together show as one block", live() == 1 and b.live and rows(b) == 3)
check("a stack shows its count and name", b.rows[1].count.shown and b.rows[1].count.text == "4" and b.rows[1].name.text == "Linen Cloth")
check("the icon comes from the item", b.rows[1].icon.texture == 132889)
check("a single item shows its name without a number", not b.rows[2].count.shown and b.rows[2].name.text == "Minor Healing Potion")
check("money shows with the coin icon and the game's money string", b.rows[3].icon.texture == "gold" and b.rows[3].name.text == "1g 23s 45c")
check("no experience row without experience", not b.xp.frame.shown)
check("the icon sits in FFXIV's glossy frame", b.rows[1].iconFrame.texture == O.FRAME and b.rows[1].iconFrame.width == O.ICON * O.FRAME_SCALE)
check("a name's dark edge repeats its text", #b.rows[1].nameGlows == #O.EDGE.ring and b.rows[1].nameGlows[8].text == "Linen Cloth")
check("a count's blue glow repeats it", b.rows[1].countGlows[1].text == "4" and b.rows[1].countGlows[1].shown)
check("a single item hides the count's glow too", not b.rows[2].countGlows[1].shown)
check("experience text gets the dark edge", b.xp.labelGlows[1].text == "EXP")
check("the block starts right of and above the middle", b.frame.points.TOPLEFT[2] == UIParent and b.frame.points.TOPLEFT[3] == "CENTER" and b.frame.points.TOPLEFT[4] == 140)
local y0 = y(b)
local age0 = now - b.startAt
run(1)
check("the block drifts down at 80 px a second", math.abs((y0 - y(b)) - 80 * (now - b.startAt - age0)) < 0.01)
check("the block is fully shown mid-life", b.frame.alpha == 1)
run(1.2)
check("it fades near the end", b.frame.alpha < 1 and b.frame.alpha > 0)
run(0.5)
check("it hides after its life", not b.live and not b.frame.shown and live() == 0)
check("nothing runs once it's gone", holder.scripts.OnUpdate == nil and not holder.shown)

loot(3864, "Bloodied Wristbands", 2, 2)
loot(3864, "Bloodied Wristbands", 2, 2)
run(0.35)
b = newest()
check("more of the same item adds to its count", rows(b) == 1 and b.rows[1].count.text == "4")
settle()

loot(2934, "Broken Fang", 0)
run(0.35)
check("items below the lowest quality are skipped", live() == 0)
XIVForeverDB.obtainedQuality = 0
loot(2934, "Broken Fang", 0)
run(0.35)
check("they show when the lowest quality allows them", live() == 1)
XIVForeverDB.obtainedQuality = nil
settle()

fire("CHAT_MSG_LOOT", string.format(LOOT_ITEM, "Bob", link(2589, "Linen Cloth", 1)))
fire("CHAT_MSG_LOOT", secretValue)
fire("CHAT_MSG_MONEY", secretValue)
fire("CHAT_MSG_COMBAT_XP_GAIN", secretValue)
run(0.35)
check("someone else's loot and secret lines show nothing", live() == 0 and not O.pending.open)

XIVForeverDB.obtainedQuality = 3
loot(7080, "Large Glowing Shard", 3)
run(0.35)
check("an uncached item takes its quality from the link", live() == 1 and newest().rows[1].name.text == "Large Glowing Shard")
XIVForeverDB.obtainedQuality = nil
settle()
loot(9999, "Odd Thing", 1)
run(0.35)
check("an item without an icon shows the question mark", newest().rows[1].icon.texture == O.UNKNOWN_ICON)
settle()

fire("CHAT_MSG_MONEY", "You loot 2 Silver (1 Silver deposited to guild bank)")
run(0.35)
check("guild-deposited coins don't count", newest().rows[1].name.text == "0g 2s 0c" and newest().rows[1].icon.texture == "silver")
settle()
fire("CHAT_MSG_MONEY", "Your share of the loot is 5 Copper.")
fire("QUEST_TURNED_IN", 100, 0, 5000)
run(0.35)
check("a loot share and a quest's money add up on one line", rows(newest()) == 1 and newest().rows[1].name.text == "0g 50s 5c")
settle()
local plainMoney = GetMoneyString
GetMoneyString = function() return "1|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t" end
fire("CHAT_MSG_MONEY", "You loot 1 Gold")
run(0.35)
b = newest()
check("money's edge keeps the coins' room without drawing them", b.rows[1].name.text == "1|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t"
    and b.rows[1].nameGlows[1].text == "1|TInterface\\Common\\spacer:0:0:2:0|t")
GetMoneyString = plainMoney
settle()
ns.Journal = { ART = "Journal", ATLAS_W = 1024, ATLAS_H = 512, PARTS = { gil = { 816, 888, 0, 72 } } }
XIVForeverDB.money = "gil"
fire("CHAT_MSG_MONEY", "You loot 1 Gold")
run(0.35)
b = newest()
check("with Money on Gil, loot money reads as gil beside XIV's gil icon", b.rows[1].name.text == "10,000 gil"
    and b.rows[1].icon.texture == "Journal")
local tip = { AddLine = function(self, text) self.text = text end }
check("a tooltip's sell price is in gil and the game's line goes", sellPrice(tip, { price = 1234 }) and tip.text == "Sell Price: 1,234 gil",
    tip.text)
check("a comparison tooltip keeps none", not sellPrice({ isShopping = true }, { price = 1234 }))
XIVForeverDB.money = nil
check("with coins the game's own price line stays", not sellPrice(tip, { price = 1234 }))
settle()

xp = 220
fire("PLAYER_XP_UPDATE", "player")
run(0.35)
b = newest()
check("experience shows the gain", b.xp.frame.shown and b.xp.number.text == "120" and b.xp.label.text == "EXP")
check("experience uses Jupiter's figures", b.xp.number.font == fonts["XIV Jupiter Figures"])
check("no bonus without a readable rested line", not b.xp.bonus.shown)
check("an experience-only block has no item rows", rows(b) == 0)
settle()

fire("CHAT_MSG_COMBAT_XP_GAIN", "Defias Thug dies, you gain 240 experience. (+120 exp Rested bonus)")
xp = 460
fire("PLAYER_XP_UPDATE", "player")
run(0.35)
b = newest()
check("a rested kill shows its bonus as a percentage", b.xp.number.text == "240" and b.xp.bonus.shown and b.xp.bonus.text == "(+100%)")
check("the chat line doesn't add to the gain", live() == 1)
settle()

xp = 500
fire("PLAYER_XP_UPDATE", "player")
fire("CHAT_MSG_COMBAT_XP_GAIN", "Kobold dies, you gain 40 experience. (+10 exp Rested bonus, +5 group bonus)")
run(0.35)
check("a rested line after the update still counts", newest().xp.bonus.text == "(+33%)")
settle()

xp, xpMax = 900, 1000
fire("PLAYER_XP_UPDATE", "player")
settle()
xp, xpMax = 50, 1200
fire("PLAYER_XP_UPDATE", "player")
run(0.35)
check("a level up counts the rest of the old level", newest().xp.number.text == "150")
settle()

fire("PLAYER_ENTERING_WORLD")
xp = 80
fire("PLAYER_XP_UPDATE", "player")
run(0.35)
check("experience right after a loading screen is skipped", live() == 0)
run(3)
xp = 100
fire("PLAYER_XP_UPDATE", "player")
run(0.35)
check("after it, gains count from the last value", newest().xp.number.text == "20")
settle()

UnitXP = function() return secretValue end
fire("PLAYER_XP_UPDATE", "player")
fire("CHAT_MSG_COMBAT_XP_GAIN", "You gain 75 experience.")
run(0.35)
check("a secret XP value falls back to the chat line", live() == 1 and newest().xp.number.text == "75")
settle()
UnitXP = function() return xp end
xp = 300
fire("PLAYER_XP_UPDATE", "player")
run(0.35)
check("the next plain value only sets the baseline", live() == 0)

xp = 340
fire("PLAYER_XP_UPDATE", "player")
loot(2589, "Linen Cloth", 1, 2)
fire("QUEST_TURNED_IN", 101, 40, 250)
run(0.35)
b = newest()
check("experience, items and money arriving together share one block", live() == 1 and b.xp.frame.shown and rows(b) == 2)
check("the block's height counts every line", b.height == O.XP_LINE + O.LINE * 2)
settle()

for i = 0, 9 do loot(5000 + i, "Thing " .. i, 1) end
run(0.35)
check("a big haul splits at the line bound", live() == 2 and rows(O.blocks[(O.ring - 3) % O.BLOCKS + 1]) == O.LINES and rows(newest()) == 4)
settle()

local most = 0
for i = 0, 6 do
    loot(5000 + i, "Thing " .. i, 1)
    fire("CHAT_MSG_MONEY", "You loot 3 Copper")
    run(0.35)
    if live() > most then most = live() end
end
check("live blocks stop at their bound", most == O.BLOCKS)
local new, old = newest(), O.blocks[(O.ring - 3) % O.BLOCKS + 1]
check("an older block makes room below the new one", (now - old.startAt) * O.SPEED + old.shift >= new.height + O.GAP - 0.001)
settle()

held["QoL.lootFeed"] = nil
listener("QoL", "lootFeed", true)
check("the player turning DaylightUI's feed back on wins", not ns.daylightHeld("QoL", "lootFeed"))
check("the note says what steps aside", O.note() and O.note():find("steps aside") ~= nil
    and O.note():find("Change a setting here") ~= nil)
loot(2589, "Linen Cloth", 1, 2)
fire("CHAT_MSG_MONEY", "You loot 3 Copper")
run(0.35)
check("items and money step aside for DaylightUI's feed", live() == 0)
xp = 360
fire("PLAYER_XP_UPDATE", "player")
run(0.35)
check("experience still shows beside DaylightUI's feed", live() == 1 and newest().xp.frame.shown)
settle()
dl.QoL.lootFeedMoney = false
fire("CHAT_MSG_MONEY", "You loot 3 Copper")
run(0.35)
check("money shows when DaylightUI's feed leaves money out", live() == 1)
settle()
dl.QoL.lootFeedMoney = true
dl.QoL.lootFeed = false
loot(2589, "Linen Cloth", 1, 2)
run(0.35)
check("items show when DaylightUI's feed is off", live() == 1)
check("no note when DaylightUI's feed is off", O.note() == nil)
settle()
dl.QoL.lootFeed = true
O.changed()
check("changing the setting takes the feed back", held["QoL.lootFeed"] ~= nil)

XIVForeverDB.obtainedItems = false
O.changed()
check("items off leaves DaylightUI's feed alone", held["QoL.lootFeed"] == nil)
XIVForeverDB.obtainedItems = nil
O.changed()

O.preview()
b = newest()
check("preview shows a sample block at once, Common items and up", b.live and b.xp.frame.shown and rows(b) == 5)
check("the sample shows FFXIV's EXP line", b.xp.number.text == "1234" and b.xp.bonus.text == "(+49%)")
check("the sample uses real icons", b.rows[1].icon.texture == O.SAMPLE_ITEMS[2][3] and b.rows[4].icon.texture == O.SAMPLE_ITEMS[5][3])
check("the sample's money shows", b.rows[5].name.text == "1g 23s 45c")
settle()
XIVForeverDB.obtainedMoney = false
XIVForeverDB.obtainedXP = false
O.preview()
check("preview leaves out what's turned off", rows(newest()) == 4 and not newest().xp.frame.shown)
settle()
XIVForeverDB.obtainedMoney = nil
XIVForeverDB.obtainedXP = nil
XIVForeverDB.obtainedQuality = 3
O.preview()
check("preview leaves out items below the lowest quality", rows(newest()) == 3 and newest().rows[1].name.text == "Large Glowing Shard")
settle()
XIVForeverDB.obtainedQuality = nil

XIVForeverDB.obtainedSize = 200
screenHeight = 540
O.preview()
check("size scales the text, the screen's height doesn't", newest().rows[1].name.size == O.ITEM_SIZE * 2)
tick(0.05)
check("the start point is in the game's UI units", newest().frame.points.TOPLEFT[4] == 140)
settle()
XIVForeverDB.obtainedSize = nil
screenHeight = 1080

local stage = CreateFrame("Frame")
stage:SetSize(788, 340)
local root, zoom = O.sample(stage)
local panel = O.panel
local pb = panel.block
check("the side panel draws a settled block", root == panel.root and root == pb.frame and pb.xp.frame.shown
    and pb.xp.number.text == "1234" and pb.xp.bonus.text == "(+49%)" and pb.xp.label.text == "EXP")
check("with Common items and up, then money", rows(pb) == 5 and pb.rows[1].name.text == "Linen Cloth"
    and pb.rows[1].count.text == "6" and pb.rows[1].icon.texture == O.SAMPLE_ITEMS[2][3]
    and pb.rows[4].name.text == "Nexus Crystal" and pb.rows[5].name.text == "1g 23s 45c" and pb.rows[5].icon.texture == "gold")
check("at the live size, in the live fonts", pb.rows[1].name.size == O.ITEM_SIZE and pb.xp.number.font == fonts["XIV Jupiter Figures"])
check("at the largest whole zoom that fits", zoom == 1 and root.scale == 1)
check("in the stage's top left", root.points.TOPLEFT[2] == stage and root.points.TOPLEFT[4] == O.PANEL.pad)
check("the live pop-ups stay hidden", live() == 0 and not holder.shown and not O.pending.open and holder.scripts.OnUpdate == nil)
local made, drawn = #frames, regions
O.sample(stage)
check("drawing it again makes nothing new", #frames == made and regions == drawn)

local counts = {}
for q = 0, 4 do
    XIVForeverDB.obtainedQuality = q
    O.sample(stage)
    counts[#counts + 1] = rows(pb)
end
check("each step up in the lowest quality drops a row", table.concat(counts, " ") == "6 5 4 3 2"
    and pb.rows[1].name.text == "Nexus Crystal")
XIVForeverDB.obtainedQuality = 0
O.sample(stage)
check("Poor shows the gray item with its count", pb.rows[1].name.text == "Broken Fang" and pb.rows[1].count.text == "2")
XIVForeverDB.obtainedQuality = nil

XIVForeverDB.obtainedItems = false
root, zoom = O.sample(stage)
check("items off leaves EXP and money", rows(pb) == 1 and pb.rows[1].name.text == "1g 23s 45c" and pb.xp.frame.shown)
check("and a shorter block zooms to 2", zoom == 2 and root.scale == 2 and root.points.TOPLEFT[4] == O.PANEL.pad / 2)
XIVForeverDB.obtainedMoney = false
O.sample(stage)
check("money off leaves EXP alone", rows(pb) == 0 and pb.xp.frame.shown)
XIVForeverDB.obtainedItems = nil
XIVForeverDB.obtainedXP = false
O.sample(stage)
check("EXP off drops its line", not pb.xp.frame.shown and rows(pb) == 4)
XIVForeverDB.obtainedItems = false
check("nothing to show is no preview", O.sample(stage) == nil)
XIVForeverDB.obtainedItems = nil
XIVForeverDB.obtainedMoney = nil
XIVForeverDB.obtainedXP = nil

XIVForeverDB.obtainedSize = 200
root, zoom = O.sample(stage)
check("a larger size draws larger text and shrinks to fit", pb.rows[1].name.size == O.ITEM_SIZE * 2
    and zoom < 1 and math.abs(zoom - 308 / 336) < 0.001 and root.scale == zoom)
XIVForeverDB.obtainedSize = nil
stage.scale = 0.75
root, zoom = O.sample(stage)
check("the zoom counts the menu's own scale", zoom == 1 and math.abs(root.scale - 1 / 0.75) < 0.001)
stage.scale = 1
stage:SetSize(200, 340)
local widest = (O.ICON + O.ICON_GAP) + #"Lesser Magic Essence" * O.ITEM_SIZE / 2
root, zoom = O.sample(stage)
check("the longest line limits the zoom in a narrow stage", math.abs(zoom - (200 - 2 * O.PANEL.pad) / widest) < 0.001)
stage:SetSize(788, 340)

O.sample(stage)
ns.Appearance.refresh()
check("an appearance change has the panel refit its text", pb.rows[1].u == 0 and pb.xp.u == 0)
O.sample(stage)
check("and the next draw fits it again", pb.rows[1].u == 1 and pb.xp.u == 1)

held["QoL.lootFeed"] = nil
listener("QoL", "lootFeed", true)
O.sample(stage)
check("items and money leave the panel while DaylightUI's feed shows them", rows(pb) == 0 and pb.xp.frame.shown)
O.changed()
check("the live pop-ups are still hidden", live() == 0 and not holder.shown)

O.preview()
XIVForeverDB.obtained = "game"
O.changed()
check("no panel while the pop-ups are Default", O.sample(stage) == nil)
check("Game's own releases DaylightUI's feed", held["QoL.lootFeed"] == nil)
check("Game's own clears what's on screen", live() == 0 and not newest().frame.shown and holder.scripts.OnUpdate == nil)

local p, slots = O.pattern("%2$d x %1$s erhalten.")
local a1, a2 = string.match("3 x [Erz] erhalten.", "^" .. p .. "$")
check("a reordered format string still finds each part", select(slots[1], a1, a2) == "[Erz]" and select(slots[2], a1, a2) == "3")
check("money parses every coin", O.parseMoney("You loot 1 Gold, 23 Silver, 45 Copper") == 12345)
check("a line that isn't money is zero", O.parseMoney("You loot nothing at all, really") == 0)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
os.exit(failed and 1 or 0)
