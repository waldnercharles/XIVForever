local _, xiv = ...

local tr = xiv.text

local trade = {}
xiv.Trade = trade

trade.PREFIX = "trade"
trade.SLOTS = 7
trade.UNTRADED = 7
trade.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
trade.SOFT = { 0.8, 0.8, 0.8 }
trade.CHANGED = { 0.6, 0.9, 0.4 }
trade.BOX = { width = 380, height = 316 }
trade.SHIFT = { x = 107, y = 57.5 }
trade.SLOT = { x = 29, pitch = 44, apart = 307 }
trade.LINE = { x = 18, y = 146 }
trade.NAME = { x = 31, y = 164, size = 14, width = 318 }
trade.NOTE = { right = 348, size = 12, gap = 8, width = 200 }
trade.NEVER = { width = 28, height = 24, empty = { 6.25, 6.75, 0.6 }, held = { -6, -5, 1 }, shade = { x = 1, y = 1 }, dark = { at = -10, size = 60, alpha = 0.75 } }
trade.PILE = { x = 83, size = 31.7 }
trade.MONEY = { size = 12, gil = 278, room = 88, coin = 13, inset = 4, gap = 2, none = 0.45 }
trade.BUTTON = { y = 271, width = 100, left = 29, right = 251 }
trade.ACCEPT = { x = 12, width = 36, height = 32, text = 43, drop = 17, size = 18, word = "OK",
    rings = { { r = 0.8, key = "glow", a = 0.3 }, { r = 1.7, key = "glow", a = 0.16 } },
    palette = { core = { 1, 1, 1 }, glow = { 117 / 255, 187 / 255, 0 } } }
trade.SIDES = {
    mine = { item = "TradePlayerItem", slots = 52, note = 103, accept = 111, money = 128.5 },
    theirs = { item = "TradeRecipientItem", slots = 178, note = 229, accept = 233, money = 251.5 },
}
trade.COINS = { x = 11, y = 61, height = 20, { "Gold", 0, 62, "coin-gold" }, { "Silver", 72, 35, "coin-silver" }, { "Copper", 117, 35, "coin-copper" } }
trade.NEAR = { coins = { 1, 1, 1, 2, 3, 3, 3 }, slots = { 3, 4, 5 }, buttons = { 1, 1, 1, 1, 2, 2, 2 }, ends = { 2, 7 } }
trade.HIDDEN = { "RecipientOverlay", "TradeHighlightPlayer", "TradeHighlightRecipient", "TradeHighlightPlayerEnchant",
    "TradeHighlightRecipientEnchant", "TradePlayerItemsInset", "TradePlayerEnchantInset", "TradePlayerInputMoneyInset",
    "TradeRecipientItemsInset", "TradeRecipientEnchantInset", "TradeRecipientMoneyInset", "TradeRecipientMoneyBg",
    "TradeRecipientMoneyFrame", "TradePlayerNameText", "TradeFramePlayerNameText", "TradeFrameRecipientNameText" }

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot
local frame = nil
local skin, page = nil, nil
local mine, theirs = nil, nil

local function readMine(id)
    local name, texture, count, quality, enchantment = GetTradePlayerItemInfo(id)
    return name, texture, count, quality, enchantment
end

local function readTheirs(id)
    local name, texture, count, quality, _, enchantment = GetTradeTargetItemInfo(id)
    return name, texture, count, quality, enchantment
end

local function paintNote(side, name, enchantment)
    local N, held = trade.NEVER, name ~= nil
    local at = held and N.held or N.empty
    W.put(side.never, side.slots[trade.UNTRADED], at[1], at[2], N.width, N.height)
    side.never:SetAlpha(at[3])
    W.put(side.shade, side.slots[trade.UNTRADED], at[1] + N.shade.x, at[2] + N.shade.y, N.width, N.height)
    side.shade:SetAlpha(at[3])
    side.shade:SetShown(held)
    side.dark:SetShown(held)
    side.note:SetShown(held)
    side.change:SetShown(held)
    if held then
        if GameTooltip:IsOwned(side.spot) then
            GameTooltip:Hide()
        end
        side.change:SetText(enchantment or TRADEFRAME_NOT_MODIFIED_TEXT)
        W.ink(side.change, enchantment and trade.CHANGED or trade.SOFT)
    end
end

local function paintSlot(side, id)
    local name, texture, count, quality, enchantment = side.read(id)
    if texture then
        S.paintLoose(side.slots[id], quality, count)
    else
        S.paintEmpty(side.slots[id])
    end
    if id == trade.UNTRADED then
        paintNote(side, name, enchantment)
    end
end

local function writeGil(label, copper)
    label:SetText(xiv.Money.text(copper))
    label:SetTextScale(1)
    label:SetTextScale(math.min(1, trade.MONEY.room / label:GetStringWidth()))
end

