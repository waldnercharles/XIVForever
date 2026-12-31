local _, xiv = ...

local statusInfo = {}
xiv.StatusInfo = statusInfo

statusInfo.MAX_BUFFS = 40
statusInfo.MAX_DEBUFFS = 16
statusInfo.PREVIEW = 5
statusInfo.CANCEL = "RightButtonUp"
statusInfo.TOOLTIP = "ANCHOR_BOTTOMLEFT"
statusInfo.HELPFUL = "HELPFUL"
statusInfo.HARMFUL = "HARMFUL"
statusInfo.ENCHANTS = { "MainHand", "OffHand", "Ranged" }
statusInfo.GAME_FRAMES = { "BuffFrame", "DebuffFrame" }
statusInfo.DAYLIGHT_ADDON = "DaylightUI_Buffs"
statusInfo.DAYLIGHT_MODULE = "Buffs"
statusInfo.DAYLIGHT_STAND_INS = { "buffs", "debuffs" }
statusInfo.SAMPLES = {
    { kind = "buff", icon = "Interface\\Icons\\Spell_Holy_WordFortitude", timer = "28m", category = "PRIEST" },
    { kind = "buff", icon = "Interface\\Icons\\Spell_Nature_Regeneration", timer = "29m", category = "DRUID" },
    { kind = "buff", icon = "Interface\\Icons\\Spell_Holy_MagicalSentry", timer = "25m", category = "MAGE" },
    { kind = "buff", icon = "Interface\\Icons\\Spell_Nature_LightningShield", timer = "9m", count = "3",
        category = "SHAMAN" },
    { kind = "buff", icon = "Interface\\Icons\\Spell_Misc_Food", timer = "14m", category = "consumable" },
    { kind = "buff", icon = "Interface\\Icons\\INV_Stone_SharpeningStone_01", timer = "27m", category = "weapon" },
    { kind = "buff", icon = "Interface\\Icons\\Spell_Holy_Renew", timer = "4", expiring = true, category = "PRIEST" },
    { kind = "debuff", icon = "Interface\\Icons\\Spell_Shadow_ShadowWordPain", timer = "15", cleanse = true,
        dispel = "Magic" },
    { kind = "debuff", icon = "Interface\\Icons\\Spell_Shadow_CurseOfTounges", timer = "21", dispel = "Curse" },
    { kind = "debuff", icon = "Interface\\Icons\\Ability_Gouge", timer = "9" },
}
statusInfo.CORNERS = {
    TOPLEFT = { point = "TOPLEFT", top = "TOPLEFT", beyond = "BOTTOMLEFT", side = "LEFT", fill = "left", sign = 1,
        across = "Right", down = 1, along = "Down" },
    TOPRIGHT = { point = "TOPRIGHT", top = "TOPRIGHT", beyond = "BOTTOMRIGHT", side = "RIGHT", fill = "right", sign = -1,
        across = "Left", down = 1, along = "Down" },
    BOTTOMLEFT = { point = "BOTTOMLEFT", top = "TOPLEFT", beyond = "TOPLEFT", side = "LEFT", fill = "left", sign = 1,
        across = "Right", down = -1, along = "Up" },
    BOTTOMRIGHT = { point = "BOTTOMRIGHT", top = "TOPRIGHT", beyond = "TOPRIGHT", side = "RIGHT", fill = "right", sign = -1,
        across = "Left", down = -1, along = "Up" },
}
statusInfo.FILLS = { right = statusInfo.CORNERS.TOPRIGHT, left = statusInfo.CORNERS.TOPLEFT }
statusInfo.OWN = xiv.STATUS_OWN_PLACE
statusInfo.UNDER = xiv.STATUS_UNDER_BUFFS
statusInfo.LEAST_COLUMNS = 6
statusInfo.CHAT_TABS = 28
statusInfo.SORTS = { default = "Default", time = "ExpirationOnly", name = "NameOnly" }
statusInfo.STAGE_PAD = 24
statusInfo.STAGE_ZOOM = 3
statusInfo.COLOR_KEYS = {
    weapon = "statusColorWeapon",
    consumable = "statusColorConsumable",
    world = "statusColorWorld",
    other = "statusColorOther",
}
statusInfo.PLUS = "plus"
statusInfo.XIV = "xiv"
statusInfo.SINGLE = "single"
statusInfo.ROW = "row"
statusInfo.SPLIT = "split"
statusInfo.ROW_PREFIX = "statusRow"
statusInfo.ROW_DEBUFFS = 0.4
statusInfo.CLOSED = 1
statusInfo.OTHER = "other"
statusInfo.WEAPON = "weapon"
statusInfo.BUFFS = "buffs"
statusInfo.ENHANCEMENTS = "enhancements"
statusInfo.EFFECTS = "effects"
statusInfo.DEBUFFS = "debuffs"
statusInfo.DISPEL_DEBUFFS = "debuffs+"
statusInfo.OTHER_CATEGORIES = { "consumable", "world" }
statusInfo.OTHER_SAMPLES = { consumable = true, world = true, weapon = true }
statusInfo.ENCHANT_INDEX = 20
statusInfo.DEBUFF_INDEX = 30
statusInfo.NO_DISPEL = "None"
statusInfo.DISPEL_IDS = { { "None", 0 }, { "Magic", 1 }, { "Curse", 2 }, { "Disease", 3 }, { "Poison", 4 }, { "None", 5 } }
statusInfo.MAIN_RANK = 1
statusInfo.OTHER_RANK = 2
statusInfo.DEBUFF_RANK = 3
statusInfo.PARTS = {
    { prefix = "status", name = "XIVForeverStatusInfo", container = "XIVForeverPlayerStatuses",
        arrangements = { single = true, row = true, split = true } },
    { prefix = "statusOther", name = "XIVForeverStatusOther", container = "XIVForeverPlayerOtherStatuses",
        arrangements = { split = true } },
    { prefix = "statusDebuffs", name = "XIVForeverStatusDebuffs", container = "XIVForeverPlayerDebuffs",
        arrangements = { row = true, split = true } },
}
statusInfo.ROW_ENDS = {
    top = { [statusInfo.MAIN_RANK] = "TOPLEFT", [statusInfo.DEBUFF_RANK] = "TOPRIGHT" },
    bottom = { [statusInfo.MAIN_RANK] = "BOTTOMLEFT", [statusInfo.DEBUFF_RANK] = "BOTTOMRIGHT" },
}
statusInfo.TOGETHER = { single = true, row = true }
statusInfo.leading = {}
statusInfo.groups = {}
statusInfo.enchantEdges = {}
statusInfo.sampleEdges = {}
statusInfo.paints = {}
statusInfo.dispelEdges = {}
statusInfo.standIns = {}
statusInfo.layoutPending = false
statusInfo.repaintPending = false

