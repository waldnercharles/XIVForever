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
function methods:GetHeight() return 24 end
function methods:GetFrameLevel() return 1 end
function methods:SetAttribute(key, value) self[key] = value end
function methods:SetAlpha(alpha) self.alpha = alpha end
function methods:SetPoint(_, _, _, _, y) self.y = y end
function methods:SetParent(parent) self.parent = parent end
function methods:GetParent() return self.parent end
function methods:GetID() return self.id end
function methods:GetName() return self.name end
function methods:GetFontString() return self.Label end
function methods:GetNormalTexture() return self.Normal end
function methods:GetRegions() end
function methods:GetObjectType() return "Frame" end
function methods:CreateTexture() return newObject("texture") end
function methods:HookScript(script, fn)
    local before = self.scripts[script]
    self.scripts[script] = before and function(...)
        before(...)
        fn(...)
    end or fn
end
function methods:SetScript(script, fn) self.scripts[script] = fn end
function methods:Click(key) self.scripts.OnClick(self, key or "LeftButton") end

setmetatable(_G, { __index = function(_, name)
    if type(name) == "string" and (string.find(name, "Mail") or string.find(name, "^Inbox") or string.find(name, "Stationery")) then
        local object = newObject(name)
        rawset(_G, name, object)
        return object
    end
end })

