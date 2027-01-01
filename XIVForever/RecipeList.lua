local _, xiv = ...

local tr = xiv.text

local recipeList = {}
xiv.RecipeList = recipeList

recipeList.SIDE = { x = 10, y = 79, width = 166, height = 552 }
recipeList.MIDDLE = { x = 182, y = 79, width = 328, height = 552 }
recipeList.BOX = { x = 0, y = 7, width = 166, height = 56, cap = 7 }
recipeList.HEADS = { size = 15, search = { x = 8, y = 20 }, extras = { x = 4, y = 89 }, recipes = { x = 4, y = 166 } }
recipeList.SEARCH = { x = 8, y = 31, width = 152, height = 28 }
recipeList.EXTRAS = { x = 0, y = 102, width = 160, height = 42, thumb = 160, thumbWidth = 1, step = 21 }
recipeList.PILLS = { x = 6, y = 185, width = 78, icon = 20, left = 29, top = 4 }
recipeList.GROUPS = { x = 0, y = 226, width = 158, height = 315, thumb = 159, thumbWidth = 6, step = 21 }
recipeList.GROUP = { row = 21, text = 18, size = 12, room = 136, band = { plate = "row", cap = 16, x = 4, y = 0, width = 152, height = 21 } }
recipeList.HEADER = { x = 2, y = 4, width = 314, height = 25, cap = 7, text = 12, right = 302, middle = 12, size = 12 }
recipeList.VIEW = { x = 2, y = 38, width = 316, height = 396, thumb = 320, thumbWidth = 8, step = 36 }
recipeList.ROW = { height = 36, icon = { x = 2, y = 2, size = 30 }, name = { x = 40, y = 11, size = 14, right = 296, gap = 6 }, note = { y = 26, size = 12 },
    count = { x = 292, y = 26, size = 12 }, mark = { x = 302, y = 5, w = 9, h = 14 }, star = { x = 288, y = 3, size = 14 },
    band = { x = 34, y = 0, width = 282, height = 36 } }
recipeList.NEEDS = { head = { x = 7, y = 466 }, x = 6, text = 26, y = 477, pitch = 18, mark = 18, size = 12, most = 4, line = { x = 180, y = 528, width = 335 } }
recipeList.EMPTY = { y = 180, size = 14, width = 260 }
recipeList.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
recipeList.WHITE = { 1, 1, 1 }
recipeList.SOFT = { 0.8, 0.8, 0.8 }
recipeList.FAINT = { 160 / 255, 160 / 255, 160 / 255 }
recipeList.NOTE = { 157 / 255, 131 / 255, 91 / 255 }
recipeList.CHANCE = { [0] = { 1, 128 / 255, 64 / 255 }, { 1, 1, 0 }, { 64 / 255, 191 / 255, 64 / 255 }, { 0.5, 0.5, 0.5 } }

recipeList.search = nil

local W, G, S, R, recipes = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.RowList, xiv.Recipes
local side, middle = nil, nil
local extras, groups, rows = nil, nil, nil
local pills = nil
local header = nil
local needs = nil
local empty = nil
local host = nil
local chosen = nil
local spot = 1
local lastOf = {}

local function none() end

local function panel(face, box)
    local frame = CreateFrame("Frame", nil, face)
    W.put(frame, face, box.x, box.y, box.width, box.height)
    return frame
end

local function head(frame, place, text)
    local H = recipeList.HEADS
    local label = W.text(frame, "LEFT", H.size, recipeList.FAINT)
    xiv.ClassBadge.letters(label, H.size, text)
    label:SetPoint("LEFT", frame, "TOPLEFT", place.x, -place.y)
end

local function groupLook()
    local P = recipeList.GROUP
    return { row = P.row, head = 0, gap = 0, bar = { x = 0, width = 1 }, band = P.band, tip = none,
        new = function(slot)
            slot.label = W.text(slot.button, "LEFT", P.size, recipeList.CREAM)
            slot.label:SetPoint("LEFT", slot.button, "TOPLEFT", P.text, -P.row / 2)
            slot.label:SetWidth(P.room)
        end,
        paint = function(slot, entry)
            slot.label:SetText(entry.name)
        end,
        light = function(slot, on)
            W.ink(slot.label, on and recipeList.WHITE or recipeList.CREAM)
        end,
        enter = function()
            host.focus("group")
        end,
        click = function(slot)
            recipeList.turn(slot.entry.group)
        end }
