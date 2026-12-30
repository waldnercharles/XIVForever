local _, xiv = ...

local tr = xiv.text

local lists = {}
xiv.CharacterLists = lists

lists.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
lists.WIDTH = 368
lists.SET = { top = 32, height = 28, pitch = 28, spare = 480,
    mark = { x = 0, width = 25, height = 28 }, lost = { x = -1, y = 0, size = 28 }, number = { x = 48, size = 23 }, icon = { x = 54, y = 2, size = 24 },
    name = { x = 90, size = 14, width = 160 }, star = { x = 252, y = 2, size = 24 }, level = { x = 274, size = 14 },
    band = { x = 80, width = 288 }, edit = { x = 316, y = 2, size = 24 }, cross = { x = 342, y = 2, size = 24 } }
lists.BEST = { bottom = 480, height = 28, head = 26, icon = { x = 54, y = 3, size = 22 }, roles = { tank = "tankRole", healer = "healerRole", melee = "meleeRole",
    ranged = "rangedRole", magic = "magicRole" } }
lists.BAND = { lit = 214 / 255, chosen = 0.45 }
lists.FOOT = { line = 484, y = 492, width = 119, pitch = 124 }
lists.COUNT = { x = 364, y = 11 }
lists.TITLE = { top = 26, height = 440, right = 14, bar = 8, size = 12, text = 27, check = { x = 2, y = 3, width = 20, height = 16 }, band = { x = 20, height = 22 } }
lists.NAKED = { [INVSLOT_BODY] = true, [INVSLOT_TABARD] = true }
lists.WORN = 16
lists.BOTH_HANDS = Enum.InventoryType.Index2HweaponType

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot
local relay = nil
local sets, titles = nil, nil
local rows = {}
local handles = {}
local offers = {}

local function paintBand(row)
    local art = rows[row]
    local chosen = row.SelectedBar:IsShown()
    W.showBand(art.band, art.lit or chosen)
    for _, part in pairs(art.band) do
        part:SetAlpha(art.lit and lists.BAND.lit or lists.BAND.chosen)
    end
end

local function hideRegions(frame)
    for _, region in ipairs({ frame:GetRegions() }) do
        region:SetAlpha(0)
    end
end

local function newTool(button, name, row, place)
    S.parkKeys(button, { "texture" })
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", row, "TOPLEFT", place.x, -place.y)
    button:SetSize(place.size, place.size)
    G.lightRound(button, W.figure(button, "ARTWORK", name))
end

local function dressSet(row)
    local L = lists.SET
    hideRegions(row)
    row.icon:SetAlpha(1)

    local art = { lit = false, band = W.band(row, 1, W.GOLD_BAND), mark = W.figure(row, "ARTWORK", "equipped"), lost = W.figure(row, "ARTWORK", "missing"),
        number = W.text(row, "RIGHT", L.number.size, lists.CREAM, W.FONT_TITLE), icon = S.newRowIcon(row, row.icon),
        name = W.text(row, "LEFT", L.name.size, lists.CREAM), star = W.figure(row, "ARTWORK", "star"), level = W.text(row, "LEFT", L.level.size, lists.CREAM) }
    W.layoutBand(art.band, row, L.band.x, 0, L.band.width, L.height)
    W.put(art.mark, row, L.mark.x, 0, L.mark.width, L.mark.height)
    W.put(art.lost, row, L.lost.x, L.lost.y, L.lost.size, L.lost.size)
    W.put(art.star, row, L.star.x, L.star.y, L.star.size, L.star.size)
    art.number:SetPoint("RIGHT", row, "LEFT", L.number.x, 0)
    art.name:SetPoint("LEFT", row, "LEFT", L.name.x, 0)
    art.name:SetWidth(L.name.width)
    art.level:SetPoint("LEFT", row, "LEFT", L.level.x, 0)
    newTool(row.EditButton, "edit", row, L.edit)
    newTool(row.DeleteButton, "cross", row, L.cross)
    rows[row] = art

    G.watchLit(row, art, paintBand)
    row:HookScript("OnEnter", function()
        if InputUtil.IsGamepadUIEnabled() and not lists.away() then
            SmartNavigation:SetTargetButtonForFrame(CharacterFrame, handles[art.index])
        end
    end)
end

local function newHandle(index)
    local L = lists.SET
    local handle = CreateFrame("Button", nil, sets.frame)
    handle:EnableMouse(false)
    W.put(handle, sets.frame, 0, L.top + (index - 1) * L.pitch, lists.WIDTH, L.height)
    handle:SetScript("OnEnter", function()
        if lists.away() then
            SmartNavigation:SetTargetButtonForFrame(CharacterFrame, handle.row)
            return
        end
        rows[handle.row].lit = true
        paintBand(handle.row)
        GameTooltip_SetDefaultAnchor(GameTooltip, handle)
        GameTooltip:SetEquipmentSet(handle.row.setID)
    end)
    handle:SetScript("OnLeave", function()
        rows[handle.row].lit = false
        paintBand(handle.row)
        GameTooltip:Hide()
    end)
    handle:SetScript("OnClick", function()
        EquipmentManager_EquipSet(handle.row.setID)
    end)
    return handle
