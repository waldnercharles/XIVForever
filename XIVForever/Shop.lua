local _, xiv = ...

local tr = xiv.text

local shop = {}
xiv.Shop = shop

shop.PREFIX = "merchant"
shop.WARES = 1
shop.ROWS = 12
shop.COSTS = 3
shop.TOKENS = 6
shop.PLENTY = -1
shop.TEXT = { 238 / 255, 225 / 255, 197 / 255 }
shop.SOFT = { 0.8, 0.8, 0.8 }
shop.FAINT = { 160 / 255, 160 / 255, 160 / 255 }
shop.SHORT = { 1, 0.35, 0.3 }
shop.BOX = { width = 584, height = 400 }
shop.TABS = { left = 12, right = 570, overlap = 10, top = 37 }
shop.HEADS = { size = 12, y = 74, price = 3, { "LEFT", 48 }, { "CENTER", 333 }, { "CENTER", 416 }, { "RIGHT", 541 } }
shop.LINE = { x = 10, width = 564, top = 82, foot = 342 }
shop.LIST = { x = 18, y = 86, pitch = 25, empty = 236 }
shop.ROW = { width = 540, height = 25, middle = 12, size = 14, name = 27, room = 250, count = 312, price = 440, wide = 26, bag = 532, sold = 0.5,
    band = { x = 20, y = 1, width = 520, height = 22, alpha = 214 / 255 } }
shop.ICON = { size = 20, y = 2 }
shop.COST = { icon = 18, gap = 2, between = 8 }
shop.PURSE = { size = 14, y = 22, gil = 510, coins = 540, x = 512, top = 6, pile = 32 }
shop.TOKEN = { size = 12, icon = 16, gap = 3, between = 10, height = 18 }
shop.PAGE = { size = 12, x = 292, y = 366, reach = 66, key = 22, arrow = 10, off = 0.35 }
shop.TOOLS = { size = 28, x = 18, y = 352, gap = 8, junk = 530, cost = 14 }
shop.ART = { bleed = 1.18, all = "SpellIcon-256x256-RepairAll", one = "SpellIcon-256x256-Repair", guild = "SpellIcon-256x256-RepairAllGuild",
    junk = "SpellIcon-256x256-SellJunk" }
shop.AMOUNT = 4
shop.BARRED = 0.4
shop.HIDDEN = { "Stock", "IconOverlay", "IconOverlay2", "searchOverlay", "ItemContextOverlay" }

local W, G, S, cursor = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.SlotCursor
local frame = nil
local skin = nil
local rows = {}
local tools = {}
local tabs = {}
local arrows = {}
local narrowed = false

local function ink(label, color, alpha)
    label:SetTextColor(color[1], color[2], color[3], alpha or 1)
end

local function newText(parent, justify, size, color)
    local label = W.label(parent, justify)
    W.font(label, size)
    ink(label, color)
    return label
end

local function hidePart(part)
    xiv.park(part, xiv.hiddenParent)
end

local function buying()
    return frame.selectedTab == shop.WARES
end

local function dressCost(name)
    local tokens = {}
    for index = 1, shop.COSTS do
        local token = _G[name .. "AltCurrencyFrameItem" .. index]
        token:SetNormalFontObject(skin.fonts.row)
        G.keepFromCursor(token)
        tokens[index] = token
    end
    return tokens
end

local function dockTip(button)
    cursor.dockBeside(skin.face, button, GameTooltip)
end

