local _, xiv = ...

local tr = xiv.text

local book = {}
xiv.ComboBook = book

book.KEY = "comboBook"
book.AUTO = "auto"
book.HEALERS = { PRIEST = true, PALADIN = true, SHAMAN = true, DRUID = true }

local function class()
    local _, token = UnitClass("player")
    return token
end

local function own()
    local saved = xiv.db()[book.KEY]
    return saved and saved.lists[class()]
end

local function store(saved)
    if next(saved.lists) == nil and next(saved.choice) == nil then
        saved = nil
    end
    xiv.Schema.put(xiv.Schema.byKey[book.KEY], saved)
end

local function copyOf(source)
    local out = {}
    for key, value in pairs(source) do
        out[key] = value
    end
    return out
end

local function fork()
    local saved = xiv.db()[book.KEY] or { lists = {}, choice = {} }
    return { lists = copyOf(saved.lists), choice = copyOf(saved.choice) }
end

function book.shipped()
    return xiv.COMBO_LISTS[class()]
end

function book.find(key)
    local lists = own()
    return lists and lists[key] or book.shipped()[key]
end

function book.choice()
    local saved = xiv.db()[book.KEY]
    local key = saved and saved.choice[UnitGUID("player")]
    return key and book.find(key) and key or book.AUTO
end

function book.byTalents()
    local shipped = book.shipped()
    local line = xiv.talentLine()
    return shipped[line] and line or shipped.default
end

function book.key()
    local key = book.choice()
    return key == book.AUTO and book.byTalents() or key
end

function book.current()
    return book.find(book.key())
end

function book.parts()
    return { "prepull", "priority", book.HEALERS[class()] and "heal" or nil }
end

function book.steps(part)
    return book.current()[part] or {}
end

function book.isShipped(key)
    return type(key) == "number"
end

function book.isChanged(key)
    local lists = own()
    return book.isShipped(key) and lists ~= nil and lists[key] ~= nil
end

function book.all()
    local shipped, out = book.shipped(), {}
    for _, line in ipairs(xiv.talentLines()) do
        if shipped[line.skillLineID] then
            out[#out + 1] = { key = line.skillLineID, name = line.displayName, icon = line.icon }
        end
    end
    if #out == 0 then
        out[1] = { key = shipped.default, name = tr("Standard") }
    end

    local mine = {}
    for key, list in pairs(own() or {}) do
        if not book.isShipped(key) then
            mine[#mine + 1] = { key = key, name = list.name }
        end
    end
    table.sort(mine, function(a, b) return a.name < b.name end)
    for _, list in ipairs(mine) do
        out[#out + 1] = list
    end
    return out
end

function book.name(key)
    for _, list in ipairs(book.all()) do
        if list.key == key then
            return list.name
        end
    end
    return tr("Standard")
end

function book.choose(key)
    if key == book.choice() then
        return
    end
    local saved = fork()
    saved.choice[UnitGUID("player")] = key ~= book.AUTO and key or nil
    store(saved)
end

local function keep(saved, key, list)
    local token = class()
    local lists = copyOf(saved.lists[token] or {})
    lists[key] = list
    saved.lists[token] = next(lists) ~= nil and lists or nil
end

function book.write(key, list)
    local saved = fork()
    keep(saved, key, list)
    store(saved)
end

function book.copyStep(step)
    local out = { spell = step.spell, hide = step.hide }
    for index, when in ipairs(step) do
        out[index] = copyOf(when)
    end
    return out
end

function book.draft(key)
    local list = book.find(key)
    local out = { name = list.name }
    for _, part in ipairs(book.parts()) do
        out[part] = {}
        for index, step in ipairs(list[part] or {}) do
            out[part][index] = book.copyStep(step)
        end
    end
    return out
end

function book.duplicate(key)
    local base = string.gsub(book.name(key), " %d+$", "")
    local taken = {}
    for _, list in ipairs(book.all()) do
        taken[list.name] = true
    end
    local number = 2
    while taken[base .. " " .. number] do
        number = number + 1
    end

    local list = book.draft(key)
    list.name = base .. " " .. number
    local saved = fork()
    keep(saved, list.name, list)
    saved.choice[UnitGUID("player")] = list.name
    store(saved)
end

function book.remove(key)
    local saved = fork()
    keep(saved, key, nil)
    if not book.isShipped(key) then
        saved.choice[UnitGUID("player")] = nil
    end
    store(saved)
end