local named, made = {}, {}
function CreateFrame(kind, name, parent)
    local frame = newObject(name or "made")
    frame.parent = parent
    if kind == "Button" then
        made[#made + 1] = frame
    end
    if name then
        named[name] = frame
    end
    return frame
end
local fighting, padded = true, false
function InCombatLockdown() return fighting end
InputUtil = { IsGamepadUIEnabled = function() return padded end }
SmartNavigation = { name = "SmartNavigation", active = nil, currentButton = nil }
function SmartNavigation:GetActiveFrame() return self.active end
function SmartNavigation:SetTargetButtonForFrame(_, button) self.currentButton = button end
function SmartNavigation:RefreshButtonGroups() end
function SmartNavigation_ClearIgnoreStatus() end
function UnitName() return "Xivtest" end
function PlaySound() end
function FormatShortDate(day, month, year) return month .. "/" .. day .. "/" .. year end
function tDeleteItem(list, item)
    for index = #list, 1, -1 do
        if list[index] == item then
            table.remove(list, index)
        end
    end
end
time, date = os.time, os.date
MAIL_MULTIPLE_ITEMS, OPEN_ALL_MAIL_BUTTON, DELETE, ATTACHMENTS_MAX_SEND = "Several items", "Open All", "Delete", 12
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
    return l.package, "paper", l.sender, l.subject, l.money or 0, l.cod or 0, l.days or 20, l.items, l.read, false, false, not l.npc,
        l.official
end
function GetInboxText() return "", nil, nil, false, invoice ~= nil end
function GetInboxInvoiceInfo() return unpack(invoice, 1, 12) end
function GetInboxItem() return "Thing", 1, 1, 3, 1 end
function GetSendMailItem() return "Thing", 1, 1, 3, 1 end
function GetSendMailItemLink(index) return "link" .. index end
function GetSendMailMoney() return sending.money or 0 end
function GetSendMailCOD() return sending.cod or 0 end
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

local claims, asked, saved = {}, nil, {}
local ns = {
    MEDIA = "", text = function(words) return words end, sense = function(words) return words end,
    charDB = function() return saved end,
    setting = function(key) return settings[key] end,
    park = function(region) region.parked = true end, unpark = function(region) region.parked = false end,
    Binds = { claim = function(name, keys) claims[name] = keys end, release = function(name) claims[name] = nil end },
    Ask = { open = function(question) asked = question end, shown = function() return asked ~= nil end, cancel = function() asked = nil end },
    Layout = { pixels = function() return 1 end, snap = function(units) return units end, align = noop },
    loadFont = noop, watchFonts = noop,
    on = function(event, fn) handlers[#handlers + 1] = { event, fn } end,
    Window = quiet({ FIELD_PAD = 4, text = text, ink = function(label, color) label.color = color end,
        cut = function() return newObject("cut") end, tiled = function() return newObject("tile") end, line = function() return newObject("line") end,
        item = function() return newObject("cell") end, label = text, band = function() return {} end,
        thumb = function() return newObject("thumb") end, put = function(region, _, _, y) region.y = y end }),
    Field = { TEXT = { color = { 1, 1, 1 } }, new = function() return {} end, put = noop, plate = function() return { back = {}, ring = {} } end },
    GameWindow = quiet({ MONEY = { color = { 1, 1, 1 } }, BUTTON = { off = { 0, 0, 0 } }, TAB = { middle = 12 },
        dress = function(frame) return { face = newObject("face"), title = newObject("title"), frame = frame } end,
        dressButton = function(button) return { button = button } end,
        dressTab = function(button) return { button = button, parent = button } end,
        dressPages = function() return {} end,
        dressPanel = function(panel) return { face = newObject("face"), frame = panel } end, addTitleLine = noop, BAR = { height = 24 },
        newBar = function() return text() end,
        newTab = function(parent) return { parent = parent, label = text() } end,
        paintTab = function(tab, on) tab.on = on end,
        watchEnabled = function(_, paint) paint(true) end,
        pile = function() return newObject("pile") end,
        newCount = function() return { fs = text() } end,
        layout = function(skin, width, height, title) laid[skin.frame] = { width = width, height = height, title = title } end,
        chainRows = function(rows) chained = rows end,
        steerCursor = function(button, way, target) links[button] = links[button] or {}; links[button][way] = target end,
        linkRow = function(row, above, below, after)
            for index, button in ipairs(row) do
                links[button] = { LEFT = row[index - 1] or true, RIGHT = row[index + 1] or after or true,
                    UP = above[index] or above[#above] or true, DOWN = below[index] or below[#below] or true }
            end
        end }),
    ItemSlot = quiet({ CELL = 44, newRowIcon = function() return { layers = { newObject("layer") }, frame = newObject("frame") } end,
        paintRowIcon = function(art, icon) art.painted = icon end }),
    MoneyField = quiet({ HEIGHT = 20, boxes = function() return { unpack(sums) } end, dress = function() return {} end }),
    SlotCursor = quiet({}),
    Money = { GIL = "%s gil", text = tostring, signed = tostring, count = function(copper) return copper .. " counted" end },
    MenuView = { PARTS = { radio = {} }, draw = { image = function() return newObject("image") end, placeCenter = noop } },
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

for _, file in ipairs({ "ListView", "Letter", "LetterEditor", "MailRow", "MailList", "SentMail", "Mail" }) do
    assert(loadfile(dir .. "/" .. file .. ".lua"))("XIVForever", ns)
end
local letter, editor, mail, mailRow, list, sent = ns.Letter, ns.LetterEditor, ns.Mail, ns.MailRow, ns.MailList, ns.SentMail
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
eq("a read letter is dim", written("No sender").color[1], mailRow.READ)
eq("C.O.D. beyond the purse is red", written("C.O.D. 5000").color, mailRow.SHORT)
wallet = 9000
hooks["InboxFrame.Update"]()
eq("C.O.D. within the purse is not", written("C.O.D. 5000").color, mailRow.CREAM)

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

local function fire(event)
    for _, handler in ipairs(handlers) do
        if handler[1] == event then
            handler[2]()
        end
    end
end

local function shownRows()
    local found = {}
    for _, button in ipairs(made) do
        if button.type == "macro" and button.shown then
            found[#found + 1] = button
        end
    end
    return found
end

local function shownWords(words)
    local found = 0
    for _, label in ipairs(texts) do
        found = found + (label.text == words and label.shown and 1 or 0)
    end
    return found
end

letters = {
    { sender = "Lorelae", subject = "First", read = true, items = 1 },
    { sender = "Auction House", subject = "Sold", npc = true, read = true },
    { sender = "Thalendris", subject = "Second" },
    { sender = "Customer Support", subject = "Hello", official = true },
    { sender = "Xivtest", subject = "Came back", npc = true, read = true },
    { sender = "Lorelae", subject = "Third", read = true },
    { sender = "Lorelae", subject = "Fourth", read = true },
    { sender = "Lorelae", subject = "Fifth", read = true },
    { sender = "Lorelae", subject = "Sixth" },
}
eq("your own letter came back from a player", letter.from(letter.describe(5)), "player")
eq("the auction house is no player", letter.from(letter.describe(2)), "world")
eq("customer support is staff", letter.from(letter.describe(4)), "staff")

InboxFrame.openMailID = 0
MailFrame.activeSubFrame = InboxFrame
InboxFrame:Show()
OpenMailFrame:Hide()
fighting, padded, links = false, true, {}
SmartNavigation.active = MailFrame
MailFrame.scripts.OnShow()
fire("PLAYER_REGEN_ENABLED")
fire("MAIL_INBOX_UPDATE")
local rows = shownRows()
eq("the whole list's height", laid[MailFrame].height, list.BOX.height)
check("the game's rows step aside", MailItem1.parked and MailItem7.parked)
eq("every player letter in one list", #rows, 7)
eq("unopened first", rows[1].macrotext, "/click MailItem3Button")
eq("a letter two pages away turns the page", rows[2].macrotext, "/click XIVMailF\n/click MailItem2Button")
eq("then the opened ones", rows[3].macrotext, "/click MailItem1Button")
check("under their headers", shownWords("Unopened") == 1 and shownWords("Opened") == 1)
eq("the header and two rows above it", rows[3].y, 2 * 24 + 2 * mailRow.BOX.height)
eq("the cursor starts on the first letter", SmartNavigation.currentButton, rows[1])
eq("up from it is New", links[rows[1]].UP, named[list.LETTER])
eq("down is the next letter", links[rows[1]].DOWN, rows[2])
eq("the last row is the end", links[rows[7]].DOWN, true)
eq("LB is the tab before", claims[list.CLAIM].PADLSHOULDER, list.BEFORE)
eq("Y writes a letter", claims[list.CLAIM].PAD4, list.LETTER)
check("the letters and the room for them", shownWords("9/100") > 0)
MailFrame.activeSubFrame = SendMailFrame
named[list.INBOX].shown = true
local holder = named[list.LETTER].parent
holder:Hide()
MailFrame.TabIndicators:Show()
list.keys()
eq("while you write, LB goes back to the letters", claims[list.CLAIM].PADLSHOULDER, list.INBOX)
eq("and Y is left alone", claims[list.CLAIM].PAD4, nil)
holder:Show()
MailFrame.activeSubFrame = InboxFrame

InboxFrame.pageNum = 2
hooks["InboxFrame.Update"]()
eq("and back from the second page", rows[1].macrotext, "/click XIVMailB\n/click MailItem3Button")

InboxFrame.openMailID = 9
OpenMailFrame:Show()
letters[9].read = true
rows[2].scripts.PostClick()
hooks["InboxFrame.Update"]()
eq("an open letter keeps its place", rows[2].macrotext, "/click MailItem2Button")
SmartNavigation.currentButton = named[list.LETTER]
InboxFrame.openMailID = 0
OpenMailFrame:Hide()
hooks["InboxFrame.Update"]()
eq("closed, it is with the opened ones", rows[7].macrotext, "/click MailItem2Button")
eq("and the cursor stays where it was, on the next letter", SmartNavigation.currentButton, rows[2])
SmartNavigation.currentButton = rows[7]

letters[9] = nil
hooks["InboxFrame.Update"]()
eq("a deleted letter's row leads to the last one", SmartNavigation.currentButton, rows[6])

named[list.AFTER]:Click()
rows = shownRows()
eq("the next tab", #rows, 1)
eq("holds the auction house", rows[1].macrotext, "/click XIVMailB\n/click MailItem2Button")
eq("the cursor is on its first letter", SmartNavigation.currentButton, rows[1])
named[list.AFTER]:Click()
named[list.AFTER]:Click()
eq("past the last tab is the first", #shownRows(), 6)

local filter = nil
for _, button in ipairs(made) do
    if links[button] and links[button].RIGHT == true and links[button].LEFT ~= true then
        filter = button
    end
end
filter:Click()
eq("the filter keeps unopened letters and parcels", #shownRows(), 2)
filter:Click()

letters = {}
for index = 1, mail.ROOM do
    letters[index] = { sender = "Lorelae", subject = "Letter " .. index }
end
InboxFrame.pageNum = 1
hooks["InboxFrame.Update"]()
rows = shownRows()
eq("a hundred letters", #rows, mail.ROOM)
check("the last one's macro fits", #rows[mail.ROOM].macrotext <= 255)
letters = {}
hooks["InboxFrame.Update"]()
eq("no letters", #shownRows(), 0)
check("say so", shownWords("You have no letters.") > 0)

mailRow.tip = noop
letters = { { sender = "Lorelae", subject = "First" }, { sender = "Lorelae", subject = "Second" } }
MailFrame.scripts.OnShow()
SmartNavigation.currentButton = named[list.LETTER]
named[list.LETTER].scripts.OnEnter()
fire("MAIL_INBOX_UPDATE")
rows = shownRows()
eq("letters that arrive take the cursor from the toolbar", SmartNavigation.currentButton, rows[1])
MailFrame.scripts.OnShow()
rows[1].scripts.OnEnter()
SmartNavigation.currentButton = named[list.LETTER]
named[list.LETTER].scripts.OnEnter()
fire("MAIL_INBOX_UPDATE")
eq("unless you went there from a letter", SmartNavigation.currentButton, named[list.LETTER])
letters = {}
hooks["InboxFrame.Update"]()

sending = { true, true, money = 250 }
hooks.SendMail("Lorelae", "Potions")
fire("MAIL_FAILED")
eq("a letter that failed isn't kept", saved.sentMail, nil)
for index = 1, sent.MOST + 1 do
    hooks.SendMail("Lorelae " .. index, "Potions")
    fire("MAIL_SEND_SUCCESS")
end
eq("the last twenty letters", #saved.sentMail, sent.MOST)
eq("the newest first", saved.sentMail[1].to, "Lorelae 21")
eq("with what was in it", #saved.sentMail[1].items, 2)

sent.toggle(named[list.LETTER])
check("the history opens", sent.shown() and laid[named[sent.CLOSE].parent].title == "Sent Letter History")
check("B closes it, and the list lets its keys go", claims[sent.CLAIM].PAD2 == sent.CLOSE and claims[list.CLAIM] == nil)
eq("one row a letter", #chained, sent.MOST)
chained[1]:Click()
eq("and its two items and money", #chained, sent.MOST + 3)
check("an item with its count", shownWords("Thing ×3") == 2)
chained[1]:Click()
eq("closed again", #chained, sent.MOST)
chained[2]:Click("RightButton")
eq("a right-click asks first", asked.text, "Delete this entry?")
local yes = asked.yes
asked = nil
yes()
eq("then the letter is gone", #saved.sentMail, sent.MOST - 1)
eq("that one", saved.sentMail[2].to, "Lorelae 19")
named[sent.CLOSE]:Click()
check("B leaves the history", not sent.shown() and claims[sent.CLAIM] == nil and claims[list.CLAIM] ~= nil)

for index = 1, 7 do
    _G["MailItem" .. index].Button:Hide()
end
fire("PLAYER_REGEN_DISABLED")
fighting = true
eq("in a fight it is a page again", laid[MailFrame].height, mail.BOX.height)
check("with the game's rows", not MailItem1.parked and not MailItem7.parked)
eq("and the game's keys", claims[list.CLAIM], nil)

settings.mail = "default"
check("the settings say when it is off", mail.needs() ~= nil)

print(failed and "FAILED" or "mail: ok")
os.exit(failed and 1 or 0)