end

local function newOffer(index)
    local L, B, button = lists.SET, lists.BEST, CreateFrame("Button", nil, sets.frame)
    button:SetSize(lists.WIDTH, B.height)
    local offer = { button = button, key = nil, band = W.band(button, 1, W.GOLD_BAND), icon = W.figure(button, "ARTWORK", "meleeRole"),
        name = W.text(button, "LEFT", L.name.size, lists.CREAM), star = W.figure(button, "ARTWORK", "star"), level = W.text(button, "LEFT", L.level.size, lists.CREAM) }
    W.layoutBand(offer.band, button, L.band.x, 0, L.band.width, B.height)
    W.showBand(offer.band, false)
    W.put(offer.icon, button, B.icon.x, B.icon.y, B.icon.size, B.icon.size)
    W.put(offer.star, button, L.star.x, L.star.y, L.star.size, L.star.size)
    offer.name:SetPoint("LEFT", button, "LEFT", L.name.x, 0)
    offer.name:SetWidth(L.name.width)
    offer.level:SetPoint("LEFT", button, "LEFT", L.level.x, 0)
    button:SetScript("OnEnter", function()
        W.showBand(offer.band, true)
    end)
    button:SetScript("OnLeave", function()
        W.showBand(offer.band, false)
    end)
    button:SetScript("OnClick", function()
        xiv.BestGear.open(button, offer.key)
    end)
    return offer
end

