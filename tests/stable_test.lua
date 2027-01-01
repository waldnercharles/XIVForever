local dir = arg[1]
local failed = false

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

local SPELLS = {
    [1] = { "Bite", 1 }, [2] = { "Bite", 8 }, [3] = { "Bite", 56 },
    [4] = { "Dash", 30 }, [5] = { "Dash", 40 },
    [6] = { "Claw", 1 },
}
C_Spell = {
    GetSpellName = function(spell) return SPELLS[spell][1] end,
    GetSpellLevelLearned = function(spell) return SPELLS[spell][2] end,
}

local xiv = { text = function(word) return word end }
assert(loadfile(dir .. "/StablePage.lua"))("XIVForever", xiv)
local page = xiv.StablePage

local function told(level, abilities)
    local found = {}
    for _, lesson in ipairs(page.lessons({ level = level, petAbilities = abilities })) do
        found[#found + 1] = lesson.name .. " " .. lesson.spell
    end
    return table.concat(found, ", ")
end

eq("each ability shows the best rank the pet can learn", told(20, { 1, 2, 3, 4, 5, 6 }), "Bite 2, Dash 4, Claw 6")
eq("the order of the ranks does not matter", told(20, { 5, 3, 1, 2, 4 }), "Dash 4, Bite 2")
eq("a pet at the top learns the last rank", told(60, { 1, 2, 3, 4, 5 }), "Bite 3, Dash 5")
eq("a pet with no abilities", told(10, {}), "")

for file, shape in pairs(page.SHAPES) do
    eq(file .. " has four sizes", #shape, 4)
    eq(file .. " stands above its feet", shape[3] > shape[2] and shape[4] > 0, true)
end

if failed then
    os.exit(1)
end
print("ok")
