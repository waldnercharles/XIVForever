local _, xiv = ...

local tr = xiv.text

local own = {}
xiv.OwnActions = own

own.ART = xiv.MEDIA .. "Textures\\Actions\\"
own.NOTHING = "/stopmacro"
own.LONGEST = 250
own.HEARTHSTONE = 6948
own.QUESTION = 134400
own.MARK = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_"
own.MOUNT = "/dismount [mounted]\n/stopmacro [mounted]\n/click XIVForeverMount"
own.UNMARK = "/tm 0"
own.BAGS = 4
own.LATER = 0.2
own.DRAG = { size = 44, alpha = 0.85 }

own.CATEGORIES = {
    { key = "items", label = ITEMS, icon = "bags", note = tr("Each button uses the best item in your bags. Right-click one to choose what it uses.") },
    { key = "emotes", label = tr("Emotes"), icon = "emotes", note = tr("List of emotes that can be assigned to the hotbar.") },
    { key = "commands", label = tr("Commands"), icon = "signs", note = tr("List of commands that can be assigned to the hotbar.") },
}

own.ITEMS = {
    { rows = {
        { key = "healing", label = tr("Healing Potion"), pools = { "stone", "heal" }, icon = 134834 },
        { key = "mana", label = tr("Mana Potion"), pools = { "gem", "mana" }, icon = 134856 },
        { key = "bandage", label = tr("Bandage"), pools = { "bandage" }, icon = 133682, target = "[@target,help,nodead][@player] " },
        { key = "food", label = tr("Food"), pools = { "food" }, icon = 133989 },
        { key = "drink", label = tr("Drink"), pools = { "drink" }, icon = 132805 },
        { key = "bomb", label = tr("Explosive"), pools = { "bomb" }, icon = 133716 },
        { key = "questItem", label = tr("Quest Item"), quest = true, icon = "keyitems" },
        { key = "hearthstone", label = tr("Hearthstone"), item = own.HEARTHSTONE, icon = 134414 },
        { key = "mount", label = MOUNT, macro = own.MOUNT, icon = "mount" },
    } },
    { title = tr("Buffs"), rows = {
        { key = "elixirs", label = tr("Elixirs"), pick = "pickEach", group = "elixir", like = 13452 },
        { key = "flask", label = tr("Flask"), pick = "pickOne", group = "flask", like = 13512 },
        { key = "scrolls", label = tr("Scrolls"), pick = "pickEach", group = "scroll", like = 10310 },
        { key = "buffFood", label = tr("Buff Food"), pick = "pickOne", group = "meal", like = 18254 },
        { key = "coating", label = tr("Weapon Coating"), pick = "pickCoating", like = 12404 },
        { key = "camp", label = tr("Camp"), pick = "pickCamp", like = 279974 },
    } },
    { title = tr("Professions"), rows = {
        { key = "fishing", spell = 7620 }, { key = "lure", label = tr("Fishing Lure"), pick = "pickCoating", lure = true, like = 6533 },
        { key = "findHerbs", spell = 2383 }, { key = "findMinerals", spell = 2580 }, { key = "smelting", spell = 2656 },
        { key = "disenchant", spell = 13262 }, { key = "alchemy", spell = 2259 }, { key = "blacksmithing", spell = 2018 },
        { key = "cooking", spell = 2550 }, { key = "enchanting", spell = 7411 }, { key = "engineering", spell = 4036 },
        { key = "firstAid", spell = 3273 }, { key = "leatherworking", spell = 2108 }, { key = "tailoring", spell = 3908 },
    } },
}

