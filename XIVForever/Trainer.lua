local _, xiv = ...

local tr = xiv.text

local trainer = {}
xiv.Trainer = trainer

trainer.PREFIX = "trainer"
trainer.CLAIM = "trainer"
trainer.BEFORE, trainer.AFTER = "XIVForeverTrainerBefore", "XIVForeverTrainerAfter"
trainer.ALL, trainer.GROUP = "XIVForeverTrainerAll", "XIVForeverTrainerGroup"
trainer.EVENTS = { "TRAINER_UPDATE", "TRAINER_DESCRIPTION_UPDATE", "TRAINER_SERVICE_INFO_NAME_UPDATE", "UNIT_PET_TRAINING_POINTS" }
trainer.KINDS = {
    { key = "available", label = tr("Available"), empty = tr("There is nothing here you can learn now.") },
    { key = "unavailable", label = tr("Later"), empty = tr("This trainer has nothing more to teach you later.") },
    { key = "used", label = xiv.sense("Learned", "tab"), empty = tr("You have learned nothing from this trainer yet.") },
}
trainer.BOX = { width = 520, height = 560 }
trainer.LINES = { x = 10, top = 76, text = 442, foot = 498 }
trainer.TABS = { x = 14, pad = 42, y = 42, least = 88, key = { left = 21, right = 19, y = 57 } }
trainer.VIEW = { x = 12, y = 84, width = 484, height = 352, thumb = 500, thumbWidth = 8, step = 37 }
trainer.ROW = { icon = { x = 6, y = 0, size = 30 }, name = { x = 44, y = 11, middle = 18, size = 14 }, note = { y = 26, size = 12 },
    rank = { gap = 8, drop = 1, size = 12 }, price = { x = 476, y = 18, size = 14, gap = 12 } }
trainer.LOOK = { row = 37, head = 28, gap = 6, bar = { x = 4, width = 480 }, band = { x = 38, y = 0, width = 444, height = 36 } }
trainer.TEXT = { x = 22, y = 452, width = 476, size = 12, leading = 4, lines = 3 }
trainer.EMPTY = { y = 250, size = 14, width = 400 }
trainer.PURSE = { size = 14, y = 528, gil = 150, coins = 190, x = 152, top = 512, pile = 32 }
trainer.POINTS = { x = 22, y = 528 }
trainer.BUTTONS = { all = { x = 222, y = 514, width = 128 }, learn = { x = 360, y = 510, width = 142 } }
trainer.NAME = 478
trainer.RANK = { x = 502, y = 49, size = 12, bar = { x = 412, y = 60, width = 90, height = 10 } }
trainer.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
trainer.SOFT = { 0.8, 0.8, 0.8 }
trainer.FAINT = { 160 / 255, 160 / 255, 160 / 255 }
trainer.NEED = { 157 / 255, 131 / 255, 91 / 255 }
trainer.SHORT = { 1, 0.35, 0.3 }
trainer.LACK = "|cffff594c%s|r"

local W, G, S, R = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.RowList
local frame = nil
local skin = nil
local list = nil
local tabs = nil
local reprompt = nil
local services = {}
local filters = {}
local tab = 1
local spot = 1
local chosen = nil
local queued = false
local settled = false

local function petTrainer()
    return C_Trainer.GetTrainerType() == Enum.TrainerType.Pet
end

local function purse()
    if petTrainer() then
        local total, used = C_PetInfo.GetPetTrainingPoints()
        return math.max(0, total - used)
    end
    return GetMoney()
end

local function full(entry)
    return entry.profession and select(2, GetProfessions()) ~= nil
end

local function learnable(entry)
    return entry ~= nil and entry.kind == "available" and entry.cost <= purse() and not full(entry)
end

local function gather()
    services = { available = {}, unavailable = {}, used = {} }
    for index = 1, GetNumTrainerServices() do
        local name, kind, texture, level, rank, category = GetTrainerServiceInfo(index)
        local cost, profession = GetTrainerServiceCost(index)
        table.insert(services[kind], { service = index, kind = kind, name = name or UNKNOWN, texture = texture, level = level or 0, rank = rank or "",
            category = category or "", cost = cost or 0, profession = profession })
    end
end

