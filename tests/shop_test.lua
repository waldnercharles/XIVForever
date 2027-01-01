local dir = arg[1]
local failed = false
local guard = { open = true, hits = {} }
local methods = {}
local noop = function() end

local function check(name, ok, detail)
    if not ok then
        failed = true
        print("FAIL " .. name .. (detail and (": " .. tostring(detail)) or ""))
    end
end

local function eq(name, got, want)
    check(name, got == want, "expected " .. tostring(want) .. ", got " .. tostring(got))
end

local function newObject(kind, parent)
    local o = { _ = { kind = kind, parent = parent, shown = true, enabled = true, alpha = 1, points = {}, width = 0, height = 0, scripts = {} } }
    local fields = {}
    o._.fields = fields
    return setmetatable(o, {
        __index = function(_, key)
            if fields[key] ~= nil then
                return fields[key]
            end
            return methods[key]
        end,
        __newindex = function(_, key, value)
            if not guard.open and not o._.own then
                guard.hits[#guard.hits + 1] = tostring(key)
            end
            fields[key] = value
        end,
    })
end

local function region(self) return newObject("Region", self) end

for _, name in ipairs({ "SetFrameLevel", "SetAllPoints", "SetTexCoord", "SetShadowColor", "SetShadowOffset", "SetFont",
    "SetJustifyH", "SetBlendMode", "SetRotation", "AddMaskTexture", "SetWordWrap", "EnableMouse", "SetHighlightFontObject",
    "SetDisabledFontObject", "SetPushedTextOffset", "SetNormalFontObject", "SetScale", "SetMotionScriptsWhileDisabled" }) do
    methods[name] = noop
end
methods.CreateTexture, methods.CreateFontString, methods.CreateMaskTexture = region, region, region
methods.GetPushedTexture, methods.GetHighlightTexture, methods.GetDisabledTexture = region, region, region
function methods:GetNormalTexture()
    self._.normal = self._.normal or newObject("Texture", self)
    return self._.normal
end
function methods:GetFrameLevel() return 1 end
function methods:GetParent() return self._.parent end
function methods:SetParent(parent) self._.parent = parent end
function methods:GetRegions() return unpack(self._.regions or {}) end
function methods:Show() self._.shown = true end
function methods:Hide() self._.shown = false end
function methods:SetShown(shown) self._.shown = shown and true or false end
function methods:IsShown() return self._.shown end
function methods:IsVisible() return self._.shown and (not self._.parent or not self._.parent.IsVisible or self._.parent:IsVisible()) end
function methods:Enable() self._.enabled = true end
function methods:Disable() self._.enabled = false end
function methods:SetEnabled(on) self._.enabled = on end
function methods:IsEnabled() return self._.enabled end
function methods:SetAlpha(alpha) self._.alpha = alpha end
function methods:GetAlpha() return self._.alpha end
function methods:SetSize(w, h) self._.width, self._.height = w, h end
function methods:SetWidth(w) self._.width = w end
function methods:GetWidth() return self._.width end
function methods:GetHeight() return self._.height end
function methods:SetText(text) self._.text = text end
function methods:SetTexture(file) self._.texture = file end
function methods:SetAtlas(name) self._.atlas = name end
function methods:GetTexture() return self._.texture end
function methods:GetText() return self._.text end
function methods:SetTextColor(r, g, b, a) self._.color, self._.fade = { r, g, b }, a or 1 end
function methods:SetVertexColor(r, g, b) self._.tint = { r, g, b } end
function methods:GetVertexColor() return unpack(self._.tint or { 1, 1, 1 }) end
function methods:SetFontString(label) self._.label = label end
function methods:GetFontString() return self._.label end
function methods:GetStringWidth() return 7 * #tostring(self._.text or "") end
function methods:ClearAllPoints() self._.points = {} end
function methods:SetPoint(point, to, toPoint, x, y) self._.points[point] = { to = to, x = x or 0, y = y or 0 } end
function methods:GetID() return self._.id end
function methods:RegisterForClicks(...) self._.clicks = { ... } end

function methods:HookScript(name, fn)
    self._.scripts[name] = self._.scripts[name] or {}
    table.insert(self._.scripts[name], fn)
end

function methods:SetScript(name, fn)
    self._.scripts[name] = { fn }
end

local function run(object, script)
    for _, fn in ipairs(object._.scripts[script] or {}) do
        fn(object)
    end
end

local function part(parent, key, kind, shown)
    local child = newObject(kind or "Frame", parent)
    child._.shown = shown ~= false
    parent._.fields[key] = child
    return child
end

local function named(name, kind, parent, shown)
    local made = newObject(kind, parent)
    made._.shown = shown ~= false
    _G[name] = made
    return made
end

function CreateFrame(kind, _, parent)
    local made = newObject(kind, parent)
    made._.own = true
    return made
end
function CreateFont() return newObject("Font") end
function hooksecurefunc(target, name, fn)
    if type(target) == "string" then
        target, name, fn = _G, target, name
    end
    local before = target[name]
    assert(before, "no function " .. tostring(name))
    local home = target == _G and _G or target._.fields
    home[name] = function(...)
        before(...)
        fn(...)
    end
end

local D = { UP = { dirKey = "UP" }, DOWN = { dirKey = "DOWN" }, LEFT = { dirKey = "LEFT" }, RIGHT = { dirKey = "RIGHT" } }
local jumps, buffers, ignored = {}, {}, {}
SMART_NAV_INPUT_DIRECTION = D
function SmartNavigation_AddJumpNavigationOverride(button, direction, target)
    jumps[button] = jumps[button] or {}
    jumps[button][direction.dirKey] = target
end
function SmartNavigation_SetDirectionBufferThreshold(button, direction, degrees)
    buffers[button] = buffers[button] or {}
    buffers[button][direction.dirKey] = degrees
end
function SmartNavigation_GetDirectionBufferThreshold(button, direction)
    return buffers[button] and buffers[button][direction.dirKey]
end
function SmartNavigation_MarkFrameIgnored(frame) ignored[frame] = true end
function InCombatLockdown() return false end
function UnitName() return "Lorelae Wintersong", "" end
function issecretvalue() return false end
local pad = true
InputUtil = { IsGamepadUIEnabled = function() return pad end }

local money, repairs = 500, 0
function GetMoney() return money end
function GetRepairAllCost() return repairs, repairs > 0 end
function CanMerchantRepair() return true end
Enum = { ItemQuality = { Uncommon = 2 } }
function GetGuildBankWithdrawMoney() return -1 end
function GetGuildBankMoney() return 150 end
MERCHANT, BUYBACK, REPAIR_ALL_ITEMS, GUILDBANK_REPAIR, GUILDBANK_REPAIR_PERSONAL = "Merchant", "Buyback", "Repair All", "Guild pays", "You pay"
GUILDBANK_REPAIR_INSUFFICIENT_FUNDS, RED_FONT_COLOR = "Too dear", { GetRGB = function() return 1, 0, 0 end }
GameTooltip = newObject("GameTooltip")
local tip = {}
function methods:SetOwner() tip = {} end
function methods:AddLine(text) tip[#tip + 1] = text end
GameTooltip.SetText = function(_, text) tip = { text } end
InputPromptLegends = newObject("Frame")
InputPromptLegends.CreateInputLegend = function() end
GamepadSharedUtility = newObject("Frame")
GamepadSharedUtility.ShowSuspendFooterOnFrame = function() end
UIParent = newObject("Frame")
UIParent:SetSize(1920, 1080)

local wares, sold = {}, {}
C_MerchantFrame = { GetItemInfo = function(id) return wares[id] end }
C_CurrencyInfo = { GetCurrencyInfo = function() return { quantity = 77 } end }
C_Item = { GetItemCount = function(item) return item == "item:1" and 1 or item == 101 and 12 or 0 end, GetItemQualityByID = function() return 3 end }
function GetMerchantItemID(id) return 100 + id end
function GetMerchantItemLink(id) return "ware:" .. id end
function CanAffordMerchantItem(id) return wares[id].afford end
function GetBuybackItemLink(id) return "item:" .. id end
function GetBuybackItemInfo(id)
    local info = sold[id]
    return info.name, "icon", info.price, info.stackCount, -1, true, false
end

local frame = named("MerchantFrame", "Frame", UIParent, false)
frame.selectedTab, frame.page = 1, 1
for _, key in ipairs({ "NineSlice", "PortraitContainer", "TitleContainer", "FrameGlow", "Inset", "TabIndicators", "CloseButton",
    "LeftJumpHint", "RightJumpHint", "FocusJumpHint" }) do
    part(frame, key)
end
part(frame.TabIndicators, "LeftTabButton", "Button")
part(frame.TabIndicators, "RightTabButton", "Button")
frame.TabIndicators:Hide()
for _, name in ipairs({ "MerchantMoneyInset", "MerchantMoneyBg", "MerchantExtraCurrencyInset", "MerchantExtraCurrencyBg", "MerchantBuyBackItem",
    "MerchantMoneyFrame", "BuybackBG" }) do
    named(name, "Frame", frame)
end
named("MerchantPageText", "FontString", frame)
frame._.regions = { BuybackBG, MerchantPageText }
for _, name in ipairs({ "MerchantRepairAllButton", "MerchantRepairItemButton", "MerchantGuildBankRepairButton", "MerchantSellAllJunkButton",
    "MerchantPrevPageButton", "MerchantNextPageButton", "MerchantPageTurnIndicatorLeft", "MerchantPageTurnIndicatorRight",
    "MerchantFrameTab1", "MerchantFrameTab2" }) do
    local button = named(name, "Button", frame)
    button._.regions = { newObject("Texture", button) }
    part(button, "Icon", "Texture")
end
for index = 1, 12 do
    local name = "MerchantItem" .. index
    local item = named(name, "Frame", frame)
    part(item, "SlotTexture", "Texture")
    part(item, "Name", "FontString")
    named(name .. "NameFrame", "Texture", item)
    named(name .. "MoneyFrame", "Frame", item)
    local costs = named(name .. "AltCurrencyFrame", "Frame", item, false)
    for cost = 1, 3 do
        part(named(name .. "AltCurrencyFrameItem" .. cost, "Button", costs, false), "Text", "FontString")
    end
    local button = part(item, "ItemButton", "Button")
    button._.id = 0
    for _, key in ipairs({ "icon", "IconQuestTexture", "Stock", "Count", "IconBorder" }) do
        part(button, key, "Region")
    end
    button._.fields.UpdateTooltip = noop
end

StackSplitFrame = newObject("Frame", UIParent)
function StackSplitFrame:OpenStackSplitFrame(_, owner)
    self:SetPoint("BOTTOMLEFT", owner, "TOPLEFT", 0, 0)
end
function MerchantItemButton_OnEnter() end
function MerchantFrame_UpdateItemQualityBorders() end
function MerchantFrame_UpdateRepairButtons()
    MerchantRepairAllButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMLEFT", 118, 33)
end
function MerchantFrame_Update()
    guard.open = true
    local buying = frame.selectedTab == 1
    local list, start = buying and wares or sold, buying and (frame.page - 1) * 10 or 0
    for index = 1, 12 do
        local item = _G["MerchantItem" .. index]
        local info = (not buying or index <= 10) and list[start + index]
        item:SetShown(not buying or index <= 10)
        if not buying or index <= 10 then
            item.ItemButton:SetShown(info ~= nil and info ~= false)
        end
        if info then
            item.Name:SetText(info.name)
            item.ItemButton.numInStock, item.ItemButton.count = info.numAvailable or -1, info.stackCount
            item.ItemButton._.id = start + index
            item.ItemButton.icon:SetVertexColor(info.barred and 0.9 or 1, info.barred and 0 or 1, info.barred and 0 or 1)
            local costs = info.costs or {}
            _G["MerchantItem" .. index .. "AltCurrencyFrame"]:SetShown(#costs > 0)
            for cost = 1, 3 do
                local token = _G["MerchantItem" .. index .. "AltCurrencyFrameItem" .. cost]
                token:SetShown(costs[cost] ~= nil)
                token.Text:SetText(costs[cost])
            end
        end
    end
    MerchantItem3:SetPoint("TOPLEFT", MerchantItem1, "BOTTOMLEFT", 0, -8)
    local pages = buying and math.ceil(#wares / 10) or 0
    MerchantPageText:SetShown(pages > 1)
    for _, name in ipairs({ "MerchantPageTurnIndicatorLeft", "MerchantPageTurnIndicatorRight" }) do
        _G[name]:SetShown(buying)
    end
    MerchantPrevPageButton:SetEnabled(frame.page > 1)
    MerchantNextPageButton:SetEnabled(frame.page < pages)
    MerchantPrevPageButton:Hide()
    MerchantNextPageButton:Hide()
    MerchantRepairAllButton:SetShown(buying)
    MerchantRepairItemButton:SetShown(buying)
    MerchantGuildBankRepairButton:Hide()
    MerchantSellAllJunkButton:SetShown(buying)
    MerchantFrame_UpdateRepairButtons()
    guard.open = false
end

local any = {}
setmetatable(any, { __index = function(_, key) return type(key) == "string" and key:match("^%u+$") and 1 or any end,
    __call = function() return any end })
local settings = { merchant = "ffxiv", merchantIcons = "wow", merchantScale = 100, money = "coins", itemQuality = false }
local mending = { window = false, shown = false, opened = nil, closed = 0 }
local arted = {}
local handlers, homes, labels, slices, bands, dressed, docked = {}, {}, {}, {}, {}, {}, 0
local art = function(parent) return newObject("Texture", parent) end
local function newLabel(parent)
    local label = newObject("FontString", parent)
    labels[#labels + 1] = label
    return label
end
local function ink(label, color, alpha) label:SetTextColor(color[1], color[2], color[3], alpha) end
local better = nil
local ns = {
    MEDIA = "",
    GearScore = { raises = function(link) return link ~= nil and link == better end },
    hiddenParent = newObject("Frame"),
    text = function(text, ...)
        local values = { ... }
        return (text:gsub("%%(%d)", function(index) return tostring(values[tonumber(index)]) end))
    end,
    setting = function(key) return settings[key] end,
    park = function(object, parent)
        homes[object] = object:GetParent()
        object:SetParent(parent)
    end,
    on = function(event, fn)
        handlers[event] = handlers[event] or {}
        table.insert(handlers[event], fn)
    end,
    watchFonts = noop,
    Journal = { ART = "", ATLAS_W = 1, ATLAS_H = 1, PARTS = { gil = { 0, 1, 0, 1 } } },
    CrossbarView = { MASK = "" },
    Layout = { scale = function(prefix) return settings[prefix .. "Scale"] / 100 end, align = noop, pixels = function() return 1 end },
    Money = { signed = function(copper) return copper .. " signed" end, text = function(copper) return copper .. " coins" end,
        count = function(copper) return tostring(copper) end },
    SlotCursor = { dockBeside = function() docked = docked + 1 end },
    Repairs = { wanted = function() return mending.window end, shown = function() return mending.shown end,
        open = function(skin) mending.opened, mending.shown = skin, true end,
        close = function()
            if mending.shown then
                mending.shown, mending.closed = false, mending.closed + 1
            end
        end },
    ItemSlot = { newArrow = function(button) return newObject("Texture", button) end, hideGameArt = noop, newRowIcon = function(_, icon) return { icon = icon } end, placeRowIcon = noop,
        paintRowIcon = function(art, texture) art.icon:SetTexture(texture) end, parkKeys = noop, dressTool = function(button) dressed[button] = true end,
        qualityColor = function(quality) return settings.itemQuality and quality > 1 and { 0, 0, 1 } or nil end },
    Window = setmetatable({ CLOSE = 28, GOLD_BAND = {}, label = newLabel, text = function(parent, _, _, color)
        local label = newLabel(parent)
        ink(label, color)
        return label
    end, ink = ink, font = noop, close = art, line = function() return {} end, layoutLine = noop,
        showSlices = function(slice, shown) slices[slice] = shown end,
        band = function(button)
            bands[button] = {}
            return bands[button]
        end,
        showBand = function(band, shown) band.shown = shown end,
        setTool = function(texture, name) arted[texture] = name end,
        write = function(label, _, _, text) label:SetText(text) end }, { __index = any }),
    MenuView = { PARTS = { tab = {}, drop = { arrow = {} } }, draw = setmetatable({ setGlyph = function(_, _, height) return height end,
        image = art }, { __index = any }) },
}
for _, name in ipairs({ "GameWindow.lua", "Shop.lua" }) do
    assert(loadfile(dir .. "/" .. name))("XIVForever", ns)
end
local shop = ns.Shop

local function fire(event)
    for _, fn in ipairs(handlers[event] or {}) do
        fn()
    end
end

local function turn(key, value)
    guard.open = true
    frame[key] = value
    guard.open = false
    MerchantFrame_Update()
end

local function byText(text)
    for _, label in ipairs(labels) do
        if label:GetText() == text and label:IsVisible() then
            return label
        end
    end
    return nil
end

local function onRow(index)
    local found = {}
    for _, label in ipairs(labels) do
        if label:GetParent() == _G["MerchantItem" .. index].ItemButton then
            found[#found + 1] = label
        end
    end
    return { name = found[1], count = found[2], price = found[3], bag = found[4] }
end

settings.merchant = "game"
fire("PLAYER_LOGIN")
eq("set to Default, the game's window stays", frame.NineSlice:GetAlpha(), 1)
settings.merchant = "ffxiv"

guard.open = false
fire("PLAYER_LOGIN")
eq("the game's art goes", frame.NineSlice:GetAlpha(), 0)
eq("the page text is kept", MerchantPageText:GetAlpha(), 1)
eq("the undo slot goes", MerchantBuyBackItem:GetParent(), ns.hiddenParent)

for index = 1, 13 do
    wares[index] = { name = "Ware " .. index, price = 10 * index, stackCount = index == 2 and 5 or 1, numAvailable = -1, afford = true }
end
wares[1].numAvailable = 3
wares[3].afford = false
wares[4].numAvailable = 0
wares[5].hasExtendedCost, wares[5].price, wares[5].costs = true, 0, { "15", "4" }
wares[6].currencyID = 9
wares[7].barred = true
frame:Show()
MerchantFrame_Update()

local one = onRow(1)
eq("a limited item shows how many are left", one.name:GetText(), "Ware 1 (3)")
eq("the bag column counts what you carry", one.bag:GetText(), 12)
eq("a currency counts what you hold", onRow(6).bag:GetText(), 77)
eq("the stack size", onRow(2).count:GetText(), 5)
eq("the price", one.price:GetText(), "10 signed")
eq("a price you can pay", one.price._.color[2], shop.TEXT[2])
eq("a price you can't", onRow(3).price._.color[2], shop.SHORT[2])
eq("a sold-out row is dim", onRow(4).name._.fade, shop.ROW.sold)
eq("an icon you can't use stays readable", MerchantItem7.ItemButton.icon._.tint[2], shop.BARRED * 0.9)
eq("and the others keep their color", MerchantItem1.ItemButton.icon._.tint[2], 1)
eq("only tokens, no price", onRow(5).price:GetText(), "")
eq("the last token ends the price column", MerchantItem5AltCurrencyFrameItem2._.points.RIGHT.x, shop.ROW.price + shop.ROW.wide)
eq("the first token sits left of it", MerchantItem5AltCurrencyFrameItem1._.points.RIGHT.x,
    shop.ROW.price + shop.ROW.wide - MerchantItem5AltCurrencyFrameItem2:GetWidth() - shop.COST.between)
eq("the heading moves with the column", byText("Price")._.points.CENTER.x, shop.HEADS[3][2] + shop.ROW.wide)
eq("the cursor skips the tokens", ignored[MerchantItem5AltCurrencyFrameItem1], true)

for index = 1, 12 do
    local at = _G["MerchantItem" .. index]._.points
    eq("row " .. index .. " sits in one column", at.TOPLEFT.x, shop.LIST.x)
    eq("row " .. index .. " follows the last", at.TOPLEFT.y, -(shop.LIST.y + (index - 1) * shop.LIST.pitch))
end

local first, tenth = MerchantItem1.ItemButton, MerchantItem10.ItemButton
eq("up from the top stays", jumps[first].UP, true)
eq("down goes to the next row", jumps[first].DOWN, MerchantItem2.ItemButton)
eq("down from the last row reaches the buttons", jumps[tenth].DOWN, MerchantRepairAllButton)
eq("and back up", jumps[MerchantSellAllJunkButton].UP, tenth)
eq("the hidden guild button is skipped", jumps[MerchantRepairItemButton].RIGHT, MerchantSellAllJunkButton)
eq("left and right are free to turn the page", jumps[first].LEFT, nil)
eq("and don't wander to the buttons", buffers[tenth].LEFT, 0)

eq("two pages show the keys", MerchantPageTurnIndicatorRight:IsShown(), true)
eq("no page before the first", MerchantPageTurnIndicatorLeft:GetAlpha(), shop.PAGE.off)
eq("a page after it", MerchantPageTurnIndicatorRight:GetAlpha(), 1)
local foot = MerchantRepairAllButton._.points
check("the game's own place for the button is dropped", foot.TOPLEFT and not foot.BOTTOMRIGHT)
eq("nothing to repair, no cost", byText("0 signed"), nil)
eq("the icons are framed", dressed[MerchantRepairAllButton] and dressed[MerchantSellAllJunkButton], true)
eq("the game's size for them is dropped", MerchantRepairAllButton:GetWidth(), shop.TOOLS.size)
eq("the second icon follows the first", MerchantRepairItemButton._.points.TOPLEFT.x, shop.TOOLS.x + shop.TOOLS.size + shop.TOOLS.gap)
eq("selling junk keeps to the right", MerchantSellAllJunkButton._.points.TOPLEFT.x, shop.TOOLS.junk)
run(MerchantRepairAllButton, "OnEnter")
eq("an icon with nothing to repair still has a name", table.concat(tip, "|"), "Repair All")

turn("page", 2)
eq("the second page", onRow(3).name:GetText(), "Ware 13")
eq("its last row reaches the buttons", jumps[MerchantItem3.ItemButton].DOWN, MerchantRepairAllButton)
eq("no page after the last", MerchantPageTurnIndicatorRight:GetAlpha(), shop.PAGE.off)

repairs = 200
fire("UPDATE_INVENTORY_DURABILITY")
check("the repair cost shows", byText("200 signed"))
tip = { "the game's" }
run(MerchantRepairAllButton, "OnEnter")
eq("in coins the game's own tooltip stays", table.concat(tip, "|"), "the game's")
settings.money = "gil"
run(MerchantRepairAllButton, "OnEnter")
eq("in gil it's written again", table.concat(tip, "|"), "Repair All|200 coins")
run(MerchantGuildBankRepairButton, "OnEnter")
eq("the guild's share and yours", table.concat(tip, "|"), "Repair All|200 coins|Guild pays|150 coins|You pay|50 coins")
money = 20
run(MerchantGuildBankRepairButton, "OnEnter")
eq("too little for your share", table.concat(tip, "|"), "Repair All|200 coins|Guild pays|150 coins|Too dear")
settings.money, money = "coins", 500
MerchantFrame_UpdateRepairButtons()
check("the buttons stay put when only they change", not MerchantRepairAllButton._.points.BOTTOMRIGHT)
local before = MerchantRepairAllButton._.points.TOPLEFT.x
MerchantGuildBankRepairButton:Show()
MerchantFrame_UpdateRepairButtons()
eq("the guild's icon joins the row", MerchantGuildBankRepairButton._.points.TOPLEFT.x, before + 2 * (shop.TOOLS.size + shop.TOOLS.gap))
eq("and the cost moves over", byText("200 signed")._.points.LEFT.x, before + 3 * (shop.TOOLS.size + shop.TOOLS.gap))

guard.open = true
StackSplitFrame.owner = first
guard.open = false
StackSplitFrame:OpenStackSplitFrame(5, first)
eq("how many is asked under the row", StackSplitFrame._.points.TOP.to, first)
eq("and nowhere else", StackSplitFrame._.points.BOTTOMLEFT, nil)
run(first, "OnEnter")
eq("the band follows the cursor", bands[first].shown, true)
run(first, "OnHide")
eq("and goes with the row", bands[first].shown, false)
MerchantItemButton_OnEnter(first)
first:UpdateTooltip()
eq("the tooltip is docked each time the game places it", docked, 2)

settings.itemQuality = true
shop.apply()
eq("names in the quality color", onRow(1).name._.color[3], 1)
settings.itemQuality = false

local empty = byText("There are no items to display.")
eq("a full list has no note", empty, nil)
turn("selectedTab", 2)
check("an empty list says so", byText("There are no items to display."))
eq("no cost while buying back", byText("200 signed"), nil)
eq("no page keys while buying back", MerchantPageTurnIndicatorRight:IsShown(), false)
sold[1] = { name = "Old Boots", price = 900, stackCount = 1, numAvailable = 0 }
MerchantFrame_Update()
eq("something sold", onRow(1).name:GetText(), "Old Boots")
eq("and it is not sold out", onRow(1).name._.fade, 1)
eq("too dear to buy back", onRow(1).price._.color[2], shop.SHORT[2])
money = 1000
fire("PLAYER_MONEY")
eq("until you have the money", onRow(1).price._.color[2], shop.TEXT[2])
check("the purse follows", byText("1000 coins"))
eq("down from the only row stays", jumps[first].DOWN, true)

settings.money = "gil"
shop.apply()
check("the purse in gil", byText("1000"))
eq("gil prices end where XIV's do", onRow(1).price._.points.RIGHT.x, shop.ROW.price)
eq("and so does the heading", byText("Price")._.points.CENTER.x, shop.HEADS[3][2])

settings.money = "coins"
turn("selectedTab", 1)
turn("page", 1)
eq("the icons are the game's own", MerchantRepairAllButton.Icon._.atlas .. "|" .. MerchantSellAllJunkButton.Icon._.atlas, shop.ART.all .. "|" .. shop.ART.junk)
eq("and none of XIV's", next(arted), nil)
settings.merchantIcons = "xiv"
shop.apply()
eq("each icon is XIV's when chosen", arted[MerchantRepairAllButton.Icon] .. arted[MerchantRepairItemButton.Icon]
    .. arted[MerchantGuildBankRepairButton.Icon] .. arted[MerchantSellAllJunkButton.Icon], "alloneguildjunk")
mending.window = true
shop.apply()
local opener = jumps[tenth].DOWN
eq("one wrench stands in for the game's two", MerchantRepairAllButton:IsShown() or MerchantRepairItemButton:IsShown(), false)
check("and it is ours", opener:IsShown() and arted[opener.Icon] == "all")
eq("where the first one was", opener._.points.TOPLEFT.x, shop.TOOLS.x)
eq("the cost follows it", byText("200 signed")._.points.LEFT.x, shop.TOOLS.x + shop.TOOLS.size + shop.TOOLS.gap)
opener._.scripts.OnEnter[1](opener)
eq("it says what it opens", table.concat(tip, "|"), "Repairs|200 coins")
opener._.scripts.OnClick[1](opener)
eq("and opens it", mending.shown, true)
turn("selectedTab", 2)
eq("the other tab closes it", mending.closed, 1)
eq("and has no wrench", opener:IsShown(), false)
turn("selectedTab", 1)
mending.shown = true
run(frame, "OnHide")
eq("so does closing the shop", mending.closed, 2)
mending.window = false
shop.apply()
eq("the icons come back", MerchantRepairAllButton:IsShown() and MerchantRepairItemButton:IsShown() and not opener:IsShown(), true)

eq("nothing is written on the game's frames", table.concat(guard.hits, ", "), "")
if failed then
    os.exit(1)
end
print("shop: ok")