own.EMOTES = {
    { title = tr("Greetings"), rows = {
        { key = "wave", label = tr("Wave"), emote = "WAVE" },
        { key = "hello", label = tr("Hello"), emote = "HELLO" },
        { key = "goodbye", label = tr("Goodbye"), emote = "BYE" },
        { key = "welcome", label = tr("Welcome"), emote = "WELCOME" },
        { key = "bow", label = tr("Bow"), emote = "BOW" },
        { key = "salute", label = tr("Salute"), emote = "SALUTE" },
        { key = "thanks", label = tr("Thank You"), emote = "THANK" },
    } },
    { title = tr("Cheers"), rows = {
        { key = "cheer", label = tr("Cheer"), emote = "CHEER" },
        { key = "applaud", label = tr("Applaud"), emote = "APPLAUD" },
        { key = "congratulate", label = tr("Congratulate"), emote = "CONGRATULATE" },
        { key = "commend", label = tr("Commend"), emote = "COMMEND" },
        { key = "victory", label = tr("Victory"), emote = "VICTORY" },
        { key = "huzzah", label = tr("Huzzah"), emote = "HUZZAH" },
        { key = "highfive", label = tr("High Five"), emote = "HIGHFIVE" },
        { key = "toast", label = tr("Toast"), emote = "DRINK" },
    } },
    { title = tr("Talk"), rows = {
        { key = "nod", label = tr("Nod"), emote = "NOD" },
        { key = "no", label = tr("No"), emote = "NO" },
        { key = "point", label = tr("Point"), emote = "POINT" },
        { key = "beckon", label = tr("Beckon"), emote = "BECKON" },
        { key = "shrug", label = tr("Shrug"), emote = "SHRUG" },
        { key = "ponder", label = tr("Ponder"), emote = "PONDER" },
        { key = "confused", label = tr("Confused"), emote = "CONFUSED" },
        { key = "joke", label = tr("Joke"), emote = "JOKE" },
    } },
    { title = tr("Feelings"), rows = {
        { key = "laugh", label = tr("Laugh"), emote = "LAUGH" },
        { key = "chuckle", label = tr("Chuckle"), emote = "CHUCKLE" },
        { key = "cry", label = tr("Cry"), emote = "CRY" },
        { key = "angry", label = tr("Angry"), emote = "ANGRY" },
        { key = "blush", label = tr("Blush"), emote = "BLUSH" },
        { key = "surprised", label = tr("Surprised"), emote = "SURPRISED" },
        { key = "scared", label = tr("Scared"), emote = "SCARED" },
        { key = "facepalm", label = tr("Facepalm"), emote = "FACEPALM" },
        { key = "pray", label = tr("Pray"), emote = "PRAY" },
    } },
    { title = tr("Playful"), rows = {
        { key = "dance", label = tr("Dance"), emote = "DANCE" },
        { key = "kiss", label = tr("Kiss"), emote = "KISS" },
        { key = "flirt", label = tr("Flirt"), emote = "FLIRT" },
        { key = "hug", label = tr("Hug"), emote = "HUG" },
        { key = "boop", label = tr("Boop"), emote = "BOOP" },
        { key = "flex", label = tr("Flex"), emote = "FLEX" },
        { key = "taunt", label = tr("Taunt"), emote = "TAUNT" },
        { key = "roar", label = tr("Roar"), emote = "ROAR" },
        { key = "cackle", label = tr("Cackle"), emote = "CACKLE" },
        { key = "kneel", label = tr("Kneel"), emote = "KNEEL" },
        { key = "grovel", label = tr("Grovel"), emote = "GROVEL" },
        { key = "beg", label = tr("Beg"), emote = "BEG" },
        { key = "sit", label = tr("Sit"), emote = "SIT" },
        { key = "sleep", label = tr("Sleep"), emote = "SLEEP" },
    } },
    { title = tr("Calls"), rows = {
        { key = "help", label = tr("Help Me"), emote = "HELPME" },
        { key = "healme", label = tr("Heal Me"), emote = "HEALME", icon = 135907 },
        { key = "oom", label = tr("Out of Mana"), emote = "OOM", icon = 134852 },
        { key = "incoming", label = tr("Incoming"), emote = "INCOMING" },
        { key = "charge", label = tr("Charge"), emote = "CHARGE", icon = 132337 },
        { key = "openfire", label = tr("Open Fire"), emote = "OPENFIRE", icon = 135812 },
        { key = "attacktarget", label = tr("Attack My Target"), emote = "ATTACKMYTARGET", icon = 132212 },
        { key = "followme", label = tr("Follow Me"), emote = "FOLLOW", icon = 132328 },
        { key = "wait", label = tr("Wait"), emote = "WAIT" },
        { key = "flee", label = tr("Flee"), emote = "FLEE", icon = 132307 },
    } },
}

