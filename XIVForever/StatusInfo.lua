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
statusInfo.FILLS = {
    right = { point = "TOPRIGHT", side = "RIGHT", sign = -1, grow = "Left" },
    left = { point = "TOPLEFT", side = "LEFT", sign = 1, grow = "Right" },
}
statusInfo.SORTS = { default = "Default", time = "ExpirationOnly", name = "NameOnly" }
statusInfo.STAGE_PAD = 24
statusInfo.STAGE_ZOOM = 3
statusInfo.PART_GAP = 12
statusInfo.COLOR_KEYS = {
    weapon = "statusColorWeapon",
    consumable = "statusColorConsumable",
    world = "statusColorWorld",
    other = "statusColorOther",
}
statusInfo.PLUS = "plus"
statusInfo.XIV = "xiv"
statusInfo.SPLIT = "split"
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
statusInfo.PARTS = {
    { prefix = "status", name = "XIVForeverStatusInfo", container = "XIVForeverPlayerStatuses" },
    { prefix = "statusDebuffs", name = "XIVForeverStatusDebuffs", container = "XIVForeverPlayerDebuffs" },
    { prefix = "statusOther", name = "XIVForeverStatusOther", container = "XIVForeverPlayerOtherStatuses" },
}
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

local function partOf(sample, split)
    if not split then
        return 1
    end
    if sample.kind == "debuff" then
        return 2
    end
    if statusInfo.OTHER_SAMPLES[sample.category] then
        return 3
    end
    return 1
end

local function sampleOrder(split)
    local order = {}
    for rank = 1, #statusInfo.PARTS do
        for i, sample in ipairs(statusInfo.SAMPLES) do
            if partOf(sample, split) == rank then
                order[#order + 1] = i
            end
        end
    end
    return order
end

statusInfo.SAMPLE_ORDERS = { [false] = sampleOrder(false), [true] = sampleOrder(true) }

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

local function splitOn()
    return xiv.setting("statusSplit") == statusInfo.SPLIT
end

local function debuffLine()
    return xiv.TargetBar.SLOT.line + xiv.TargetBar.CLEANSE_BOX.h
end

local function fittedLine(fit, below)
    local line = xiv.TargetBar.snap(fit, xiv.setting("statusLine"))
    if below then
        return line + fit.cleanse
    end
    return line
end

local function groupLayout(fit, index, below, newLine)
    local line = fittedLine(fit, below)
    return { elementSpacing = xiv.TargetBar.snap(fit, xiv.setting("statusGap")), lineSpacing = line,
        groupLineSpacing = line, layoutIndex = index, forceNewLine = newLine }
end

local function layoutOf(group)
    return groupLayout(group.part.fit, group.index, group.below, group.newLine)
end

local function pitch(fit)
    return fit.w + xiv.TargetBar.snap(fit, xiv.setting("statusGap"))
end

local function lineSize(fit)
    return xiv.setting("statusPerRow") * pitch(fit)
end

local function newContainer(part)
    local auras = CreateFrame("AuraContainer", part.container, part.live, "CustomAuraContainerTemplate")
    auras:SetSize(1, 1)
    auras:SetPoint("TOPRIGHT", part.live, "TOPRIGHT", 0, 0)
    auras:SetFlowLayoutAnchorPoint("TOPRIGHT")
    auras:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Left, AnchorUtil.FlowDirection.Down)
    auras:SetFlowLayoutMaximumLineSize(lineSize(part.fit))
    auras:SetUnit("player")
    return auras
end

