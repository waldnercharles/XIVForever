local _, xiv = ...

local tr = xiv.text

local repairs = {}
xiv.Repairs = repairs

repairs.CLOSE = "XIVForeverRepairsClose"
repairs.KEYS = { "PAD2", "ESCAPE" }
repairs.LEVEL = 40
repairs.ROWS = 13
repairs.BOX = { width = 630, height = 504 }
repairs.TEXT = { 238 / 255, 225 / 255, 197 / 255 }
repairs.SOFT = { 0.8, 0.8, 0.8 }
repairs.FAINT = { 160 / 255, 160 / 255, 160 / 255 }
repairs.WHITE = { 1, 1, 1 }
repairs.SHORT = { 1, 0.35, 0.3 }
repairs.PURSE = { size = 14, y = 21, gil = 565, coins = 592, x = 567, top = 6, pile = 32 }
repairs.GEAR = { size = 13.4, x = 14, y = 44.5 }
repairs.DROP = { x = 14, y = 80, width = 360, height = 24, arrow = 8, arrowX = 12, arrowY = 12, middle = 11, label = 20, size = 12 }
repairs.PICK = { x = 4, y = 21, top = 7, bottom = 13, side = 8, row = 22, text = 10, middle = 11.5, size = 14, lit = 178 / 255, level = 30 }
repairs.TURN = { prev = 386, next = 410, y = 91, point = 424, pointY = 85, size = 12 }
repairs.ALL = { x = 438, y = 79, width = 180 }
repairs.LINES = { { 10, 33, 610 }, { 13, 121, 605 }, { 13, 441, 605 } }
repairs.HEADS = { size = 12, y = 114, { "LEFT", 46 }, { "CENTER", 330 }, { "LEFT", 390 }, { "CENTER", 543.5 } }
repairs.LIST = { x = 18, y = 127, pitch = 24, thumb = 603, thumbWidth = 6 }
repairs.ROW = { width = 586, height = 24, middle = 13, size = 14, small = 12, icon = 20, iconY = 2, name = 28, room = 256, percent = 360,
    percentY = 12, slot = 372, slotRoom = 104, cost = 562, coins = 580, band = { x = 20, y = 1, width = 566, height = 22, alpha = 214 / 255 } }
repairs.GAUGE = { x = 293, y = 11, inner = 40, stripes = 3 }
repairs.RED = { { 123 / 255, 45 / 255, 41 / 255 }, { 197 / 255, 73 / 255, 74 / 255 }, { 123 / 255, 45 / 255, 41 / 255 } }
repairs.GREEN = { { 99 / 255, 142 / 255, 8 / 255 }, { 165 / 255, 235 / 255, 16 / 255 }, { 99 / 255, 142 / 255, 8 / 255 } }
repairs.TOTAL = { size = 12, x = 612, y = 477.5 }
repairs.EMPTY = { size = 14, x = 314.5, y = 276.5 }
repairs.ASK = { 1000, 5000, 10000, 50000, 100000 }

local W, G, S, cursor, L = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.SlotCursor, xiv.Layout
local panel = nil
local skin = nil
local shop = nil
local rows = {}
local items = {}
local list = 1
local offset = 0

local function ink(label, color)
    label:SetTextColor(color[1], color[2], color[3])
end

local function newText(parent, justify, size, color, font)
    local label = W.label(parent, justify)
    W.font(label, size, font)
    ink(label, color)
    return label
end

local function describe(link, now, most, tip)
    local slot = select(4, C_Item.GetItemInfoInstant(link))
    return {
        name = C_Item.GetItemInfo(link) or "",
        icon = C_Item.GetItemIconByID(link),
        color = S.qualityColor(C_Item.GetItemQualityByID(link)) or repairs.WHITE,
        slot = _G[slot] or "",
        condition = now / most,
        cost = tip and tip.repairCost or 0,
        fix = nil,
        showTip = nil,
    }
end

