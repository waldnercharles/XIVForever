local _, xiv = ...

local dialogue = {}
xiv.Dialogue = dialogue

dialogue.CLAIM = "dialogue"
dialogue.GONE_DELAY = 0.1
dialogue.FINISH_DELAY = 0.3
dialogue.FORCE_DELAY = 1.5
dialogue.PROMPT = "What will you do?"
dialogue.CANCEL = "Cancel"
dialogue.SERVICES = {
    [132050] = "bank",
    [132051] = "battlemaster",
    [132052] = "inn",
    [132054] = "spiritHealer",
    [132055] = "charter",
    [132056] = "tabard",
    [132057] = "flight",
    [132058] = "trainer",
    [132059] = "unlearn",
    [132060] = "vendor",
}
dialogue.SYMBOLS = xiv.MEDIA .. "Textures\\MapSymbols"
dialogue.SYMBOL_COLUMNS = 8
dialogue.SYMBOL_ROWS = 4
dialogue.SYMBOL_CELLS = {
    vendor = 0, trainer = 1, unlearn = 1, inn = 2, flight = 3, bank = 4, battlemaster = 5, spiritHealer = 6,
    charter = 7, tabard = 7, company = 7, market = 8, mail = 9, airship = 10, ferry = 11, repairs = 12,
    marauders = 13, gladiators = 14, archers = 15, rogues = 16, conjurers = 17, thaumaturges = 18, arcanists = 19,
    alchemists = 20, blacksmiths = 21, culinarians = 22, materia = 23, skysteel = 24, fishermen = 25, botanists = 26,
    leatherworkers = 27, miners = 28, weavers = 29, goldsmiths = 30,
}
dialogue.TALK_ICON = 132053
dialogue.TRACKING = "Interface\\Minimap\\Tracking\\"
dialogue.ARTICLES = { "the ", "a ", "an " }
dialogue.TRAINER = " trainer"
dialogue.WAYS = {
    { xiv = "bank", wow = "Banker", names = { "bank", "bank of stormwind", "bank of ironforge", "northern bank",
        "southern bank", "trade district bank", "dwarven district bank", "aldor bank", "scryers bank" } },
    { xiv = "market", wow = "Auctioneer", names = { "auction house", "trade district auction house",
        "dwarven district auction house" } },
    { xiv = "inn", wow = "Innkeeper", names = { "inn", "alliance inn", "horde inn", "trade district inn",
        "dwarven district inn", "aldor inn", "scryers inn", "silvermoon city inn", "wayfarer's rest tavern",
        "world's end tavern" } },
    { xiv = "mail", wow = "Mailbox", names = { "mailbox" } },
    { wow = "StableMaster", names = { "stable master", "stable", "old town stable master",
        "dwarven district stable master", "aldor stable", "scryers stable" } },
    { xiv = "flight", wow = "FlightMaster", names = { "flight master", "gryphon master", "gryphon handler",
        "wind rider master", "hippogryph master", "bat handler", "dragonhawk master" } },
    { xiv = "airship", wow = "FlightMaster", names = { "zeppelin master", "zeppelin masters",
        "eastern zeppelin tower", "western zeppelin tower", "windshapers' transport to mulgore" } },
    { xiv = "ferry", names = { "deeprun tram", "ferry master", "rut'theran ferry", "stormwind harbor", "ship to stormwind" } },
    { xiv = "company", wow = 132055, names = { "guild master", "guild master & vendor", "guild services" } },
    { xiv = "battlemaster", wow = "BattleMaster", names = { "battlemaster", "battlemasters", "alliance battlemasters",
        "horde battlemasters", "arena battlemasters" } },
    { xiv = "gladiators", wow = "Class", names = { "weapon master", "weapons master", "weapons trainer" } },
    { xiv = "trainer", wow = "Class", names = { "class trainer", "class trainers" } },
    { xiv = "trainer", wow = "Profession", names = { "profession trainer", "profession trainers" } },
    { wow = "Barbershop", names = { "barber", "barbershop" } },
    { xiv = "repairs", wow = "Repair", names = { "repairs" } },
    { xiv = "vendor", wow = 132060, names = { "vendor", "vendors", "general goods", "trade goods", "trade supplies" } },
    { xiv = "vendor", wow = "Food", names = { "food & drink" } },
    { xiv = "vendor", wow = "Reagents", names = { "reagents", "poisons & reagents" } },
    { xiv = "spiritHealer", names = { "portals", "portal trainer" } },
    { xiv = "marauders", wow = "Class", names = { "warrior" } },
    { xiv = "gladiators", wow = "Class", names = { "paladin" } },
    { xiv = "archers", wow = "Class", names = { "hunter" } },
    { xiv = "rogues", wow = "Class", names = { "rogue" } },
    { xiv = "conjurers", wow = "Class", names = { "priest", "druid", "shaman" } },
    { xiv = "thaumaturges", wow = "Class", names = { "mage" } },
    { xiv = "arcanists", wow = "Class", names = { "warlock" } },
    { xiv = "alchemists", wow = "Profession", names = { "alchemy" } },
    { xiv = "blacksmiths", wow = "Profession", names = { "blacksmithing" } },
    { xiv = "culinarians", wow = "Profession", names = { "cooking" } },
    { xiv = "materia", wow = "Profession", names = { "enchanting" } },
    { xiv = "skysteel", wow = "Profession", names = { "engineering" } },
    { xiv = "conjurers", wow = "Profession", names = { "first aid" } },
    { xiv = "fishermen", wow = "Profession", names = { "fishing" } },
    { xiv = "botanists", wow = "Profession", names = { "herbalism" } },
    { xiv = "leatherworkers", wow = "Profession", names = { "leatherworking", "skinning" } },
    { xiv = "miners", wow = "Profession", names = { "mining" } },
    { xiv = "weavers", wow = "Profession", names = { "tailoring" } },
    { xiv = "goldsmiths", wow = "Profession", names = { "jewelcrafting" } },
    { xiv = "arcanists", wow = "Profession", names = { "inscription" } },
}
dialogue.GAME_ICON = 16 / 24
dialogue.WHOLE = { 0, 1, 0, 1 }
dialogue.LOCKED = "%s (%s)"
dialogue.NEED_LEVEL = "Lv. %d"
dialogue.AFTER = "after %s"
dialogue.REASONS = "%s, %s"
dialogue.ACCEPT = "Accept"
dialogue.DECLINE = "Decline"
dialogue.HAND_OVER = "Hand Over"
dialogue.COMPLETE = "Complete"
dialogue.YES = "Yes"
dialogue.NO = "No"
dialogue.PVP = "This quest flags you for PvP. Accept it?"
dialogue.PAY = "Pay %s to complete this quest?"
dialogue.SALE = "Picking gil gives you this, which sells for %s."
dialogue.SALE_COLOR = { 1, 0.82, 0 }
dialogue.UPGRADE = "upgrade"
dialogue.PICKS = 9
dialogue.MECHANICAL = 9
dialogue.DEMON = 3
dialogue.SPIRITS = { "spirit", "ghost", "specter", "spectre", "wraith", "phantom", "shade", "apparition", "banshee", "wisp" }
dialogue.POWERS = { "c'thun", "yogg", "n'zoth", "y'shaarj", "old god", "sargeras", "kil'jaeden", "archimonde" }
dialogue.GOSSIP_EVENTS = { "GOSSIP_SHOW", "GOSSIP_CLOSED" }
dialogue.GOSSIP_FRAME_EVENTS = { "GOSSIP_SHOW", "GOSSIP_CLOSED", "QUEST_LOG_UPDATE" }
dialogue.QUEST_EVENTS = { "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_FINISHED",
    "QUEST_ITEM_UPDATE", "QUEST_LOG_UPDATE", "UNIT_PORTRAIT_UPDATE", "PORTRAITS_UPDATED", "LEARNED_SPELL_IN_SKILL_LINE" }
