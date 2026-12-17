local _, xiv = ...

local keybinds = {}
xiv.Keybinds = keybinds

keybinds.LAYER_MOD = "PADLSHOULDER"
keybinds.ZOOM_TAKE = 0.25
keybinds.ZOOM_SPEED = 20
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
keybinds.ACT = "[@target,exists] 1; [@softinteract,exists] 1; [@mouseover,exists] 0; [@softenemy,harm,nodead] 0; "
    .. "[@softfriend,help] 0; 1"
keybinds.ATTACK = "[@softinteract,exists,noharm] 0; [@softinteract,exists,dead] 0; [@target,harm,nodead] 1; 0"
keybinds.ATTACK_BUTTON = "XIVForeverInteractAttack"
keybinds.OPEN_CLAIM = "bare"
keybinds.SELECT = "selectTarget"
keybinds.NATIVE = "native"
keybinds.THIRD_PERSON = 15
keybinds.pending = false
keybinds.zoom = nil
keybinds.select = nil
keybinds.hint = nil
keybinds.layerHeld = false
keybinds.l1Held = false
keybinds.flipped = false
keybinds.thirdZoom = keybinds.THIRD_PERSON

local SELECT_APPLY = [[
    self:ClearBindings()
    local attacks = self:GetAttribute("xiv-nattack")
    if self:GetAttribute("xiv-attack") and attacks > 0 then
        local button = self:GetAttribute("xiv-attack-button")
        for n = 1, attacks do
            self:SetBindingClick(true, self:GetAttribute("xiv-attack-" .. n), button)
        end
    elseif self:GetAttribute("xiv-act") or self:GetAttribute("xiv-object") then
        for n = 1, self:GetAttribute("xiv-nselect") do
            self:SetBinding(true, self:GetAttribute("xiv-select-" .. n), "INTERACTTARGET")
        end
    end
]]

local SELECT_YIELD = [[
    self:RunAttribute("xiv-apply")
    local crossbar = self:GetFrameRef("xiv-crossbar")
    if crossbar and crossbar:GetAttribute("xiv-mode") ~= "none" then
        crossbar:RunAttribute("xiv-apply")
    end
]]

local SELECT_STATE = [[
    self:SetAttribute("xiv-act", (newstate == 1 or newstate == "1") and 1 or nil)
    self:RunAttribute("xiv-apply-yield")
]]

local ATTACK_STATE = [[
    self:SetAttribute("xiv-attack", (newstate == 1 or newstate == "1") and 1 or nil)
    self:RunAttribute("xiv-apply-yield")
]]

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

function keybinds.zoomOn()
    return xiv.Controls.stickHeld("zoom") == xiv.Controls.LAYER
end

function keybinds.layerOn()
    if xiv.Pad.SET_KEY ~= xiv.Controls.R1 then
        return false
    end
    return keybinds.zoomOn() or #xiv.Controls.generic(xiv.Controls.LAYER) > 0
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

local function holdZoom(held)
    local zoom = keybinds.zoom
    if held then
        zoom.stick = cameraStick()
        zoom.speed = tonumber(C_CVar.GetCVar("cameraZoomSpeed")) or keybinds.ZOOM_SPEED
        zoom.y = 0
        zoom:Show()
        return
    end

    zoom:Hide()
    if zoom.taken then
        letGo(zoom)
    end
    keybinds.unflip()
end

function keybinds.layerChanged()
    local held = xiv.Crossbar.header:GetAttribute("xiv-layer-on") == 1
    if held == keybinds.layerHeld then
        return
    end

    keybinds.layerHeld = held and keybinds.zoomOn()
    holdZoom(keybinds.layerHeld)
end

function keybinds.l1Changed(down)
    if down == keybinds.l1Held then
        return
    end

    keybinds.l1Held = down
    if xiv.Controls.stickHeld("zoom") == xiv.Controls.L1 then
        holdZoom(down)
        return
    end
    keybinds.unflip()
end

function keybinds.firstPerson()
    local zoom = GetCameraZoom()
    if zoom > 0 then
        keybinds.thirdZoom = zoom
        CameraZoomIn(zoom)
        return
    end
    CameraZoomOut(keybinds.thirdZoom)
