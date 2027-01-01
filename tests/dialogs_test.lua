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
    local o = { _ = { kind = kind, parent = parent, shown = true, enabled = true, alpha = 1, points = {}, width = 0, height = 0, hooks = {} } }
    fields[o] = {}
    return setmetatable(o, {
        __index = function(_, key)
            local value = fields[o][key]
            if value ~= nil then
                return value
            end
            return methods[key]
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

for _, name in ipairs({ "SetFrameLevel", "SetAllPoints", "SetTextInsets", "SetNormalFontObject", "SetHighlightFontObject", "SetDisabledFontObject",
    "SetPushedTextOffset", "SetTexCoord", "SetTexture", "SetShadowColor", "SetShadowOffset", "SetFont", "SetJustifyH", "SetDrawLayer",
    "SetTextColor", "SetBlendMode", "SetSpacing", "SetVertexColor", "HookScript", "SetScript", "GetLeft", "GetTop", "RegisterForClicks" }) do
    methods[name] = noop
end
methods.CreateTexture, methods.CreateFontString = region, region
methods.GetNormalTexture, methods.GetPushedTexture = region, region
methods.GetHighlightTexture, methods.GetDisabledTexture = region, region
function methods:GetObjectType() return self._.kind end
function methods:GetFrameLevel() return 1 end
function methods:GetParent()
    assert(not self.forbidden)
    return self._.parent
end
function methods:IsForbidden() return self.forbidden == true end
function methods:GetName() return self._.name end
function methods:GetRegions() return unpack(self._.regions or {}) end
function methods:Show() self._.shown = true end
function methods:Hide() self._.shown = false end
function methods:SetShown(shown) self._.shown = shown and true or false end
function methods:IsShown() return self._.shown end
function methods:IsMouseOver() return false end
function methods:Enable() self._.enabled = true end
function methods:Disable() self._.enabled = false end
function methods:SetEnabled(on) self._.enabled = on end
function methods:IsEnabled() return self._.enabled end
function methods:SetAlpha(alpha) self._.alpha = alpha end
function methods:GetAlpha() return self._.alpha end
function methods:SetScale(scale) self._.scale = scale end
function methods:SetSize(w, h) self._.width, self._.height = w, h end
function methods:SetWidth(w) self._.width = w end
function methods:GetWidth() return self._.width end
function methods:GetHeight() return self._.height end
function methods:SetText(text) self._.text = text end
function methods:GetText() return self._.text end
function methods:GetFontString() return self._.label end
function methods:GetStringWidth() return 7 * #(self._.text or "") end
function methods:GetStringHeight()
    return self._.width > 0 and 16 * math.max(1, math.ceil(self:GetStringWidth() / self._.width)) or 16
end
function methods:ClearAllPoints() self._.points = {} end
function methods:SetPoint(point, to, toPoint, x, y) self._.points[point] = { to = to, x = x or 0, y = y or 0 } end

local function part(parent, key, kind, shown)
    local child = newObject(kind or "Frame", parent)
    child._.shown = shown ~= false
    assign(parent, key, child)
    return child
end

local function button(parent, key)
    local made = part(parent, key, "Button", false)
    made._.label = newObject("FontString", made)
    part(made, "Flash", "Texture")
    return made
end

function CreateFrame(kind, _, parent) return newObject(kind, parent) end
function CreateFont() return newObject("Font") end
function InCombatLockdown() return false end
InputPromptLegends = { CreateInputLegend = function() end }
GamepadSharedUtility = { ShowSuspendFooterOnFrame = function() end }
function hooksecurefunc(target, name, fn)
    if type(target) == "string" then
        target, name, fn = _G, target, name
    end
    local before = target[name]
    assert(before, "no function " .. tostring(name))
    assign(target, name, function(...)
        before(...)
        fn(...)
    end)
end

local padStyle = false
InputUtil = { IsGamepadUIEnabled = function() return padStyle end }
GamepadMode = {}
function GamepadMode.UpdateGamepadIconAnchor(icon)
    if not icon.forbidden then
        icon:SetShown(icon:GetParent():IsEnabled() and icon.gamepadShown)
    end
end
C_Item = { GetItemQualityByID = function() return 2 end }
function MoneyFrame_Update(frame, money) assign(frame, "staticMoney", money) end

local JUMPS = { "LeftJumpHint", "RightJumpHint", "FocusJumpHint" }

local function makeDialog(index)
    local dialog = newObject("Frame")
    dialog._.shown = false
    for _, key in ipairs({ "FrameGlow", "Separator", "CloseButton", "Text", "ConfirmText", "SubText", "AlertIcon", "Dropdown",
        "ProgressBarSpacer", "ButtonContainer", unpack(JUMPS) }) do
        part(dialog, key, "Region", false)
    end
    dialog.Text._.shown = true
    part(dialog, "BG")
    part(dialog.BG, "Top")
    part(dialog.BG, "Bottom")

    local buttons = {}
    for number = 1, 4 do
        buttons[number] = button(dialog, "Button" .. number)
    end
    button(dialog, "ExtraButton")
    assign(dialog, "GetButtons", function() return buttons end)
    assign(dialog, "GetButton1", function() return buttons[1] end)

    part(dialog, "EditBox", "EditBox", false)
    part(dialog.EditBox, "NineSlice")
    part(dialog.EditBox, "Instructions")
    part(dialog, "MoneyFrame", "Frame", false)
    dialog.MoneyFrame._.name = "StaticPopup" .. index .. "MoneyFrame"
    part(dialog, "MoneyInputFrame", "Frame", false)
    for _, key in ipairs({ "gold", "silver", "copper" }) do
        local box = part(dialog.MoneyInputFrame, key, "EditBox")
        part(box, "texture", "Texture")
        box._.regions = { newObject("Texture", box), box.texture }
    end
    part(dialog, "GamepadSequence", "Frame", false)
    assign(dialog.GamepadSequence, "sequenceButtons", {})
    for number = 1, 2 do
        local key = newObject("Frame", dialog.GamepadSequence)
        assign(key, "mappedButtonKey", "PAD" .. number)
        part(key, "DisabledTexture", "Texture", false)
        dialog.GamepadSequence.sequenceButtons[number] = key
    end
    assign(dialog.GamepadSequence, "ProcessButton", noop)
    assign(dialog.GamepadSequence, "ResetButtons", noop)
    part(dialog, "ItemFrame", "Frame", false)
    part(dialog.ItemFrame, "Text", "FontString")
    part(dialog.ItemFrame, "NameFrame", "Texture")
    part(dialog.ItemFrame, "Item", "Button")
    part(dialog.ItemFrame.Item, "Count", "FontString", false)
    assign(dialog, "Layout", function(self) self:SetSize(1, 1) end)
    _G["StaticPopup" .. index] = dialog
    return dialog
end

local shown = {}
for index = 1, 4 do
    shown[index] = makeDialog(index)
end
local dialog = shown[1]

StackSplitFrame = newObject("Frame")
for _, key in ipairs({ "SingleItemSplitBackground", "MultiItemSplitBackground", "FrameGlow", "StackSplitText", "StackItemCountText", unpack(JUMPS) }) do
    part(StackSplitFrame, key, "Region")
end
for _, key in ipairs({ "LeftButton", "RightButton", "OkayButton", "CancelButton" }) do
    button(StackSplitFrame, key):Show()
end
assign(StackSplitFrame, "ChooseFrameType", noop)
assign(StackSplitFrame, "FocusGamepad", noop)
assign(StackSplitFrame, "footer", {})

local any = {}
setmetatable(any, { __index = function(_, key) return type(key) == "string" and key:match("^%u+$") and 1 or any end,
    __call = function() return any end })
local settings = { dialogs = "ffxiv", dialogsScale = 100 }
local login, labels, loose = {}, {}, {}
local art = function(parent) return newObject("Texture", parent) end
local moneyAt = nil
local ns = {
    MEDIA = "",
    MoneyField = { HEIGHT = 20, dress = function(coins) return coins end, layout = function(coins, point) moneyAt = coins:GetParent().which .. " " .. point end },
    text = function(text) return text end,
    setting = function(key) return settings[key] end,
    on = function(_, fn) login[#login + 1] = fn end,
    watchFonts = noop,
    Layout = { scale = function(prefix) return settings[prefix .. "Scale"] / 100 end, align = noop, pixels = function() return 1 end },
    Money = { signed = function(copper) return copper .. " signed" end },
    Popups = { CONFIRM = { DEATH = true } },
    ItemSlot = { ICON = 40, dress = noop, paintLoose = function(_, quality, count) loose = { quality = quality, count = count } end },
    Window = setmetatable({ CLOSE = 28, FIELD_PAD = 4, FIELD_CAP = 10, FONT = "AxisRegular.ttf", LINE_H = 4, ATLAS_W = 1, ATLAS_H = 1, PARTS = { button = { 0, 1, 0, 1 } }, TEXTURES = "",
        label = function(parent)
            local label = newObject("FontString", parent)
            labels[#labels + 1] = label
            return label
        end,
        font = noop, item = art, icon = art, close = art, field = function(parent) return { art(parent) } end }, { __index = any }),
    MenuView = { PARTS = { tab = {} }, draw = setmetatable({ setGlyph = function(_, _, height) return height end }, { __index = any }) },
}
for _, name in ipairs({ "Field.lua", "GameWindow.lua", "Dialogs.lua", "StackSplit.lua" }) do
    assert(loadfile(dir .. "/" .. name))("XIVForever", ns)
end
local G, dialogs = ns.GameWindow, ns.Dialogs

settings.dialogs = "game"
for _, fn in ipairs(login) do
    fn()
end
eq("set to Default, the game's boxes stay", dialog.BG.Top:GetAlpha(), 1)
settings.dialogs = "ffxiv"

guard.open = false
for _, fn in ipairs(login) do
    fn()
end
eq("the game's art goes", dialog.BG.Top:GetAlpha(), 0)

local function show(which, info, words, buttons)
    guard.open = true
    dialog.which, dialog.dialogInfo = which, info
    guard.open = false
    dialog.Text:SetText(words)
    for number, one in ipairs(dialog:GetButtons()) do
        one:SetShown(buttons[number] ~= nil)
        one:Enable()
        one:GetFontString():SetText(buttons[number])
    end
    dialog:Show()
    dialog:Layout()
end

local function at(frame, point)
    local spot = frame._.points[point]
    return spot and spot.x .. " " .. spot.y or "nowhere"
end

show("QUEST", {}, "Abandon?", { "Yes", "No" })
eq("a short question is 400 wide", dialog:GetWidth(), 400)
eq("and as high as FFXIV's", dialog:GetHeight(), 22 + 16 + 24 + 28 + 22)
eq("the words are centred at the top", at(dialog.Text, "TOP"), "0 -22")
eq("the buttons sit under them", at(dialog.ButtonContainer, "TOPLEFT"), "44 -62")
eq("140 wide", dialog.Button1:GetWidth(), 140)
eq("32 apart", at(dialog.Button2, "TOPLEFT"), "172 0")

show("ONE", {}, string.rep("word ", 30), { "Okay" })
eq("a long question grows down", dialog:GetHeight(), 22 + 16 * 4 + 24 + 28 + 22)
eq("one button is in the middle", at(dialog.ButtonContainer, "TOPLEFT"), "130 " .. -(22 + 64 + 24))

show("WORDY", {}, "Really?", { "Disable every addon and reload", "Ignore" })
eq("long labels widen both buttons", dialog.Button2:GetWidth(), 30 * 7 + 32)
eq("and the box", dialog:GetWidth(), 2 * 242 + 12 + 56)

show("MANY", {}, "Really?", { "One", "Two", "Three", "Four" })
eq("four buttons are 120 wide", dialog.Button4:GetWidth(), 120)
eq("in one row", dialog:GetWidth(), 4 * 120 + 3 * 12 + 56)

dialog.AlertIcon:Show()
show("ALERT", {}, "Destroy it?", { "Yes", "No" })
eq("a warning makes room for its symbol", dialog:GetWidth(), 440)
dialog.AlertIcon:Hide()

dialog.MoneyFrame:Show()
MoneyFrame_Update(dialog.MoneyFrame, 2500)
show("BUY", {}, "Buy it?", { "Yes", "No" })
local paid = nil
for _, label in ipairs(labels) do
    if label:GetText() == "2500 signed" and label:IsShown() then
        paid = label
    end
end
check("the price shows in the chosen money", paid)
eq("the game's coins go", dialog.MoneyFrame:GetAlpha(), 0)
MoneyFrame_Update(dialog.MoneyFrame, 90)
eq("a new price follows", paid:GetText(), "90 signed")
dialog.MoneyFrame:Hide()
dialog:Layout()
check("and leaves with the question", not paid:IsShown())

dialog.MoneyInputFrame:Show()
show("DEPOSIT", {}, "How much?", { "Yes", "No" })
eq("a question about an amount places its money box", moneyAt, "DEPOSIT TOP")
eq("and makes room for it", dialog:GetHeight(), 22 + 16 + 12 + 20 + 24 + 28 + 22)
dialog.MoneyInputFrame:Hide()

dialog.ItemFrame:Show()
dialog.ItemFrame.Text:SetText("Sword")
assign(dialog.ItemFrame, "link", "item:1")
dialog.ItemFrame.Item.Count:Show()
dialog.ItemFrame.Item.Count:SetText("3")
show("ITEM", {}, "Trade it?", { "Yes", "No" })
eq("an item keeps its count", loose.count, 3)
eq("and its quality", loose.quality, 2)
eq("the item and its name are centred", at(dialog.ItemFrame.Item, "TOPLEFT"), (400 - 40 - 10 - 35) / 2 .. " " .. -(22 + 16 + 12))
dialog.ItemFrame:Hide()

dialog.ConfirmText:SetText("Press the buttons.")
show("GOOD", { requiresConfirmation = true }, "Destroy it? Press the buttons.", { "Yes", "No" })
eq("the same request isn't written twice", dialog.ConfirmText:GetText(), "")
dialog.ConfirmText:SetText("Type DELETE.")
show("GOOD", { requiresConfirmation = true }, "Destroy it?", { "Yes", "No" })
eq("another one stays", dialog.ConfirmText:GetText(), "Type DELETE.")
eq("under the question", at(dialog.ConfirmText, "TOP"), "0 -46")

padStyle = true
local icons = {}
for number, key in ipairs({ "PAD1", "PAD2" }) do
    guard.open = true
    local icon = newObject("Frame", dialog:GetButtons()[number])
    icon.mappedButtonKey, icon.gamepadShown = key, true
    guard.open = false
    icons[key] = icon
end
assign(dialog, "gamepadIcons", icons)
show("QUEST", {}, "Abandon?", { "Yes", "No" })
eq("the word makes room for its button", at(dialog.Button1:GetFontString(), "CENTER"), "12 1.5")
dialog.Button1:Disable()
GamepadMode.UpdateGamepadIconAnchor(icons.PAD1)
eq("a button that's off has none", at(dialog.Button1:GetFontString(), "CENTER"), "0 1.5")

guard.open = true
local protected = newObject("Frame", dialog:GetButtons()[1])
guard.open = false
assign(protected, "forbidden", true)
eq("the game's protected question is left alone", pcall(GamepadMode.UpdateGamepadIconAnchor, protected), true)

local function unfocus()
    dialog:SetAlpha(0.5)
    for _, icon in pairs(icons) do
        assign(icon, "gamepadShown", false)
        GamepadMode.UpdateGamepadIconAnchor(icon)
    end
end
show("QUEST", {}, "Abandon?", { "Yes", "No" })
unfocus()
eq("a box you left is dim", dialog:GetAlpha(), 0.5)
show("DEATH", {}, "5 minutes until release", { "Release Spirit", "Recap" })
unfocus()
eq("the release box isn't, as A answers it", dialog:GetAlpha(), 1)
check("it shows its A", icons.PAD1:IsShown())
check("but no B", not icons.PAD2:IsShown())

settings.dialogsScale = 150
dialogs.apply()
eq("the size setting scales it", dialog._.scale, 1.5)
settings.dialogsScale = 100

local function heading()
    for _, label in ipairs(labels) do
        local text = label:GetText()
        if text == "How many?" or text == "Remove how many from stack?" then
            return text
        end
    end
end
local function asks(text)
    for _, label in ipairs(labels) do
        if label:GetText() == text then
            return true
        end
    end
    return false
end
assign(StackSplitFrame, "owner", { GetBagID = function() return 0 end })
StackSplitFrame:ChooseFrameType(1)
check("taking from a bag", asks("Remove how many from stack?"))
eq("splitting is 280 wide", StackSplitFrame:GetWidth(), 280)
eq("and 130 high", StackSplitFrame:GetHeight(), 130)
eq("a bag's stack says so", heading(), "Remove how many from stack?")
StackSplitFrame.OkayButton:Hide()
assign(StackSplitFrame, "owner", { GetBagID = noop })
StackSplitFrame:ChooseFrameType(1)
check("buying asks something else", asks("How many?") and not asks("Remove how many from stack?"))
eq("without its buttons it's shorter", StackSplitFrame:GetHeight(), 96)
eq("a merchant's says less", heading(), "How many?")

eq("nothing is written on the game's frames", table.concat(guard.hits, " "), "")
print(failed and "dialogs: FAILED" or "dialogs: ok")
os.exit(failed and 1 or 0)
