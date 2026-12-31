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
keybinds.FRESH = "[@target,harm,nodead] 0; [@softinteract,exists,noharm] 0; [@softinteract,exists,dead] 0; "
    .. "[@softinteract,exists] 1; [@softenemy,harm,nodead] 1; 0"
keybinds.FRESH_BUTTON = "XIVForeverInteractTarget"
keybinds.LOOT = "[@softinteract,exists,dead] 1; 0"
keybinds.TARGET_FRESH = "/target [@softinteract,harm,nodead][@softenemy,harm,nodead]"
keybinds.FRESH_ATTACK = "attack"
keybinds.FRESH_RANGED = "ranged"
keybinds.OPEN_CLAIM = "bare"
keybinds.CLAIMS = { bare = true, chords = true, ["chords-cmd"] = true }
keybinds.SELECT = "selectTarget"
keybinds.INTERACT = "interact"
keybinds.NATIVE = "native"
keybinds.AUTO_LOOT = "autoLootDefault"
keybinds.THIRD_PERSON = 15
keybinds.pending = false
keybinds.zoom = nil
keybinds.select = nil
keybinds.windows = nil
keybinds.guarded = false
keybinds.reach = nil
keybinds.hint = nil
keybinds.layerHeld = false
keybinds.l1Held = false
keybinds.flipped = false
keybinds.resting = false
keybinds.thirdZoom = keybinds.THIRD_PERSON
keybinds.freshWatched = false
keybinds.freshPending = false