end

local function buildSelect()
    local header = CreateFrame("Frame", "XIVForeverSelect", UIParent, "SecureHandlerStateTemplate")
    header:SetAttribute("xiv-apply", SELECT_APPLY)
    header:SetAttribute("xiv-apply-yield", SELECT_YIELD)
    header:SetAttribute("xiv-nselect", 0)
    header:SetAttribute("xiv-nattack", 0)
    header:SetAttribute("xiv-attack-button", keybinds.ATTACK_BUTTON)
    header:SetAttribute("_onstate-act", SELECT_STATE)
    header:SetAttribute("_onstate-attack", ATTACK_STATE)
    RegisterStateDriver(header, "act", keybinds.ACT)
    RegisterStateDriver(header, "attack", keybinds.ATTACK)
    keybinds.select = header

    local attack = CreateFrame("Button", keybinds.ATTACK_BUTTON, UIParent, "SecureActionButtonTemplate")
    attack:RegisterForClicks("AnyDown")
    attack:SetAttribute("useOnKeyDown", true)
    attack:SetAttribute("type", "macro")
    attack:SetAttribute("macrotext", xiv.Crossbar.START_ATTACK)
end

local function hintGlyph(soft)
    local glyph = soft.xivHint
    if glyph then
        return glyph
    end
    glyph = soft:CreateTexture(nil, "OVERLAY")
    glyph:SetPoint("CENTER", soft.Icon, "CENTER")
    soft.xivHint = glyph
    return glyph
end

local function hintKey()
    if xiv.setting("buttonHints") == keybinds.NATIVE then
        return nil
    end

    local header = keybinds.select
    local cells = xiv.MenuView.CELLS
    for n = 1, header:GetAttribute("xiv-nselect") do
        local key = header:GetAttribute("xiv-select-" .. n)
        if cells[key] then
            return key
        end
    end
    for _, key in ipairs(xiv.Crossbar.interactKeys()) do
        if cells[key] then
            return key
        end
    end
    return nil
end

local function hintPlate(plate)
    if plate:IsForbidden() then
        return
    end
    local soft = plate.UnitFrame.SoftTargetFrame
    local icon = soft.Icon
    local glyph = hintGlyph(soft)
    local key = keybinds.hint
    if not key or not icon:IsShown() then
        icon:SetAlpha(1)
        glyph:Hide()
        return
    end

    local view = xiv.MenuView
    local cell = view.CELLS[key]
    local height = icon:GetHeight()
    glyph:SetTexture(view.TEXTURES .. (view.GLYPH_FILES[xiv.Pad.style()] or view.GLYPH_FILES.Letters))
    glyph:SetTexCoord(cell[1] / view.GLYPH_TEXTURE_W, (cell[1] + cell[3]) / view.GLYPH_TEXTURE_W,
        cell[2] / view.GLYPH_TEXTURE_H, (cell[2] + cell[4]) / view.GLYPH_TEXTURE_H)
    glyph:SetSize(cell[3] * height / cell[4], height)
    glyph:Show()
    icon:SetAlpha(0)
end

function keybinds.hints()
    keybinds.hint = hintKey()
    for _, plate in ipairs(C_NamePlate.GetNamePlates()) do
        hintPlate(plate)
    end
end

local function objectAhead()
    return not xiv.Binds.inFight and UnitIsGameObject("softinteract") or nil
end

local function softChanged()
    local header = keybinds.select
    local object = objectAhead()
    if InCombatLockdown() or header:GetAttribute("xiv-object") == object then
        return
    end
    header:SetAttribute("xiv-object", object)
    header:Execute([[ self:RunAttribute("xiv-apply-yield") ]])
end

local function claimedElsewhere(key)
    for name, claim in pairs(xiv.Binds.claims) do
        if name ~= keybinds.OPEN_CLAIM and claim.keys[key] then
            return true
        end
    end
    return false
end

