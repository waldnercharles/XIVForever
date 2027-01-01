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

local fields = {}

local function assign(target, key, value)
    if fields[target] then
        fields[target][key] = value
    else
        rawset(target, key, value)
    end
end

local function newObject(kind, parent)
    local o = { _ = { kind = kind, parent = parent, shown = true, alpha = 1, scale = 1, level = 1, mouse = true, points = {},
        scripts = {}, width = 0, height = 0 } }
    fields[o] = {}
    return setmetatable(o, {
        __index = function(_, key)
            if fields[o][key] ~= nil then
                return fields[o][key]
            end
            if methods[key] then
                return methods[key]
            end
            return type(key) == "string" and key:match("^%u%l+%u") and noop or nil
        end,
        __newindex = function(t, key, value)
            if not guard.open then
                guard.hits[#guard.hits + 1] = tostring(key)
            end
            assign(t, key, value)
        end,
    })
end

local function region(self) return newObject("Region", self) end

function methods:Show() self._.shown = true end
function methods:Hide() self._.shown = false end
function methods:IsVisible() return self._.shown end
function methods:IsShown() return self._.shown end
function methods:IsEnabled() return true end
function methods:SetShown(shown) self._.shown = shown and true or false end
local function number(value)
    assert(type(value) == "number", "expected a number, got " .. type(value))
    return value
end

function methods:SetAlpha(alpha) self._.alpha = number(alpha) end
function methods:GetAlpha() return self._.alpha end
function methods:SetScale(scale) self._.scale = number(scale) end
function methods:GetScale() return self._.scale end
function methods:SetFrameLevel(level) self._.level = level end
function methods:GetFrameLevel() return self._.level end
function methods:GetParent() return self._.parent end
function methods:EnableMouse(on) self._.mouse = on end
function methods:SetSize(w, h) self._.width, self._.height = number(w), number(h) end
function methods:SetWidth(w) self._.width = number(w) end
function methods:SetHeight(h) self._.height = number(h) end
function methods:GetWidth() return self._.width end
function methods:GetHeight() return self._.height end
function methods:GetRegions() end
function methods:SetText(text) self._.text = text end
function methods:GetText() return self._.text end
function methods:ClearAllPoints() self._.points = {} end
function methods:SetPoint(point, to, toPoint, x, y) self._.points[point] = { to = to, toPoint = toPoint, x = x, y = y } end
function methods:GetPoint()
    local name, at = next(self._.points)
    return name, at.to, at.toPoint, at.x, at.y
end
function methods:GetNumPoints() return next(self._.points) and 1 or 0 end
function methods:GetCenter()
    local _, _, _, x, y = self:GetPoint()
    return x, y
end
function methods:GetEffectiveScale() return 1 end
function methods:GetStringWidth() return 8 * #tostring(self._.text or "") end
function methods:GetLeft() return self._.left or 0 end
function methods:GetTop() return self._.top or 0 end
function methods:GetRight() return self:GetLeft() + (self._.width or 0) end
function methods:GetBottom() return self:GetTop() - (self._.height or 0) end
function methods:SetAttribute(key, value) self._[key] = value end
function methods:GetFontString() return self.Text end
function methods:SetScript(name, fn) self._.scripts[name] = fn end
function methods:HookScript(name, fn)
    local before = self._.scripts[name]
    self._.scripts[name] = function(...)
        if before then
            before(...)
        end
        fn(...)
    end
end
methods.CreateTexture, methods.CreateMaskTexture, methods.CreateFontString = region, region, region
methods.CreateAnimationGroup, methods.CreateAnimation = region, region
methods.Play, methods.Stop = noop, noop
function methods:SetVertexColor(r, g, b) self._.tint = ("%.2f %.2f %.2f"):format(r, g, b) end
function methods:SetTexture(file) self._.file = file end
methods.GetNormalTexture, methods.GetPushedTexture = region, region
methods.GetHighlightTexture, methods.GetDisabledTexture = region, region

local function game(kind, parent, keys)
    local frame = newObject(kind, parent)
    for _, key in ipairs(keys or {}) do
        assign(frame, key, newObject("Region", frame))
    end
    return frame
end

local made, named = {}, {}
function CreateFrame(kind, name, parent)
    local frame = newObject(kind, parent)
    made[#made + 1] = frame
    if name then
        named[name] = frame
    end
    return setmetatable(frame, { __index = getmetatable(frame).__index })
end
function CreateFont() return newObject("Font") end
InputPromptLegends = { CreateInputLegend = function() end }
GamepadSharedUtility = { ShowSuspendFooterOnFrame = function() end }

function hooksecurefunc(target, name, fn)
    if type(target) == "string" then
        target, name, fn = _G, target, name
    end
    local before = target[name] or noop
    assign(target, name, function(...)
        before(...)
        fn(...)
    end)
end

UIParent = newObject("Frame")
UIParent:SetSize(1920, 1080)
Enum = { ItemQuality = { Poor = 0, Uncommon = 2 }, TooltipDataLineType = { SellPrice = 11 },
    ItemClass = { Consumable = 0, Container = 1, Weapon = 2, Gem = 3, Armor = 4, Reagent = 5, Projectile = 6, Tradegoods = 7,
        ItemEnhancement = 8, Recipe = 9, Quiver = 11, Questitem = 12, Key = 13, Miscellaneous = 15 }, BagIndex = { ReagentBag = 5, CharacterBankTab_1 = 6 }, BankType = { Character = 0, Account = 2 } }
KEYRING_CONTAINER, BACKPACK_CONTAINER, NUM_TOTAL_EQUIPPED_BAG_SLOTS = -1, 0, 5
CONTEXT_ACTION_LABEL_COLLAPSE, CONTEXT_ACTION_LABEL_EXPAND, CONTEXT_ACTION_LABEL_MANAGE_BAG = "Collapse", "Expand", "Manage"
BANK, EMPTY, DEPOSIT, WITHDRAW = "Bank", "Empty", "Deposit", "Withdraw"
BAG_FILTER_EQUIPMENT, BAG_FILTER_CONSUMABLES, BAG_FILTER_QUEST_ITEMS, BAG_FILTER_JUNK = "Equipment", "Consumables", "Quest", "Junk"
ACTION_LABEL_SELECT, FRAME_ACTION_BACK, FRAME_ACTION_CLOSE = "Select", "Back", "Close"
SEARCH, SETTINGS, GAMEPAD_FACE_TOP = "Search", "Settings", "PAD4"
ContainerFrameItemButton_CalculateItemTooltipAnchors = noop
function tAppendAll(list, more)
    for _, value in ipairs(more) do
        list[#list + 1] = value
    end
    return list
end
SMART_NAV_INPUT_DIRECTION = { UP = "UP", DOWN = "DOWN", LEFT = "LEFT", RIGHT = "RIGHT" }
wipe = function(t) for key in pairs(t) do t[key] = nil end return t end
GetMoney = function() return 12345 end

local hand, moved = false, {}
local function moves(name)
    return function(slot) moved[#moved + 1] = name .. (slot and ":" .. slot or "") end
end
CursorHasItem = function() return hand end
PutItemInBackpack, PutItemInBag, PutKeyInKeyRing = moves("backpack"), moves("bag"), moves("keys")
PickupBagFromSlot = moves("pick")
GetInventoryItemTexture = function(_, slot) return "icon" .. slot end
ColorManager = { GetColorDataForBagItemQuality = function(quality) return { r = quality / 10, g = 0, b = 0 } end }
local fresh = {}
C_NewItems = { IsNewItem = function(bag, id) return fresh[bag .. ":" .. id] == true end }

local bound = nil
function SetOverrideBindingClick(owner, _, key, name, button) bound = { owner = owner, key = key, name = name, button = button } end
function ClearOverrideBindings(owner) bound = bound and bound.owner ~= owner and bound or nil end

local fight, keyring, style = false, false, true
InCombatLockdown = function() return fight end
GetCVarBool = function() return keyring end
InputUtil = { IsGamepadUIEnabled = function() return style end }
C_Timer = { After = function(_, fn) fn() end }
C_AddOns = { IsAddOnLoaded = function() return false end }

local jumps, reach, ignored, start = {}, {}, {}, nil
local function put(store)
    return function(frame, direction, value)
        assert(not fight, "cursor hints change only outside a fight")
        store[frame] = store[frame] or {}
        store[frame][direction] = value
    end
end
SmartNavigation_AddJumpNavigationOverride = put(jumps)
local aim = put(reach)
SmartNavigation_SetDirectionBufferThreshold = function(frame, direction, degrees) aim(frame, direction, math.rad(degrees)) end
SmartNavigation_ClearDirectionBufferThresholdInDirection = put(reach)
SmartNavigation_GetDirectionBufferThreshold = function(frame, direction) return reach[frame] and reach[frame][direction] end
SmartNavigation_MarkFrameIgnored = function(frame) ignored[frame] = true end
SmartNavigation = { RefreshButtonGroups = noop, SetGridHeightCompensation = noop }
local grid = nil
function SmartNavigation:SetUseGridNavigation(_, on) grid = on end
function SmartNavigation:SetTargetButtonForFrame(_, button) start = button end
function SmartNavigation:SelectButton(button) self.currentButton = button end

EventRegistry = { fns = {} }
function EventRegistry:RegisterCallback(event, fn, owner)
    self.fns[event] = function(...) fn(owner, ...) end
end
ContainerFrameSettingsManager = { GetTokenTrackerIfShown = noop }
UpdateContainerFrameAnchors = noop

local sizes = { [-1] = 0, [0] = 16, [1] = 12, [2] = 6, [3] = 0, [4] = 0, [5] = 0, [6] = 24, [7] = 10 }
local goods, classes = {}, {}
local function give(bag, id, item, count, quality)
    goods[bag .. ":" .. id] = item and { itemID = item, itemName = "item " .. item, stackCount = count or 1, quality = quality or id }
end
for bag = 0, 2 do
    for id = 1, sizes[bag] do
        give(bag, id, 1000 + bag * 100 + id)
    end
end
C_Container = {
    GetContainerNumSlots = function(bag) return sizes[bag] end,
    GetContainerNumFreeSlots = function(bag) return math.floor(sizes[bag] / 2), bag == 2 and 1 or 0 end,
    GetContainerItemQuestInfo = function(bag, id) return { isQuestItem = bag == 0 and id == 2 } end,
    GetContainerItemInfo = function(bag, id) return goods[bag .. ":" .. id] end,
}
C_Item = {
    GetItemInfoInstant = function(id) return id, "", "", "", 1, classes[id] or 15 end,
    GetItemMaxStackSizeByID = function(id) return classes[id] == 7 and 20 or 1 end,
    GetItemClassInfo = function(class) return "class " .. class end,
}
C_Bank = {
    FetchPurchasedBankTabData = function() return { { ID = 6 }, { ID = 7 } } end,
    FetchNextPurchasableBankTabData = function() return { tabCost = 1000, canAfford = true } end,
    DoesBankTypeSupportMoneyTransfer = function() return false end,
}

local any = {}
setmetatable(any, { __index = function(_, key) return type(key) == "string" and key:match("^%u+$") and 28 or any end,
    __call = function() return any end })
local settings = { bags = "ffxiv", bagsLayout = "all", bank = "ffxiv", bagsScale = 100, bankScale = 100,
    itemQuality = false, itemQuest = false, itemNew = false }
local login, events, labels, symbols = {}, {}, {}, {}
local footers = {}
local claims, blockedSounds = {}, 0
local better = nil
local ns = {
    MEDIA = "",
    GearScore = { raises = function(link) return link ~= nil and link == better end },
    Journal = { PARTS = { upgrade = { 0, 48, 0, 51 } }, TEXEL = 0.5, ART = "journal", coords = noop },
    text = function(text) return text end,
    setting = function(key) return settings[key] end,
    on = function(event, fn)
        if event == "PLAYER_LOGIN" then
            login[#login + 1] = fn
        end
        events[event] = events[event] or {}
        table.insert(events[event], fn)
    end,
    park = noop,
    watchFonts = noop,
    Appearance = { face = noop, soften = function(color) return color[1], color[2], color[3] end },
    Layout = { scale = function() return 1 end, anchor = noop, align = noop, pixels = function() return 1 end },
    CrossbarView = { FRAME = { file = "", w = 1, h = 1, empty = { 0, 1, 0, 1 }, frame = { 0, 1, 0, 1 }, glow = { 0, 1, 0, 1 }, flash = { 0, 1, 0, 1 } },
        TEXTURES = "", MASK = "" },
    GlowText = { new = function() return { fs = newObject("FontString") } end, paint = noop, layer = noop, justify = noop,
        show = function(text, shown) text.fs:SetShown(shown) end,
        set = function(text, value)
            text.fs:SetText(value)
            footers[#footers + 1] = value
        end },
    Money = { text = tostring, signed = tostring },
    Binds = { BAGS_SETTINGS = "bags-settings", inFight = false, claim = function(name, keys, combat, calm, command, force)
            claims[name] = { keys = keys, combat = combat, calm = calm, command = command, force = force }
        end, release = function(name) claims[name] = nil end },
    Pad = { allVariants = function(key) return { key, "SHIFT-" .. key } end },
    Sounds = { blocked = function() blockedSounds = blockedSounds + 1 end },
    Window = setmetatable({ CLOSE = 28, child = function(kind, parent)
            return CreateFrame(kind, nil, parent)
        end, label = function(parent)
            local label = newObject("FontString", parent)
            labels[#labels + 1] = label
            return label
        end, newTag = function(parent)
            local tag = { frame = CreateFrame("Frame", nil, parent) }
            tag.label = newObject("FontString", tag.frame)
            labels[#labels + 1] = tag.label
            return tag
        end, showTag = function(tag, text)
            tag.label:SetText(text)
            tag.frame:Show()
        end, symbol = function() return newObject("Texture") end,
        setSymbol = function(_, name) symbols[1] = name end,
        TILE = 48, ICON = 40, FIELD_PAD = 4, FIELD_CAP = 10, FONT = "AxisRegular.ttf", item = function() return newObject("Texture") end,
        field = function() return { newObject("Texture") } end,
        icon = function() return newObject("Texture") end, close = function() return newObject("Texture") end }, { __index = any }),
    MenuView = { PARTS = { tab = {} }, draw = setmetatable({ setGlyph = function() return 20 end,
        makeGlyph = function() return { width = 20 } end }, { __index = any }) },
}

local FACE = { "NineSlice", "Bg", "PortraitContainer", "TitleContainer", "CountContainer", "MoneyFrame", "FrameGlow", "CloseButton",
    "SearchBoxIcon", "PortraitButton" }
local SLOT = { "icon", "Count", "searchOverlay", "ItemContextOverlay", "IconQuestTexture", "Cooldown" }
local JUMPS = { "LeftJumpHint", "RightJumpHint", "FocusJumpHint" }
tAppendAll(FACE, JUMPS)
local FIELD = { "Left", "Middle", "Right", "Instructions", "searchIcon" }

local bags = game("Frame", UIParent, FACE)
ContainerFrameCombinedBags = bags
assign(bags.PortraitButton, "Highlight", newObject("Region"))
local buttons = {}
for bag = 0, 2 do
    buttons[bag] = {}
    for id = 1, sizes[bag] do
        local button = game("ItemButton", bags, SLOT)
        assign(button, "hasItem", true)
        assign(button, "GetBagID", function() return bag end)
        assign(button, "GetID", function() return id end)
        buttons[bag][id] = button
    end
end
bags.FocusGamepad, bags.UnfocusGamepad = noop, noop
local cogOpen = false
assign(bags.PortraitButton, "IsMenuOpen", function() return cogOpen end)
assign(bags.PortraitButton, "OnMenuClosed", noop)
MerchantFrame = game("Frame")
MerchantFrame:Hide()
local function legend(...)
    local made = game("Frame", bags)
    made.promptContainerFrame = newObject("Frame", made)
    made.promptFramesAddOrder, made.promptFrames = {}, {}
    made.ApplyDefaultPromptPositioning = noop
    for index, entry in ipairs({ ... }) do
        local label = newObject("Frame")
        assign(label, "FontString", newObject("FontString"))
        label.FontString:SetText(entry[2])
        made.promptFramesAddOrder[index] = entry[2]
        made.promptFrames[entry[2]] = { IsShown = function() return true end, ControlDescText = label,
            InputIcons = { { mappedButtonKey = entry[1] } } }
    end
    return made
end
bags.gamepadFooter = { inputLegend = legend({ "PAD1", "Use" }, { "PAD2", "Close" }) }
bags.ContainerFrameBagItemSearchBoxFooterinputLegend = legend({ "PAD1", "Search" }, { "PAD2", "Back" })
function bags.EnumerateValidItems()
    local list = {}
    for bag = 0, 2 do
        for id = 1, sizes[bag] do
            list[#list + 1] = buttons[bag][id]
        end
    end
    return ipairs(list)
end
for _, name in ipairs({ "UpdateItemLayout", "UpdateItems", "SetSearchBoxPoint", "UpdateCurrencyFrames" }) do
    bags[name] = noop
end
BagItemAutoSortButton = game("Button", bags)
BagItemAutoSortButton:Hide()
function bags.UpdateSearchBox()
    guard.open = true
    BagItemAutoSortButton:SetShown(not style)
    BagItemAutoSortButton:SetPoint("TOPRIGHT", bags, "TOPRIGHT", -9, -34)
    guard.open = false
end

GamepadBagBar = game("Frame")
GamepadBagBar.BagButtonArray = {}
for index = 1, 7 do
    local tab = game("Button", GamepadBagBar, SLOT)
    assign(tab, "GetID", function() return 30 + index end)
    GamepadBagBar.BagButtonArray[index] = tab
end
function GamepadBagBar:GetBagButton(bag)
    return self.BagButtonArray[bag == -1 and 7 or bag + 1]
end

local function pool(make)
    local list = {}
    return { list = list, EnumerateActive = function()
        local active = {}
        for _, frame in ipairs(list) do
            active[frame] = true
        end
        return pairs(active)
    end, fill = function(count)
        local was = guard.open
        guard.open = true
        for index = #list, count + 1, -1 do
            list[index] = nil
        end
        for index = #list + 1, count do
            list[index] = make(index)
        end
        guard.open = was
    end }
end

BankFrame = game("Frame", UIParent, tAppendAll({ "NineSlice", "PortraitContainer", "TitleContainer", "FrameGlow", "CloseButton" }, JUMPS))
BankFrame.BankItemSearchBox = game("EditBox", BankFrame, FIELD)
BankPanel = game("Frame", BankFrame, { "NineSlice", "EdgeShadows", "MoneyDisplay", "MoneyFrame", "AutoSortButton" })
BankPanel.PurchaseButton = game("Button", BankPanel, FIELD)
for _, name in ipairs({ "Border", "MoneyDisplay" }) do
    assign(BankPanel.MoneyFrame, name, newObject("Frame"))
end
for _, name in ipairs({ "DepositButton", "WithdrawButton" }) do
    assign(BankPanel.MoneyFrame, name, game("Button", BankPanel.MoneyFrame, FIELD))
    BankPanel.MoneyFrame[name]:Hide()
end
for _, button in ipairs({ BankPanel.PurchaseButton, BankPanel.MoneyFrame.DepositButton, BankPanel.MoneyFrame.WithdrawButton }) do
    assign(button, "Text", newObject("FontString", button))
end
BankPanel.GetActiveBankType = function() return 0 end
BankPanel.currentPage = 1
BankFrame.bankPageTabPool = pool(function(index)
    local tab = game("Frame", BankFrame)
    tab.bankType, tab.pageNumber = 0, index
    return tab
end)
BankFrame.itemButtonBagPool = pool(function(index)
    local button = game("ItemButton", BankFrame, SLOT)
    button.bagSlotID = index + 1
    button.GetBagAndSlot = function() return -4, index + 1 end
    return button
end)
BankFrame.itemButtonBagPool.fill(7)
local stored = {}
for bag = 7, 6, -1 do
    for id = sizes[bag], 1, -1 do
        local button = game("ItemButton", BankPanel, SLOT)
        button.GetBankTabID = function() return bag end
        button.GetContainerSlotID = function() return id end
        button.Refresh = noop
        stored[button] = true
        stored[bag .. ":" .. id] = button
    end
end
function BankPanel:EnumerateValidItems()
    local list = {}
    for button in pairs(stored) do
        if type(button) == "table" then
            list[button] = true
        end
    end
    return pairs(list)
end
for _, name in ipairs({ "RefreshPageTabs", "RefreshBagButtons" }) do
    BankFrame[name] = noop
end
for _, name in ipairs({ "GenerateItemSlotsForSelectedTab", "ToggleButtonGlowForItemsOfBankBag", "Clean" }) do
    BankPanel[name] = noop
end
BankPanel.MoneyDisplay.Refresh = noop

for _, name in ipairs({ "ItemSlot.lua", "Field.lua", "GameWindow.lua", "ItemGroups.lua", "SlotCursor.lua", "Inventory.lua",
    "Bank.lua" }) do
    assert(loadfile(dir .. "/" .. name))("XIVForever", ns)
end
local S, G, inventory = ns.ItemSlot, ns.GameWindow, ns.Inventory

guard.open = false
for _, fn in ipairs(login) do
    fn()
end

local function cell(button, L)
    local at = button._.points.TOPLEFT
    local column = (at.x - S.ICON_X - L.margin) / S.PITCH
    if column >= S.BLOCK then
        column = column - L.gap / S.PITCH
    end
    local row = (-at.y - S.ICON_Y - L.top) / S.PITCH
    return ("%.2f:%.2f"):format(column, row)
end

local function bagsAt(name, button, want)
    eq(name, cell(button, inventory.LAYOUTS[settings.bagsLayout]), want)
end

bags:UpdateItemLayout()
bags:UpdateItems()
bagsAt("the first slot opens the grid", buttons[0][1], "0.00:0.00")
bagsAt("the sixth slot starts the second block", buttons[0][6], "5.00:0.00")
bagsAt("the second bag follows the first", buttons[1][1], "6.00:1.00")
eq("a bag for one kind of item has its symbol", table.concat(symbols, " "), "arrows")
eq("only worn bags count", footers[#footers], "17/34")
eq("LB and RB tabs lead down into their bag", jumps[GamepadBagBar.BagButtonArray[2]].DOWN, buttons[1][1])
check("the cursor skips the close button", ignored[bags.CloseButton])
check("the cursor skips the tabs", ignored[GamepadBagBar.BagButtonArray[1]])

eq("ten slots across are as wide as XIV's", bags._.width, 504)

local function ring(button)
    return S.skins[button].ring:IsShown() and S.skins[button].ring._.tint
end
eq("no ring unless asked for", ring(buttons[0][3]), false)
settings.itemQuality = true
inventory.apply()
eq("a rare item has its color", ring(buttons[0][3]), "0.30 0.00 0.00")
eq("a common item has none", ring(buttons[0][1]), false)
settings.itemQuest = true
inventory.apply()
eq("the quest ring wins", ring(buttons[0][2]), "1.00 0.79 0.20")
settings.itemQuality, settings.itemQuest = false, false
fresh["0:4"] = true
inventory.apply()
eq("no glow unless asked for", S.skins[buttons[0][4]].fresh:IsShown(), false)
settings.itemNew = true
inventory.apply()
eq("a new item glows", S.skins[buttons[0][4]].fresh:IsShown(), true)
eq("an old item doesn't", S.skins[buttons[0][5]].fresh:IsShown(), false)
fresh["0:4"] = nil
buttons[0][4]._.scripts.OnEnter(buttons[0][4])
eq("looking at it ends the glow", S.skins[buttons[0][4]].fresh:IsShown(), false)
settings.itemNew = false

guard.open = true
GamepadBagBar.BagButtonArray[1].isCollapsed = true
guard.open = false
bags:UpdateItemLayout()
bagsAt("a folded bag gives its room to the next", buttons[1][1], "0.00:0.00")
guard.open = true
GamepadBagBar.BagButtonArray[1].isCollapsed = false
guard.open = false

style = false
inventory.apply()
eq("without tabs the grid starts higher", cell(buttons[0][1], inventory.LAYOUTS.plain), "0.00:0.00")
bags:UpdateSearchBox()
local sorter = BagItemAutoSortButton._.points
check("the sort button sits left of the gear", not sorter.TOPRIGHT and sorter.CENTER.x == -G.ROUND.x - G.ROUND.pitch)
style = true
inventory.apply()

settings.bagsLayout = "two"
inventory.apply()
bagsAt("the second bag has the right half", buttons[1][1], "5.00:0.00")
eq("the first page shows", buttons[0][1]._.alpha, 1)
eq("the second page hides", buttons[2][1]._.alpha, 0)
eq("a hidden slot takes no mouse", buttons[2][1]._.mouse, false)
inventory.turn(2)
eq("turning shows the third bag", buttons[2][1]._.alpha, 1)
eq("turning hides the first bag", buttons[0][1]._.alpha, 0)
bagsAt("the third bag has the left half", buttons[2][1], "0.00:0.00")
inventory.turn(3)
eq("an empty bag slot turns nothing", buttons[2][1]._.alpha, 1)

settings.bagsLayout = "one"
inventory.turn(0)
inventory.apply()
bagsAt("one bag is five across", buttons[0][6], "0.00:1.00")
eq("one bag at a time", buttons[1][1]._.alpha, 0)

local clicks = {}
for _, child in ipairs(made) do
    if child.bag then
        clicks[child.bag] = child
    end
end
local click = clicks[1]
click._.scripts.OnClick(click)
eq("a click on a tab turns the page", buttons[1][1]._.alpha, 1)
eq("and moves nothing", #moved, 0)
hand = true
click._.scripts.OnClick(click)
clicks[0]._.scripts.OnReceiveDrag(clicks[0])
hand = false
eq("a click with a bag in hand puts it on, a drop on the first tab stores it", table.concat(moved, " "), "bag:32 backpack")
clicks[0]._.scripts.OnDragStart(clicks[0])
eq("the backpack stays", #moved, 2)
click._.scripts.OnDragStart(click)
eq("dragging a tab takes its bag off", moved[3], "pick:32")
inventory.turn(0)

fight = true
inventory.turn(1)
eq("a page turns in a fight", buttons[1][1]._.alpha, 1)
fight = false

local function bankAt(name, button, top, want)
    local L = ns.Bank.LAYOUT
    eq(name, cell(button, { margin = L.margin, gap = L.gap, top = top }), want)
end

local function openBank(pages)
    BankFrame.bankPageTabPool.fill(pages)
    BankFrame:RefreshPageTabs()
    BankFrame:RefreshBagButtons()
    BankPanel:GenerateItemSlotsForSelectedTab()
end

local L = ns.Bank.LAYOUT
local first, tenth, last = stored["6:1"], stored["6:10"], stored["7:10"]
openBank(1)
BankFrame._.scripts.OnShow(BankFrame)
eq("the bank opens on its first slot", start, first)
bankAt("one page needs no room for tabs", first, L.bare, "0.00:0.00")
bankAt("the second bank bag follows the first", stored["7:1"], L.bare, "4.00:2.00")
eq("one page shows no tab", BankFrame.bankPageTabPool.list[1]:IsShown(), false)
eq("nothing above the top row but the search", jumps[first].UP, nil)
eq("the count covers the whole bank", footers[#footers], "17/34")

openBank(2)
local tabs = BankFrame.bankPageTabPool.list
bankAt("two pages leave room for tabs", first, L.top, "0.00:0.00")
eq("UP from the left of the top row", jumps[first].UP, tabs[1])
eq("UP from the right of the top row", jumps[tenth].UP, tabs[2])
eq("UP from the second row is the game's", jumps[stored["6:11"]].UP, nil)
eq("RIGHT from the first tab", jumps[tabs[1]].RIGHT, tabs[2])
eq("LEFT from the second tab", jumps[tabs[2]].LEFT, tabs[1])
eq("LEFT from the first tab stays", jumps[tabs[1]].LEFT, true)
eq("UP from a tab", jumps[tabs[1]].UP, BankFrame.BankItemSearchBox)
eq("DOWN from the broom", jumps[BankPanel.AutoSortButton].DOWN, tabs[2])
eq("the last row looks wide for the bank bags", reach[last].DOWN, math.rad(G.REACH))
eq("so does a slot with nothing below it", reach[stored["7:6"]].DOWN, math.rad(G.REACH))
eq("a slot over the last row looks straight down", SmartNavigation_GetDirectionBufferThreshold(stored["6:21"], "DOWN"), nil)
eq("the first row looks straight down", SmartNavigation_GetDirectionBufferThreshold(first, "DOWN"), nil)

fight = true
openBank(2)
fight = false

local function fire(event)
    for _, fn in ipairs(events[event]) do
        fn()
    end
end

local function shownText(text)
    for _, label in ipairs(labels) do
        if label._.text == text and label:IsShown() and (not label._.parent or label._.parent:IsShown()) then
            return true
        end
    end
    return false
end

local function countOn(button)
    local count = S.skins[button].count
    return count and count.fs:IsShown() and count.fs._.text or nil
end

settings.bagsLayout = "all"
BankFrame:Hide()
SmartNavigation.activeInfo = { frame = bags }
give(0, 1, 7, 12)
give(0, 2, 8, 5)
give(0, 3, 7, 20)
give(1, 1, 7, 4)
give(1, 2, 8, 1)
give(0, 4, nil)
classes[7], classes[8] = 7, 0
bags:UpdateItemLayout()
bags:UpdateItems()
eq("a stack shows its size", countOn(buttons[0][1]), "12")
eq("a single item shows none", countOn(buttons[1][2]), nil)

SmartNavigation:SelectButton(buttons[0][1])
check("the name of the item under the cursor shows", shownText("item 7"))
eq("X is the game's away from the bank", bound, nil)
BankFrame:Show()
fire("CURSOR_CHANGED")
eq("X stores at the bank", bound and bound.key .. " " .. bound.button, "PAD3 RightButton")
eq("X says so", ns.SlotCursor.storeHint().text, "Deposit")
SetOverrideBindingClick(UIParent, true, "PAD3", "InputFunctionBindingButton_PAD3", "LeftButton")
eq("X stays ours when the game sets it again", bound.name, ns.SlotCursor.STORE)
hand = true
fire("CURSOR_CHANGED")
eq("X is the game's with an item in hand", bound, nil)
hand = false
fire("CURSOR_CHANGED")
fire("PLAYER_REGEN_DISABLED")
eq("X is the game's in a fight", bound, nil)
fire("PLAYER_REGEN_ENABLED")
eq("and stores again after it", bound and bound.name, ns.SlotCursor.STORE)
SmartNavigation:SelectButton(buttons[0][4])
eq("X does nothing on an empty slot", bound, nil)
check("an empty slot has no name", not shownText("item 7"))
give(6, 1, 9, 3)
openBank(1)
SmartNavigation:SelectButton(stored["6:1"])
eq("X takes from the bank", ns.SlotCursor.storeHint().text, "Withdraw")
BankFrame:Hide()
BankFrame._.scripts.OnHide(BankFrame)
eq("closing the bank gives X back", bound, nil)

local function hinted(fn)
    local from = #footers
    fn()
    return table.concat(footers, " ", from + 1)
end
local searchLegend, cog = bags.ContainerFrameBagItemSearchBoxFooterinputLegend, bags.PortraitButton
eq("our hints under the bags, then the search bar's own", hinted(function() bags._.scripts.OnShow(bags) end),
    "Use Search Settings Close Search Back")
eq("the game's hints for the search bar are gone", searchLegend.promptContainerFrame:GetAlpha(), 0)
eq("the search bar's hints follow the game's", hinted(function() searchLegend:ApplyDefaultPromptPositioning() end), "Search Back")

local openCog = named.XIVForeverBagsSettings
bags:FocusGamepad()
local claim = claims["bags-settings"]
check("Start is ours while the bags have the cursor", claim and claim.keys.PADFORWARD == "XIVForeverBagsSettings"
    and claim.keys["SHIFT-PADFORWARD"] == "XIVForeverBagsSettings" and claim.calm and claim.force and not claim.combat and not claim.command)
SmartNavigation:SelectButton(buttons[0][2])
openCog._.scripts.PreClick(openCog)
eq("Start puts the cursor on the cog", start, cog)
eq("then presses the game's own Y", openCog._.macrotext, "/click InputFunctionBindingButton_PAD4 LeftButton 1")
eq("every way off the cog leads back to the slot", jumps[cog].UP == buttons[0][2] and jumps[cog].DOWN == buttons[0][2]
    and jumps[cog].LEFT == buttons[0][2] and jumps[cog].RIGHT, buttons[0][2])
cog:OnMenuClosed()
eq("closing the menu goes back to the slot", start, buttons[0][2])
start = nil
cog:OnMenuClosed()
eq("a menu opened with the mouse leaves the cursor alone", start, nil)
hand = true
openCog._.scripts.PreClick(openCog)
check("with an item in hand, Start does nothing but say so", start == nil and openCog._.macrotext == "" and blockedSounds == 1)
hand = false
MerchantFrame:Show()
openCog._.scripts.PreClick(openCog)
check("nor at a merchant", start == nil and openCog._.macrotext == "" and blockedSounds == 2)
MerchantFrame:Hide()
SmartNavigation:SelectButton(GamepadBagBar.BagButtonArray[1])
openCog._.scripts.PreClick(openCog)
cog:OnMenuClosed()
eq("from a tab, the menu leads back to the first slot", start, buttons[0][1])
ns.Binds.inFight = true
eq("no Settings hint in a fight", hinted(function() fire("PLAYER_REGEN_DISABLED") end), "Use Search Close")
ns.Binds.inFight = false
bags:UnfocusGamepad()
eq("Start is the main menu's again afterwards", claims["bags-settings"], nil)

local tip = newObject("GameTooltip")
TooltipComparisonManager = { tooltip = tip, AnchorShoppingTooltips = noop }
rawset(tip, "shoppingTooltips", { newObject("GameTooltip"), newObject("GameTooltip") })
rawset(tip, "GetOwner", function() return buttons[0][1] end)
tip._.width = 300
local worn, spare = tip.shoppingTooltips[1], tip.shoppingTooltips[2]
worn._.width, spare._.width = 280, 280
bags._.width = 504
local face = S.skins[buttons[0][1]].face
face._.left, face._.top, face._.width = 1300, 700, 504
buttons[0][1]._.top, buttons[0][1]._.left = 600, 1360
ns.SlotCursor.dockTip(buttons[0][1], tip)
eq("the tooltip sits left of the bags", tip._.points.TOPRIGHT and tip._.points.TOPRIGHT.y, -100)
TooltipComparisonManager:AnchorShoppingTooltips(true, true)
check("what you wear sits past it, away from the bags", spare._.points.TOPRIGHT and worn._.points.TOPRIGHT)
face._.left, buttons[0][1]._.left = 700, 760
ns.SlotCursor.dockTip(buttons[0][1], tip)
eq("close to the window", tip._.points.TOPRIGHT.x, -4)
check("one box fits there", spare._.points.TOPRIGHT)
check("the next goes to the bags' other side, not over them", worn._.points.TOPLEFT and not worn._.points.TOPRIGHT)
spare:Hide()
worn:Hide()
buttons[0][1]._.left = 715
ns.SlotCursor.dockTip(buttons[0][1], tip)
eq("a slot at the edge leaves room for the hand", tip._.points.TOPRIGHT.x, -19)
buttons[0][1]._.left = nil
face._.left = 100
tip:ClearAllPoints()
ns.SlotCursor.dockTip(buttons[0][1], tip)
check("or right of them without room on the left", tip._.points.TOPLEFT)
style = false
tip:ClearAllPoints()
ns.SlotCursor.dockTip(buttons[0][1], tip)
eq("the mouse keeps the game's tooltip", next(tip._.points), nil)
style = true

local nextDoor, shopFace = newObject("Frame"), newObject("Frame")
shopFace._.left, shopFace._.top, shopFace._.width = 16, 652, 584
ns.GameWindow.skins[nextDoor] = { face = shopFace }
UIParent:SetSize(1365, 768)
face._.left, face._.top, buttons[0][1]._.left = 841, 654, 900
tip._.height, worn._.height, spare._.height = 120, 326, 122
worn:Show()
spare:Show()
ns.SlotCursor.dockTip(buttons[0][1], tip)
eq("between two windows the tooltip still docks on the free side", tip._.points.TOPRIGHT and tip._.points.TOPRIGHT.x, -4)
check("what you wear goes under it, one below the other, both hung from the tooltip since the game hangs one from the other",
    worn._.points.TOPRIGHT.to == tip and worn._.points.TOPRIGHT.y == -142 and spare._.points.TOPRIGHT.to == tip and spare._.points.TOPRIGHT.y == -490)
eq("and the column moves up to end on the screen", tip._.points.TOPRIGHT.y, -54 + 612 + 4 - 600)
worn._.height = 630
ns.SlotCursor.dockTip(buttons[0][1], tip)
check("a box too tall for the column goes beside it", worn._.points.TOPRIGHT.to == tip and worn._.points.TOPRIGHT.toPoint == "TOPLEFT"
    and spare._.points.TOPRIGHT.to == tip and spare._.points.TOPRIGHT.y == -142)
eq("and the rest fits without moving", tip._.points.TOPRIGHT.y, -54)
worn:Hide()
spare:Hide()
ns.GameWindow.skins[nextDoor] = nil
UIParent:SetSize(1920, 1080)
buttons[0][1]._.left = nil
face._.left, face._.top = 0, 0

settings.itemStacks = true
inventory.apply()
eq("stacks add up", countOn(buttons[0][1]), "36")
eq("the second stack gives up its slot", buttons[0][3]:IsShown(), false)
eq("so does the one in the next bag", buttons[1][1]:IsShown(), false)
eq("single items that don't stack stay apart", buttons[1][3]:IsShown(), true)
bagsAt("the rest close up", buttons[0][4], "2.00:0.00")
give(0, 1, nil)
bags:UpdateItems()
eq("a used-up stack passes its place on", buttons[0][3]:IsShown() and countOn(buttons[0][3]), "24")

settings.itemCategories = true
SmartNavigation:SelectButton(buttons[0][3])
inventory.apply()
check("categories have headings", shownText("class 7") and shownText("Consumables") and shownText("Empty"))
eq("categories leave the game's grid", grid, false)
local row = reach[buttons[0][3]]
check("the cursor stays on a row", row.LEFT == math.rad(G.LEVEL) and row.RIGHT == math.rad(G.LEVEL))
check("and always finds the next one", row.UP == math.rad(G.REACH) and row.DOWN == math.rad(G.REACH))
local cover = { GetLeft = function() return 10 end, GetRight = function() return 90 end,
    GetTop = function() return -10 end, GetBottom = function() return -34 end }
for _, label in ipairs(labels) do
    label._.left, label._.top = 200, -20
    if label._.text == "Consumables" then
        label._.left, label._.width, label._.height = 20, 60, 12
    end
end
ns.ItemGroups.dodge(S.skins[buttons[0][1]].face, cover)
check("the item's name hides the heading under it", not shownText("Consumables") and shownText("class 7"))
ns.ItemGroups.dodge(S.skins[buttons[0][1]].face, nil)
check("the heading comes back", shownText("Consumables"))
eq("empty slots are one", countOn(buttons[0][1]), "2")
eq("the other empty slot goes", buttons[0][4]:IsShown(), false)
eq("two small categories share a row", buttons[1][2]._.points.TOPLEFT.y, buttons[0][2]._.points.TOPLEFT.y)
check("the second one is on the right", buttons[0][2]._.points.TOPLEFT.x > buttons[1][2]._.points.TOPLEFT.x)
start = nil
give(0, 3, nil)
bags:UpdateItems()
check("the cursor stays by an item that left", start and start:IsShown())

settings.bagsLayout = "one"
inventory.apply()
check("a page has no headings", not shownText("class 7"))
settings.itemStacks, settings.itemCategories, settings.bagsLayout = false, false, "all"
inventory.apply()
eq("everything comes back", buttons[0][4]:IsShown() and buttons[1][1]:IsShown(), true)
eq("without totals", countOn(buttons[0][1]), nil)

settings.itemCategories = true
BankFrame:Show()
openBank(1)
check("the bank has headings too", shownText("Miscellaneous") or shownText("class 15"))
settings.itemCategories = false
openBank(1)

eq("nothing is written on the game's frames", table.concat(guard.hits, " "), "")
print(failed and "windows: FAILED" or "windows: ok")
os.exit(failed and 1 or 0)
