local _, xiv = ...

local tr = xiv.text

local details = {}
xiv.RecipeDetails = details

details.BOX = { x = 514, y = 79, width = 376, height = 552 }
details.HEAD = { x = 4, y = 5, width = 372, height = 100, cap = 7, icon = { x = 14, y = 14, size = 40 }, name = { x = 62, y = 33, size = 14, width = 280 },
    star = { x = 348, y = 21, size = 22, off = 0.3 } }
details.ENCHANT = { name = 19, x = 62, y = 29, width = 280, leading = 3, lines = 3 }
details.STATS = { size = 12, left = 14, leftEnd = 156, right = 180, rightEnd = 368, upper = 71, lower = 87, chance = 354,
    mark = { x = 359, y = 64, w = 9, h = 14, drop = 16 } }
details.HAVE = { y = 120, left = 14, leftEnd = 152, right = 270, rightEnd = 368 }
details.TITLES = { y = 145, parts = 64, bags = 146 }
details.PARTS = { y = 153, height = 332, pitch = 47, pool = 8, least = 6, x = 8, width = 364 }
details.PART = { need = { x = 36, y = 27, size = 20.2 }, icon = { x = 44, y = 3, size = 40 }, bag = { x = 138, y = 18, size = 20.2 }, bank = { x = 138, y = 40, size = 12 },
    line = { x = 94, y = 30, width = 88 }, divider = { x = 190, y = 8, w = 8, h = 36 }, name = { x = 201, y = 26, size = 12, width = 160 },
    empty = { x = 42, y = 3, size = 40 }, band = { x = 186, y = 4, width = 176, height = 44 } }
details.AMOUNT = { x = 10, y = 485, width = 60, height = 28, pad = 8, most = 3 }
details.TARGET = { x = 10, y = 479, width = 362, height = 38, icon = { x = 2, y = 3, size = 32 }, name = { x = 44, size = 12, width = 310 }, band = 36 }
details.BUTTONS = { all = { x = 78, y = 485, width = 140 }, other = { x = 10, y = 525, width = 208 }, one = { x = 230, y = 521, width = 142 } }
details.DIGITS = xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf"
details.CHANCES = { [0] = xiv.sense("High", "chance"), xiv.sense("Medium", "chance"), xiv.sense("Low", "chance"), xiv.sense("None", "chance") }
details.ENOUGH = { 243 / 255, 204 / 255, 100 / 255 }
details.SHORT = { 204 / 255, 55 / 255, 55 / 255 }
details.NEED = { 162 / 255, 154 / 255, 135 / 255 }
details.DIM = { 0.5, 0.5, 0.5 }
details.HOLD = 0.5
details.SPEEDS = { { after = 20, step = 10 }, { after = 6, step = 5 }, { after = 0, step = 1 } }

details.amount = 1
details.target = nil

local W, G, S, L, recipes = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.RecipeList, xiv.Recipes
local host = nil
local pane = nil
local now = nil
local art = nil
local parts = {}
local pressed, repeats = 0, 0

local function label(justify, size, color, x, y, path)
    local text = W.text(pane, justify, size, color, path)
    text:SetPoint(justify, pane, "TOPLEFT", x, -y)
    return text
end

local function stat(left, right, y, name)
    local T = details.STATS
    local pair = { label = label("LEFT", T.size, L.FAINT, left, y), value = label("RIGHT", T.size, L.CREAM, right, y) }
    pair.label:SetText(name)
    return pair
end

local function write(pair, text, color)
    pair.label:SetShown(text ~= nil)
    pair.value:SetText(text or "")
    W.ink(pair.value, color or L.CREAM)
end

local function place(pair, left, right, y)
    pair.label:SetPoint("LEFT", pane, "TOPLEFT", left, -y)
    pair.value:SetPoint("RIGHT", pane, "TOPLEFT", right, -y)
end

