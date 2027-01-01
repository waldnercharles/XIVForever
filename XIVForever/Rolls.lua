local _, xiv = ...

local tr = xiv.text

local rolls = {}
xiv.Rolls = rolls

rolls.PREFIX = "rolls"
rolls.FRAMES = 4
rolls.MOST = 16
rolls.LINGER = 5
rolls.GRACE = 5
rolls.VOTES = 10
rolls.NAMES = 4
rolls.WHITE = { 1, 1, 1 }
rolls.GOLD = { 243 / 255, 204 / 255, 100 / 255 }
rolls.RARITY = {
    [Enum.ItemQuality.Uncommon] = { 192 / 255, 1, 192 / 255 },
    [Enum.ItemQuality.Rare] = { 89 / 255, 144 / 255, 1 },
    [Enum.ItemQuality.Epic] = { 179 / 255, 140 / 255, 1 },
    [Enum.ItemQuality.Legendary] = { 1, 128 / 255, 0 },
}
rolls.FULL = { width = 470, height = 296, folded = 75, lift = 0, left = 46, foot = 220, close = { 446, 25 } }
rolls.FIT = { width = 356, folded = 56, lift = 22, side = 24, gap = 26, asking = 76, told = 34, step = 110, close = { 26, 27 } }
rolls.TITLE = { y = 50, size = 14 }
rolls.NAME = { y = 62, height = 32, middle = 78.5, text = 388, pad = 24, size = 18 }
rolls.TILE = { y = 98, pitch = 48, columns = 8, dark = { at = -10, size = 60 }, chosen = { at = -12, size = 64 },
    tick = { -2, -3, 22, 18 }, cross = { -2, -4, 22, 22 }, number = { x = 20, y = 20, size = 23 } }
rolls.TIMER = { size = 14, unit = { gap = -1, drop = 1.5, size = 12, sign = "s" }, bar = { drop = 1, width = 64, height = 16, from = 7, room = 50 },
    rings = { { r = 0.8, key = "glow", a = 0.3 }, { r = 1.7, key = "glow", a = 0.16 } },
    palette = { core = { 1, 1, 1 }, glow = { 229 / 255, 0, 79 / 255 } } }
rolls.STATUS = { size = 14, side = 24 }
rolls.BUTTON = { drop = 28, width = 100, glyph = 18, gap = 5, middle = 12 }
rolls.CHOICES = {
    { key = "PAD1", x = 67, vote = 1, field = "need", why = "whyNeed" },
    { key = "PAD3", x = 185, vote = 2, field = "greed", why = "whyGreed" },
    { key = "PAD2", x = 305, vote = 0, field = "pass", why = nil },
}
rolls.TRANSMOG = 4
rolls.SAMPLES = { 5191, 5193, 5192 }
rolls.SAMPLE_TIME = 60
rolls.PREVIEW = 3
rolls.LEVEL = 30

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot
local list = {}
local chosen = nil
local folded = false
local widest = 0
local sheet = nil
local pad = nil
local panel = nil
local tiles = {}
local seated = {}
local owed = {}
local aimed = nil
local sampledUntil = nil

function rolls.nameColor(quality)
    return rolls.RARITY[quality] or rolls.WHITE
end

function rolls.choose(roll)
    chosen = roll
end

function rolls.chosen()
    return chosen
end

function rolls.all()
    return list
end

local function find(field, value)
    for index, roll in ipairs(list) do
        if roll[field] == value then
            return roll, index
        end
    end
    return nil
end

function rolls.open()
    local count = 0
    for _, roll in ipairs(list) do
        if not roll.done then
            count = count + 1
        end
    end
    return count
end

local function nextOpen(from)
    for index = from, #list do
        if not list[index].done then
            return list[index]
        end
    end
    for index = from - 1, 1, -1 do
        if not list[index].done then
            return list[index]
        end
    end
    return nil
end

local function finished(roll, now)
    if not roll.done or (roll.holdUntil and roll.holdUntil > now) then
        return false
    end
    return not roll.vote or roll.decided or now > roll.ends + rolls.GRACE
end

local function timeLeft(id, time)
    local left = GetLootRollTimeLeft(id)
    return left > 0 and left < time and left or time
end

