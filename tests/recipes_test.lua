local dir = arg[1]
local failed = false

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

local CATEGORIES = {
    [1] = { name = "Bandages", uiOrder = 2 },
    [2] = { name = "Curatives", uiOrder = 1 },
    [8] = { name = "Season", uiOrder = 9999 },
    [9] = { name = "Runes", uiOrder = 1, parentCategoryID = 8 },
}
local RECIPES = {
    { recipeID = 11, name = "Linen Bandage", categoryID = 1, itemLevel = 1, maxTrivialLevel = 60, relativeDifficulty = 3, canSkillUp = true, learned = true, favorite = false },
    { recipeID = 12, name = "Heavy Linen Bandage", categoryID = 1, itemLevel = 20, maxTrivialLevel = 100, relativeDifficulty = 1, canSkillUp = true, learned = true, favorite = true },
    { recipeID = 13, name = "Anti-Venom", categoryID = 2, itemLevel = 16, maxTrivialLevel = 150, relativeDifficulty = 0, canSkillUp = false, learned = true, favorite = false },
    { recipeID = 14, name = "Wool Bandage", categoryID = 1, itemLevel = 23, maxTrivialLevel = 150, relativeDifficulty = 0, canSkillUp = true, learned = false, favorite = false },
    { recipeID = 15, name = "Rune of Healing", categoryID = 9, itemLevel = 1, maxTrivialLevel = 1, relativeDifficulty = 3, canSkillUp = false, learned = false, favorite = false },
    { recipeID = 16, name = "Obsidian Bar", categoryID = 0, itemLevel = 1, maxTrivialLevel = 330, relativeDifficulty = 0, canSkillUp = false, learned = false, favorite = false },
}
local COUNTS = { [11] = 4, [12] = 2, [13] = 0, [16] = 0 }
local plans = 0
local line = 129

ALL = "All"
Enum = { TradeskillRelativeDifficulty = { Optimal = 0, Medium = 1, Easy = 2, Trivial = 3 } }
function strcmputf8i(a, b)
    a, b = a:lower(), b:lower()
    return a < b and -1 or a > b and 1 or 0
end
C_TradeSkillUI = {
    GetCategoryInfo = function(id) return CATEGORIES[id] end,
    GetBaseProfessionInfo = function() return { professionID = line, professionName = "First Aid", skillLevel = 80, maxSkillLevel = 150, skillModifier = 0 } end,
    IsTradeSkillLinked = function() return false end,
    IsTradeSkillGuild = function() return false end,
    GetAllRecipeIDs = function() return { 11, 12, 13, 14, 15, 16 } end,
    GetRecipeInfo = function(id) return RECIPES[id - 10] end,
    GetCraftableCount = function(id) return COUNTS[id] end,
    GetRecipeSchematic = function(id)
        plans = plans + 1
        return { outputItemID = id + 100, quantityMin = 1, quantityMax = 1, reagentSlotSchematics = {
            { required = true, quantityRequired = 2, reagents = { { itemID = 2589 } } },
            { required = false, quantityRequired = 1, reagents = { { itemID = 1 } } },
        } }
    end,
}

local xiv = { text = function(word) return word end, fold = string.lower }
assert(loadfile(dir .. "/Recipes.lua"))("XIVForever", xiv)
local recipes = xiv.Recipes

local function names()
    local found = {}
    for _, entry in ipairs(recipes.shown()) do
        found[#found + 1] = entry.id
    end
    return table.concat(found, " ")
end

recipes.gather()
eq("the best skill-ups come first", names(), "13 12 11")
eq("categories follow the game's order", recipes.categories[1].name .. " " .. recipes.categories[2].name, "Curatives Bandages")
eq("one favorite", recipes.favorites, 1)
eq("the season's recipes stay out", recipes.byID[15], nil)
eq("and so does one the game files nowhere, as Mining has", recipes.byID[16], nil)
RECIPES[6].learned = true
recipes.gather()
eq("unless you know it", names(), "16 13 12 11")
eq("without a category of its own", #recipes.categories, 2)
RECIPES[6].learned = false
recipes.gather()

recipes.group = 1
eq("a category shows its own recipes", names(), "12 11")
recipes.group = recipes.FAVORITES
eq("the favorites", names(), "12")
recipes.group = recipes.UNLEARNED
eq("the recipes not learned", names(), "14")
eq("their heading", recipes.groupName(), "Not learned")

recipes.group = 2
recipes.word = "LINEN"
eq("a search looks in every category", names(), "12 11")
recipes.word = ""
recipes.group = recipes.ALL
recipes.rising = true
eq("the skill-up filter", names(), "12")
recipes.rising, recipes.makeable = false, true
eq("the materials filter", names(), "12 11")
COUNTS[13] = 1
recipes.recount()
eq("new materials count after a recount", names(), "13 12 11")

local plan = recipes.plan(recipes.byID[11])
eq("a plan lists the required materials only", #plan.parts, 1)
eq("the amount needed", plan.parts[1].need, 2)
recipes.plan(recipes.byID[11])
eq("a plan is read once", plans, 1)
eq("the recipe that makes an item", recipes.maker(112).id, 12)
eq("no recipe makes it", recipes.maker(5), nil)

recipes.group, recipes.word = 1, "linen"
recipes.gather()
eq("the same profession keeps its group", recipes.group, 1)
line = 185
recipes.gather()
eq("another profession starts at all recipes", recipes.group .. recipes.word, "all")

if failed then
    os.exit(1)
end
print("ok")