own.COMMANDS = {
    { title = tr("Shortcuts"), rows = {
        { command = "character" }, { command = "bags" }, { command = "spellbook" }, { command = "talents", icon = 132222 },
        { command = "quests" }, { command = "map" }, { command = "professions" }, { command = "achievements" },
        { command = "collections" }, { command = "groupFinder" }, { command = "friends" },
        { command = "guild" }, { command = "calendar" }, { command = "macros" }, { command = "settings" },
        { command = "keybind" }, { command = "hudLayout" }, { command = "logout" },
    } },
    { title = tr("Targeting"), rows = {
        { command = "nextEnemy" }, { command = "prevEnemy" }, { command = "assist" }, { command = "clearTarget" },
        { command = "setFocus", icon = 132177 }, { command = "targetFocus", icon = 132150 },
        { command = "follow", macro = "/follow", icon = 132328 }, { command = "stance" },
    } },
    { title = GROUP, rows = {
        { command = "readyCheck" }, { command = "countdown" }, { command = "pvpFlag" },
    } },
    { title = TARGETICONS, rows = {
        { mark = 8 }, { mark = 7 }, { mark = 6 }, { mark = 5 }, { mark = 4 }, { mark = 3 }, { mark = 2 }, { mark = 1 },
        { key = "unmark", label = tr("Remove Icon"), macro = own.UNMARK, icon = "clearTarget" },
    } },
}

own.groups = { items = own.ITEMS, emotes = own.EMOTES, commands = own.COMMANDS }
own.byKey = {}
own.watched = false
own.stale = false
own.queued = false
own.asked = {}
own.waking = math.huge
own.buffed = false

local crossbar = xiv.Crossbar
local picks = {}
local written = {}
local emotes = nil
local dragged = nil

local function complete(entry, category)
    if entry.command then
        local action = xiv.Actions.get(entry.command)
        entry.key, entry.label, entry.help, entry.action = entry.command, action.label, action.help, action
    elseif entry.mark then
        entry.key, entry.label, entry.macro = "mark" .. entry.mark, _G["RAID_TARGET_" .. entry.mark], "/tm " .. entry.mark
        entry.icon, entry.clear = own.MARK .. entry.mark, true
    elseif entry.spell then
        entry.label, entry.icon = C_Spell.GetSpellName(entry.spell), C_Spell.GetSpellTexture(entry.spell)
        entry.macro = "/cast " .. entry.label
    elseif entry.like then
        entry.icon = C_Item.GetItemIconByID(entry.like)
    end
    entry.category = category
    local icon = entry.icon or entry.key
    entry.art = (type(icon) == "number" or entry.mark) and icon or own.ART .. icon
    assert(own.byKey[entry.key] == nil, entry.key)
    own.byKey[entry.key] = entry
end

for _, category in ipairs(own.CATEGORIES) do
    category.art = own.ART .. category.icon
    for _, group in ipairs(own.groups[category.key]) do
        for _, entry in ipairs(group.rows) do
            complete(entry, category.key)
        end
    end
end

local function slashOf(token)
    if not emotes then
        emotes = {}
        for index = 1, MAXEMOTEINDEX do
            local name = _G["EMOTE" .. index .. "_TOKEN"]
            if name and not emotes[name] then
                emotes[name] = _G["EMOTE" .. index .. "_CMD1"]
            end
        end
    end
    return emotes[token]
end

function own.isItem(entry)
    return entry.category == "items" and not entry.macro
end

function own.offered(entry)
    if entry.emote then
        return slashOf(entry.emote) ~= nil
    elseif entry.spell then
        return C_Spell.GetSpellInfo(entry.label) ~= nil
    end
    local needs = entry.action and entry.action.needs
    return not needs or rawget(_G, needs) ~= nil
end

function own.bagItems()
    local found = {}
    for bag = 0, own.BAGS do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local id = C_Container.GetContainerItemID(bag, slot)
            if id then
                found[id] = true
            end
        end
    end
    return found
end

function own.waiting(id)
    local start, duration = C_Container.GetItemCooldown(id)
    if xiv.isSecret(start) or xiv.isSecret(duration) or start == 0 or duration == 0 then
        return 0
    end
    return math.max(0, start + duration - GetTime())
end

function own.wakeAfter(delay)
    local at = GetTime() + delay
    if at >= own.waking then
        return
    end
    own.waking = at
    C_Timer.After(delay + own.LATER, function()
        if own.waking == at then
            own.waking = math.huge
            own.queue()
        end
    end)