function rolls.add(id, time, key, now)
    if find("id", id) or #list == rolls.MOST then
        return
    end
    local icon, name, count, quality, _, need, greed, _, whyNeed, whyGreed, _, _, transmog = GetLootRollItemInfo(id)
    if not name then
        return
    end
    list[#list + 1] = {
        id = id, time = time, ends = now + timeLeft(id, time) / 1000, key = key, icon = icon, name = name, count = count, quality = quality, link = GetLootRollItemLink(id),
        need = need, greed = greed or transmog, transmog = transmog and not greed, pass = true,
        whyNeed = _G["LOOT_ROLL_INELIGIBLE_REASON" .. (whyNeed or "")], whyGreed = _G["LOOT_ROLL_INELIGIBLE_REASON" .. (whyGreed or "")],
        vote = nil, done = false, decided = false, number = nil, won = false, winner = nil, players = {}, waiting = {}, holdUntil = nil,
    }
    chosen = chosen or list[#list]
end

function rolls.clear()
    list, chosen, folded, widest, sampledUntil = {}, nil, false, 0, nil
end

local function fillSamples(now)
    for index, item in ipairs(rolls.SAMPLES) do
        local roll = list[index]
        if roll == nil then
            roll = { id = -index, time = rolls.SAMPLE_TIME * 1000, ends = now + rolls.SAMPLE_TIME, icon = C_Item.GetItemIconByID(item), count = 1,
                quality = Enum.ItemQuality.Rare, need = true, greed = true, pass = true, done = false, players = {}, waiting = {} }
            list[index] = roll
        end
        roll.name = C_Item.GetItemNameByID(item) or ""
    end
    chosen = list[1]
end

function rolls.settle(now)
    for _, roll in ipairs(list) do
        if not finished(roll, now) then
            return
        end
    end
    rolls.clear()
end

function rolls.tidy(now)
    local kept = {}
    for _, roll in ipairs(list) do
        if not finished(roll, now) then
            kept[#kept + 1] = roll
        elseif roll == chosen then
            chosen = nil
        end
    end
    list = kept
    if #list == 0 then
        rolls.clear()
    end
    chosen = chosen or nextOpen(1)
end

function rolls.voted(id, kind)
    local roll = find("id", id)
    if roll then
        roll.vote = kind ~= rolls.CHOICES[3].vote and kind or nil
    end
end

function rolls.finish(id)
    local roll, index = find("id", id)
    if not roll then
        return
    end
    roll.done = true
    if chosen == roll then
        chosen = nextOpen(index) or roll
    end
end

function rolls.result(id, number, now)
    local roll = find("id", id)
    if roll then
        roll.done, roll.number, roll.holdUntil = true, number, now + rolls.LINGER
    end
end

local function itemOf(link)
    return string.match(link, "item:(%d+)")
end

local function rolled(key, drop)
    local item = itemOf(drop.itemHyperlink)
    local roll = find("key", key)
    if roll and itemOf(roll.link) == item then
        return roll
    end
    for _, other in ipairs(list) do
        if not other.decided and not other.matched and itemOf(other.link) == item then
            return other
        end
    end
    return nil
end

local function tally(roll, drop)
    roll.players, roll.waiting = {}, {}
    for _, info in ipairs(drop.rollInfos) do
        local into = info.state == Enum.EncounterLootDropRollState.NoRoll and roll.waiting or roll.players
        into[#into + 1] = info
        if info.isSelf and info.roll and info.roll > 0 then
            roll.number = info.roll
        end
    end
end

function rolls.learn(key, drop, now)
    local roll = drop and rolled(key, drop)
    if not roll then
        return false
    end
    roll.key, roll.matched = key, true
    tally(roll, drop)
    if roll.decided or not (drop.winner or drop.allPassed) then
        return true
    end

    roll.decided, roll.winner = true, drop.winner
    roll.won = drop.winner ~= nil and drop.winner.isSelf == true
    if roll.vote then
        roll.holdUntil = now + rolls.LINGER
        if rolls.open() == 0 and not (chosen and chosen.won) then
            chosen = roll
        end
    end
    return true
end

local function who(info)
    return Ambiguate(info.playerName, "short")
end

local function waitingOn(roll)
    local names = {}
    for index, info in ipairs(roll.waiting) do
        names[index] = who(info)
    end
    return strtrim(LOOT_HISTORY_WAITING_ON) .. " " .. (#names > rolls.NAMES and #names or table.concat(names, ", "))
end

function rolls.status(roll)
    if not roll.done then
        return ""
    elseif roll.won then
        return tr("You won!")
    elseif roll.winner then
        local name, number = who(roll.winner), roll.winner.roll
        return tr("Won by %1", number and LOOT_HISTORY_CURRENT_WINNER:format(name, number) or name)
    elseif roll.decided then
        return LOOT_HISTORY_ALL_PASSED
    end
    return #roll.waiting > 0 and waitingOn(roll) or ""
end

local function vote(choice)
    if chosen and not chosen.done and not sampledUntil and chosen[choice.field] then
        RollOnLoot(chosen.id, choice.field == "greed" and chosen.transmog and rolls.TRANSMOG or choice.vote)
    end
end

local function voteText(info)
    local states = Enum.EncounterLootDropRollState
    local text = NEED
    if info.state == states.Pass then
        return LOOT_HISTORY_PASSED
    elseif info.state == states.Greed then
        text = GREED
    elseif info.state == states.Transmog then
        text = TRANSMOGRIFICATION
    end
    return info.roll and info.roll > 0 and text .. " " .. info.roll or text
end

local function addVotes(roll)
    for index = 1, math.min(#roll.players, rolls.VOTES) do
        local info = roll.players[index]
        local color, ink = RAID_CLASS_COLORS[info.playerClass] or HIGHLIGHT_FONT_COLOR, info.isWinner and rolls.GOLD or rolls.WHITE
        GameTooltip:AddDoubleLine(who(info), voteText(info), color.r, color.g, color.b, ink[1], ink[2], ink[3])
    end
end

local function showTip(tile)
    local roll = list[tile.index]
    if not roll or sampledUntil then
        return
    end
    GameTooltip:SetOwner(tile.button, "ANCHOR_RIGHT")
    if roll.done then
        GameTooltip:SetHyperlink(roll.link)
    else
        GameTooltip:SetLootRollItem(roll.id)
    end
    addVotes(roll)
    GameTooltip:Show()
    xiv.SlotCursor.dockBeside(panel.frame, tile.button, GameTooltip)
end

local function hideTip()
    GameTooltip:Hide()
end

local function paintTile(tile, roll)
    local button = tile.button
    button:SetShown(roll ~= nil and not folded)
    if not roll then
        return
    end
    button.icon:SetTexture(roll.icon)
    S.paintLoose(button, roll.quality, roll.done and 1 or roll.count)
    S.paintUpgrade(button, not roll.done and roll.link or nil)
    tile.dark:SetShown(roll.done)
    tile.tick:SetShown(roll.won)
    tile.cross:SetShown(roll.decided and roll.vote ~= nil and not roll.won)
    tile.chosen:SetShown(roll == chosen)
    tile.number:SetText(roll.done and roll.number or "")
end

local function paintChoice(choice, lit)
    local B, draw = rolls.BUTTON, xiv.MenuView.draw
    local skin, usable = choice.skin, chosen ~= nil and not chosen.done and chosen[choice.field] == true
    local button, label = skin.button, skin.button:GetFontString()
    button:SetShown(sheet.asking)
    if choice.field == "greed" then
        button:SetText(chosen and chosen.transmog and TRANSMOGRIFICATION or GREED)
    end
    button:SetEnabled(usable)

    local key = 0
    if lit then
        key = draw.setGlyph(choice.glyph, choice.key, B.glyph) + B.gap
        draw.placeGlyph(choice.glyph, button, (B.width - key - label:GetStringWidth()) / 2, B.middle, usable and 1 or G.PROMPT.dim)
    else
        draw.hideGlyph(choice.glyph)
    end
    label:ClearAllPoints()
    label:SetPoint("CENTER", button, "CENTER", key / 2, G.BUTTON.lift)
end

local function centerTimer()
    local T = rolls.TIMER
    local width = panel.seconds.fs:GetStringWidth() + T.unit.gap + panel.unit.fs:GetStringWidth()
    if width ~= panel.timerWidth then
        panel.timerWidth = width
        panel.seconds.fs:SetPoint("LEFT", panel.frame, "TOPLEFT", (sheet.width - width) / 2, -sheet.foot)
    end
end

local function bandWidth()
    return math.min(panel.name:GetStringWidth(), rolls.NAME.text) + 2 * rolls.NAME.pad
end

local function fitBand()
    local N, width = rolls.NAME, bandWidth()
    if width ~= panel.bandWidth then
        panel.bandWidth = width
        W.layoutSlices(panel.band, panel.frame, (sheet.width - width) / 2, N.y - sheet.lift, width, N.height, 1)
    end
end

local function paintTimer()
    local T, left = rolls.TIMER, chosen and chosen.ends - GetTime() or 0
    local running = left > 0 and not chosen.done and not folded
    xiv.GlowText.show(panel.seconds, running)
    xiv.GlowText.show(panel.unit, running)
    panel.bar:SetShown(running)
    panel.track:SetShown(running)
    if not running then
        return
    end

    local seconds = math.ceil(left)
    if seconds ~= panel.shown then
        panel.shown = seconds
        xiv.GlowText.set(panel.seconds, tostring(seconds))
    end
    centerTimer()
    local spec, rect = T.bar, W.DEALS.bar
    local width = spec.from + spec.room * left * 1000 / chosen.time
    panel.bar:SetWidth(width)
    panel.bar:SetTexCoord(rect[1] / W.DEALS_W, (rect[1] + width * W.TEXELS) / W.DEALS_W, rect[3] / W.DEALS_H, rect[4] / W.DEALS_H)
end

local function lit()
    return InputUtil.IsGamepadUIEnabled() and aimed ~= nil
end

local function fullSheet()
    local F = rolls.FULL
    return { width = F.width, height = folded and F.folded or F.height, lift = F.lift, left = F.left, foot = F.foot, close = F.close, asking = not folded }
end

local function fittedSheet()
    local F, T = rolls.FIT, rolls.TILE
    local span = math.min(#list, T.columns) * T.pitch - T.pitch + S.ICON
    widest = math.max(widest, bandWidth())
    local width = 2 * math.ceil(math.max(F.width, span + 2 * F.side, widest) / 2)
    local foot = T.y - F.lift + math.ceil(#list / T.columns) * T.pitch + F.gap
    local asking = rolls.open() > 0
    return { width = width, height = folded and F.folded or foot + (asking and F.asking or F.told), lift = F.lift, left = (width - span) / 2, foot = foot,
        close = { width - F.close[1], F.close[2] }, step = F.step, asking = asking and not folded }
end

local function placeTiles()
    local T = rolls.TILE
    for index, tile in ipairs(tiles) do
        local column, row = (index - 1) % T.columns, math.floor((index - 1) / T.columns)
        S.place(tile.button, panel.frame, sheet.left + column * T.pitch, T.y - sheet.lift + row * T.pitch)
    end
end

local function placeParts()
    local frame, middle, B, bar = panel.frame, sheet.width / 2, rolls.BUTTON, rolls.TIMER.bar
    W.layoutInset(panel.back, frame, 0, 0, sheet.width, sheet.height, 1)
    panel.title:SetPoint("CENTER", frame, "TOPLEFT", middle, -(rolls.TITLE.y - sheet.lift))
    panel.name:SetPoint("CENTER", frame, "TOPLEFT", middle, -(rolls.NAME.middle - sheet.lift))
    panel.status:SetPoint("CENTER", frame, "TOPLEFT", middle, -sheet.foot)
    panel.status:SetWidth(sheet.width - 2 * rolls.STATUS.side)
    panel.close:SetPoint("CENTER", frame, "TOPLEFT", sheet.close[1], -sheet.close[2])
    panel.track:SetPoint("TOPLEFT", frame, "TOPLEFT", middle - bar.width / 2, -(sheet.foot + bar.drop))
    panel.bar:SetPoint("TOPLEFT", frame, "TOPLEFT", middle - bar.width / 2, -(sheet.foot + bar.drop))
    for index, choice in ipairs(panel.choices) do
        local x = sheet.step and middle - B.width / 2 + (index - 2) * sheet.step or rolls.CHOICES[index].x
        choice.skin.button:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -(sheet.foot + B.drop))
    end
end

local function place()
    sheet = xiv.setting("rollsFit") and fittedSheet() or fullSheet()
    panel.frame:SetSize(sheet.width, sheet.height)
    panel.bandWidth, panel.timerWidth = nil, nil
    placeTiles()
    placeParts()
    if not panel.moving then
        G.place(panel.frame, rolls.PREFIX, sheet.width, sheet.height)
    end
end

local function freeCard(card)
    if not card.smartNavigationIgnored then
        return
    end
    if InCombatLockdown() then
        owed[card] = true
        return
    end
    for _, part in ipairs({ card:GetChildren() }) do
        SmartNavigation_MarkFrameIgnored(part)
    end
    SmartNavigation_ClearIgnoreStatus(card)
end

local function freeOwed()
    for card in pairs(owed) do
        freeCard(card)
    end
    owed = {}
end

local function seat()
    seated = {}
    pad.ScrollBox:ForEachFrame(function(card)
        local _, index = find("id", card.rollID)
        if index then
            seated[card] = list[index]
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", tiles[index].button, "TOPLEFT")
            card:SetSize(S.ICON, S.ICON)
        end
        freeCard(card)
    end)
end

local function paintName()
    panel.name:SetShown(not folded)
    W.showSlices(panel.band, not folded)
    if chosen then
        panel.name:SetText(chosen.name)
        W.ink(panel.name, rolls.nameColor(chosen.quality))
    end
end

local function paint()
    for index, tile in ipairs(tiles) do
        paintTile(tile, list[index])
    end
    for _, choice in ipairs(panel.choices) do
        paintChoice(choice, lit())
    end
    panel.title:SetText(tr("Claimable Items: %1/%2", rolls.open(), #list))
    panel.status:SetText(chosen and not folded and rolls.status(chosen) or "")
    W.ink(panel.status, chosen and chosen.won and rolls.GOLD or rolls.WHITE)
    fitBand()
    paintTimer()
end

local function wanted()
    return #list > 0 and (sampledUntil ~= nil or pad:IsShown() or rolls.open() == 0 or not InputUtil.IsGamepadUIEnabled())
end

function rolls.refresh()
    local shown = wanted()
    if shown then
        paintName()
        place()
        paint()
        seat()
    end
    panel.frame:SetShown(shown)
end

local function aim()
    local now = SmartNavigation.currentButton
    local roll = nil
    for card, seatedRoll in pairs(seated) do
        if card == now and xiv.Binds.uiFocused() then
            roll = seatedRoll
        end
    end
    if roll == aimed then
        return
    end
    aimed = roll
    if roll then
        chosen, folded = roll, false
    end
    rolls.refresh()
end

local function update()
    if sampledUntil and GetTime() > sampledUntil and not panel.moving then
        rolls.clear()
        rolls.refresh()
        return
    end
    aim()
    if #list > 0 and rolls.open() == 0 then
        rolls.settle(GetTime())
        if #list == 0 then
            rolls.refresh()
            return
        end
    end
    if sheet.step and bandWidth() > sheet.width then
        rolls.refresh()
    end
    fitBand()
    paintTimer()
end

local function newTile(index)
    local T = rolls.TILE
    local button = CreateFrame("Button", nil, panel.frame)
    button.icon = button:CreateTexture(nil, "BORDER")
    S.dress(button, panel.frame)

    local tile = { index = index, button = button, dark = W.deal(button, "OVERLAY", "rolled", 4), chosen = W.deal(button, "OVERLAY", "chosen", 5),
        tick = W.deal(button, "OVERLAY", "tick", 6), cross = W.deal(button, "OVERLAY", "cross", 6), number = W.text(button, "CENTER", T.number.size, rolls.WHITE, W.FONT_TITLE) }
    W.put(tile.dark, button, T.dark.at, T.dark.at, T.dark.size, T.dark.size)
    W.put(tile.chosen, button, T.chosen.at, T.chosen.at, T.chosen.size, T.chosen.size)
    W.put(tile.tick, button, T.tick[1], T.tick[2], T.tick[3], T.tick[4])
    W.put(tile.cross, button, T.cross[1], T.cross[2], T.cross[3], T.cross[4])
    tile.number:SetDrawLayer("OVERLAY", 7)
    tile.number:SetPoint("CENTER", button, "TOPLEFT", T.number.x, -T.number.y)

    button:SetScript("OnEnter", function()
        showTip(tile)
    end)
    button:SetScript("OnLeave", hideTip)
    button:SetScript("OnClick", function()
        chosen = list[index]
        rolls.refresh()
    end)
    return tile
end

local function choiceTip(choice)
    local reason = chosen and not chosen[choice.field] and choice.why and chosen[choice.why]
    if reason then
        GameTooltip:SetOwner(choice.skin.button, "ANCHOR_RIGHT")
        GameTooltip:SetText(reason, 1, 1, 1, 1, true)
        GameTooltip:Show()
    end
end

local function newChoice(spec, text)
    local B = rolls.BUTTON
    local button = CreateFrame("Button", nil, panel.frame)
    button:SetNormalFontObject("GameFontNormal")
    button:SetText(text)
    local choice = { field = spec.field, vote = spec.vote, why = spec.why, key = spec.key, skin = G.dressButton(button) }
    choice.glyph = xiv.MenuView.draw.makeGlyph(button)
    G.layoutButton(choice.skin, B.width)
    button:SetMotionScriptsWhileDisabled(true)
    button:SetScript("OnEnter", function()
        choiceTip(choice)
    end)
    button:SetScript("OnLeave", hideTip)
    button:SetScript("OnClick", function()
        vote(choice)
    end)
    return choice
end

local function newTimer()
    local T, glow, font = rolls.TIMER, xiv.GlowText, xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf"
    panel.track, panel.bar = W.deal(panel.frame, "ARTWORK", "track", 1), W.deal(panel.frame, "ARTWORK", "bar", 2)
    panel.track:SetSize(T.bar.width, T.bar.height)
    panel.bar:SetSize(T.bar.width, T.bar.height)
    panel.seconds = glow.new(panel.frame, font, T.size, T.rings, xiv.Appearance.NUMBER)
    panel.unit = glow.new(panel.frame, font, T.unit.size, T.rings, xiv.Appearance.NUMBER)
    glow.paint(panel.seconds, T.palette)
    glow.paint(panel.unit, T.palette)
    glow.set(panel.unit, T.unit.sign)
    panel.unit.fs:SetPoint("LEFT", panel.seconds.fs, "RIGHT", T.unit.gap, -T.unit.drop)
end

local function newClose()
    local close = CreateFrame("Button", nil, panel.frame)
    close:SetSize(W.CLOSE, W.CLOSE)
    G.lightRound(close, W.close(close, "ARTWORK"))
    close:SetScript("OnClick", function()
        if rolls.open() == 0 then
            rolls.clear()
        else
            folded = not folded
        end
        rolls.refresh()
    end)
    panel.close = close
end

local function makeMovable(frame)
    frame:SetMovable(true)
    frame:SetDontSavePosition(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function()
        panel.moving = true
        frame:StartMoving()
    end)
    frame:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        panel.moving = false
        xiv.store("rollsAt", xiv.Layout.nearest(frame))
        xiv.Layout.reanchor(rolls.PREFIX)
    end)
end

local function build()
    local frame, N, T = CreateFrame("Button", "XIVForeverRolls", UIParent), rolls.NAME, rolls.TITLE
    panel = { frame = frame, back = W.dealPanel(frame, "BACKGROUND"), band = W.dealBand(frame, "BORDER"), choices = {}, close = nil,
        title = W.text(frame, "CENTER", T.size, rolls.GOLD), name = W.text(frame, "CENTER", N.size, rolls.WHITE),
        status = W.text(frame, "CENTER", rolls.STATUS.size, rolls.WHITE), shown = nil, timerWidth = nil, bandWidth = nil, moving = false }
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:Hide()
    frame:SetScript("OnClick", function()
        folded = false
        rolls.refresh()
    end)
    frame:SetScript("OnUpdate", update)
    makeMovable(frame)
    xiv.Layout.add(rolls.PREFIX, frame)

    panel.name:SetWidth(N.text)
    newTimer()
    newClose()
    for index = 1, rolls.MOST do
        tiles[index] = newTile(index)
    end
    for index, text in ipairs({ NEED, GREED, PASS }) do
        panel.choices[index] = newChoice(rolls.CHOICES[index], text)
    end
    place()
end

local function showHints()
    G.dressJumps(pad)
    for _, name in ipairs(G.JUMPS.names) do
        local hint = pad[name]
        if hint then
            hint:SetIgnoreParentAlpha(true)
            hint:SetFrameStrata("HIGH")
            hint:SetFrameLevel(panel.frame:GetFrameLevel() + rolls.LEVEL)
            hint:ClearAllPoints()
            hint:SetPoint("CENTER", panel.frame, "BOTTOM", 0, 0)
        end
    end
end

local function ownedByPad()
    if GameTooltip:IsOwned(pad) then
        return true
    end
    for card in pairs(seated) do
        if GameTooltip:IsOwned(card) then
            return true
        end
    end
    return false
end

local function dockPadTip(_, id)
    local roll, index = find("id", id)
    if roll and panel.frame:IsShown() and ownedByPad() then
        addVotes(roll)
        xiv.SlotCursor.dockBeside(panel.frame, tiles[index].button, GameTooltip)
    end
end

local function hidePad()
    pad:SetAlpha(0)
    pad:EnableMouse(false)
    pad:ClearAllPoints()
    pad:SetPoint("TOPLEFT", panel.frame, "TOPLEFT")
    showHints()
    hooksecurefunc(pad, "DoFullRefresh", rolls.refresh)
    hooksecurefunc(pad.ScrollBox, "Update", seat)
    hooksecurefunc(GameTooltip, "SetLootRollItem", dockPadTip)
    pad:HookScript("OnShow", rolls.refresh)
    pad:HookScript("OnHide", rolls.refresh)
end

local function hideFrames()
    for index = 1, rolls.FRAMES do
        local frame = _G["GroupLootFrame" .. index]
        frame:SetAlpha(0)
        frame:ClearAllPoints()
        frame:SetPoint("TOP", UIParent, "BOTTOM", 0, -frame:GetHeight())
    end
end

local function rehydrate()
    rolls.clear()
    for _, id in ipairs(GetActiveLootRollIDs()) do
        rolls.add(id, C_Loot.GetLootRollDuration(id), nil, GetTime())
    end
    rolls.refresh()
end

function rolls.apply()
    if panel then
        rolls.refresh()
    end
end

function rolls.preview()
    if panel == nil then
        return
    end
    if #list == 0 or sampledUntil then
        sampledUntil = GetTime() + rolls.PREVIEW
        fillSamples(GetTime())
    end
    rolls.refresh()
end

function rolls.needs()
    if xiv.setting("rolls") ~= "ffxiv" then
        return tr("Change %1 from Default to use this setting.", tr("Loot rolls"))
    end
    return nil
end

function rolls.setup()
    if rolls.needs() then
        return
    end
    pad = GamepadGroupLootRollFrame
    build()
    hidePad()
    hideFrames()
    hooksecurefunc("GroupLootContainer_Update", hideFrames)
    hooksecurefunc("RollOnLoot", rolls.voted)

    xiv.on("START_LOOT_ROLL", function(_, id, time, key)
        if sampledUntil then
            rolls.clear()
        end
        rolls.tidy(GetTime())
        rolls.add(id, time, key, GetTime())
        folded = false
        rolls.refresh()
    end)
    xiv.on("CANCEL_LOOT_ROLL", function(_, id)
        rolls.finish(id)
        rolls.refresh()
    end)
    xiv.on("CANCEL_ALL_LOOT_ROLLS", function()
        rolls.clear()
        rolls.refresh()
    end)
    xiv.on("MAIN_SPEC_NEED_ROLL", function(_, id, number)
        rolls.result(id, number, GetTime())
        rolls.refresh()
    end)
    xiv.on("LOOT_HISTORY_UPDATE_DROP", function(_, encounter, key)
        if #list > 0 and rolls.learn(key, C_LootHistory.GetSortedInfoForDrop(encounter, key), GetTime()) then
            rolls.refresh()
        end
    end)
    xiv.on("PLAYER_REGEN_ENABLED", freeOwed)
    xiv.on("PLAYER_ENTERING_WORLD", rehydrate)
end

xiv.on("PLAYER_LOGIN", rolls.setup)