function keybinds.selectKeys()
    if InCombatLockdown() then
        return
    end

    local header = keybinds.select
    local count = 0
    for _, entry in ipairs(xiv.Controls.generic("")) do
        if entry.action.key == keybinds.SELECT and not xiv.Binds.stepped[entry.key] then
            count = count + 1
            header:SetAttribute("xiv-select-" .. count, entry.key)
        end
    end
    header:SetAttribute("xiv-nselect", count)

    local attacks = 0
    if xiv.Crossbar.enabled and xiv.setting("xhbAttackHold") then
        for n = 1, count do
            attacks = attacks + 1
            header:SetAttribute("xiv-attack-" .. attacks, header:GetAttribute("xiv-select-" .. n))
        end
        for _, key in ipairs(xiv.Crossbar.interactKeys()) do
            if not xiv.Binds.stepped[key] and not claimedElsewhere(key) then
                attacks = attacks + 1
                header:SetAttribute("xiv-attack-" .. attacks, key)
            end
        end
    end
    header:SetAttribute("xiv-nattack", attacks)

    header:SetAttribute("xiv-object", objectAhead())
    header:Execute([[ self:RunAttribute("xiv-apply") ]])

    keybinds.hints()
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

function keybinds.run(action)
    if action.settings then
        xiv.Menu.openTo(action)
        return
    end
    action.run()
end

local function insecureDoer(action, name)
    local button = CreateFrame("Button", name, UIParent)
    button:RegisterForClicks("AnyDown")
    button:SetScript("OnClick", function()
        keybinds.run(action)
    end)
    return button
end

local function secureDoer(action, name)
    local button = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyDown")
    button:SetAttribute("useOnKeyDown", true)
    if action.item then
        button:SetAttribute("type", "item")
        button:SetAttribute("item", "item:" .. action.item)
    else
        button:SetAttribute("type", "macro")
    end
    return button
end

function keybinds.doer(action)
    local name = xiv.Controls.doerName(action)
    local button = rawget(_G, name)
    if not button then
        if action.run or action.settings then
            button = insecureDoer(action, name)
        else
            button = secureDoer(action, name)
        end
    end
    if action.macro then
        button:SetAttribute("macrotext", xiv.Actions.macroText(action))
    end
    return button
end

function keybinds.prepare(action)
    if action.macro or action.item or action.run or action.settings then
        keybinds.doer(action)
    end
    return xiv.Controls.route(action)
end

function keybinds.holdKeys()
    local keys = {}
    if xiv.Crossbar.enabled then
        keys[xiv.Pad.LEFT_TRIGGER] = true
        keys[xiv.Pad.RIGHT_TRIGGER] = true
        if xiv.setting("xhbSetChange") then
            keys[xiv.Pad.SET_KEY] = true
        end
    end
    return keys
end

function keybinds.claim()
    if InCombatLockdown() then
        keybinds.pending = true
        return false
    end
    keybinds.pending = false

    local holds = keybinds.holdKeys()
    local clicks = {}
    local commands = {}
    for _, entry in ipairs(xiv.Controls.generic("")) do
        local tap = entry.action.key == "setNext" and entry.key == xiv.Pad.SET_KEY
        if not holds[entry.key] and not tap and not xiv.AutoRun.takes(entry) then
            local kind, target = keybinds.prepare(entry.action)
            if kind == "command" then
                commands[entry.key] = target
            elseif kind == "click" then
                clicks[entry.key] = target
            end
        end
    end
    xiv.Binds.claim("chords", clicks, true)
    xiv.Binds.claim("chords-cmd", commands, true, false, true)
    xiv.AutoRun.apply()
    return true
end

xiv.on("PLAYER_LOGIN", function()
    buildCamera()
    buildSelect()
    hooksecurefunc(NamePlateDriverFrame, "UpdateSoftTargetIconInternal", function(_, plate)
        hintPlate(plate)
    end)
    xiv.Binds.onCommit(keybinds.selectKeys, true)
    xiv.Crossbar.onChange(keybinds.layerChanged)
    keybinds.claim()
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if keybinds.pending then
        keybinds.claim()
    end
end)

xiv.on("PLAYER_SOFT_INTERACT_CHANGED", softChanged)