local function paintMoney()
    local gil = xiv.setting("money") == "gil" and xiv.setting("tradeGil")
    local offered, wanted = GetPlayerTradeMoney(), GetTargetTradeMoney()
    for side, copper in pairs({ [mine] = offered, [theirs] = wanted }) do
        side.pile:SetShown(gil)
        side.gil:SetShown(gil)
        writeGil(side.gil, copper)
    end
    for index, count in ipairs({ math.floor(wanted / 10000), math.floor(wanted / 100) % 100, wanted % 100 }) do
        page.coins[index]:SetText(BreakUpLargeNumbers(count))
        page.coins[index]:SetAlpha(count > 0 and 1 or trade.MONEY.none)
    end
end

local function paintAccept(playerState, targetState)
    for side, state in pairs({ [mine] = playerState, [theirs] = targetState }) do
        side.check:SetShown(state == 1)
        xiv.GlowText.show(side.ok, state == 1)
    end
end

local function open()
    G.layout(skin, trade.BOX.width, trade.BOX.height, TRADE)
    G.rescale(frame, trade.PREFIX)
    page.name:SetText(GetUnitName("NPC"))
    for id = 1, trade.SLOTS do
        paintSlot(mine, id)
        paintSlot(theirs, id)
    end
    paintMoney()
    paintAccept(0, 0)
end

local function pick(list, order)
    local picked = {}
    for index, at in ipairs(order) do
        picked[index] = list[at]
    end
    return picked
end

local function linkCursor()
    local near, coins = trade.NEAR, {}
    for index, coin in ipairs(trade.COINS) do
        coins[index] = _G["TradePlayerInputMoneyFrame" .. coin[1]]
    end
    local buttons = { TradeFrameTradeButton, TradeFrameCancelButton }
    local coinsBySlot = pick(coins, near.coins)
    G.linkRow(mine.slots, {}, coinsBySlot)
    G.linkRow(coins, pick(mine.slots, near.slots), pick(theirs.slots, near.slots))
    G.linkRow(theirs.slots, coinsBySlot, pick(buttons, near.buttons))
    G.linkRow(buttons, pick(theirs.slots, near.ends), {})
end

local function dockTip(button)
    if GameTooltip:IsOwned(button) then
        xiv.SlotCursor.dockBeside(skin.face, button, GameTooltip)
    end
end

local function explain(button, spot)
    if button.hasItem then
        return
    end
    local soft = trade.SOFT
    GameTooltip:SetOwner(spot, "ANCHOR_RIGHT")
    GameTooltip:SetText(TRADEFRAME_ENCHANT_SLOT_LABEL, 1, 1, 1)
    GameTooltip:AddLine(tr("An item here stays with its owner. Use this slot to have it enchanted or unlocked."), soft[1], soft[2], soft[3], true)
    GameTooltip:Show()
    xiv.SlotCursor.dockBeside(skin.face, button, GameTooltip)
end

local function newNever(side, button)
    local D = trade.NEVER.dark
    side.dark = W.deal(button, "OVERLAY", "rolled", 4)
    W.put(side.dark, button, D.at, D.at, D.size, D.size)
    side.dark:SetAlpha(D.alpha)
    side.shade = W.deal(button, "OVERLAY", "never", 5)
    side.shade:SetVertexColor(0, 0, 0)
    side.never = W.deal(button, "OVERLAY", "never", 6)
    side.spot = CreateFrame("Frame", nil, skin.face)
    side.spot:SetAllPoints(button)
    button:HookScript("OnEnter", function()
        explain(button, side.spot)
    end)
end

