local _, xiv = ...

local tr = xiv.text

local controls = {}
xiv.Controls = controls

local actions = xiv.Actions
local SHAPES = actions.SHAPES

controls.SEP = "+"
controls.CELLS = 2
controls.TRIGGER = "TRIGGER"
controls.L1 = "PADLSHOULDER"
controls.R1 = "PADRSHOULDER"
controls.LAYER = "PADLSHOULDER+PADRSHOULDER"
controls.HOLD_RANK = { PADLSHOULDER = 1, PADRSHOULDER = 2, TRIGGER = 3, PADBACK = 4, PADFORWARD = 5 }
controls.STICKS = { PADRSTICKVERTICAL = true }
controls.TRIGGERS = { PADLTRIGGER = true, PADRTRIGGER = true }
controls.AXES = { PADRSTICKUP = "PADRSTICKVERTICAL", PADRSTICKDOWN = "PADRSTICKVERTICAL" }
controls.PREFIX = "bind_"
controls.DOER = "XIVForeverDo_"
controls.UNSET = tr("Not Assigned")

local LAYER = controls.LAYER .. controls.SEP

controls.PRESETS = {
    xivforever = {
        xhbLeft = "PADLTRIGGER",
        xhbRight = "PADRTRIGGER",
        setPick = "PADRSHOULDER",
        dutyAction = "TRIGGER+PADRSTICK",
        editHotbar = "TRIGGER+PADBACK",
        nextEnemy = "PADRSHOULDER|TRIGGER+PADRSHOULDER",
        prevEnemy = "TRIGGER+PADLSHOULDER",
        navUp = "PADDUP",
        navDown = "PADDDOWN",
        navLeft = "PADDLEFT",
        navRight = "PADDRIGHT",
        navMod = "PADLSHOULDER",
        navCancel = "PAD2",
        navNext = "PADRSTICKRIGHT",
        navPrev = "PADRSTICKLEFT",
        hudSelect = "PADBACK",
        mainMenu = "PADFORWARD",
        stance = "PADLSTICK",
        point = "PADRSTICK",
        character = LAYER .. "PAD4",
        bags = LAYER .. "PAD2",
        map = LAYER .. "PAD3",
        spellbook = LAYER .. "PAD1",
        talents = LAYER .. "PADDUP",
        professions = LAYER .. "PADDRIGHT",
        groupFinder = LAYER .. "PADDDOWN",
        friends = LAYER .. "PADDLEFT",
        autoRun = LAYER .. "PADLSTICK",
        lookBehind = LAYER .. "PADRSTICK",
        radialMenu = LAYER .. "PADFORWARD",
        hideUI = LAYER .. "PADBACK",
        zoom = LAYER .. "PADRSTICKVERTICAL",
    },
    xiv = {
        xhbLeft = "PADLTRIGGER",
        xhbRight = "PADRTRIGGER",
        setPick = "PADRSHOULDER",
        setNext = "PADRSHOULDER",
        dutyAction = "TRIGGER+PADRSTICK",
        editHotbar = "TRIGGER+PADBACK",
        nextEnemy = "TRIGGER+PADRSHOULDER",
        prevEnemy = "TRIGGER+PADLSHOULDER",
        navUp = "PADDUP",
        navDown = "PADDDOWN",
        navLeft = "PADDLEFT",
        navRight = "PADDRIGHT",
        navMod = "PADLSHOULDER",
        navConfirm = "PAD1",
        navCancel = "PAD2",
        selectTarget = "PAD1",
        clearTarget = "PAD2",
        jump = "PAD4",
        map = "PAD3",
        hudSelect = "PADBACK",
        mainMenu = "PADFORWARD",
        autoRun = "PADLSHOULDER",
        stance = "PADLSTICK",
        stanceMount = "PADLSHOULDER+PADRSHOULDER",
        enmityUp = "PADLSHOULDER+PADDUP",
        enmityDown = "PADLSHOULDER+PADDDOWN",
        filterFriends = "PADLSHOULDER+PAD4",
        filterEnemies = "PADLSHOULDER+PAD2",
        filterParty = "PADLSHOULDER+PAD3",
        filterPlayers = "PADLSHOULDER+PAD1",
        firstPerson = "PADRSTICK",
        zoom = "PADLSHOULDER+PADRSTICKVERTICAL",
        hideUI = "PADLSHOULDER+PADBACK",
        screenshot = "PADLSHOULDER+PADFORWARD",
    },
    wow = {
        xhbLeft = "PADLTRIGGER",
        xhbRight = "PADRTRIGGER",
        setNext = LAYER .. "PADDRIGHT",
        setPrev = LAYER .. "PADDLEFT",
        dutyAction = "TRIGGER+PADRSTICK",
        editHotbar = "TRIGGER+PADBACK",
        nextEnemy = "TRIGGER+PADRSHOULDER",
        prevEnemy = "TRIGGER+PADLSHOULDER",
        hudSelect = "PADBACK",
        autoRun = "PADLSTICK",
        ping = "PADRSTICK",
    },
}
controls.DEFAULT_PRESET = "xivforever"
controls.KEPT = "controlsKept"
controls.ROWS = "controlsRows"