local function dressRow(index)
    local R, name = shop.ROW, "MerchantItem" .. index
    local item = _G[name]
    local button = item.ItemButton
    for _, part in ipairs({ item.SlotTexture, item.Name, _G[name .. "NameFrame"], _G[name .. "MoneyFrame"] }) do
        hidePart(part)
    end
    S.hideGameArt(button)
    S.parkKeys(button, shop.HIDDEN)
    item:SetSize(R.width, R.height)
    button:SetSize(R.width, R.height)
    button.IconQuestTexture:ClearAllPoints()
    button.IconQuestTexture:SetAllPoints(button.icon)

    local row = {
        item = item,
        button = button,
        icon = S.newRowIcon(button, button.icon),
        tokens = dressCost(name),
        band = W.band(button, R.band.alpha, W.GOLD_BAND),
        name = newText(button, "LEFT", R.size, shop.TEXT),
        count = newText(button, "CENTER", R.size, shop.TEXT),
        price = newText(button, "RIGHT", R.size, shop.TEXT),
        bag = newText(button, "RIGHT", R.size, shop.TEXT),
    }
    row.name:SetWidth(R.room)
    row.name:SetPoint("LEFT", button, "TOPLEFT", R.name, -R.middle)
    row.count:SetPoint("CENTER", button, "TOPLEFT", R.count, -R.middle)
    row.bag:SetPoint("RIGHT", button, "TOPLEFT", R.bag, -R.middle)

    W.layoutBand(row.band, button, R.band.x, R.band.y, R.band.width, R.band.height)
    W.showBand(row.band, false)
    button:HookScript("OnEnter", function()
        W.showBand(row.band, true)
    end)
    for _, script in ipairs({ "OnLeave", "OnHide" }) do
        button:HookScript(script, function()
            W.showBand(row.band, false)
        end)
    end
    hooksecurefunc(button, "UpdateTooltip", dockTip)
    return row
end

local function placeRow(row, index)
    local L = shop.LIST
    row.item:ClearAllPoints()
    row.item:SetPoint("TOPLEFT", skin.face, "TOPLEFT", L.x, -(L.y + (index - 1) * L.pitch))
    S.placeRowIcon(row.icon, row.button, shop.ICON.y, shop.ICON.size)
end

local function describeWare(id)
    local info, item = C_MerchantFrame.GetItemInfo(id), GetMerchantItemID(id)
    local owned = nil
    if info.currencyID then
        owned = C_CurrencyInfo.GetCurrencyInfo(info.currencyID).quantity
    elseif item then
        owned = C_Item.GetItemCount(item)
    end
    return { price = info.price, bare = info.hasExtendedCost and info.price <= 0, afford = CanAffordMerchantItem(id) ~= false,
        link = GetMerchantItemLink(id), owned = owned }
end

local function describeSold(id)
    local link, price = GetBuybackItemLink(id), select(3, GetBuybackItemInfo(id))
    return { price = price, bare = false, afford = price <= GetMoney(), link = link, owned = link and C_Item.GetItemCount(link) }
end

local function nameColor(link)
    return link and S.qualityColor(C_Item.GetItemQualityByID(link)) or shop.TEXT
end

local function softenTint(icon)
    local red, green = icon:GetVertexColor()
    if green == 0 then
        icon:SetVertexColor(red, shop.BARRED * red, shop.BARRED * red)
    end
end

local function priceShift()
    return xiv.setting("money") == "gil" and 0 or shop.ROW.wide
end

local function layoutCost(row, color, alpha)
    local C, R = shop.COST, shop.ROW
    local x = R.price + priceShift()
    for index = shop.COSTS, 1, -1 do
        local token = row.tokens[index]
        if token:IsVisible() then
            local icon = token:GetNormalTexture()
            ink(token.Text, color, alpha)
            token.Text:ClearAllPoints()
            token.Text:SetPoint("LEFT", token, "LEFT", 0, 0)
            icon:ClearAllPoints()
            icon:SetPoint("RIGHT", token, "RIGHT", 0, 0)
            icon:SetSize(C.icon, C.icon)

            local width = token.Text:GetStringWidth() + C.gap + C.icon
            token:SetSize(width, R.height)
            token:ClearAllPoints()
            token:SetPoint("RIGHT", row.button, "TOPLEFT", x, -R.middle)
            x = x - width - C.between
        end
    end
    return x
end

local function filled(row)
    return row.item:IsShown() and row.button:IsShown()
end

