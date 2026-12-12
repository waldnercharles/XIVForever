local dir = arg[1]
local failed = false

local function check(label, cond)
    print((cond and "ok   " or "FAIL ") .. label)
    if not cond then
        failed = true
    end
end

local combat = false
local place = "none"
local temps = {}
local handlers = {}
local fontWatchers = {}
local appearanceWatchers = {}
local loaded = { ["Interface\\AddOns\\XIVForever\\Media\\Fonts\\AxisRegular.ttf"] = true }
local settings = { platePartyInstance = "hide", textFont = "xiv" }
local showsPlates = true

local function newFont(path, size, flags)
    local font = { path = path, size = size, flags = flags }
    function font:GetFont() return self.path, self.size, self.flags end
    function font:SetFont(p, s, f) self.path, self.size, self.flags = p, s, f return true end
    return font
end

SystemFont_NamePlate = newFont("Fonts\\FRIZQT__.TTF", 9, "")
SystemFont_NamePlate_Outlined = newFont("Fonts\\FRIZQT__.TTF", 9, "OUTLINE")
InCombatLockdown = function() return combat end
IsInInstance = function() return place ~= "none", place end
hooksecurefunc = function(target, name, fn)
    local orig = target[name]
    target[name] = function(...) local r = { orig(...) } fn(...) return unpack(r) end
end

local ns = {}
ns.setting = function(key) return settings[key] end
ns.setTempCVar = function(name, value) temps[name] = value end
ns.clearTempCVar = function(name) temps[name] = nil end
ns.on = function(event, fn) handlers[event] = handlers[event] or {} table.insert(handlers[event], fn) end
ns.loadFont = function(path) return loaded[path] == true end
ns.watchFonts = function(fn) fontWatchers[#fontWatchers + 1] = fn end
ns.TargetBar = { NAME_FONT = "Interface\\AddOns\\XIVForever\\Media\\Fonts\\AxisRegular.ttf" }
ns.Appearance = { XIV = "xiv", FONT_KEYS = { text = "textFont" }, watch = function(fn) appearanceWatchers[#appearanceWatchers + 1] = fn end,
    namePath = function()
        if settings.textFont == "xiv" then return ns.TargetBar.NAME_FONT end
        return settings.textFont
    end }
ns.Nameplates = { shows = function() return showsPlates end, refresh = function() end }

local chunk = assert(loadfile(dir .. "/InstancePlates.lua"))
chunk("XIVForever", ns)
local plates = ns.InstancePlates

local function fire(event)
    for _, fn in ipairs(handlers[event] or {}) do
        fn(event)
    end
end

local function hidden()
    for _, name in ipairs(plates.HIDE_CVARS) do
        if temps[name] ~= "0" then
            return false
        end
    end
    return true
end

local function untouched()
    for _, name in ipairs(plates.HIDE_CVARS) do
        if temps[name] ~= nil then
            return false
        end
    end
    return temps[plates.NAMES_CVAR] == nil and temps[plates.PLAIN_CVAR] == nil and SystemFont_NamePlate.path == "Fonts\\FRIZQT__.TTF"
        and SystemFont_NamePlate_Outlined.path == "Fonts\\FRIZQT__.TTF"
end

fire("PLAYER_ENTERING_WORLD")
check("out in the world nothing changes, so our own plates show over the party", untouched())

place = "party"
fire("PLAYER_ENTERING_WORLD")
check("in a dungeon the game's plates over the group and their pets are hidden by default", hidden())
check("and names-only stays off", temps[plates.NAMES_CVAR] == nil)

place = "none"
fire("PLAYER_ENTERING_WORLD")
check("leaving puts them back", untouched())

place = "raid"
settings.platePartyInstance = "names"
fire("PLAYER_ENTERING_WORLD")
check("Names only in a raid: names alone, in the nameplates' font, at the game's size and outline",
    temps[plates.NAMES_CVAR] == "1" and temps.nameplateShowFriendlyPlayers == nil
    and SystemFont_NamePlate.path == ns.TargetBar.NAME_FONT and SystemFont_NamePlate.size == 9 and SystemFont_NamePlate.flags == ""
    and SystemFont_NamePlate_Outlined.path == ns.TargetBar.NAME_FONT and SystemFont_NamePlate_Outlined.flags == "OUTLINE")

settings.textFont = "Fonts\\MORPHEUS.TTF"
for _, fn in ipairs(appearanceWatchers) do fn() end
check("a Text font still loading waits", SystemFont_NamePlate.path == ns.TargetBar.NAME_FONT)
loaded["Fonts\\MORPHEUS.TTF"] = true
for _, fn in ipairs(fontWatchers) do fn("Fonts\\MORPHEUS.TTF") end
check("and the names take it once it loads", SystemFont_NamePlate.path == "Fonts\\MORPHEUS.TTF")
settings.textFont = "xiv"

settings.platePartyInstance = "plain"
plates.apply()
check("Plain names hide the plates and let the game write each player's name instead", hidden()
    and temps[plates.PLAIN_CVAR] == "1" and temps[plates.NAMES_CVAR] == nil
    and SystemFont_NamePlate.path == "Fonts\\FRIZQT__.TTF")
place = "none"
fire("PLAYER_ENTERING_WORLD")
check("and leaving the dungeon gives names and plates back", untouched())
place = "raid"

settings.platePartyInstance = "game"
plates.apply()
check("Game's plates gives the game everything back, its font included", untouched())

settings.platePartyInstance = "hide"
combat = true
plates.apply()
check("a change in a fight waits", untouched() and plates.pending)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("and lands once it ends", hidden() and not plates.pending)

showsPlates = false
ns.Nameplates.refresh()
check("with XIV Forever's nameplates off, the game's plates stay as the game has them", untouched())
showsPlates = true
ns.Nameplates.refresh()
check("and turning them on hides them again", hidden())

for _, fn in ipairs(fontWatchers) do fn(ns.TargetBar.NAME_FONT) end
check("a font loading later doesn't restyle names it no longer wants", SystemFont_NamePlate.path == "Fonts\\FRIZQT__.TTF")

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
