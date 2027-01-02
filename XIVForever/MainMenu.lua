local _, xiv = ...

local tr = xiv.text

local main = {}
xiv.MainMenu = main

local actions = xiv.Actions

local function shown(name)
    local frame = rawget(_G, name)
    return type(frame) == "table" and frame:IsShown()
end

local function category(label, home, keys)
    local items = {}
    for index, key in ipairs(keys) do
        items[index] = actions.get(key)
    end
    return { label = label, home = home, items = items }
end

main.CATEGORIES = {
    category(tr("Character"), "character", {
        "stance", "sit", "spellbook", "talents", "currency", "character", "bags", "reputation", "pvpRank", "collections", "pvpFlag",
    }),
    category(tr("Duty"), "quests", { "quests", "groupFinder", "adventureGuide", "calendar", "guide", "chooseGuide" }),
    category(tr("Logs"), "professions", { "professions", "legacy", "achievements", "compareAchievements" }),
    category(tr("Travel"), "map", { "map", "minimapMenu", "hearthstone" }),
    category(tr("Party"), "partyMembers", { "partyMembers", "readyCheck", "countdown" }),
    category(tr("Social"), "friends", { "friends", "playerSearch", "guild", "housing" }),
    category(tr("System"), "settings", {
        "support", "shop", "settings", "keybind", "hudLayout", "editMode", "macros", "clock", "addons", "gameMenu", "logout", "quit",
    }),
}

function main.available(item)
    if item.needs and rawget(_G, item.needs) == nil then
        return false
    end
    if item.button then
        return shown(item.button)
    end
    if item.target then
        return item.target() ~= nil
    end
    return true
end

function main.enabled(item)
    if item.button then
        return rawget(_G, item.button):IsEnabled()
    end
    if item.can then
        return item.can() and true or false
    end
    return true
end

function main.secure(item)
    return item.button ~= nil or item.target ~= nil or item.macro ~= nil or item.item ~= nil or item.binding ~= nil
end

function main.clickTarget(item)
    if item.button then
        return rawget(_G, item.button)
    end
    return item.target and item.target()
end

function main.macroText(item)
    return actions.macroText(item)
end

function main.home(group)
    for index, item in ipairs(group.items) do
        if item.key == group.home then
            return index
        end
    end
    return 1
end