dialogue.BOOK_EVENTS = { "ITEM_TEXT_BEGIN", "ITEM_TEXT_TRANSLATION", "ITEM_TEXT_READY", "ITEM_TEXT_CLOSED" }
dialogue.OURS = { "GOSSIP_SHOW", "GOSSIP_CLOSED", "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE",
    "QUEST_FINISHED", "QUEST_ITEM_UPDATE", "GET_ITEM_INFO_RECEIVED", "ITEM_TEXT_READY", "ITEM_TEXT_CLOSED" }
dialogue.ENTITIES = { amp = "&", lt = "<", gt = ">", quot = "\"", nbsp = " " }
dialogue.CONFIRMS = { "GOSSIP_CONFIRM", "QUEST_ACCEPT_CONFIRM", "CONFIRM_BINDER", "CONFIRM_TALENT_WIPE" }
dialogue.CONFIRM_EVENTS = { "GOSSIP_CONFIRM", "GOSSIP_CONFIRM_CANCEL", "GOSSIP_CLOSED", "QUEST_ACCEPT_CONFIRM",
    "CONFIRM_BINDER", "CONFIRM_TALENT_WIPE" }
dialogue.COST = "%s\n\n%s"
dialogue.LOCK = 1
dialogue.LOCK_LONG = 4
dialogue.LOCK_COST = 500 * 100 * 100
dialogue.LOCK_SHARE = 0.05

dialogue.active = false
dialogue.muted = {}
dialogue.kind = nil
dialogue.script = nil
dialogue.serial = 0
dialogue.waiting = false
dialogue.refresh = nil
dialogue.types = {}
dialogue.events = CreateFrame("Frame")
dialogue.confirms = CreateFrame("Frame")
dialogue.confirming = nil
dialogue.buttons = {}
dialogue.symbolCoords = {}
dialogue.ways = {}

for cell = 0, dialogue.SYMBOL_COLUMNS * dialogue.SYMBOL_ROWS - 1 do
    local left = cell % dialogue.SYMBOL_COLUMNS / dialogue.SYMBOL_COLUMNS
    local top = math.floor(cell / dialogue.SYMBOL_COLUMNS) / dialogue.SYMBOL_ROWS
    dialogue.symbolCoords[cell] = { left, left + 1 / dialogue.SYMBOL_COLUMNS, top, top + 1 / dialogue.SYMBOL_ROWS }
