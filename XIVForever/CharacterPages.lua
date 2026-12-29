local _, xiv = ...

local pages = {}
xiv.CharacterPages = pages

pages.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
pages.BODY = { 204 / 255, 204 / 255, 204 / 255 }
pages.SOFT = { 160 / 255, 160 / 255, 160 / 255 }
pages.WAR = { 240 / 255, 110 / 255, 90 / 255 }
pages.LIST = { x = -10, y = -4, width = 372, height = 534, wide = 716 }
pages.BAR = { x = 362, wide = 700, width = 8, y = 4, height = 522 }
pages.HEAD = { out = 2.75, height = 28, cap = 10, disc = 24, x = -2, name = 24, size = 14, color = { 216 / 255, 216 / 255, 216 / 255 }, lit = 1.25 }
pages.SUB = { disc = 20, x = 0, name = 24, size = 14 }
pages.GAP = 6
pages.BAND = { lit = 214 / 255, chosen = 0.45 }
pages.REPUTATION = { name = { x = 6, y = 9, size = 14 }, rank = 108, value = 6, size = 12, gauge = { x = 4, y = 18 } }
pages.SKILL = { icon = { x = 2, y = 1, size = 28 }, number = { x = 68, y = 15, size = 23 }, name = { x = 74, y = 9, size = 12 }, value = 6, size = 12, gauge = { x = 74, y = 19 }, plain = 38 }
pages.CURRENCY = { icon = { x = 2, y = 1, size = 20 }, name = { x = 30, size = 14 }, count = 24, check = { x = 2, width = 20, height = 16 } }
pages.STATISTIC = { name = { x = 8, size = 12 }, value = 8 }
pages.NONE = "--"
pages.COINS = { Gold = 10000, Silver = 100, Copper = 1 }
pages.SKILL_SPELLS = {
    [40] = 2842, [43] = 201, [44] = 196, [45] = 264, [46] = 266, [54] = 198, [55] = 202, [95] = 204, [98] = 668, [109] = 669, [111] = 672, [113] = 671,
    [115] = 670, [118] = 674, [129] = 3273, [136] = 227, [137] = 813, [160] = 199, [162] = 203, [164] = 2018, [165] = 2108, [171] = 2259, [172] = 197,
    [173] = 1180, [176] = 2567, [182] = 2366, [185] = 2550, [186] = 2575, [197] = 3908, [202] = 4036, [226] = 5011, [228] = 5009, [229] = 200, [293] = 750,
    [313] = 7340, [315] = 7341, [333] = 7411, [356] = 7620, [393] = 8613, [413] = 8737, [414] = 9077, [415] = 9078, [433] = 9116, [473] = 15590, [633] = 1804,
    [673] = 17737, [762] = 458, [3014] = 768,
}

pages.list = {}

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot
local details = xiv.CharacterDetails
local rows = {}

local function hideRegions(frame)
    for _, region in ipairs({ frame:GetRegions() }) do
        region:SetAlpha(0)
    end
end

local function text(row, justify, spec, x, color, path)
    local label = W.text(row, justify, spec.size, color, path)
    if spec.y then
        label:SetPoint(justify, row, justify == "LEFT" and "TOPLEFT" or "TOPRIGHT", x, -spec.y)
    else
        label:SetPoint(justify, row, justify, x, 0)
    end
    return label
end

local function limit(label, right)
    label:SetPoint("RIGHT", right, "LEFT", -pages.GAP, 0)
end

local function paintHead(row)
    local H, art = pages.HEAD, rows[row]
    local light = art.lit and H.lit or 1
    W.tintSlices(art.bar, light, light, light)
end

local function dressHead(row)
    local H = pages.HEAD
    hideRegions(row)
    local art = { lit = false, bar = W.figureSlices(row, "BACKGROUND", "fold", H.cap), disc = W.figure(row, "ARTWORK", "open"), name = W.text(row, "LEFT", H.size, H.color) }
    art.disc:SetSize(H.disc, H.disc)
    art.disc:SetPoint("LEFT", row, "LEFT", H.x, 0)
    art.name:SetPoint("LEFT", row, "LEFT", H.name, 0)
    rows[row] = art
    G.watchLit(row, art, paintHead)
end

local function refreshHead(row, folded)
    local H, art = pages.HEAD, rows[row]
    W.layoutSlices(art.bar, row, -H.out, (row:GetHeight() - H.height) / 2, row:GetWidth() + 2 * H.out, H.height, 1)
    W.setFigure(art.disc, folded and "closed" or "open")
    art.name:SetText(row.elementData.name)
    paintHead(row)
