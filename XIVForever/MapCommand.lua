local _, xiv = ...

local tr = xiv.text

local command = {}
xiv.MapCommand = command

command.OURS = "XIVFOREVER_MAP"
command.GAMES = "TOGGLEWORLDMAP"
command.LOG = "/click QuestLogMicroButton"

command.pending = false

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

function command.apply()
    local ours, action = command.ours(), xiv.Actions.get("map")
    local opens = ours and command.OURS or command.GAMES
    if action.command ~= opens then
        action.command = opens
        action.run = ours and xiv.MapWindow.toggle or nil
        action.target = not ours and xiv.Actions.GAME_MAP or nil
        xiv.Keybinds.claim()
        xiv.Crossbar.refresh()
    end

    command.pending = InCombatLockdown()
    if command.pending then
        return
    end
    ClearOverrideBindings(owner)
    if ours then
        for _, key in ipairs({ GetBindingKey(command.GAMES) }) do
            SetOverrideBinding(owner, false, key, command.OURS)
        end
    end
end

xiv.on("PLAYER_LOGIN", command.apply)
xiv.on("UPDATE_BINDINGS", command.apply)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if command.pending then
        command.apply()
    end
end)