end

for _, way in ipairs(dialogue.WAYS) do
    if type(way.wow) == "string" then
        way.wow = dialogue.TRACKING .. way.wow
    end
    for _, name in ipairs(way.names) do
        dialogue.ways[name] = way
    end
end

local talk = xiv.Talk
local choices = xiv.Choices
local journal = xiv.Journal

local function interacting()
    local T = Enum.PlayerInteractionType
    local manager = C_PlayerInteractionManager
    return manager.IsInteractingWithNpcOfType(T.Gossip) or manager.IsInteractingWithNpcOfType(T.QuestGiver)
end

local function speaker()
    if not UnitExists("npc") then
        return nil
    end
    local name = UnitName("npc")
    if xiv.isSecret(name) then
        return nil
    end
    return name
end

local function nameHas(name, list)
    local lower = string.lower(name)
    for _, word in ipairs(list) do
        if string.find(lower, word, 1, true) then
            return true
        end
    end
    return false
end

function dialogue.styleFor(name)
    if not xiv.setting("dialogueStyles") then
        return "normal"
    end
    if not UnitExists("npc") then
        return "dark"
    end
    local guid = UnitGUID("npc")
    if not xiv.isSecret(guid) and string.find(guid, "^GameObject") then
        return "dark"
    end
    local style = dialogue.types[UnitCreatureType("npc") or ""]
    if style then
        return style
    end
    if name and nameHas(name, dialogue.POWERS) then
        return "unknown"
    end
    if name and nameHas(name, dialogue.SPIRITS) then
        return "ghostly"
    end
    return "normal"
end

local function npcSpeech(text, event)
    local name = speaker()
    return { name = name, style = dialogue.styleFor(name), text = text or "", event = event }
end

local function release()
    xiv.Binds.release(dialogue.CLAIM)
end

local function claim()
    local B = dialogue.buttons
    local keys = { SPACE = B.confirm:GetName(), ESCAPE = B.back:GetName() }
    for _, pair in ipairs({ { "PAD1", B.confirm }, { "PAD2", B.back }, { "PAD3", B.pause }, { "PAD4", B.replay },
        { "PADDUP", B.up }, { "PADDDOWN", B.down }, { "PADDLEFT", B.left }, { "PADDRIGHT", B.right } }) do
        for _, key in ipairs(xiv.Pad.allVariants(pair[1])) do
            keys[key] = pair[2]:GetName()
        end
    end
    for number = 1, dialogue.PICKS do
        keys[tostring(number)] = B.picks[number]:GetName()
    end
    xiv.Binds.claim(dialogue.CLAIM, keys, false, false, false, true)
end

function dialogue.isOpen()
    return dialogue.kind ~= nil
end

function dialogue.finish()
    dialogue.serial = dialogue.serial + 1
    dialogue.script = nil
    dialogue.waiting = false
    dialogue.refresh = nil
    xiv.Narrator.detach()
    choices.close()
    talk.close()
    xiv.DialogueCamera.stop()
    if dialogue.confirming then
        journal.closeMain()
        dialogue.kind = "ask"
        return
    end
    dialogue.kind = nil
    journal.close()
    release()
end

function dialogue.close()
    local kind = dialogue.kind
    xiv.Narrator.hush("close")
    dialogue.finish()
    if kind == "gossip" then
        C_GossipInfo.CloseGossip()
    elseif kind == "quest" then
        CloseQuest()
    elseif kind == "book" then
        CloseItemText()
    end
end

local function later(delay, force)
    local serial = dialogue.serial
    C_Timer.After(delay, function()
        if serial == dialogue.serial and dialogue.isOpen() and (force or not interacting()) then
            if not dialogue.waiting then
                xiv.Narrator.hush("close")
            end
            dialogue.finish()
        end
    end)
end

local function wait(why)
    dialogue.waiting = true
    xiv.Narrator.hush(why)
    choices.close()
    journal.close()
    later(dialogue.FORCE_DELAY, true)
end

local function arrived()
    dialogue.serial = dialogue.serial + 1
    dialogue.waiting = false
end

local function choiceStyle(menu)
    local style = xiv.setting("dialogueChoices")
    if style == "auto" then
        return menu.chat and "band" or "field"
    end
    return style
end

function dialogue.offer()
    local script = dialogue.script
    talk.close()
    script.menu.back = script.menu.back or dialogue.close
    choices.open(script.menu, choiceStyle(script.menu))
end

local function speak(at)
    local script = dialogue.script
    script.at = at
    local speech = script.speeches[at]
    speech.click = dialogue.click
    speech.proceed = dialogue.confirm
    speech.pageFn = function(page)
        xiv.Narrator.page(speech, page)
    end
    talk.open(speech)
    xiv.Narrator.attach(speech)
end

