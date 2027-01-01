local dir = arg[1]
local failed = false

local function check(name, ok)
    if not ok then
        failed = true
        print("FAIL " .. name)
    end
end

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

local xiv = {}
assert(loadfile(dir .. "/SynthesisRules.lua"))("XIVForever", xiv)
local rules = xiv.SynthesisRules

local STEADY, GOOD, EXCELLENT = 0.9, 0.1, 0.01

local function play(difficulty, moves, roll)
    local game = rules.begin(difficulty)
    for _, name in ipairs(moves) do
        rules.act(game, name, roll)
    end
    return game
end

local game = rules.begin(3)
eq("a gray recipe needs no quality", game.aim.quality, 0)
check("a gray recipe refuses a touch", not rules.can(game, "touch"))
check("a full tool refuses a mend", not rules.can(game, "mend"))
game = play(3, { "synthesis", "synthesis", "synthesis" }, STEADY)
check("three syntheses win a gray recipe", game.won and not game.lost)
check("a won game takes no more actions", not rules.can(game, "synthesis") and not rules.can(game, "observe"))

game = play(0, { "synthesis", "synthesis", "synthesis", "synthesis", "touch" }, STEADY)
check("a full bar refuses its own action", not rules.can(game, "synthesis"))
eq("each action wears the durability by ten", game.durability, 10)
rules.act(game, "touch", STEADY)
check("no durability left loses", game.lost and not game.won)
check("a lost game takes no more actions", not rules.can(game, "touch"))

game = play(0, { "touch", "touch", "touch", "touch", "touch", "mend" }, GOOD)
eq("good conditions add half again", game.quality, 66)
eq("a mend restores thirty", game.durability, 40)
eq("the CP left", game.cp, 180 - 5 * 18 - 88)
check("too little CP refuses a mend", not rules.can(game, "mend"))
for _ = 1, 4 do
    rules.act(game, "synthesis", GOOD)
end
check("the last point of durability can win", game.won and not game.lost and game.durability == 0)

game = play(0, { "touch", "mend" }, STEADY)
eq("a mend stops at the full durability", game.durability, 60)

game = play(0, { "observe" }, EXCELLENT)
eq("an excellent condition", game.condition, "excellent")
eq("an observe costs seven CP and no durability", game.cp + game.durability, 173 + 60)
rules.act(game, "touch", EXCELLENT)
eq("an excellent touch counts four times", game.quality, 48)
eq("poor follows excellent", game.condition, "poor")
rules.act(game, "synthesis", EXCELLENT)
eq("the condition leaves the progress alone", game.progress, 30)
eq("normal follows poor", game.condition, "normal")
eq("the steps are counted", game.step, 4)

for difficulty = 0, 3 do
    local aim = rules.LEVELS[difficulty]
    eq("the progress of level " .. difficulty .. " ends on a whole step", aim.progress % rules.ACTIONS.synthesis.gain, 0)
end

if failed then
    os.exit(1)
end
print("ok")