local function worn()
    local found = {}
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        local now, most = GetInventoryItemDurability(slot)
        if now and now < most then
            local item = describe(GetInventoryItemLink("player", slot), now, most, C_TooltipInfo.GetInventoryItem("player", slot))
            item.fix = function()
                PickupInventoryItem(slot)
            end
            item.showTip = function()
                GameTooltip_SuppressAutomaticCompareItem(GameTooltip)
                GameTooltip:SetInventoryItem("player", slot)
            end
            found[#found + 1] = item
        end
    end
    return found
end

local function carried()
    local found = {}
    for bag = BACKPACK_CONTAINER, NUM_BAG_SLOTS do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local now, most = C_Container.GetContainerItemDurability(bag, slot)
            if now and now < most then
                local item = describe(C_Container.GetContainerItemLink(bag, slot), now, most, C_TooltipInfo.GetBagItem(bag, slot))
                item.fix = function()
                    C_Container.PickupContainerItem(bag, slot)
                end
                item.showTip = function()
                    GameTooltip:SetBagItem(bag, slot)
                end
                found[#found + 1] = item
            end
        end
    end
    return found
end

repairs.LISTS = { { name = tr("Equipped"), gather = worn }, { name = tr("Inventory"), gather = carried } }

local function fix(chosen)
    if #chosen == 0 or CursorHasItem() then
        return
    end

    ShowRepairCursor()
    assert(InRepairMode())
    for _, item in ipairs(chosen) do
        item.fix()
    end
    HideRepairCursor()
    PlaySound(SOUNDKIT.ITEM_REPAIR)
end

local function sum(chosen)
    local total = 0
    for _, item in ipairs(chosen) do
        total = total + item.cost
    end
    return total
end

local function asks(cost)
    local from = xiv.setting("repairAsk")
    return from == "always" or from ~= "never" and cost > tonumber(from)
end

local function offer(chosen, button, text)
    if #chosen == 0 then
        return
    elseif not asks(sum(chosen)) then
        fix(chosen)
        return
    end

    xiv.Ask.open({ owner = MerchantFrame, face = skin.face, back = button, text = text, note = tr("Do not display again."),
        yes = function(never)
            if never then
                xiv.Options.set("repairAsk", "never")
            end
            fix(chosen)
        end })
end

local function padStyle()
    return InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
end

local function select(button)
    if padStyle() then
        SmartNavigation:SetTargetButtonForFrame(MerchantFrame, button)
    end
end

local function newStripes(button, colors, sublevel)
    local stripes = {}
    for index, color in ipairs(colors) do
        stripes[index] = button:CreateTexture(nil, "ARTWORK", nil, sublevel)
        stripes[index]:SetColorTexture(color[1], color[2], color[3])
    end
    return stripes
end

local function newGauge(button)
    local gauge = { back = button:CreateTexture(nil, "ARTWORK"), red = newStripes(button, repairs.RED, 1), green = newStripes(button, repairs.GREEN, 2) }
    gauge.back:SetColorTexture(0, 0, 0)
    return gauge
end

local function fitGauge(gauge, button)
    local B, p = repairs.GAUGE, L.pixels(button)
    local line, width = L.line(1, p), L.snap(B.inner, p)
    gauge.back:ClearAllPoints()
    gauge.back:SetPoint("TOPLEFT", button, "TOPLEFT", L.snap(B.x, p) - line, -(L.snap(B.y, p) - line))
    gauge.back:SetSize(width + 2 * line, (B.stripes + 2) * line)
    for index = 1, B.stripes do
        for _, stripe in ipairs({ gauge.red[index], gauge.green[index] }) do
            stripe:ClearAllPoints()
            stripe:SetPoint("TOPLEFT", gauge.back, "TOPLEFT", line, -index * line)
            stripe:SetSize(width, line)
        end
    end
end

local function fillGauge(gauge, button, part)
    local p = L.pixels(button)
    local width = L.snap(repairs.GAUGE.inner * part, p)
    for _, stripe in ipairs(gauge.green) do
        stripe:SetShown(width > 0)
        stripe:SetWidth(math.max(width, 1 / p))
    end
end

local function showTip(row)
    if row.item then
        GameTooltip:SetOwner(row.button, "ANCHOR_RIGHT")
        row.item.showTip()
        cursor.dockBeside(skin.face, row.button, GameTooltip)
    end
end

local function costEnd()
    return xiv.setting("money") == "gil" and repairs.ROW.cost or repairs.ROW.coins
end

local function paintRow(row, item)
    local R = repairs.ROW
    row.item = item
    row.button:SetShown(item ~= nil)
    if not item then
        return
    end

    local color = item.cost > GetMoney() and repairs.SHORT or repairs.TEXT
    S.paintRowIcon(row.icon, item.icon)
    row.name:SetText(item.name)
    ink(row.name, item.color)
    fillGauge(row.gauge, row.button, item.condition)
    row.percent:SetText(math.floor(item.condition * 100) .. "%")
    row.slot:SetText(item.slot)
    row.cost:SetText(xiv.Money.signed(item.cost, R.size, color))
    ink(row.cost, color)
    row.cost:ClearAllPoints()
    row.cost:SetPoint("RIGHT", row.button, "TOPLEFT", costEnd(), -R.middle)
    if GameTooltip:IsOwned(row.button) then
        showTip(row)
    end
end

local function linkCursor()
    local D = SMART_NAV_INPUT_DIRECTION
    local shown = math.min(#items, repairs.ROWS)
    for index, row in ipairs(rows) do
        G.steerCursor(row.button, D.UP, index > 1 and rows[index - 1].button or skin.all.button)
        G.steerCursor(row.button, D.DOWN, index < shown and rows[index + 1].button or true)
        G.steerCursor(row.button, D.LEFT, true)
        G.steerCursor(row.button, D.RIGHT, true)
    end

    local bar = { skin.drop, skin.prev, skin.next, skin.all.button }
    for index, button in ipairs(bar) do
        G.steerCursor(button, D.UP, true)
        G.steerCursor(button, D.DOWN, shown > 0 and rows[1].button or true)
        G.steerCursor(button, D.LEFT, bar[index - 1] or true)
        G.steerCursor(button, D.RIGHT, bar[index + 1] or true)
    end
end

local function paintList()
    local spare = math.max(0, #items - repairs.ROWS)
    offset = math.max(0, math.min(offset, spare))
    for index, row in ipairs(rows) do
        paintRow(row, items[offset + index])
    end

    local T = repairs.LIST
    W.layoutThumb(skin.thumb, skin.face, T.thumb, T.y, T.thumbWidth, repairs.ROWS * T.pitch, repairs.ROWS / math.max(#items, repairs.ROWS),
        spare > 0 and offset / spare or 0)
    linkCursor()
end

local function paintTotal()
    local T, total = repairs.TOTAL, sum(items)
    local color = total > GetMoney() and repairs.SHORT or repairs.SOFT
    skin.total:SetText(tr("Total: %1", xiv.Money.signed(total, T.size, color)))
    ink(skin.total, color)
end

local function keepCursor()
    local held = SmartNavigation.currentButton
    for _, row in ipairs(rows) do
        if row.button == held and not row.item then
            select(#items > 0 and rows[math.min(#items, repairs.ROWS)].button or skin.all.button)
        end
    end
end

local function paint()
    items = repairs.LISTS[list].gather()
    G.paintPurse(skin, repairs.PURSE)
    skin.label:SetText(repairs.LISTS[list].name)
    skin.empty:SetShown(#items == 0)
    skin.all.button:SetEnabled(#items > 0)
    paintList()
    paintTotal()
    keepCursor()
end

local function choose(index)
    list, offset = index, 0
    paint()
end

local function shutPick()
    if skin.pick:IsShown() then
        skin.pick:Hide()
        select(skin.drop)
    end
end

local function openPick()
    skin.pick:Show()
    if padStyle() then
        SmartNavigation:RefreshButtonGroups(MerchantFrame)
        select(skin.picks[list])
    end
end

local function turn(step)
    choose((list - 1 + step) % #repairs.LISTS + 1)
end

local function scroll(step)
    offset = offset + step
    paintList()
end

local function follow(index)
    local step = 0
    if index == repairs.ROWS and offset + repairs.ROWS < #items then
        step = 1
    elseif index == 1 and offset > 0 then
        step = -1
    end
    if step ~= 0 and SmartNavigation.currentButton == rows[index].button then
        C_Timer.After(0, function()
            scroll(step)
            select(rows[index - step].button)
        end)
    end
end

local function newRow(index)
    local R, T, button = repairs.ROW, repairs.LIST, CreateFrame("Button", nil, panel)
    button:SetSize(R.width, R.height)
    button:SetPoint("TOPLEFT", skin.face, "TOPLEFT", T.x, -(T.y + (index - 1) * T.pitch))

    local row = {
        button = button,
        item = nil,
        band = W.band(button, R.band.alpha, W.GOLD_BAND),
        icon = S.newRowIcon(button, button:CreateTexture(nil, "BORDER")),
        gauge = newGauge(button),
        name = newText(button, "LEFT", R.size, repairs.WHITE),
        percent = newText(button, "RIGHT", R.small, repairs.SOFT),
        slot = newText(button, "LEFT", R.size, repairs.TEXT),
        cost = newText(button, "RIGHT", R.size, repairs.TEXT),
    }
    row.name:SetWidth(R.room)
    row.name:SetPoint("LEFT", button, "TOPLEFT", R.name, -R.middle)
    row.percent:SetPoint("RIGHT", button, "TOPLEFT", R.percent, -R.percentY)
    row.slot:SetWidth(R.slotRoom)
    row.slot:SetPoint("LEFT", button, "TOPLEFT", R.slot, -R.middle)
    W.layoutBand(row.band, button, R.band.x, R.band.y, R.band.width, R.band.height)
    W.showBand(row.band, false)

    button:SetScript("OnEnter", function()
        W.showBand(row.band, true)
        showTip(row)
        follow(index)
    end)
    button:SetScript("OnLeave", function()
        W.showBand(row.band, false)
        GameTooltip:Hide()
    end)
    button:SetScript("OnClick", function()
        offer({ row.item }, button, tr("Repair %1 for %2?", row.item.name, xiv.Money.text(row.item.cost)))
    end)
    return row
end

local function newTurn(name, x, step)
    local T = repairs.TURN
    local button = CreateFrame("Button", nil, panel)
    G.dressRound(button, skin.face, name)
    button:ClearAllPoints()
    button:SetPoint("CENTER", skin.face, "TOPLEFT", x, -T.y)
    button:SetScript("OnClick", function()
        turn(step)
    end)
    return button
end

local function newDrop()
    local D, draw, part = repairs.DROP, xiv.MenuView.draw, xiv.MenuView.PARTS.drop
    local drop = CreateFrame("Button", nil, panel)
    drop:SetSize(D.width, D.height)
    drop:SetPoint("TOPLEFT", skin.face, "TOPLEFT", D.x, -D.y)
    draw.layoutThree(draw.threeSlice(drop, "ARTWORK", part, part.field, part.cap), drop, 0, 0, D.width, D.height)

    local lit = draw.threeSlice(drop, "HIGHLIGHT", part, part.field, part.cap)
    draw.layoutThree(lit, drop, 0, 0, D.width, D.height)
    for _, piece in ipairs({ lit.left, lit.middle, lit.right }) do
        piece:SetBlendMode("ADD")
        piece:SetAlpha(G.BUTTON.lit)
    end

    local arrow = draw.image(drop, "OVERLAY", part, part.arrow)
    arrow:SetSize(D.arrow, D.arrow)
    draw.placeCenter(arrow, drop, D.arrowX, D.arrowY)
    skin.label = newText(drop, "LEFT", D.size, G.BUTTON.on)
    skin.label:SetPoint("LEFT", drop, "TOPLEFT", D.label, -D.middle)

    drop:SetScript("OnClick", openPick)
    return drop
end

local function newPickRow(box, index, width)
    local K, D = repairs.PICK, SMART_NAV_INPUT_DIRECTION
    local row = CreateFrame("Button", nil, box)
    row:SetSize(width - 2 * K.side, K.row)
    row:SetPoint("TOPLEFT", box, "TOPLEFT", K.side, -(K.top + (index - 1) * K.row))
    G.steerCursor(row, D.LEFT, true)
    G.steerCursor(row, D.RIGHT, true)

    local label = newText(row, "LEFT", K.size, repairs.TEXT)
    label:SetPoint("LEFT", row, "TOPLEFT", K.text, -K.middle)
    label:SetText(repairs.LISTS[index].name)
    local band = W.band(row, K.lit, W.GOLD_BAND)
    W.layoutBand(band, row, 0, 0, width - 2 * K.side, K.row)
    W.showBand(band, false)

    row:SetScript("OnEnter", function()
        W.showBand(band, true)
    end)
    row:SetScript("OnLeave", function()
        W.showBand(band, false)
    end)
    row:SetScript("OnClick", function()
        choose(index)
        shutPick()
    end)
    return row
end

local function newPick()
    local K, D, way = repairs.PICK, repairs.DROP, SMART_NAV_INPUT_DIRECTION
    local cover = CreateFrame("Frame", nil, panel)
    cover:SetAllPoints(panel)
    cover:SetFrameLevel(panel:GetFrameLevel() + K.level)
    cover:EnableMouse(true)
    cover:SetScript("OnMouseDown", shutPick)
    cover:Hide()

    local box = CreateFrame("Frame", nil, cover)
    local width, height = D.width - 2 * K.x, K.top + #repairs.LISTS * K.row + K.bottom
    box:SetSize(width, height)
    box:SetPoint("TOPLEFT", skin.face, "TOPLEFT", D.x + K.x, -(D.y + K.y))
    box:EnableMouse(true)
    W.layoutInset(W.field(box, "BACKGROUND", "list"), box, 0, 0, width, height, 1)

    skin.picks = {}
    for index = 1, #repairs.LISTS do
        skin.picks[index] = newPickRow(box, index, width)
    end
    for index, row in ipairs(skin.picks) do
        G.steerCursor(row, way.UP, skin.picks[index - 1] or true)
        G.steerCursor(row, way.DOWN, skin.picks[index + 1] or true)
    end
    return cover
end

local function newAll()
    local A = repairs.ALL
    local button = CreateFrame("Button", nil, panel)
    button:SetNormalFontObject("GameFontNormal")
    button:SetText(tr("Repair All"))
    local all = G.dressButton(button)
    G.layoutButton(all, A.width)
    button:SetPoint("TOPLEFT", skin.face, "TOPLEFT", A.x, -A.y)
    button:SetScript("OnClick", function()
        offer(items, button, tr("Repair all displayed items for %1?", xiv.Money.text(sum(items))))
    end)
    return all
end

local function newClose()
    local button = CreateFrame("Button", repairs.CLOSE, panel)
    button:RegisterForClicks("AnyDown")
    button:SetScript("OnClick", function()
        if xiv.Ask.shown() then
            xiv.Ask.cancel()
        elseif skin.pick:IsShown() then
            shutPick()
        else
            repairs.close()
        end
    end)
    return button
end

local function dressWords()
    local H, T, E, C = repairs.HEADS, repairs.TOTAL, repairs.EMPTY, repairs.GEAR
    for index, text in ipairs({ tr("Item"), tr("Condition"), tr("Slot"), tr("Cost") }) do
        local head = newText(skin.face, H[index][1], H.size, repairs.SOFT)
        head:SetText(text)
        head:SetPoint(H[index][1], skin.face, "TOPLEFT", H[index][2], -H.y)
    end

    local gear = newText(skin.face, "LEFT", C.size, repairs.TEXT, xiv.wordFont("MiedingerMedium.ttf"))
    gear:SetText(tr("Gear"))
    gear:SetPoint("LEFT", skin.face, "TOPLEFT", C.x, -C.y)
    skin.empty = newText(skin.face, "CENTER", E.size, repairs.FAINT)
    skin.empty:SetText(tr("You do not have any items that can be repaired."))
    skin.empty:SetPoint("CENTER", skin.face, "TOPLEFT", E.x, -E.y)
    skin.total = newText(skin.face, "RIGHT", T.size, repairs.SOFT)
    skin.total:SetPoint("RIGHT", skin.face, "TOPLEFT", T.x, -T.y)
end

local function build()
    local B, T = repairs.BOX, repairs.TURN
    panel = CreateFrame("Frame", nil, MerchantFrame)
    panel:SetFrameLevel(MerchantFrame:GetFrameLevel() + repairs.LEVEL)
    panel:SetSize(B.width, B.height)
    panel:EnableMouse(true)
    panel:SetScript("OnMouseWheel", function(_, delta)
        scroll(-delta)
    end)

    skin = G.dressPanel(panel, panel, {})
    skin.title = W.label(skin.face)
    G.dressClose(skin, newClose())
    G.newPurse(skin, repairs.PURSE)
    dressWords()
    for _, line in ipairs(repairs.LINES) do
        W.layoutLine(W.line(skin.face, "ARTWORK"), skin.face, line[1], line[2], line[3], 1)
    end

    skin.drop = newDrop()
    skin.pick = newPick()
    skin.prev = newTurn("prev", T.prev, -1)
    skin.next = newTurn("next", T.next, 1)
    skin.all = newAll()
    local point = W.item(skin.face, "ARTWORK", "point")
    point:SetSize(T.size, T.size)
    point:SetPoint("TOPLEFT", skin.face, "TOPLEFT", T.point, -T.pointY)
    skin.thumb = W.thumb(panel)
    for index = 1, repairs.ROWS do
        rows[index] = newRow(index)
    end
end

local function arrange()
    local B = repairs.BOX
    panel:SetScale(math.min(1, (UIParent:GetHeight() - G.SCREEN_GAP) / (B.height * MerchantFrame:GetScale())))
    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 0, 0)
    L.align(panel, "LEFT")
    G.layout(skin, B.width, B.height, tr("Repairs"))
    for _, row in ipairs(rows) do
        fitGauge(row.gauge, row.button)
        S.placeRowIcon(row.icon, row.button, repairs.ROW.iconY, repairs.ROW.icon)
    end
end

local function holdKeys()
    if repairs.shown() and not InCombatLockdown() then
        for _, key in ipairs(repairs.KEYS) do
            SetOverrideBindingClick(panel, true, key, repairs.CLOSE, "LeftButton")
        end
    end
end

local function onBinding(owner, _, key)
    if owner ~= panel and key == repairs.KEYS[1] then
        holdKeys()
    end
end

function repairs.wanted()
    return xiv.setting("merchantRepairs") == "window"
end

function repairs.needs()
    if not xiv.Shop.needs() and not repairs.wanted() then
        return tr("Off while %1 is set to %2.", tr("Merchant: Repairs"), tr("Icons"))
    end
    return xiv.Shop.needs()
end

function repairs.asks()
    local values = { { value = "always", label = tr("Always"), text = tr("Before every repair, as in XIV.") } }
    for _, copper in ipairs(repairs.ASK) do
        local amount = xiv.setting("money") == "gil" and xiv.Money.text(copper) or xiv.Money.coins(copper)
        values[#values + 1] = { value = tostring(copper), label = tr("Over %1", amount), text = tr("Only when it costs more than %1.", amount) }
    end
    values[#values + 1] = { value = "never", label = tr("Never"), text = tr("Repairs start right away.") }
    return values
end

function repairs.shown()
    return panel ~= nil and panel:IsShown()
end

function repairs.open(owner)
    if InCombatLockdown() then
        return
    end

    shop = owner
    if not panel then
        build()
        hooksecurefunc("SetOverrideBindingClick", onBinding)
        hooksecurefunc("SetOverrideBinding", onBinding)
    end
    list, offset = 1, 0
    skin.pick:Hide()
    panel:Show()
    arrange()
    paint()
    holdKeys()
    G.movePrompts(shop.prompts, skin.face)
    xiv.Shop.showShoulders()
    if padStyle() then
        SmartNavigation:RefreshButtonGroups(MerchantFrame)
        select(#items > 0 and skin.all.button or skin.drop)
    end
end

function repairs.close()
    if not repairs.shown() then
        return
    end
    panel:Hide()
    GameTooltip:Hide()
    if not InCombatLockdown() then
        ClearOverrideBindings(panel)
    end
    G.movePrompts(shop.prompts, shop.face)
    xiv.Shop.showShoulders()
    if MerchantFrame:IsShown() then
        select(shop.opener)
    end
end

function repairs.update()
    if repairs.shown() then
        paint()
    end
end

for _, event in ipairs({ "PLAYER_MONEY", "UPDATE_INVENTORY_DURABILITY", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED" }) do
    xiv.on(event, repairs.update)
end
xiv.on("PLAYER_REGEN_DISABLED", repairs.close)
