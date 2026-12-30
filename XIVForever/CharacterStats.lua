local _, xiv = ...

local stats = {}
xiv.CharacterStats = stats

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

stats.CREAM = rgb(238, 225, 197)
stats.SOFT = rgb(160, 160, 160)
stats.BODY = rgb(117, 187, 0)
stats.MIND = rgb(193, 123, 183)
stats.BOX = { width = 374, height = 1300 }
stats.PANEL = { width = 368, height = 56, cap = 7 }
stats.GAUGE = { width = 144, height = 49, y = 3, hp = 32, power = 192, label = { x = 3, y = 17, size = 12 }, right = 140, size = 18, now = 15, most = 36,
    bar = { x = 4, y = 22, width = 136, height = 8 }, rim = { y = 22, height = 12, cap = 8 } }
stats.SECTION = { top = 60, right = 183, icon = 24, name = { x = 21, y = 13, width = 160, room = 80 }, line = { x = 6, y = 17, cut = 6 }, width = 188, wide = 370, head = 24, gap = 6 }
stats.ROW = { x = 10, width = 172, height = 24, pitch = 20, size = 12, side = 192, gap = 4 }
stats.SPLIT = 3
stats.ICONS = {
    [STAT_CATEGORY_PRIMARY_ATTRIBUTES] = "person",
    [STAT_CATEGORY_WEAPONS] = "sword",
    [STAT_CATEGORY_COMBAT] = "sword",
    [STAT_CATEGORY_DEFENSE] = "shield",
    [STAT_CATEGORY_MODIFIERS] = "spark",
    [STAT_CATEGORY_RESISTANCE] = "dots",
    [STAT_CATEGORY_GENERAL] = "star",
}
stats.POWER = { [0] = { art = "mp", label = "mp" } }
stats.OTHER = { art = "tp", label = "tp" }
stats.HEALTH = { art = "hp", label = "hp" }
stats.PLANS = {
    player = { wide = STAT_CATEGORY_PRIMARY_ATTRIBUTES, columns = { { STAT_CATEGORY_WEAPONS, STAT_CATEGORY_MODIFIERS },
        { STAT_CATEGORY_DEFENSE, STAT_CATEGORY_RESISTANCE, STAT_CATEGORY_GENERAL } } },
    pet = { wide = nil, columns = { { STAT_CATEGORY_COMBAT }, { STAT_CATEGORY_RESISTANCE, STAT_CATEGORY_GENERAL } } },
}
stats.EVENTS = { "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER_UPDATE", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER" }

stats.pages = {}

local W = xiv.Window

local function newGauge(page, x)
    local S, labels = stats.GAUGE, xiv.ParameterBar
    local frame = CreateFrame("Frame", nil, page)
    W.put(frame, page, x, S.y, S.width, S.height)

    local meter = CreateFrame("StatusBar", nil, frame)
    meter:SetStatusBarTexture(labels.WHITE)
    meter:SetStatusBarColor(0, 0, 0, 0)
    W.put(meter, frame, S.bar.x, S.bar.y, S.bar.width, S.bar.height)
    local fill = W.figure(frame, "ARTWORK", "hp")
    fill:SetPoint("TOPLEFT", meter, "TOPLEFT")
    fill:SetPoint("BOTTOMRIGHT", meter:GetStatusBarTexture(), "BOTTOMRIGHT")
    W.layoutSlices(W.figureSlices(frame, "BORDER", "gauge", S.rim.cap), frame, 0, S.rim.y, S.width, S.rim.height, 1)

    local gauge = { frame = frame, meter = meter, fill = fill, label = W.label(frame), now = W.text(frame, "RIGHT", S.size, stats.SOFT),
        most = W.text(frame, "RIGHT", S.size, stats.CREAM) }
    gauge.label:SetPoint("LEFT", frame, "TOPLEFT", S.label.x, -S.label.y)
    gauge.now:SetPoint("RIGHT", frame, "TOPLEFT", S.right, -S.now)
    gauge.most:SetPoint("RIGHT", frame, "TOPLEFT", S.right, -S.most)
    return gauge
end

local function paintGauge(gauge, look, now, most)
    local label = xiv.ParameterBar.LABELS[look.label]
    W.font(gauge.label, stats.GAUGE.label.size, xiv.labelFont("MiedingerMedium.ttf", label))
    W.ink(gauge.label, stats.SOFT)
    gauge.label:SetText(label)
    W.setFigure(gauge.fill, look.art)
    gauge.meter:SetMinMaxValues(0, most)
    gauge.meter:SetValue(now)
    gauge.now:SetFormattedText("%d", now)
    gauge.most:SetFormattedText("%d", most)
end

local function paintGauges(page)
    if not page.frame:IsVisible() or not UnitExists(page.unit) then
        return
    end
    local power = UnitPowerType(page.unit)
    paintGauge(page.hp, stats.HEALTH, UnitHealth(page.unit), UnitHealthMax(page.unit))
    paintGauge(page.power, stats.POWER[power] or stats.OTHER, UnitPower(page.unit), UnitPowerMax(page.unit))
end

function stats.newHeading(parent)
    local S = stats.SECTION
    local heading = { icon = W.figure(parent, "ARTWORK", "person"), name = W.text(parent, "LEFT", stats.ROW.size, stats.SOFT), line = W.line(parent, "BORDER") }
    heading.icon:SetSize(S.icon, S.icon)
    return heading
end

function stats.placeHeading(heading, parent, icon, name, x, y, width)
    local S = stats.SECTION
    W.setFigure(heading.icon, icon)
    W.put(heading.icon, parent, x, y, S.icon, S.icon)
    heading.name:SetText(name)
    heading.name:SetWidth(math.max(S.name.width, width - S.name.room))
    heading.name:ClearAllPoints()
    heading.name:SetPoint("LEFT", parent, "TOPLEFT", x + S.name.x, -(y + S.name.y))
    W.layoutLine(heading.line, parent, x + S.line.x, y + S.line.y, width - S.line.cut, 1)
end

local function showSection(section, shown)
    section.icon:SetShown(shown)
    section.name:SetShown(shown)
    W.showSlices(section.line, shown)
end

local function placeSection(page, group, x, y, width)
    local section = page.sections[group.name] or stats.newHeading(page.frame)
    page.sections[group.name] = section
    showSection(section, true)
    stats.placeHeading(section, page.frame, stats.ICONS[group.name], group.name, x, y, width)
end

local function dressRow(page, row)
    local R = stats.ROW
    page.dressed[row] = true
    row.Background:SetAlpha(0)
    if row.Icon then
        row.Icon:SetAlpha(0)
    end
    W.font(row.Label, R.size)
    W.font(row.Value, R.size)
    for _, text in ipairs({ row.Label, row.Value }) do
        text:SetShadowColor(0, 0, 0, 0.85)
        text:SetShadowOffset(1, -1)
        text:SetWordWrap(false)
        text:ClearAllPoints()
    end
    row.Label:SetJustifyH("LEFT")
    row.Label:SetPoint("LEFT", row, "LEFT")
    row.Label:SetPoint("RIGHT", row.Value, "LEFT", -R.gap, 0)
    row.Value:SetPoint("RIGHT", row, "RIGHT")
end

local function plain(label)
    local tail = string.match(STAT_FORMAT, "%%s(.*)$")
    if tail ~= "" and string.sub(label, -#tail) == tail then
        return string.sub(label, 1, -#tail - 1)
    end
    return label
end

local function placeRow(page, row, x, y, color)
    local R = stats.ROW
    if not page.dressed[row] then
        dressRow(page, row)
    end
    row:SetAlpha(1)
    W.put(row, page.frame, x + R.x, y, R.width, R.height)
    row.Label:SetText(plain(row.Label:GetText()))
    W.ink(row.Label, color)
    W.ink(row.Value, stats.CREAM)
end

local function hideRow(row)
    row:SetAlpha(0)
end

local function newLevelRow(page)
    local row = CreateFrame("Button", nil, page.frame)
    row.Background = row:CreateTexture()
    row.Label = row:CreateFontString()
    row.Value = row:CreateFontString()
    dressRow(page, row)
    row.Label:SetText(STAT_AVERAGE_ITEM_LEVEL)
    row:SetScript("OnEnter", function()
        xiv.CharacterGear.explainLevel(row)
    end)
    row:SetScript("OnLeave", GameTooltip_Hide)
    return row
end

local function addLevel(page, group)
    local shown = page.unit == "player" and xiv.setting("characterScore") ~= "level"
    if shown then
        page.level = page.level or newLevelRow(page)
        table.insert(group.rows, 1, { frame = page.level, stat = STAT_AVERAGE_ITEM_LEVEL })
    end
    if page.level then
        page.level:SetShown(shown)
    end
end

function stats.paintLevel(level)
    local row = stats.pages.player.level
    if row then
        row.Value:SetText(level)
    end
end

local function gather(box)
    local groups, rows = {}, {}
    for _, row in box:EnumerateFrames() do
        rows[#rows + 1] = row
    end
    table.sort(rows, function(a, b)
        return box:FindFrameElementDataIndex(a) < box:FindFrameElementDataIndex(b)
    end)

    local group = nil
    for _, row in ipairs(rows) do
        local data = row:GetElementData()
        if data.isHeader then
            group = { name = data.name, rows = {} }
            groups[data.name] = group
            hideRow(row)
        else
            group.rows[#group.rows + 1] = { frame = row, stat = data.name }
        end
    end
    return groups
end

local function liftGauges(page, group)
    local S, rest = stats.GAUGE, {}
    local spots = { HEALTH = S.hp, POWER = S.power }
    page.gauged = {}
    for _, row in ipairs(group.rows) do
        local x = spots[row.stat]
        if x then
            hideRow(row.frame)
            W.put(row.frame, page.frame, x, S.y, S.width, S.height)
            page.gauged[row.stat] = row.frame
            page.rows[#page.rows + 1] = row.frame
        else
            rest[#rest + 1] = row
        end
    end
    group.rows = rest
    page.power.frame:SetShown(page.gauged.POWER ~= nil)
end

local function placeRows(page, group, x, y, from, to, color)
    for index = from, math.min(to, #group.rows) do
        placeRow(page, group.rows[index].frame, x, y + stats.SECTION.head - stats.ROW.height + (index - from + 1) * stats.ROW.pitch, color)
        page.rows[#page.rows + 1] = group.rows[index].frame
    end
end

local function height(count)
    return stats.SECTION.head + count * stats.ROW.pitch + stats.SECTION.gap
end

local function placeWide(page, group)
    local S = stats.SECTION
    placeSection(page, group, 0, S.top, S.wide)
    placeRows(page, group, 0, S.top, 1, stats.SPLIT, stats.BODY)
    placeRows(page, group, stats.ROW.side - stats.ROW.x, S.top, stats.SPLIT + 1, #group.rows, stats.MIND)
    return S.top + height(math.min(stats.SPLIT, #group.rows))
end

local function placeColumns(page, groups, columns, top)
    local S = stats.SECTION
    local bottoms = { top, top }
    for index = 1, math.max(#columns[1], #columns[2]) do
        if columns[1][index] and columns[2][index] then
            local y = math.max(bottoms[1], bottoms[2])
            bottoms[1], bottoms[2] = y, y
        end
        for side = 1, 2 do
            local group = groups[columns[side][index]]
            if group and #group.rows > 0 then
                local x = side == 2 and S.right or 0
                placeSection(page, group, x, bottoms[side], S.width)
                placeRows(page, group, x, bottoms[side], 1, #group.rows, stats.CREAM)
                bottoms[side] = bottoms[side] + height(#group.rows)
            end
        end
    end
end

local function arrange(page)
    local groups = gather(page.pane.ScrollBox)
    if not groups[STAT_CATEGORY_GENERAL] then
        return
    end

    page.rows = {}
    for _, section in pairs(page.sections) do
        showSection(section, false)
    end
    liftGauges(page, groups[STAT_CATEGORY_GENERAL])
    addLevel(page, groups[STAT_CATEGORY_GENERAL])
    local top = stats.SECTION.top
    if page.plan.wide then
        top = placeWide(page, groups[page.plan.wide])
    end
    placeColumns(page, groups, page.plan.columns, top)
    paintGauges(page)
    if page.frame:IsVisible() then
        page.relay(page.rows, {}, {})
    end
end

function stats.dress(pane, unit, host, relay)
    local B, P = stats.BOX, stats.PANEL
    for _, region in ipairs({ pane:GetRegions() }) do
        region:SetAlpha(0)
    end
    pane:ClearAllPoints()
    pane:SetPoint("TOPLEFT", host, "TOPLEFT")
    pane:SetSize(B.width, B.height)
    pane.ScrollBox:ClearAllPoints()
    pane.ScrollBox:SetAllPoints(pane)
    pane.ScrollBox:EnableMouseWheel(false)
    pane.ScrollBar:SetAlpha(0)
    pane.ScrollBar:EnableMouse(false)

    local frame = CreateFrame("Frame", nil, pane)
    frame:SetAllPoints(host)
    local page = { pane = pane, unit = unit, frame = frame, plan = stats.PLANS[unit], sections = {}, dressed = {}, rows = {}, gauged = {}, relay = relay }
    W.layoutInset(W.figureNine(frame, "BACKGROUND", "panel", P.cap), frame, 0, 0, P.width, P.height, 1)
    page.hp = newGauge(frame, stats.GAUGE.hp)
    page.power = newGauge(frame, stats.GAUGE.power)
    stats.pages[unit] = page

    pane.ScrollBox:RegisterCallback(ScrollBoxListMixin.Event.OnUpdate, function()
        arrange(page)
    end, page)
    frame:SetScript("OnShow", function()
        paintGauges(page)
        relay(page.rows, {}, {})
    end)
    return page
end

local function onGauge(_, unit)
    local page = stats.pages[unit]
    if page then
        paintGauges(page)
    end
end

function stats.watch()
    for _, event in ipairs(stats.EVENTS) do
        xiv.on(event, onGauge)
    end
end
