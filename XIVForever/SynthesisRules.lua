local _, xiv = ...

local rules = {}
xiv.SynthesisRules = rules

rules.CP = 180
rules.LEVELS = {
    [0] = { durability = 60, progress = 120, quality = 66 },
    { durability = 60, progress = 120, quality = 48 },
    { durability = 60, progress = 120, quality = 24 },
    { durability = 40, progress = 90, quality = 0 },
}
rules.ACTIONS = {
    synthesis = { cp = 0, wear = 10, fills = "progress", gain = 30 },
    touch = { cp = 18, wear = 10, fills = "quality", gain = 12 },
    mend = { cp = 88, wear = -30 },
    observe = { cp = 7, wear = 0 },
}
rules.CONDITIONS = { normal = 1, good = 1.5, excellent = 4, poor = 0.5 }
rules.EXCELLENT, rules.GOOD = 0.04, 0.24

function rules.begin(difficulty)
    local aim = rules.LEVELS[difficulty]
    return { aim = aim, step = 1, cp = rules.CP, durability = aim.durability, progress = 0, quality = 0, condition = "normal", won = false, lost = false }
end

function rules.can(game, name)
    local action = rules.ACTIONS[name]
    if game.won or game.lost or game.cp < action.cp then
        return false
    elseif action.fills then
        return game[action.fills] < game.aim[action.fills]
    end
    return name ~= "mend" or game.durability < game.aim.durability
end

local function follow(condition, roll)
    if condition == "excellent" then
        return "poor"
    elseif condition ~= "normal" then
        return "normal"
    elseif roll < rules.EXCELLENT then
        return "excellent"
    end
    return roll < rules.GOOD and "good" or "normal"
end

function rules.act(game, name, roll)
    local action, aim = rules.ACTIONS[name], game.aim
    assert(rules.can(game, name))
    game.cp = game.cp - action.cp
    game.durability = math.min(aim.durability, game.durability - action.wear)
    if action.fills then
        local gain = name == "touch" and action.gain * rules.CONDITIONS[game.condition] or action.gain
        game[action.fills] = math.min(aim[action.fills], game[action.fills] + gain)
    end

    game.won = game.progress == aim.progress and game.quality == aim.quality
    game.lost = not game.won and game.durability <= 0
    if not game.won and not game.lost then
        game.step = game.step + 1
        game.condition = follow(game.condition, roll)
    end
end
