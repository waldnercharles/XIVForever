local _, xiv = ...

local recipes = {}
xiv.Recipes = recipes

recipes.ALL, recipes.FAVORITES, recipes.UNLEARNED = "all", "favorites", "unlearned"
recipes.SEASON = 9999
recipes.LOOSE = 0

recipes.craft = nil
recipes.learned = {}
recipes.unlearned = {}
recipes.byID = {}
recipes.categories = {}
recipes.favorites = 0
recipes.group = recipes.ALL
recipes.word = ""
recipes.rising = false
recipes.makeable = false

local places = {}

local function placeOf(id)
    local place = places[id]
    if not place then
        local info = C_TradeSkillUI.GetCategoryInfo(id)
        local root = info
        while root.parentCategoryID do
            root = C_TradeSkillUI.GetCategoryInfo(root.parentCategoryID)
        end
        place = { id = id, name = info.name, order = info.uiOrder, season = root.uiOrder == recipes.SEASON }
        places[id] = place
    end
    return place
end

local function byUse(a, b)
    if a.difficulty ~= b.difficulty then
        return a.difficulty < b.difficulty
    elseif a.limit ~= b.limit then
        return a.limit > b.limit
    elseif a.level ~= b.level then
        return a.level > b.level
    end
    return strcmputf8i(a.name, b.name) < 0
end

local function byLimit(a, b)
    if a.limit ~= b.limit then
        return a.limit < b.limit
    end
    return strcmputf8i(a.name, b.name) < 0
end

local function byOrder(a, b)
    if a.order ~= b.order then
        return a.order < b.order
    end
    return strcmputf8i(a.name, b.name) < 0
end

local function readCraft()
    local base = C_TradeSkillUI.GetBaseProfessionInfo()
    local linked, owner = C_TradeSkillUI.IsTradeSkillLinked()
    return { line = base.professionID, name = base.professionName, rank = base.skillLevel, most = base.maxSkillLevel, bonus = base.skillModifier,
        owner = linked and owner or nil, mine = not (linked or C_TradeSkillUI.IsTradeSkillGuild()) }
end

local function newEntry(info)
    return { id = info.recipeID, name = info.name, icon = info.icon, link = info.hyperlink, category = info.categoryID, level = info.itemLevel,
        limit = info.maxTrivialLevel, difficulty = info.relativeDifficulty, rising = info.canSkillUp, ups = info.numSkillUps, favorite = info.favorite,
        learned = info.learned, enchant = info.isEnchantingRecipe, many = info.canCreateMultiple, blocked = info.disabled, count = nil, folded = nil, plan = nil }
end

local function offered(info)
    return info.categoryID ~= recipes.LOOSE and not placeOf(info.categoryID).season
end

local function sortCategories(held)
    recipes.categories = {}
    for id in pairs(held) do
        recipes.categories[#recipes.categories + 1] = places[id]
    end
    table.sort(recipes.categories, byOrder)
end

function recipes.ready()
    return C_TradeSkillUI.IsTradeSkillReady() and not C_TradeSkillUI.IsDataSourceChanging() and C_TradeSkillUI.GetBaseProfessionInfo().professionID ~= 0
end

function recipes.gather()
    local craft = readCraft()
    if not recipes.craft or recipes.craft.line ~= craft.line then
        recipes.group, recipes.word = recipes.ALL, ""
    end
    recipes.craft = craft
    recipes.learned, recipes.unlearned, recipes.byID, recipes.favorites = {}, {}, {}, 0

    local held = {}
    for _, id in ipairs(C_TradeSkillUI.GetAllRecipeIDs()) do
        local info = C_TradeSkillUI.GetRecipeInfo(id)
        if info.learned or offered(info) then
            local entry = newEntry(info)
            recipes.byID[id] = entry
            table.insert(info.learned and recipes.learned or recipes.unlearned, entry)
            recipes.favorites = recipes.favorites + (info.favorite and 1 or 0)
        end
        if info.learned and info.categoryID ~= recipes.LOOSE then
            held[placeOf(info.categoryID).id] = true
        end
    end
    table.sort(recipes.learned, byUse)
    table.sort(recipes.unlearned, byLimit)
    sortCategories(held)
end

function recipes.forget()
    recipes.craft = nil
end

function recipes.recount()
    for _, entry in ipairs(recipes.learned) do
        entry.count = nil
    end
end

function recipes.count(entry)
    entry.count = entry.count or C_TradeSkillUI.GetCraftableCount(entry.id)
    return entry.count
end

local function named(entry, word)
    entry.folded = entry.folded or xiv.fold(entry.name)
    return string.find(entry.folded, word, 1, true) ~= nil
end

local function grouped(entry, group)
    return group == recipes.ALL or group == recipes.UNLEARNED or group == recipes.FAVORITES and entry.favorite or group == entry.category
end

function recipes.shown()
    local found, word, group = {}, xiv.fold(recipes.word), recipes.group
    local searching = word ~= ""
    for _, entry in ipairs(group == recipes.UNLEARNED and recipes.unlearned or recipes.learned) do
        local fits = grouped(entry, group)
        if searching then
            fits = named(entry, word)
        end
        if fits and recipes.rising then
            fits = entry.rising and entry.difficulty < Enum.TradeskillRelativeDifficulty.Trivial
        end
        if fits and (not recipes.makeable or recipes.count(entry) > 0) then
            found[#found + 1] = entry
        end
    end
    return found
end

function recipes.groupName()
    if recipes.group == recipes.ALL then
        return ALL
    elseif recipes.group == recipes.FAVORITES then
        return xiv.text("Favorites")
    elseif recipes.group == recipes.UNLEARNED then
        return xiv.text("Not learned")
    end
    return places[recipes.group].name
end

function recipes.plan(entry)
    if not entry.plan then
        local schematic, parts = C_TradeSkillUI.GetRecipeSchematic(entry.id, false), {}
        for _, slot in ipairs(schematic.reagentSlotSchematics) do
            if slot.required then
                parts[#parts + 1] = { item = slot.reagents[1].itemID, need = slot.quantityRequired }
            end
        end
        entry.plan = { output = schematic.outputItemID, least = schematic.quantityMin, most = schematic.quantityMax, parts = parts }
    end
    return entry.plan
end

function recipes.maker(item)
    for _, entry in ipairs(recipes.learned) do
        if recipes.plan(entry).output == item then
            return entry
        end
    end
    return nil
end
