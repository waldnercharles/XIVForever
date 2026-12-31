local _, xiv = ...

local tr = xiv.text

local command = {}
xiv.MapCommand = command

command.OURS = "XIVFOREVER_MAP"
command.GAMES = "TOGGLEWORLDMAP"
command.QUESTS = "TOGGLEQUESTLOG"
command.LOG_BUTTON = "QuestLogMicroButton"
command.LOG = "/click " .. command.LOG_BUTTON

command.pending = false
command.routed = false

local owner = CreateFrame("Frame", "XIVForeverMapCommand")

function command.needs()
    if rawget(_G, "XIVForeverMaps") == nil then
        return tr("Needs the XIV Forever Maps addon.")
    end
    return nil
end

function command.ours()
    return xiv.setting("mapReplace") and command.needs() == nil
end

local function route(ours)
    local map, quests = xiv.Actions.get("map"), xiv.Actions.get("quests")
    map.command = ours and command.OURS or command.GAMES
    map.run = ours and xiv.MapWindow.toggle or nil
    map.target = not ours and xiv.Actions.GAME_MAP or nil
    quests.button = not ours and command.LOG_BUTTON or nil
    quests.run = ours and xiv.MapWindow.toggleLog or nil

    xiv.Keybinds.claim()
    xiv.Crossbar.refresh()
    xiv.DutyNav.refresh()
end

function command.apply()
    local ours = command.ours()
    if ours ~= command.routed then
        command.routed = ours
        route(ours)
    end

    command.pending = InCombatLockdown()
    if command.pending then
        return
    end
    ClearOverrideBindings(owner)
    if not ours then
        return
    end
    for _, key in ipairs({ GetBindingKey(command.GAMES) }) do
        SetOverrideBinding(owner, false, key, command.OURS)
    end
    local log = xiv.Keybinds.doer(xiv.Actions.get("quests")):GetName()
    for _, key in ipairs({ GetBindingKey(command.QUESTS) }) do
        SetOverrideBindingClick(owner, false, key, log, "LeftButton")
    end
end

xiv.on("PLAYER_LOGIN", command.apply)
xiv.on("UPDATE_BINDINGS", command.apply)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if command.pending then
        command.apply()
    end
end)