end

local function paintBand(row)
    local art = rows[row]
    local chosen = row.IsSelected ~= nil and row:IsSelected()
    W.showBand(art.band, art.lit or chosen)
    for _, part in pairs(art.band) do
        part:SetAlpha(art.lit and pages.BAND.lit or pages.BAND.chosen)
    end
end

local function hideContent(content)
    for _, region in ipairs({ content:GetRegions() }) do
        region:SetAlpha(0)
        region:Hide()
    end
    for _, texture in ipairs(content.BackgroundHighlight.TextureRegions) do
        texture:Hide()
    end
    for _, name in ipairs({ "ReputationBar", "SkillsBar" }) do
        if content[name] then
            content[name]:SetAlpha(0)
        end
    end
end

local function placeToggle(row, art)
    local U, toggle = pages.SUB, row.ToggleCollapseButton
    toggle:ClearAllPoints()
    if row:IsMouseEnabled() then
        toggle:SetPoint("LEFT", row, "LEFT", U.x, 0)
        toggle:SetSize(U.disc, U.disc)
    else
        toggle:SetAllPoints(row)
    end
    if art.twin then
        G.keepFromCursor(toggle)
    end
end

local function dressRow(page, row)
    local art = { lit = false, band = W.band(row, 1, W.GOLD_BAND) }
    rows[row] = art
    if row.Content then
        hideContent(row.Content)
    else
        hideRegions(row)
    end
    G.watchLit(row, art, paintBand)

    local toggle, U = row.ToggleCollapseButton, pages.SUB
    if toggle then
        art.twin = page.twin
        art.disc = W.figure(row, "ARTWORK", "open")
        art.disc:SetSize(U.disc, U.disc)
        art.disc:SetPoint("LEFT", row, "LEFT", U.x, 0)
        art.name = W.text(row, "LEFT", U.size, pages.CREAM)
        art.name:SetPoint("LEFT", row, "LEFT", U.name, 0)
        G.quiet(toggle)
        for _, script in ipairs({ "OnEnter", "OnLeave" }) do
            toggle:HookScript(script, function()
                art.lit = script == "OnEnter"
                paintBand(row)
            end)
        end
    end
    page.dress(row, art)
end

local function refreshRow(page, row, folded)
    local art = rows[row]
    W.layoutBand(art.band, row, 0, 0, row:GetWidth(), row:GetHeight())
    if art.disc then
        W.setFigure(art.disc, folded and "closed" or "open")
        placeToggle(row, art)
    end
    art.name:SetText(row.elementData.name)
    page.paint(row, art)
    paintBand(row)
end

local function dressReputation(row, art)
    local R = pages.REPUTATION
    art.name = art.name or text(row, "LEFT", R.name, R.name.x, pages.CREAM)
    local line = { size = R.size, y = row.ToggleCollapseButton and row:GetHeight() / 2 or R.name.y }
    art.rank = text(row, "RIGHT", line, -R.rank, pages.BODY)
    art.value = text(row, "RIGHT", line, -R.value, pages.CREAM)
    limit(art.name, art.rank)
    if not row.ToggleCollapseButton then
        art.gauge = details.newPill(row)
    end
end

local function paintReputation(row, art)
    local place, data, bar = pages.REPUTATION.gauge, row.elementData, row.Content.ReputationBar
    local rated = not data.isHeader or data.isHeaderWithRep
    art.rank:SetText(rated and bar.reputationStandingText or "")
    art.value:SetText(rated and details.bare(bar.barProgressText or "") or "")
    W.ink(art.name, data.atWarWith and pages.WAR or pages.CREAM)
    if art.gauge then
        details.paintPill(art.gauge, row, place.x, place.y, row:GetWidth() - 2 * place.x, bar.fillPercent, bar.Fill:GetVertexColor())
    end
end

local function readReputation(view)
    local bar = view.pane.StandingBar
    return { left = bar.reputationStandingText, right = details.bare(bar.barProgressText or "") }
end

local function skillIcon(skill)
    local spell = pages.SKILL_SPELLS[skill]
    return spell and C_Spell.GetSpellTexture(spell) or nil
end

local function skillRoom(data, whole)
    if issecretvalue(data.modifier) then
        return whole
    end
    local most = "/" .. data.maxRank
    return data.modifier == 0 and most or GREEN_FONT_COLOR:WrapTextInColorCode("+" .. data.modifier) .. " " .. most