local function addGroup(part, group)
    local max = group.filter == statusInfo.HARMFUL and statusInfo.MAX_DEBUFFS or statusInfo.MAX_BUFFS
    group.part = part
    part.auras:AddAuraGroup(group.key, group.filter, { maxFrameCount = max, initializeFrame = group.init,
        layout = layoutOf(group), candidateFilters = group.filters })
    statusInfo.groups[#statusInfo.groups + 1] = group
end

local function addEnchants(part)
    local init = enchantInit(part.fit)
    for _, name in ipairs(statusInfo.ENCHANTS) do
        part.auras:AddItemEnchantment(AuraContainerItemEnchantmentSlot[name], { initializeFrame = init })
    end
    part.auras:SetItemEnchantmentLayout(groupLayout(part.fit, statusInfo.ENCHANT_INDEX, false))
    part.enchants = true
end

local function addDebuffs(part, index, newLine, split)
    addGroup(part, { key = statusInfo.DEBUFFS, filter = statusInfo.HARMFUL, init = debuffInit(part.fit),
        index = index, below = true, newLine = newLine, edges = statusInfo.XIV, split = split })
    addGroup(part, { key = statusInfo.DISPEL_DEBUFFS, filter = statusInfo.HARMFUL, init = dispelDebuffInit(part.fit),
        index = index, below = true, newLine = newLine, edges = statusInfo.PLUS, split = split })
end

local function buildGroups(main, harmful, other)
    local maps, all = spellMaps()
    local others, mainOnly = {}, {}
    for _, key in ipairs(statusInfo.OTHER_CATEGORIES) do
        mainOnly[key] = false
        for spell in pairs(maps[key]) do
            others[spell] = true
        end
    end

    local H, X, P = statusInfo.HELPFUL, statusInfo.XIV, statusInfo.PLUS
    local order = xiv.BUFF_CATEGORIES.order
    addGroup(main, { key = statusInfo.BUFFS, filter = H, init = buffInit(main.fit), index = 1, edges = X,
        split = false })
    addGroup(main, { key = statusInfo.ENHANCEMENTS, filter = H, init = buffInit(main.fit), index = 1, edges = X,
        split = true, filters = { excludeSpellIDs = others } })
    for i, key in ipairs(order) do
        addGroup(main, { key = key, filter = H, init = categoryInit(key, main.fit), index = i, edges = P,
            split = mainOnly[key], filters = { includeSpellIDs = maps[key] } })
    end
    addGroup(main, { key = statusInfo.OTHER, filter = H, init = categoryInit(statusInfo.OTHER, main.fit),
        index = #order + 1, edges = P, filters = { excludeSpellIDs = all } })
    addEnchants(main)
    addDebuffs(main, statusInfo.DEBUFF_INDEX, true, false)

    addDebuffs(harmful, 1, false, nil)

    addGroup(other, { key = statusInfo.EFFECTS, filter = H, init = buffInit(other.fit), index = 1, edges = X,
        filters = { includeSpellIDs = others } })
    for i, key in ipairs(statusInfo.OTHER_CATEGORIES) do
        addGroup(other, { key = key, filter = H, init = categoryInit(key, other.fit), index = i, edges = P,
            filters = { includeSpellIDs = maps[key] } })
    end
    addEnchants(other)
end

local function placeSamples(set, fit, only)
    local split = splitOn()
    local fill = statusInfo.FILLS[xiv.setting("statusFill")]
    local perRow, step = xiv.setting("statusPerRow"), pitch(fit)
    local expiring = xiv.setting("statusExpiring")
    local partGap = xiv.TargetBar.snap(fit, statusInfo.PART_GAP)

    local column, y, kind, part, widest = 0, 0, nil, nil, 0
    for _, i in ipairs(statusInfo.SAMPLE_ORDERS[split]) do
        local sample, placed = statusInfo.SAMPLES[i], set.slots[i]
        local rank = partOf(sample, split)
        local shown = only == nil or only == rank
        placed.slot:SetShown(shown)
        if shown then
            if column > 0 and (sample.kind ~= kind or rank ~= part) then
                y = y + fit.h + fittedLine(fit, sample.kind == "debuff")
                if rank ~= part then
                    y = y + partGap
                end
                column = 0
            elseif column == perRow then
                y = y + fit.h + fittedLine(fit, kind == "debuff")
                column = 0
            end
            kind, part = sample.kind, rank

            placed.slot:ClearAllPoints()
            placed.slot:SetPoint(fill.point, set.frame, fill.point, fill.sign * column * step, -y)
            column = column + 1
            widest = math.max(widest, column)

            local c = sample.expiring and expiring and xiv.TargetBar.EXPIRING_COLOR or statusInfo.TIMER_LOOK.core
            placed.timer:SetTextColor(c[1], c[2], c[3])
        end
    end
    return widest * step, y + fit.h + fittedLine(fit, false)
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

    part.samples = newSamples(holder, part.fit)
    part.samples.frame:SetAllPoints(holder)
    part.samples.frame:Hide()
end

for rank, part in ipairs(statusInfo.PARTS) do
    newPart(part, rank)
end

local main = statusInfo.PARTS[1]
buildGroups(main, statusInfo.PARTS[2], statusInfo.PARTS[3])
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

local function fitContainer(part)
    local auras = part.auras
    local fill = statusInfo.FILLS[xiv.setting("statusFill")]
    auras:ClearAllPoints()
    auras:SetPoint(fill.point, part.live, fill.point, 0, 0)
    auras:SetFlowLayoutAnchorPoint(fill.point)
    auras:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection[fill.grow], AnchorUtil.FlowDirection.Down)
    auras:SetFlowLayoutMaximumLineSize(lineSize(part.fit))
    if part.enchants then
        auras:SetItemEnchantmentLayout(groupLayout(part.fit, statusInfo.ENCHANT_INDEX, false))
    end
end

local function partHeight(part, split)
    if part.rank == 1 and not split then
        return 2 * S.h + S.line + debuffLine()
    end
    return S.h
end

local function placePart(part, split)
    local holder, fit = part.holder, part.fit
    local k = xiv.Layout.scale(part.prefix)
    holder:SetScale(k)
    xiv.TargetBar.fitTo(fit, holder)
    holder:SetSize(lineSize(fit), partHeight(part, split))
    xiv.Layout.anchor(holder, part.prefix, k)
    xiv.TargetBar.align(holder, "RIGHT")
    holder:SetAlpha(1 - xiv.setting(part.prefix .. "Alpha") / 100)
    fitContainer(part)
    placeSamples(part.samples, fit, part.rank)
end

local function arrangeGroups()
    local method = AuraContainerSortMethod[statusInfo.SORTS[xiv.setting("statusSort")]]
    local normal = AuraContainerSortDirection.Normal
    for _, group in ipairs(statusInfo.groups) do
        local auras = group.part.auras
        auras:SetAuraGroupLayout(group.key, layoutOf(group))
        auras:SetAuraGroupSortMethod(group.key, method, normal)
    end
end

function statusInfo.layout()
    if InCombatLockdown() then
        statusInfo.layoutPending = true
        return
    end
    statusInfo.layoutPending = false
    local split = splitOn()
    for _, part in ipairs(statusInfo.PARTS) do
        placePart(part, split)
    end
    arrangeGroups()
    if statusInfo.stage then
        placeSamples(statusInfo.stage, statusInfo.fit, nil)
    end
    xiv.TargetBar.restyleStatuses()
end

local function showGroups(split, plus)
    for _, group in ipairs(statusInfo.groups) do
        local edges = (group.edges == statusInfo.PLUS) == plus
        local place = group.split == nil or group.split == split
        group.part.auras:SetAuraGroupEnabled(group.key, edges and place)
    end
    for _, name in ipairs(statusInfo.ENCHANTS) do
        main.auras:SetItemEnchantmentEnabled(AuraContainerItemEnchantmentSlot[name], not split)
    end
    for _, edge in ipairs(statusInfo.enchantEdges) do
        edge:SetShown(plus)
    end
    for _, edge in ipairs(statusInfo.sampleEdges) do
        edge:SetShown(plus)
    end
end

local function partShows(part, on, split)
    return on and (part.rank == 1 or split)
end

local function showSamples(on)
    for _, part in ipairs(statusInfo.PARTS) do
        part.samples.frame:SetShown(on)
        part.live:SetAlpha(on and 0 or 1)
    end
end

function statusInfo.refresh()
    local on = statusInfo.shows()
    local split = splitOn()
    local daylight = daylightBuffs()
    statusInfo.on = on
    holdDaylight(on and daylight)
    statusInfo.veilGame(on and not daylight)
    for _, part in ipairs(statusInfo.PARTS) do
        part.auras:SetEnabled(partShows(part, on, split))
    end
    showGroups(split, xiv.setting("statusEdges") == statusInfo.PLUS)
    statusInfo.layout()
    showSamples(on and statusInfo.previewUntil > GetTime())
    for _, part in ipairs(statusInfo.PARTS) do
        part.holder:SetShown(partShows(part, on, split))
    end
end

function statusInfo.changed()
    statusInfo.refresh()
end

function statusInfo.sample(stage)
    local set = statusInfo.stage
    if not set then
        set = newSamples(stage, statusInfo.fit)
        statusInfo.stage = set
    end

    local width, height = placeSamples(set, statusInfo.fit, nil)
    local plus = xiv.setting("statusEdges") == statusInfo.PLUS
    for _, edge in ipairs(set.edges) do
        edge:SetShown(plus)
    end

    local frame = set.frame
    local fill = statusInfo.FILLS[xiv.setting("statusFill")]
    local pad = statusInfo.STAGE_PAD
    local unit = main.holder:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * pad) / (width * unit), (stage:GetHeight() - 2 * pad) / (height * unit))
    local zoom = math.max(1, math.min(statusInfo.STAGE_ZOOM, math.floor(room)))
    local scale = zoom * unit
    frame:SetScale(scale)
    frame:SetSize(1, 1)
    frame:ClearAllPoints()
    frame:SetPoint(fill.point, stage, fill.point, fill.sign * pad / scale, -pad / scale)
    xiv.TargetBar.align(frame, fill.side)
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

xiv.onLoad(statusInfo.refresh)
xiv.onLoad(statusInfo.repaint)
xiv.Appearance.watch(statusInfo.repaint)

xiv.on("PLAYER_ENTERING_WORLD", statusInfo.refresh)
xiv.on("UI_SCALE_CHANGED", statusInfo.layout)
xiv.on("DISPLAY_SIZE_CHANGED", statusInfo.layout)
