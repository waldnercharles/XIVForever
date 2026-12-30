local dir = arg[1]
local failed = false

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

local noop = function() end
local methods = {}
local focus = nil
local ignored = {}

local function newObject(kind, parent)
    return setmetatable({ _ = { kind = kind, parent = parent, shown = true, alpha = 1, text = "", at = 0, scripts = {}, mouse = true } }, {
        __index = function(_, key) return methods[key] or key:match("^%u") and noop or nil end,
    })
end

local function run(box, name, ...)
    if box._.scripts[name] then
        box._.scripts[name](box, ...)
    end
end

function methods:SetScript(name, fn) self._.scripts[name] = fn end
function methods:GetScript(name) return self._.scripts[name] end
function methods:HookScript(name, fn)
    local before = self._.scripts[name]
    self._.scripts[name] = function(...)
        if before then
            before(...)
        end
        fn(...)
    end
end
function methods:GetRegions() end
function methods:GetParent() return self._.parent end
function methods:GetFrameLevel() return 1 end
function methods:GetWidth() return 70 end
function methods:GetText() return self._.text end
function methods:SetText(text)
    text = tostring(text)
    if text ~= self._.text then
        self._.text, self._.at = text, #text
        run(self, "OnTextChanged", false)
    end
end
function methods:GetCursorPosition() return self._.at end
function methods:SetCursorPosition(at) self._.at = at end
function methods:SetAlpha(alpha) self._.alpha = alpha end
function methods:EnableMouse(on) self._.mouse = on end
function methods:IsShown() return self._.shown end
function methods:SetShown(shown)
    if shown ~= self._.shown then
        self._.shown = shown
        run(self, shown and "OnShow" or "OnHide")
    end
end
function methods:SetFocus()
    focus = self
    run(self, "OnEditFocusGained")
end
function methods:ClearFocus()
    if focus == self then
        focus = nil
        run(self, "OnEditFocusLost")
    end
end
function methods:HasFocus() return focus == self end

local shift = false
function CreateFrame(kind, _, parent) return newObject(kind, parent) end
function IsShiftKeyDown() return shift end
function InCombatLockdown() return false end
function SmartNavigation_MarkFrameIgnored(frame) ignored[frame] = true end
function SmartNavigation_ClearIgnoreStatus(frame) ignored[frame] = nil end
function BreakUpLargeNumbers(number)
    local text = string.format("%d", number)
    repeat
        local more
        text, more = string.gsub(text, "^(%d+)(%d%d%d)", "%1,%2")
    until more == 0
    return text
end
function MoneyInputFrame_GetCopper(coins)
    local function part(box) return tonumber(box:GetText()) or 0 end
    return part(coins.gold) * 10000 + part(coins.silver) * 100 + part(coins.copper)
end

local settings = { money = "gil" }
local ns = {
    setting = function(key) return settings[key] end,
    Window = { item = function(parent) return newObject("Texture", parent) end },
    Field = { TEXT = { color = { 1, 1, 1 } }, new = function() return {} end, mark = function(_, region) return { region = region } end, pads = noop, layout = noop },
}
assert(loadfile(dir .. "/MoneyField.lua"))("XIVForever", ns)
local M = ns.MoneyField

local holder = newObject("Frame")
local coins = newObject("Frame", holder)
coins.gold, coins.silver, coins.copper = newObject("EditBox", coins), newObject("EditBox", coins), newObject("EditBox", coins)
local money = M.dress(coins)
M.layout(money, "TOPLEFT", 20)
local box = money.box

local function typed(text, at)
    box._.text, box._.at = text, at or #text
    run(box, "OnTextChanged", true)
end

local function parts()
    return coins.gold:GetText() .. "/" .. coins.silver:GetText() .. "/" .. coins.copper:GetText()
end

eq("in gil the coins can't be seen", coins._.alpha, 0)
eq("nor clicked", coins.silver._.mouse, false)
eq("nor reached with the cursor", ignored[coins.gold], true)
eq("the gil box shows", box:IsShown(), true)

typed("1234567")
eq("digits are grouped as you type", box:GetText(), "1,234,567")
eq("the game's boxes get the amount", parts(), "123/45/67")
eq("with the cursor still at the end", box:GetCursorPosition(), 9)
typed("12,934,567", 4)
eq("a digit in the middle regroups", box:GetText(), "12,934,567")
eq("and the cursor stays beside it", box:GetCursorPosition(), 4)
typed("1234,567", 1)
eq("the cursor counts digits, not commas", box:GetCursorPosition(), 2)
typed("12x3")
eq("letters are left out", box:GetText(), "123")
eq("small amounts are silver and copper", parts(), "0/1/23")
typed("")
eq("an empty box empties the game's", parts(), "//")

coins.gold:SetText(2)
eq("an amount the game writes shows", box:GetText(), "20,000")
for _, one in ipairs({ coins.gold, coins.silver, coins.copper }) do
    one:SetText("")
end
eq("and so does its reset", box:GetText(), "")

box:SetFocus()
typed("1")
box._.text = "12"
run(coins.copper, "OnTextChanged", false)
eq("a late change of the coins doesn't take back a digit", box:GetText(), "12")
typed("12")
eq("which then counts", parts(), "0/0/12")
coins.gold:SetText(3)
eq("an amount the game writes waits while you type", box:GetText(), "12")
box:ClearFocus()
eq("and shows when you leave the box", box:GetText(), "30,012")
for _, one in ipairs({ coins.gold, coins.silver, coins.copper }) do
    one:SetText("")
end

coins.gold:SetFocus()
eq("focus on the gold box moves to ours", focus, box)
local entered = nil
coins.copper:SetScript("OnEnterPressed", function() entered = "copper" end)
coins.gold:SetScript("OnTabPressed", function() entered = "back" end)
run(box, "OnEnterPressed")
eq("Enter does what it does in the last box", entered, "copper")
eq("and leaves ours", focus, nil)
shift = true
run(box, "OnTabPressed")
eq("Shift+Tab goes back from the first", entered, "back")

coins:SetShown(false)
eq("our box hides with the coins", box:IsShown(), false)
coins:SetShown(true)
eq("and returns with them", box:IsShown(), true)

settings.money = "coins"
M.layout(money, "TOPLEFT", 20)
eq("in coins the game's boxes show", coins._.alpha, 1)
eq("ours goes", box:IsShown(), false)
eq("they can be clicked", coins.gold._.mouse, true)
eq("and reached", ignored[coins.gold], nil)
coins.gold:SetFocus()
eq("and keep their focus", focus, coins.gold)
eq("the first box follows the setting", M.first(money), coins.gold)

print(failed and "money field: FAILED" or "money field: ok")
os.exit(failed and 1 or 0)