end

local function dressSkill(row, art)
    local K = pages.SKILL
    if art.name then
        return
    end
    art.picture = row:CreateTexture(nil, "BORDER")
    art.icon = S.newRowIcon(row, art.picture)
    art.number = text(row, "RIGHT", K.number, 0, pages.CREAM, W.FONT_TITLE)
    art.number:ClearAllPoints()
    art.number:SetPoint("RIGHT", row, "TOPLEFT", K.number.x, -K.number.y)
    art.name = text(row, "LEFT", K.name, K.name.x, pages.BODY)
    art.value = text(row, "RIGHT", { size = K.size, y = K.name.y }, -K.value, pages.SOFT)
    art.gauge = details.newLevel(row)
end

local function paintSkill(row, art)
    local K, data = pages.SKILL, row.elementData
    if not art.gauge then
        return
    end
    S.placeRowIcon(art.icon, row, K.icon.y, K.icon.size, K.icon.x)
    S.paintRowIcon(art.icon, skillIcon(data.skillID))
    local ranked = data.maxRank > 1
    art.name:SetPoint("LEFT", row, "TOPLEFT", ranked and K.name.x or K.plain, -(ranked and K.name.y or K.number.y))
    art.number:SetText(ranked and data.rank or "")
    art.value:SetText(ranked and skillRoom(data, row.Content.SkillsBar.barProgressText) or "")
    details.showLevel(art.gauge, ranked)
    if not ranked then
        return
    end
    details.paintLevel(art.gauge, row, K.gauge.x, K.gauge.y, row:GetWidth() - K.gauge.x - K.value, row.Content.SkillsBar.fillPercent)
end

local function readSkill(view)
    local info, value = view.pane:GetSelectedSkillInfo(), view.pane.RankBar.barProgressText
    if not info then
        return {}
    end
    if not issecretvalue(value) then
        value = string.gsub(value or "", " / ", "/")
    end
    return { icon = skillIcon(info.skillID), right = value }
end

local function dressCurrency(row, art)
    local C = pages.CURRENCY
    if art.name then
        return
    end
    art.picture = row:CreateTexture(nil, "BORDER")
    art.icon = S.newRowIcon(row, art.picture)
    art.name = text(row, "LEFT", C.name, C.name.x, pages.CREAM)
    art.count = text(row, "RIGHT", C.name, -C.count, pages.CREAM)
    limit(art.name, art.count)
    art.check = W.figure(row, "ARTWORK", "check")
    art.check:SetSize(C.check.width, C.check.height)
    art.check:SetPoint("RIGHT", row, "RIGHT", -C.check.x, 0)
end

local function paintCurrency(row, art)
    local C, data = pages.CURRENCY, row.elementData
    if not art.icon then
        return
    end
    local color = data.quantity > 0 and pages.CREAM or pages.SOFT
    S.placeRowIcon(art.icon, row, C.icon.y, C.icon.size, C.icon.x)
    S.paintRowIcon(art.icon, data.iconFileID)
    W.ink(art.name, color)
    W.ink(art.count, color)
    art.count:SetText(BreakUpLargeNumbers(data.quantity))
    art.check:SetShown(data.isShowInBackpack)
end

local function readCurrency(view)
    local info = view.pane:GetSelectedCurrencyInfo()
    if not info then
        return {}
    end
    return { icon = info.iconFileID, count = BreakUpLargeNumbers(info.quantity) }
end

local function dressStatistic(row, art)
    local T = pages.STATISTIC
    if art.name then
        return
    end
    art.name = text(row, "LEFT", T.name, T.name.x, pages.BODY)
    art.value = text(row, "RIGHT", T.name, -T.value, pages.CREAM)
    limit(art.name, art.value)
end

local function copperIn(counted)
    local copper = 0
    for amount, coin in string.gmatch(counted, "([^|]*)|T[^|]-UI%-(%a+)Icon[^|]*|t") do
        local digits = string.gsub(amount, "%D", "")
        copper = copper + tonumber(digits) * pages.COINS[coin]
    end
    return copper
end

local function statistic(id)
    local counted = GetStatistic(id)
    if issecretvalue(counted) then
        return counted
    end

    local number = tonumber(counted)
    if number then
        return number > 0 and BreakUpLargeNumbers(number) or pages.NONE
    end

    local copper = copperIn(counted)
    return copper > 0 and xiv.Money.text(copper) or counted