local SELECT_APPLY = [[
    self:ClearBindings()
    if self:GetAttribute("xiv-ui") then
        return
    end
    local button = nil
    if self:GetAttribute("xiv-fresh") and self:GetAttribute("xiv-fresh-on") then
        button = self:GetAttribute("xiv-fresh-button")
    elseif self:GetAttribute("xiv-attack") and self:GetAttribute("xiv-hold") then
        button = self:GetAttribute("xiv-attack-button")
    end
    if button then
        for n = 1, self:GetAttribute("xiv-nattack") do
            self:SetBindingClick(true, self:GetAttribute("xiv-attack-" .. n), button)
        end
    elseif self:GetAttribute("xiv-loot-button") and not self:GetAttribute("xiv-far")
        and (self:GetAttribute("xiv-loot") or self:GetAttribute("xiv-object")) then
        for n = 1, self:GetAttribute("xiv-nloot") do
            self:SetBindingClick(true, self:GetAttribute("xiv-loot-" .. n), self:GetAttribute("xiv-loot-button"))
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

local FRESH_STATE = [[
    self:SetAttribute("xiv-fresh", (newstate == 1 or newstate == "1") and 1 or nil)
    self:RunAttribute("xiv-apply-yield")
]]

local LOOT_STATE = [[
    self:SetAttribute("xiv-loot", (newstate == 1 or newstate == "1") and 1 or nil)
    self:RunAttribute("xiv-apply-yield")
]]

local WINDOW_FOCUS = [[
    local header = self:GetFrameRef("xiv-select")
    if self:GetParent():IsShown() or not header:GetAttribute("xiv-fight") then
        return
    end
    header:SetAttribute("xiv-ui", 1)
    header:RunAttribute("xiv-apply")
    local guard = self:GetFrameRef("xiv-guard")
    if guard then
        guard:RunAttribute("xiv-lend")
    end
]]

local WINDOW_LEFT = [[
    local header = self:GetFrameRef("xiv-select")
    if not self:GetParent():IsShown() or not header:GetAttribute("xiv-ui") then
        return
    end
    header:SetAttribute("xiv-ui", nil)
    self:GetFrameRef("xiv-owner"):RunAttribute("xiv-return")
    local guard = self:GetFrameRef("xiv-guard")
    if guard then
        guard:SetAttribute("xiv-ui", nil)
    end
    header:RunAttribute("xiv-apply-yield")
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
    if held and not keybinds.resting then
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

function keybinds.restZoom(resting)
    keybinds.resting = resting
    if resting then
        holdZoom(false)
    end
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

local function macroButton(name, text)
    local button = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyDown")
    button:SetAttribute("useOnKeyDown", true)
    button:SetAttribute("type", "macro")
    button:SetAttribute("macrotext", text)
end

local function buildSelect()
    local header = CreateFrame("Frame", "XIVForeverSelect", UIParent, "SecureHandlerStateTemplate")
    header:SetAttribute("xiv-apply", SELECT_APPLY)
    header:SetAttribute("xiv-apply-yield", SELECT_YIELD)
    header:SetAttribute("xiv-nselect", 0)
    header:SetAttribute("xiv-nattack", 0)
    header:SetAttribute("xiv-nloot", 0)
    header:SetAttribute("xiv-attack-button", keybinds.ATTACK_BUTTON)
    header:SetAttribute("xiv-fresh-button", keybinds.FRESH_BUTTON)
    header:SetAttribute("_onstate-act", SELECT_STATE)
    header:SetAttribute("_onstate-attack", ATTACK_STATE)
    header:SetAttribute("_onstate-fresh", FRESH_STATE)
    header:SetAttribute("_onstate-loot", LOOT_STATE)
    RegisterStateDriver(header, "act", keybinds.ACT)
    RegisterStateDriver(header, "attack", keybinds.ATTACK)
    RegisterStateDriver(header, "loot", keybinds.LOOT)
    keybinds.select = header

    macroButton(keybinds.ATTACK_BUTTON, xiv.Crossbar.START_ATTACK)
    macroButton(keybinds.FRESH_BUTTON, keybinds.TARGET_FRESH)
end

local function watchWindows()
    local bar = rawget(_G, "GamepadMainActionBarFrame")
    if keybinds.windows or not bar then
        return
    end
    local windows = CreateFrame("Frame", "XIVForeverWindowFocus", bar.PageUnit.LeftIcon, "SecureHandlerShowHideTemplate")
    SecureHandlerSetFrameRef(windows, "xiv-select", keybinds.select)
    SecureHandlerSetFrameRef(windows, "xiv-owner", xiv.Binds.owner)
    windows:SetAttribute("_onhide", WINDOW_FOCUS)
    windows:SetAttribute("_onshow", WINDOW_LEFT)
    keybinds.windows = windows
end

local function lendGuard(lent)
    local guard = xiv.Crossbar.guard
    if not guard then
        return
    end
    if keybinds.windows and not keybinds.guarded then
        SecureHandlerSetFrameRef(keybinds.windows, "xiv-guard", guard)
        keybinds.guarded = true
    end
    guard:SetAttribute("xiv-ui", lent)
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

local function usableAhead()
    return UnitIsGameObject("softinteract") or UnitIsDead("softinteract")
end

local function farAhead()
    return not xiv.Binds.inFight and usableAhead() and not UnitIsInInteractRange("softinteract") or nil
end

local function lookAhead()
    local header = keybinds.select
    local object = objectAhead()
    local far = farAhead()
    if InCombatLockdown() or (header:GetAttribute("xiv-object") == object and header:GetAttribute("xiv-far") == far) then
        return
    end
    header:SetAttribute("xiv-object", object)
    header:SetAttribute("xiv-far", far)
    header:Execute([[ self:RunAttribute("xiv-apply-yield") ]])
end

local function buildReach()
    local reach = CreateFrame("Frame")
    reach:Hide()
    reach:SetScript("OnUpdate", lookAhead)
    keybinds.reach = reach
end

local function softChanged()
    keybinds.reach:SetShown(usableAhead())
    lookAhead()
end

local function matchAutoLoot()
    C_AutoLoot.SetUseAutoLootToggle(C_CVar.GetCVarBool(keybinds.AUTO_LOOT))
end

local function claimedElsewhere(key)
    for name, claim in pairs(xiv.Binds.claims) do
        if name ~= keybinds.OPEN_CLAIM and claim.keys[key] then
            return true
        end
    end
    return false
end

local function free(key)
    local holder = xiv.Binds.holders[key]
    return not xiv.Binds.stepped[key] and (holder == nil or keybinds.CLAIMS[holder] == true)
end

local function rangedWeapon()
    local item = GetInventoryItemID("player", INVSLOT_RANGED)
    if not item then
        return false
    end
    local _, _, _, _, _, class = C_Item.GetItemInfoInstant(item)
    return class == Enum.ItemClass.Weapon
end

function keybinds.freshOn()
    local mode = xiv.setting("interactNew")
    if mode == keybinds.FRESH_ATTACK then
        return nil
    end
    if mode == keybinds.FRESH_RANGED and not rangedWeapon() then
        return nil
    end
    return 1
end

function keybinds.watchFresh(on)
    local header = keybinds.select
    header:SetAttribute("xiv-fresh-on", keybinds.freshOn())
    if on == keybinds.freshWatched then
        return
    end
    keybinds.freshWatched = on
    if on then
        RegisterStateDriver(header, "fresh", keybinds.FRESH)
        return
    end
    UnregisterStateDriver(header, "fresh")
    header:SetAttribute("xiv-fresh", nil)
end

function keybinds.selectKeys()
    if InCombatLockdown() then
        return
    end

    local lent = xiv.Binds.lent and 1 or nil
    watchWindows()
    lendGuard(lent)
    local header = keybinds.select
    header:SetAttribute("xiv-fight", xiv.Binds.inFight and 1 or nil)
    header:SetAttribute("xiv-ui", lent)

    local count = 0
    local loots = 0
    for _, entry in ipairs(xiv.Controls.generic("")) do
        local select = entry.action.key == keybinds.SELECT
        if (select or entry.action.key == keybinds.INTERACT) and free(entry.key) then
            loots = loots + 1
            header:SetAttribute("xiv-loot-" .. loots, entry.key)
            if select then
                count = count + 1
                header:SetAttribute("xiv-select-" .. count, entry.key)
            end
        end
    end
    header:SetAttribute("xiv-nselect", count)
    header:SetAttribute("xiv-nloot", loots)
    header:SetAttribute("xiv-loot-button", xiv.Crossbar.interactButton())

    local hold = xiv.Crossbar.enabled and xiv.setting("xhbAttackHold")
    local fresh = xiv.setting("interactNew") ~= keybinds.FRESH_ATTACK
    local attacks = 0
    if hold or fresh then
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
    header:SetAttribute("xiv-hold", hold or nil)
    keybinds.watchFresh(fresh)

    header:SetAttribute("xiv-object", objectAhead())
    header:SetAttribute("xiv-far", farAhead())
    header:Execute([[ self:RunAttribute("xiv-apply") ]])

    keybinds.hints()
end

local function buildCamera()
    local zoom = CreateFrame("Frame")
    zoom:Hide()
    zoom.taken = false
    zoom:SetScript("OnUpdate", zoomCamera)
    zoom:SetScript("OnGamepadStick", zoomStick)
    zoom:EnableGamePadStick(false)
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
    buildReach()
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
    if keybinds.freshPending then
        keybinds.freshPending = false
        keybinds.selectKeys()
    end
end)

xiv.on("PLAYER_EQUIPMENT_CHANGED", function(_, slot)
    if slot ~= INVSLOT_RANGED or xiv.setting("interactNew") ~= keybinds.FRESH_RANGED then
        return
    end
    if InCombatLockdown() then
        keybinds.freshPending = true
        return
    end
    keybinds.selectKeys()
end)

xiv.on("PLAYER_SOFT_INTERACT_CHANGED", softChanged)

xiv.on("PLAYER_ENTERING_WORLD", matchAutoLoot)
xiv.on("LOOT_CLOSED", matchAutoLoot)
xiv.on("CVAR_UPDATE", function(_, name)
    if name == keybinds.AUTO_LOOT then
        matchAutoLoot()
    end
end)
