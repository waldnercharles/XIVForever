local dir = arg[1]
local failed = false

local function check(label, ok)
    print((ok and "ok   " or "FAIL ") .. label)
    if not ok then
        failed = true
    end
end

local methods = {}
local noop = function() end

local made = 0
local shows = 0
local density = 10

local function newObject(kind, name, parent)
    made = made + 1
    local o = { _ = { kind = kind, name = name, parent = parent, shown = kind ~= "Frame" and kind ~= "Button", alpha = 1,
        scripts = {}, events = {}, width = 0, height = 0, points = {}, made = made } }
    if kind == "Frame" or kind == "Button" then
        o._.shown = true
    end
    return setmetatable(o, { __index = function(_, k)
        return methods[k] or (type(k) == "string" and k:match("^%u") and noop) or nil
    end })
end

function methods:SetScript(k, fn) self._.scripts[k] = fn end
function methods:GetScript(k) return self._.scripts[k] end
function methods:HookScript(k, fn) self._.scripts[k] = fn end
function methods:Show()
    if not self._.shown then
        shows = shows + 1
        self._.shownAt = shows
    end
    self._.shown = true
end
function methods:Hide() self._.shown = false end
function methods:IsShown() return self._.shown end
function methods:SetShown(v) self._.shown = v and true or false end
function methods:GetName() return self._.name end
function methods:SetAlpha(a) self._.alpha = a end
function methods:GetAlpha() return self._.alpha or 1 end
function methods:EnableMouse(v) self._.mouse = v end
function methods:IsMouseEnabled() return self._.mouse == true end
function methods:SetSize(w, h) self._.width, self._.height = w, h end
function methods:SetWidth(w) self._.width = w end
function methods:GetWidth() return self._.width end
function methods:GetHeight() return self._.height end
function methods:GetSize() return self._.width, self._.height end
function methods:GetEffectiveScale() return 1 end
function methods:SetPoint(p, rel, relPoint, x, y) self._.points[p] = { rel, relPoint, x, y } end
function methods:ClearAllPoints() self._.points = {} end
function methods:SetAllPoints() self._.allPoints = true end
function methods:SetFont(file, size) self._.file, self._.size = file, size return true end
function methods:SetText(t)
    self._.text = t
    self._.gradient = nil
    self._.laidOut = false
end
function methods:GetText() return self._.text end
function methods:SetTextColor(r, g, b, a) self._.color = { r, g, b, a } end
function methods:GetStringWidth() return #(self._.text or "") * (self._.size or 12) / 2 end
function methods:GetWrappedWidth() return self:GetStringWidth() end
function methods:SetSpacing(spacing) self._.spacing = spacing end
function methods:GetStringHeight()
    local _, breaks = string.gsub(self._.text or "", "\n", "")
    return (breaks + 1) * (self._.size or 12) + breaks * (self._.spacing or 0)
