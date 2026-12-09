local _, xiv = ...

local pad = {}
xiv.Pad = pad

pad.SLOT_KEYS = { "PADDUP", "PADDLEFT", "PADDRIGHT", "PADDDOWN", "PAD4", "PAD3", "PAD2", "PAD1" }
pad.LEFT_TRIGGER = xiv.DEFAULTS.xhbKeyLeft
pad.RIGHT_TRIGGER = xiv.DEFAULTS.xhbKeyRight
pad.SET_KEY = xiv.DEFAULTS.xhbKeySet
pad.DUTY_KEY = xiv.DEFAULTS.xhbKeyDuty
pad.EDIT_KEY = xiv.DEFAULTS.xhbKeyEdit
pad.KEY_SETTINGS = {
    LEFT_TRIGGER = "xhbKeyLeft", RIGHT_TRIGGER = "xhbKeyRight", SET_KEY = "xhbKeySet", DUTY_KEY = "xhbKeyDuty", EDIT_KEY = "xhbKeyEdit",
}
pad.TRIGGER_FIELDS = { "LEFT_TRIGGER", "RIGHT_TRIGGER" }
pad.EMULATE = {
    { cvar = "GamePadEmulateAlt", prefix = "ALT" },
    { cvar = "GamePadEmulateCtrl", prefix = "CTRL" },
    { cvar = "GamePadEmulateShift", prefix = "SHIFT" },
}
pad.ORDER = { ALT = 1, CTRL = 2, SHIFT = 3 }
pad.ALL_PREFIXES = { "", "SHIFT-", "CTRL-", "ALT-", "CTRL-SHIFT-", "ALT-SHIFT-", "ALT-CTRL-", "ALT-CTRL-SHIFT-" }
pad.indexCache = {}

local function readCVar(name)
    if C_CVar and C_CVar.GetCVar then
        local ok, value = pcall(C_CVar.GetCVar, name)
        if ok then
            return value
        end
        return nil
    end
    local ok, value = pcall(GetCVar, name)
    if ok then
        return value
    end
    return nil
end

function pad.modifierOf(key)
    for _, entry in ipairs(pad.EMULATE) do
        if readCVar(entry.cvar) == key then
            return entry.prefix
        end
    end
    return nil
end

local function joinPrefix(parts)
    table.sort(parts, function(a, b)
        return pad.ORDER[a] < pad.ORDER[b]
    end)
    return table.concat(parts, "-") .. "-"
end

