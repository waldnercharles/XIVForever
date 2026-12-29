local _, xiv = ...

local groups = {}
xiv.ItemGroups = groups

groups.HEAD = { height = 24, gap = 5, x = 2, size = 12, base = 15, line = 17, color = { 238 / 255, 225 / 255, 197 / 255 } }
groups.EQUIPMENT = "equipment"
groups.JUNK = "junk"
groups.QUEST = Enum.ItemClass.Questitem
groups.OTHER = Enum.ItemClass.Miscellaneous
groups.ORDER = { groups.EQUIPMENT, Enum.ItemClass.Consumable, groups.QUEST, Enum.ItemClass.Tradegoods, Enum.ItemClass.Recipe,
    Enum.ItemClass.Projectile, Enum.ItemClass.Container, Enum.ItemClass.Key, groups.OTHER, groups.JUNK }
groups.CLASSES = {
    [Enum.ItemClass.Weapon] = groups.EQUIPMENT,
    [Enum.ItemClass.Armor] = groups.EQUIPMENT,
    [Enum.ItemClass.Gem] = Enum.ItemClass.Tradegoods,
    [Enum.ItemClass.Reagent] = Enum.ItemClass.Tradegoods,
    [Enum.ItemClass.ItemEnhancement] = Enum.ItemClass.Tradegoods,
    [Enum.ItemClass.Quiver] = Enum.ItemClass.Container,
}

local W, S = xiv.Window, xiv.ItemSlot
local known = {}
for _, group in ipairs(groups.ORDER) do
    known[group] = true
end

function groups.name(group)
    if group == groups.EQUIPMENT then
        return BAG_FILTER_EQUIPMENT
    elseif group == groups.JUNK then
        return BAG_FILTER_JUNK
    elseif group == groups.QUEST then
        return BAG_FILTER_QUEST_ITEMS
    elseif group == Enum.ItemClass.Consumable then
        return BAG_FILTER_CONSUMABLES
    end
    return (C_Item.GetItemClassInfo(group))
end

local function groupOf(button, item)
    if item.quality == Enum.ItemQuality.Poor then
        return groups.JUNK
    end
    local skin = S.skins[button]
    if C_Container.GetContainerItemQuestInfo(skin.bag, skin.id).isQuestItem then
        return groups.QUEST
    end
    local class = select(6, C_Item.GetItemInfoInstant(item.itemID))
    local group = groups.CLASSES[class] or class
    return known[group] and group or groups.OTHER
end

local function stacks(item)
    return (C_Item.GetItemMaxStackSizeByID(item.itemID) or 1) > 1
end

local function foldInto(first, button, amount)
    S.totals[first] = S.totals[first] + amount
    button:Hide()
end

function groups.fold(list)
    for _, button in ipairs(list) do
        S.totals[button] = nil
        button:Show()
    end
    if not xiv.setting("itemStacks") then
        return list
    end

    local first, kept = {}, {}
    for _, button in ipairs(list) do
        local item = S.item(button)
        local key = item and stacks(item) and item.itemID * 2 + (item.isBound and 1 or 0)
        if key and first[key] then
            foldInto(first[key], button, item.stackCount)
        else
            kept[#kept + 1] = button
            if key then
                first[key] = button
                S.totals[button] = item.stackCount
            end
        end
    end
    return kept
end

function groups.sort(list)
    local found, empty, first = {}, {}, {}
    for _, button in ipairs(list) do
        local item = S.item(button)
        if item then
            local group = groupOf(button, item)
            found[group] = found[group] or {}
            table.insert(found[group], button)
        else
            local _, family = C_Container.GetContainerNumFreeSlots(S.skins[button].bag)
            if first[family] then
                foldInto(first[family], button, 1)
            else
                first[family] = button
                S.totals[button] = 1
                empty[#empty + 1] = button
            end
        end
    end

    local sections = {}
    for _, group in ipairs(groups.ORDER) do
        if found[group] then
            sections[#sections + 1] = { name = groups.name(group), buttons = found[group] }
        end
    end
    if #empty > 0 then
        sections[#sections + 1] = { name = EMPTY, buttons = empty }
    end
    return sections
end

local function newHead(face)
    local H = groups.HEAD
    local head = { label = W.label(face), line = W.line(face, "ARTWORK") }
    W.font(head.label, H.size)
    head.label:SetTextColor(H.color[1], H.color[2], H.color[3])
    return head
end

local function placeHead(head, face, name, x, y, width)
    local H = groups.HEAD
    head.label:SetText(name)
    W.base(head.label, face, x + H.x, y + H.base, H.size)
    W.layoutLine(head.line, face, x, y + H.line, width, 1)
    head.label:Show()
    W.showSlices(head.line, true)
    head.used = true
end

local heads = {}
local function hideHeads(face, used)
    for index = used + 1, #(heads[face] or {}) do
        local head = heads[face][index]
        head.label:Hide()
        W.showSlices(head.line, false)
        head.used = false
    end
end

function groups.layout(sections, face, L)
    local H = groups.HEAD
    heads[face] = heads[face] or {}

    local y, half = L.top, nil
    for index, section in ipairs(sections) do
        local column, columns, top = 0, L.columns, y
        if #section.buttons <= S.BLOCK then
            columns = S.BLOCK
            if half then
                column, top, half = S.BLOCK, half, nil
            else
                half = y
            end
        end

        local grid = { margin = L.margin, gap = L.gap, top = top + H.height }
        for at, button in ipairs(section.buttons) do
            S.put(button, face, grid, column + (at - 1) % columns, math.floor((at - 1) / columns))
        end
        if top == y then
            y = S.depth(grid, math.ceil(#section.buttons / columns)) + H.gap
        end

        local left = S.left(L, column)
        heads[face][index] = heads[face][index] or newHead(face)
        placeHead(heads[face][index], face, section.name, left, top, S.left(L, column + columns - 1) + S.CELL - left)
    end
    hideHeads(face, #sections)
    return y - H.gap
end

local function covers(cover, label)
    return cover:GetLeft() < label:GetRight() and cover:GetRight() > label:GetLeft()
        and cover:GetBottom() < label:GetTop() and cover:GetTop() > label:GetBottom()
end

function groups.dodge(face, cover)
    for _, head in ipairs(heads[face] or {}) do
        if head.used then
            head.label:SetShown(not (cover and covers(cover, head.label)))
        end
    end
end

function groups.active()
    return xiv.setting("itemStacks") or xiv.setting("itemCategories")
end

function groups.clear(face)
    hideHeads(face, 0)
end