local function newSide(place, read)
    local side = { slots = {}, read = read }
    for id = 1, trade.SLOTS do
        local item = _G[place.item .. id]
        local button = _G[place.item .. id .. "ItemButton"]
        for _, region in ipairs({ item:GetRegions() }) do
            region:SetAlpha(0)
        end
        S.dress(button, skin.face)
        for _, script in ipairs({ "OnEnter", "OnUpdate" }) do
            button:HookScript(script, dockTip)
        end
        S.place(button, skin.face, id == trade.UNTRADED and trade.SLOT.apart or trade.SLOT.x + (id - 1) * trade.SLOT.pitch, place.slots)
        side.slots[id] = button
    end

    newNever(side, side.slots[trade.UNTRADED])

    local N, A, M = trade.NOTE, trade.ACCEPT, trade.MONEY
    side.note = W.text(skin.face, "RIGHT", N.size, trade.SOFT)
    side.note:SetText(TRADEFRAME_ENCHANT_SLOT_LABEL)
    side.note:SetPoint("RIGHT", skin.face, "TOPLEFT", N.right, -place.note)
    side.change = W.text(skin.face, "RIGHT", N.size, trade.CHANGED)
    side.change:SetWidth(N.width)
    side.change:SetPoint("RIGHT", side.note, "LEFT", -N.gap, 0)

    side.check = W.deal(skin.face, "ARTWORK", "check")
    W.put(side.check, skin.face, A.x, place.accept, A.width, A.height)
    side.ok = xiv.GlowText.new(skin.face, xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf", A.size, A.rings, xiv.Appearance.NUMBER)
    xiv.GlowText.paint(side.ok, A.palette)
    xiv.GlowText.set(side.ok, A.word)
    side.ok.fs:SetPoint("LEFT", skin.face, "TOPLEFT", A.text, -(place.accept + A.drop))

    side.pile = G.pile(skin.face, trade.PILE.size)
    side.pile:SetPoint("LEFT", skin.face, "TOPLEFT", trade.PILE.x, -place.money)
    side.gil = W.text(skin.face, "LEFT", M.size, trade.CREAM)
    side.gil:SetPoint("LEFT", skin.face, "TOPLEFT", M.gil, -place.money)
    return side
end

local function newCoins(y)
    local M, C, counts = trade.MONEY, trade.COINS, {}
    for index, coin in ipairs(C) do
        local art, count = skin.face:CreateTexture(nil, "ARTWORK"), W.text(skin.face, "RIGHT", M.size, trade.CREAM)
        art:SetAtlas(coin[4])
        art:SetSize(M.coin, M.coin)
        art:SetPoint("RIGHT", skin.face, "TOPLEFT", trade.SHIFT.x + C.x + coin[2] + coin[3] - M.inset, -y)
        count:SetPoint("RIGHT", art, "LEFT", -M.gap, 0)
        counts[index] = count
    end
    return counts
end

local function placeButton(button, x)
    G.layoutButton(G.dressButton(button), trade.BUTTON.width)
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", skin.face, "TOPLEFT", x, -trade.BUTTON.y)
end

local function hideArt()
    for _, name in ipairs(trade.HIDDEN) do
        local part = frame[name] or _G[name]
        if part then
            part:SetAlpha(0)
        end
    end
end

local function dress()
    local N, L = trade.NAME, trade.LINE
    skin = G.dress(frame, G.frameArt(frame))
    G.addTitleLine(skin)
    G.shift(skin, trade.SHIFT.x, trade.SHIFT.y)
    hideArt()

    mine = newSide(trade.SIDES.mine, readMine)
    theirs = newSide(trade.SIDES.theirs, readTheirs)
    W.layoutLine(W.line(skin.face, "ARTWORK"), skin.face, L.x, L.y - W.LINE_H / 2, trade.BOX.width - 2 * L.x, 1)

    page = { name = W.text(skin.face, "LEFT", N.size, trade.CREAM), coins = newCoins(trade.SIDES.theirs.money) }
    page.name:SetWidth(N.width)
    page.name:SetPoint("LEFT", skin.face, "TOPLEFT", N.x, -N.y)

    TradeFrameTradeButton.WarningIcon:SetAlpha(0)
    placeButton(TradeFrameTradeButton, trade.BUTTON.left)
    placeButton(TradeFrameCancelButton, trade.BUTTON.right)
end

local function lendSpots()
    local C = trade.COINS
    for _, coin in ipairs(C) do
        local spot = CreateFrame("Frame", nil, frame)
        spot:SetSize(coin[3], C.height)
        spot:SetPoint("TOPLEFT", frame, "TOPLEFT", C.x + coin[2], -C.y)
        xiv.WindowCursor.standFor(_G["TradePlayerInputMoneyFrame" .. coin[1]], spot)
    end
end

function trade.apply()
    if skin and frame:IsShown() then
        G.rescale(frame, trade.PREFIX)
        paintMoney()
    end
end

function trade.needs()
    if xiv.setting("trade") ~= "ffxiv" then
        return tr("Change %1 from Default to use this setting.", tr("Trade"))
    end
    return nil
end

function trade.gilNeeds()
    if not trade.needs() and xiv.setting("money") ~= "gil" then
        return tr("Change %1 from %2 to use this setting.", tr("Money"), tr("Gold, silver, copper"))
    end
    return trade.needs()
end

function trade.setup()
    frame = TradeFrame
    lendSpots()
    if trade.needs() then
        return
    end
    dress()
    linkCursor()

    hooksecurefunc("TradeFrame_Update", open)
    hooksecurefunc("TradeFrame_UpdatePlayerItem", function(id)
        paintSlot(mine, id)
    end)
    hooksecurefunc("TradeFrame_UpdateTargetItem", function(id)
        paintSlot(theirs, id)
    end)
    hooksecurefunc("TradeFrame_SetAcceptState", paintAccept)
    xiv.on("PLAYER_TRADE_MONEY", paintMoney)
    xiv.on("TRADE_MONEY_CHANGED", paintMoney)
end

xiv.on("PLAYER_LOGIN", trade.setup)