end
function methods:SetClipsChildren(clips) self._.clips = clips end
function methods:GetNumLines()
    self._.laidOut = true
    local perLine = math.floor(self._.width / ((self._.size or 12) / 2))
    local lines = 0
    for line in string.gmatch((self._.text or "") .. "\n", "(.-)\n") do
        lines = lines + math.max(1, math.ceil(#line / perLine))
    end
    return lines
end
function methods:SetAlphaGradient(start, length)
    assert(length > 0, "length must be greater than 0")
    if not self._.laidOut then
        return false
    end
    self._.gradient = { start, length }
    return start < #(self._.text or "")
end
function methods:SetTexture(t) self._.texture = t end
function methods:RegisterEvent(e) self._.events[e] = true end
function methods:UnregisterEvent(e) self._.events[e] = nil end
function methods:UnregisterAllEvents() self._.events = {} end
function methods:IsEventRegistered(e) return self._.events[e] == true end
function methods:CreateTexture(_, layer, _, sublevel)
    local t = newObject("Texture", nil, self)
    t._.layer, t._.sublevel = layer, sublevel
    return t
end
function methods:CreateFontString() return newObject("FontString", nil, self) end
function methods:CreateAnimationGroup() return newObject("AnimationGroup", nil, self) end
function methods:CreateAnimation() return newObject("Animation", nil, self) end
function methods:GetChildren() return self._.child end
function methods:GetScale() return 1 end
function methods:SetDrawLayer(layer, sublevel) self._.layer, self._.sublevel = layer, sublevel end
function methods:DisableDrawLayer(layer) self._.hiddenLayer = layer end
function methods:EnableDrawLayer(layer) if self._.hiddenLayer == layer then self._.hiddenLayer = nil end end
function methods:SetFrameLevel(level) self._.level = level end
function methods:GetFrameLevel() return self._.level or 0 end
function methods:GetLeft() return self._.left or 0 end
function methods:GetTop() return self._.top or 0 end
function methods:GetParent() return self._.parent end

local events = {}
CreateFrame = function(kind, name, parent)
    local o = newObject(kind, name, parent)
    if name then
        _G[name] = o
    end
    events[#events + 1] = o
    return o
end
CreateColor = function() return {} end
UIParent = newObject("Frame", "UIParent")
UIParent._.height, UIParent._.width = 1080, 1920
function UIParent:GetHeight() return 1080 end
local now = 100
GetTime = function() return now end
local fighting = false
InCombatLockdown = function() return fighting end
securecallfunction = function(fn, ...) return fn(...) end
Enum = { PlayerInteractionType = { Gossip = 3, QuestGiver = 4, Binder = 5 }, TooltipDataLineType = { SellPrice = 11 } }
TooltipDataProcessor = { AddLinePreCall = function() end }
local talking = false
C_PlayerInteractionManager = { IsInteractingWithNpcOfType = function() return talking end }
local timers = {}
C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end }
local function advance(seconds)
    now = now + seconds
    local due = {}
    for i = #timers, 1, -1 do
        if timers[i].at <= now then
            due[#due + 1] = table.remove(timers, i)
        end
    end
    for i = #due, 1, -1 do
        due[i].fn()
    end
end
GameTooltip = newObject("Frame", "GameTooltip")
ChatBubbleFont = {}
C_AddOns = { IsAddOnLoaded = function(name) return name == "DialogueUI" and _G.dialogueUILoaded end }
C_CreatureInfo = { GetCreatureTypeInfo = function(id) return ({ [9] = { name = "Mechanical" }, [3] = { name = "Demon" } })[id] end }
local prices = {}
C_Item = {
    GetItemQualityColor = function() return 1, 1, 1, "ffffffff" end,
    GetItemInfo = function(link) return link, link, 2, 10, 10, "Armor", "Mail", 1, "", 1, prices[link] end,
}
GetMoneyString = function(money) return money .. "c" end
GOLD_AMOUNT_SYMBOL, SILVER_AMOUNT_SYMBOL, COPPER_AMOUNT_SYMBOL = "g", "s", "c"
local questID = 7
GetQuestID = function() return questID end
C_QuestLog = { GetLogIndexForQuestID = function() return nil end, GetNumQuestLogEntries = function() return 5, 3 end, GetInfo = function() return { level = 30 } end }
BreakUpLargeNumbers = function(n)
    return (string.gsub(string.reverse(string.gsub(string.reverse(tostring(n)), "(%d%d%d)", "%1,")), "^,", ""))
end
local mapFiles = {}
for i = 1, 12 do
    mapFiles[i] = 1000 + i
end
C_Map = {
    GetBestMapForUnit = function() return 1429 end,
    GetMapArtLayers = function() return { { layerWidth = 1002, layerHeight = 668, tileWidth = 256, tileHeight = 256 } } end,
    GetMapArtLayerTextures = function() return mapFiles end,
    GetPlayerMapPosition = function() return { GetXY = function() return 0.4, 0.6 end } end,
}
UnitIsUnit = function() return false end
UnitIsPlayer = function() return false end
issecretvalue = nil

local calls = {}
local function record(name)
    return function(...)
        calls[#calls + 1] = { name, ... }
    end
end
local function called(name, a)
    for _, c in ipairs(calls) do
        if c[1] == name and (a == nil or c[2] == a) then
            return true
        end
    end
    return false
end

local npc = { exists = true, name = "Ruuj Skogur", guid = "Creature-0-1-2-3-4-5", kind = "Humanoid", secrets = {} }
UnitExists = function() return npc.exists end
UnitName = function() return npc.name end
UnitGUID = function() return npc.guid end
UnitCreatureType = function() return npc.kind end

local gossip = { text = "", options = {}, available = {}, active = {}, force = false }
C_GossipInfo = {
    GetText = function() return gossip.text end,
    GetOptions = function() return gossip.options end,
    GetAvailableQuests = function() return gossip.available end,
    GetActiveQuests = function() return gossip.active end,
    ForceGossip = function() return gossip.force end,
    SelectOptionByIndex = record("SelectOptionByIndex"),
    SelectAvailableQuest = record("SelectAvailableQuest"),
    SelectActiveQuest = record("SelectActiveQuest"),
    CloseGossip = record("CloseGossip"),
    SelectOption = record("SelectOption"),
}
GameEvent = { internal = { GOSSIP_CONFIRM = true, QUEST_ACCEPT_CONFIRM = true, CONFIRM_BINDER = true,
    CONFIRM_TALENT_WIPE = true, GOSSIP_ENTER_CODE = true } }
function GameEvent.UnregisterInternalEvent(event) GameEvent.internal[event] = nil end
C_PlayerInteractionManager.ConfirmationInteraction = record("ConfirmationInteraction")
C_PlayerInteractionManager.ClearInteraction = record("ClearInteraction")
ConfirmAcceptQuest = record("ConfirmAcceptQuest")
ConfirmTalentWipe = record("ConfirmTalentWipe")
GetMoney = function() return 100000 end
MAX_QUESTS = 20
QUEST_ACCEPT = "%s is starting the quest \"%s\". Accept?"
QUEST_ACCEPT_LOG_FULL = "%s is starting the quest \"%s\", but your log is full."
CONFIRM_BINDER = "Make %s your new home?"
CONFIRM_TALENT_WIPE_1 = "Unlearn all your talents?"

local quest = { title = "Kobold Camp Cleanup", text = "", objectives = "", progress = "", reward = "", greeting = "",
    completable = false, choices = {}, rewards = {}, required = {}, money = 0, rewardMoney = 0, xp = 0, pvp = false,
    auto = false, active = {}, available = {} }
GetTitleText = function() return quest.title end
GetQuestText = function() return quest.text end
GetObjectiveText = function() return quest.objectives end
GetProgressText = function() return quest.progress end
GetRewardText = function() return quest.reward end
GetGreetingText = function() return quest.greeting end
IsQuestCompletable = function() return quest.completable end
GetNumQuestChoices = function() return #quest.choices end
GetNumQuestRewards = function() return #quest.rewards end
GetNumQuestItems = function() return #quest.required end
local function questItem(kind, i)
    return ({ choice = quest.choices, reward = quest.rewards, required = quest.required })[kind][i]
end
GetQuestItemInfo = function(kind, i)
    local item = questItem(kind, i)
    return item.name, item.texture, item.count, item.quality, item.usable ~= false
end
GetQuestItemLink = function(kind, i) return "item:" .. questItem(kind, i).name end
GetQuestMoneyToGet = function() return quest.money end
GetRewardMoney = function() return quest.rewardMoney end
GetRewardXP = function() return quest.xp end
QuestFlagsPVP = function() return quest.pvp end
QuestGetAutoAccept = function() return quest.auto end
QuestIsFromAdventureMap = function() return false end
GetNumActiveQuests = function() return #quest.active end
GetNumAvailableQuests = function() return #quest.available end
GetActiveTitle = function(i) return quest.active[i].title, quest.active[i].complete end
GetActiveQuestID = function(i) return quest.active[i].id end
GetAvailableTitle = function(i) return quest.available[i].title end
GetAvailableQuestInfo = function(i)
    return quest.available[i].trivial == true, 0, quest.available[i].repeatable, false, quest.available[i].id
end
AcceptQuest = record("AcceptQuest")
AcknowledgeAutoAcceptQuest = record("AcknowledgeAutoAcceptQuest")
CloseQuest = record("CloseQuest")
CompleteQuest = record("CompleteQuest")
GetQuestReward = record("GetQuestReward")
SelectActiveQuest = record("SelectActiveQuest")
SelectAvailableQuest = record("SelectAvailableQuest")

local book = { pages = {}, page = 1, title = "A Worn Journal" }
ItemTextGetItem = function() return book.title end
ItemTextGetText = function() return book.pages[book.page] end
ItemTextHasNextPage = function() return book.page < #book.pages end
ItemTextNextPage = record("ItemTextNextPage")
CloseItemText = record("CloseItemText")

local bubbles = {}
C_ChatBubbles = { GetAllChatBubbles = function() return bubbles end }

CustomGossipFrameManager = CreateFrame("Frame", "CustomGossipFrameManager")
GossipFrame = CreateFrame("Frame", "GossipFrame")
QuestFrame = CreateFrame("Frame", "QuestFrame")
ItemTextFrame = CreateFrame("Frame", "ItemTextFrame")
for _, e in ipairs({ "GOSSIP_SHOW", "GOSSIP_CLOSED" }) do CustomGossipFrameManager:RegisterEvent(e) end
GossipFrame:RegisterEvent("QUEST_LOG_UPDATE")
for _, e in ipairs({ "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_FINISHED" }) do
    QuestFrame:RegisterEvent(e)
end
for _, e in ipairs({ "ITEM_TEXT_BEGIN", "ITEM_TEXT_READY", "ITEM_TEXT_CLOSED" }) do ItemTextFrame:RegisterEvent(e) end

local allGivenBack = false
local settings = { dialogue = true, dialogueChoices = "field", dialogueStyles = true, dialogueLines = true, talkScale = 100,
    talkAt = "BOTTOM", talkX = 0, talkY = 27, yellAt = "BOTTOM", yellX = 0, yellY = 27, yellScale = 100,
    balloons = true, dutyScale = 100, rewardUpgrades = true, rewardGil = "off", rewardPick = "glow",
    talkSpeed = "xiv", talkFade = "xiv", talkAuto = "off", talkVoiceType = "letter", talkHighlight = false,
    spokenGreetingFirst = false, spokenGreetings = "always", spokenStop = "accept", money = "coins",
    dialogueIcons = "wow", dialogueLowQuests = true, dialogueLockedLevels = 0, dialogueLockedChains = false,
    dialogueLockedPrereqs = false, listenFight = "hide" }
local locked = { asked = nil, list = {} }
local handlers = {}
local camera = false
local boxOffered = false
local tints = {}
local function slices(parent)
    return { left = parent:CreateTexture(), middle = parent:CreateTexture(), right = parent:CreateTexture() }
end
local claims = {}
local sounds = {}
local ns = {
    GearScore = { markBest = noop },
    MEDIA = "Media\\", NAME = "XIVForever", ICON_CROP = 4 / 64,
    wordFont = function(file) return "Media\\Fonts\\" .. file end,
    setting = function(key) return settings[key] end,
    store = function(key, value) settings[key] = value end,
    borrow = function(tbl, key, value) tbl[key] = value end,
    giveBack = function(tbl, key) tbl[key] = "given back" end,
    giveAllBack = function() allGivenBack = true end,
    QUEST_SCREENS = {},
    QUEST_MAPS = {},
    on = function(event, fn)
        handlers[event] = handlers[event] or {}
        table.insert(handlers[event], fn)
        return true
    end,
    isSecret = function(value) return value ~= nil and npc.secrets[value] or false end,
    ask = function(fn, ...)
        local value = fn(...)
        if value ~= nil and npc.secrets[value] then
            return nil
        end
        return value
    end,
    loadFont = function() return true end,
    Log = { add = noop },
    Layout = { unit = function() return 1 end, width = function() return 1920 end, scale = function() return 1 end,
        pixels = function() return density end, yieldTo = noop,
        place = function(frame, prefix)
            local at = settings[prefix .. "At"]
            frame:ClearAllPoints()
            frame:SetPoint(at, UIParent, at, settings[prefix .. "X"], settings[prefix .. "Y"])
            return 1
        end },
    Pad = { allVariants = function(key) return { key, "SHIFT-" .. key } end, style = function() return "Letters" end },
    Binds = {
        claim = function(name, keys, _, _, _, force) claims[name] = { keys = keys, force = force } end,
        release = function(name) claims[name] = nil end,
    },
    Sounds = setmetatable({}, { __index = function(_, k) return function() sounds[#sounds + 1] = k end end }),
    NPC_ART = { quest = { cell = 128, width = 1024, height = 512, cells = {
        side = { offer = { 0, 0 }, again = { 128, 0 }, report = { 256, 0 }, reportLocked = { 384, 0 },
            offerLocked = { 512, 0 }, againLocked = { 640, 0 } },
    } } },
    QuestMarks = { kind = function() return "side" end, level = function() return 12 end,
        locked = function(unit, above, chains, prereqs)
            locked.asked = { unit, above, chains, prereqs }
            return locked.list
        end },
    DialogueCamera = { start = function() camera = true end, stop = function() camera = false end },
    DutyNav = { box = function(on) boxOffered = on end },
    GlowText = { DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 0.7071, 0.7071 }, { -0.7071, 0.7071 },
        { 0.7071, -0.7071 }, { -0.7071, -0.7071 } } },
    HudMenu = { ART = { file = "ContextMenu", w = 128, h = 128 },
        FRAME = { edge = 16, left = 6, top = 5, right = 6, bottom = 9, pieces = { {}, {}, {}, {}, {}, {}, {}, {}, {} } },
        BAND = { left = {}, rest = {}, cap = 16, inset = 2, alpha = 1 }, TEXT = { 1, 1, 1 }, OFF = { 0.6, 0.6, 0.6 } },
    MenuView = {
        PARTS = { list = {}, cursor = { file = "Cursor", w = 128, h = 128, rect = { 20, 108, 30, 104 } } },
        CELLS = { PADRSTICKAXIS = { 160, 160, 40, 40 } },
        TEXTURES = "Media\\Textures\\Menu\\",
        GLYPH_FILES = { Letters = "ButtonsXbox" },
        GLYPH_TEXTURE_W = 512,
        GLYPH_TEXTURE_H = 256,
        POKE = { reach = 0.088 },
        poke = function() return 0 end,
        draw = {
            image = function(parent) return parent:CreateTexture() end,
            layoutNine = noop,
        },
    },
}

local function fire(event, ...)
    for _, fn in ipairs(handlers[event] or {}) do
        fn(event, ...)
    end
    for _, frame in ipairs(events) do
        local onEvent = frame._.scripts.OnEvent
        if onEvent and frame._.events[event] then
            onEvent(frame, event, ...)
        end
    end
end

ns.Layout.frames = {}
ns.Layout.add = function(prefix, frame) ns.Layout.frames[prefix] = frame end
assert(loadfile(dir .. "/Words.lua"))("XIVForever", ns)
assert(loadfile(dir .. "/Window.lua"))("XIVForever", ns)
ns.Window.tintSlices = function(slice, r) tints[slice] = r end
for _, file in ipairs({ "Money", "Talk", "Choices", "QuestScene", "Journal", "Narrator", "Dialogue", "Balloons" }) do
    assert(loadfile(dir .. "/" .. file .. ".lua"))("XIVForever", ns)
end
local talk, choices, dialogue, narrator, balloons = ns.Talk, ns.Choices, ns.Dialogue, ns.Narrator, ns.Balloons
local journal = ns.Journal
GameTooltip.SetQuestItem = function(_, kind, i) calls[#calls + 1] = { "SetQuestItem", kind, i } end

local function fits40(chunk)
    return #chunk <= 40
end

local text = "One two three. Four five six! Seven eight nine?\n\nA new thought."
local pages = talk.paginate(text, fits40)
local function pageText(i) return string.sub(text, pages[i].first, pages[i].last) end
check("pages break at sentence ends and keep whole sentences together", #pages == 3 and pageText(1) == "One two three. Four five six!"
    and pageText(2) == "Seven eight nine?")
check("a paragraph starts its own page", pageText(3) == "A new thought.")
check("each page knows the sentence it ends on", pages[1].sentence == 2 and pages[2].sentence == 3 and pages[3].sentence == 4)
local long = "This sentence runs on and on and on well past what one page can hold at all."
local split = talk.paginate(long, fits40)
check("a sentence too long for a page splits between words", #split == 2
    and string.sub(long, split[1].first, split[1].last) == "This sentence runs on and on and on well"
    and split[2].sentence == 1 and split[1].sentence == nil)
check("no text makes no pages", #talk.paginate("", fits40) == 0)
check("cleaning drops carriage returns and trailing space and keeps paragraph breaks",
    talk.clean("  Hello\r\n\r\n\r\nthere.  \n  Bye ") == "Hello\n\nthere.\nBye")
check("book HTML becomes plain paragraphs", dialogue.bookText("<HTML><BODY><H1>Title</H1><P>One &amp; two<BR/>three</P></BODY></HTML>")
    == "Title\n\nOne & two\nthree\n\n")

fire("PLAYER_LOGIN")
check("the text box joins HUD Layout at login, at the bottom centre, 27 up",
    ns.Layout.frames.talk == talk.spots.talk and ns.Layout.frames.yell == talk.spots.yell and talk.frame._.points.BOTTOM[2] == "BOTTOM" and talk.frame._.points.BOTTOM[4] == 27
    and not talk.isOpen())
check("the game's gossip, quest and book windows stop hearing their events", not CustomGossipFrameManager:IsEventRegistered("GOSSIP_SHOW")
    and not QuestFrame:IsEventRegistered("QUEST_DETAIL") and not ItemTextFrame:IsEventRegistered("ITEM_TEXT_READY")
    and not GossipFrame:IsEventRegistered("QUEST_LOG_UPDATE"))
check("and events they never had stay off them", not GossipFrame:IsEventRegistered("GOSSIP_SHOW"))

gossip.text = "Greetings, traveler. The kobolds have been a plague on these mines for weeks. Will you help?"
gossip.options = { { name = "Let me browse your goods.", orderIndex = 2 }, { name = "Train me.", orderIndex = 1 } }
gossip.available = { { title = "Kobold Camp Cleanup", questID = 7, repeatable = false } }
gossip.active = { { title = "Wolves Across the Border", questID = 33, isComplete = true } }
talking = true
fire("GOSSIP_SHOW")
check("gossip opens the text box with the NPC's name and words, and the camera comes in", talk.isOpen()
    and talk.frame.name:GetText() == "Ruuj Skogur" and talk.speech.style == "normal" and camera)
check("the keys are claimed above the game's: A, B, the D-pad, Space, Escape and 1 to 9", claims.dialogue ~= nil
    and claims.dialogue.force and claims.dialogue.keys.PAD1 == "XIVForeverDialogueConfirm"
    and claims.dialogue.keys["SHIFT-PAD2"] == "XIVForeverDialogueBack" and claims.dialogue.keys.PADDDOWN == "XIVForeverDialogueDown"
    and claims.dialogue.keys.PADDRIGHT == "XIVForeverDialogueRight"
    and claims.dialogue.keys.SPACE == "XIVForeverDialogueConfirm" and claims.dialogue.keys["9"] == "XIVForeverDialoguePick9")
check("no gem while the text types, and no choices yet", not talk.frame.gem:IsShown() and not choices.isOpen())
XIVForeverDialogueConfirm._.scripts.OnClick()
check("A finishes the typing and the gem asks for one more press", talk.frame.gem:IsShown() and not choices.isOpen())
XIVForeverDialogueConfirm._.scripts.OnClick()
check("then the box gives way to the choices", choices.isOpen() and not talk.isOpen())
local menu = choices.menu
check("quests come first with their marks, one to turn in before one to take, then the options in the game's order, then Cancel",
    menu.items[1].label == "Wolves Across the Border" and menu.items[1].mark[2] == "report"
    and menu.items[2].label == "Kobold Camp Cleanup" and menu.items[2].mark[2] == "offer"
    and menu.items[3].label == "Train me."
    and menu.items[4].label == "Let me browse your goods." and menu.items[5].label == "Cancel"
    and menu.prompt == "What will you do?")
XIVForeverDialogueDown._.scripts.OnClick()
XIVForeverDialogueDown._.scripts.OnClick()
check("the D-pad moves the choice", menu.index == 3)
local box = choices.frame._
check("the window is 400 wide, centred, on 24-unit icon rows", box.width == 400 and box.points.CENTER ~= nil
    and math.abs(box.height - (50.7 + 4.5 * 24 + 39.6)) < 0.01)
settings.dialogueChoices = "band"
dialogue.offer()
check("the cutscene band sits on the screen's bottom and shows four options at a time", box.points.BOTTOM ~= nil
    and box.points.CENTER == nil and math.abs(box.height - (183 + 50)) < 0.01 and menu.index == 3
    and choices.frame.rows[4]:IsShown() and not choices.frame.rows[5]:IsShown())
XIVForeverDialogueDown._.scripts.OnClick()
XIVForeverDialogueDown._.scripts.OnClick()
check("and scrolls to the fifth", menu.index == 5 and menu.first == 2)
XIVForeverDialogueUp._.scripts.OnClick()
XIVForeverDialogueUp._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("A in the band lights the pick, hides the hand and holds before the game hears it", choices.isOpen()
    and choices.picking ~= nil and not choices.frame.cursor:IsShown() and not called("SelectOptionByIndex"))
local ghost = choices.frame.pick.ghost
check("the pick's fading copy shows only while it plays", ghost:IsShown() and ghost._.alpha == 0)
choices.frame.pick.pop._.scripts.OnFinished()
check("and goes once it has played", not ghost:IsShown())
XIVForeverDialogueDown._.scripts.OnClick()
XIVForeverDialogueBack._.scripts.OnClick()
check("the pad does nothing during the hold", menu.index == 3 and choices.isOpen())
choices.frame.pick.leave._.scripts.OnFinished()
check("A takes it through the game", called("SelectOptionByIndex", 1) and not choices.isOpen() and choices.picking == nil
    and not ghost:IsShown())
settings.dialogueChoices = "field"
fire("GOSSIP_CLOSED")
talking = false
advance(0.2)
check("the box closes once the NPC lets go, and the camera goes back", not talk.isOpen() and not dialogue.isOpen()
    and claims.dialogue == nil and not camera)
check("and the game isn't told to close what it closed", not called("CloseGossip"))

gossip.text = ""
gossip.available, gossip.active = {}, {}
gossip.options = { { name = "I need a ride.", orderIndex = 0, selectOptionWhenOnlyOption = true } }
calls = {}
fire("GOSSIP_SHOW")
check("a lone option that the game takes by itself is taken without a box", called("SelectOptionByIndex", 0) and not dialogue.isOpen())

advance(2)
settings.dialogueChoices = "auto"
gossip.text = "Stay out of trouble."
gossip.options = { { name = "Where is the bank?", orderIndex = 0, icon = 132053 },
    { name = "Where is the inn?", orderIndex = 1, icon = 132053 } }
local function choicesShown()
    fire("GOSSIP_SHOW")
    XIVForeverDialogueConfirm._.scripts.OnClick()
    XIVForeverDialogueConfirm._.scripts.OnClick()
    local shownAt = choices.isOpen() and (box.points.BOTTOM and "band" or box.points.CENTER and "window")
    XIVForeverDialogueBack._.scripts.OnClick()
    fire("GOSSIP_CLOSED")
    advance(2)
    return shownAt
end
talking = true
check("on Auto, choices that only lead on in the talk use the cutscene band", choicesShown() == "band")
gossip.options[2].icon = 132060
check("one that opens the NPC's goods keeps the window", choicesShown() == "window")
gossip.options[2].icon = nil
gossip.options[2].overrideIconID = 132057
check("so does a flight, told by the icon the option shows", choicesShown() == "window")
gossip.options[2].overrideIconID = nil
gossip.options[2].icon = 132053
gossip.available = { { title = "Kobold Camp Cleanup", questID = 7, repeatable = false } }
check("and an NPC with a quest for you", choicesShown() == "window")
gossip.available = {}
gossip.options[2].name = "The bank"
check("a guard's directions keep the band, which shows their icons too", choicesShown() == "band")
gossip.options[2].name = "Where is the inn?"
talking = false
settings.dialogueChoices = "field"

gossip.text = "Need anything?"
gossip.options = { { name = "Let me browse your goods.", orderIndex = 0, icon = 132060 },
    { name = "Tell me about this place.", orderIndex = 1, icon = 132053 } }
gossip.available = { { title = "Lost Pages", questID = 50, isTrivial = true },
    { title = "Kobold Camp Cleanup", questID = 7, isTrivial = false } }
local function gossipMenu()
    fire("GOSSIP_SHOW")
    XIVForeverDialogueConfirm._.scripts.OnClick()
    XIVForeverDialogueConfirm._.scripts.OnClick()
    return choices.menu
end
local function leaveGossip()
    XIVForeverDialogueBack._.scripts.OnClick()
    fire("GOSSIP_CLOSED")
    advance(2)
end
local shown = gossipMenu()
local rows = choices.frame.rows
check("a low-level quest comes after the other quests to take", shown.items[1].label == "Kobold Camp Cleanup"
    and shown.items[2].label == "Lost Pages" and shown.items[3].label == "Let me browse your goods.")
check("options show the game's own icons, uncropped, at 16 of the 24-unit slot", shown.items[3].icon == 132060
    and shown.items[3].coords == ns.Dialogue.WHOLE and shown.items[4].icon == 132053 and rows[3].icon._.width == 16
    and rows[3].icon._.texture == 132060 and rows[1].icon._.width == 24)
leaveGossip()
settings.dialogueIcons = "xiv"
shown = gossipMenu()
local cell = shown.items[3].coords
check("on XIV the goods get the bag from XIV's map symbols, full size, and talk gets none",
    shown.items[3].icon == "Media\\Textures\\MapSymbols" and cell[1] == 0 and cell[2] == 0.125 and cell[3] == 0
    and cell[4] == 0.25 and rows[3].icon._.width == 24 and shown.items[4].icon == nil)
leaveGossip()
settings.dialogueIcons = "off"
settings.dialogueLowQuests = false
shown = gossipMenu()
check("with icons off no option has one, and low-level quests can be left out", shown.items[3].icon == nil
    and shown.items[2].icon == nil and shown.items[1].label == "Kobold Camp Cleanup"
    and shown.items[2].label == "Let me browse your goods.")
leaveGossip()
settings.dialogueIcons = "wow"
settings.dialogueLowQuests = true
gossip.available = {}

gossip.text = "What are you looking for?"
gossip.options = { { name = "The bank", orderIndex = 0, icon = 132053 },
    { name = "The auction house", orderIndex = 1, icon = 132053 },
    { name = "Bank of Stormwind", orderIndex = 2, icon = 132053 },
    { name = "A class trainer", orderIndex = 3, icon = 132053 },
    { name = "Alchemy Trainer", orderIndex = 4, icon = 132053 },
    { name = "The Guild Master.", orderIndex = 5, icon = 132053 },
    { name = "The stable master", orderIndex = 6, icon = 132053 },
    { name = "Deeprun Tram", orderIndex = 7, icon = 132053 },
    { name = "Tell me about the bank.", orderIndex = 8, icon = 132053 },
    { name = "Bank", orderIndex = 9, icon = 132050 } }
shown = gossipMenu()
local tracking = "Interface\\Minimap\\Tracking\\"
check("a guard's directions get the game's minimap icons: bank, auction house, trainers, guild",
    shown.items[1].icon == tracking .. "Banker" and shown.items[2].icon == tracking .. "Auctioneer"
    and shown.items[3].icon == tracking .. "Banker" and shown.items[4].icon == tracking .. "Class"
    and shown.items[5].icon == tracking .. "Profession" and shown.items[6].icon == 132055
    and shown.items[7].icon == tracking .. "StableMaster" and shown.items[1].coords == ns.Dialogue.WHOLE)
check("a place with no minimap icon, ordinary talk, and a real service keep the game's icon",
    shown.items[8].icon == 132053 and shown.items[9].icon == 132053 and shown.items[10].icon == 132050)
leaveGossip()
settings.dialogueIcons = "xiv"
shown = gossipMenu()
local function symbolAt(item, name)
    local c = ns.Dialogue.symbolCoords[ns.Dialogue.SYMBOL_CELLS[name]]
    return item.icon == "Media\\Textures\\MapSymbols" and item.coords == c
end
check("on XIV they get map symbols: the bell, the market board, the Adventurers' Guild, the alchemists' guild",
    symbolAt(shown.items[1], "bank") and symbolAt(shown.items[2], "market") and symbolAt(shown.items[3], "bank")
    and symbolAt(shown.items[4], "trainer") and symbolAt(shown.items[5], "alchemists")
    and symbolAt(shown.items[6], "company") and symbolAt(shown.items[8], "ferry"))
check("the stable master has no XIV symbol, and talk still gets none", shown.items[7].icon == nil
    and shown.items[9].icon == nil and symbolAt(shown.items[10], "bank"))
leaveGossip()
settings.dialogueIcons = "wow"

gossip.text = "Hello there."
gossip.options = { { name = "Goodbye.", orderIndex = 0 } }
calls = {}
fire("GOSSIP_SHOW")
XIVForeverDialogueBack._.scripts.OnClick()
check("B leaves and tells the game", called("CloseGossip") and not dialogue.isOpen() and not talk.isOpen())

gossip.text = "Move along."
gossip.options = {}
calls = {}
fire("GOSSIP_SHOW")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("an NPC with nothing but Cancel to offer shows no menu; reading on leaves and tells the game",
    not choices.isOpen() and not dialogue.isOpen() and not talk.isOpen() and called("CloseGossip"))
advance(2)
settings.dialogueLockedLevels = 3
locked.list = { { id = 60, title = "Sealed Vault", kind = "side", state = "offer", need = 14 } }
fire("GOSSIP_SHOW")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("but a quest you can't take yet still shows, over Cancel", choices.isOpen()
    and #choices.menu.items == 2 and choices.menu.items[1].disabled)
XIVForeverDialogueBack._.scripts.OnClick()
advance(2)
settings.dialogueLockedLevels = 0
locked.list = {}

npc.kind = "Mechanical"
fire("GOSSIP_SHOW")
check("mechanical speakers get the Omicron box", talk.speech.style == "omicron")
npc.kind, npc.name = "Undead", "Spirit of Hallow"
fire("GOSSIP_SHOW")
check("spirits get the ghostly box", talk.speech.style == "ghostly")
npc.guid, npc.name, npc.kind = "GameObject-0-1-2-3-4-5", "Wanted Poster", nil
fire("GOSSIP_SHOW")
check("objects get the dark box and show no name", talk.speech.style == "dark" and not talk.frame.name:IsShown())
settings.dialogueStyles = false
fire("GOSSIP_SHOW")
check("with box styles off every speaker gets the plain box", talk.speech.style == "normal")
settings.dialogueStyles = true

do
    local function sealed(text)
        local value = setmetatable({}, { __tostring = function() return text end })
        npc.secrets[value] = true
        return value
    end
    local typesOf, widthOf = getmetatable(dialogue.types), methods.GetStringWidth
    setmetatable(dialogue.types, { __index = function(_, key)
        assert(not npc.secrets[key], "indexed with a secret key")
    end })
    npc.guid, npc.name, npc.kind = sealed("Creature-0-1-2-3-4-5"), sealed("Deathstalker Vincent"), sealed("Humanoid")
    local sealedWidth = sealed("width")
    methods.GetStringWidth = function(self)
        if self == talk.frame.name then
            return sealedWidth
        end
        return widthOf(self)
    end
    fire("GOSSIP_SHOW")
    check("in a dungeon, where the game hides who speaks, the plain box opens with the name", talk.isOpen()
        and talk.speech.style == "normal" and talk.frame.name:IsShown() and talk.frame.name:GetText() == npc.name)
    npc.guid, npc.name, npc.kind = "Creature-0-1-2-3-4-5", "Ruuj Skogur", "Humanoid"
    fire("GOSSIP_SHOW")
    check("and the box still opens afterwards, though the game keeps the name's width hidden", talk.isOpen()
        and talk.frame.name:GetText() == "Ruuj Skogur" and talk.frame.smudge._.width == talk.SMUDGE.w)
    methods.GetStringWidth = widthOf
    setmetatable(dialogue.types, typesOf)
end
XIVForeverDialogueBack._.scripts.OnClick()

local function focused()
    local panel = journal.top()
    return panel.rows[panel.row][panel.col]
end
local function shown(fs)
    return fs:IsShown() and fs:GetText()
end

quest.text = "The kobolds stole our candles. Get them back. Every last one of them, mind you, or the mine stays dark."
quest.objectives = "Collect 8 Large Candles."
quest.choices = { { name = "Sword", texture = 1, count = 1, quality = 2 }, { name = "Shield", texture = 2, count = 1, quality = 2 } }
quest.rewards = { { name = "Potion", texture = 3, count = 5, quality = 1 } }
quest.rewardMoney, quest.xp = 250, 400
calls = {}
talking = true
fire("QUEST_DETAIL")
check("a quest offer starts with the NPC's text", talk.isOpen() and talk.speech.name == "Ruuj Skogur" and not journal.isOpen())
local pageCount = #talk.speech.pages
for _ = 1, pageCount * 2 do
    XIVForeverDialogueConfirm._.scripts.OnClick()
end
local panel = journal.main
local gold = panel.gold
check("then the box gives way to the quest window, with the hand on Accept", journal.isOpen() and not talk.isOpen()
    and panel.spec.kind == "accept" and focused().run ~= nil and panel.row == #panel.rows and panel.col == 1)
check("the window shows the quest's name, level and objectives", shown(gold.title) == quest.title
    and shown(gold.level) == "Lv. 12" and shown(gold.body) == quest.objectives and gold.disc:IsShown())
check("EXP and money sit on the base reward panel, the potion beside them with its count",
    shown(gold.entries[1].number.fs) == "400" and shown(gold.entries[2].number.fs) == "2s 50c"
    and panel.slots[1].icon._.texture == 3 and shown(panel.slots[1].count.fs) == "5")
local function onTop(label)
    for _, copy in ipairs(label.copies) do
        if copy._.layer ~= label.fs._.layer or copy._.sublevel >= label.fs._.sublevel or copy._.made > label.fs._.made then
            return false
        end
    end
    return true
end
check("numbers and headings draw over their edges, by sublevel and by creation order",
    onTop(gold.entries[1].number) and onTop(gold.heads[1].label))
local head, number = gold.heads[1].label, gold.entries[1].number
check("headings and numbers get a dark glow that fades over three rings, wider on the numbers",
    #head.copies == 24 and head.copies[1]._.color[4] == journal.HEAD.halo[1].a
    and head.copies[17]._.points.CENTER[3] == journal.HEAD.halo[3].r
    and number.copies[17]._.points.CENTER[3] == journal.ENTRY.halo[3].r
    and math.abs(head.copies[9]._.points.CENTER[4] - journal.HEAD.halo[2].r * math.sin(math.pi / 8)) < 1e-9
    and journal.HEAD.halo[1].a > journal.HEAD.halo[2].a and journal.HEAD.halo[2].a > journal.HEAD.halo[3].a
    and journal.ENTRY.halo[3].r > journal.HEAD.halo[3].r)
check("vines hang from the top corners and the crest sits under the quest mark",
    gold.vineLeft:IsShown() and gold.vineLeft._.points.TOPLEFT[3] == -journal.OUT
    and gold.vineLeft._.points.TOPLEFT[4] == -(84 - journal.OUT) and gold.vineLeft._.height == 96
    and gold.vineRight._.points.TOPLEFT[3] == journal.W + journal.OUT - 35
    and gold.crest._.points.TOPLEFT[3] == (journal.W - 81) / 2 and gold.crest._.points.TOPLEFT[4] == 12.5)
check("the crest drops its outer texel columns, which would blend with the empty atlas beside them",
    gold.crest._.width == 81)
check("plain bars stop where the crest and vines start, so no two shadows overlap",
    gold.tops[1]._.points.TOPLEFT[3] + gold.tops[1]._.width == gold.crest._.points.TOPLEFT[3]
    and gold.tops[2]._.points.TOPLEFT[3] == gold.crest._.points.TOPLEFT[3] + 81
    and gold.left._.points.TOPLEFT[4] == gold.vineLeft._.points.TOPLEFT[4] - 96)
check("rules lie under the frame", gold.rules[1]._.sublevel < gold.left._.sublevel
    and gold.left._.sublevel < gold.vineLeft._.sublevel and gold.vineLeft._.sublevel < gold.topLeft._.sublevel)
check("the two picks go on their own Options panel", shown(gold.subs[1]) == "Base Reward" and shown(gold.subs[2]) == "Options"
    and panel.slots[3].icon._.texture == 2 and #panel.rows == 3 and #panel.rows[2] == 2)
local function onPixel(value)
    return math.abs(value * density - math.floor(value * density + 0.5)) < 1e-9
end
local offerX, offerY = panel.frame._.points.TOPLEFT[3], -panel.frame._.points.TOPLEFT[4]
check("the window is 452 wide, sized to what it holds, centred on the right of the screen on a whole pixel",
    panel.frame._.width == 452 and math.abs(panel.frame._.height - 409.3) < 0.01
    and math.abs(offerX + 226 - 0.78 * 1920) <= 0.25 and math.abs(offerY + panel.frame._.height / 2 - 0.42 * 1080) <= 0.25
    and onPixel(offerX) and onPixel(offerY))
XIVForeverDialogueRight._.scripts.OnClick()
check("right moves the hand to Decline", panel.col == 2)
XIVForeverDialogueLeft._.scripts.OnClick()
XIVForeverDialogueUp._.scripts.OnClick()
check("up reaches the picks and shows the item under the hand", panel.row == 2 and called("SetQuestItem", "choice"))
XIVForeverDialogueConfirm._.scripts.OnClick()
check("an offer's items are only for looking", panel.spec.picked == nil and journal.isOpen())
XIVForeverDialogueDown._.scripts.OnClick()
quest.pvp = true
XIVForeverDialogueConfirm._.scripts.OnClick()
check("a PvP quest asks first, in a Yes/No box", journal.top() == journal.asking and journal.asking.spec.text == ns.Dialogue.PVP
    and journal.main.frame:IsShown() and not called("AcceptQuest"))
XIVForeverDialogueBack._.scripts.OnClick()
check("B goes back to the offer", journal.top() == journal.main and journal.isOpen())
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("A on Accept, then Yes, accepts", called("AcceptQuest") and not journal.isOpen())
calls = {}
XIVForeverDialogueConfirm._.scripts.OnClick()
check("A does nothing while the game answers", not journal.isOpen() and #calls == 0)
fire("QUEST_FINISHED")
talking = false
advance(0.4)
check("the box closes after the quest window does", not dialogue.isOpen())
quest.pvp = false

settings.questBanners = true
quest.objectives = string.rep("Bring back the stolen candles from the kobolds in the mine. ", 14)
talking = true
fire("QUEST_DETAIL")
for _ = 1, pageCount * 2 do
    XIVForeverDialogueConfirm._.scripts.OnClick()
end
panel = journal.main
local banner = panel.banner
check("with banners on, a banner sits under the title, the quest giver alone over the map where you stand",
    banner ~= nil and banner.holder:IsShown() and banner.models.center:IsShown() and not banner.models.left:IsShown()
    and banner.models.center.want.unit == "npc" and banner.tiles[1]:IsShown() and banner.holder._.height == 114.7
    and banner.holder._.points.TOPLEFT[4] == -(86 + 11.3))
check("the Reward heading comes 19.7 below it", math.abs(gold.heads[1].icon._.points.TOPLEFT[4]
    + (86 + 11.3 + 114.7 + 19.7 - journal.HEAD.rise - journal.HEAD.icon / 2)) < 0.01)
check("a description over ten lines shows ten, with the R Scroll hint under the window", panel.lines > 10
    and panel.scrollMax == panel.lines - 10 and gold.clip._.height == 10 * 20 + 2 and panel.hint.label:IsShown()
    and claims[journal.CLAIM] ~= nil)
local bodyY = gold.body._.points.TOPLEFT[4]
XIVForeverJournalPADRSTICKDOWN._.scripts.OnClick()
check("the right stick scrolls it a line", panel.scroll == 1 and gold.body._.points.TOPLEFT[4] == bodyY + 20)
panel.frame._.scripts.OnMouseWheel(panel.frame, 1)
check("and so does the mouse wheel", panel.scroll == 0)
panel.frame._.left, panel.frame._.top, panel.frame._.width = 100, 900, 452
panel.frame._.scripts.OnDragStart(panel.frame)
panel.frame._.scripts.OnDragStop(panel.frame)
check("dragging the window keeps it where it was dropped", settings.journalSpots.accept[1] == 326
    and settings.journalSpots.accept[2] == 180)
journal.render(panel)
check("and the next window of its kind opens there", panel.frame._.points.TOPLEFT[3] == 326 - 226
    and panel.frame._.points.TOPLEFT[4] == -180)
XIVForeverDialogueBack._.scripts.OnClick()
check("closing hides the banner and gives the stick back", not banner.holder:IsShown() and claims[journal.CLAIM] == nil)
fire("QUEST_FINISHED")
talking = false
advance(0.4)
settings.questBanners, settings.journalSpots = nil, nil
quest.objectives = "Collect 8 Large Candles."

quest.reward = "Well done. The mine thanks you."
talking = true
calls = {}
fire("QUEST_COMPLETE")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
panel = journal.main
local complete = panel.buttons[1]
check("a reward choice opens the result window with the hand on the first pick, centred at the top", journal.isOpen()
    and panel.spec.kind == "result" and focused().choice == 1 and panel.frame._.points.TOPLEFT[3] == 1920 / 2 - 226
    and panel.frame._.points.TOPLEFT[4] == -108 and gold.clip:IsShown() == false)
density = 1.37
journal.render(panel)
local function edges(region)
    local x, y = region._.points.TOPLEFT[3], -region._.points.TOPLEFT[4]
    return x, y, x + region._.width, y + region._.height
end
local pieces = { gold.topLeft, gold.topRight, gold.bottomLeft, gold.bottomRight, gold.tops[1], gold.tops[2], gold.bottom,
    gold.vineLeft, gold.vineRight, gold.crest, gold.panels[1].top, gold.panels[1].middle, gold.panels[1].bottom }
local snapped = onPixel(panel.frame._.points.TOPLEFT[3]) and onPixel(panel.frame._.points.TOPLEFT[4])
for _, piece in ipairs(pieces) do
    local left, top, right, bottom = edges(piece)
    snapped = snapped and onPixel(left) and onPixel(top) and onPixel(right) and onPixel(bottom)
end
local function meet(a, b)
    return math.abs(a - b) < 1e-9
end
local _, _, cornerRight = edges(gold.bottomLeft)
local bottomLeftX, _, bottomRightX = edges(gold.bottom)
local _, _, topRightX = edges(gold.tops[2])
local _, _, _, cornerBottom = edges(gold.topLeft)
local _, vineTop, _, vineBottom = edges(gold.vineLeft)
local _, _, _, panelEnd = edges(gold.panels[1].top)
local _, middleTop, _, middleEnd = edges(gold.panels[1].middle)
local _, bottomTop = edges(gold.panels[1].bottom)
check("at any UI scale the window and its frame pieces land on whole pixels and meet with no gap or overlap",
    snapped and meet(cornerRight, bottomLeftX) and meet(bottomRightX, edges(gold.bottomRight))
    and meet(topRightX, edges(gold.topRight)) and meet(vineTop, cornerBottom)
    and meet(vineBottom, select(2, edges(gold.left))) and meet(panelEnd, middleTop) and meet(middleEnd, bottomTop))
density = 10
journal.render(panel)
check("and Complete greyed until one is picked", tints[complete.art] == journal.BUTTON.off[1])
local function topLeft(region)
    return region._.points.TOPLEFT[3], -region._.points.TOPLEFT[4]
end
local function ruleY(rule)
    return -rule._.points.TOPLEFT[4] + journal.RULE.h / 2
end
local function near(a, b)
    return math.abs(a - b) < 1e-9
end
local P, E, S, I = journal.PANEL, journal.ENTRY, journal.SLOT, journal.INLINE
local _, potionY = topLeft(panel.slots[1].frame)
local swordX, swordY = topLeft(panel.slots[2].frame)
local _, panelTop = topLeft(gold.panels[1].top)
check("a result keeps one Reward panel, and picks that don't fit take their own row under a cream Options tag",
    shown(gold.tag.fs) == "Options" and not gold.subs[1]:IsShown() and not gold.subs[2]:IsShown()
    and not gold.panels[2].middle:IsShown() and near(swordX, P.x + I.x) and near(swordY, potionY + I.row)
    and gold.tag.fs._.points.LEFT[3] == swordX + journal.TAG.x and #panel.rows == 3)
check("the tag is cream with a soft brown glow, not a dark edge",
    gold.tag.fs._.color[3] < gold.tag.fs._.color[1] and gold.tag.copies[1]._.color[1] == journal.TAG.edge[1]
    and gold.tag.copies[1]._.color[3] < gold.tag.copies[1]._.color[1])
check("and the footer rule sits right under the taller panel",
    near(ruleY(gold.rules[2]), panelTop + P.h + I.grow + journal.FOOT.tight))
XIVForeverDialogueDown._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("Complete refuses before a pick", not called("GetQuestReward") and sounds[#sounds] == "blocked")
XIVForeverDialogueUp._.scripts.OnClick()
XIVForeverDialogueRight._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("A picks: the slot gets WoW's quest-pick glow and Complete wakes", panel.spec.picked == 2
    and panel.slots[3].glow:IsShown() and not panel.slots[2].glow:IsShown() and not panel.slots[3].ring:IsShown()
    and tints[complete.art] == 1)
local function shownLast(label)
    for _, copy in ipairs(label.copies) do
        if copy._.shownAt > label.fs._.shownAt then
            return false
        end
    end
    return true
end
check("redrawn while open, headings and numbers show after their edges, so they stay on top",
    shownLast(gold.heads[1].label) and shownLast(gold.entries[1].number))
XIVForeverDialoguePick1._.scripts.OnClick()
check("a number key picks too", panel.spec.picked == 1)
local glow, G = panel.slots[2].glow, journal.PICK_GLOW
local tileX = topLeft(panel.slots[2].frame)
local k = journal.SLOT.size / 48
local glowX = topLeft(glow)
local padX = (G.frame[3] - G.frame[1]) * k / (G.right - G.left - 2 * G.pad)
check("the glow is the game's quest-pick line, sitting just inside the slot's edge",
    glow:IsShown() and glow._.texture == G.file and near(glowX, tileX + G.frame[1] * k - padX)
    and near(glow._.width, (G.frame[3] - G.frame[1]) * k + 2 * padX))
settings.rewardPick = "ring"
XIVForeverDialoguePick2._.scripts.OnClick()
check("the XIV ring setting swaps the glow for XIV's gold ring",
    panel.slots[3].ring:IsShown() and not panel.slots[3].glow:IsShown() and not panel.slots[2].ring:IsShown())
settings.rewardPick = "glow"
XIVForeverDialogueDown._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("Complete takes the reward picked", called("GetQuestReward", 2) and not journal.isOpen())
advance(2)
check("and the box goes even if the game stays quiet", not dialogue.isOpen())

local function lastTip()
    for i = #calls, 1, -1 do
        if calls[i][1] == "SetQuestItem" then
            return calls[i]
        end
    end
end
GameTooltip.AddLine = function(_, line) calls[#calls + 1] = { "AddLine", line } end
quest.choices = { { name = "Sword", texture = 1, count = 1, quality = 2, usable = false },
    { name = "Shield", texture = 2, count = 1, quality = 2 }, { name = "Arrows", texture = 4, count = 200, quality = 1 } }
prices["item:Sword"], prices["item:Shield"], prices["item:Arrows"] = 900, 400, 5
local gains = { ["item:Sword"] = 3, ["item:Shield"] = 1, ["item:Potion"] = 40, ["item:Arrows"] = -2 }
ns.GearScore.markBest = function(list)
    local best = nil
    for _, item in ipairs(list) do
        local gain = not item.cannot and gains[item.link] or 0
        if gain > (best and gains[best.link] or 0) then
            best = item
        end
    end
    if best then
        best.upgrade = true
    end
end
settings.rewardGil = "coin"
talking = true
calls = {}
fire("QUEST_COMPLETE")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
panel = journal.main
local potion, sword, shield, arrows = panel.slots[1], panel.slots[2], panel.slots[3], panel.slots[4]
check("a reward your class can't use shows XIV's red cross in its frame's corner", sword.cross:IsShown()
    and not shield.cross:IsShown() and sword.frame._.texture == "Media\\Textures\\Window\\Parts"
    and shield.frame._.texture == "Media\\Textures\\Window\\Parts")
check("the cross draws over the pick glow", sword.cross._.layer == sword.glow._.layer
    and sword.cross._.sublevel > sword.glow._.sublevel)
check("a reward that raises the gear score gets the blue arrow, never one you can't use",
    shield.upgrade:IsShown() and potion.upgrade:IsShown() and not sword.upgrade:IsShown() and not arrows.upgrade:IsShown()
    and shield.upgrade._.width == 24 * journal.SLOT.size / 48)
check("the arrow stands on a dark copy of itself, to show on a light icon", shield.upgradeEdge:IsShown()
    and not sword.upgradeEdge:IsShown() and shield.upgradeEdge._.width > shield.upgrade._.width
    and shield.upgradeEdge._.sublevel < shield.upgrade._.sublevel)
check("the coin marks the choice that sells for the most, the whole stack counted", arrows.gil:IsShown()
    and not sword.gil:IsShown() and not shield.gil:IsShown() and not potion.gil:IsShown())
settings.rewardUpgrades = false
fire("GET_ITEM_INFO_RECEIVED", 1)
check("Upgrade marks off leaves them off", not shield.upgrade:IsShown() and not potion.upgrade:IsShown()
    and not shield.upgradeEdge:IsShown())
settings.rewardUpgrades = true
settings.rewardGil = "option"
quest.choices[1].usable = true
fire("GET_ITEM_INFO_RECEIVED", 1)
local gil = panel.slots[5]
check("item data arriving redraws the window, and a slot drops the cross once the item is usable",
    not sword.cross:IsShown() and sword.upgrade:IsShown())
check("only the biggest upgrade among the choices keeps the arrow", not shield.upgrade:IsShown()
    and potion.upgrade:IsShown())
gains["item:Shield"] = 5
fire("GET_ITEM_INFO_RECEIVED", 1)
check("and it moves when another choice adds more", shield.upgrade:IsShown() and not sword.upgrade:IsShown())
check("Gil option adds a gil sack after the items with the best sale's price, and no coin", #panel.spec.choices == 4
    and gil.icon._.texture == journal.ART and panel.spec.choices[4].part == journal.PARTS.sack
    and shown(gil.count.fs) == "10s" and not arrows.gil:IsShown()
    and #panel.rows[2] == 4)
calls = {}
XIVForeverDialoguePick4._.scripts.OnClick()
local tip = lastTip()
check("picking gil shows the best seller's tooltip with a line saying so", panel.spec.picked == 4
    and tip[2] == "choice" and tip[3] == 3 and called("AddLine", string.format(dialogue.SALE, "1000c")))
XIVForeverDialogueDown._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("and Complete takes that item", called("GetQuestReward", 3) and not called("GetQuestReward", 4))
advance(2)
settings.rewardGil = "off"
local money = ns.Money
check("gil prices read short: gold and silver, or silver and copper", money.price(123456) == "12g 34s"
    and money.price(3456) == "34s 56c" and money.price(20000) == "2g")
settings.money = "gil"
check("with Money on Gil, a copper is a gil, grouped as the game groups numbers", money.price(123456) == "123,456"
    and money.count(250) == "250" and money.text(1234567) == "1,234,567 gil")
settings.money = "coins"

quest.rewards, quest.rewardMoney = {}, 0
quest.choices = { { name = "Sword", texture = 1, count = 1, quality = 2 }, { name = "Shield", texture = 2, count = 1, quality = 2 } }
calls = {}
fire("QUEST_COMPLETE")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
panel = journal.main
swordX, swordY = topLeft(panel.slots[1].frame)
_, panelTop = topLeft(gold.panels[1].top)
check("picks that fit follow the base reward on its row, a little apart, with the tag above them",
    near(swordY, panelTop + S.mid - S.size / 2) and near(swordX, P.x + E.x + E.pitch + I.gap)
    and gold.tag.fs._.points.LEFT[3] == swordX + journal.TAG.x and #panel.rows == 2)
check("the hand draws on its own frame above the window, so text never covers it",
    panel.cursor._.parent == panel.top and panel.top:GetFrameLevel() > panel.frame:GetFrameLevel())
check("and a one-row panel keeps the footer at its usual distance",
    near(ruleY(gold.rules[2]), panelTop + P.h + journal.FOOT.panel))
XIVForeverDialogueBack._.scripts.OnClick()
fire("QUEST_FINISHED")
advance(2)

quest.choices = {}
quest.money = 500
settings.money = "gil"
calls = {}
fire("QUEST_COMPLETE")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("with nothing to pick the hand starts on Complete", focused().run ~= nil and panel.col == 1)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("a quest that costs money asks before paying", journal.top() == journal.asking
    and journal.asking.spec.text == string.format(ns.Dialogue.PAY, "500 gil") and not called("GetQuestReward"))
XIVForeverDialogueConfirm._.scripts.OnClick()
check("and Yes pays", called("GetQuestReward", 0))
advance(2)
quest.money = 0
settings.money = "coins"

quest.progress = "Have you found my candles?"
quest.completable = false
calls = {}
fire("QUEST_PROGRESS")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("an unfinished quest's words end the talk", called("CloseQuest") and not dialogue.isOpen())
quest.completable = true
calls = {}
fire("QUEST_PROGRESS")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("a finished quest with nothing to hand over goes on to the reward", called("CompleteQuest"))
advance(2)
quest.required = { { name = "Large Candle", texture = 9, count = 8, quality = 1 } }
quest.completable = false
calls = {}
fire("QUEST_PROGRESS")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
panel = journal.main
check("one with items shows the Item Request window, its slot ghosted while the items are missing", journal.isOpen()
    and panel.spec.kind == "request" and shown(panel.dark.title) == "Item Request" and panel.slots[1].icon._.texture == 9
    and shown(panel.slots[1].count.fs) == "8" and panel.spec.slots[1].ghost)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("and Hand Over refuses until they're found", not called("CompleteQuest") and panel.buttons[1].label:GetText() == "Hand Over")
XIVForeverDialogueBack._.scripts.OnClick()
check("B leaves", called("CloseQuest") and not dialogue.isOpen())
quest.completable = true
calls = {}
fire("QUEST_PROGRESS")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("with the items in the bags the slot is whole and the hand waits on Hand Over", not panel.spec.slots[1].ghost
    and focused().run ~= nil and panel.row == 2 and panel.col == 1)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("and A hands them over", called("CompleteQuest"))
advance(2)
quest.required = {}

quest.greeting = "What brings you here?"
quest.active = { { title = "Candles", complete = false, id = 40 }, { title = "Old Candles", complete = true, id = 42 } }
quest.available = { { title = "More Candles", repeatable = true, id = 41 } }
calls = {}
fire("QUEST_GREETING")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
menu = choices.menu
check("a greeting lists quests to turn in, then to take, then the ones not done yet, with their marks",
    menu.items[1].label == "Old Candles" and menu.items[1].mark[2] == "report"
    and menu.items[2].label == "More Candles" and menu.items[2].mark[2] == "again"
    and menu.items[3].label == "Candles" and menu.items[3].mark[2] == "reportLocked" and menu.items[4].label == "Cancel")
XIVForeverDialogueDown._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("and picks one through the game", called("SelectAvailableQuest", 1))
advance(2)

quest.active = { { title = "Candles", complete = false, id = 40 } }
quest.available = { { title = "Lost Pages", trivial = true, id = 50 }, { title = "More Candles", repeatable = true, id = 41 } }
settings.dialogueLockedLevels, settings.dialogueLockedChains = 3, true
locked.list = {
    { id = 60, title = "Sealed Vault", kind = "side", state = "offer", need = 14 },
    { id = 61, title = "Candle Thief", kind = "side", state = "again", after = "Candles" },
    { id = 41, title = "More Candles", kind = "side", state = "again", need = 14 },
    { id = 62, title = "Old Grudges", kind = "side", state = "offer", need = 14, after = "Candles", low = true },
}
local function greetingMenu()
    fire("QUEST_GREETING")
    XIVForeverDialogueConfirm._.scripts.OnClick()
    XIVForeverDialogueConfirm._.scripts.OnClick()
    return choices.menu
end
local function labels(m)
    local list = {}
    for i, item in ipairs(m.items) do
        list[i] = item.label
    end
    return table.concat(list, " / ")
end
menu = greetingMenu()
check("low-level quests come after the others to take, and quests you can't take yet after the ones you're on",
    labels(menu) == "More Candles / Lost Pages / Candles / Sealed Vault (Lv. 14) / Candle Thief (after Candles)"
        .. " / Old Grudges (Lv. 14, after Candles) / Cancel")
check("those are greyed, with the locked marks", menu.items[4].disabled and menu.items[4].mark[2] == "offerLocked"
    and menu.items[5].disabled and menu.items[5].mark[2] == "againLocked" and not menu.items[1].disabled)
check("QuestMarks hears which kinds to show", locked.asked[1] == "npc" and locked.asked[2] == 3
    and locked.asked[3] == true and locked.asked[4] == false)
calls = {}
for _ = 1, 3 do
    XIVForeverDialogueDown._.scripts.OnClick()
end
XIVForeverDialogueConfirm._.scripts.OnClick()
check("a greyed quest can't be picked", menu.index == 4 and sounds[#sounds] == "blocked" and choices.isOpen()
    and not called("SelectAvailableQuest") and not called("SelectActiveQuest"))
XIVForeverDialogueBack._.scripts.OnClick()
advance(2)
settings.dialogueLowQuests = false
menu = greetingMenu()
check("with low-level quests off they're left out, locked ones too",
    labels(menu) == "More Candles / Candles / Sealed Vault (Lv. 14) / Candle Thief (after Candles) / Cancel")
XIVForeverDialogueBack._.scripts.OnClick()
advance(2)
settings.dialogueLockedLevels, settings.dialogueLockedChains = 0, false
locked.asked = nil
menu = greetingMenu()
check("with every locked kind off QuestMarks isn't asked", locked.asked == nil
    and labels(menu) == "More Candles / Candles / Cancel")
XIVForeverDialogueBack._.scripts.OnClick()
advance(2)
settings.dialogueLowQuests = true
locked.list = {}

book.pages = { "Day one. The kobolds came at dawn.", "Day two. They took the candles." }
book.page = 1
calls = {}
fire("ITEM_TEXT_READY")
check("a book opens on parchment with its title, the camera left alone", talk.speech.style == "parchment"
    and talk.frame.name:GetText() == "A Worn Journal" and not camera)
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("reading past its last line turns the game's page", called("ItemTextNextPage"))
book.page = 2
fire("ITEM_TEXT_READY")
XIVForeverDialogueConfirm._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("and the last page closes the book", called("CloseItemText") and not dialogue.isOpen())

fire("CHAT_MSG_MONSTER_YELL", "Intruders! %s will pay!", "Hogger")
check("an NPC's yell shows in the spiked box with its name", talk.isOpen() and talk.speech.style == "shout"
    and talk.pageText(talk.speech, 1) == "Intruders! Hogger will pay!" and not talk.frame:IsMouseEnabled())
advance(narrator.LONGEST + 1)
check("and goes after a few seconds", not talk.isOpen())
fire("CHAT_MSG_MONSTER_WHISPER", "You will die.", "C'Thun")
check("a whisper takes the aetheric box", talk.speech.style == "aetheric")
advance(narrator.LONGEST + 1)

local registered
local spokenCaption
local spokenCallbacks = {}
local removed, mutedFor, stops = {}, {}, {}
local spokenPaused, spokenHead, resumed = false, nil, 0
local toggles, previousLine = 0, nil
local function stopAll(source)
    stops[#stops + 1] = source.key
end
local gossipSource = { key = "gossip", Remove = function(_, c) removed[#removed + 1] = c end, StopAll = stopAll }
local questSource = { key = "quests", StopAll = stopAll }
local stories = {}
Spoken = {
    GetSource = function(_, key) return ({ gossip = gossipSource, quests = questSource })[key] end,
    IsPaused = function() return spokenPaused end,
    GetCurrent = function() return spokenHead end,
    Resume = function()
        spokenPaused = false
        resumed = resumed + 1
    end,
    TogglePause = function()
        toggles = toggles + 1
        spokenPaused = not spokenPaused
    end,
    CanPrevious = function() return previousLine ~= nil end,
    Previous = function()
        calls[#calls + 1] = { "Previous" }
        spokenHead, spokenPaused = previousLine, false
    end,
    MuteGameDialogueAhead = function(_, source) mutedFor[#mutedFor + 1] = source end,
    HasStory = function(_, kind, id) return kind == "quest" and stories[id] ~= nil end,
    IsPlayingStory = function(_, kind, id) return kind == "quest" and stories[id] == "playing" end,
    PlayStory = function(_, kind, id) calls[#calls + 1] = { "PlayStory", kind, id } end,
    StopStory = function(_, kind, id) calls[#calls + 1] = { "StopStory", kind, id } end,
    IsCompatible = function() return true end,
    GetCaption = function() return spokenCaption end,
    SplitCaption = function(_, s)
        local words = {}
        for at, word in string.gmatch(s, "()(%S+)") do
            words[#words + 1] = { text = word, first = at, last = at + #word - 1 }
        end
        return words
    end,
    WordMarks = function()
        return {
            MarkLinks = function(_, w) return w end,
            Align = function(words, paragraphs)
                local map, t = {}, 1
                for p, para in ipairs(paragraphs) do
                    for w = 1, #para.words do
                        map[t] = { p = p, w = w }
                        t = t + 1
                    end
                end
                return #words == t - 1 and map or nil, { first = 1, last = #paragraphs }
            end,
            Pick = function(_, index) return index end,
        }
    end,
    RegisterNarrator = function(_, id, info) registered = { id = id, info = info } end,
    SuggestNarrator = noop,
    RegisterCallback = function(_, event, fn) spokenCallbacks[event] = fn end,
}
assert(loadfile(dir .. "/Narrator.lua"))("XIVForever", ns)
narrator = ns.Narrator
check("XIV Forever offers itself to Spoken as a narrator style", registered and registered.id == "XIVForever"
    and registered.info.addon == "XIVForever")
local voiced = "First page words here and more words to fill the box. Second page words follow here now and still more."
local clip = { source = { key = "places" }, present = { header = "Elwynn Forest", transcript = voiced } }
local orig = talk.LINES
talk.LINES = 1
registered.info.Update(clip)
check("a place Spoken reads gets the dark box, with no box from us before", talk.isOpen() and talk.speech.style == "dark"
    and #talk.speech.pages >= 2)
local words = Spoken:SplitCaption(voiced)
spokenCaption = { clip = clip, words = words, speaking = true, activeWord = 2, progress = 0.1 }
talk.finishTyping()
narrator.driver._.scripts.OnUpdate()
check("while the voice is on the first page it stays, with the auto arrows", talk.speech.page == 1 and talk.frame.auto:IsShown())
local firstWords = #Spoken:SplitCaption(talk.pageText(talk.speech, 1))
spokenCaption.activeWord = firstWords + 1
narrator.driver._.scripts.OnUpdate()
check("when the voice reaches the next page it turns", talk.speech.page == 2)
registered.info.Update(nil)
check("and the box goes when the line ends", not talk.isOpen())
talk.LINES = orig
local story = { source = { key = "quests" }, story = { kind = "quest", id = 7 },
    present = { header = "Marshal McBride", transcript = "Kobolds have taken the mine." } }
registered.info.Update(story)
check("a quest played again from the Duty List shows in the aetheric box, as a line remembered", talk.isOpen()
    and talk.speech.style == "aetheric" and talk.frame.name:GetText() == "Marshal McBride")
local function veilAfter(seconds)
    advance(seconds)
    talk.frame._.scripts.OnUpdate(talk.frame)
    return talk.frame:GetAlpha()
end
fighting = true
fire("PLAYER_REGEN_DISABLED")
check("a fight fades the replay's box away", talk.veiled() and veilAfter(0.15) > 0.4 and veilAfter(0.15) == 0)
check("while the voice reads on", not called("StopStory") and talk.isOpen())
fighting = false
fire("PLAYER_REGEN_ENABLED")
check("and the box fades back when the fight ends", not talk.veiled() and veilAfter(0.15) < 0.6 and veilAfter(0.15) == 1)
registered.info.Update(nil)
fighting = true
registered.info.Update(story)
check("a replay started in a fight opens with its box hidden", talk.isOpen() and talk.frame:GetAlpha() == 0)
registered.info.Update(nil)
check("and the next box opens whole", (function()
    registered.info.Update(clip)
    local alpha = talk.frame:GetAlpha()
    registered.info.Update(nil)
    return alpha == 1
end)())
fighting = false
settings.listenFight = "stop"
registered.info.Update(story)
fighting = true
fire("PLAYER_REGEN_DISABLED")
check("Stop fades the box first", veilAfter(0.15) > 0 and not called("StopStory"))
check("then stops the replay", veilAfter(0.15) == 0 and called("StopStory", "quest"))
fighting = false
fire("PLAYER_REGEN_ENABLED")
registered.info.Update(nil)
calls = {}
settings.listenFight = "keep"
registered.info.Update(story)
fighting = true
fire("PLAYER_REGEN_DISABLED")
check("Keep showing leaves it alone", not talk.veiled() and veilAfter(0.3) == 1 and not called("StopStory"))
fighting = false
fire("PLAYER_REGEN_ENABLED")
registered.info.Update(nil)
settings.listenFight = "hide"
registered.info.Update(clip)
fighting = true
fire("PLAYER_REGEN_DISABLED")
check("a fight leaves other Spoken boxes alone", not talk.veiled())
fighting = false
fire("PLAYER_REGEN_ENABLED")
registered.info.Update(nil)

check("our Yes/No box takes the game's confirmations; code entry stays with the game",
    GameEvent.internal.GOSSIP_CONFIRM == nil and GameEvent.internal.QUEST_ACCEPT_CONFIRM == nil
    and GameEvent.internal.CONFIRM_BINDER == nil and GameEvent.internal.CONFIRM_TALENT_WIPE == nil
    and GameEvent.internal.GOSSIP_ENTER_CODE == true)

calls = {}
fire("CONFIRM_BINDER", "Goldshire")
check("the inn's 'make this your home' asks in our Yes/No box", journal.top() == journal.asking
    and journal.asking.spec.text == "Make Goldshire your new home?" and claims.dialogue ~= nil)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("Yes waits a moment before it can be pressed", journal.isOpen() and not called("ConfirmationInteraction"))
advance(dialogue.LOCK)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("then binds you there", called("ConfirmationInteraction", 5) and called("ClearInteraction", 5)
    and not journal.isOpen() and claims.dialogue == nil)
calls = {}
fire("CONFIRM_BINDER", "Goldshire")
XIVForeverDialogueBack._.scripts.OnClick()
check("B turns it down", called("ClearInteraction", 5) and not called("ConfirmationInteraction")
    and not journal.isOpen())

calls = {}
gossip.text = "Welcome to the inn."
gossip.options = { { name = "Make this inn your home.", orderIndex = 0, icon = 132052 },
    { name = "Let me browse your goods.", orderIndex = 1, icon = 132060 } }
talking = true
gossipMenu()
XIVForeverDialogueConfirm._.scripts.OnClick()
fire("CONFIRM_BINDER", "Goldshire")
talking = false
fire("GOSSIP_CLOSED")
advance(2)
check("picking it at the inn asks, and the talk ending leaves the question up", journal.top() == journal.asking
    and journal.main.frame._.shown == false and claims.dialogue ~= nil and dialogue.isOpen())
XIVForeverDialogueConfirm._.scripts.OnClick()
check("Yes still binds you", called("ConfirmationInteraction", 5) and not dialogue.isOpen() and claims.dialogue == nil)

calls = {}
fire("QUEST_ACCEPT_CONFIRM", "Thalendris", "Escort the Caravan")
check("a party member's escort quest asks too", journal.asking.spec.text
    == "Thalendris is starting the quest \"Escort the Caravan\". Accept?")
advance(dialogue.LOCK)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("and Yes takes it", called("ConfirmAcceptQuest") and not journal.isOpen())

calls = {}
fire("GOSSIP_CONFIRM", 42, "Reset your talents?", 0)
advance(dialogue.LOCK)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("a confirmed choice goes through once you say Yes", called("SelectOption", 42) and calls[1][4] == true)
fire("GOSSIP_CONFIRM", 43, "Buy a Gryphon?", 60000)
check("a paid one shows its price", journal.asking.spec.text == "Buy a Gryphon?\n\n60000c")
advance(dialogue.LOCK)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("and one costing over 5% of your money waits longer", journal.isOpen() and not called("SelectOption", 43))
advance(dialogue.LOCK_LONG - dialogue.LOCK)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("before Yes works", called("SelectOption", 43) and not journal.isOpen())
fire("GOSSIP_CONFIRM", 44, "Pay?", 10)
fire("GOSSIP_CONFIRM_CANCEL")
check("the game cancelling it closes the box", not journal.isOpen() and claims.dialogue == nil)

calls = {}
fire("CONFIRM_TALENT_WIPE", 10000, 1)
check("unlearning talents asks with its price", journal.asking.spec.text == "Unlearn all your talents?\n\n10000c")
advance(dialogue.LOCK_LONG)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("and Yes unlearns them", called("ConfirmTalentWipe") and not journal.isOpen() and claims.dialogue == nil)

local answered = 0
dialogue.question("Abandon \"Kobold Camp\"?", function() answered = answered + 1 end)
check("a question asked outside a conversation opens the Yes/No box and takes A and B", journal.top() == journal.asking
    and journal.asking.spec.text == "Abandon \"Kobold Camp\"?" and claims.dialogue ~= nil and dialogue.isOpen())
XIVForeverDialogueBack._.scripts.OnClick()
check("B closes it and gives the keys back", not journal.isOpen() and claims.dialogue == nil and not dialogue.isOpen()
    and answered == 0)
dialogue.question("Abandon \"Kobold Camp\"?", function() answered = answered + 1 end)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("the hand starts on No, so a quick A changes nothing", answered == 0 and not journal.isOpen()
    and claims.dialogue == nil)
dialogue.question("Abandon \"Kobold Camp\"?", function() answered = answered + 1 end)
XIVForeverDialogueLeft._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("Yes answers it", answered == 1 and not journal.isOpen() and claims.dialogue == nil and not dialogue.isOpen())
registered.info.Update({ source = { key = "quests" }, present = story.present })
check("a quest's line outside a replay shows nothing of ours", not talk.isOpen())
registered.info.Update(nil)
stories[7] = "ready"
check("a quest Spoken has a voice for can be heard again", narrator.questVoice(7) == "ready" and narrator.questVoice(8) == nil)
narrator.listen(7)
check("listening plays its story", called("PlayStory", "quest"))
stories[7] = "playing"
narrator.stopListening(7)
check("and the menu can stop it while it plays", narrator.questVoice(7) == "playing" and called("StopStory", "quest"))
stories[7] = nil

gossip.text = "Stay a while and listen to the tale of the mine."
gossip.options = { { name = "Goodbye.", orderIndex = 0 } }
gossip.available, gossip.active = {}, {}
talking = true
fire("GOSSIP_SHOW")
local gossipClip = { source = { key = "quests" }, present = { header = "Ruuj Skogur", transcript = gossip.text } }
spokenCaption = { clip = gossipClip, words = Spoken:SplitCaption(gossip.text), speaking = true, activeWord = 1, progress = 0.1 }
narrator.driver._.scripts.OnUpdate()
calls, stops = {}, {}
XIVForeverDialogueBack._.scripts.OnClick()
check("leaving with B stops the conversation's voice", #stops == 2 and called("CloseGossip"))
settings.spokenStop = "never"
fire("GOSSIP_SHOW")
spokenCaption = { clip = gossipClip, words = Spoken:SplitCaption(gossip.text), speaking = true, activeWord = 1, progress = 0.1 }
narrator.driver._.scripts.OnUpdate()
calls, stops = {}, {}
XIVForeverDialogueBack._.scripts.OnClick()
check("with Voice stops on Never, leaving lets the voice read on", #stops == 0 and called("CloseGossip"))
settings.spokenStop = "accept"

local voiceText = "Stay a while and listen to the tale of the mine. The kobolds dug too deep and woke something below."
local gossipText = gossip.text
gossip.text = voiceText
settings.talkAuto = "normal"
fire("GOSSIP_SHOW")
local voiceClip = { source = gossipSource, present = { header = "Ruuj Skogur", transcript = voiceText } }
spokenHead = voiceClip
spokenCaption = { clip = voiceClip, words = Spoken:SplitCaption(voiceText), speaking = true, activeWord = 1, progress = 0.1 }
narrator.driver._.scripts.OnUpdate()
check("a voiced line shows the speaker and replay buttons", talk.frame.speaker:IsShown() and talk.frame.again:IsShown()
    and talk.voicing() == "playing")
check("and a conversation takes X and Y for them", claims.dialogue.keys.PAD3 == "XIVForeverDialoguePause"
    and claims.dialogue.keys.PAD4 == "XIVForeverDialogueReplay")
toggles, resumed = 0, 0
XIVForeverDialoguePause._.scripts.OnClick()
narrator.driver._.scripts.OnUpdate()
check("X stops the voice so it picks up at the text on screen, and the speaker shows muted", toggles == 1
    and spokenPaused and talk.voicing() == "paused")
talk.finishTyping()
spokenCaption.speaking = false
narrator.driver._.scripts.OnUpdate()
advance(20)
talk.frame._.scripts.OnUpdate(talk.frame)
check("a paused voice holds the page, even with auto-advance on", talk.speech.page == 1 and spokenPaused)
local pausedSpeech = talk.speech
XIVForeverDialoguePause._.scripts.OnClick()
talk.frame._.scripts.OnUpdate(talk.frame)
check("X again resumes it, and the page waits for the voice rather than turning at once", resumed == 1
    and not spokenPaused and talk.speech == pausedSpeech and talk.speech.page == 1)
spokenCaption.speaking = true
XIVForeverDialogueReplay._.scripts.OnClick()
check("Y plays the line again from its start: Spoken's stop, then its replay", toggles == 3 and not spokenPaused
    and talk.speech.page == 1 and not talk.speech.typed)
XIVForeverDialoguePause._.scripts.OnClick()
XIVForeverDialogueConfirm._.scripts.OnClick()
check("after X, A reads on in silence rather than resuming", resumed == 1 and spokenPaused and talk.speech.typed)
removed, resumed = {}, 0
XIVForeverDialogueBack._.scripts.OnClick()
check("leaving lets go of the paused line so later ones aren't stuck", removed[1] == voiceClip and resumed == 1
    and not spokenPaused)
spokenHead, previousLine = nil, voiceClip
fire("GOSSIP_SHOW")
spokenCaption = { clip = voiceClip, words = Spoken:SplitCaption(voiceText), speaking = true, activeWord = 1, progress = 0.1 }
narrator.driver._.scripts.OnUpdate()
spokenCaption = nil
narrator.driver._.scripts.OnUpdate()
calls = {}
XIVForeverDialogueReplay._.scripts.OnClick()
check("Y on a line that has finished plays it again", called("Previous") and spokenHead == voiceClip)
XIVForeverDialogueBack._.scripts.OnClick()
spokenHead, previousLine = nil, nil
settings.talkAuto = "off"
sounds = {}
fire("GOSSIP_SHOW")
XIVForeverDialoguePause._.scripts.OnClick()
check("X with no voice is refused", sounds[#sounds] == "blocked" and not talk.frame.speaker:IsShown())
XIVForeverDialogueBack._.scripts.OnClick()

local placeSource = { key = "places", Remove = gossipSource.Remove }
local placeClip = { source = placeSource, present = { header = "Elwynn Forest", transcript = "Northshire Valley." } }
spokenHead = placeClip
registered.info.Update(placeClip)
narrator.driver._.scripts.OnUpdate()
check("a place line offers its box to HUD Select", boxOffered and talk.frame.speaker:IsShown())
removed = {}
narrator.stopVoice()
check("stopping it from there takes the line off and closes the box", removed[1] == placeClip and not talk.isOpen()
    and not boxOffered)
registered.info.Update(nil)
spokenHead = nil
removed, resumed, toggles = {}, 0, 0
gossip.text = gossipText
spokenCaption = nil
talking = false

local expected = {}
local audio = { GossipFrequency = 2, StopAudioOnDisengage = true, StopOnAccept = true }
local shutdown = nil
local reader = { db = { profile = { Audio = audio }, RegisterCallback = function(_, event, fn)
    assert(event == "OnDatabaseShutdown")
    shutdown = fn
end }, ExpectedLine = function(_, event) return expected[event] end }
LibStub = function(major)
    assert(major == "AceAddon-3.0")
    return { GetAddon = function(_, name)
        assert(name == "SpokenQuests")
        return reader
    end }
end
local function tick()
    talk.frame._.scripts.OnUpdate(talk.frame)
    narrator.driver._.scripts.OnUpdate()
end
local function shown()
    return talk.frame.text
end

expected.GOSSIP_SHOW = gossip.text
talking = true
fire("GOSSIP_SHOW")
check("a new page starts with none of its letters showing and nothing lit", shown()._.alpha == 0
    and shown()._.gradient[1] == 0 and not talk.frame.lit:IsShown())
local popped = talk.frame.open._.parent
local function under(region, frame)
    local at = region._.parent
    while at do
        if at == frame then
            return true
        end
        at = at._.parent
    end
    return false
end
check("the open animation plays on the box's art only, since the game puts an animated frame's children back to their alpha from its start when it ends",
    under(talk.frame.bubble, popped) and under(talk.frame.name, popped) and under(talk.frame.gem, popped)
    and not under(shown(), popped) and not under(talk.frame.lit.text, popped))
tick()
advance(0.1)
spokenCallbacks.CLIP_QUEUED(gossipClip)
advance(1.2)
tick()
check("when Spoken will voice the gossip, its words wait unseen for the voice", talk.speech.held and shown()._.alpha == 0
    and not talk.speech.typed and not talk.frame.gem:IsShown())
local spokenWords = Spoken:SplitCaption(gossip.text)
for i, word in ipairs(spokenWords) do
    word.start, word.finish = i - 1, i
end
gossipClip.length = 4.4
spokenCaption = { clip = gossipClip, words = spokenWords, totalWeight = #spokenWords, speaking = true, activeWord = 3,
    progress = 0.2, typewriter = true, typewriterBy = "letter" }
local function hear(at)
    spokenCaption.progress = at / #spokenWords
    spokenCaption.activeWord = math.floor(at) + 1
    narrator.driver._.scripts.OnUpdate()
    talk.frame._.scripts.OnUpdate(talk.frame)
end
local function typeFor(seconds)
    advance(seconds)
    talk.frame._.scripts.OnUpdate(talk.frame)
end
hear(2.2)
check("the voice starts and the word Spoken lights types out over its time, the whole page set so no word jumps lines",
    not talk.speech.held and near(talk.speech.edge, 8.2) and near(shown()._.gradient[1], 8.2)
    and shown()._.text == gossip.text and not talk.speech.typed)
hear(2.7)
check("its letters fill in as the voice goes on", near(shown()._.gradient[1], 11.2))
hear(3)
check("and the next word starts where that one ends", shown()._.gradient[1] == 13)
talk.speech.rate = talk.SPEEDS.instant
typeFor(1)
check("the voice sets the pace, not the text speed", shown()._.gradient[1] == 13 and not talk.speech.typed)
talk.speech.fade = talk.FADES.soft
hear(3)
check("a soft fade runs just ahead of the voice", shown()._.gradient[1] == 13
    and near(shown()._.gradient[2], talk.VOICE_CPS * talk.FADES.soft))
talk.speech.fade = 0
hear(3.3)
check("with Fade-in off the edge is hard", shown()._.gradient[1] == 14 and shown()._.gradient[2] == 1)
settings.talkVoiceType = "word"
talk.speech.fade = talk.FADES.soft
hear(4.2)
check("typed by word, the word the voice reaches sweeps in over the fade-in time",
    near(shown()._.gradient[1], 17 + 7 * (0.2 / 11 * 4.4) / talk.FADES.soft)
    and near(shown()._.gradient[2], talk.VOICE_CPS * talk.FADES.soft))
hear(4.6)
check("its fade never reaches into the next word", near(shown()._.gradient[1] + shown()._.gradient[2], 24))
hear(4.9)
check("and once in, the whole word shows and nothing past it", shown()._.gradient[1] == 23 and shown()._.gradient[2] == 1)
talk.speech.fade = 0
hear(5.01)
check("with Fade-in off a word appears whole at once", shown()._.gradient[1] == 26 and shown()._.gradient[2] == 1)
settings.talkVoiceType = "off"
hear(5.5)
check("with voiced typing off the voice doesn't drive the words", talk.speech.edge == nil)
settings.talkVoiceType = "letter"
talk.speech.fade, talk.speech.rate = talk.FADES.xiv, talk.SPEEDS.xiv
hear(3.3)
settings.talkHighlight = true
narrator.driver._.scripts.OnUpdate()
local lit = talk.frame.lit
check("a lit word shows through a window onto a red copy of the page, the page itself never rewritten",
    lit:IsShown() and lit._.clips and shown()._.text == gossip.text and lit.text._.text == gossip.text
    and lit.text._.color[1] == talk.MARK[1] and near(lit.text._.gradient[1], shown()._.gradient[1])
    and not talk.speech.typed)
check("the window covers that word, measured on the page's own lines",
    near(lit._.points.TOPLEFT[3], talk.TEXT_X + 13 * 7 - talk.MARK_PAD) and near(lit._.width, 3 * 7 + 2 * talk.MARK_PAD)
    and near(lit._.height, talk.PITCH) and near(-lit._.points.TOPLEFT[4], talk.BASELINE - talk.ASCENT * talk.SIZE - 3))
hear(4.2)
check("and moves on with the voice", near(lit._.points.TOPLEFT[3], talk.TEXT_X + 17 * 7 - talk.MARK_PAD)
    and shown()._.text == gossip.text)
settings.talkHighlight = false
narrator.driver._.scripts.OnUpdate()
check("with Highlight words off the window closes", not lit:IsShown())
check("spaces count as letters, color codes don't", talk.letters("|cff9c1a1aa|r b\nc") == 5)
spokenCaption.speaking = false
narrator.driver._.scripts.OnUpdate()
typeFor(1)
check("the page counts as read once the voice is past it", talk.speech.typed and shown()._.alpha == 1)
XIVForeverDialogueBack._.scripts.OnClick()
spokenCaption = nil

fire("GOSSIP_SHOW")
advance(0.5)
tick()
check("with no line queued yet the words keep waiting", talk.speech.held)
advance(0.6)
tick()
check("past a second with no line queued, the words type by themselves", not talk.speech.held and not talk.speech.typed)
advance(1)
tick()
check("at XIV's pace", talk.speech.typed)
XIVForeverDialogueBack._.scripts.OnClick()

fire("GOSSIP_SHOW")
XIVForeverDialogueConfirm._.scripts.OnClick()
check("A while the words wait shows them all", not talk.speech.held and talk.speech.typed and shown()._.alpha == 1)
XIVForeverDialogueBack._.scripts.OnClick()

talk.open({ name = "Ruuj Skogur", style = "normal", text = string.rep("word ", 20) .. "target here" })
talk.light(101, 106)
check("a word on a wrapped line is found on that line, measured from where the line starts",
    near(talk.frame.lit._.points.TOPLEFT[3], talk.TEXT_X + 20 * 7 - talk.MARK_PAD)
    and near(-talk.frame.lit._.points.TOPLEFT[4], talk.BASELINE - talk.ASCENT * talk.SIZE + talk.PITCH - 3))
talk.close()

do
    settings.talkAt, settings.talkX, settings.talkY = "TOPLEFT", 40, -60
    talk.preview()
    local sample = talk.speech
    check("a preview opens a sample box where HUD Layout puts it, with nothing to click", talk.isOpen() and sample.sample
        and talk.frame._.points.TOPLEFT[3] == 40 and talk.frame._.points.TOPLEFT[4] == -60 and talk.frame._.points.BOTTOM == nil
        and not talk.frame:IsMouseEnabled())
    advance(2)
    talk.preview()
    check("previewing again keeps the same sample instead of starting it over", talk.speech == sample)
    advance(2)
    check("and holds it while changes keep coming", talk.isOpen())
    advance(1.5)
    check("then it closes by itself", not talk.isOpen() and talk.speech == nil)
    talk.open({ name = "Ruuj Skogur", style = "normal", text = "Real words." })
    local real = talk.speech
    settings.talkX = 80
    talk.preview()
    advance(4)
    check("a preview moves a real conversation's box but leaves the conversation alone", talk.speech == real and talk.isOpen()
        and talk.frame._.points.TOPLEFT[3] == 80)
    talk.close()
    settings.talkAt, settings.talkX, settings.talkY = "BOTTOM", 0, 27

    settings.yellAt, settings.yellX, settings.yellY = "TOP", 5, -90
    fire("CHAT_MSG_MONSTER_YELL", "Intruders!", "Hogger")
    check("a yell has a place of its own", talk.isOpen() and talk.frame._.points.TOP[3] == 5 and talk.frame._.points.TOP[4] == -90
        and talk.frame._.points.BOTTOM == nil)
    talk.open({ name = "Ruuj Skogur", style = "normal", text = "Real words." })
    check("which a conversation doesn't use", talk.frame._.points.BOTTOM[4] == 27 and talk.frame._.points.TOP == nil)
    check("moving either one in HUD Layout shows its own outline", talk.spots.talk._.points.BOTTOM[4] == 27
        and talk.spots.yell._.points.TOP[4] == -90)
    talk.close()
    advance(20)
    talk.preview(true)
    local shouted = talk.speech
    check("its preview is a shout in that place", shouted.sample and shouted.style == "shout" and talk.frame._.points.TOP[4] == -90)
    talk.preview()
    check("and the text box's preview takes over from it", talk.speech ~= shouted and talk.frame._.points.BOTTOM[4] == 27)
    advance(4)
    settings.yellAt, settings.yellX, settings.yellY = "BOTTOM", 0, 27
end

local readsAsked = {}
local readQueues = nil
local function readAsked(_, event, source, manual)
    readsAsked[#readsAsked + 1] = { event = event, source = source, manual = manual }
    if readQueues then
        spokenCallbacks.CLIP_QUEUED(readQueues)
    end
end
reader.DispatchDirectEvent, reader.InvokeQuestHandler = readAsked, readAsked
readQueues = gossipClip
fire("GOSSIP_SHOW")
check("as the box opens it asks Spoken to read the greeting now, not on its own timer a moment later",
    readsAsked[1].event == "GOSSIP_SHOW" and readsAsked[1].source == "XIV Forever" and talk.speech.held)
spokenCaption = { clip = gossipClip, words = spokenWords, totalWeight = #spokenWords, speaking = true, activeWord = 1,
    progress = 0 }
tick()
check("and the words start with the voice on the next frame", not talk.speech.held and talk.speech.paced)
XIVForeverDialogueBack._.scripts.OnClick()
spokenCaption, readQueues = nil, nil
fire("GOSSIP_SHOW")
check("when Spoken queues nothing, the words type at once instead of waiting", not talk.speech.held)
XIVForeverDialogueBack._.scripts.OnClick()
settings.spokenGreetingFirst = true
local readsBefore = #readsAsked
fire("GOSSIP_SHOW")
advance(0.1)
spokenCallbacks.CLIP_QUEUED(gossipClip)
advance(3)
tick()
check("with NPC voice before reading on, Spoken reads by itself after the hello, and the words wait for it past the usual limit",
    #readsAsked == readsBefore and talk.speech.held)
advance(8)
tick()
check("but not forever", not talk.speech.held)
XIVForeverDialogueBack._.scripts.OnClick()
settings.spokenGreetingFirst = false
fire("GOSSIP_CLOSED")
advance(2)
expected.QUEST_DETAIL = quest.text
fire("QUEST_DETAIL")
check("a quest page asks for its automatic read the same way",
    readsAsked[#readsAsked].event == "QUEST_DETAIL" and readsAsked[#readsAsked].manual == false)
fire("QUEST_FINISHED")
advance(2)
expected.QUEST_DETAIL = nil
reader.DispatchDirectEvent, reader.InvokeQuestHandler = nil, nil

gossip.available = { { title = "Kobold Camp Cleanup", questID = 7, repeatable = false } }
fire("GOSSIP_SHOW")
check("an NPC with quests for you waits for its greeting's voice like any other", talk.speech.held)
spokenCallbacks.CLIP_QUEUED({ source = gossipSource })
check("and its hello and Spoken's reading are left to Spoken, which cuts the hello only when it reads",
    #mutedFor == 0 and #removed == 0)
XIVForeverDialogueBack._.scripts.OnClick()
fire("GOSSIP_CLOSED")
gossip.available = {}

narrator.lendSpoken()
check("Greetings stands in for Spoken's, and Spoken's own stop on close is off, since it looks for the game's hidden window",
    audio.GossipFrequency == 1 and audio.StopAudioOnDisengage == false and audio.StopOnAccept == true)
check("NPC voice before reading stands in for Spoken's, off unless you turn it on", audio.GreetingFirst == false)
settings.spokenGreetingFirst = true
narrator.lendSpoken()
check("and on, Spoken lets the NPC speak first", audio.GreetingFirst == true)
settings.spokenGreetingFirst = false
settings.spokenGreetings = "once"
narrator.lendSpoken()
check("Once is Spoken's once per greeting", audio.GossipFrequency == 3)
shutdown()
check("Spoken's settings go back before its saved settings drop their defaults at logout", allGivenBack)
settings.dialogue = false
narrator.lendSpoken()
check("with Text boxes off Spoken gets all its own settings back", audio.GossipFrequency == "given back"
    and audio.GreetingFirst == "given back" and audio.StopAudioOnDisengage == "given back")
settings.dialogue = true
settings.spokenGreetings = "always"
expected.GOSSIP_SHOW = nil

local function pageThrough()
    for _ = 1, #talk.speech.pages * 2 do
        XIVForeverDialogueConfirm._.scripts.OnClick()
    end
end
talking = true
fire("GOSSIP_SHOW")
pageThrough()
stops = {}
choices.menu.items[1].run()
check("picking an option stops the voice of the page before it", #stops == 2)
fire("GOSSIP_CLOSED")
advance(2)
settings.spokenStop = "never"
fire("GOSSIP_SHOW")
pageThrough()
stops = {}
choices.menu.items[1].run()
check("with Voice stops on Never it reads on", #stops == 0)
fire("GOSSIP_CLOSED")
advance(2)
settings.spokenStop = "close"
quest.pvp = false
fire("QUEST_DETAIL")
pageThrough()
calls, stops = {}, {}
journal.main.spec.buttons[1].run()
check("with Voice stops on Close, accepting a quest lets its voice read on", #stops == 0 and called("AcceptQuest"))
fire("QUEST_FINISHED")
talking = false
advance(2)
check("and so does the window closing after it", #stops == 0 and not dialogue.isOpen())
settings.spokenStop = "accept"
talking = true
fire("QUEST_DETAIL")
pageThrough()
stops = {}
journal.main.spec.buttons[1].run()
check("on Close or accept, accepting stops it", #stops == 2)
fire("QUEST_FINISHED")
talking = false
advance(2)
talking = true
fire("GOSSIP_SHOW")
stops = {}
talking = false
fire("GOSSIP_CLOSED")
advance(0.2)
check("walking away stops the voice", #stops == 2 and not dialogue.isOpen())
advance(2)

talking = true
expected.GOSSIP_SHOW = gossip.text
spokenPaused = true
fire("GOSSIP_SHOW")
tick()
check("while Spoken is paused the words don't wait for its voice", not talk.speech.held)
XIVForeverDialogueBack._.scripts.OnClick()
spokenPaused = false
fire("GOSSIP_SHOW")
spokenCaption = { clip = gossipClip, words = spokenWords, totalWeight = #spokenWords, speaking = true, activeWord = 2,
    progress = 0.1 }
tick()
check("a voiced page follows the voice", not talk.speech.held and talk.speech.edge ~= nil and talk.speech.auto)
spokenPaused, spokenHead = true, gossipClip
tick()
check("when the game cuts the voice and Spoken pauses, the words type on at the text speed",
    talk.speech.edge == nil and not talk.speech.auto and not talk.speech.typed)
XIVForeverDialogueConfirm._.scripts.OnClick()
check("and A plays the voice again instead of skipping ahead", resumed == 1 and not spokenPaused and not talk.speech.typed)
spokenHead = nil
XIVForeverDialogueConfirm._.scripts.OnClick()
check("the next A goes on as usual", talk.speech.typed)
spokenCaption = nil
XIVForeverDialogueBack._.scripts.OnClick()
fire("GOSSIP_CLOSED")
advance(2)
expected.GOSSIP_SHOW = nil

settings.talkSpeed = "slow"
fire("GOSSIP_SHOW")
check("a line no voice reads starts typing at once", not talk.speech.held)
advance(1)
tick()
check("Slow text speed is still typing after a second", not talk.speech.typed)
advance(1.2)
tick()
check("and done after two, every letter shown", talk.speech.typed and shown()._.gradient[1] == talk.SHOW_ALL)
XIVForeverDialogueBack._.scripts.OnClick()

settings.talkSpeed, settings.talkFade = "instant", "soft"
fire("GOSSIP_SHOW")
advance(0.15)
tick()
check("Instant text with Soft fade-in fades the whole page in", not talk.speech.typed and math.abs(shown()._.alpha - 0.5) < 1e-6
    and shown()._.gradient[1] == talk.SHOW_ALL)
advance(0.2)
tick()
check("then it's all there", talk.speech.typed and shown()._.alpha == 1)
XIVForeverDialogueBack._.scripts.OnClick()

settings.talkSpeed = "xiv"
fire("GOSSIP_SHOW")
advance(0.1)
tick()
check("XIV speed with Soft fade-in sweeps the page in letter by letter, not all at once",
    near(shown()._.alpha, 70 / 210) and shown()._.gradient[1] == 0 and near(shown()._.gradient[2], 70))
XIVForeverDialogueBack._.scripts.OnClick()

settings.talkSpeed, settings.talkFade = "instant", "none"
fire("GOSSIP_SHOW")
advance(0.5)
tick()
check("Instant text with Fade-in off shows the whole page at once, however long the first frame took",
    talk.speech.typed and shown()._.alpha == 1 and shown()._.gradient[1] == talk.SHOW_ALL)
XIVForeverDialogueBack._.scripts.OnClick()
settings.talkSpeed, settings.talkFade = "xiv", "xiv"

settings.talkAuto = "fast"
fire("GOSSIP_SHOW")
advance(1)
tick()
advance(2)
tick()
check("Auto-advance waits while you read", talk.isOpen() and not choices.isOpen())
advance(0.5)
tick()
check("then turns the page on its own, and stops at the choices", choices.isOpen() and not talk.isOpen())
XIVForeverDialogueBack._.scripts.OnClick()
XIVForeverDialogueBack._.scripts.OnClick()
settings.talkAuto = "off"
talking = false
LibStub = nil

_G.dialogueUILoaded = true
registered = nil
assert(loadfile(dir .. "/Narrator.lua"))("XIVForever", ns)
check("with DialogueUI loaded XIV Forever doesn't offer itself to Spoken", registered == nil)
fire("CHAT_MSG_MONSTER_YELL", "Intruders!", "Hogger")
check("and yells stay out of the box", not talk.isOpen())
_G.dialogueUILoaded = false
narrator = ns.Narrator

local child = CreateFrame("Frame")
child.String = child:CreateFontString()
child.String:SetDrawLayer("ARTWORK", 0)
child.String:SetFont("Fonts\\FRIZQT__.TTF", 16)
child.Tail = child:CreateTexture()
child.Tail:SetDrawLayer("ARTWORK", 7)
child._.width, child._.height = 200, 48
local bubble = CreateFrame("Frame")
bubble._.child = child
bubbles = { bubble }
fire("CHAT_MSG_SAY")
balloons.driver._.scripts.OnUpdate(balloons.driver)
local skin = balloons.skins[child]
check("a bubble the game hasn't filled yet shows nothing of ours", child._.hiddenLayer == "BORDER"
    and not skin.pieces[1]:IsShown() and not skin.text:IsShown())
child.String:SetText("Hello")
balloons.driver._.scripts.OnUpdate(balloons.driver)
check("a chat bubble becomes a balloon: the game's frame, tail and text stop drawing, ours show",
    child._.hiddenLayer == "BORDER" and child.Tail._.layer == "BORDER" and child.String._.layer == "BORDER"
    and skin.pieces[1]:IsShown() and skin.tail:IsShown() and skin.text:IsShown() and skin.text._.text == "Hello"
    and skin.text._.file == talk.FONT and skin.text._.width == balloons.WRAP)
child.String:SetFont("Fonts\\FRIZQT__.TTF", 16)
balloons.driver._.scripts.OnUpdate(balloons.driver)
check("the game resetting its own font leaves our text alone", skin.text._.file == talk.FONT
    and skin.text._.size == balloons.SIZE)
check("the balloon grows up from the bottom of the game's bubble", skin.text._.points.BOTTOM[1] == child
    and skin.text._.points.BOTTOM[4] == balloons.BOTTOM)
local function edge(texture)
    local at = texture._.points.TOPLEFT
    return at[3], at[3] + texture._.width, at[4]
end
local l0, l1 = edge(skin.pieces[8])
local t0, t1, ty = edge(skin.tail)
local r0, r1 = edge(skin.pieces[9])
local _, c1 = edge(skin.pieces[7])
local d0 = edge(skin.pieces[10])
check("the tail sits in the bottom edge, butted to its neighbours so nothing overlaps as the bubble fades",
    near(c1, l0) and near(l1, t0) and near(t1, r0) and near(r1, d0) and t0 < 0 and t1 > 0
    and ty == skin.pieces[8]._.points.TOPLEFT[4])
child.String:SetText("")
balloons.driver._.scripts.OnUpdate(balloons.driver)
check("an emptied bubble keeps its last words while it fades", skin.text._.text == "Hello" and skin.text:IsShown())
settings.balloons = false
balloons.changed()
check("and turning balloons off puts the game's bubble back", child._.hiddenLayer == nil
    and child.Tail._.layer == "ARTWORK" and child.Tail._.sublevel == 7 and child.String._.layer == "ARTWORK"
    and child.String._.sublevel == 0 and not skin.pieces[1]:IsShown() and not skin.text:IsShown())

_G.dialogueUILoaded = true
settings.dialogue = true
dialogue.changed()
check("with DialogueUI loaded the game's windows get their events back", CustomGossipFrameManager:IsEventRegistered("GOSSIP_SHOW")
    and QuestFrame:IsEventRegistered("QUEST_DETAIL") and ItemTextFrame:IsEventRegistered("ITEM_TEXT_READY")
    and GossipFrame:IsEventRegistered("QUEST_LOG_UPDATE") and not GossipFrame:IsEventRegistered("GOSSIP_SHOW"))

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