end

local function paintStatistic(row, art)
    if art.value then
        art.value:SetText(statistic(row.elementData.statID))
    end
end

local function foldedData(row)
    return row.elementData.isCollapsed
end

local function foldedToken(row)
    return not row.elementData.isHeaderExpanded
end

local function foldedTree(row)
    return row.treeNode:IsCollapsed()
end

pages.PLANS = {
    { addon = "Blizzard_UIPanels_Game", frame = "ReputationFrame", pane = "ReputationDetailFrame", gauge = "pill", dress = dressReputation, paint = paintReputation,
        read = readReputation, folded = foldedData, twin = false, boxes = { "AtWarCheckbox", "MakeInactiveCheckbox", "WatchFactionCheckbox" }, button = "ViewRenownButton" },
    { addon = "Blizzard_UIPanels_Game", frame = "SkillsFrame", pane = "SkillDetailFrame", gauge = "level", dress = dressSkill, paint = paintSkill,
        read = readSkill, folded = foldedData, twin = true, boxes = {}, button = nil },
    { addon = "Blizzard_TokenUI", frame = "TokenFrame", pane = "DetailFrame", gauge = "pill", dress = dressCurrency, paint = paintCurrency,
        read = readCurrency, folded = foldedToken, twin = false, boxes = { "InactiveCheckbox", "BackpackCheckbox" }, button = "CurrencyTransferToggleButton" },
    { addon = "Blizzard_Statistics", frame = "StatisticsFrame", pane = nil, gauge = nil, dress = dressStatistic, paint = paintStatistic,
        read = nil, folded = foldedTree, twin = true, boxes = {}, button = nil },
}

local function steer(page)
    if not InputUtil.IsGamepadUIEnabled() or InCombatLockdown() then
        return
    end
    local D, targets, chosen = SMART_NAV_INPUT_DIRECTION, page.view and details.targets(page.view) or {}, nil
    for _, row in page.frame.ScrollBox:EnumerateFrames() do
        G.steerCursor(row, D.LEFT, true)
        G.steerCursor(row, D.RIGHT, targets[1] or true)
        if row.IsSelected and row:IsSelected() then
            chosen = row
        end
    end
    for index, button in ipairs(targets) do
        G.steerCursor(button, D.UP, targets[index - 1] or true)
        G.steerCursor(button, D.DOWN, targets[index + 1] or true)
        G.steerCursor(button, D.RIGHT, true)
        G.steerCursor(button, D.LEFT, chosen)
    end
end

local function arrange(page)
    for _, row in page.frame.ScrollBox:EnumerateFrames() do
        if row.StateIcon then
            if not rows[row] then
                dressHead(row)
            end
            refreshHead(row, page.plan.folded(row))
        else
            if not rows[row] then
                dressRow(page.plan, row)
            end
            refreshRow(page.plan, row, row.ToggleCollapseButton ~= nil and page.plan.folded(row))
        end
    end
    steer(page)
end

local function follow(page)
    for _, row in page.frame.ScrollBox:EnumerateFrames() do
        if rows[row] and rows[row].band then
            paintBand(row)
        end
    end
    steer(page)
end

local function dressPage(plan, left, right)
    local L, B = pages.LIST, pages.BAR
    local frame = _G[plan.frame]
    local page = { plan = plan, frame = frame, view = nil }
    pages.list[#pages.list + 1] = page

    local box, bar = frame.ScrollBox, frame.ScrollBar
    for _, child in ipairs({ box:GetChildren() }) do
        if child ~= box.ScrollTarget then
            child:SetAlpha(0)
        end
    end
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", left, "TOPLEFT", L.x, -L.y)
    box:SetSize(plan.pane and L.width or L.wide, L.height)
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", left, "TOPLEFT", plan.pane and B.x or B.wide, -B.y)
    bar:SetSize(B.width, B.height)
    G.dressScroll(bar)

    box:RegisterCallback(ScrollBoxListMixin.Event.OnUpdate, function()
        arrange(page)
    end, page)
    if plan.pane then
        page.view = details.dress(frame[plan.pane], right, plan, function()
            if page.view then
                follow(page)
            end
        end)
    end
end

function pages.dress(left, right)
    for _, plan in ipairs(pages.PLANS) do
        EventUtil.ContinueOnAddOnLoaded(plan.addon, function()
            dressPage(plan, left, right)
        end)
    end
    xiv.CharacterRank.dress(left, right)
end