local function paintRow(row)
    if not filled(row) then
        return
    end

    local R, id = shop.ROW, row.button:GetID()
    local ware = buying() and describeWare(id) or describeSold(id)
    local stock = buying() and row.button.numInStock or shop.PLENTY
    local alpha = stock == 0 and R.sold or 1
    local cost = ware.afford and shop.TEXT or shop.SHORT
    softenTint(row.button.icon)
    S.paintRowIcon(row.icon, row.button.icon:GetTexture())

    local name = row.item.Name:GetText() or ""
    row.name:SetText(stock > 0 and name .. " (" .. stock .. ")" or name)
    ink(row.name, nameColor(ware.link), alpha)
    row.count:SetText(row.button.count)
    ink(row.count, shop.TEXT, alpha)
    row.bag:SetText(ware.owned or "")
    ink(row.bag, shop.TEXT, alpha)

    row.price:SetText(ware.bare and "" or xiv.Money.signed(ware.price, R.size, cost))
    ink(row.price, cost, alpha)
    row.price:ClearAllPoints()
    row.price:SetPoint("RIGHT", row.button, "TOPLEFT", layoutCost(row, cost, alpha), -R.middle)
end

local function layoutTokens(x)
    local T = shop.TOKEN
    for index = 1, shop.TOKENS do
        local token = _G["MerchantToken" .. index]
        if token and token:IsShown() then
            W.font(token.Count, T.size)
            ink(token.Count, shop.TEXT)
            token.Icon:ClearAllPoints()
            token.Icon:SetPoint("RIGHT", token, "RIGHT", 0, 0)
            token.Icon:SetSize(T.icon, T.icon)
            token.Count:SetSize(0, 0)
            token.Count:ClearAllPoints()
            token.Count:SetPoint("RIGHT", token.Icon, "LEFT", -T.gap, 0)

            local width = token.Count:GetStringWidth() + T.gap + T.icon
            token:SetSize(width, T.height)
            token:ClearAllPoints()
            token:SetPoint("RIGHT", skin.face, "TOPLEFT", x, -shop.PURSE.y)
            G.keepFromCursor(token)
            x = x - width - T.between
        end
    end
end

local function repairing()
    return buying() and CanMerchantRepair()
end

local function chooseRepairs()
    local shown, window = repairing(), xiv.Repairs.wanted()
    MerchantRepairAllButton:SetShown(shown and not window)
    MerchantRepairItemButton:SetShown(shown and not window)
    skin.opener:SetShown(shown and window)
end

local function paintRepairs()
    local cost, broken = GetRepairAllCost()
    local shown = repairing() and broken and cost > 0
    skin.repairs:SetShown(shown)
    if shown then
        local color = cost > GetMoney() and shop.SHORT or shop.SOFT
        skin.repairs:SetText(xiv.Money.signed(cost, shop.TOOLS.cost, color))
        ink(skin.repairs, color)
    end
end

local function paintPages()
    local shown = buying() and MerchantPageText:IsShown()
    for _, arrow in ipairs(arrows) do
        if arrow.button:IsShown() then
            arrow.button:SetShown(shown)
            arrow.button:SetAlpha(arrow.turns:IsEnabled() and 1 or shop.PAGE.off)
        end
    end
end

local function layoutHeads()
    local H = shop.HEADS
    for index, label in ipairs(skin.heads) do
        local point, x = H[index][1], H[index][2]
        label:ClearAllPoints()
        label:SetPoint(point, skin.face, "TOPLEFT", x + (index == H.price and priceShift() or 0), -H.y)
    end
end

