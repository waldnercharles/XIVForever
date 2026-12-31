local dir = arg[1]
local failed = false
local methods = {}
local noop = function() end

local function check(name, ok)
    if not ok then
        failed = true
        print("FAIL " .. name)
    end
end

local function eq(name, got, want)
    check(name .. ": expected " .. tostring(want) .. ", got " .. tostring(got), got == want)
end

local function newObject(kind, parent)
    return setmetatable({ kind = kind, parent = parent, shown = true, enabled = true, points = {}, scripts = {}, level = 1, width = 0, scale = 1 },
        { __index = methods })
end

for _, name in ipairs({ "SetColorTexture", "SetTexCoord", "SetTexture", "EnableMouse", "SetNormalFontObject", "SetFrameLevel", "SetHeight",
    "RegisterForClicks", "SetAllPoints", "SetBlendMode", "SetAlpha", "SetParent", "EnableMouseWheel", "SetWordWrap", "SetSpacing",
    "SetAutoFocus", "SetTextInsets" }) do
    methods[name] = noop
end
function methods:CreateTexture() return newObject("Texture", self) end
function methods:GetFrameLevel() return 1 end
function methods:GetParent() return self.parent end
function methods:SetSize(w, h) self.width, self.height = w, h end
function methods:SetWidth(w) self.width = w end
function methods:SetScale(k) self.scale = k end
function methods:GetScale() return self.scale end
function methods:GetHeight() return self.height end
function methods:ClearAllPoints() self.points = {} end
function methods:SetPoint(point, to, _, x, y) self.points[point] = { to = to, x = x, y = y } end
function methods:Show() self.shown = true end
function methods:Hide()
    local was = self.shown
    self.shown = false
    if was and self.scripts.OnHide then
        self.scripts.OnHide()
    end
end
function methods:GetStringHeight() return 14 end
function methods:GetStringWidth() return 100 end
function methods:GetNumLines() return 1 end
function methods:SetShown(shown) self.shown = shown and true or false end
function methods:IsShown() return self.shown end
function methods:SetEnabled(on) self.enabled = on end
function methods:SetText(text) self.text = text end
function methods:GetText() return self.text end
function methods:SetTextColor(r, g, b) self.color = { r, g, b } end
function methods:SetScript(name, fn) self.scripts[name] = fn end

