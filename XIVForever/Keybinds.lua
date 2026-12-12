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
    { key = "PADRSTICK", command = "CLICK XIVForeverLookBehind:LeftButton", label = "Look Behind" },
    { key = "PADFORWARD", command = "OPENRADIAL", label = "Game Menu" },
    { key = "PADBACK", command = "TOGGLEUI", label = "Hide Interface" },
    { key = "PADRSTICKUP", label = "Zoom", glyph = "PADRSTICKVERTICAL" },
}
keybinds.ZOOM_TAKE = 0.25
keybinds.ZOOM_SPEED = 20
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
keybinds.zoom = nil
keybinds.layerHeld = false
keybinds.flipped = false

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

local function zoomCamera(self, elapsed)
    if not self.taken then
        local stick = C_GamePad.GetDeviceMappedState().sticks[self.stick]
        local y = math.abs(stick.y)
        if y < keybinds.ZOOM_TAKE or y < math.abs(stick.x) then
            return
        end
        self.y = stick.y
        self.taken = true
        self:EnableGamePadStick(true)
    end

    if self.y > 0 then
        CameraZoomIn(self.speed * self.y * elapsed)
    else
        CameraZoomOut(-self.speed * self.y * elapsed)
    end
end

local function letGo(zoom)
    zoom.taken = false
    zoom:EnableGamePadStick(false)
end

local function zoomStick(self, stick, _, y)
    if stick ~= "Camera" then
        return
    end
    self.y = y
    if math.abs(y) < keybinds.ZOOM_TAKE then
        letGo(self)
    end
end

local function cameraStick()
    for index = 1, C_GamePad.GetDeviceMappedState().stickCount do
        if C_GamePad.StickIndexToConfigName(index - 1) == "Camera" then
            return index
        end
    end
    assert(false, "no camera stick")
end

function keybinds.unflip()
    if keybinds.flipped then
        FlipCameraYaw(180)
        keybinds.flipped = false
    end
end

local function lookBehind(_, _, down)
    if down then
        FlipCameraYaw(180)
        keybinds.flipped = true
        return
    end
    keybinds.unflip()
end

function keybinds.layerChanged()
    local held = xiv.Crossbar.header:GetAttribute("xiv-layer-on") == 1
    if held == keybinds.layerHeld then
        return
    end

    local zoom = keybinds.zoom
    if held then
        zoom.stick = cameraStick()
        zoom.speed = tonumber(C_CVar.GetCVar("cameraZoomSpeed")) or keybinds.ZOOM_SPEED
        zoom.y = 0
        zoom:Show()
        keybinds.layerHeld = true
        return
    end

    zoom:Hide()
    if zoom.taken then
        letGo(zoom)
    end
    keybinds.unflip()
    keybinds.layerHeld = false
end

local function buildCamera()
    local zoom = CreateFrame("Frame")
    zoom:Hide()
    zoom.taken = false
    zoom:SetScript("OnUpdate", zoomCamera)
    zoom:SetScript("OnGamepadStick", zoomStick)
    keybinds.zoom = zoom

    local behind = CreateFrame("Button", "XIVForeverLookBehind", UIParent)
    behind:RegisterForClicks("AnyDown", "AnyUp")
    behind:SetScript("OnClick", lookBehind)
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
    buildCamera()
    xiv.Crossbar.onChange(keybinds.layerChanged)
    keybinds.claim()
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if keybinds.pending then
        keybinds.claim()
    end
end)