local function present(kind, speeches, menu, done, refresh)
    arrived()
    dialogue.kind = kind
    dialogue.refresh = refresh
    choices.close()
    journal.close()
    local list = {}
    for _, speech in ipairs(speeches) do
        if talk.paginateSpeech(speech) > 0 then
            list[#list + 1] = speech
        end
    end
    dialogue.script = { speeches = list, at = 0, menu = menu, done = done }
    claim()
    if kind ~= "book" then
        xiv.DialogueCamera.start()
    end
    if #list > 0 then
        speak(1)
        return
    end
    talk.close()
    xiv.Narrator.detach()
    if menu then
        dialogue.offer()
        return
    end
    if done then
        done()
        return
    end
    dialogue.close()
end

local function offerMark(id, repeatable)
    return { xiv.QuestMarks.kind(id), repeatable and "again" or "offer" }
end

local function activeMark(id, complete)
    return { xiv.QuestMarks.kind(id), complete and "report" or "reportLocked" }
end

local function lockedLabel(quest)
    local why = quest.need and string.format(dialogue.NEED_LEVEL, quest.need)
    if quest.after then
        local after = string.format(dialogue.AFTER, quest.after)
        why = why and string.format(dialogue.REASONS, why, after) or after
    end
    return string.format(dialogue.LOCKED, quest.title, why)
end

local function lockedRows(items, known)
    local above = xiv.setting("dialogueLockedLevels")
    local chains = xiv.setting("dialogueLockedChains")
    local prereqs = xiv.setting("dialogueLockedPrereqs")
    if above == 0 and not chains and not prereqs then
        return
    end
    local low = xiv.setting("dialogueLowQuests")
    for _, quest in ipairs(xiv.QuestMarks.locked("npc", above, chains, prereqs)) do
        if not known[quest.id] and (low or not quest.low) then
            items[#items + 1] = { label = lockedLabel(quest), mark = { quest.kind, quest.state .. "Locked" },
                disabled = true }
        end
    end
end

local function wayTo(option)
    if (option.overrideIconID or option.icon) ~= dialogue.TALK_ICON then
        return nil
    end
    local name = string.lower(option.name):gsub("%.$", "")
    for _, article in ipairs(dialogue.ARTICLES) do
        if name:sub(1, #article) == article then
            name = name:sub(#article + 1)
            break
        end
    end
    local way = dialogue.ways[name]
    if way == nil and name:sub(-#dialogue.TRAINER) == dialogue.TRAINER then
        way = dialogue.ways[name:sub(1, -#dialogue.TRAINER - 1)]
    end
    return way
end

local function symbol(item, name)
    local cell = dialogue.SYMBOL_CELLS[name]
    if cell then
        item.icon, item.coords, item.iconScale = dialogue.SYMBOLS, dialogue.symbolCoords[cell], 1
    end
end

local function optionIcon(item, option, way)
    local style = xiv.setting("dialogueIcons")
    local file = option.overrideIconID or option.icon
    if style == "wow" then
        item.icon, item.coords, item.iconScale = way and way.wow or file, dialogue.WHOLE, dialogue.GAME_ICON
    elseif style == "xiv" then
        symbol(item, way and way.xiv or dialogue.SERVICES[file])
    end
end

local function menuOf(items, chat)
    if #items == 0 then
        return nil
    end
    items[#items + 1] = { label = dialogue.CANCEL, run = dialogue.close }
    return { prompt = dialogue.PROMPT, items = items, chat = chat }
end

local function gossipActive(quest)
    return { label = quest.title, mark = activeMark(quest.questID, quest.isComplete), run = function()
        wait("move")
        C_GossipInfo.SelectActiveQuest(quest.questID)
    end }
end

local function gossipOffers(items, available, trivial)
    for _, quest in ipairs(available) do
        if (quest.isTrivial == true) == trivial then
            items[#items + 1] = { label = quest.title, mark = offerMark(quest.questID, quest.repeatable),
                run = function()
                    wait("move")
                    C_GossipInfo.SelectAvailableQuest(quest.questID)
                end }
        end
    end
end

function dialogue.gossip()
    local options = C_GossipInfo.GetOptions()
    table.sort(options, function(a, b)
        return a.orderIndex < b.orderIndex
    end)
    local available = C_GossipInfo.GetAvailableQuests()
    local active = C_GossipInfo.GetActiveQuests()
    if #available == 0 and #active == 0 and #options == 1 and not C_GossipInfo.ForceGossip()
        and options[1].selectOptionWhenOnlyOption then
        C_GossipInfo.SelectOptionByIndex(options[1].orderIndex)
        return
    end

    local items = {}
    local known = {}
    for _, quest in ipairs(active) do
        known[quest.questID] = true
        if quest.isComplete then
            items[#items + 1] = gossipActive(quest)
        end
    end
    gossipOffers(items, available, false)
    if xiv.setting("dialogueLowQuests") then
        gossipOffers(items, available, true)
    end
    for _, quest in ipairs(available) do
        known[quest.questID] = true
    end
    for _, quest in ipairs(active) do
        if not quest.isComplete then
            items[#items + 1] = gossipActive(quest)
        end
    end
    lockedRows(items, known)

    local chat = #items == 0
    for _, option in ipairs(options) do
        local way = wayTo(option)
        chat = chat and dialogue.SERVICES[option.overrideIconID or option.icon] == nil
        local item = { label = option.name, run = function()
            wait("move")
            C_GossipInfo.SelectOptionByIndex(option.orderIndex)
        end }
        optionIcon(item, option, way)
        items[#items + 1] = item
    end
    present("gossip", { npcSpeech(C_GossipInfo.GetText(), "GOSSIP_SHOW") }, menuOf(items, chat), dialogue.close)
end

local function greetingActives(items, known, complete)
    for i = 1, GetNumActiveQuests() do
        local title, done = GetActiveTitle(i)
        local id = GetActiveQuestID(i)
        known[id] = true
        if (done == true) == complete then
            items[#items + 1] = { label = title, mark = activeMark(id, done), run = function()
                wait("move")
                SelectActiveQuest(i)
            end }
        end
    end
end

local function greetingOffers(items, known, trivial)
    for i = 1, GetNumAvailableQuests() do
        local isTrivial, _, repeatable, _, questID = GetAvailableQuestInfo(i)
        known[questID] = true
        if (isTrivial == true) == trivial then
            items[#items + 1] = { label = GetAvailableTitle(i), mark = offerMark(questID, repeatable),
                run = function()
                    wait("move")
                    SelectAvailableQuest(i)
                end }
        end
    end
end

function dialogue.greeting()
    local items = {}
    local known = {}
    greetingActives(items, known, true)
    greetingOffers(items, known, false)
    if xiv.setting("dialogueLowQuests") then
        greetingOffers(items, known, true)
    end
    greetingActives(items, known, false)
    lockedRows(items, known)
    present("quest", { npcSpeech(GetGreetingText(), "QUEST_GREETING") }, menuOf(items, false), dialogue.close)
end

local function stay()
end

local function settle()
    journal.closeAsk()
    dialogue.confirming = nil
    if dialogue.kind == "ask" then
        dialogue.kind = nil
        release()
    end
end

local function ask(text, yes, start, no, lock)
    local function refuse()
        settle()
        no()
    end
    local spec = { kind = "ask", text = text, back = refuse, start = start, buttons = {
        { label = dialogue.YES, disabled = lock > 0, run = function()
            settle()
            yes()
        end },
        { label = dialogue.NO, run = refuse },
    } }
    local panel = journal.open(spec)
    if lock > 0 then
        C_Timer.After(lock, function()
            if panel.spec == spec then
                spec.buttons[1].disabled = false
                journal.render(panel)
            end
        end)
    end
end

function dialogue.question(text, yes)
    if not dialogue.isOpen() then
        dialogue.kind = "ask"
        claim()
    end
    ask(text, yes, "last", stay, 0)
end

local function showJournal(spec)
    return function()
        talk.close()
        journal.open(spec)
    end
end

local function itemTip(kind, index)
    return function()
        GameTooltip:SetQuestItem(kind, index)
    end
end

local function questItems(list, kind, count)
    for i = 1, count do
        local _, texture, n, _, usable = GetQuestItemInfo(kind, i)
        list[#list + 1] = { icon = texture, count = n > 1 and tostring(n) or nil, tip = itemTip(kind, i), index = i,
            n = n, usable = usable, link = GetQuestItemLink(kind, i) }
    end
end

local function pawnGain(link)
    local item = PawnGetItemData(link)
    if not item or not item.Link then
        return nil
    end
    local scales, levels = PawnIsItemAnUpgrade(item)
    if not scales then
        return (levels and PawnCommon.ShowItemLevelUpgrades) and 0 or nil
    end
    local top = 0
    for _, scale in ipairs(scales) do
        local _, value = PawnGetSingleValueFromItem(item, scale.ScaleName)
        local share = scale.PercentUpgrade
        top = math.max(top, scale.ExistingItemLink and value * share / (1 + share) or value)
    end
    return top
end

local function cheapGain(link)
    local top = nil
    for _, entry in ipairs(CheapUpgrades:WatchedInfo(link)) do
        local info = entry.info
        if info.state == dialogue.UPGRADE then
            top = math.max(top or 0, info.gain)
        end
    end
    return top
end

local function upgradeGain(link)
    local gain = PawnIsItemAnUpgrade and pawnGain(link)
    if gain then
        return gain, 2
    end
    return CheapUpgrades and cheapGain(link), 1
end

local function markRewards(list, upgrades)
    local best, top, rank = nil, 0, 0
    for _, item in ipairs(list) do
        item.cannot = not item.usable
        item.upgrade = false
        if upgrades and item.usable then
            local gain, source = upgradeGain(item.link)
            if gain and (source > rank or source == rank and gain > top) then
                best, top, rank = item, gain, source
            end
        end
    end
    if best then
        best.upgrade = true
    end
end

local function bestSale(list)
    local best, top = nil, 0
    for _, item in ipairs(list) do
        local price = item.link and select(11, C_Item.GetItemInfo(item.link))
        local worth = (price or 0) * item.n
        if worth > top then
            best, top = item, worth
        end
    end
    return best, top
end

local function saleTip(index, worth)
    return function()
        local C = dialogue.SALE_COLOR
        GameTooltip:SetQuestItem("choice", index)
        GameTooltip:AddLine(string.format(dialogue.SALE, xiv.Money.text(worth)), C[1], C[2], C[3], true)
    end
end

local function markSale(list, style)
    local best, worth = bestSale(list)
    if not best then
        return
    end
    if style == "coin" then
        best.best = true
        return
    end
    list[#list + 1] = { part = journal.PARTS.sack, count = xiv.Money.price(worth), index = best.index,
        tip = saleTip(best.index, worth) }
end

local function fillRewards(spec)
    spec.exp = GetRewardXP()
    spec.money = GetRewardMoney()
    spec.items = {}
    spec.choices = {}
    questItems(spec.items, "reward", GetNumQuestRewards())
    local count = GetNumQuestChoices()
    questItems(count > 1 and spec.choices or spec.items, "choice", count)

    local upgrades = xiv.setting("rewardUpgrades")
    markRewards(spec.items, upgrades)
    markRewards(spec.choices, upgrades)

    local sale = xiv.setting("rewardGil")
    if sale ~= "off" and count > 1 then
        markSale(spec.choices, sale)
    end
end

local function questLevel(id)
    local index = C_QuestLog.GetLogIndexForQuestID(id)
    if index then
        return C_QuestLog.GetInfo(index).level
    end
    return xiv.QuestMarks.level(id)
end

local function questSpec(kind)
    local id = GetQuestID()
    local spec = { kind = kind, title = GetTitleText(), mark = { "side", "offer" }, back = dialogue.close }
    if id > 0 then
        spec.mark[1] = xiv.QuestMarks.kind(id)
        spec.level = questLevel(id)
    end
    fillRewards(spec)
    return spec
end

local function accept()
    if QuestGetAutoAccept() then
        AcknowledgeAutoAcceptQuest()
    else
        AcceptQuest()
    end
    wait("accept")
end

function dialogue.detail()
    local spec = questSpec("accept")
    if xiv.setting("questBanners") then
        spec.scene = xiv.QuestScene.compose(GetQuestID())
    end
    local objectives = GetObjectiveText()
    spec.description = objectives ~= "" and objectives or nil
    spec.buttons = {
        { label = dialogue.ACCEPT, run = function()
            if QuestFlagsPVP() then
                ask(dialogue.PVP, accept, nil, stay, 0)
                return
            end
            accept()
        end },
        { label = dialogue.DECLINE, run = dialogue.close },
    }
    present("quest", { npcSpeech(GetQuestText(), "QUEST_DETAIL") }, nil, showJournal(spec), function()
        fillRewards(spec)
    end)
end

local function handIn()
    wait("move")
    CompleteQuest()
end

local function fillRequest(spec, completable)
    spec.slots = {}
    questItems(spec.slots, "required", GetNumQuestItems())
    local money = GetQuestMoneyToGet()
    if money > 0 then
        spec.slots[#spec.slots + 1] = { part = journal.PARTS.sack, count = xiv.Money.count(money) }
    end
    for _, slot in ipairs(spec.slots) do
        slot.ghost = not completable
    end
end

function dialogue.progress()
    local speeches = { npcSpeech(GetProgressText(), "QUEST_PROGRESS") }
    local completable = IsQuestCompletable()
    if GetNumQuestItems() == 0 and GetQuestMoneyToGet() == 0 then
        present("quest", speeches, nil, completable and handIn or dialogue.close)
        return
    end
    local spec = { kind = "request", back = dialogue.close, buttons = {
        { label = dialogue.HAND_OVER, run = handIn, disabled = not completable },
        { label = dialogue.CANCEL, run = dialogue.close },
    } }
    fillRequest(spec, completable)
    present("quest", speeches, nil, showJournal(spec), function()
        fillRequest(spec, completable)
    end)
end

local function reward(choice)
    local take = function()
        wait("accept")
        GetQuestReward(choice)
    end
    local money = GetQuestMoneyToGet()
    if money > 0 then
        ask(string.format(dialogue.PAY, xiv.Money.text(money)), take, nil, stay, 0)
        return
    end
    take()
end

function dialogue.complete()
    local spec = questSpec("result")
    local count = GetNumQuestChoices()
    spec.start = count > 1 and "choices" or nil
    spec.buttons = {
        { label = dialogue.COMPLETE, needsPick = count > 1, run = function()
            reward(count > 1 and spec.choices[spec.picked].index or count)
        end },
        { label = dialogue.DECLINE, run = dialogue.close },
    }
    present("quest", { npcSpeech(GetRewardText(), "QUEST_COMPLETE") }, nil, showJournal(spec), function()
        fillRewards(spec)
    end)
end

function dialogue.bookText(text)
    if not string.find(string.sub(text, 1, 64), "<[Hh][Tt][Mm][Ll]>") then
        return text
    end
    text = string.gsub(text, "<[Bb][Rr]%s*/?>", "\n")
    text = string.gsub(text, "</[PpHh]%d?>", "\n\n")
    text = string.gsub(text, "<[^>]*>", "")
    text = string.gsub(text, "&(%a+);", dialogue.ENTITIES)
    return text
end

function dialogue.book()
    local speech = { name = ItemTextGetItem(), style = xiv.setting("dialogueStyles") and "parchment" or "normal",
        text = dialogue.bookText(ItemTextGetText() or "") }
    present("book", { speech }, nil, function()
        if ItemTextHasNextPage() then
            dialogue.waiting = true
            ItemTextNextPage()
            return
        end
        dialogue.close()
    end)
end

function dialogue.click(mouse)
    if mouse == "RightButton" then
        dialogue.back()
        return
    end
    dialogue.confirm()
end

function dialogue.confirm()
    if not dialogue.isOpen() or dialogue.waiting then
        return
    end
    if journal.isOpen() then
        journal.confirm()
        return
    end
    if choices.isOpen() then
        choices.confirm()
        return
    end
    if not talk.isOpen() or xiv.Narrator.resume() then
        return
    end
    if talk.advance() ~= "end" then
        return
    end
    local script = dialogue.script
    if script.at < #script.speeches then
        speak(script.at + 1)
        return
    end
    if script.menu then
        dialogue.offer()
        return
    end
    script.done()
end

function dialogue.back()
    if not dialogue.isOpen() then
        return
    end
    if journal.isOpen() then
        journal.back()
        return
    end
    if choices.isOpen() then
        choices.back()
        return
    end
    xiv.Sounds.back()
    dialogue.close()
end

function dialogue.voice(fn)
    if not dialogue.isOpen() or not talk.isOpen() or journal.isOpen() or choices.isOpen() then
        xiv.Sounds.blocked()
        return
    end
    fn()
end

function dialogue.step(dir)
    if not dialogue.isOpen() then
        return
    end
    if journal.isOpen() then
        journal.move(0, dir)
    elseif choices.isOpen() then
        choices.step(dir)
    end
end

function dialogue.side(dir)
    if dialogue.isOpen() and journal.isOpen() then
        journal.move(dir, 0)
    end
end

function dialogue.pick(number)
    if not dialogue.isOpen() or dialogue.waiting then
        return
    end
    if journal.isOpen() then
        journal.pick(number)
    elseif choices.isOpen() then
        choices.pick(number)
    end
end

local handlers = {}

function handlers.GOSSIP_SHOW()
    dialogue.gossip()
end

function handlers.GOSSIP_CLOSED()
    if dialogue.kind == "gossip" then
        dialogue.serial = dialogue.serial + 1
        later(dialogue.GONE_DELAY, false)
        later(dialogue.FORCE_DELAY, true)
    end
end

function handlers.QUEST_GREETING()
    dialogue.greeting()
end

function handlers.QUEST_DETAIL()
    if QuestIsFromAdventureMap() then
        return
    end
    dialogue.detail()
end

function handlers.QUEST_PROGRESS()
    dialogue.progress()
end

function handlers.QUEST_COMPLETE()
    dialogue.complete()
end

function handlers.QUEST_FINISHED()
    if dialogue.kind ~= "quest" then
        return
    end
    dialogue.serial = dialogue.serial + 1
    later(dialogue.FINISH_DELAY, false)
    later(dialogue.FORCE_DELAY, true)
end

function handlers.QUEST_ITEM_UPDATE()
    if dialogue.kind ~= "quest" or not dialogue.refresh then
        return
    end
    dialogue.refresh()
    if journal.isOpen() then
        journal.render()
    end
end

function handlers.GET_ITEM_INFO_RECEIVED()
    handlers.QUEST_ITEM_UPDATE()
end

function handlers.ITEM_TEXT_READY()
    dialogue.book()
end

function handlers.ITEM_TEXT_CLOSED()
    if dialogue.kind == "book" then
        dialogue.finish()
    end
end

dialogue.events:SetScript("OnEvent", function(_, event, ...)
    handlers[event](...)
end)

local function costText(text, cost)
    if cost > 0 then
        return string.format(dialogue.COST, text, xiv.Money.text(cost))
    end
    return text
end

local function lockFor(cost)
    if cost >= dialogue.LOCK_COST or cost > GetMoney() * dialogue.LOCK_SHARE then
        return dialogue.LOCK_LONG
    end
    return dialogue.LOCK
end

local function confirm(event, text, yes, no, lock)
    if dialogue.kind == "gossip" or dialogue.kind == "quest" then
        arrived()
    end
    if not dialogue.isOpen() then
        dialogue.kind = "ask"
        claim()
    end
    dialogue.confirming = event
    ask(text, yes, nil, no, lock)
end

local confirmHandlers = {}

function confirmHandlers.GOSSIP_CONFIRM(optionID, text, cost)
    confirm("GOSSIP_CONFIRM", costText(text, cost), function()
        if dialogue.kind == "gossip" then
            wait("move")
        end
        C_GossipInfo.SelectOption(optionID, "", true)
    end, function()
        if dialogue.kind == "gossip" then
            dialogue.offer()
        end
    end, lockFor(cost))
end

function confirmHandlers.GOSSIP_CONFIRM_CANCEL()
    if dialogue.confirming ~= "GOSSIP_CONFIRM" then
        return
    end
    settle()
    if dialogue.kind == "gossip" then
        dialogue.offer()
    end
end

function confirmHandlers.GOSSIP_CLOSED()
    if dialogue.confirming == "GOSSIP_CONFIRM" then
        settle()
    end
end

function confirmHandlers.QUEST_ACCEPT_CONFIRM(name, title)
    local _, quests = C_QuestLog.GetNumQuestLogEntries()
    local text = quests >= MAX_QUESTS and QUEST_ACCEPT_LOG_FULL or QUEST_ACCEPT
    confirm("QUEST_ACCEPT_CONFIRM", string.format(text, name, title), ConfirmAcceptQuest, stay, dialogue.LOCK)
end

function confirmHandlers.CONFIRM_BINDER(area)
    local binder = Enum.PlayerInteractionType.Binder
    confirm("CONFIRM_BINDER", string.format(CONFIRM_BINDER, area), function()
        C_PlayerInteractionManager.ConfirmationInteraction(binder)
        C_PlayerInteractionManager.ClearInteraction(binder)
    end, function()
        C_PlayerInteractionManager.ClearInteraction(binder)
    end, dialogue.LOCK)
end

function confirmHandlers.CONFIRM_TALENT_WIPE(cost, kind)
    confirm("CONFIRM_TALENT_WIPE", costText(_G["CONFIRM_TALENT_WIPE_" .. kind], cost), ConfirmTalentWipe, stay,
        lockFor(cost))
    if dialogue.kind == "gossip" then
        dialogue.close()
    end
end

dialogue.confirms:SetScript("OnEvent", function(_, event, ...)
    confirmHandlers[event](...)
end)

local function takeConfirms()
    if dialogue.confirms:IsEventRegistered("GOSSIP_CONFIRM") then
        return
    end
    for _, event in ipairs(dialogue.CONFIRMS) do
        GameEvent.UnregisterInternalEvent(event)
    end
    for _, event in ipairs(dialogue.CONFIRM_EVENTS) do
        dialogue.confirms:RegisterEvent(event)
    end
    xiv.Log.add("dialogue", "took confirmations")
end

local function mute(frame, events)
    for _, event in ipairs(events) do
        if frame:IsEventRegistered(event) then
            frame:UnregisterEvent(event)
            dialogue.muted[#dialogue.muted + 1] = { frame, event }
        end
    end
end

function dialogue.steppedAside()
    return C_AddOns.IsAddOnLoaded("DialogueUI")
end

function dialogue.takeOver()
    if dialogue.active then
        return
    end
    dialogue.active = true
    mute(CustomGossipFrameManager, dialogue.GOSSIP_EVENTS)
    mute(GossipFrame, dialogue.GOSSIP_FRAME_EVENTS)
    mute(QuestFrame, dialogue.QUEST_EVENTS)
    mute(ItemTextFrame, dialogue.BOOK_EVENTS)
    for _, event in ipairs(dialogue.OURS) do
        dialogue.events:RegisterEvent(event)
    end
    takeConfirms()
    xiv.Log.add("dialogue", "took over")
end

function dialogue.handBack()
    if not dialogue.active then
        return
    end
    if dialogue.isOpen() then
        dialogue.close()
    end
    dialogue.active = false
    dialogue.events:UnregisterAllEvents()
    for _, pair in ipairs(dialogue.muted) do
        pair[1]:RegisterEvent(pair[2])
    end
    dialogue.muted = {}
    xiv.Log.add("dialogue", "handed back")
end

function dialogue.changed()
    if xiv.setting("dialogue") and not dialogue.steppedAside() then
        dialogue.takeOver()
        return
    end
    dialogue.handBack()
end

local function button(name, fn)
    local b = CreateFrame("Button", "XIVForeverDialogue" .. name, UIParent)
    b:RegisterForClicks("AnyDown")
    b:SetScript("OnClick", fn)
    return b
end

local function buildButtons()
    local B = dialogue.buttons
    B.confirm = button("Confirm", dialogue.confirm)
    B.back = button("Back", dialogue.back)
    B.pause = button("Pause", function()
        dialogue.voice(xiv.Narrator.pauseVoice)
    end)
    B.replay = button("Replay", function()
        dialogue.voice(xiv.Narrator.replayVoice)
    end)
    B.up = button("Up", function()
        dialogue.step(-1)
    end)
    B.down = button("Down", function()
        dialogue.step(1)
    end)
    B.left = button("Left", function()
        dialogue.side(-1)
    end)
    B.right = button("Right", function()
        dialogue.side(1)
    end)
    B.picks = {}
    for number = 1, dialogue.PICKS do
        B.picks[number] = button("Pick" .. number, function()
            dialogue.pick(number)
        end)
    end
end

local function readTypes()
    for id, style in pairs({ [dialogue.MECHANICAL] = "omicron", [dialogue.DEMON] = "unknown" }) do
        local info = C_CreatureInfo.GetCreatureTypeInfo(id)
        if info then
            dialogue.types[info.name] = style
        end
    end
end

xiv.on("PLAYER_LOGIN", function()
    buildButtons()
    readTypes()
    dialogue.changed()
end)