local function arrangeOffers()
    local B, plans, shown = lists.BEST, xiv.GearChoice.plans(), {}
    local top = B.bottom - #plans * B.height
    xiv.CharacterStats.placeHeading(sets.best, sets.frame, "spark", tr("Recommended Gear"), 0, top - B.head, lists.WIDTH)
    for index, plan in ipairs(plans) do
        offers[index] = offers[index] or newOffer(index)
        local offer, points = offers[index], xiv.GearBest.find(plan.builds[1]).points
        offer.key = plan.key
        offer.button:SetPoint("TOPLEFT", sets.frame, "TOPLEFT", 0, -(top + (index - 1) * B.height))
        W.setFigure(offer.icon, B.roles[plan.role])
        offer.name:SetText(plan.name)
        if offer.name:IsTruncated() then
            offer.name:SetText(plan.set)
        end
        offer.level:SetText(points and math.floor(points) or "")
        shown[index] = offer.button
    end
    for index, offer in ipairs(offers) do
        offer.button:SetShown(index <= #plans)
    end
    return shown
end

local function levelOf(id)
    if xiv.setting("characterScore") ~= "level" then
        return math.floor(xiv.GearScore.ofSet(id) or 0)
    end
    local sum = 0
    for slot, item in pairs(C_EquipmentSet.GetItemIDs(id)) do
        if not lists.NAKED[slot] and item > 0 then
            local hands = C_Item.GetItemInventoryTypeByID(item) == lists.BOTH_HANDS and 2 or 1
            sum = sum + hands * (C_Item.GetDetailedItemLevelInfo(item) or 0)
        end
    end
    return math.floor(sum / lists.WORN)
end

local function paintSet(row, index)
    local L, art = lists.SET, rows[row]
    local name, texture, _, worn, _, _, _, lost = C_EquipmentSet.GetEquipmentSetInfo(row.setID)
    art.index = index
    art.number:SetText(index)
    art.name:SetText(name)
    art.level:SetText(levelOf(row.setID))
    art.mark:SetShown(worn)
    art.lost:SetShown(lost > 0)
    S.placeRowIcon(art.icon, row, L.icon.y, L.icon.size, L.icon.x)
    S.paintRowIcon(art.icon, texture or QUESTION_MARK_ICON)
    paintBand(row)
end

local function showHandles(found)
    local pad = InputUtil.IsGamepadUIEnabled()
    for index, row in ipairs(found) do
        handles[index] = handles[index] or newHandle(index)
        handles[index].row = row
    end
    for index, handle in ipairs(handles) do
        handle:SetShown(pad and index <= #found)
    end
end

local function arrangeSets()
    local L, found = lists.SET, G.sortedRows(sets.pane.ScrollBox)
    for index, row in ipairs(found) do
        if not rows[row] then
            dressSet(row)
        end
        W.put(row, sets.frame, 0, L.top + (index - 1) * L.pitch, lists.WIDTH, L.height)
        paintSet(row, index)
    end
    xiv.GlowText.set(sets.count, #found .. "/" .. MAX_EQUIPMENT_SETS_PER_PLAYER)
    showHandles(found)
    if sets.frame:IsVisible() then
        local list = { unpack(handles, 1, #found) }
        for _, button in ipairs(arrangeOffers()) do
            list[#list + 1] = button
        end
        relay(list, { sets.pane.NewSet }, found)
    end
end

local function placeSets()
    local pane, F = sets.pane, lists.FOOT
    pane.ScrollBox:ClearAllPoints()
    pane.ScrollBox:SetPoint("TOPLEFT", pane, "TOPLEFT")
    pane.ScrollBox:SetSize(lists.WIDTH, lists.SET.spare)
    local x = 0
    for _, skin in ipairs(sets.buttons) do
        if skin.button:IsShown() then
            skin.button:ClearAllPoints()
            skin.button:SetPoint("TOPLEFT", sets.frame, "TOPLEFT", x, -F.y)
            G.layoutButton(skin, F.width)
            x = x + F.pitch
        end
    end
end

local function newPage(pane, host, icon, name)
    hideRegions(pane)
    pane:ClearAllPoints()
    pane:SetAllPoints(host)
    local frame = CreateFrame("Frame", nil, pane)
    frame:SetAllPoints(host)
    xiv.CharacterStats.placeHeading(xiv.CharacterStats.newHeading(frame), frame, icon, name, 0, 0, lists.WIDTH)
    return { pane = pane, frame = frame }
end

local function dressSets(host)
    local pane, F = PaperDollFrame.EquipmentManagerPane, lists.FOOT
    sets = newPage(pane, host, "bag", tr("Gear Set List"))
    pane.ScrollBar:SetAlpha(0)
    pane.ScrollBar:EnableMouse(false)
    pane.ScrollBox:EnableMouseWheel(false)
    W.layoutLine(W.line(sets.frame, "BORDER"), sets.frame, 0, F.line, lists.WIDTH, 1)
    sets.best = xiv.CharacterStats.newHeading(sets.frame)
    sets.count = G.newCount(sets.frame)
    sets.count.fs:SetPoint("RIGHT", sets.frame, "TOPLEFT", lists.COUNT.x, -lists.COUNT.y)

    hideRegions(pane.NewSet)
    pane.NewSet:SetText(PAPERDOLL_NEWEQUIPMENTSET)
    sets.buttons = { G.dressButton(pane.EquipSet), G.dressButton(pane.SaveSet), G.dressButton(pane.NewSet) }
    pane.ScrollBox:RegisterCallback(ScrollBoxListMixin.Event.OnUpdate, arrangeSets, sets)
    pane:HookScript("OnShow", function()
        placeSets()
        arrangeSets()
    end)
end

local function dressTitle(row)
    local T = lists.TITLE
    row.Stripe:SetAlpha(0)
    row.SelectedBar:SetAlpha(0)
    row:GetHighlightTexture():SetAlpha(0)
    local art = { lit = false, band = W.band(row, 1, W.GOLD_BAND) }
    row.Check:SetTexture(W.TEXTURES .. "Character", nil, nil, "TRILINEAR")
    W.setFigure(row.Check, "check")
    W.put(row.Check, row, T.check.x, T.check.y, T.check.width, T.check.height)
    row.text:ClearAllPoints()
    row.text:SetPoint("LEFT", row, "LEFT", T.text, 0)
    row.text:SetPoint("RIGHT", row, "RIGHT")
    rows[row] = art
    G.watchLit(row, art, paintBand)
end

local function paintTitle(row)
    local T = lists.TITLE
    W.font(row.text, T.size)
    W.ink(row.text, lists.CREAM)
    if row.titleId == -1 then
        row.text:SetText(NONE)
    end
    W.layoutBand(rows[row].band, row, T.band.x, 0, row:GetWidth() - T.band.x, T.band.height)
    paintBand(row)
end

local function arrangeTitles()
    local found = G.sortedRows(titles.pane.ScrollBox)
    for _, row in ipairs(found) do
        if not rows[row] then
            dressTitle(row)
        end
        paintTitle(row)
    end
    if titles.frame:IsVisible() then
        relay(found, {}, {})
    end
end

local function dressTitles(host)
    local T, pane = lists.TITLE, PaperDollFrame.TitleManagerPane
    titles = newPage(pane, host, "person", PAPERDOLL_SIDEBAR_TITLES)
    pane.ScrollBox:ClearAllPoints()
    pane.ScrollBox:SetPoint("TOPLEFT", pane, "TOPLEFT", 0, -T.top)
    pane.ScrollBox:SetSize(lists.WIDTH - T.right, T.height)
    pane.ScrollBar:ClearAllPoints()
    pane.ScrollBar:SetPoint("TOPRIGHT", pane, "TOPLEFT", lists.WIDTH, -T.top)
    pane.ScrollBar:SetSize(T.bar, T.height)
    G.dressScroll(pane.ScrollBar)
    pane.ScrollBox:RegisterCallback(ScrollBoxListMixin.Event.OnUpdate, arrangeTitles, titles)
    pane:HookScript("OnShow", arrangeTitles)
end

function lists.dress(host, follow, away)
    relay = follow
    lists.away = away
    dressSets(host)
    dressTitles(host)
end