local function cooldown(entry)
    local left, _, charges = C_TradeSkillUI.GetRecipeCooldown(entry.id)
    return left and (charges or 0) <= 0 and left or nil
end

local function bagged(item)
    return C_Item.GetItemCount(item)
end

local function banked(item)
    return C_Item.GetItemCount(item, true, false, true, true) - bagged(item)
end

local function targetFits(entry)
    local target = details.target
    return target ~= nil and C_Item.GetItemLocation(target.guid) ~= nil and C_TradeSkillUI.IsEnchantTargetValid(entry.id, target.guid)
end

local function possible(entry)
    return entry ~= nil and entry.learned and recipes.craft.mine and not entry.blocked and recipes.count(entry) > 0 and not cooldown(entry) and host.fits(entry)
end

function details.ready(entry)
    return possible(entry) and not host.busy()
end

local function most(entry)
    return entry.enchant and 1 or not entry.many and 1 or math.max(1, recipes.count(entry))
end

local function setAmount(amount)
    details.amount = math.max(1, math.min(amount, most(now)))
    art.amount:SetText(details.amount)
    art.amount:SetCursorPosition(0)
end

local function nudge(direction)
    local time = GetTime()
    repeats = time - pressed < details.HOLD and repeats + 1 or 0
    pressed = time
    for _, speed in ipairs(details.SPEEDS) do
        if repeats >= speed.after then
            setAmount(details.amount + direction * speed.step)
            break
        end
    end
    xiv.Sounds.tick()
    return true
end

function details.launch(entry, count)
    if not details.ready(entry) then
        return false
    elseif not entry.enchant then
        C_TradeSkillUI.CraftRecipe(entry.id, count)
        return true
    elseif targetFits(entry) then
        C_TradeSkillUI.CraftEnchant(entry.id, 1, nil, C_Item.GetItemLocation(details.target.guid))
        return true
    end
    return false
end

local function wanting(entry)
    if not details.ready(entry) then
        xiv.Sounds.blocked()
        return true
    elseif entry.enchant and not targetFits(entry) then
        details.pick()
        return true
    end
    return false
end

local function craft(count)
    if not wanting(now) and details.launch(now, count) then
        host.started(now, count)
    end
end

local function play()
    if not wanting(now) then
        xiv.Sounds.accept()
        xiv.Synthesis.open(host, now)
    end
end

function details.craft()
    art.amount:ClearFocus()
    if xiv.setting("synthesisGame") then
        play()
    else
        craft(details.amount)
    end
end

function details.other()
    art.amount:ClearFocus()
    if xiv.setting("synthesisGame") then
        craft(details.amount)
    else
        play()
    end
end

function details.otherName()
    return xiv.setting("synthesisGame") and tr("Quick Synthesis") or tr("Synthesis Minigame")
end

function details.all()
    if now and not now.enchant then
        craft(most(now))
    end
end

function details.canAll()
    return details.ready(now) and not now.enchant and most(now) > 1
end

function details.pick()
    xiv.EnchantTargets.open(host, now, art.target.button, function(target)
        details.target = target
        details.paint()
    end)
end

local function partOf(index)
    return now and recipes.plan(now).parts[index] or nil
end

function details.maker(part)
    local entry = recipes.maker(part.item)
    return entry ~= now and entry or nil
end

local function pressPart(row)
    local _, link = C_Item.GetItemInfo(row.part.item)
    if not InputUtil.IsGamepadUIEnabled() and IsModifiedClick() and HandleModifiedItemClick(link) then
        return
    end
    local maker = details.maker(row.part)
    if maker then
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        L.find(maker)
    end
end