end

function recipeList.linked(entry)
    return IsModifiedClick() and HandleModifiedItemClick(entry.link)
end

function recipeList.tip(button, entry)
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip:SetRecipeResultItem(entry.id)
    GameTooltip:Show()
    xiv.SlotCursor.dockBeside(host.face, button, GameTooltip)
end

local function newRecipe(slot)
    local L, button = recipeList.ROW, slot.button
    slot.picture = button:CreateTexture(nil, "BORDER")
    slot.icon = S.newRowIcon(button, slot.picture)
    slot.name = W.text(button, "LEFT", L.name.size, recipeList.CREAM)
    slot.note = W.text(button, "LEFT", L.note.size, recipeList.NOTE)
    slot.count = W.text(button, "RIGHT", L.count.size, recipeList.SOFT)
    slot.mark = W.craft(button, "ARTWORK", "chevron")
    slot.star = W.figure(button, "ARTWORK", "star")
    slot.name:SetPoint("LEFT", button, "TOPLEFT", L.name.x, -L.name.y)
    slot.note:SetPoint("LEFT", button, "TOPLEFT", L.name.x, -L.note.y)
    slot.count:SetPoint("RIGHT", button, "TOPLEFT", L.count.x, -L.count.y)
    W.put(slot.mark, button, L.mark.x, L.mark.y, L.mark.w, L.mark.h)
    W.put(slot.star, button, L.star.x - L.star.size, L.star.y, L.star.size, L.star.size)
end

local function paintRecipe(slot, entry)
    local L, count, tint = recipeList.ROW, entry.learned and recipes.count(entry) or 0, recipeList.CHANCE[entry.difficulty]
    S.placeRowIcon(slot.icon, slot.button, L.icon.y, L.icon.size, L.icon.x)
    slot.picture:SetDesaturated(not entry.learned)
    S.paintRowIcon(slot.icon, entry.icon)
    slot.note:SetText(tr("Skill-ups until %1", entry.limit))
    slot.count:SetText(count > 0 and "x " .. count or "")
    slot.mark:SetVertexColor(tint[1], tint[2], tint[3])
    slot.star:SetShown(entry.favorite)
    slot.name:SetWidth((entry.favorite and L.star.x - L.star.size - L.name.gap or L.name.right) - L.name.x)
    slot.name:SetText(entry.name)
    W.ink(slot.name, entry.learned and recipeList.CREAM or recipeList.FAINT)
end