local function openRows()
    local open = {}
    for _, row in ipairs(rows) do
        if filled(row) then
            open[#open + 1] = row.button
        end
    end
    return open
end

local function paintTools()
    local A, size = shop.ART, shop.TOOLS.size
    local game = xiv.setting("merchantIcons") == "wow"
    for index, name in ipairs({ "all", "one", "all", "guild", "junk" }) do
        local icon = tools[index].Icon
        if game then
            icon:SetTexCoord(0, 1, 0, 1)
            icon:SetAtlas(A[name])
            icon:SetSize(size * A.bleed, size * A.bleed)
        else
            W.setTool(icon, name)
            icon:SetSize(size, size)
        end
    end
end

local function layoutTools()
    local T, open = shop.TOOLS, {}
    local x = T.x
    chooseRepairs()
    for _, button in ipairs(tools) do
        if button:IsShown() then
            local junk = button == MerchantSellAllJunkButton
            button:SetSize(T.size, T.size)
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT", skin.face, "TOPLEFT", junk and T.junk or x, -T.y)
            if not junk then
                x = x + T.size + T.gap
            end
            open[#open + 1] = button
        end
    end

    skin.repairs:ClearAllPoints()
    skin.repairs:SetPoint("LEFT", skin.face, "TOPLEFT", x, -shop.PAGE.y)
    W.showSlices(skin.foot, #open > 0 or MerchantPageText:IsShown())
    return open
end

local function narrowRows()
    if narrowed or InCombatLockdown() then
        return
    end
    narrowed = true
    for _, row in ipairs(rows) do
        SmartNavigation_SetDirectionBufferThreshold(row.button, SMART_NAV_INPUT_DIRECTION.LEFT, 0)
        SmartNavigation_SetDirectionBufferThreshold(row.button, SMART_NAV_INPUT_DIRECTION.RIGHT, 0)
    end
end

local function linkCursor(list, below)
    local D = SMART_NAV_INPUT_DIRECTION
    narrowRows()
    for index, button in ipairs(list) do
        G.steerCursor(button, D.UP, list[index - 1] or true)
        G.steerCursor(button, D.DOWN, list[index + 1] or below[1] or true)
    end
    for index, button in ipairs(below) do
        G.steerCursor(button, D.UP, list[#list] or true)
        G.steerCursor(button, D.DOWN, true)
        G.steerCursor(button, D.LEFT, below[index - 1] or true)
        G.steerCursor(button, D.RIGHT, below[index + 1] or true)
    end
end

local function layoutTabs()
    for index, tab in ipairs(tabs) do
        G.paintTab(tab, index == frame.selectedTab, true)
    end
    G.layoutTabs(skin.face, tabs, shop.TABS)
end

function shop.showShoulders()
    local shown = frame.TabIndicators:IsShown() and not xiv.Repairs.shown()
    skin.left.frame:SetShown(shown)
    skin.right.frame:SetShown(shown)
    if shown then
        G.layoutShoulder(skin.left, "LEFT")
        G.layoutShoulder(skin.right, "RIGHT")
    end
end

local function same(entries)
    return entries
end

local function dressPrompts()
    if not skin.prompted and frame.footer and frame.footer.inputLegend then
        skin.prompted = true
        G.dressPrompts(skin, frame.footer.inputLegend, same)
    end
end

local function paint()
    for _, row in ipairs(rows) do
        paintRow(row)
    end
    layoutTokens(G.paintPurse(skin, shop.PURSE) - shop.TOKEN.between)
    paintRepairs()
end

local function arrange()
    if not frame:IsShown() then
        return
    end

    G.layout(skin, shop.BOX.width, shop.BOX.height, UnitName("npc"))
    G.rescale(frame, shop.PREFIX)
    for index, row in ipairs(rows) do
        placeRow(row, index)
    end
    if not repairing() then
        xiv.Repairs.close()
    end
    layoutHeads()
    paint()
    paintPages()
    layoutTabs()
    shop.showShoulders()
    dressPrompts()

    local open = openRows()
    skin.empty:SetShown(#open == 0)
    linkCursor(open, layoutTools())
end

local function dressTab(button, text)
    for _, region in ipairs({ button:GetRegions() }) do
        hidePart(region)
    end
    local tab = G.newTab(button)
    tab.label:SetText(text)
    button:HookScript("OnShow", layoutTabs)
    return tab
end

local function placeArrow(button, side)
    local P = shop.PAGE
    button:SetSize(P.key, P.key)
    button:ClearAllPoints()
    button:SetPoint("CENTER", skin.face, "TOPLEFT", P.x + side * P.reach, -P.y)
end

local function dressArrow(button, side)
    local size, part = shop.PAGE.arrow, xiv.MenuView.PARTS.drop
    for _, region in ipairs({ button:GetRegions() }) do
        region:SetAlpha(0)
    end
    local art = xiv.MenuView.draw.image(button, "ARTWORK", part, part.arrow)
    art:SetSize(size, size)
    art:SetPoint("CENTER")
    art:SetRotation(side * math.pi / 2)
    button:HookScript("OnEnter", function()
        art:SetVertexColor(1.25, 1.25, 1.25)
    end)
    button:HookScript("OnLeave", function()
        art:SetVertexColor(1, 1, 1)
    end)
    placeArrow(button, side)
    return { button = button, turns = button }
end

local function dressArrowKey(button, turns, side, key)
    G.fitKey(G.newKey(button, key), shop.PAGE.key)
    hooksecurefunc(button, "SetEnabled", function()
        button:GetNormalTexture():SetAlpha(0)
    end)
    placeArrow(button, side)
    return { button = button, turns = turns }
end

local function dressPages()
    local P = shop.PAGE
    arrows = {
        dressArrow(MerchantPrevPageButton, -1),
        dressArrow(MerchantNextPageButton, 1),
        dressArrowKey(MerchantPageTurnIndicatorLeft, MerchantPrevPageButton, -1, "PADDLEFT"),
        dressArrowKey(MerchantPageTurnIndicatorRight, MerchantNextPageButton, 1, "PADDRIGHT"),
    }
    W.font(MerchantPageText, P.size)
    ink(MerchantPageText, shop.SOFT)
    MerchantPageText:ClearAllPoints()
    MerchantPageText:SetPoint("CENTER", skin.face, "TOPLEFT", P.x, -P.y)
end

local function dressHeads()
    local H = shop.HEADS
    skin.heads = {}
    for index, text in ipairs({ tr("Item"), tr("Quantity"), tr("Price"), tr("Bag") }) do
        skin.heads[index] = newText(skin.face, H[index][1], H.size, shop.SOFT)
        skin.heads[index]:SetText(text)
    end
end

local function gameArt()
    local hidden = {}
    for _, region in ipairs({ frame:GetRegions() }) do
        if region ~= MerchantPageText then
            hidden[#hidden + 1] = region
        end
    end
    for _, part in ipairs({ frame.NineSlice, frame.PortraitContainer, frame.TitleContainer, frame.FrameGlow, frame.Inset,
        MerchantMoneyInset, MerchantMoneyBg, MerchantExtraCurrencyInset, MerchantExtraCurrencyBg, frame.TabIndicators }) do
        hidden[#hidden + 1] = part
    end
    return hidden
end

local function guildMoney()
    local limit, held = GetGuildBankWithdrawMoney(), GetGuildBankMoney()
    return limit == -1 and held or math.min(limit, held)
end

local function tipMoney(copper)
    GameTooltip:AddLine(xiv.Money.text(copper), 1, 1, 1)
end

local function repairTip(button)
    local cost, broken = GetRepairAllCost()
    local due = broken and cost or 0
    if due > 0 and xiv.setting("money") ~= "gil" then
        return
    end

    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip:SetText(REPAIR_ALL_ITEMS)
    if due > 0 then
        tipMoney(due)
    end
    if button == MerchantGuildBankRepairButton then
        GameTooltip:AddLine(GUILDBANK_REPAIR, nil, nil, nil, true)
        tipMoney(guildMoney())
        due = math.max(0, due - guildMoney())
        if due > 0 and due <= GetMoney() then
            GameTooltip:AddLine(GUILDBANK_REPAIR_PERSONAL, nil, nil, nil, true)
            tipMoney(due)
        end
    end
    if due > GetMoney() then
        GameTooltip:AddLine(GUILDBANK_REPAIR_INSUFFICIENT_FUNDS, RED_FONT_COLOR:GetRGB())
    end
    GameTooltip:Show()
end

local function newOpener()
    local button = CreateFrame("Button", nil, frame)
    button.Icon = button:CreateTexture(nil, "ARTWORK")
    button:SetScript("OnEnter", function()
        local cost, broken = GetRepairAllCost()
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetText(tr("Repairs"))
        if broken and cost > 0 then
            tipMoney(cost)
        end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    button:SetScript("OnClick", function()
        xiv.Repairs.open(skin)
    end)
    return button
end

local function dressTools()
    local size = shop.TOOLS.size
    skin.opener = newOpener()
    tools = { MerchantRepairAllButton, MerchantRepairItemButton, skin.opener, MerchantGuildBankRepairButton, MerchantSellAllJunkButton }
    for _, button in ipairs(tools) do
        S.dressTool(button, button.Icon, size)
        button:SetMotionScriptsWhileDisabled(true)
    end
    MerchantRepairAllButton:HookScript("OnEnter", repairTip)
    MerchantGuildBankRepairButton:HookScript("OnEnter", repairTip)
end

local function dress()
    local L, T = shop.LINE, shop.LIST
    skin = G.dress(frame, gameArt())
    skin.fonts = { row = G.newFont("XIVForeverShopFont", shop.ROW.size, shop.TEXT) }
    hidePart(MerchantBuyBackItem)
    hidePart(MerchantMoneyFrame)

    W.layoutLine(W.line(skin.face, "ARTWORK"), skin.face, L.x, L.top, L.width, 1)
    skin.foot = W.line(skin.face, "ARTWORK")
    W.layoutLine(skin.foot, skin.face, L.x, L.foot, L.width, 1)
    dressHeads()
    G.newPurse(skin, shop.PURSE)
    dressPages()
    dressTools()
    paintTools()
    for index = 1, shop.ROWS do
        rows[index] = dressRow(index)
    end

    skin.empty = newText(skin.face, "CENTER", shop.ROW.size, shop.FAINT)
    skin.empty:SetText(tr("There are no items to display."))
    skin.empty:SetPoint("CENTER", skin.face, "TOPLEFT", shop.BOX.width / 2, -T.empty)
    skin.repairs = newText(skin.face, "LEFT", shop.TOOLS.cost, shop.SOFT)

    tabs = { dressTab(MerchantFrameTab1, MERCHANT), dressTab(MerchantFrameTab2, BUYBACK) }
    skin.left = G.newShoulder(skin.face, "PADLSHOULDER")
    skin.right = G.newShoulder(skin.face, "PADRSHOULDER")
    for _, shoulder in ipairs({ skin.left, skin.right }) do
        shoulder.frame:SetFrameLevel(frame:GetFrameLevel() + 20)
    end
    frame.TabIndicators.LeftTabButton:EnableMouse(false)
    frame.TabIndicators.RightTabButton:EnableMouse(false)
    G.layoutPanel(skin, shop.BOX.width, shop.BOX.height)
end

local function repaint()
    if frame:IsShown() then
        paint()
    end
end

local function placeAmount(box)
    for _, row in ipairs(rows) do
        if box.owner == row.button then
            box:ClearAllPoints()
            box:SetPoint("TOP", row.button, "BOTTOM", 0, -shop.AMOUNT)
        end
    end
end

local function onRepairs()
    if frame:IsShown() then
        layoutTools()
        paintRepairs()
    end
end

function shop.apply()
    if skin then
        paintTools()
        arrange()
    end
end

function shop.needs()
    if xiv.setting("merchant") ~= "ffxiv" then
        return tr("Off while %1 is set to Default.", tr("Merchant"))
    end
    return nil
end

function shop.setup()
    if shop.needs() then
        return
    end
    frame = MerchantFrame
    dress()

    hooksecurefunc("MerchantFrame_Update", arrange)
    hooksecurefunc("MerchantFrame_UpdateRepairButtons", onRepairs)
    hooksecurefunc("MerchantFrame_UpdateItemQualityBorders", repaint)
    hooksecurefunc("MerchantItemButton_OnEnter", dockTip)
    hooksecurefunc(StackSplitFrame, "OpenStackSplitFrame", placeAmount)
    frame:HookScript("OnHide", xiv.Repairs.close)
    frame.TabIndicators:HookScript("OnShow", shop.showShoulders)
    frame.TabIndicators:HookScript("OnHide", shop.showShoulders)
    xiv.on("PLAYER_MONEY", repaint)
    xiv.on("UPDATE_INVENTORY_DURABILITY", repaint)
end

xiv.on("PLAYER_LOGIN", shop.setup)
