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
statusInfo.COLOR_KEYS = {
    weapon = "statusColorWeapon",
    consumable = "statusColorConsumable",
    world = "statusColorWorld",
    other = "statusColorOther",
}
statusInfo.PLUS = "plus"
statusInfo.OTHER = "other"
statusInfo.WEAPON = "weapon"
statusInfo.BUFFS = "buffs"
statusInfo.DEBUFFS = "debuffs"
statusInfo.DISPEL_DEBUFFS = "debuffs+"
statusInfo.ENCHANT_INDEX = 20
statusInfo.DEBUFF_INDEX = 30
statusInfo.NO_DISPEL = "None"
statusInfo.DISPEL_IDS = { { "None", 0 }, { "Magic", 1 }, { "Curse", 2 }, { "Disease", 3 }, { "Poison", 4 }, { "None", 5 } }
statusInfo.enchantEdges = {}
statusInfo.sampleEdges = {}
statusInfo.paints = {}
statusInfo.dispelEdges = {}
statusInfo.standIns = {}
statusInfo.fit = xiv.TargetBar.newFit()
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

local function initBuff(slot)
    xiv.TargetBar.initStatus(slot, "buff", statusInfo.TIMER_LOOK, statusInfo.fit)
    slot:SetCancelAuraButtons(statusInfo.CANCEL)
    slot:SetTooltipAnchorPoint(statusInfo.TOOLTIP)
end

local function initDebuff(slot)
    xiv.TargetBar.initStatus(slot, "debuff", statusInfo.TIMER_LOOK, statusInfo.fit)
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

local function initCategory(key)
    local resolve = categoryOf(key)
    return function(slot)
        initBuff(slot)
        local edge = xiv.TargetBar.addEdge(slot, "buff")
        paint(edge, resolve)
        edge:Show()
    end
end