local function newPart(index)
    local P, button = details.PART, CreateFrame("Button", nil, pane)
    local row = { button = button, part = nil, band = W.band(button, xiv.RowList.BAND, W.GOLD_BAND), picture = button:CreateTexture(nil, "BORDER"),
        need = W.text(button, "RIGHT", P.need.size, details.NEED, details.DIGITS), bag = W.text(button, "CENTER", P.bag.size, details.ENOUGH, details.DIGITS),
        bank = W.text(button, "CENTER", P.bank.size, L.FAINT), name = W.text(button, "LEFT", P.name.size, L.CREAM),
        divider = W.craft(button, "ARTWORK", "divider"), line = W.line(button, "ARTWORK"), empty = W.item(pane, "ARTWORK", "empty") }
    row.icon = S.newRowIcon(button, row.picture)
    row.need:SetPoint("RIGHT", button, "TOPLEFT", P.need.x, -P.need.y)
    row.bag:SetPoint("CENTER", button, "TOPLEFT", P.bag.x, -P.bag.y)
    row.bank:SetPoint("CENTER", button, "TOPLEFT", P.bank.x, -P.bank.y)
    row.name:SetPoint("LEFT", button, "TOPLEFT", P.name.x, -P.name.y)
    row.name:SetWidth(P.name.width)
    row.name:SetWordWrap(true)
    row.name:SetMaxLines(2)
    W.put(row.divider, button, P.divider.x, P.divider.y, P.divider.w, P.divider.h)
    W.layoutLine(row.line, button, P.line.x, P.line.y, P.line.width, 1)
    W.layoutBand(row.band, button, P.band.x, P.band.y, P.band.width, P.band.height)
    W.showBand(row.band, false)
    button:SetScript("OnEnter", function()
        W.showBand(row.band, true)
        host.focus("part", row.part)
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetItemByID(row.part.item)
        GameTooltip:Show()
        xiv.SlotCursor.dockBeside(host.face, button, GameTooltip)
    end)
    button:SetScript("OnLeave", function()
        W.showBand(row.band, false)
        GameTooltip:Hide()
    end)
    button:SetScript("OnClick", function()
        pressPart(row)
    end)
    parts[index] = row
end

local function below()
    if now.enchant then
        return art.target.button
    end
    return art.step:IsShown() and art.step or true
end

local function steerPart(row, index, count)
    local D = SMART_NAV_INPUT_DIRECTION
    G.steerCursor(row.button, D.UP, index > 1 and parts[index - 1].button or true)
    G.steerCursor(row.button, D.DOWN, index < count and parts[index + 1].button or below)
    G.steerCursor(row.button, D.LEFT, L.target)
    G.steerCursor(row.button, D.RIGHT, true)
end

local function paintPart(row, part, learned)
    local P, bag, bank = details.PART, bagged(part.item), banked(part.item)
    local enough = ItemUtil.GetCraftingReagentCount(part.item) >= part.need
    row.part = part
    row.need:SetText(part.need)
    row.bag:SetText(bag)
    row.bank:SetText(bank)
    row.name:SetText(C_Item.GetItemNameByID(part.item) or "")
    W.ink(row.bag, enough and details.ENOUGH or details.SHORT)
    W.ink(row.name, (enough or not learned) and L.CREAM or L.FAINT)
    S.placeRowIcon(row.icon, row.button, P.icon.y, P.icon.size, P.icon.x)
    row.picture:SetDesaturated(not enough)
    S.paintRowIcon(row.icon, C_Item.GetItemIconByID(part.item))
end