local texts, frames, hooks, handlers = {}, {}, {}, {}
function CreateFrame(kind, name, parent)
    local frame = newObject(kind, parent)
    frame.name = name
    frames[#frames + 1] = frame
    return frame
end
function hooksecurefunc(name, fn) hooks[name] = fn end

local fight, pad, money, held = false, true, 5000, false
function InCombatLockdown() return fight end
function GetMoney() return money end
function CursorHasItem() return held end
InputUtil = { IsGamepadUIEnabled = function() return pad end }
UIParent = newObject("Frame")
UIParent.height = 1080
MerchantFrame = newObject("Frame", UIParent)
SMART_NAV_INPUT_DIRECTION = { UP = "UP", DOWN = "DOWN", LEFT = "LEFT", RIGHT = "RIGHT" }
SOUNDKIT = { ITEM_REPAIR = 1, IG_MAINMENU_OPTION_CHECKBOX_ON = 2, IG_MAINMENU_OPTION_CHECKBOX_OFF = 3 }
PlaySound = noop
INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED, BACKPACK_CONTAINER, NUM_BAG_SLOTS = 1, 19, 0, 1
INVTYPE_HEAD, INVTYPE_CHEST = "Head", "Chest"

local selected = nil
SmartNavigation = { currentButton = nil, RefreshButtonGroups = noop, SetTargetButtonForFrame = function(self, _, button)
    selected, self.currentButton = button, button
end }
local later = {}
C_Timer = { After = function(_, fn) later[#later + 1] = fn end }
local tip = nil
GameTooltip = { owner = nil, SetOwner = function(self, owner) self.owner = owner end, IsOwned = function(self, owner) return self.owner == owner end,
    Hide = function(self) self.owner = nil end, SetInventoryItem = function(_, _, slot) tip = "worn " .. slot end,
    SetBagItem = function(_, bag, slot) tip = "bag " .. bag .. ":" .. slot end }

local alone = false
function GameTooltip_SuppressAutomaticCompareItem() alone = true end

local gear, bags = {}, {}
local mode, mended = false, {}
function ShowRepairCursor() mode = true end
function HideRepairCursor() mode = false end
function InRepairMode() return mode end
local function mend(item)
    assert(mode, "picked up instead of repaired")
    mended[#mended + 1], item.now = item.name, item.most
end
function PickupInventoryItem(slot) mend(gear[slot]) end
function GetInventoryItemLink(_, slot) return gear[slot] end
function GetInventoryItemDurability(slot)
    if gear[slot] then
        return gear[slot].now, gear[slot].most
    end
end
local function at(bag, slot) return bags[bag .. ":" .. slot] end
C_Container = {
    GetContainerNumSlots = function() return 20 end,
    GetContainerItemDurability = function(bag, slot)
        if at(bag, slot) then
            return at(bag, slot).now, at(bag, slot).most
        end
    end,
    GetContainerItemLink = at,
    PickupContainerItem = function(bag, slot) mend(at(bag, slot)) end,
}
C_TooltipInfo = { GetInventoryItem = function(_, slot) return { repairCost = gear[slot].cost } end,
    GetBagItem = function(bag, slot) return { repairCost = at(bag, slot).cost } end }
C_Item = { GetItemInfoInstant = function(item) return 1, "", "", item.kind end, GetItemInfo = function(item) return item.name end,
    GetItemIconByID = noop, GetItemQualityByID = function() return 1 end }

local bound = {}
function SetOverrideBindingClick(owner, _, key, name)
    bound[key] = name
    if hooks.SetOverrideBindingClick then
        hooks.SetOverrideBindingClick(owner, true, key, name)
    end
end
function SetOverrideBinding(owner, _, key, action)
    bound[key] = action
    hooks.SetOverrideBinding(owner, true, key, action)
end
function ClearOverrideBindings() bound = {} end

local steps, prompts, shoulders, thumb = {}, nil, 0, nil
local any = {}
setmetatable(any, { __index = function() return any end, __call = function() return any end })
local settings = { money = "gil", merchantRepairs = "window", repairAsk = "never" }
local function newText(parent)
    texts[#texts + 1] = newObject("FontString", parent)
    return texts[#texts]
end
local function ink(label, color) label:SetTextColor(color[1], color[2], color[3]) end
local ns = {
    text = function(text, first, second) return (text:gsub("%%1", tostring(first)):gsub("%%2", tostring(second))) end,
    Options = { set = function(key, value) settings[key] = value end },
    setting = function(key) return settings[key] end,
    on = function(event, fn) handlers[event] = fn end,
    wordFont = function(file) return file end,
    Money = { signed = function(copper) return tostring(copper) end, text = function(copper) return copper .. " gil" end,
        coins = function(copper) return copper .. "c" end },
    Layout = { pixels = function() return 1 end, snap = function(units) return math.floor(units + 0.5) end, line = function() return 1 end, align = noop },
    SlotCursor = { dockBeside = noop },
    ItemSlot = { qualityColor = noop, newRowIcon = function(_, icon) return { icon = icon } end, placeRowIcon = noop,
        paintRowIcon = function(art, texture) art.icon:SetTexture(texture) end },
    Shop = { showShoulders = function() shoulders = shoulders + 1 end, needs = function() return settings.merchant end },
    MenuView = { PARTS = { drop = {}, check = {} }, draw = { threeSlice = function(parent)
        return { left = newObject("Texture", parent), middle = newObject("Texture", parent), right = newObject("Texture", parent) }
    end, layoutThree = noop, placeCenter = noop, image = function(parent) return newObject("Texture", parent) end } },
    Window = setmetatable({ font = noop, label = newText, text = function(parent, _, _, color)
        local label = newText(parent)
        ink(label, color)
        return label
    end, ink = ink, band = function() return {} end, showBand = function(band, shown) band.shown = shown end, layoutBand = noop, line = noop, layoutLine = noop,
        item = function(parent) return newObject("Texture", parent) end, thumb = noop,
        layoutThumb = function(_, _, _, _, _, _, part, along) thumb = { part = part, along = along } end }, { __index = any }),
    Field = { new = noop, put = noop },
    GameWindow = { addTitleLine = noop, BUTTON = { lit = 0.2, h = 28, on = { 1, 1, 1 } }, SCREEN_GAP = 60, layoutPanel = noop, dressPanel = function(panel) return { frame = panel, face = panel } end,
        dressClose = noop, dressRound = noop, newPurse = noop, paintPurse = noop, layout = noop, layoutButton = noop,
        dressButton = function(button) return { button = button } end,
        movePrompts = function(_, face) prompts = face end,
        steerCursor = function(button, way, target)
            steps[button] = steps[button] or {}
            steps[button][way] = target
        end },
}
assert(loadfile(dir .. "/Ask.lua"))("XIVForever", ns)
assert(loadfile(dir .. "/Repairs.lua"))("XIVForever", ns)
local repairs = ns.Repairs

local function words()
    local found = {}
    for _, label in ipairs(texts) do
        if label.shown and label.parent.shown and label.text then
            found[label.text] = label
        end
    end
    return found
end

local function button(text)
    for _, frame in ipairs(frames) do
        if frame.text == text then
            return frame
        end
    end
end

local function rowOf(name)
    local label = words()[name]
    return label and label.parent
end

local function item(name, now, cost, kind)
    return { name = name, now = now, most = 100, cost = cost, kind = kind or "INVTYPE_HEAD" }
end

gear[1], gear[5], gear[8] = item("Helm", 48, 355), item("Vest", 31, 530, "INVTYPE_CHEST"), item("Boots", 100, 0)
bags["0:3"] = item("Old Sword", 0, 6000)
local shop = { face = newObject("Frame"), opener = newObject("Button"), prompts = {} }
repairs.close()
eq("closing what was never opened does nothing", shoulders, 0)

repairs.open(shop)
local panel, all = frames[1], button("Repair All")
check("it opens over the shop", repairs.shown() and panel.points.TOPLEFT.to == MerchantFrame)
check("damaged gear is listed, whole gear isn't", rowOf("Helm") and rowOf("Vest") and not rowOf("Boots") and not rowOf("Old Sword"))
check("with its condition, slot and cost", words()["48%"] and words()["Chest"] and words()["355"])
check("and the total", words()["Total: 885"])
eq("the cursor starts on Repair All", selected, all)
eq("down goes to the list", steps[all].DOWN, rowOf("Helm"))
eq("up comes back", steps[rowOf("Helm")].UP, all)
eq("down stops at the last item", steps[rowOf("Vest")].DOWN, true)
eq("the key hints move below it", prompts, panel)
eq("B goes back", bound.PAD2, repairs.CLOSE)
eq("and so does Escape", bound.ESCAPE, repairs.CLOSE)
SetOverrideBinding(UIParent, true, "PAD2", nil)
eq("even after the game takes B again", bound.PAD2, repairs.CLOSE)

local vest = rowOf("Vest")
vest.scripts.OnEnter()
eq("the tooltip is the worn item's", tip, "worn 5")
check("without comparing it to itself", alone)
SmartNavigation.currentButton = vest
vest.scripts.OnClick()
eq("a press repairs that item", table.concat(mended, ","), "Vest")
eq("and leaves repair mode", mode, false)
handlers.UPDATE_INVENTORY_DURABILITY()
check("it leaves the list", not rowOf("Vest") and words()["Total: 355"])
eq("the cursor moves to the last item left", selected, rowOf("Helm"))
all.scripts.OnClick()
handlers.UPDATE_INVENTORY_DURABILITY()
eq("Repair All leaves the bags alone", table.concat(mended, ","), "Vest,Helm")
check("then there is nothing to repair", words()["You do not have any items that can be repaired."])
eq("and no Repair All", all.enabled, false)
eq("the cursor waits there", selected, all)
eq("with nowhere to go below", steps[all].DOWN, true)

local forward = steps[all].LEFT
forward.scripts.OnClick()
check("the arrow turns to the bags", words()["Inventory"] and rowOf("Old Sword") and words()["0%"])
eq("a cost past your money is red", words()["6000"].color[2], repairs.SHORT[2])
rowOf("Old Sword").scripts.OnEnter()
eq("the tooltip is the bag item's", tip, "bag 0:3")
held = true
rowOf("Old Sword").scripts.OnClick()
eq("nothing is repaired while you carry an item", #mended, 2)
held = false
all.scripts.OnClick()
eq("Repair All works on the bags", mended[3], "Old Sword")

for slot = 1, 16 do
    bags["1:" .. slot] = item("Shield " .. slot, 50, 1)
end
handlers.BAG_UPDATE_DELAYED()
eq("a long list shows a scroll bar", thumb.part, 13 / 16)
local top, last = rowOf("Shield 1"), rowOf("Shield 13")
SmartNavigation.currentButton = last
last.scripts.OnEnter()
later[#later]()
check("the last row scrolls on", rowOf("Shield 14") == last and selected == rowOf("Shield 13"))
SmartNavigation.currentButton = top
top.scripts.OnEnter()
later[#later]()
check("the first row scrolls back", rowOf("Shield 1") == top and selected == rowOf("Shield 2"))
panel.scripts.OnMouseWheel(panel, -9)
check("the wheel stops at the end", rowOf("Shield 16") == last and thumb.along == 1)
steps[forward].LEFT.scripts.OnClick()
check("the other arrow turns back", words()["Equipped"] and words()["You do not have any items that can be repaired."])

local close = nil
for _, frame in ipairs(frames) do
    close = frame.name == repairs.CLOSE and frame or close
end
local drop = steps[steps[forward].LEFT].LEFT
drop.scripts.OnClick()
check("the list of lists opens on the one shown", steps[selected].DOWN ~= true and steps[steps[selected].DOWN].UP == selected)
local first, second = selected, steps[selected].DOWN
eq("it doesn't wrap", steps[second].DOWN, true)
second.scripts.OnClick()
check("a press picks a list", words()["Shield 1"] and not second.parent.parent.shown)
eq("and the cursor goes back to its name", selected, drop)
drop.scripts.OnClick()
eq("next time it opens on that one", selected, second)
first.scripts.OnClick()
drop.scripts.OnClick()
close.scripts.OnClick()
check("B closes the open list first", not first.parent.parent.shown and repairs.shown())
close.scripts.OnClick()
check("then the window", not repairs.shown() and next(bound) == nil)
eq("the cursor is on the wrench again", selected, shop.opener)
eq("and the key hints go back", prompts, shop.face)

local count = #frames
repairs.open(shop)
eq("it's built once", #frames, count)
eq("with nothing to repair the cursor starts on the list's name", selected, steps[steps[forward].LEFT].LEFT)
handlers.PLAYER_REGEN_DISABLED()
eq("a fight closes it", repairs.shown(), false)
fight = true
repairs.open(shop)
eq("and it stays shut during one", repairs.shown(), false)

fight = false
gear[1], gear[5] = item("Helm", 48, 355), item("Vest", 31, 1200, "INVTYPE_CHEST")
settings.repairAsk = "always"
mended = {}
repairs.open(shop)
rowOf("Helm").scripts.OnClick()
check("a repair asks first", ns.Ask.shown() and words()["Repair Helm for 355 gil?"] and #mended == 0)
local yes, no, note = button("Yes"), button("No"), steps[button("Yes")].UP
eq("the cursor starts on Yes", selected, yes)
check("and stays in the box", steps[yes].RIGHT == no and steps[no].LEFT == yes and steps[yes].LEFT == true and steps[no].DOWN == true and steps[note].DOWN == yes)
no.scripts.OnClick()
check("No repairs nothing", not ns.Ask.shown() and #mended == 0 and repairs.shown())
eq("and the cursor goes back to the item", selected, rowOf("Helm"))
all.scripts.OnClick()
check("Repair All asks for the whole list", words()["Repair all displayed items for 1555 gil?"])
close.scripts.OnClick()
check("B is No", not ns.Ask.shown() and #mended == 0 and repairs.shown())
all.scripts.OnClick()
yes.scripts.OnClick()
eq("Yes repairs", table.concat(mended, ","), "Helm,Vest")
eq("and it asks again next time", settings.repairAsk, "always")

gear[1], gear[5] = item("Helm", 48, 1000), item("Vest", 31, 1200, "INVTYPE_CHEST")
settings.repairAsk, mended = "1000", {}
handlers.UPDATE_INVENTORY_DURABILITY()
rowOf("Helm").scripts.OnClick()
eq("up to the amount it doesn't ask", table.concat(mended, ","), "Helm")
rowOf("Vest").scripts.OnClick()
check("over it, it does", ns.Ask.shown() and #mended == 1)
note.scripts.OnClick()
no.scripts.OnClick()
eq("a tick only counts with Yes", settings.repairAsk, "1000")
rowOf("Vest").scripts.OnClick()
note.scripts.OnClick()
note.scripts.OnClick()
note.scripts.OnClick()
yes.scripts.OnClick()
eq("Yes with the tick stops asking", settings.repairAsk, "never")
eq("and still repairs", mended[2], "Vest")
handlers.UPDATE_INVENTORY_DURABILITY()
all.scripts.OnClick()
eq("nothing damaged, nothing asked", ns.Ask.shown(), false)

local choices = repairs.asks()
check("always, five amounts and never", #choices == 7 and choices[1].value == "always" and choices[7].value == "never")
eq("amounts read in gil", choices[4].label, "Over 10000 gil")
settings.money = "coins"
eq("or in coins", repairs.asks()[4].label, "Over 10000c")
eq("the choice needs the window", repairs.needs(), nil)
settings.merchantRepairs = "icons"
eq("with icons it is off", repairs.needs(), "Change Merchant: Repairs from Icons to use this setting.")
settings.merchant = "Change Merchant from Default to use this setting."
eq("as it is with the game's merchant", repairs.needs(), settings.merchant)

if failed then
    os.exit(1)
end
print("repairs: ok")
