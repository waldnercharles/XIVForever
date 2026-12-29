local dir = arg[1]
local failed = false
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

local methods = {}
local VERBS = { "Set", "Clear", "Hook", "Enable", "Register", "Update", "Create" }
local newObject

local function isVerb(name)
    for _, verb in ipairs(VERBS) do
        if string.sub(name, 1, #verb) == verb then
            return true
        end
    end
    return false
end

local meta = { __index = function(object, name)
    if methods[name] then
        return methods[name]
    elseif type(name) ~= "string" or not string.find(name, "^%u") then
        return nil
    elseif isVerb(name) then
        return noop
    end
    local child = newObject(name)
    rawset(object, name, child)
    return child
end }

function newObject(name)
    return setmetatable({ name = name, shown = true, enabled = true, scripts = {}, width = 0 }, meta)
end

function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetShown(shown) self.shown = shown and true or false end
function methods:IsShown() return self.shown end
function methods:IsVisible() return self.shown end
function methods:SetEnabled(on) self.enabled = on end
function methods:IsEnabled() return self.enabled end
function methods:SetText(text) self.text = text end
function methods:GetText() return self.text end
function methods:SetTextColor(r, g, b) self.color = { r, g, b } end
function methods:SetTexCoord(left) self.left = left end
function methods:SetDesaturated(on) self.grey = on end
function methods:SetWidth(width) self.width = width end
function methods:SetSize(width) self.width = width end
function methods:GetWidth() return self.width end
function methods:SetChecked(on) self.checked = on end
function methods:GetChecked() return self.checked end
function methods:GetStringWidth() return self.text and #self.text * 7 or 0 end
function methods:GetFrameLevel() return 1 end
function methods:GetID() return self.id end
function methods:GetName() return self.name end
function methods:GetFontString() return self.Label end
function methods:GetNormalTexture() return self.Normal end
function methods:GetRegions() end
function methods:GetObjectType() return "Frame" end
function methods:CreateTexture() return newObject("texture") end
function methods:HookScript(script, fn) self.scripts[script] = fn end
function methods:SetScript(script, fn) self.scripts[script] = fn end

setmetatable(_G, { __index = function(_, name)
    if type(name) == "string" and (string.find(name, "Mail") or string.find(name, "^Inbox") or string.find(name, "Stationery")) then
        local object = newObject(name)
        rawset(_G, name, object)
        return object
    end
end })

function CreateFrame() return newObject("made") end
GameTooltip = newObject("tooltip")
SMART_NAV_INPUT_DIRECTION = { UP = "UP", DOWN = "DOWN", LEFT = "LEFT", RIGHT = "RIGHT" }
SOUNDKIT = {}
UNKNOWN, COD, DAYS_ABBR, SEND_MAIL_COST = "Unknown", "C.O.D.", "%d Days", "Postage:"
INBOX, SENDMAIL, INBOXITEMS_TO_DISPLAY = "Inbox", "Send Mail", 7
MAIL_TO_LABEL, MAIL_SUBJECT_LABEL = "To:", "Subject:"
ITEM_SOLD_COLON, ITEM_PURCHASED_COLON, PURCHASED_BY_COLON, SOLD_BY_COLON = "Item Sold:", "Item Purchased:", "Purchased By:", "Sold By:"
SALE_PRICE_COLON, DEPOSIT_COLON, AUCTION_HOUSE_CUT_COLON, AMOUNT_RECEIVED_COLON = "Sale Price:", "Deposit:", "Cut:", "Received:"
AMOUNT_PAID_COLON, AUCTION_INVOICE_PENDING_FUNDS_COLON = "Paid:", "Pending:"
AUCTION_INVOICE_FUNDS_NOT_YET_SENT, AUCTION_INVOICE_FUNDS_DELAY = "Not sent yet", "Arrives at %s"
AUCTION_MAIL_ITEM_STACK, AUCTION_HOUSE_MAIL_MULTIPLE_SELLERS, AUCTION_HOUSE_MAIL_MULTIPLE_BUYERS = "%s (%d)", "Many sellers", "Many buyers"
strtrim = function(words) return string.match(words, "^%s*(.-)%s*$") end
SecondsToTime = function(seconds) return seconds / 3600 .. " Hr" end
GameTime_GetFormattedTime = function(hour, minute) return hour .. ":" .. minute end

local wallet, letters, sending, invoice = 1000, {}, {}, nil
function GetMoney() return wallet end
function GetInboxNumItems() return #letters, #letters end
function GetInboxHeaderInfo(index)
    local l = letters[index]
    return l.package, "paper", l.sender, l.subject, l.money or 0, l.cod or 0, l.days or 20, l.items, l.read, false, false, true, l.official
end
function GetInboxText() return "", nil, nil, false, invoice ~= nil end
function GetInboxInvoiceInfo() return unpack(invoice, 1, 12) end
function GetInboxItem() return "Thing", 1, 1, 3, 1 end
function GetSendMailItem() return "Thing", 1, 1, 3, 1 end
function GetSendMailPrice() return 30 end
function HasSendMailItem(index) return sending[index] end

local hooks = {}
function hooksecurefunc(object, name, fn)
    if fn then
        hooks[object.name .. "." .. name] = fn
    else
        hooks[object] = name
    end
end

local links, laid, chained, texts = {}, {}, nil, {}
local function text()
    local label = newObject("label")
    texts[#texts + 1] = label
    return label
end
local function quiet(table)
    return setmetatable(table, { __index = function() return noop end })
end
local settings = { mail = "ffxiv", mailIcons = "xiv", money = "coins" }
local sums = { newObject("gold"), newObject("silver"), newObject("copper") }
local handlers = {}

local ns = {
    text = function(words) return words end,
    setting = function(key) return settings[key] end,
    park = function(region) region.parked = true end,
    loadFont = noop, watchFonts = noop,
    on = function(event, fn) handlers[#handlers + 1] = { event, fn } end,
    Window = quiet({ FIELD_PAD = 4, text = text, ink = function(label, color) label.color = color end,
        cut = function() return newObject("cut") end, tiled = function() return newObject("tile") end, line = function() return newObject("line") end,
        item = function() return newObject("cell") end }),
    GameWindow = quiet({ MONEY = { color = { 1, 1, 1 } }, BUTTON = { off = { 0, 0, 0 } }, TAB = { middle = 12 },
        dress = function(frame) return { face = newObject("face"), title = newObject("title"), frame = frame } end,
        dressButton = function(button) return { button = button } end,
        dressTab = function(button) return { button = button, parent = button } end,
        dressField = function() return { back = {}, ring = {} } end,
        dressPages = function() return {} end,
        pile = function() return newObject("pile") end,
        newCount = function() return { fs = newObject("count") } end,
        layout = function(skin, width, height, title) laid[skin.frame] = { width = width, height = height, title = title } end,
        chainRows = function(rows) chained = rows end,
        steerCursor = function(button, way, target) links[button] = links[button] or {}; links[button][way] = target end }),
    ItemSlot = quiet({ CELL = 44, newRowIcon = function() return { layers = { newObject("layer") }, frame = newObject("frame") } end,
        paintRowIcon = function(art, icon) art.painted = icon end }),
    MoneyField = quiet({ HEIGHT = 20, boxes = function() return { unpack(sums) } end, dress = function() return {} end }),
    SlotCursor = quiet({}),
    Money = { GIL = "%s gil", text = tostring, signed = tostring, count = function(copper) return copper .. " counted" end },
    MenuView = { PARTS = { radio = {} }, draw = { image = function() return newObject("image") end } },
    GlowText = { set = function(label, words) label.fs.text = words; texts[#texts + 1] = label.fs end },
}

OpenMailFrame.OpenMailAttachments = {}
MailFrame.trialError = newObject("trial")
OpenMailMoneyButton.icon = newObject("icon")
InboxFrame.pageNum = 1
function OpenMailFrame:IsValidMailID() return true end
for index = 1, 7 do
    _G["MailItem" .. index].Button.index = index
end
for index = 8, 12 do
    _G["SendMailAttachment" .. index]:Hide()
end
MailFrame.activeSubFrame = InboxFrame
SendMailFrame:Hide()

for _, file in ipairs({ "Letter", "LetterEditor", "Mail" }) do
    assert(loadfile(dir .. "/" .. file .. ".lua"))("XIVForever", ns)
end
local letter, editor, mail = ns.Letter, ns.LetterEditor, ns.Mail
mail.setup()

local function written(words)
    for _, label in ipairs(texts) do
        if label.text == words and label.shown then
            return label
        end
    end
end

eq("a parcel shows a gift", letter.kind({ items = 2, money = 5 }), "gift")
eq("money alone shows coins", letter.kind({ items = 0, money = 5 }), "money")
eq("words alone show a letter", letter.kind({ items = 0, money = 0 }), "letter")
eq("customer support has its own", letter.kind({ items = 2, money = 5, official = true }), "official")

letters = {
    { sender = "Thalendris", subject = "Potions", items = 2, package = "potion" },
    { subject = "No sender", days = 0.5, read = true },
    { sender = "Lorelae", subject = "Sword", items = 1, cod = 5000, package = "sword" },
}
for index = 4, 7 do
    _G["MailItem" .. index].Button:Hide()
end
hooks["InboxFrame.Update"]()
MailFrame:Show()
hooks.MailFrameTab_OnClick()
eq("the mailbox is the moogles'", laid[MailFrame].title, "Moogle Delivery Service")
check("the count of letters", written("3/100") ~= nil)
eq("the cursor's rows", #chained, 3)
check("a letter without a sender says so", written("Unknown") ~= nil)
check("the days left", written("20 Days") ~= nil)
eq("the last day is red", written("12 Hr").color[1] > written("12 Hr").color[2], true)
eq("a read letter is dim", written("No sender").color[1], mail.READ)
eq("C.O.D. beyond the purse is red", written("C.O.D. 5000").color, mail.SHORT)
wallet = 9000
hooks["InboxFrame.Update"]()
eq("C.O.D. within the purse is not", written("C.O.D. 5000").color, mail.CREAM)

local function open(index, count)
    InboxFrame.openMailID = index
    local buttons = {}
    for at = 1, count do
        buttons[at] = newObject("slot" .. at)
        buttons[at].id = at
    end
    OpenMailFrame.activeAttachmentButtons = buttons
    OpenMailMoneyButton.shown = (letters[index].money or 0) > 0
    links = {}
    hooks["OpenMailFrame.Update"]()
    return buttons
end

local take = nil
local function takes()
    for button in pairs(links) do
        if button.text == "Take All" then
            take = button
        end
    end
    return take
end

local buttons = open(1, 2)
eq("the title is the subject", laid[OpenMailFrame].title, "Potions")
eq("a small letter's height", laid[OpenMailFrame].height, letter.BOX.height)
check("Take All is there", takes() ~= nil and take.enabled)
eq("down from an item is Take All", links[buttons[1]].DOWN, take)
eq("up from Take All is the first item", links[take].UP, buttons[1])
eq("right goes to the next item", links[buttons[1]].RIGHT, buttons[2])
eq("and stops at the last", links[buttons[2]].RIGHT, true)

buttons = open(3, 1)
eq("C.O.D. can't be taken all at once", take.enabled, false)
eq("so down is Delete or Return", links[buttons[1]].DOWN, OpenMailFrame.DeleteButton)
check("the amount owed", written("C.O.D.  5000") ~= nil)

letters[4] = { sender = "Lorelae", subject = "All", items = 12, money = 70 }
buttons = open(4, 12)
eq("a second row and the money below it", laid[OpenMailFrame].height, letter.BOX.height + letter.SLOTS.height + letter.MONEY.row)
eq("down goes to the second row", links[buttons[2]].DOWN, buttons[11])
eq("the last item leads to the money", links[buttons[12]].RIGHT, OpenMailMoneyButton)

check("coins stand on their own", written("70") ~= nil and written("gil") == nil)
settings.money = "gil"
open(4, 12)
check("gil has its word beside it", written("70 counted") ~= nil and written("gil") ~= nil)
settings.money = "coins"

letters[5] = { sender = "Auction House", subject = "Sold", money = 999 }
invoice = { "seller", "Linen Cloth", "Thalendris", 2400, 2500, 50, 100, nil, nil, nil, 20, false }
open(5, 0)
check("what was sold", written("Item Sold: Linen Cloth (20)") ~= nil)
check("who bought it", written("Purchased By: Thalendris") ~= nil)
check("the cut", written("- 100") ~= nil)
check("price, deposit and cut add up", written("2350") ~= nil)
invoice = { "buyer", "Linen Cloth", nil, 2400, 2500, 0, 0, nil, nil, nil, 1, false }
open(5, 0)
check("what was bought", written("Item Purchased: Linen Cloth") ~= nil)
check("from several", written("Sold By: Many sellers") ~= nil)
eq("a bought item has no cut", written("- 100"), nil)
invoice = { "seller_temp_invoice", "Linen Cloth", "Thalendris", 2400, 2500, 50, 100, nil, 14, 30, 1, false }
open(5, 0)
check("money still on its way", written("Pending:") ~= nil and written("Arrives at 14:30") ~= nil)

MailFrame.activeSubFrame = SendMailFrame
SendMailFrame:Show()
SendMailSendMoneyButton.checked = true
hooks.SendMailFrame_Update()
eq("the page's height", laid[MailFrame].height, editor.BOX.height)
eq("right from the first row is the money", links[SendMailAttachment5].RIGHT, sums[1])
eq("and back", links[sums[1]].LEFT, SendMailAttachment5)
eq("right from the second row is Send Money", links[SendMailAttachment7].RIGHT, SendMailSendMoneyButton)
eq("down goes to the second row", links[SendMailAttachment4].DOWN, SendMailAttachment7)
eq("then to Send", links[SendMailAttachment7].DOWN, SendMailMailButton)
eq("down from the copper is Send Money", links[sums[3]].DOWN, SendMailSendMoneyButton)
eq("which leads down to C.O.D.", links[SendMailSendMoneyButton].DOWN, SendMailCODButton)
eq("up from Send is C.O.D.", links[SendMailMailButton].UP, SendMailCODButton)
for index = 8, 12 do
    _G["SendMailAttachment" .. index]:Show()
end
SendMailCODButton.enabled = false
SendMailMailButton.enabled = false
hooks.SendMailFrame_Update()
eq("a third row of slots", laid[MailFrame].height, editor.BOX.height + editor.BOX.row)
eq("down goes there", links[SendMailAttachment9].DOWN, SendMailAttachment12)
eq("nothing below while Send is off", links[SendMailAttachment12].DOWN, true)
eq("nor below Send Money", links[SendMailSendMoneyButton].DOWN, true)
check("postage", written("Postage: 30") ~= nil)
wallet = 10
hooks.SendMailFrame_Update()
eq("postage beyond the purse is red", written("Postage: 30").color, editor.SHORT)

settings.mail = "default"
check("the settings say when it is off", mail.needs() ~= nil)

print(failed and "FAILED" or "mail: ok")
os.exit(failed and 1 or 0)