end

local function count(id)
    return xiv.ask(C_Item.GetItemCount, id) or 0
end

function own.candidate(id)
    local least, wish = select(5, C_Item.GetItemInfo(id)), xiv.OwnBuffs.wish(id)
    own.asked[id] = least == nil or nil
    if (least or 0) > UnitLevel("player") or wish == xiv.OwnBuffs.NEVER then
        return nil
    end
    return { id = id, order = wish == xiv.OwnBuffs.PREFER and 0 or 1, able = C_Item.IsUsableItem(id) and 1 or 0, count = count(id) }
end

local function candidates(kind, found, first)
    local list = {}
    for id in pairs(found) do
        local worth = xiv.OWN_ITEMS[kind][id]
        local item = worth and own.candidate(id)
        if item then
            item.worth, item.order = worth, item.order * first
            list[#list + 1] = item
        end
    end
    return list
end

local function better(a, b)
    if a.able ~= b.able then
        return a.able > b.able
    elseif a.order ~= b.order then
        return a.order < b.order
    elseif a.worth ~= b.worth then
        return a.worth > b.worth
    elseif a.count ~= b.count then
        return a.count < b.count
    end
    return a.id < b.id
end

local function pickFrom(pools, found)
    local list = {}
    for index, kind in ipairs(pools) do
        for _, item in ipairs(candidates(kind, found, index)) do
            local left = #pools > 1 and index == 1 and own.waiting(item.id) or 0
            if left > 0 then
                item.order = #pools + 1
                own.wakeAfter(left)
            end
            list[#list + 1] = item
        end
    end
    table.sort(list, better)
    return list
end

local function questItem(id)
    local index = id and id > 0 and C_QuestLog.GetLogIndexForQuestID(id)
    if not index then
        return nil
    end
    local link, _, _, whenDone = GetQuestLogSpecialItemInfo(index)
    if link and (whenDone or not C_QuestLog.IsComplete(id)) then
        return C_Item.GetItemInfoInstant(link), IsQuestLogSpecialItemInRange(index) == 1
    end
    return nil
end

local function pickQuest()
    local best = questItem(C_SuperTrack.GetSuperTrackedQuestID())
    for index = 1, C_QuestLog.GetNumQuestWatches() do
        local item, near = questItem(C_QuestLog.GetQuestIDForQuestWatchIndex(index))
        if near then
            return { { id = item, count = 1 } }
        end
        best = best or item
    end
    return best and { { id = best, count = 1 } } or {}
end

local function pick(entry, found)
    if entry.pick then
        return xiv.OwnBuffs[entry.pick](entry, found)
    elseif entry.quest then
        return pickQuest()
    elseif entry.item then
        return found[entry.item] and { { id = entry.item, count = 1 } } or {}
    end
    return pickFrom(entry.pools, found)
end

local function scan(entries)
    local found = own.bagItems()
    own.buffed = false
    for _, entry in ipairs(entries) do
        if entry.pick and not own.buffed then
            own.buffed = true
            xiv.OwnBuffs.look()
        end
        if own.isItem(entry) then
            picks[entry.key] = pick(entry, found)
        end
    end
    own.listener:SetShown(own.buffed)
end

function own.scan()
    local entries = {}
    for _, group in ipairs(own.ITEMS) do
        for _, entry in ipairs(group.rows) do
            entries[#entries + 1] = entry
        end
    end
    scan(entries)
end

local function itemText(list, target)
    if #list == 0 then
        return own.NOTHING
    elseif #list == 1 then
        return "/use " .. target .. "item:" .. list[1].id
    end
    local text, first = "/castsequence " .. target .. "reset=combat ", true
    for _, item in ipairs(list) do
        for _ = 1, item.count do
            local longer = text .. (first and "" or ", ") .. "item:" .. item.id
            if #longer > own.LONGEST then
                return text
            end
            text, first = longer, false
        end
    end
    return text
end

function own.text(entry)
    if entry.macro then
        return entry.macro
    elseif entry.emote then
        return slashOf(entry.emote)
    elseif entry.action then
        xiv.Keybinds.prepare(entry.action)
        return xiv.Controls.tapText(entry.action)
    elseif entry.pick then
        return picks[entry.key].text
    end
    return itemText(picks[entry.key] or {}, entry.target or "")
end

function own.current(entry)
    local left = nil
    for _, item in ipairs(picks[entry.key] or {}) do
        if count(item.id) > 0 then
            if own.waiting(item.id) == 0 then
                return item.id
            end
            left = left or item.id
        end
    end
    return left
end

local function pickOf(entry)
    return picks[entry.key] or {}
end

local function shownItem(entry)
    return own.isItem(entry) and (own.current(entry) or pickOf(entry).idle) or nil
end

function own.icon(entry)
    local id, act = shownItem(entry), pickOf(entry).act
    return id and C_Item.GetItemIconByID(id) or act and own.byKey[act].art or entry.art
end

function own.detail(entry)
    if entry.emote then
        return slashOf(entry.emote)
    elseif not own.isItem(entry) then
        return nil
    end
    local id, list = own.current(entry), pickOf(entry)
    if list.act then
        return own.byKey[list.act].label
    elseif not id and (list.idle or list.left) then
        return tr("Active")
    end
    local name = id and C_Item.GetItemNameByID(id) or NONE
    return name ~= entry.label and name or nil
end

function own.usable(entry)
    return not own.isItem(entry) or own.current(entry) ~= nil or pickOf(entry).act ~= nil
end

function own.amount(entry)
    if entry.pick then
        local id = shownItem(entry)
        if pickOf(entry).act then
            return nil
        end
        return id and count(id) or 0
    elseif not entry.pools then
        return nil
    end
    local total = 0
    for _, item in ipairs(pickOf(entry)) do
        total = total + count(item.id)
    end
    return total
end

function own.setCooldown(cooldown, entry)
    local id = own.isItem(entry) and own.current(entry)
    if not id or not pcall(cooldown.SetCooldown, cooldown, C_Container.GetItemCooldown(id)) then
        cooldown:Clear()
    end
end

function own.tooltip(owner, entry, anchor)
    GameTooltip:SetOwner(owner, anchor)
    local id, list = own.isItem(entry) and own.current(entry), pickOf(entry)
    if entry.spell then
        GameTooltip:SetSpellByID(entry.spell)
    elseif list.lines then
        GameTooltip:SetText(entry.label, 1, 1, 1)
        xiv.OwnBuffs.addLines(list)
    elseif id then
        GameTooltip:SetItemByID(id)
    else
        GameTooltip:SetText(entry.label, 1, 1, 1)
        if list.left then
            GameTooltip:AddLine(tr("Active for another %1.", SecondsToTime(list.left, true)), 0.5, 1, 0.5, true)
        elseif entry.help or entry.emote then
            GameTooltip:AddLine(entry.help or slashOf(entry.emote), nil, nil, nil, true)
        end
    end
    GameTooltip:Show()
end

function own.slots()
    local store, spec = crossbar.store(), C_SpecializationInfo.GetActiveSpecGroup()
    store.own = store.own or {}
    store.own[spec] = store.own[spec] or {}
    return store.own[spec]
end

function own.at(slot)
    local key = own.slots()[slot]
    local entry = key and own.byKey[key]
    if entry and not crossbar.holdsAction(slot) then
        return entry
    end
    return nil
end

local function rebind()
    local header = crossbar.header
    if header:GetAttribute("xiv-mode") ~= "none" then
        SecureHandlerExecute(header, [[self:RunAttribute("xiv-apply")]])
    end
end

function own.apply()
    if InCombatLockdown() then
        own.stale = true
        return
    end
    own.stale = false
    local slots = own.slots()
    if not crossbar.header or (next(slots) == nil and next(written) == nil and not own.watched) then
        return
    end

    local placed, entries = {}, {}
    for slot in pairs(slots) do
        placed[slot] = own.at(slot)
        entries[#entries + 1] = placed[slot]
    end
    if own.watched then
        own.scan()
    else
        scan(entries)
    end

    local wanted, changed = {}, false
    for slot, entry in pairs(placed) do
        wanted[slot] = own.text(entry)
    end
    for slot in pairs(written) do
        if not wanted[slot] then
            crossbar.header:SetAttribute("xiv-own-" .. slot, nil)
            changed = true
        end
    end
    for slot, text in pairs(wanted) do
        if written[slot] ~= text then
            crossbar.header:SetAttribute("xiv-own-" .. slot, text)
            changed = true
        end
    end
    written = wanted
    if changed then
        rebind()
        crossbar.configureCycle()
    end
end

function own.queue()
    if own.queued then
        return
    end
    own.queued = true
    C_Timer.After(0, function()
        own.queued = false
        own.apply()
        xiv.CrossbarView.queue()
        if own.watched then
            xiv.OwnPage.refresh()
        end
    end)
end

local function store(slot, key)
    own.slots()[slot] = key
    xiv.Log.add("own", tostring(slot) .. " " .. tostring(key))
end

function own.set(slot, key)
    assert(not InCombatLockdown())
    store(slot, key)
    own.apply()
    xiv.CrossbarView.refreshSlots()
end

function own.put(slot, key)
    if crossbar.holdsAction(slot) then
        crossbar.pickup(slot)
        ClearCursor()
    end
    own.set(slot, key)
end

function own.displace(slot)
    if own.slots()[slot] and crossbar.holdsAction(slot) then
        own.set(slot, nil)
    end
end

local function keyAt(slot)
    local entry = own.at(slot)
    return entry and entry.key
end

function own.move(from, to)
    local mine, theirs = keyAt(from), keyAt(to)
    if from == to or not (mine or theirs) then
        return
    end
    if not mine then
        crossbar.pickup(from)
        crossbar.place(to)
        ClearCursor()
    elseif crossbar.holdsAction(to) then
        crossbar.pickup(to)
        store(from, nil)
        crossbar.place(from)
        ClearCursor()
    end
    store(to, mine)
    own.set(from, theirs)
end

local function dragIcon()
    local frame, D = CreateFrame("Frame", nil, UIParent), own.DRAG
    frame:SetFrameStrata("TOOLTIP")
    frame:SetSize(D.size, D.size)
    frame:SetAlpha(D.alpha)
    frame.icon = frame:CreateTexture(nil, "ARTWORK")
    frame.icon:SetAllPoints()
    frame.icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    frame:SetScript("OnUpdate", function()
        local x, y = GetCursorPosition()
        local scale = frame:GetEffectiveScale()
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    end)
    return frame
end

function own.startDrag(key, from)
    if InCombatLockdown() then
        return
    end
    own.follower = own.follower or dragIcon()
    own.follower.icon:SetTexture(own.icon(own.byKey[key]))
    own.follower:Show()
    dragged = { key = key, from = from }
end

function own.stopDrag()
    local held = dragged
    if not held then
        return
    end
    dragged = nil
    own.follower:Hide()
    if InCombatLockdown() then
        return
    end

    local to = xiv.CrossbarView.slotUnder(GetMouseFoci())
    if to and held.from then
        own.move(held.from, to)
    elseif to then
        own.put(to, held.key)
    elseif held.from then
        own.set(held.from, nil)
    end
end

CreateFrame("Button", "XIVForeverMount", UIParent):SetScript("OnClick", function()
    C_MountJournal.SummonByID(0)
end)

for _, event in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "BAG_UPDATE_DELAYED", "ACTIONBAR_SLOT_CHANGED", "PLAYER_LEVEL_UP",
    "ACTIVE_TALENT_GROUP_CHANGED", "SUPER_TRACKING_CHANGED", "QUEST_WATCH_LIST_CHANGED" }) do
    xiv.on(event, own.queue)
end

own.listener = CreateFrame("Frame")
own.listener:Hide()
own.listener:SetScript("OnShow", function()
    own.listener:RegisterUnitEvent("UNIT_AURA", "player")
    own.listener:RegisterUnitEvent("UNIT_INVENTORY_CHANGED", "player")
    own.listener:RegisterEvent("PLAYER_REGEN_ENABLED")
end)
own.listener:SetScript("OnHide", own.listener.UnregisterAllEvents)
own.listener:SetScript("OnEvent", function(_, event, _, change)
    if not InCombatLockdown() and (event ~= "UNIT_AURA" or xiv.OwnBuffs.touches(change)) then
        own.queue()
    end
end)

xiv.on("GET_ITEM_INFO_RECEIVED", function(_, id)
    if own.asked[id] then
        own.queue()
    end
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if own.stale then
        own.queue()
    end
end)