local function timerLook()
    local base = xiv.TargetBar.TIMER_LOOK
    return { size = xiv.TargetBar.FIT_TIMER_SIZE, top = base.top, x = base.x, core = base.core, edge = base.edge,
        shadow = base.shadow, shadowAlpha = base.shadowAlpha }
end

statusInfo.TIMER_LOOK = timerLook()
statusInfo.on = false
statusInfo.veilWanted = false
statusInfo.veilPending = false
statusInfo.browsing = false
statusInfo.previewUntil = 0

local MAIN, OTHERS, DEBUFFS = statusInfo.MAIN_RANK, statusInfo.OTHER_RANK, statusInfo.DEBUFF_RANK
local SINGLE, ROW, SPLIT = statusInfo.SINGLE, statusInfo.ROW, statusInfo.SPLIT

local function partOf(sample, arrangement)
    if sample.kind == "debuff" then
        return arrangement == SINGLE and MAIN or DEBUFFS
    end
    if arrangement == SPLIT and statusInfo.OTHER_SAMPLES[sample.category] then
        return OTHERS
    end
    return MAIN
end

local function sampleOrder(arrangement)
    local order = {}
    for rank = 1, #statusInfo.PARTS do
        for i, sample in ipairs(statusInfo.SAMPLES) do
            if partOf(sample, arrangement) == rank then
                order[#order + 1] = i
            end
        end
    end
    return order
end

statusInfo.SAMPLE_ORDERS = {}
for _, arrangement in ipairs({ SINGLE, ROW, SPLIT }) do
    statusInfo.SAMPLE_ORDERS[arrangement] = sampleOrder(arrangement)
end

local function initBuff(slot, fit)
    xiv.TargetBar.initStatus(slot, "buff", statusInfo.TIMER_LOOK, fit)
    slot:SetCancelAuraButtons(statusInfo.CANCEL)
    slot:SetTooltipAnchorPoint(statusInfo.TOOLTIP)
end

local function initDebuff(slot, fit)
    xiv.TargetBar.initStatus(slot, "debuff", statusInfo.TIMER_LOOK, fit)
    slot:SetTooltipAnchorPoint(statusInfo.TOOLTIP)
end

local function categoryColor(key)
    local class = RAID_CLASS_COLORS[key]
    if class then
        return { class.r, class.g, class.b }
    end
    return xiv.Appearance.color(xiv.setting(statusInfo.COLOR_KEYS[key]))
end

local function dispelColor(name)
    local color = AuraUtil.GetDebuffDisplayInfoTable()[name].color
    return { color.r, color.g, color.b }
end

local soften = xiv.Appearance.soften

local function paint(edge, resolve)
    edge:SetVertexColor(soften(resolve()))
    statusInfo.paints[#statusInfo.paints + 1] = { edge = edge, resolve = resolve }
end

local function categoryOf(key)
    return function()
        return categoryColor(key)
    end
end

local function dispelOf(name)
    return function()
        return dispelColor(name)
    end
end

local function paintDispels()
    local curve = statusInfo.dispelCurve
    curve:ClearPoints()
    for _, pair in ipairs(statusInfo.DISPEL_IDS) do
        curve:AddPoint(pair[2], CreateColor(soften(dispelColor(pair[1]))))
    end
end

statusInfo.dispelCurve = C_CurveUtil.CreateColorCurve()
statusInfo.dispelCurve:SetType(Enum.LuaCurveType.Step)
paintDispels()

local function buffInit(fit)
    return function(slot)
        initBuff(slot, fit)
    end
end

local function debuffInit(fit)
    return function(slot)
        initDebuff(slot, fit)
    end
end

local function categoryInit(key, fit)
    local resolve = categoryOf(key)
    return function(slot)
        initBuff(slot, fit)
        local edge = xiv.TargetBar.addEdge(slot, "buff")
        paint(edge, resolve)
        edge:Show()
    end
end

local function enchantInit(fit)
    return function(slot)
        initBuff(slot, fit)
        local edge = xiv.TargetBar.addEdge(slot, "buff")
        paint(edge, categoryOf(statusInfo.WEAPON))
        edge:SetShown(xiv.setting("statusEdges") == statusInfo.PLUS)
        statusInfo.enchantEdges[#statusInfo.enchantEdges + 1] = edge
    end
end

statusInfo.dispelOptions = { style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset, showWhenHarmful = true,
    showWithoutDispelType = true, customDispelColorCurve = statusInfo.dispelCurve }

local function dispelDebuffInit(fit)
    return function(slot)
        initDebuff(slot, fit)
        local edge = xiv.TargetBar.addEdge(slot, "debuff")
        slot:AddDispelTypeTexture(edge, statusInfo.dispelOptions)
        statusInfo.dispelEdges[#statusInfo.dispelEdges + 1] = { slot = slot, edge = edge }
    end
end

function statusInfo.repaint()
    if InCombatLockdown() then
        statusInfo.repaintPending = true
        return
    end
    statusInfo.repaintPending = false
    paintDispels()
    for _, entry in ipairs(statusInfo.paints) do
        entry.edge:SetVertexColor(soften(entry.resolve()))
    end
    for _, entry in ipairs(statusInfo.dispelEdges) do
        entry.slot:RemoveDispelTypeTexture(entry.edge)
        entry.slot:AddDispelTypeTexture(entry.edge, statusInfo.dispelOptions)
    end
end

local function spellMaps()
    local maps, all = {}, {}
    for key, list in pairs(xiv.BUFF_CATEGORIES.spells) do
        local map = {}
        for _, spell in ipairs(list) do
            map[spell] = true
            all[spell] = true
        end
        maps[key] = map
    end
    return maps, all
end

local function arranged()
    return xiv.setting("statusSplit")
end

local function stackOf(rank, arrangement)
    if arrangement == ROW then
        local ends = statusInfo.ROW_ENDS[xiv.setting("statusRowSpot")]
        return ends and ends[rank] or statusInfo.ROW_PREFIX
    end
    local prefix = statusInfo.PARTS[rank].prefix
    local spot = xiv.setting(prefix .. "Spot")
    if spot == statusInfo.UNDER then
        return stackOf(MAIN, arrangement)
    end
    if spot == statusInfo.OWN then
        return prefix
    end
    return spot
end

local function fillOf(rank, arrangement)
    local corner = statusInfo.CORNERS[stackOf(rank, arrangement)]
    if corner then
        return corner
    end
    if arrangement == ROW then
        return rank == DEBUFFS and statusInfo.FILLS.right or statusInfo.FILLS.left
    end
    return statusInfo.FILLS[xiv.setting("statusFill")]
end

local function gapOf(fit, arrangement)
    return xiv.TargetBar.snap(fit, xiv.setting(arrangement == ROW and "statusRowGap" or "statusGap"))
end

local function rowHeight(fit)
    return fit.h + xiv.TargetBar.snap(fit, xiv.setting("statusLine"))
end

local function columnsOf(rank, arrangement)
    local part = statusInfo.PARTS[rank]
    if arrangement ~= ROW or part.corner then
        local step = (part.fit.w + gapOf(part.fit, arrangement)) * part.holder:GetScale()
        local most = arrangement == ROW and math.huge or xiv.setting("statusPerRow")
        return math.max(1, math.min(most, math.floor(part.room / step)))
    end
    local length = xiv.setting("statusRowLength")
    local debuffs = math.floor(length * statusInfo.ROW_DEBUFFS + 0.5)
    return rank == DEBUFFS and debuffs or length - debuffs
end

local function lineSize(fit, rank, arrangement)
    return columnsOf(rank, arrangement) * (fit.w + gapOf(fit, arrangement))
end

local function widthOf(fit, rank, arrangement)
    if arrangement ~= ROW or statusInfo.PARTS[rank].corner then
        return lineSize(fit, rank, arrangement)
    end
    local gap = gapOf(fit, arrangement)
    return xiv.setting("statusRowLength") * (fit.w + gap) - gap
end

local function groupLayout(fit, arrangement, index, below, newLine)
    local rise = below and fit.cleanse or 0
    return { elementSpacing = gapOf(fit, arrangement), elementHeight = rowHeight(fit), lineSpacing = rise,
        groupLineSpacing = rise, layoutIndex = index, forceNewLine = newLine }
end

local function layoutOf(group, arrangement)
    return groupLayout(group.part.fit, arrangement, group.index, group.below, group.newLine)
end

local function newContainer(part)
    local auras = CreateFrame("AuraContainer", part.container, part.live, "CustomAuraContainerTemplate")
    auras:SetSize(1, 1)
    auras:SetPoint("TOPRIGHT", part.live, "TOPRIGHT", 0, 0)
    auras:SetUnit("player")
    return auras
end

local function newMeter(part)
    local meter = CreateFrame("StatusBar", nil, part.live)
    meter:SetStatusBarTexture(xiv.Trails.WHITE)
    meter:SetStatusBarColor(0, 0, 0, 0)
    meter:SetOrientation("VERTICAL")
    return meter
end

local function addGroup(part, group)
    local max = group.filter == statusInfo.HARMFUL and statusInfo.MAX_DEBUFFS or statusInfo.MAX_BUFFS
    group.part = part
    part.auras:AddAuraGroup(group.key, group.filter, { maxFrameCount = max, initializeFrame = group.init,
        layout = layoutOf(group, arranged()), candidateFilters = group.filters })
    statusInfo.groups[#statusInfo.groups + 1] = group
end

local function addEnchants(part)
    local init = enchantInit(part.fit)
    for _, name in ipairs(statusInfo.ENCHANTS) do
        part.auras:AddItemEnchantment(AuraContainerItemEnchantmentSlot[name], { initializeFrame = init })
    end
    part.enchants = true
end

local function addDebuffs(part, arrangements)
    addGroup(part, { key = statusInfo.DEBUFFS, filter = statusInfo.HARMFUL, init = debuffInit(part.fit),
        index = statusInfo.DEBUFF_INDEX, below = true, newLine = true, edges = statusInfo.XIV, arrangements = arrangements })
    addGroup(part, { key = statusInfo.DISPEL_DEBUFFS, filter = statusInfo.HARMFUL, init = dispelDebuffInit(part.fit),
        index = statusInfo.DEBUFF_INDEX, below = true, newLine = true, edges = statusInfo.PLUS, arrangements = arrangements })
end

local function buildGroups(main, other, harmful)
    local maps, all = spellMaps()
    local others, mainOnly = {}, {}
    for _, key in ipairs(statusInfo.OTHER_CATEGORIES) do
        mainOnly[key] = statusInfo.TOGETHER
        for spell in pairs(maps[key]) do
            others[spell] = true
        end
    end

    local H, X, P = statusInfo.HELPFUL, statusInfo.XIV, statusInfo.PLUS
    local order = xiv.BUFF_CATEGORIES.order
    addGroup(main, { key = statusInfo.BUFFS, filter = H, init = buffInit(main.fit), index = 1, edges = X,
        arrangements = statusInfo.TOGETHER })
    addGroup(main, { key = statusInfo.ENHANCEMENTS, filter = H, init = buffInit(main.fit), index = 1, edges = X,
        arrangements = { split = true }, filters = { excludeSpellIDs = others } })
    for i, key in ipairs(order) do
        addGroup(main, { key = key, filter = H, init = categoryInit(key, main.fit), index = i, edges = P,
            arrangements = mainOnly[key], filters = { includeSpellIDs = maps[key] } })
    end
    addGroup(main, { key = statusInfo.OTHER, filter = H, init = categoryInit(statusInfo.OTHER, main.fit),
        index = #order + 1, edges = P, filters = { excludeSpellIDs = all } })
    addEnchants(main)
    addDebuffs(main, { single = true })

    addGroup(other, { key = statusInfo.EFFECTS, filter = H, init = buffInit(other.fit), index = 1, edges = X,
        filters = { includeSpellIDs = others } })
    for i, key in ipairs(statusInfo.OTHER_CATEGORIES) do
        addGroup(other, { key = key, filter = H, init = categoryInit(key, other.fit), index = i, edges = P,
            filters = { includeSpellIDs = maps[key] } })
    end
    addEnchants(other)

    addDebuffs(harmful)
end

local function placeSamples(set, fit, only)
    local arrangement = arranged()
    local step, high = fit.w + gapOf(fit, arrangement), rowHeight(fit)
    local expiring = xiv.setting("statusExpiring")

    local column, y, kind, part, widest = 0, 0, nil, nil, 0
    for _, i in ipairs(statusInfo.SAMPLE_ORDERS[arrangement]) do
        local sample, placed = statusInfo.SAMPLES[i], set.slots[i]
        local rank = partOf(sample, arrangement)
        local shown = only == nil or only == rank
        placed.slot:SetShown(shown)
        if shown then
            if arrangement == ROW and rank ~= part then
                column, y = 0, 0
            elseif column > 0 and (sample.kind ~= kind or rank ~= part) or column == columnsOf(rank, arrangement) then
                y = y + high + (sample.kind == "debuff" and fit.cleanse or 0)
                column = 0
            end
            kind, part = sample.kind, rank

            local fill = fillOf(rank, arrangement)
            local point, down = fill.point, fill.down
            if only == nil then
                point, down = fill.top, 1
            end
            placed.slot:ClearAllPoints()
            placed.slot:SetPoint(point, set.frame, point, fill.sign * column * step, -down * y)
            column = column + 1
            widest = math.max(widest, column)

            local c = sample.expiring and expiring and xiv.TargetBar.EXPIRING_COLOR or statusInfo.TIMER_LOOK.core
            placed.timer:SetTextColor(c[1], c[2], c[3])
        end
    end
    return widest * step, y + high
end

local function newSamples(parent, fit)
    local set = { frame = CreateFrame("Frame", nil, parent), slots = {}, edges = {} }
    for i, sample in ipairs(statusInfo.SAMPLES) do
        local slot = CreateFrame("Frame", nil, set.frame)
        local icon, timer, count, cleanse = xiv.TargetBar.dressStatus(slot, sample.kind, statusInfo.TIMER_LOOK, fit)
        icon:SetTexture(sample.icon)
        timer:SetText(sample.timer)
        count:SetText(sample.count or "")
        if sample.cleanse then
            cleanse:Show()
        end

        local edge = xiv.TargetBar.addEdge(slot, sample.kind)
        if sample.kind == "buff" then
            paint(edge, categoryOf(sample.category))
        else
            paint(edge, dispelOf(sample.dispel or statusInfo.NO_DISPEL))
        end
        statusInfo.sampleEdges[#statusInfo.sampleEdges + 1] = edge
        set.edges[i] = edge

        set.slots[i] = { slot = slot, kind = sample.kind, timer = timer, expiring = sample.expiring }
    end
    return set
end

local S = xiv.TargetBar.SLOT

local function newPart(part, rank)
    part.rank = rank
    part.room = math.huge
    part.fit = xiv.TargetBar.newFit()

    local holder = CreateFrame("Frame", part.name, UIParent)
    xiv.Layout.add(part.prefix, holder)
    holder:SetFrameStrata("LOW")
    holder:SetSize(1, S.h)
    holder:EnableMouse(false)
    holder:Hide()
    part.holder = holder

    local live = CreateFrame("Frame", nil, holder)
    live:SetAllPoints(holder)
    part.live = live
    part.auras = newContainer(part)
    part.meter = newMeter(part)

    part.samples = newSamples(holder, part.fit)
    part.samples.frame:SetAllPoints(holder)
    part.samples.frame:Hide()
end

for rank, part in ipairs(statusInfo.PARTS) do
    newPart(part, rank)
end

local main = statusInfo.PARTS[MAIN]
xiv.Layout.add(statusInfo.ROW_PREFIX, main.holder)
buildGroups(main, statusInfo.PARTS[OTHERS], statusInfo.PARTS[DEBUFFS])
for _, part in ipairs(statusInfo.PARTS) do
    part.auras:SetEnabled(false)
    placeSamples(part.samples, part.fit, part.rank)
end

statusInfo.fit = main.fit
statusInfo.holder = main.holder
statusInfo.live = main.live
statusInfo.statuses = main.auras
statusInfo.samples = main.samples

local function daylightBuffs()
    local api = xiv.daylight()
    if api == nil or not C_AddOns.IsAddOnLoaded(statusInfo.DAYLIGHT_ADDON) then
        return false
    end
    return xiv.ask(api.IsModuleEnabled, statusInfo.DAYLIGHT_MODULE) == true
end

function statusInfo.shows()
    return xiv.setting("statusInfo") == "ffxiv"
end

local function standIn(what, want)
    local api = xiv.daylight()
    if not api or type(api.For) ~= "function" then
        return
    end
    local held = statusInfo.standIns[what]
    if want and not held then
        statusInfo.standIns[what] = xiv.ask(api.For(xiv.NAME).StandIn, what)
    elseif held and not want then
        statusInfo.standIns[what] = nil
        pcall(api.Off, held)
    end
end

local function holdDaylight(want)
    for _, what in ipairs(statusInfo.DAYLIGHT_STAND_INS) do
        standIn(what, want)
    end
end

local veil = CreateFrame("Frame", nil, UIParent)
veil:SetAlpha(0)
veil:EnableMouse(false)
statusInfo.veil = veil

local function takeMouse(frame, on)
    for _, button in ipairs(frame.auraFrames) do
        if button:IsObjectType("Button") then
            button:EnableMouse(on)
        end
    end
end

local function showVeiled(on)
    veil:SetAlpha(on and 1 or 0)
    for _, name in ipairs(statusInfo.GAME_FRAMES) do
        takeMouse(_G[name], on)
    end
    BuffFrame.CollapseAndExpandButton:EnableMouse(on)
end

function statusInfo.veilGame(on)
    statusInfo.veilWanted = on
    if InCombatLockdown() then
        statusInfo.veilPending = true
        return
    end
    statusInfo.veilPending = false
    local moved = false
    for _, name in ipairs(statusInfo.GAME_FRAMES) do
        local frame = _G[name]
        if on and frame:GetParent() ~= veil then
            frame:SetParent(veil)
            moved = true
        elseif not on and frame:GetParent() == veil then
            frame:SetParent(UIParent)
            moved = true
        end
    end
    if on or moved then
        showVeiled(not on or statusInfo.browsing)
    end
end

local function browsed()
    local manager = GamepadMode.FrameControlsManager
    local focused = manager.isUIFocused and manager.focusedFrame
    local browsing = focused == BuffFrame or focused == DebuffFrame
    if browsing == statusInfo.browsing then
        return
    end
    statusInfo.browsing = browsing
    if BuffFrame:GetParent() == veil then
        showVeiled(browsing)
    end
end

local function aboveOf(part, arrangement)
    if arrangement ~= SPLIT then
        return nil
    end
    local stack = stackOf(part.rank, arrangement)
    for rank = part.rank - 1, MAIN, -1 do
        if stackOf(rank, arrangement) == stack then
            return statusInfo.PARTS[rank]
        end
    end
    return nil
end

local function riseOf(part)
    return part.rank == DEBUFFS and part.fit.cleanse or 0
end

local function hangHolder(part, fill)
    local above = part.above
    local drop = rowHeight(above.fit) * above.holder:GetScale() / part.holder:GetScale() + riseOf(part)
    part.holder:ClearAllPoints()
    part.holder:SetPoint(fill.point, above.holder, fill.point, 0, -fill.down * drop)
end

local function settle(part, arrangement)
    local k = part.holder:GetScale()
    local columns = statusInfo.LEAST_COLUMNS
    if arrangement ~= ROW then
        columns = math.min(columns, xiv.setting("statusPerRow"))
    end
    local line = rowHeight(part.fit) * k

    local x, y, room = xiv.Layout.settle(part.corner, columns * (part.fit.w + gapOf(part.fit, arrangement)) * k, line, 2 * line)
    if arrangement == ROW then
        room = math.min(room, UIParent:GetWidth() / 2 - x)
    end
    return x, y, room
end

local function pinHolder(part, fill)
    local k = part.holder:GetScale()
    part.holder:ClearAllPoints()
    part.holder:SetPoint(fill.point, UIParent, fill.point, fill.sign * part.x / k, -fill.down * part.y / k)
end

local function hang(region, part, fill, lift)
    region:ClearAllPoints()
    if part.above then
        region:SetPoint(fill.point, part.above.meter:GetStatusBarTexture(), fill.beyond, 0, fill.down * (lift - riseOf(part)))
    else
        region:SetPoint(fill.point, part.live, fill.point, 0, fill.down * lift)
    end
end

local function fitMeter(part, arrangement, fill)
    local rows = math.ceil((statusInfo.MAX_BUFFS + #statusInfo.ENCHANTS) / columnsOf(part.rank, arrangement))
    local most = rows * rowHeight(part.fit) + statusInfo.CLOSED
    part.meter:SetReverseFill(fill.down == 1)
    part.meter:SetSize(1, most)
    part.meter:SetMinMaxValues(0, most)
    hang(part.meter, part, fill, statusInfo.CLOSED)
end

local function fitContainer(part, arrangement, fill)
    local auras, fit = part.auras, part.fit
    hang(auras, part, fill, 0)
    if fill.down == 1 then
        auras:SetFlowLayoutPadding(0, 0, 0, statusInfo.CLOSED)
    else
        auras:SetFlowLayoutPadding(0, 0, statusInfo.CLOSED, 0)
    end
    auras:SetFlowLayoutAnchorPoint(fill.point)
    auras:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection[fill.across], AnchorUtil.FlowDirection[fill.along])
    auras:SetFlowLayoutMaximumLineSize(lineSize(fit, part.rank, arrangement))
    if part.enchants then
        auras:SetItemEnchantmentLayout(groupLayout(fit, arrangement, statusInfo.ENCHANT_INDEX, false))
    end
end

local function partHeight(part, arrangement)
    if part.rank == MAIN and arrangement == SINGLE then
        return 2 * rowHeight(part.fit) + part.fit.cleanse
    end
    return part.fit.h
end

local function placePart(part, arrangement)
    local holder, fit = part.holder, part.fit
    local prefix = arrangement == ROW and statusInfo.ROW_PREFIX or part.prefix
    local fill = fillOf(part.rank, arrangement)
    local k = xiv.Layout.scale(prefix)
    holder:SetScale(k)
    xiv.TargetBar.fitTo(fit, holder)

    local stack = stackOf(part.rank, arrangement)
    part.fill = fill
    part.above = aboveOf(part, arrangement)
    part.corner = nil
    part.room = math.huge
    if part.above then
        hangHolder(part, fill)
        part.room = part.above.room
    elseif statusInfo.CORNERS[stack] then
        part.corner = stack
        part.x, part.y, part.room = settle(part, arrangement)
        pinHolder(part, fill)
    else
        xiv.Layout.anchor(holder, prefix, k)
    end
    holder:SetSize(widthOf(fit, part.rank, arrangement), partHeight(part, arrangement))
    xiv.Layout.align(holder, "RIGHT")
    holder:SetAlpha(1 - xiv.setting(prefix .. "Alpha") / 100)

    fitMeter(part, arrangement, fill)
    fitContainer(part, arrangement, fill)
    placeSamples(part.samples, fit, part.rank)
end

local EASE = Enum.StatusBarInterpolation.ExponentialEaseOut

local function closeGaps()
    for _, part in ipairs(statusInfo.leading) do
        part.meter:SetValue(part.auras:GetHeight(), EASE)
    end
end

local function findLeading(arrangement)
    local leading = {}
    for _, part in ipairs(statusInfo.PARTS) do
        if part.arrangements[arrangement] and part.above then
            leading[#leading + 1] = part.above
        end
    end
    statusInfo.leading = leading
    main.live:SetScript("OnUpdate", leading[1] and closeGaps or nil)
end

local function arrangeGroups(arrangement)
    local method = AuraContainerSortMethod[statusInfo.SORTS[xiv.setting("statusSort")]]
    local normal = AuraContainerSortDirection.Normal
    for _, group in ipairs(statusInfo.groups) do
        local auras = group.part.auras
        auras:SetAuraGroupLayout(group.key, layoutOf(group, arrangement))
        auras:SetAuraGroupSortMethod(group.key, method, normal)
    end
end

function statusInfo.layout()
    if InCombatLockdown() then
        statusInfo.layoutPending = true
        return
    end
    statusInfo.layoutPending = false
    local arrangement = arranged()
    for _, part in ipairs(statusInfo.PARTS) do
        if part.arrangements[arrangement] then
            placePart(part, arrangement)
        end
    end
    findLeading(arrangement)
    arrangeGroups(arrangement)
    if statusInfo.stage then
        placeSamples(statusInfo.stage, statusInfo.fit, nil)
    end
    xiv.TargetBar.restyleStatuses()
end

local function dodge()
    if not statusInfo.on then
        return
    end
    local arrangement = arranged()
    for _, part in ipairs(statusInfo.PARTS) do
        if part.arrangements[arrangement] and part.corner then
            local x, y, room = settle(part, arrangement)
            if x ~= part.x or y ~= part.y or room ~= part.room then
                statusInfo.layout()
                return
            end
        end
    end
end

local function showGroups(arrangement, plus)
    for _, group in ipairs(statusInfo.groups) do
        local edges = (group.edges == statusInfo.PLUS) == plus
        local place = group.arrangements == nil or group.arrangements[arrangement] == true
        group.part.auras:SetAuraGroupEnabled(group.key, edges and place)
    end
    for _, name in ipairs(statusInfo.ENCHANTS) do
        main.auras:SetItemEnchantmentEnabled(AuraContainerItemEnchantmentSlot[name], arrangement ~= SPLIT)
    end
    for _, edge in ipairs(statusInfo.enchantEdges) do
        edge:SetShown(plus)
    end
    for _, edge in ipairs(statusInfo.sampleEdges) do
        edge:SetShown(plus)
    end
end

local function partShows(part, on, arrangement)
    return on and part.arrangements[arrangement] == true
end

local function showSamples(on)
    for _, part in ipairs(statusInfo.PARTS) do
        part.samples.frame:SetShown(on)
        part.live:SetAlpha(on and 0 or 1)
    end
end

function statusInfo.refresh()
    local on = statusInfo.shows()
    local arrangement = arranged()
    local daylight = daylightBuffs()
    statusInfo.on = on
    holdDaylight(on and daylight)
    statusInfo.veilGame(on and not daylight)
    for _, part in ipairs(statusInfo.PARTS) do
        part.auras:SetEnabled(partShows(part, on, arrangement))
    end
    showGroups(arrangement, xiv.setting("statusEdges") == statusInfo.PLUS)
    statusInfo.layout()
    showSamples(on and statusInfo.previewUntil > GetTime())
    for _, part in ipairs(statusInfo.PARTS) do
        part.holder:SetShown(partShows(part, on, arrangement))
    end
end

function statusInfo.changed()
    statusInfo.refresh()
end

function statusInfo.ownPlaces()
    local arrangement = arranged()
    local count = 0
    for _, part in ipairs(statusInfo.PARTS) do
        if part.arrangements[arrangement] and xiv.setting(part.prefix .. "Spot") == statusInfo.OWN then
            count = count + 1
        end
    end
    return count
end

function statusInfo.takeOwnPlace(prefix)
    local fill
    for _, part in ipairs(statusInfo.PARTS) do
        if part.prefix == prefix then
            fill = part.fill
        end
    end

    xiv.Options.set(prefix .. "At", fill.point)
    xiv.Layout.reanchor(prefix)
    if statusInfo.ownPlaces() == 1 then
        xiv.Options.set("statusFill", fill.fill)
    end
end

function statusInfo.sample(stage)
    local fit = statusInfo.fit
    local set = statusInfo.stage
    if not set then
        set = newSamples(stage, fit)
        statusInfo.stage = set
    end

    local arrangement = arranged()
    local width, height = placeSamples(set, fit, nil)
    local plus = xiv.setting("statusEdges") == statusInfo.PLUS
    for _, edge in ipairs(set.edges) do
        edge:SetShown(plus)
    end

    local frame = set.frame
    local fill = fillOf(MAIN, arrangement)
    local pad = statusInfo.STAGE_PAD
    local unit = main.holder:GetEffectiveScale() / stage:GetEffectiveScale()
    local wide, high = (stage:GetWidth() - 2 * pad) / unit, (stage:GetHeight() - 2 * pad) / unit
    if arrangement ~= SINGLE and fillOf(DEBUFFS, arrangement).side ~= fill.side then
        local gap = gapOf(fit, arrangement)
        width = wide - (wide + gap) % (fit.w + gap)
        if not main.corner then
            width = math.min(width, widthOf(fit, MAIN, arrangement))
        end
    end
    local zoom = math.max(1, math.min(statusInfo.STAGE_ZOOM, math.floor(math.min(wide / width, high / height))))
    local scale = zoom * unit
    frame:SetScale(scale)
    frame:SetSize(width, 1)
    frame:ClearAllPoints()
    frame:SetPoint(fill.top, stage, fill.top, fill.sign * pad / scale, -pad / scale)
    xiv.Layout.align(frame, fill.side)
    return frame, zoom
end

function statusInfo.preview()
    statusInfo.previewUntil = GetTime() + statusInfo.PREVIEW
    statusInfo.refresh()
    C_Timer.After(statusInfo.PREVIEW, function()
        if GetTime() >= statusInfo.previewUntil then
            showSamples(false)
        end
    end)
end

EventRegistry:RegisterCallback("Gamepad.RefreshFrameFocus", browsed, statusInfo)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if statusInfo.veilPending then
        statusInfo.veilGame(statusInfo.veilWanted)
    end
    if statusInfo.layoutPending then
        statusInfo.layout()
    end
    if statusInfo.repaintPending then
        statusInfo.repaint()
    end
end)

xiv.on("EDIT_MODE_LAYOUTS_UPDATED", function()
    if statusInfo.veilWanted then
        statusInfo.veilGame(true)
    end
end)

xiv.Layout.obstruct(ChatFrame1, nil, statusInfo.CHAT_TABS)
xiv.Layout.whenMoved(dodge)

xiv.onLoad(statusInfo.refresh)
xiv.onLoad(statusInfo.repaint)
xiv.Appearance.watch(statusInfo.repaint)

xiv.on("PLAYER_ENTERING_WORLD", statusInfo.refresh)
xiv.on("UI_SCALE_CHANGED", statusInfo.layout)
xiv.on("DISPLAY_SIZE_CHANGED", statusInfo.layout)