local function paintParts(entry)
    local P, R = details.PARTS, details.PART
    local list = recipes.plan(entry).parts
    local pitch = math.min(P.pitch, math.floor(P.height / math.max(#list, 1)))
    assert(#list <= P.pool)
    for index, row in ipairs(parts) do
        local y, part = P.y + (index - 1) * pitch, list[index]
        row.button:SetShown(part ~= nil)
        row.empty:SetShown(part == nil and index <= P.least)
        W.put(row.empty, pane, P.x + R.empty.x, y + R.empty.y, R.empty.size, R.empty.size)
        if part then
            W.put(row.button, pane, P.x, y, P.width, pitch)
            paintPart(row, part, entry.learned)
            steerPart(row, index, #list)
        end
    end
end

local function paintHead(entry)
    local H, E, T = details.HEAD, details.ENCHANT, details.STATS
    local upper = entry.enchant and T.lower or T.upper
    S.placeRowIcon(art.icon, art.item, 0, H.icon.size, 0)
    art.picture:SetDesaturated(not entry.learned)
    S.paintRowIcon(art.icon, entry.icon)
    art.name:SetPoint("LEFT", pane, "TOPLEFT", H.name.x, -(entry.enchant and E.name or H.name.y))
    art.name:SetText(entry.name)
    art.words:SetText(entry.enchant and C_TradeSkillUI.GetRecipeDescription(entry.id, {}) or "")
    place(art.limit, T.left, T.leftEnd, upper)
    place(art.chance, T.right, T.chance, upper)
    W.put(art.mark, pane, T.mark.x, T.mark.y + upper - T.upper, T.mark.w, T.mark.h)

    art.star:SetShown(entry.learned and recipes.craft.mine)
    art.star.art:SetDesaturated(not entry.favorite)
    art.star.art:SetAlpha(entry.favorite and 1 or H.star.off)

    local plan, tint = recipes.plan(entry), L.CHANCE[entry.difficulty]
    write(art.limit, entry.limit)
    write(art.chance, details.CHANCES[entry.difficulty], tint)
    art.mark:SetVertexColor(tint[1], tint[2], tint[3])
    write(art.level, not entry.enchant and entry.level > 0 and entry.level or nil)
    write(art.creates, not entry.enchant and (plan.least == plan.most and plan.least or plan.least .. "–" .. plan.most) or nil)
end

local function paintHave(entry)
    local plan, wait = recipes.plan(entry), cooldown(entry)
    write(art.craftable, entry.learned and recipes.count(entry) or "–", L.SOFT)
    write(art.bag, not wait and plan.output and bagged(plan.output) or nil, L.SOFT)
    art.wait:SetText(wait and wait > 0 and COOLDOWN_REMAINING .. " " .. SecondsToTime(wait) or "")
end

local function paintTarget(entry)
    local T, target = details.TARGET, art.target
    if not targetFits(entry) then
        details.target = nil
    end
    local chosen = details.target
    S.placeRowIcon(target.icon, target.button, T.icon.y, T.icon.size, T.icon.x)
    S.showRowIcon(target.icon, chosen ~= nil)
    target.empty:SetShown(chosen == nil)
    if chosen then
        S.paintRowIcon(target.icon, chosen.icon)
    end
    target.name:SetText(chosen and chosen.name or PROFESSIONS_ADD_ENCHANT)
    W.ink(target.name, chosen and (chosen.color or L.CREAM) or L.SOFT)
end

local function paintControls(entry)
    local mine, pad = entry.learned and recipes.craft.mine, InputUtil.IsGamepadUIEnabled()
    local counted = mine and not entry.enchant
    art.amount:SetShown(counted)
    art.amount:SetEnabled(not pad)
    art.step:SetShown(counted and pad)
    art.all.button:SetShown(counted)
    art.all.button:SetEnabled(details.canAll())
    art.one.button:SetShown(mine)
    art.one.button:SetEnabled(details.ready(entry))
    art.one.button:SetText(entry.enchant and CREATE_PROFESSION_ENCHANT or tr("Synthesize"))
    art.other.button:SetShown(mine)
    art.other.button:SetEnabled(details.ready(entry))
    art.other.button:SetText(details.otherName())
    art.target.button:SetShown(mine and entry.enchant)
    if mine and entry.enchant then
        paintTarget(entry)
    elseif counted and not art.amount:HasFocus() then
        setAmount(details.amount)
    end
end

function details.paint()
    pane:SetShown(now ~= nil)
    if now then
        paintHead(now)
        paintHave(now)
        paintParts(now)
        paintControls(now)
    end
end

function details.show(entry)
    if not entry or not now or entry.id ~= now.id then
        details.amount = 1
        art.amount:ClearFocus()
    end
    now = entry
    details.paint()
end

function details.first()
    if not now then
        return true
    end
    return partOf(1) and parts[1].button or below()
end

function details.aimAmount()
    if now and art.step:IsShown() then
        SmartNavigation:SetTargetButtonForFrame(host.frame, art.step)
    elseif now and art.target.button:IsShown() then
        SmartNavigation:SetTargetButtonForFrame(host.frame, art.target.button)
    end
end

local function newHead()
    local H, E, T, V = details.HEAD, details.ENCHANT, details.STATS, details.HAVE
    W.layoutInset(W.figureNine(pane, "BORDER", "panel", H.cap), pane, H.x, H.y, H.width, H.height, 1)
    art.item = CreateFrame("Button", nil, pane)
    W.put(art.item, pane, H.icon.x, H.icon.y, H.icon.size, H.icon.size)
    art.picture = art.item:CreateTexture(nil, "BORDER")
    art.icon = S.newRowIcon(art.item, art.picture)
    art.item:SetScript("OnEnter", function()
        L.tip(art.item, now)
    end)
    art.item:SetScript("OnLeave", GameTooltip_Hide)
    art.item:SetScript("OnClick", function()
        L.linked(now)
    end)
    G.keepFromCursor(art.item)

    art.star = CreateFrame("Button", nil, pane)
    W.put(art.star, pane, H.star.x, H.star.y, H.star.size, H.star.size)
    art.star.art = W.figure(art.star, "ARTWORK", "star")
    art.star.art:SetAllPoints(art.star)
    art.star:SetScript("OnEnter", function()
        GameTooltip:SetOwner(art.star, "ANCHOR_RIGHT")
        GameTooltip:SetText(now.favorite and REMOVE_FAVORITE_STATUS or ADD_FAVORITE_STATUS)
    end)
    art.star:SetScript("OnLeave", GameTooltip_Hide)
    art.star:SetScript("OnClick", function()
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        host.favor(now)
    end)
    G.keepFromCursor(art.star)

    art.name = label("LEFT", H.name.size, L.CREAM, H.name.x, H.name.y)
    art.name:SetWidth(H.name.width)
    art.words = W.text(pane, "LEFT", T.size, L.SOFT)
    art.words:SetPoint("TOPLEFT", pane, "TOPLEFT", E.x, -E.y)
    art.words:SetWidth(E.width)
    art.words:SetWordWrap(true)
    art.words:SetSpacing(E.leading)
    art.words:SetMaxLines(E.lines)
    art.limit, art.level = stat(T.left, T.leftEnd, T.upper, tr("Skill-ups until")), stat(T.left, T.leftEnd, T.lower, STAT_AVERAGE_ITEM_LEVEL)
    art.chance, art.creates = stat(T.right, T.chance, T.upper, tr("Skill-up chance")), stat(T.right, T.rightEnd, T.lower, tr("Creates"))
    art.mark = W.craft(pane, "ARTWORK", "chevron")
    art.craftable, art.bag = stat(V.left, V.leftEnd, V.y, tr("Craftable")), stat(V.right, V.rightEnd, V.y, tr("Bag"))
    art.bag.label:ClearAllPoints()
    art.bag.label:SetPoint("RIGHT", pane, "TOPLEFT", V.right, -V.y)
    art.wait = label("RIGHT", T.size, details.SHORT, V.rightEnd, V.y)
end

local function newTarget()
    local T, button = details.TARGET, CreateFrame("Button", nil, pane)
    local target = { button = button, band = W.band(button, xiv.RowList.BAND, W.GOLD_BAND), picture = button:CreateTexture(nil, "BORDER"),
        empty = W.item(button, "ARTWORK", "empty"), name = W.text(button, "LEFT", T.name.size, L.CREAM) }
    target.icon = S.newRowIcon(button, target.picture)
    W.put(button, pane, T.x, T.y, T.width, T.height)
    W.put(target.empty, button, T.icon.x, T.icon.y, T.icon.size, T.icon.size)
    W.layoutBand(target.band, button, T.band, 0, T.width - T.band, T.height)
    W.showBand(target.band, false)
    target.name:SetPoint("LEFT", button, "LEFT", T.name.x, 0)
    target.name:SetWidth(T.name.width)
    button:SetScript("OnEnter", function()
        W.showBand(target.band, true)
        host.focus("target")
        if details.target then
            GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(details.target.link)
            GameTooltip:Show()
            xiv.SlotCursor.dockBeside(host.face, button, GameTooltip)
        end
    end)
    button:SetScript("OnLeave", function()
        W.showBand(target.band, false)
        GameTooltip:Hide()
    end)
    button:SetScript("OnClick", function()
        xiv.Sounds.accept()
        details.pick()
    end)
    return target
end

local function lastPart()
    local count = #recipes.plan(now).parts
    return count > 0 and parts[count].button or true
end

local function newAmount()
    local A, D = details.AMOUNT, SMART_NAV_INPUT_DIRECTION
    local box, step = CreateFrame("EditBox", nil, pane), CreateFrame("Button", nil, pane)
    box:SetAutoFocus(false)
    box:SetNumeric(true)
    box:SetMaxLetters(A.most)
    box:SetJustifyH("RIGHT")
    xiv.Field.put(xiv.Field.new(box, A.pad, A.pad), pane, A.x, A.y, A.width, A.height)
    box:SetScript("OnEnterPressed", details.craft)
    box:SetScript("OnEscapePressed", box.ClearFocus)
    box:HookScript("OnEditFocusGained", box.HighlightText)
    box:HookScript("OnEditFocusLost", function()
        box:HighlightText(0, 0)
        setAmount(details.amount)
    end)
    box:SetScript("OnTextChanged", function(_, typed)
        if typed then
            details.amount = math.max(1, math.min(box:GetNumber(), most(now)))
        end
    end)
    box:SetScript("OnMouseWheel", function(_, delta)
        setAmount(details.amount + delta)
    end)
    G.keepFromCursor(box)

    W.put(step, pane, A.x, A.y, A.width, A.height)
    step:SetFrameLevel(box:GetFrameLevel() + 2)
    step:SetScript("OnEnter", function()
        host.focus("amount")
    end)
    step:SetScript("OnClick", details.craft)
    G.steerCursor(step, D.LEFT, function()
        return nudge(-1)
    end)
    G.steerCursor(step, D.RIGHT, function()
        return nudge(1)
    end)
    G.steerCursor(step, D.UP, lastPart)
    G.steerCursor(step, D.DOWN, L.target)
    return box, step
end

function details.build(crafting)
    local B, D, T, N = details.BOX, SMART_NAV_INPUT_DIRECTION, details.TITLES, details.BUTTONS
    host, art = crafting, {}
    pane = CreateFrame("Frame", nil, host.page)
    W.put(pane, host.page, B.x, B.y, B.width, B.height)
    newHead()
    label("CENTER", details.STATS.size, L.FAINT, T.parts, T.y):SetText(tr("Materials"))
    label("CENTER", details.STATS.size, L.FAINT, T.bags, T.y):SetText(tr("Bag / Bank"))
    for index = 1, details.PARTS.pool do
        newPart(index)
    end
    art.target = newTarget()
    G.steerCursor(art.target.button, D.UP, lastPart)
    G.steerCursor(art.target.button, D.LEFT, L.target)
    G.steerCursor(art.target.button, D.DOWN, true)
    G.steerCursor(art.target.button, D.RIGHT, true)
    art.amount, art.step = newAmount()
    art.all = G.newButton(pane, tr("Synthesize All"), N.all, false, details.all)
    art.other = G.newButton(pane, details.otherName(), N.other, false, details.other)
    art.one = G.newButton(pane, tr("Synthesize"), N.one, true, details.craft)
end