local function grouped(entries)
    if not xiv.setting("trainerHeads") or petTrainer() then
        return entries
    end

    local groups, names = {}, {}
    for _, entry in ipairs(entries) do
        if not groups[entry.category] then
            groups[entry.category] = {}
            names[#names + 1] = entry.category
        end
        table.insert(groups[entry.category], entry)
    end
    if #names == 1 and names[1] == "" then
        return entries
    end
    table.sort(names, function(a, b)
        return a ~= "" and (b == "" or a < b)
    end)

    local sorted = {}
    for _, name in ipairs(names) do
        sorted[#sorted + 1] = { head = name ~= "" and name or OTHER }
        for _, entry in ipairs(groups[name]) do
            sorted[#sorted + 1] = entry
        end
    end
    return sorted
end

local function needs(entry)
    local words, learned = {}, entry.kind == "used"
    local function add(text, met)
        words[#words + 1] = (met or learned) and text or string.format(trainer.LACK, text)
    end
    if entry.level > 1 then
        add(string.format(tr("Lv. %d"), entry.level), UnitLevel(petTrainer() and "pet" or "player") >= entry.level)
    end

    local skill, rank, met = GetTrainerServiceSkillReq(entry.service)
    if skill then
        add(skill .. " " .. rank, met)
    end
    for index = 1, GetTrainerServiceNumAbilityReq(entry.service) do
        local ability, known = GetTrainerServiceAbilityReq(entry.service, index)
        if ability then
            add(ability, known)
        end
    end
    return table.concat(words, PLAYER_LIST_DELIMITER)
end

local function price(entry)
    if entry.kind == "used" or entry.cost == 0 then
        return ""
    elseif petTrainer() then
        return string.format(TRAINING_POINTS_ABBREV, entry.cost)
    end
    return xiv.Money.signed(entry.cost, trainer.ROW.price.size, trainer.CREAM)
end

local function newRow(slot)
    local L, button = trainer.ROW, slot.button
    slot.picture = button:CreateTexture(nil, "BORDER")
    slot.icon = S.newRowIcon(button, slot.picture)
    slot.name = W.text(button, "LEFT", L.name.size, trainer.CREAM)
    slot.rank = W.text(button, "LEFT", L.rank.size, trainer.FAINT)
    slot.note = W.text(button, "LEFT", L.note.size, trainer.NEED)
    slot.price = W.text(button, "RIGHT", L.price.size, trainer.CREAM)
    slot.rank:SetPoint("LEFT", slot.name, "RIGHT", L.rank.gap, -L.rank.drop)
    slot.note:SetPoint("LEFT", button, "TOPLEFT", L.name.x, -L.note.y)
    slot.price:SetPoint("RIGHT", button, "TOPLEFT", L.price.x, -L.price.y)
    button:SetScript("OnDoubleClick", function()
        trainer.learn(slot.entry)
    end)
end

local function paintRow(slot, entry)
    local L, later, text = trainer.ROW, entry.kind == "unavailable", needs(entry)
    S.placeRowIcon(slot.icon, slot.button, L.icon.y, L.icon.size, L.icon.x)
    slot.picture:SetDesaturated(later)
    S.paintRowIcon(slot.icon, entry.texture)
    slot.note:SetText(text)
    slot.rank:SetText(entry.rank)
    slot.price:SetText(price(entry))
    W.ink(slot.price, entry.cost > purse() and trainer.SHORT or trainer.CREAM)

    local room = L.price.x - slot.price:GetStringWidth() - L.price.gap - L.name.x
    if entry.rank ~= "" then
        room = room - L.rank.gap - slot.rank:GetStringWidth()
    end
    slot.name:SetWidth(0)
    slot.name:SetText(entry.name)
    if slot.name:GetStringWidth() > room then
        slot.name:SetWidth(room)
    end
    slot.name:SetPoint("LEFT", slot.button, "TOPLEFT", L.name.x, -(text ~= "" and L.name.y or L.name.middle))
    W.ink(slot.name, later and trainer.FAINT or trainer.CREAM)
end

local function tip(slot)
    GameTooltip:SetOwner(slot.button, "ANCHOR_RIGHT")
    GameTooltip:SetTrainerService(slot.entry.service)
    GameTooltip:Show()
    xiv.SlotCursor.dockBeside(skin.face, slot.button, GameTooltip)
end

local function signal()
    if reprompt then
        reprompt()
    end
end

local function paintFoot()
    local all = 0
    for _, entry in ipairs(services.available) do
        all = all + (learnable(entry) and not entry.profession and 1 or 0)
    end
    skin.learn.button:SetEnabled(learnable(chosen))
    skin.all.button:SetEnabled(all > 1)
    skin.all.button:SetShown(not petTrainer())
    skin.text:SetText(chosen and GetTrainerServiceDescription(chosen.service) or "")
    signal()
end

local function choose(entry)
    chosen = entry
    if entry then
        spot = entry.order
    end
    R.choose(list, entry)
    paintFoot()
end

local function enterRow(slot)
    if InputUtil.IsGamepadUIEnabled() and slot.entry ~= chosen then
        choose(slot.entry)
    end
end

local function clickRow(slot)
    if InputUtil.IsGamepadUIEnabled() then
        trainer.learn(slot.entry)
    else
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        choose(slot.entry)
    end
end

local function aim()
    if frame:IsShown() and not xiv.Ask.shown() then
        R.aim(list, frame)
    end
end

local function paintTabs()
    local T, K, pad = trainer.TABS, trainer.TABS.key, InputUtil.IsGamepadUIEnabled()
    for index, kind in ipairs(trainer.KINDS) do
        local part = tabs.parts[index]
        part.label:SetText(kind.label .. "  " .. #services[kind.key])
        xiv.Segments.light(part, index == tab)
    end
    local x = pad and T.pad or T.x
    local right = xiv.Segments.layout(tabs, x, T.y, xiv.Segments.textWidths(tabs, T.least))
    for side, shoulder in pairs(skin.shoulders) do
        shoulder.frame:SetShown(pad)
        if pad then
            G.placeShoulder(shoulder, "TOPLEFT", side == "LEFT" and x - K.left or right + K.right, K.y)
        end
    end
end

local function paintMoney()
    local pet = petTrainer()
    skin.points:SetShown(pet)
    skin.money:SetShown(not pet)
    if pet then
        skin.pile:Hide()
        skin.points:SetFormattedText(TRAINING_POINTS, purse())
    else
        G.paintPurse(skin, trainer.PURSE)
    end
end

local function craftName()
    for _, entries in pairs(services) do
        for _, entry in ipairs(entries) do
            local name = GetTrainerServiceSkillLine(entry.service)
            if name then
                return name
            end
        end
    end
    return nil
end

local function paintBadge()
    local K, rank, most = trainer.RANK, GetTrainerTradeskillRankValues()
    local who = nil
    if C_Trainer.GetTrainerType() == Enum.TrainerType.General then
        who = { name = UnitClass("player"), class = select(2, UnitClass("player")) }
    elseif IsTradeskillTrainer() and craftName() then
        local line = xiv.CraftIcons.named(craftName())
        who = line and { name = craftName(), icon = xiv.CraftIcons.of(line) }
    end
    xiv.JobIcons.show(skin.badge.icon, who ~= nil)
    skin.badge.name:SetShown(who ~= nil)
    if who then
        xiv.ClassBadge.write(skin.badge, trainer.NAME, who)
    end

    local ranked = rank ~= nil and rank > 0
    skin.rank:SetText(ranked and rank .. "/" .. most or "")
    skin.gauge:SetShown(ranked)
    if ranked then
        G.fillGauge(skin.gauge, rank / most)
    end
end

local function firstTab()
    for index, kind in ipairs(trainer.KINDS) do
        if #services[kind.key] > 0 then
            return index
        end
    end
    return 1
end

local function refresh()
    queued = false
    if not frame:IsShown() then
        return
    end

    gather()
    local arrived = not settled and GetNumTrainerServices() > 0
    if arrived then
        tab, settled = firstTab(), true
    end
    local kind = trainer.KINDS[tab]
    local grew = R.fill(list, grouped(services[kind.key]))
    skin.empty:SetText(list.count == 0 and kind.empty or "")
    paintTabs()
    paintBadge()
    paintMoney()
    choose(R.nearest(list, spot))
    if grew and InputUtil.IsGamepadUIEnabled() then
        SmartNavigation:RefreshButtonGroups(frame)
    end
    R.tip(list)
    if arrived or not chosen then
        C_Timer.After(0, aim)
    end
end

local function queue()
    if not queued and frame:IsShown() then
        queued = true
        C_Timer.After(0, refresh)
    end
end

local function buy(entries)
    for _, entry in ipairs(entries) do
        BuyTrainerService(entry.service)
    end
end

local function ask(text, yes)
    xiv.Ask.open({ owner = frame, face = skin.face, back = chosen and R.button(list, chosen), text = text, yes = yes, watch = signal })
end

function trainer.learn(entry)
    if xiv.Ask.shown() or not learnable(entry) then
        return
    elseif entry.profession then
        local wording = GetProfessions() and PROFESSION_CONFIRMATION2 or PROFESSION_CONFIRMATION1
        ask(string.format(wording, GetTrainerServiceSkillLine(entry.service)), function()
            buy({ entry })
        end)
        return
    end
    buy({ entry })
end

local function learnAll()
    if xiv.Ask.shown() or not skin.all.button:IsEnabled() or petTrainer() then
        return
    end

    local left, found, entries = GetMoney(), 0, {}
    for _, entry in ipairs(services.available) do
        if not entry.profession then
            found = found + 1
            if entry.cost <= left then
                left = left - entry.cost
                entries[#entries + 1] = entry
            end
        end
    end
    local cost = xiv.Money.text(GetMoney() - left)
    local text = #entries == found and tr("Learn all %1 available skills for %2?", found, cost)
        or tr("Learn %1 of the %2 available skills for %3? You cannot afford the rest.", #entries, found, cost)
    ask(text, function()
        buy(entries)
    end)
end

local function turn(index)
    if xiv.Ask.shown() or index == tab then
        return
    end
    tab, spot = index, 1
    xiv.ListView.scroll(list.view, 0)
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    refresh()
    aim()
end

local function group()
    if xiv.Ask.shown() or petTrainer() then
        return
    end
    xiv.store("trainerHeads", not xiv.setting("trainerHeads"))
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    spot = 1
    refresh()
    aim()
end

local function revise(entries)
    if xiv.Ask.shown() then
        return xiv.Ask.prompts()
    end
    local shown = {
        { keys = { "PAD1" }, text = tr("Learn"), dim = not learnable(chosen) },
        not petTrainer() and { keys = { "PAD3" }, text = tr("Learn All"), dim = not skin.all.button:IsEnabled() } or nil,
        not petTrainer() and { keys = { "PADFORWARD" }, text = CATEGORIZE } or nil,
    }
    for _, entry in ipairs(entries) do
        if entry.keys[1] == "PAD4" or entry.keys[1] == "PAD2" then
            shown[#shown + 1] = entry
        end
    end
    return shown
end

local function dress()
    local L, T, E, K = trainer.LINES, trainer.TEXT, trainer.EMPTY, trainer.RANK
    skin = G.dress(frame, G.frameArt(frame))
    for _, key in ipairs({ "ScrollBox", "ScrollBar", "FilterDropdown", "FilterInputHint", "skillStepButton", "TrainButton", "money", "trainingPoints",
        "bottomInset", "BG" }) do
        xiv.park(frame[key], xiv.hiddenParent)
    end
    xiv.park(ClassTrainerStatusBar, xiv.hiddenParent)
    for _, y in ipairs({ L.top, L.text, L.foot }) do
        W.layoutLine(W.line(skin.face, "ARTWORK"), skin.face, L.x, y, trainer.BOX.width - 2 * L.x, 1)
    end

    skin.badge = xiv.ClassBadge.new(skin.face)
    skin.badge.level:Hide()
    skin.rank = W.text(skin.face, "RIGHT", K.size, trainer.CREAM, xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf")
    skin.rank:SetPoint("RIGHT", skin.face, "TOPLEFT", K.x, -K.y)
    skin.gauge = G.newGauge(skin.face, K.bar)
    skin.text = W.text(skin.face, "LEFT", T.size, trainer.SOFT)
    skin.text:SetPoint("TOPLEFT", skin.face, "TOPLEFT", T.x, -T.y)
    skin.text:SetWidth(T.width)
    skin.text:SetWordWrap(true)
    skin.text:SetSpacing(T.leading)
    skin.text:SetMaxLines(T.lines)
    skin.empty = W.text(skin.face, "CENTER", E.size, trainer.FAINT)
    skin.empty:SetWidth(E.width)
    skin.empty:SetWordWrap(true)
    skin.empty:SetPoint("CENTER", skin.face, "TOPLEFT", trainer.BOX.width / 2, -E.y)

    G.newPurse(skin, trainer.PURSE)
    skin.points = W.text(skin.face, "LEFT", trainer.PURSE.size, trainer.CREAM)
    skin.points:SetPoint("LEFT", skin.face, "TOPLEFT", trainer.POINTS.x, -trainer.POINTS.y)
    skin.all = G.newButton(skin.face, tr("Learn All"), trainer.BUTTONS.all, false, learnAll)
    skin.learn = G.newButton(skin.face, tr("Learn"), trainer.BUTTONS.learn, true, function()
        trainer.learn(chosen)
    end)

    local clicks = {}
    for index = 1, #trainer.KINDS do
        clicks[index] = function()
            turn(index)
        end
    end
    tabs = xiv.Segments.new(skin.face, clicks)
    for _, part in ipairs(tabs.parts) do
        G.keepFromCursor(part.button)
    end
    skin.shoulders = { LEFT = G.newShoulder(skin.face, "PADLSHOULDER"), RIGHT = G.newShoulder(skin.face, "PADRSHOULDER") }

    local look = { row = trainer.LOOK.row, head = trainer.LOOK.head, gap = trainer.LOOK.gap, bar = trainer.LOOK.bar, band = trainer.LOOK.band,
        new = newRow, paint = paintRow, enter = enterRow, tip = tip, click = clickRow }
    list = R.new(skin.face, trainer.VIEW, look)
end

local function newKeys()
    G.newPresser(frame, trainer.BEFORE, function()
        turn((tab - 2) % #trainer.KINDS + 1)
    end)
    G.newPresser(frame, trainer.AFTER, function()
        turn(tab % #trainer.KINDS + 1)
    end)
    G.newPresser(frame, trainer.ALL, learnAll)
    G.newPresser(frame, trainer.GROUP, group)
end

local function open()
    for _, kind in ipairs(trainer.KINDS) do
        filters[kind.key] = GetTrainerServiceTypeFilter(kind.key)
        SetTrainerServiceTypeFilter(kind.key, true)
    end
    G.layout(skin, trainer.BOX.width, trainer.BOX.height, UnitName(petTrainer() and "pet" or "npc"))
    G.rescale(frame, trainer.PREFIX)

    tab, spot, settled = 1, 1, false
    xiv.ListView.scroll(list.view, 0)
    if InputUtil.IsGamepadUIEnabled() then
        if not reprompt then
            reprompt = G.dressPrompts(skin, frame.footer.inputLegend, revise)
        end
        xiv.Binds.claim(trainer.CLAIM, { PAD1 = G.PRESS, PAD3 = trainer.ALL, PADLSHOULDER = trainer.BEFORE, PADRSHOULDER = trainer.AFTER,
            PADFORWARD = trainer.GROUP }, false, true, false, true)
    end
    refresh()
end

local function close()
    xiv.Binds.release(trainer.CLAIM)
    for _, kind in ipairs(trainer.KINDS) do
        SetTrainerServiceTypeFilter(kind.key, filters[kind.key])
    end
end

function trainer.apply()
    if skin and frame:IsShown() then
        G.rescale(frame, trainer.PREFIX)
        refresh()
    end
end

function trainer.needs()
    if xiv.setting("trainer") ~= "ffxiv" then
        return tr("Change %1 from Default to use this setting.", tr("Trainer"))
    end
    return nil
end

local function setup()
    if trainer.needs() then
        return
    end

    frame = ClassTrainerFrame
    for _, event in ipairs(trainer.EVENTS) do
        frame:UnregisterEvent(event)
        xiv.on(event, queue)
    end
    xiv.on("PLAYER_MONEY", queue)
    dress()
    newKeys()
    frame:HookScript("OnShow", open)
    frame:HookScript("OnHide", close)
end

EventUtil.ContinueOnAddOnLoaded("Blizzard_TrainerUI", setup)