local function paintNeeds()
    local N, list = recipeList.NEEDS, chosen and host.needs(chosen) or {}
    needs.head:SetShown(#list > 0)
    for index, row in ipairs(needs.rows) do
        local need = list[index]
        row.mark:SetShown(need ~= nil)
        row.label:SetText(need and need.name or "")
        if need then
            W.setCraft(row.mark, need.met and "check" or "never")
            W.ink(row.label, need.met and recipeList.CREAM or recipeList.FAINT)
        end
    end
    assert(#list <= N.most)
end

recipeList.paintNeeds = paintNeeds

local function choose(entry)
    chosen = entry
    if entry then
        spot = entry.order
        lastOf[recipes.craft.line] = entry.id
    end
    R.choose(rows, entry)
    paintNeeds()
    host.show(entry)
end

function recipeList.chosen()
    return chosen
end

local recipeLook = { row = recipeList.ROW.height, head = 0, gap = 0, bar = { x = 0, width = 1 }, band = recipeList.ROW.band, new = newRecipe,
    paint = paintRecipe,
    enter = function(slot)
        host.focus("recipe")
        if InputUtil.IsGamepadUIEnabled() and slot.entry ~= chosen then
            choose(slot.entry)
        end
    end,
    tip = function(slot)
        recipeList.tip(slot.button, slot.entry)
    end,
    click = function(slot)
        if InputUtil.IsGamepadUIEnabled() then
            host.craft()
        elseif not recipeList.linked(slot.entry) then
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            choose(slot.entry)
        end
    end }

local function fillGroups()
    local list = { { group = recipes.ALL, name = ALL } }
    for _, category in ipairs(recipes.categories) do
        list[#list + 1] = { group = category.id, name = category.name }
    end
    return R.fill(extras, { { group = recipes.FAVORITES, name = tr("Favorites") }, { group = recipes.UNLEARNED, name = tr("Not learned") } })
        , R.fill(groups, list)
end

local function markGroup()
    for _, list in ipairs({ extras, groups }) do
        local found = nil
        for _, entry in ipairs(list.entries) do
            if entry.group == recipes.group then
                found = entry
            end
        end
        R.choose(list, found)
    end
end

local function paintPills()
    local P = recipeList.PILLS
    for index, on in ipairs({ recipes.rising, recipes.makeable }) do
        local part, name = pills.parts[index], index == 1 and "stairs" or "cart"
        xiv.Segments.light(part, on)
        W.setCraft(part.icon, on and name .. "On" or name)
        W.put(part.icon, part.button, P.left, P.top, P.icon, P.icon)
    end
end

local function emptyText()
    if recipes.word ~= "" then
        return tr("No recipe matches your search.")
    elseif recipes.rising or recipes.makeable then
        return tr("No recipe here passes the filters.")
    elseif recipes.group == recipes.FAVORITES then
        return tr("You have no favorite recipes yet.")
    end
    return tr("There are no recipes here.")
end

function recipeList.refresh()
    local moreExtras, moreGroups = fillGroups()
    local moreRows = R.fill(rows, recipes.shown())
    markGroup()
    paintPills()
    header.name:SetText(recipes.word ~= "" and "\"" .. recipes.word .. "\"" or recipes.groupName())
    header.count:SetText(rows.count)
    empty:SetText(rows.count == 0 and emptyText() or "")

    local last = recipes.byID[lastOf[recipes.craft.line]]
    choose(last and R.holds(rows, last) and last or R.nearest(rows, spot))
    R.tip(rows)
    return moreExtras or moreGroups or moreRows
end

function recipeList.aim()
    R.aim(rows, host.frame)
end

local function restart()
    spot = 1
    lastOf[recipes.craft.line] = nil
    xiv.ListView.scroll(rows.view, 0)
    host.refill()
end

function recipeList.turn(group)
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    recipes.group = group
    if recipes.word ~= "" then
        recipeList.search:SetText("")
    end
    restart()
    recipeList.aim()
end

function recipeList.find(entry)
    if not R.holds(rows, entry) then
        recipes.group, recipes.rising, recipes.makeable = entry.learned and recipes.ALL or recipes.UNLEARNED, false, false
        recipeList.search:SetText("")
    end
    lastOf[recipes.craft.line] = entry.id
    host.refill()
    R.reveal(rows, entry)
    recipeList.aim()
end

local function toggle(filter)
    recipes[filter] = not recipes[filter]
    PlaySound(recipes[filter] and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    host.refill()
end

function recipeList.target()
    if not chosen then
        return true
    end
    R.reveal(rows, chosen)
    return R.button(rows, chosen)
end

local function groupTarget()
    local list = extras.chosen and extras or groups
    R.reveal(list, list.chosen)
    return R.button(list, list.chosen)
end

local function newPills()
    local P = recipeList.PILLS
    pills = xiv.Segments.new(side, { function()
        toggle("rising")
    end, function()
        toggle("makeable")
    end })
    xiv.Segments.layout(pills, P.x, P.y, { P.width, P.width })

    local D, tips = SMART_NAV_INPUT_DIRECTION, { TRADESKILL_FILTER_HAS_SKILL_UP, CRAFT_IS_MAKEABLE }
    for index, part in ipairs(pills.parts) do
        part.icon = W.craft(part.button, "OVERLAY", "stairs")
        part.button:SetScript("OnEnter", function()
            host.focus("group")
            GameTooltip:SetOwner(part.button, "ANCHOR_RIGHT")
            GameTooltip:SetText(tips[index])
        end)
        part.button:SetScript("OnLeave", GameTooltip_Hide)
        G.steerCursor(part.button, D.UP, function()
            return R.button(extras, extras.picks[extras.count])
        end)
        G.steerCursor(part.button, D.DOWN, function()
            return R.button(groups, groups.picks[1])
        end)
        G.steerCursor(part.button, D.LEFT, index == 2 and pills.parts[1].button or true)
        G.steerCursor(part.button, D.RIGHT, index == 1 and pills.parts[2].button or recipeList.target)
    end
end

local function newSearch()
    local P, box = recipeList.SEARCH, CreateFrame("EditBox", nil, side, "SearchBoxTemplate")
    recipeList.search = box
    xiv.Field.put(xiv.Field.search(box), side, P.x, P.y, P.width, P.height)
    box:HookScript("OnTextChanged", function()
        if box:GetText() ~= recipes.word then
            recipes.word = box:GetText()
            restart()
        end
    end)
    G.keepFromCursor(box)
end

local function newNeeds(face)
    local N = recipeList.NEEDS
    W.layoutLine(W.line(face, "ARTWORK"), face, N.line.x, N.line.y, N.line.width, 1)
    needs = { head = W.text(middle, "LEFT", N.size, recipeList.FAINT), rows = {} }
    needs.head:SetPoint("LEFT", middle, "TOPLEFT", N.head.x, -N.head.y)
    needs.head:SetText(REQUIREMENTS)
    for index = 1, N.most do
        local row, y = { mark = W.craft(middle, "ARTWORK", "check"), label = W.text(middle, "LEFT", N.size, recipeList.CREAM) }, N.y + (index - 1) * N.pitch
        W.put(row.mark, middle, N.x, y, N.mark, N.mark)
        row.label:SetPoint("LEFT", middle, "TOPLEFT", N.text, -(y + N.mark / 2))
        needs.rows[index] = row
    end
end

local function newHeader()
    local H = recipeList.HEADER
    W.layoutInset(W.figureNine(middle, "BORDER", "panel", H.cap), middle, H.x, H.y, H.width, H.height, 1)
    header = { name = W.text(middle, "LEFT", H.size, recipeList.WHITE), count = W.text(middle, "RIGHT", H.size, recipeList.WHITE) }
    header.name:SetPoint("LEFT", middle, "TOPLEFT", H.x + H.text, -(H.y + H.middle))
    header.count:SetPoint("RIGHT", middle, "TOPLEFT", H.x + H.right, -(H.y + H.middle))
end

function recipeList.build(crafting)
    local B, H, E = recipeList.BOX, recipeList.HEADS, recipeList.EMPTY
    host = crafting
    side, middle = panel(host.page, recipeList.SIDE), panel(host.page, recipeList.MIDDLE)
    W.layoutInset(W.figureNine(side, "BORDER", "panel", B.cap), side, B.x, B.y, B.width, B.height, 1)
    head(side, H.search, tr("Recipe Search"))
    head(side, H.extras, tr("Extras"))
    head(side, H.recipes, tr("Recipes"))
    newSearch()
    newHeader()
    newNeeds(host.page)
    empty = W.text(middle, "CENTER", E.size, recipeList.FAINT)
    empty:SetWidth(E.width)
    empty:SetWordWrap(true)
    empty:SetPoint("CENTER", middle, "TOPLEFT", recipeList.MIDDLE.width / 2, -E.y)

    local upper, lower = panel(side, recipeList.EXTRAS), panel(side, recipeList.GROUPS)
    local function inside(box)
        return { x = 0, y = 0, width = box.width, height = box.height, thumb = box.thumb, thumbWidth = box.thumbWidth, step = box.step }
    end
    extras, groups = R.new(upper, inside(recipeList.EXTRAS), groupLook()), R.new(lower, inside(recipeList.GROUPS), groupLook())
    rows = R.new(middle, recipeList.VIEW, recipeLook)
    newPills()
    extras.below, groups.above = pills.parts[1].button, pills.parts[1].button
    extras.right, groups.right = recipeList.target, recipeList.target
    rows.left = groupTarget
    rows.right = host.beyond
end
