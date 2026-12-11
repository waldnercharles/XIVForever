local _, xiv = ...

local keybinds = {}
xiv.Keybinds = keybinds

keybinds.LAYER_MOD = "PADLSHOULDER"
keybinds.LAYER = {
    { key = "PAD4", command = "TOGGLECHARACTER0", label = "Character" },
    { key = "PAD2", command = "OPENALLBAGS", label = "Bags" },
    { key = "PAD3", command = "TOGGLEWORLDMAP", label = "Map" },
    { key = "PAD1", command = "TOGGLESPELLBOOK", label = "Spellbook" },
    { key = "PADDUP", command = "TOGGLETALENTS", label = "Talents" },
    { key = "PADDRIGHT", command = "TOGGLEPROFESSIONBOOK", label = "Professions" },
    { key = "PADDDOWN", command = "TOGGLEGROUPFINDER", label = "Group Finder" },
    { key = "PADDLEFT", command = "TOGGLEFRIENDSTAB", label = "Friends" },
    { key = "PADLSTICK", command = "TOGGLEAUTORUN", label = "Auto-Run" },
    { key = "PADRSTICK", command = "SCREENSHOT", label = "Screenshot" },
    { key = "PADFORWARD", command = "OPENRADIAL", label = "Game Menu" },
    { key = "PADBACK", command = "TOGGLEUI", label = "Hide Interface" },
    { key = "PADRSTICKUP", command = "CAMERAZOOMIN", label = "Zoom", glyph = "PADRSTICKVERTICAL" },
    { key = "PADRSTICKDOWN", command = "CAMERAZOOMOUT" },
}
keybinds.SHEATHE_KEY = "PADLSTICK"
keybinds.POINT_KEY = "PADRSTICK"
keybinds.POINT = {
    both = "/target [@mouseover,exists][@softenemy,harm,nodead][@softfriend,help]",
    enemy = "/target [@mouseover,harm,nodead][@softenemy,harm,nodead]",
    friend = "/target [@mouseover,help][@softfriend,help]",
}
keybinds.ENEMY = { test = "harm,nodead", soft = "softenemy" }
keybinds.FRIEND = { test = "help", soft = "softfriend" }
keybinds.CYCLES = {
    ["/targetenemy"] = keybinds.ENEMY,
    ["/targetenemyplayer"] = keybinds.ENEMY,
    ["/targetfriend"] = keybinds.FRIEND,
    ["/targetfriendplayer"] = keybinds.FRIEND,
}
keybinds.pending = false
keybinds.pointer = nil

function keybinds.cycle(text)
    local command, back = string.match(text, "^(/%a+)(.*)$")
    local kind = keybinds.CYCLES[command]
    if not kind or not xiv.setting("targetSmart") then
        return text
    end

    local own = "[" .. kind.test .. "]"
    local mouse = "[@mouseover," .. kind.test .. "]"
    local soft = "[@" .. kind.soft .. "," .. kind.test .. "]"

    return command .. " " .. own .. back .. "\n/stopmacro " .. own
        .. "\n/target " .. mouse .. "\n/stopmacro " .. mouse
        .. "\n/target " .. soft .. "\n/stopmacro " .. soft
        .. "\n" .. text
end

function keybinds.layerOn()
    return xiv.setting("keyLayer") and xiv.Pad.SET_KEY ~= keybinds.LAYER_MOD
end

local function buildPointer()
    local button = CreateFrame("Button", "XIVForeverPoint", UIParent, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyDown")
    button:SetAttribute("type", "macro")
    button:SetAttribute("useOnKeyDown", true)
    return button
end

function keybinds.claim()
    if InCombatLockdown() then
        keybinds.pending = true
        return false
    end
    keybinds.pending = false

    local sheathe = {}
    if xiv.setting("keySheathe") then
        sheathe[keybinds.SHEATHE_KEY] = "TOGGLESHEATH"
    end
    xiv.Binds.claim("sheathe", sheathe, true, false, true)

    keybinds.pointer = keybinds.pointer or buildPointer()
    local macro = keybinds.POINT[xiv.setting("keyPoint")]
    local point = {}
    if macro then
        keybinds.pointer:SetAttribute("macrotext", macro)
        point[keybinds.POINT_KEY] = "XIVForeverPoint"
    end
    xiv.Binds.claim("point", point, true)
    return true
end

xiv.on("PLAYER_LOGIN", function()
    keybinds.claim()
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if keybinds.pending then
        keybinds.claim()
    end
end)