xiv.DEFAULTS.controls = controls.DEFAULT_PRESET
xiv.DEFAULTS[controls.KEPT] = false
xiv.DEFAULTS[controls.ROWS] = controls.DEFAULT_PRESET
for _, action in ipairs(actions.LIST) do
    xiv.DEFAULTS[controls.PREFIX .. action.key] = false
end

function controls.preset()
    return controls.PRESETS[xiv.setting("controls")] or controls.PRESETS[controls.DEFAULT_PRESET]
end

function controls.value(key)
    local stored = xiv.setting(controls.PREFIX .. key)
    if type(stored) == "string" then
        return stored
    end
    return controls.preset()[key] or ""
end

function controls.cells(key)
    local list = {}
    for part in (controls.value(key) .. "|"):gmatch("([^|]*)|") do
        list[#list + 1] = part
    end
    for index = 1, controls.CELLS do
        list[index] = list[index] or ""
    end
    return list
end

function controls.store(key, value)
    if value == (controls.preset()[key] or "") then
        value = false
    end
    xiv.store(controls.PREFIX .. key, value)
end

local function changedRows()
    local rows = {}
    for _, action in ipairs(actions.LIST) do
        local stored = xiv.setting(controls.PREFIX .. action.key)
        if type(stored) == "string" then
            rows[action.key] = stored
        end
    end
    return next(rows) and rows or nil
end

function controls.switch()
    local to = xiv.setting("controls")
    local from = xiv.setting(controls.ROWS)
    if from == to then
        return
    end

    local kept = xiv.setting(controls.KEPT) or {}
    kept[from] = changedRows()
    local rows = kept[to] or {}
    kept[to] = nil
    for _, action in ipairs(actions.LIST) do
        xiv.store(controls.PREFIX .. action.key, rows[action.key] or false)
    end
    xiv.store(controls.KEPT, next(kept) and kept or false)
    xiv.store(controls.ROWS, to)
end

function controls.reset()
    for _, action in ipairs(actions.LIST) do
        xiv.store(controls.PREFIX .. action.key, false)
    end
end

function controls.joinCells(cells)
    local last = controls.CELLS
    while last > 0 and (cells[last] or "") == "" do
        last = last - 1
    end
    local out = {}
    for index = 1, last do
        out[index] = cells[index] or ""
    end
    return table.concat(out, "|")
end

local function holds(action)
    return action.shape == SHAPES.hold
end

function controls.assign(key, cell, chord)
    local action = actions.get(key)
    local cells = controls.cells(key)
    local old = cells[cell]
    if chord ~= "" then
        for _, other in ipairs(actions.LIST) do
            if holds(other) == holds(action) then
                local list = controls.cells(other.key)
                local changed = false
                for index, value in ipairs(list) do
                    if value == chord and not (other == action and index == cell) then
                        list[index] = (holds(action) and other ~= action) and old or ""
                        changed = true
                    end
                end
                if changed and other ~= action then
                    controls.store(other.key, controls.joinCells(list))
                elseif changed then
                    cells = list
                end
            end
        end
    end
    cells[cell] = chord
    controls.store(key, controls.joinCells(cells))
end

function controls.isPad(chord)
    return string.find(chord, "^PAD") ~= nil or string.find(chord, "^TRIGGER") ~= nil
end

function controls.split(chord)
    local holds = {}
    for part in string.gmatch(chord, "[^+]+") do
        holds[#holds + 1] = part
    end
    local key = table.remove(holds)
    return holds, key
end

function controls.join(holds, key)
    local sorted = {}
    for index, hold in ipairs(holds) do
        sorted[index] = hold
    end
    table.sort(sorted, function(a, b)
        return controls.HOLD_RANK[a] < controls.HOLD_RANK[b]
    end)
    sorted[#sorted + 1] = key
    return table.concat(sorted, controls.SEP)
end

function controls.holdsOf(chord)
    local holds = controls.split(chord)
    return table.concat(holds, controls.SEP)
end

function controls.keyOf(chord)
    local _, key = controls.split(chord)
    return key
end

function controls.first(key)
    for _, chord in ipairs(controls.cells(key)) do
        if chord ~= "" then
            return chord
        end
    end
    return ""
end

function controls.padKey(action)
    for _, chord in ipairs(controls.cells(action.key)) do
        if chord ~= "" and controls.supported(action, chord) then
            if action.shape == SHAPES.trigger then
                return controls.keyOf(chord)
            end
            return chord
        end
    end
    if action.required then
        return controls.PRESETS[controls.DEFAULT_PRESET][action.key]
    end
    return ""
end

function controls.isGeneric(action)
    return action.pad == nil and action.shape == nil
end

function controls.supported(action, chord)
    if chord == "" then
        return true
    end
    if not controls.isPad(chord) then
        return action.shape == nil or action.shape == SHAPES.key
    end
    local holds, key = controls.split(chord)
    local together = table.concat(holds, controls.SEP)
    if action.shape == SHAPES.stick then
        return (together == controls.LAYER or together == controls.L1) and controls.STICKS[key] == true
    end
    if controls.STICKS[key] then
        return false
    end
    if action.shape == SHAPES.trigger then
        return together == controls.TRIGGER
    end
    if action.shape == SHAPES.hold then
        return together == "" and not xiv.Pad.isSlotKey(key)
    end
    if action.shape then
        return together == ""
    end
    if together == "" then
        return key ~= xiv.Pad.LEFT_TRIGGER and key ~= xiv.Pad.RIGHT_TRIGGER
    end
    if together == controls.TRIGGER then
        return not xiv.Pad.isSlotKey(key) and key ~= xiv.Pad.LEFT_TRIGGER and key ~= xiv.Pad.RIGHT_TRIGGER
    end
    if together == controls.L1 then
        return key ~= xiv.Pad.LEFT_TRIGGER and key ~= xiv.Pad.RIGHT_TRIGGER
    end
    return together == controls.LAYER and key ~= controls.L1 and key ~= controls.R1
end

function controls.capture(action, down, released)
    local holds = {}
    local seen = {}
    for key in pairs(down) do
        if key ~= released then
            local hold = controls.TRIGGERS[key] and controls.TRIGGER or key
            if not controls.HOLD_RANK[hold] or seen[hold] then
                return nil
            end
            seen[hold] = true
            holds[#holds + 1] = hold
        end
    end
    local key = released
    if action.shape == SHAPES.stick then
        key = controls.AXES[released] or released
    end
    return controls.join(holds, key)
end

function controls.parts(chord)
    if not controls.isPad(chord) then
        return xiv.Pad.parts(chord)
    end
    local holds, key = controls.split(chord)
    local out = {}
    for _, hold in ipairs(holds) do
        if hold == controls.TRIGGER then
            out[#out + 1] = { key = "PADLTRIGGER" }
            out[#out + 1] = { key = "PADRTRIGGER", join = "/" }
        else
            out[#out + 1] = { key = hold }
        end
    end
    out[#out + 1] = { key = key }
    return out
end

function controls.describe(chord)
    if chord == "" then
        return controls.UNSET
    end
    local text = ""
    for index, part in ipairs(controls.parts(chord)) do
        if index > 1 then
            text = text .. (part.join or " + ")
        end
        text = text .. (part.text or xiv.Pad.keyName(part.key))
    end
    return text
end

function controls.describeValue(key, value)
    if type(value) ~= "string" then
        value = controls.preset()[key] or ""
    end
    local names = {}
    for part in (value .. "|"):gmatch("([^|]*)|") do
        if part ~= "" then
            names[#names + 1] = controls.describe(part)
        end
    end
    if #names == 0 then
        return controls.UNSET
    end
    return table.concat(names, ", ")
end

function controls.chords()
    local list = {}
    for _, action in ipairs(actions.LIST) do
        for _, chord in ipairs(controls.cells(action.key)) do
            if chord ~= "" and controls.supported(action, chord) then
                local holds, key = controls.split(chord)
                list[#list + 1] = { action = action, chord = chord, holds = table.concat(holds, controls.SEP), key = key }
            end
        end
    end
    return list
end

function controls.owner(chord)
    for _, action in ipairs(actions.LIST) do
        for _, cell in ipairs(controls.cells(action.key)) do
            if cell == chord then
                return action
            end
        end
    end
    return nil
end

function controls.doerName(action)
    return controls.DOER .. action.key
end

function controls.click(action)
    if action.click then
        return action.click
    end
    if action.button then
        return action.button
    end
    if action.target then
        local frame = action.target()
        return frame and frame:GetName()
    end
    if action.macro or action.item or action.run or action.settings then
        return controls.doerName(action)
    end
    return nil
end

function controls.route(action)
    if action.command then
        return "command", action.command
    end
    if action.binding then
        return "command", action.binding
    end
    local target = controls.click(action)
    if target then
        return "click", target
    end
    return nil
end

function controls.tapText(action)
    if action.tap then
        return action.tap
    end
    if action.macro then
        return actions.macroText(action)
    end
    local target = controls.click(action)
    return target and "/click " .. target
end

function controls.tapOf(button)
    for _, action in ipairs(actions.LIST) do
        if controls.isGeneric(action) then
            for _, cell in ipairs(controls.cells(action.key)) do
                if cell == button then
                    return action
                end
            end
        end
    end
    return nil
end

function controls.generic(holds)
    local list = {}
    for _, entry in ipairs(controls.chords()) do
        if entry.holds == holds and controls.isGeneric(entry.action) then
            list[#list + 1] = entry
        end
    end
    return list
end

function controls.stickHeld(key)
    local chord = controls.first(key)
    if chord == "" or not controls.supported(actions.get(key), chord) then
        return nil
    end
    return controls.holdsOf(chord)
end

controls.OLD_KEYS = {
    xhbKeyLeft = "xhbLeft", xhbKeyRight = "xhbRight", xhbKeySet = "setPick",
    navKeyUp = "navUp", navKeyDown = "navDown", navKeyLeft = "navLeft", navKeyRight = "navRight", navKeyMod = "navMod",
    navKeyConfirm = "navConfirm", navKeyCancel = "navCancel", navKeyNext = "navNext", navKeyPrev = "navPrev",
    dutyKeyNav = "hudSelect", menuKey = "mainMenu",
}
controls.OLD_TRIGGER_KEYS = { xhbKeyDuty = "dutyAction", xhbKeyEdit = "editHotbar" }
controls.OLD_POINT = { enemy = "pointEnemy", friend = "pointFriend" }

local function migrateSetKey(db)
    local setKey = type(db.xhbKeySet) == "string" and db.xhbKeySet or controls.R1
    local tapSets = db.xhbSetTap == "set"
    if setKey == controls.R1 and not tapSets then
        return
    end
    local trigger = controls.TRIGGER .. controls.SEP .. setKey
    if trigger == controls.PRESETS.xivforever.prevEnemy then
        controls.store("prevEnemy", "")
    end
    if tapSets then
        controls.store("nextEnemy", trigger)
        controls.store("setNext", setKey)
        return
    end
    controls.store("nextEnemy", setKey .. "|" .. trigger)
end

function controls.migrate()
    local db = xiv.db()
    if db[controls.ROWS] == nil then
        xiv.store(controls.ROWS, xiv.setting("controls"))
    end
    migrateSetKey(db)
    db.xhbSetTap = nil
    for old, key in pairs(controls.OLD_KEYS) do
        if type(db[old]) == "string" then
            controls.store(key, db[old])
        end
        db[old] = nil
    end
    for old, key in pairs(controls.OLD_TRIGGER_KEYS) do
        if type(db[old]) == "string" then
            controls.store(key, controls.TRIGGER .. controls.SEP .. db[old])
        end
        db[old] = nil
    end
    if db.keySheathe == false then
        controls.store("stance", "")
    end
    db.keySheathe = nil
    if db.keyPoint == "game" then
        controls.store("point", "")
    elseif controls.OLD_POINT[db.keyPoint] then
        controls.store("point", "")
        controls.store(controls.OLD_POINT[db.keyPoint], "PADRSTICK")
    end
    db.keyPoint = nil
    if db.keyLayer == false then
        for key, chord in pairs(controls.PRESETS.xivforever) do
            if controls.holdsOf(chord) == controls.LAYER then
                controls.store(key, "")
            end
        end
    end
    db.keyLayer = nil
end

xiv.onLoad(controls.migrate)
