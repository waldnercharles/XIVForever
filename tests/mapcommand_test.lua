local dir = arg[1]
local failed = false

local function check(name, ok)
    print((ok and "ok    " or "FAIL  ") .. name)
    failed = failed or not ok
end

local fight, claimed, refreshed, overrides, handlers = false, 0, 0, {}, {}
local settings = { mapReplace = true }
local toggled, logs, offered = 0, 0, 0

CreateFrame = function(_, name) return { name = name } end
InCombatLockdown = function() return fight end
GetBindingKey = function(command)
    if command == "TOGGLEQUESTLOG" then
        return "L"
    end
    assert(command == "TOGGLEWORLDMAP")
    return "M", "CTRL-PADBACK"
end
ClearOverrideBindings = function(owner)
    assert(not fight and owner.name == "XIVForeverMapCommand")
    overrides = {}
end
SetOverrideBinding = function(owner, priority, key, command)
    assert(not fight and owner.name == "XIVForeverMapCommand" and priority == false)
    overrides[key] = command
end
SetOverrideBindingClick = function(owner, priority, key, button, mouse)
    assert(not fight and owner.name == "XIVForeverMapCommand" and priority == false and mouse == "LeftButton")
    overrides[key] = "CLICK " .. button
end
MinimapCluster = { ZoneTextButton = { GetName = function() return "ZoneText" end } }

local ns
ns = {
    DEFAULTS = {},
    onLoad = function() end,
    setting = function(key) return settings[key] end,
    on = function(event, fn) handlers[event] = fn end,
    MapWindow = { toggle = function() toggled = toggled + 1 end, toggleLog = function() logs = logs + 1 end },
    DutyNav = { refresh = function() offered = offered + 1 end },
    Keybinds = {
        claim = function() claimed = claimed + 1 end,
        doer = function(action)
            assert(action.run and action.button == nil)
            return { GetName = function() return ns.Controls.doerName(action) end }
        end,
    },
    Crossbar = { refresh = function() refreshed = refreshed + 1 end },
}
assert(loadfile(dir .. "/Words.lua"))("XIVForever", ns)
assert(loadfile(dir .. "/Actions.lua"))("XIVForever", ns)
assert(loadfile(dir .. "/Controls.lua"))("XIVForever", ns)
assert(loadfile(dir .. "/MainMenu.lua"))("XIVForever", ns)
assert(loadfile(dir .. "/MapCommand.lua"))("XIVForever", ns)
local command, map, quests = ns.MapCommand, ns.Actions.get("map"), ns.Actions.get("quests")

handlers.PLAYER_LOGIN()
check("without the maps addon, the map stays the game's", not command.ours() and next(overrides) == nil and claimed == 0
    and map.command == "TOGGLEWORLDMAP" and ns.MainMenu.secure(map) and command.needs() ~= nil)
check("and so does the quest log", ns.MainMenu.secure(quests) and select(2, ns.Controls.route(quests)) == "QuestLogMicroButton" and offered == 0)

XIVForeverMaps = {}
command.apply()
check("with it, the game's map keys open ours", command.ours() and command.needs() == nil and overrides.M == "XIVFOREVER_MAP"
    and overrides["CTRL-PADBACK"] == "XIVFOREVER_MAP")
check("and so does Map on the Keybind tabs and L1 + R1", claimed == 1 and refreshed == 1 and select(2, ns.Controls.route(map)) == "XIVFOREVER_MAP")
map.run()
check("and in the main menu, without a secure click", toggled == 1 and not ns.MainMenu.secure(map) and ns.MainMenu.available(map))

quests.run()
check("the quest log is our map's Journal, from the main menu, the pad and the game's quest log key", logs == 1
    and not ns.MainMenu.secure(quests) and ns.MainMenu.available(quests)
    and select(2, ns.Controls.route(quests)) == "XIVForeverDo_quests" and overrides.L == "CLICK XIVForeverDo_quests")
check("and the Duty List hears about it", offered == 1)

handlers.UPDATE_BINDINGS()
check("new bindings are taken over without binding everything again", claimed == 1 and overrides.M == "XIVFOREVER_MAP")

fight, settings.mapReplace = true, false
command.apply()
check("turned off in a fight, the game's keys wait for its end", overrides.M == "XIVFOREVER_MAP" and command.pending and claimed == 2 and refreshed == 2)
fight = false
handlers.PLAYER_REGEN_ENABLED()
check("then they open the game's map again", next(overrides) == nil and not command.pending and map.command == "TOGGLEWORLDMAP"
    and map.run == nil and ns.MainMenu.clickTarget(map) == MinimapCluster.ZoneTextButton)
check("and its quest log", quests.run == nil and quests.button == "QuestLogMicroButton" and ns.MainMenu.secure(quests) and offered == 2)

print(failed and "FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