local function initEnchant(slot)
    initBuff(slot)
    local edge = xiv.TargetBar.addEdge(slot, "buff")
    paint(edge, categoryOf(statusInfo.WEAPON))
    edge:SetShown(xiv.setting("statusEdges") == statusInfo.PLUS)
    statusInfo.enchantEdges[#statusInfo.enchantEdges + 1] = edge
end

statusInfo.dispelOptions = { style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset, showWhenHarmful = true,
    showWithoutDispelType = true, customDispelColorCurve = statusInfo.dispelCurve }

local function initDispelDebuff(slot)
    initDebuff(slot)
    local edge = xiv.TargetBar.addEdge(slot, "debuff")
    slot:AddDispelTypeTexture(edge, statusInfo.dispelOptions)
    statusInfo.dispelEdges[#statusInfo.dispelEdges + 1] = { slot = slot, edge = edge }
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

local function debuffLine()
    return xiv.TargetBar.SLOT.line + xiv.TargetBar.CLEANSE_BOX.h
end

local function fittedLine(below)
    local fit = statusInfo.fit
    local line = xiv.TargetBar.snap(fit, xiv.setting("statusLine"))
    if below then
        return line + fit.cleanse
    end
    return line
end

local function groupLayout(index, below)
    local line = fittedLine(below)
    return { elementSpacing = xiv.TargetBar.snap(statusInfo.fit, xiv.setting("statusGap")), lineSpacing = line,
        groupLineSpacing = line, layoutIndex = index, forceNewLine = below }
end

local function pitch()
    local fit = statusInfo.fit
    return fit.w + xiv.TargetBar.snap(fit, xiv.setting("statusGap"))
end

local function lineSize()
    return xiv.setting("statusPerRow") * pitch()
end

local function newStatuses(parent)
    local auras = CreateFrame("AuraContainer", "XIVForeverPlayerStatuses", parent, "CustomAuraContainerTemplate")
    auras:SetSize(1, 1)
    auras:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    auras:SetFlowLayoutAnchorPoint("TOPRIGHT")
    auras:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Left, AnchorUtil.FlowDirection.Down)
    auras:SetFlowLayoutMaximumLineSize(lineSize())
    auras:SetUnit("player")
    auras:AddAuraGroup(statusInfo.BUFFS, statusInfo.HELPFUL, { maxFrameCount = statusInfo.MAX_BUFFS,
        initializeFrame = initBuff, layout = groupLayout(1, false) })
    local maps, all = spellMaps()
    local order = xiv.BUFF_CATEGORIES.order
    for i, key in ipairs(order) do
        auras:AddAuraGroup(key, statusInfo.HELPFUL, { maxFrameCount = statusInfo.MAX_BUFFS,
            initializeFrame = initCategory(key), layout = groupLayout(i, false),
            candidateFilters = { includeSpellIDs = maps[key] } })
    end
    auras:AddAuraGroup(statusInfo.OTHER, statusInfo.HELPFUL, { maxFrameCount = statusInfo.MAX_BUFFS,
        initializeFrame = initCategory(statusInfo.OTHER), layout = groupLayout(#order + 1, false),
        candidateFilters = { excludeSpellIDs = all } })
    for _, name in ipairs(statusInfo.ENCHANTS) do
        auras:AddItemEnchantment(AuraContainerItemEnchantmentSlot[name], { initializeFrame = initEnchant })
    end
    auras:SetItemEnchantmentLayout(groupLayout(statusInfo.ENCHANT_INDEX, false))
    auras:AddAuraGroup(statusInfo.DEBUFFS, statusInfo.HARMFUL, { maxFrameCount = statusInfo.MAX_DEBUFFS,
        initializeFrame = initDebuff, layout = groupLayout(statusInfo.DEBUFF_INDEX, true) })
    auras:AddAuraGroup(statusInfo.DISPEL_DEBUFFS, statusInfo.HARMFUL, { maxFrameCount = statusInfo.MAX_DEBUFFS,
        initializeFrame = initDispelDebuff, layout = groupLayout(statusInfo.DEBUFF_INDEX, true) })
    auras:SetEnabled(false)
    return auras
end

local function placeSamples(set)
    local fit = statusInfo.fit
    local fill = statusInfo.FILLS[xiv.setting("statusFill")]
    local perRow, step = xiv.setting("statusPerRow"), pitch()
    local expiring = xiv.setting("statusExpiring")

    local column, y, kind, widest = 0, 0, "buff", 0
    for _, sample in ipairs(set.slots) do
        if sample.kind ~= kind then
            kind, column = sample.kind, 0
            y = y + fit.h + fittedLine(true)
        elseif column == perRow then
            column = 0
            y = y + fit.h + fittedLine(kind == "debuff")
        end
        sample.slot:ClearAllPoints()
        sample.slot:SetPoint(fill.point, set.frame, fill.point, fill.sign * column * step, -y)
        column = column + 1
        widest = math.max(widest, column)

        local c = sample.expiring and expiring and xiv.TargetBar.EXPIRING_COLOR or statusInfo.TIMER_LOOK.core
        sample.timer:SetTextColor(c[1], c[2], c[3])
    end
    return widest * step, y + fit.h + fittedLine(false)
end

local function newSamples(parent)
    local set = { frame = CreateFrame("Frame", nil, parent), slots = {}, edges = {} }
    for i, sample in ipairs(statusInfo.SAMPLES) do
        local slot = CreateFrame("Frame", nil, set.frame)
        local icon, timer, count, cleanse = xiv.TargetBar.dressStatus(slot, sample.kind, statusInfo.TIMER_LOOK,
            statusInfo.fit)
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
local holder = CreateFrame("Frame", "XIVForeverStatusInfo", UIParent)
xiv.Layout.add("status", holder)
holder:SetFrameStrata("LOW")
holder:SetSize(1, 2 * S.h + S.line + debuffLine())
holder:EnableMouse(false)
holder:Hide()
statusInfo.holder = holder

local live = CreateFrame("Frame", nil, holder)
live:SetAllPoints(holder)
statusInfo.live = live
statusInfo.statuses = newStatuses(live)
statusInfo.samples = newSamples(holder)
statusInfo.samples.frame:SetAllPoints(holder)
statusInfo.samples.frame:Hide()
placeSamples(statusInfo.samples)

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

local function sortStatuses(auras, order)
    local method = AuraContainerSortMethod[statusInfo.SORTS[xiv.setting("statusSort")]]
    local normal = AuraContainerSortDirection.Normal
    auras:SetAuraGroupSortMethod(statusInfo.BUFFS, method, normal)
    for _, key in ipairs(order) do
        auras:SetAuraGroupSortMethod(key, method, normal)
    end
    auras:SetAuraGroupSortMethod(statusInfo.OTHER, method, normal)
    auras:SetAuraGroupSortMethod(statusInfo.DEBUFFS, method, normal)
    auras:SetAuraGroupSortMethod(statusInfo.DISPEL_DEBUFFS, method, normal)
end

local function fitStatuses()
    local auras = statusInfo.statuses
    local fill = statusInfo.FILLS[xiv.setting("statusFill")]
    auras:ClearAllPoints()
    auras:SetPoint(fill.point, live, fill.point, 0, 0)
    auras:SetFlowLayoutAnchorPoint(fill.point)
    auras:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection[fill.grow], AnchorUtil.FlowDirection.Down)
    auras:SetFlowLayoutMaximumLineSize(lineSize())

    auras:SetAuraGroupLayout(statusInfo.BUFFS, groupLayout(1, false))
    local order = xiv.BUFF_CATEGORIES.order
    for i, key in ipairs(order) do
        auras:SetAuraGroupLayout(key, groupLayout(i, false))
    end
    auras:SetAuraGroupLayout(statusInfo.OTHER, groupLayout(#order + 1, false))
    auras:SetItemEnchantmentLayout(groupLayout(statusInfo.ENCHANT_INDEX, false))
    auras:SetAuraGroupLayout(statusInfo.DEBUFFS, groupLayout(statusInfo.DEBUFF_INDEX, true))
    auras:SetAuraGroupLayout(statusInfo.DISPEL_DEBUFFS, groupLayout(statusInfo.DEBUFF_INDEX, true))
    sortStatuses(auras, order)

    placeSamples(statusInfo.samples)
    if statusInfo.stage then
        placeSamples(statusInfo.stage)
    end
    xiv.TargetBar.restyleStatuses()
end

function statusInfo.layout()
    if InCombatLockdown() then
        statusInfo.layoutPending = true
        return
    end
    statusInfo.layoutPending = false
    local k = xiv.Layout.scale("status")
    holder:SetScale(k)
    xiv.TargetBar.fitTo(statusInfo.fit, holder)
    holder:SetWidth(lineSize())
    xiv.Layout.anchor(holder, "status", k)
    xiv.TargetBar.align(holder, "RIGHT")
    holder:SetAlpha(1 - xiv.setting("statusAlpha") / 100)
    fitStatuses()
end

local function showEdges(plus)
    local auras = statusInfo.statuses
    auras:SetAuraGroupEnabled(statusInfo.BUFFS, not plus)
    for _, key in ipairs(xiv.BUFF_CATEGORIES.order) do
        auras:SetAuraGroupEnabled(key, plus)
    end
    auras:SetAuraGroupEnabled(statusInfo.OTHER, plus)
    auras:SetAuraGroupEnabled(statusInfo.DEBUFFS, not plus)
    auras:SetAuraGroupEnabled(statusInfo.DISPEL_DEBUFFS, plus)
    for _, edge in ipairs(statusInfo.enchantEdges) do
        edge:SetShown(plus)
    end
    for _, edge in ipairs(statusInfo.sampleEdges) do
        edge:SetShown(plus)
    end
end

local function showSamples(on)
    statusInfo.samples.frame:SetShown(on)
    live:SetAlpha(on and 0 or 1)
end

function statusInfo.refresh()
    local on = statusInfo.shows()
    local daylight = daylightBuffs()
    statusInfo.on = on
    holdDaylight(on and daylight)
    statusInfo.veilGame(on and not daylight)
    statusInfo.statuses:SetEnabled(on)
    showEdges(xiv.setting("statusEdges") == statusInfo.PLUS)
    statusInfo.layout()
    showSamples(on and statusInfo.previewUntil > GetTime())
    holder:SetShown(on)
end

function statusInfo.changed()
    statusInfo.refresh()
end

function statusInfo.sample(stage)
    local set = statusInfo.stage
    if not set then
        set = newSamples(stage)
        statusInfo.stage = set
    end

    local width, height = placeSamples(set)
    local plus = xiv.setting("statusEdges") == statusInfo.PLUS
    for _, edge in ipairs(set.edges) do
        edge:SetShown(plus)
    end

    local frame = set.frame
    local fill = statusInfo.FILLS[xiv.setting("statusFill")]
    local pad = statusInfo.STAGE_PAD
    local unit = holder:GetEffectiveScale() / stage:GetEffectiveScale()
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