function pad.prefixes()
    local left = pad.modifierOf(pad.LEFT_TRIGGER)
    local right = pad.modifierOf(pad.RIGHT_TRIGGER)
    local list = { "" }
    local seen = { [""] = true }
    local combos = {}
    if left then
        combos[#combos + 1] = { left }
    end
    if right then
        combos[#combos + 1] = { right }
    end
    if left and right and left ~= right then
        combos[#combos + 1] = { left, right }
    end
    for _, combo in ipairs(combos) do
        local prefix = joinPrefix(combo)
        if not seen[prefix] then
            seen[prefix] = true
            list[#list + 1] = prefix
        end
    end
    return list
end

function pad.variants(key)
    local out = {}
    for _, prefix in ipairs(pad.prefixes()) do
        out[#out + 1] = prefix .. key
    end
    return out
end

function pad.allVariants(key)
    local out = {}
    for _, prefix in ipairs(pad.ALL_PREFIXES) do
        out[#out + 1] = prefix .. key
    end
    return out
end

function pad.modsDriver()
    local left = pad.modifierOf(pad.LEFT_TRIGGER)
    local right = pad.modifierOf(pad.RIGHT_TRIGGER)
    if left and right and left == right then
        return "none"
    end
    local l = left and ("mod:" .. string.lower(left)) or nil
    local r = right and ("mod:" .. string.lower(right)) or nil
    if l and r then
        return "[" .. l .. "," .. r .. "] LR; [" .. l .. "] L; [" .. r .. "] R; none"
    end
    if l then
        return "[" .. l .. "] L; none"
    end
    if r then
        return "[" .. r .. "] R; none"
    end
    return "none"
end

function pad.baseKey(key)
    local base = string.gsub(key, "^.*%-", "")
    return base
end

pad.MODIFIER_KEYS = { LSHIFT = true, RSHIFT = true, LCTRL = true, RCTRL = true, LALT = true, RALT = true, LMETA = true, RMETA = true }
pad.MOD_NAMES = { ALT = "Alt", CTRL = "Ctrl", SHIFT = "Shift" }
pad.NAMES = {
    Letters = {
        PAD1 = "A", PAD2 = "B", PAD3 = "X", PAD4 = "Y", PADLSHOULDER = "LB", PADRSHOULDER = "RB",
        PADLTRIGGER = "LT", PADRTRIGGER = "RT", PADBACK = "Back", PADFORWARD = "Start", PADLSTICK = "L3", PADRSTICK = "R3",
    },
    Shapes = {
        PAD1 = "Cross", PAD2 = "Circle", PAD3 = "Square", PAD4 = "Triangle", PADLSHOULDER = "L1", PADRSHOULDER = "R1",
        PADLTRIGGER = "L2", PADRTRIGGER = "R2", PADBACK = "Touchpad", PADFORWARD = "Options", PADLSTICK = "L3", PADRSTICK = "R3",
    },
    common = {
        PADDUP = "D-pad up", PADDDOWN = "D-pad down", PADDLEFT = "D-pad left", PADDRIGHT = "D-pad right",
        PADSYSTEM = "Guide", PADSOCIAL = "Share", PADPADDLE1 = "Paddle 1", PADPADDLE2 = "Paddle 2",
        PADPADDLE3 = "Paddle 3", PADPADDLE4 = "Paddle 4",
    },
}

function pad.style()
    local gamepad = rawget(_G, "C_GamePad")
    if type(gamepad) ~= "table" or type(gamepad.GetActiveDeviceID) ~= "function" or type(gamepad.GetDeviceMappedState) ~= "function" then
        return "Letters"
    end
    local ok, id = pcall(gamepad.GetActiveDeviceID)
    if not ok or id == nil then
        return "Letters"
    end
    local found, state = pcall(gamepad.GetDeviceMappedState, id)
    if found and type(state) == "table" and type(state.labelStyle) == "string" then
        return state.labelStyle
    end
    return "Letters"
end

function pad.isPadKey(key)
    return type(key) == "string" and string.find(key, "^PAD") ~= nil
end

function pad.split(binding)
    local mods = {}
    local base = binding or ""
    while true do
        local mod, rest = string.match(base, "^(%u+)%-(.+)$")
        if not mod or not pad.ORDER[mod] then
            break
        end
        mods[#mods + 1] = mod
        base = rest
    end
    return mods, base
end

function pad.emulatedBy(mod)
    for _, entry in ipairs(pad.EMULATE) do
        if entry.prefix == mod then
            local key = readCVar(entry.cvar)
            if pad.isPadKey(key) then
                return key
            end
        end
    end
    return nil
end

function pad.isModifier(key)
    if pad.MODIFIER_KEYS[key] then
        return true
    end
    return pad.modifierOf(key) ~= nil
end

function pad.chord(key)
    local parts = {}
    if IsAltKeyDown() then
        parts[#parts + 1] = "ALT"
    end
    if IsControlKeyDown() then
        parts[#parts + 1] = "CTRL"
    end
    if IsShiftKeyDown() then
        parts[#parts + 1] = "SHIFT"
    end
    parts[#parts + 1] = key
    return table.concat(parts, "-")
end

function pad.keyName(key, style)
    local names = pad.NAMES[style or pad.style()] or pad.NAMES.Letters
    if names[key] then
        return names[key]
    end
    if pad.NAMES.common[key] then
        return pad.NAMES.common[key]
    end
    local text = rawget(_G, "GetBindingText")
    if type(text) == "function" then
        local ok, name = pcall(text, key)
        if ok and type(name) == "string" and name ~= "" and not string.find(name, "|") then
            return name
        end
    end
    return key
end

function pad.parts(binding)
    local mods, base = pad.split(binding)
    local out = {}
    local padBase = pad.isPadKey(base)
    for _, mod in ipairs(mods) do
        local key = padBase and pad.emulatedBy(mod) or nil
        if key then
            out[#out + 1] = { key = key }
        else
            out[#out + 1] = { text = pad.MOD_NAMES[mod] or mod }
        end
    end
    if padBase then
        out[#out + 1] = { key = base }
    else
        out[#out + 1] = { text = pad.keyName(base) }
    end
    return out
end

pad.BIND_SLOTS = 2

function pad.slots(value)
    local list = {}
    local text = type(value) == "string" and value or ""
    for part in (text .. "|"):gmatch("([^|]*)|") do
        list[#list + 1] = part
    end
    for index = 1, pad.BIND_SLOTS do
        list[index] = list[index] or ""
    end
    return list
end

function pad.withSlot(value, slot, binding)
    local list = pad.slots(value)
    for index = 1, pad.BIND_SLOTS do
        if index ~= slot and list[index] == binding then
            list[index] = ""
        end
    end
    list[slot] = binding or ""
    local last = pad.BIND_SLOTS
    while last > 0 and list[last] == "" do
        last = last - 1
    end
    if last == 0 then
        return ""
    end
    local out = {}
    for index = 1, last do
        out[index] = list[index]
    end
    return table.concat(out, "|")
end

function pad.describeSlots(value, style)
    local names = {}
    for _, binding in ipairs(pad.slots(value)) do
        if binding ~= "" then
            names[#names + 1] = pad.describe(binding, style)
        end
    end
    if #names == 0 then
        return "Not set"
    end
    return table.concat(names, ", ")
end

function pad.describe(binding, style)
    if type(binding) ~= "string" or binding == "" then
        return "Not set"
    end
    local names = {}
    for _, part in ipairs(pad.parts(binding)) do
        names[#names + 1] = part.text or pad.keyName(part.key, style)
    end
    return table.concat(names, " + ")
end

function pad.index(key)
    local known = pad.indexCache[key]
    if known then
        return known
    end
    if not (C_GamePad and C_GamePad.ButtonBindingToIndex) then
        return nil
    end
    local ok, index = pcall(C_GamePad.ButtonBindingToIndex, key)
    index = ok and tonumber(index) or nil
    if not index or index < 0 then
        return nil
    end
    index = math.floor(index) + 1
    pad.indexCache[key] = index
    return index
end

function pad.forget()
    pad.indexCache = {}
end

function pad.status()
    local left = pad.modifierOf(pad.LEFT_TRIGGER) or "none"
    local right = pad.modifierOf(pad.RIGHT_TRIGGER) or "none"
    return "L2 acts as " .. left .. ", R2 as " .. right .. "; L2 is button " .. tostring(pad.index(pad.LEFT_TRIGGER))
        .. ", R2 is button " .. tostring(pad.index(pad.RIGHT_TRIGGER))
end

function pad.isSlotKey(key)
    for _, slot in ipairs(pad.SLOT_KEYS) do
        if slot == key then
            return true
        end
    end
    return false
end

function pad.load()
    for field, setting in pairs(pad.KEY_SETTINGS) do
        pad[field] = xiv.setting(setting)
    end
    pad.forget()
end

function pad.rebind(setting)
    local field = nil
    for name, other in pairs(pad.KEY_SETTINGS) do
        if other == setting then
            field = name
        end
    end
    local new = xiv.setting(setting)
    local old = pad[field]
    for _, other in pairs(pad.KEY_SETTINGS) do
        if other ~= setting and xiv.setting(other) == new then
            xiv.db()[other] = old
        end
    end
    local moves = {}
    for _, trigger in ipairs(pad.TRIGGER_FIELDS) do
        local before = pad[trigger]
        local after = xiv.setting(pad.KEY_SETTINGS[trigger])
        if before ~= after then
            for _, entry in ipairs(pad.EMULATE) do
                if readCVar(entry.cvar) == before then
                    moves[#moves + 1] = { cvar = entry.cvar, value = after }
                end
            end
        end
    end
    for _, move in ipairs(moves) do
        C_CVar.SetCVar(move.cvar, move.value)
    end
    pad.load()
    if xiv.Crossbar then
        xiv.Crossbar.refresh()
    end
    if xiv.CrossbarView then
        xiv.CrossbarView.refresh()
    end
    if xiv.PartyNav then
        xiv.PartyNav.refresh()
    end
end

xiv.onLoad(pad.load)

xiv.on("GAME_PAD_CONNECTED", function()
    pad.forget()
end)

xiv.on("GAME_PAD_CONFIGS_CHANGED", function()
    pad.forget()
end)
