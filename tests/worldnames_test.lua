local dir = arg[1]
local failed = false

local function check(label, cond)
    print((cond and "ok   " or "FAIL ") .. label)
    if not cond then
        failed = true
    end
end

local temps = {}
local loaders = {}
local watchers = {}
local hooks = {}
local settings = { nameplates = "ffxiv", plateOwnName = "game", textFont = "xiv" }

UNIT_NAME_FONT = "Fonts\\FRIZQT__.TTF"
hooksecurefunc = function(target, name, fn) hooks[name] = fn end

local ns = {}
ns.setting = function(key) return settings[key] end
ns.setTempCVar = function(name, value) temps[name] = value end
ns.clearTempCVar = function(name) temps[name] = nil end
ns.onLoad = function(fn) loaders[#loaders + 1] = fn end
local handlers = {}
local charDB = {}
ns.on = function(event, fn) handlers[event] = fn end
ns.charDB = function() return charDB end
ns.TargetBar = { NAME_FONT = "Interface\\AddOns\\XIVForever_Media\\Fonts\\Name.ttf" }
ns.Appearance = {
    watch = function(fn) watchers[#watchers + 1] = fn end,
    namePath = function()
        if settings.textFont == "xiv" then return ns.TargetBar.NAME_FONT end
        return settings.textFont
    end,
}
ns.Nameplates = { refresh = function() end }
ns.OwnPlate = { MODE = "xiv" }

assert(loadfile(dir .. "/Words.lua"))("XIVForever", ns)
local chunk = assert(loadfile(dir .. "/WorldNames.lua"))
chunk("XIVForever", ns)
local names = ns.WorldNames

for _, fn in ipairs(loaders) do fn() end
check("on load the game's world names take the nameplates' lettering", UNIT_NAME_FONT == ns.TargetBar.NAME_FONT)
check("and your own name shows over your head", temps.UnitNameOwn == "1")
handlers.PLAYER_ENTERING_WORLD("PLAYER_ENTERING_WORLD", true, false)
check("entering the world records the font the game read", charDB.nameFont == ns.TargetBar.NAME_FONT
    and names.loginNote() == nil)

settings.textFont = "Fonts\\ARIALN.TTF"
for _, fn in ipairs(watchers) do fn() end
check("a new Text font reaches them", UNIT_NAME_FONT == "Fonts\\ARIALN.TTF")
check("and waits for the next login", names.loginNote() ~= nil)
UNIT_NAME_FONT = "Fonts\\FRIZQT__.TTF"
for _, fn in ipairs(loaders) do fn() end
handlers.PLAYER_ENTERING_WORLD("PLAYER_ENTERING_WORLD", false, true)
check("a reload remembers the font from login, so the change still waits", UNIT_NAME_FONT == "Fonts\\ARIALN.TTF"
    and charDB.nameFont == ns.TargetBar.NAME_FONT and names.loginNote() ~= nil)

settings.plateOwnName = "off"
names.refresh()
check("Your name off hands the choice back to the game's option", temps.UnitNameOwn == nil
    and UNIT_NAME_FONT == "Fonts\\ARIALN.TTF")

settings.plateOwnName = "xiv"
names.refresh()
check("XIV Forever's own name keeps the game's name off, so only one shows", temps.UnitNameOwn == "0")

settings.plateOwnName = "game"
settings.nameplates = "game"
hooks.refresh()
check("Default nameplates give the game its own font and option back", UNIT_NAME_FONT == "Fonts\\FRIZQT__.TTF"
    and temps.UnitNameOwn == nil and names.clientFont == nil)

settings.nameplates = "ffxiv"
names.refresh()
names.refresh()
settings.nameplates = "game"
names.refresh()
check("refreshing twice still restores the game's font", UNIT_NAME_FONT == "Fonts\\FRIZQT__.TTF")

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
