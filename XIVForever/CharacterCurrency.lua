local _, xiv = ...

local currency = {}
xiv.CharacterCurrency = currency

currency.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
currency.SOFT = { 160 / 255, 160 / 255, 160 / 255 }
currency.PAGE = { width = 356, after = 6, between = 10 }
currency.ROW = { x = 10, height = 36, pitch = 40, icon = 36, text = 44, name = 10, count = 24, small = 12, large = 14 }
currency.CHECK = { x = 8, width = 20, height = 16 }

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot

function currency.place(host, found)
    local P, R, y = currency.PAGE, currency.ROW, 0
    for index, row in ipairs(found) do
        if row.StateIcon then
            y = y + (index > 1 and P.between or 0)
            W.put(row, host, 0, y, P.width, G.BAR.height)
            y = y + G.BAR.height + P.after
        else
            W.put(row, host, R.x, y, P.width - R.x, R.height)
            y = y + R.pitch
        end
    end
end

function currency.dressHead(row)
    for _, region in ipairs({ row:GetRegions() }) do
        region:SetAlpha(0)
    end
    row:Disable()
    row:EnableMouse(false)
    G.keepFromCursor(row)
    return { name = G.newBar(row, currency.PAGE.width) }
end

function currency.paintHead(row, art)
    art.name:SetText(row.elementData.name)
end

local function line(row, y, size, color)
    local label = W.text(row, "LEFT", size, color)
    label:SetPoint("LEFT", row, "TOPLEFT", currency.ROW.text, -y)
    return label
end

function currency.dress(row, art)
    local R, C = currency.ROW, currency.CHECK
    if art.name then
        return
    end
    art.picture = row:CreateTexture(nil, "BORDER")
    art.icon = S.newRowIcon(row, art.picture)
    art.name = line(row, R.name, R.small, currency.SOFT)
    art.count = line(row, R.count, R.large, currency.CREAM)
    art.check = W.figure(row, "ARTWORK", "check")
    art.check:SetSize(C.width, C.height)
    art.check:SetPoint("RIGHT", row, "RIGHT", -C.x, 0)
end

local function countOf(data)
    local held = BreakUpLargeNumbers(data.quantity)
    return data.maxQuantity > 0 and held .. "/" .. BreakUpLargeNumbers(data.maxQuantity) or held
end

function currency.paint(row, art)
    local data = row.elementData
    if not art.icon then
        return
    end
    S.placeRowIcon(art.icon, row, 0, currency.ROW.icon, 0)
    S.paintRowIcon(art.icon, data.iconFileID)
    W.ink(art.count, data.quantity > 0 and currency.CREAM or currency.SOFT)
    art.count:SetText(countOf(data))
    art.check:SetShown(data.isShowInBackpack)
end

function currency.read(view)
    local info = view.pane:GetSelectedCurrencyInfo()
    if not info then
        return {}
    end
    return { icon = info.iconFileID, count = BreakUpLargeNumbers(info.quantity) }
end

local function unfold()
    for index = C_CurrencyInfo.GetCurrencyListSize(), 1, -1 do
        local info = C_CurrencyInfo.GetCurrencyListInfo(index)
        if info.isHeader and not info.isHeaderExpanded then
            C_CurrencyInfo.ExpandCurrencyList(index, true)
        end
    end
end

function currency.setup()
    hooksecurefunc(C_CurrencyInfo, "SetCurrencyUnused", unfold)
    xiv.on("PLAYER_ENTERING_WORLD", unfold)
    xiv.on("CURRENCY_DISPLAY_UPDATE", unfold)
end
