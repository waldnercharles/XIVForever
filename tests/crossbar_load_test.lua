local dir = arg[1]
local said = {}
local overrides = {}
local frames = {}
local combat = false
local timers = {}
local cursor = nil
local regions = 0
local function noop() end
local function newObject(kind, name)
    local o = { kind = kind, name = name, attrs = {}, scripts = {}, shown = true, alpha = 1, children = {}, points = {} }
    local mt = {}
    mt.__index = function(t, k)
        if type(k) ~= "string" or not k:match("^%u") then
            return nil
        end
        return function(self, ...)
            return nil
        end
    end
    setmetatable(o, mt)
    function o:SetAttribute(k, v) self.attrs[k] = v if rawget(self, "hook") then self.hook(self, k, v) end end
    function o:GetAttribute(k) return self.attrs[k] end
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:GetScript(k) return self.scripts[k] end
    function o:HookScript(k, fn)
        if k == "OnAttributeChanged" then
            self.hook = fn
            return
        end
        local hooked = rawget(self, "hooked") or {}
        rawset(self, "hooked", hooked)
        hooked[k] = hooked[k] or {}
        table.insert(hooked[k], fn)
    end
    function o:CreateTexture() regions = regions + 1 return newObject("Texture") end
    function o:CreateMaskTexture() regions = regions + 1 return newObject("MaskTexture") end
    function o:AddMaskTexture(m) self.mask = m end
    function o:RemoveMaskTexture(m) if self.mask == m then self.mask = nil end end
    function o:CreateFontString() regions = regions + 1 return newObject("FontString") end
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:SetShown(v) self.shown = v and true or false end
    function o:IsShown() return self.shown end
    function o:IsVisible() return self.shown end
    function o:SetAlpha(a) self.alpha = a end
    function o:GetAlpha() return self.alpha end
    function o:RegisterEvent(e) local list = rawget(self, "events") or {} rawset(self, "events", list) list[e] = true end
    function o:SetText(t) self.text = t end
    function o:SetFont(path, size, flags) self.font, self.fontSize, self.fontFlags = path, size, flags end
    function o:GetFrameLevel() return 1 end
    function o:SetParent(p) self.parent = p end
    function o:GetParent() return self.parent end
    function o:GetStringWidth() return #(tostring(self.text or "")) * 9 end
    function o:SetScale(s) self.scale = s end
    function o:GetEffectiveScale() return (self.scale or 1) * (self.parent and self.parent:GetEffectiveScale() or 1) end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:GetWidth() return self.width or 0 end
    function o:GetHeight() return self.height or 0 end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel, relPoint, x, y } end
    function o:ClearAllPoints() self.points = {} end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:SetFrameLevel(l) self.level = l end
    function o:SetCooldown(start, duration) self.start, self.duration = start, duration end
    function o:Clear() self.start, self.duration = nil, nil end
    function o:SetHideCountdownNumbers(v) self.hideNumbers = v end
    function o:SetCountdownFont(font) self.countdownFont = font end
    function o:SetSwipeTexture(t) self.swipe = t end
    function o:SetVertexColor(r, g, b) self.vertex = { r, g, b } end
    return o
end
CreateFrame = function(kind, name, parent, template)
    local o = newObject(kind, name)
    if kind == "Cooldown" then
        local countdown = newObject("FontString")
        function o:GetCountdownFontString() return countdown end
    end
    o.template = template
    o.parent = parent
    if kind == "AuraContainer" then
        function o:SetUnit(unit) self.unit = unit end
        function o:AddAuraSlot(key, filter, options) self.slot = { key = key, filter = filter, options = options } end
        function o:SetEnabled(on) self.enabled = on end
        function o:UpdateAllAuras() self.updates = (self.updates or 0) + 1 end
    end
    if template == "ActionButtonSpellAlertTemplate" then
        o.ProcStartAnim = { plays = 0, Play = function(self) self.plays = self.plays + 1 end, Stop = function() end }
    end
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject("Frame", "UIParent")
UIParent.width, UIParent.height = 1920, 1080
GameTooltip = newObject("GameTooltip", "GameTooltip")
GamepadMainActionBarFrame = newObject("Frame", "GamepadMainActionBarFrame")
GamepadMainActionBarFrame.PageUnit = newObject("Frame", "GamepadMainActionBarFramePageUnit")
GamepadMainActionBarFrame.PageUnit.events = { ACTIONBAR_SLOT_CHANGED = true }
function GamepadMainActionBarFrame.PageUnit:UnregisterEvent(e) self.events[e] = nil end
function GamepadMainActionBarFrame.PageUnit:InitializeGamepad() self:RegisterEvent("ACTIONBAR_SLOT_CHANGED") end
local topButtons = {}
for index = 1, 8 do
    topButtons[index] = newObject("CheckButton", "GameTopBarButton" .. index)
    topButtons[index].GetName = function(self) return self.name end
end
GamepadMainActionBarFrame.PageUnit.actionBars = { topBar = { GetActionButtonByIndex = function(_, index) return topButtons[index] end } }
GamepadMainActionBarFrame.PageUnit.actionBars.shortcutsBar = { dpadLeftButton = { GetName = function() return "GameShortcutsLeft" end },
    GetActionButtonByIndex = function(self, index)
        self.buttons = self.buttons or {}
        self.buttons[index] = self.buttons[index] or { wraps = {}, GetName = function() return "GameShortcuts" .. index end }
        return self.buttons[index]
    end }
local padActions = { "PADDLEFT", "PADDUP", "PADDRIGHT", "PADDDOWN", "PAD3", "PAD4", "PAD2", "PAD1" }
GetBindingKey = function(command)
    local index = tonumber(string.match(command, "^GAMEPADACTIONBUTTON(%d)$"))
    return index and padActions[index] or nil
end
GetTime = function() return 100 end
GetInstanceInfo = function() return "", "none", 0, "", 0, 0, false, 0 end
C_Map = { GetBestMapForUnit = function() return nil end }
GetBindingAction = function(key)
    if key == "PAD2" and GamepadActionBarEditFrame.activeMode == "BIND_ACTION" then
        return "CLICK InputFunctionBindingButton_PAD2:LeftButton"
    end
    return gameBindings and gameBindings[key] or ""
end
GAMEPAD_FACE_RIGHT = "PAD2"
local editorButton = newObject("CheckButton", "GameEditorTopBarButton1")
GamepadActionBarEditFrame = {
    activeMode = "INACTIVE",
    shown = false,
    hooks = {},
    PageUnit = { actionBars = { topBar = { GetActionButtonByIndex = function() return editorButton end } } },
    BindingInfoFrame = {
        ActionIcon = { GetTexture = function() return 136048 end },
        ActionName = { GetText = function() return "Lightning Bolt" end },
    },
}
function GamepadActionBarEditFrame:SetAlpha(alpha) self.alpha = alpha end
function GamepadActionBarEditFrame:IsShown() return self.shown end
function GamepadActionBarEditFrame:HookScript(script, fn) self.hooks[script] = fn end
function GamepadActionBarEditFrame:EnableGamePadButton(enabled) self.listens = enabled end
function GamepadActionBarEditFrame:StartListeningForButtons() self.listens = true end
function GamepadActionBarEditFrame:EnterBindingMode() self.activeMode = "BIND_ACTION" self:StartListeningForButtons() end
function GamepadActionBarEditFrame:ExitBindingMode() self.activeMode = "INACTIVE" self.exited = true end
function GamepadActionBarEditFrame:BindSpellBookItem(slot, bank)
    self.pickupFunc = C_SpellBook.PickupSpellBookItem
    self.pickupParams = { slot, bank }
    self:EnterBindingMode()
end
InCombatLockdown = function() return combat end
securecallfunction = function(fn, ...) return fn(...) end
hooksecurefunc = function(a, b, c)
    if type(a) == "table" then
        local orig = a[b]
        a[b] = function(...) local r = { orig(...) } c(...) return unpack(r) end
    end
end
C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
NamePlateDriverFrame = { UpdateSoftTargetIconInternal = function() end }
C_NamePlate = C_NamePlate or { GetNamePlates = function() return {} end }
UnitIsGameObject = function() return false end
SecureHandlerSetFrameRef = function(frame, label, ref) local refs = rawget(frame, "refs") or {} rawset(frame, "refs", refs) refs[label] = ref end
UnitClass = function() return "Priest", "PRIEST" end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
UnregisterStateDriver = function(frame, state) local d = rawget(frame, "drivers") if d then d[state] = nil end end
local function flushTimers() local t = timers timers = {} for _, fn in ipairs(t) do fn() end end
SetOverrideBindingClick = function(owner, prio, key, target, button) overrides[owner.name] = overrides[owner.name] or {} overrides[owner.name][key] = target end
SetOverrideBinding = function(owner, prio, key, command) overrides[owner.name] = overrides[owner.name] or {} overrides[owner.name][key] = command end
ClearOverrideBindings = function(owner) overrides[owner.name] = {} end
SecureHandlerWrapScript = function(frame, script, header, body) frame.wrapped = body end
SecureHandlerExecute = function(frame, body) rawset(frame, "executed", (rawget(frame, "executed") or 0) + 1) end
RegisterStateDriver = function(frame, state, value) local d = rawget(frame, "drivers") or {} rawset(frame, "drivers", d) d[state] = value end
C_CVar = { GetCVar = function(name)
    if name == "GamePadEmulateShift" then return "PADLTRIGGER" end
    if name == "GamePadEmulateCtrl" then return "PADRTRIGGER" end
    return "none"
end }
date = date or os.date
GetBuildInfo = GetBuildInfo or function() return "1.60.1" end
IsShiftKeyDown = IsShiftKeyDown or function() return false end
IsControlKeyDown = IsControlKeyDown or function() return false end
IsAltKeyDown = IsAltKeyDown or function() return false end
C_GamePad = { ButtonBindingToIndex = function(key) if key == "PADLSHOULDER" then return 4 end if key == "PADLTRIGGER" then return 6 end if key == "PADRTRIGGER" then return 7 end return nil end, GetDeviceMappedState = function() return { buttons = padButtons or {} } end }
local cvarWrites = {}
CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end
C_CVar.SetCVar = function(name, value) cvarWrites[#cvarWrites + 1] = { name = name, value = value } end
C_CVar.SetTempCVar = function(name, value) cvarWrites[#cvarWrites + 1] = { name = name, value = value, temp = true } end
InputUtil = { GetCurrentInterfaceStyle = function() return 1 end, IsGamepadUIEnabled = function() return true end }
Enum = Enum or {}
Enum.InputDeviceInterfaceType = { Mkb = 0, Gamepad = 1 }
Enum.BindingContext = { GamepadModeInGameCore = 9 }
GamepadMode = { FrameControlsManager = { shown = 0 }, PopupHandler = { visiblePopups = {} } }
function GamepadMode.FrameControlsManager:GetShownFrameCount() return self.shown end
function GamepadMode.FrameControlsManager:FrameShown() end
function GamepadMode.FrameControlsManager:FrameHidden() end
function GamepadMode.FrameControlsManager:SetUIFocusState() end
local setUIFocusState = GamepadMode.FrameControlsManager.SetUIFocusState
GamepadRadial = { shown = false, IsShown = function(self) return self.shown end, HookScript = function() end }
C_KeyBindings = { active = true }
C_KeyBindings.IsBindingContextActive = function() return C_KeyBindings.active end
C_KeyBindings.DeactivateBindingContext = function() C_KeyBindings.active = false end
C_KeyBindings.ActivateBindingContext = function() C_KeyBindings.active = true end
local stack = { bindingSetStack = {} }
function stack:AddBindingSet(set) table.insert(self.bindingSetStack, set) end
function stack:RemoveSet(set) for i, s in ipairs(self.bindingSetStack) do if s == set then table.remove(self.bindingSetStack, i) end end end
function stack:ClearBindings() end
GamepadSharedUtility = { InputBindingManager = stack }
C_AddOns = { IsAddOnLoaded = function(name) return name == "ControllerForever" end }
local overlays, unusable, castTimes, spellCosts, cooldowns = {}, {}, {}, {}, {}
local spellNames = { [116] = "Frostbolt", [5308] = "Execute", [686] = "Shadow Bolt", [5143] = "Arcane Missiles" }
C_SpellActivationOverlay = { IsSpellOverlayed = function(id) return overlays[id] == true end }
C_Spell = {
    GetSpellName = function(id) return spellNames[id] or "Fireball" end,
    GetSpellTexture = function(id) return 135812 end,
    GetSpellCooldown = function(id) return cooldowns[id] or { startTime = 0, duration = 0, modRate = 1, isActive = false, isOnGCD = false } end,
    IsSpellUsable = function(id) return not unusable[id], false end,
    GetSpellInfo = function(id) return { castTime = castTimes[id] or 2500 } end,
    GetSpellPowerCost = function(id) return { { type = 0, cost = spellCosts[id] or 30 } } end,
    PickupSpell = function(id) cursor = { "spell", 1, "spell", id } end,
}
local spellBook = { { 403, "Lightning Bolt", "Rank 1" }, { 529, "Lightning Bolt", "Rank 2" }, { 548, "Lightning Bolt", "Rank 3" }, { 556, "Astral Recall", "" } }
for _, entry in ipairs(spellBook) do
    spellNames[entry[1]] = entry[2]
end
Enum.SpellBookSpellBank = { Player = 0, Pet = 1 }
Enum.SpellBookItemType = { None = 0, Spell = 1 }
C_Spell.GetSpellSubtext = function(id)
    for _, entry in ipairs(spellBook) do
        if entry[1] == id then return entry[3] end
    end
    return ""
end
C_SpellBook = {
    GetNumSpellBookSkillLines = function() return 1 end,
    GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = #spellBook } end,
    GetSpellBookItemInfo = function(slot) return { spellID = spellBook[slot][1], name = spellBook[slot][2], itemType = 1 } end,
    PickupSpellBookItem = function(slot) cursor = { "spell", slot, "spell", spellBook[slot][1] } end,
}
C_Item = { GetItemIconByID = function() return 1 end, GetItemCooldown = function() return 0, 0 end, PickupItem = function(id) cursor = { "item", id } end }
GetCursorInfo = function() if cursor then return unpack(cursor) end return nil end
ClearCursor = function() cursor = nil end
local actions = {}
C_GamepadUI = { GetFirstGamepadActionStorageSlotIndex = function() return 181 end }
C_ActionBar = {
    HasAction = function(a) return actions[a] ~= nil end,
    GetActionTexture = function(a) return actions[a] and 135812 or nil end,
    IsUsableAction = function() return true, false end,
    IsActionInRange = function() return nil end,
    GetActionDisplayCount = function() return "" end,
    IsCurrentAction = function() return false end,
}
GetActionInfo = function(a) local c = actions[a] if c then return c[1], c[4] or c[2] end return nil end
PlaceAction = function(a) local old = actions[a] actions[a] = cursor cursor = old end
PickupAction = function(a) local old = actions[a] actions[a] = nil cursor = old end
SlashCmdList = {}
CreateFont = function(name) local o = newObject("Font", name) _G[name] = o return o end
Settings = nil
print = print
local ns = {}
ns.Sounds = { EVENTS = {}, WINDOWS = {}, byKey = {}, fire = function(event) soundFired = (soundFired or 0) + 1 end, ui = function(key) uiSounds = uiSounds or {} uiSounds[#uiSounds + 1] = key end, cursor = function() uiSounds = uiSounds or {} uiSounds[#uiSounds + 1] = "cursor" end, accept = function() uiSounds = uiSounds or {} uiSounds[#uiSounds + 1] = "accept" end, back = function() uiSounds = uiSounds or {} uiSounds[#uiSounds + 1] = "back" end, blocked = function() uiSounds = uiSounds or {} uiSounds[#uiSounds + 1] = "blocked" end }
ns.Nameplates = { GROUPS = {} }
ns.FlyText = { LOOKS = { dealt = { glow = { 1, 0.45, 0.1 } }, taken = { glow = { 0.9, 0.12, 0.1 } },
    healed = { glow = { 0.3, 0.9, 0.25 } } } }
CLASS_ICON_TCOORDS = {}
for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID",
    "DEATHKNIGHT", "MONK", "DEMONHUNTER", "EVOKER" }) do
    CLASS_ICON_TCOORDS[class] = { 0, 0.25, 0, 0.25 }
end
GetLocale = function() return "enUS" end
ITEMS, MOUNT, GROUP, TARGETICONS, NONE = "Items", "Mount", "Group", "Target Icons", "None"
for mark = 1, 8 do _G["RAID_TARGET_" .. mark] = "Icon " .. mark end
UnitLevel = function() return 24 end
MAXEMOTEINDEX = 2
EMOTE1_TOKEN, EMOTE1_CMD1, EMOTE2_TOKEN, EMOTE2_CMD1 = "WAVE", "/wave", "DANCE", "/dance"
C_SpecializationInfo = { GetActiveSpecGroup = function() return 1 end }
C_Container = { GetContainerNumSlots = function() return 0 end }
C_SuperTrack = { GetSuperTrackedQuestID = function() return 0 end }
C_QuestLog = { GetNumQuestWatches = function() return 0 end }
for _, file in ipairs({ "Core.lua", "Words.lua", "Media.lua", "Appearance.lua", "JobIcons.lua", "Layout.lua", "Log.lua", "Actions.lua", "Controls.lua", "Pad.lua", "Binds.lua", "AutoRun.lua", "Keybinds.lua", "MapCommand.lua", "Crossbar.lua", "ProcSpells.lua", "Procs.lua", "Suggestions.lua", "DispelSpells.lua", "Dispels.lua", "CrossbarView.lua", "GameSettings.lua", "Music.lua", "GearWeights.lua", "GearEffects.lua", "GearCurves.lua", "GearChoice.lua", "Schema.lua", "Options.lua", "MainMenu.lua", "Window.lua", "MenuView.lua", "Menu.lua", "Placement.lua", "OwnItems.lua", "OwnActions.lua", "CrossbarEdit.lua" }) do
    local chunk = assert(loadfile(dir .. "/" .. file))
    chunk("XIVForever", ns)
end
ns.say = function(text) said[#said + 1] = text end
local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end
local failed = false
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

XIVForeverDB = { crossbar = true, xhbLR = true, xhbLRBar = "X1", xhbRLBar = "X2", xhbWXL = "2L", xhbForms = true,
    settingsVersion = ns.SETTINGS_VERSION }
XIVForeverCharDB = { crossbar = { set = 1, sets = {
    [1] = { L = { [8] = { kind = "spell", id = 133 } }, R = { [1] = { kind = "spell", id = 116 } } },
    [4] = { R = { [1] = { kind = "item", id = 6948 } } },
} } }
actions[194] = { "spell", 1, "spell", 5 }
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")
local owner = overrides["XIVForeverBindOwner"] or {}
check("login turns the cross hotbar on", ns.Crossbar.enabled)
check("the triggers go to the cross hotbar, since the game doesn't report its trigger emulation as Shift or Ctrl",
    owner["PADLTRIGGER"] == "XIVForeverTriggerL" and owner["CTRL-PADRTRIGGER"] == "XIVForeverTriggerR")
check("R1 goes to the set key", owner["PADRSHOULDER"] == "XIVForeverSetKey" and owner["SHIFT-PADRSHOULDER"] == "XIVForeverSetKey")
check("plain X presses the game bar's normal-page interact button, whatever page the game bar is stuck on", owner["PAD3"] == "GameTopBarButton5")
check("and the other face buttons and D-pad press its normal-page buttons too", owner["PAD1"] == "GameTopBarButton8" and owner["PADDUP"] == "GameTopBarButton2")
local header = _G.XIVForeverCrossbar
local guard = _G.XIVForeverGuard
local guarded = {}
for n = 1, guard.attrs["xiv-keys"] do guarded[guard.attrs["xiv-key-" .. n]] = guard.attrs["xiv-click-" .. n] end
check("a guard re-takes the triggers and R1 in fights, from windows opened mid-fight", guard.drivers.xivguard == "[combat] watch; idle"
    and guarded["PADLTRIGGER"] == "XIVForeverTriggerL" and guarded["CTRL-PADRTRIGGER"] == "XIVForeverTriggerR"
    and guarded["PADRSHOULDER"] == "XIVForeverSetKey" and guarded["PAD1"] == nil)
local triggerKeys = {}
for n = 1, guard.attrs["xiv-keys"] do triggerKeys[guard.attrs["xiv-key-" .. n]] = guard.attrs["xiv-trigger-" .. n] or false end
check("the guard marks which keys are triggers, to let them go while the game's hotbar editor is open",
    triggerKeys["PADLTRIGGER"] == true and triggerKeys["CTRL-PADRTRIGGER"] == true and triggerKeys["PADRSHOULDER"] == false)
check("and watches that editor's top bar securely, since it opens in fights too", editorButton.wrapped ~= nil
    and GamepadActionBarEditFrame.hooks.OnShow ~= nil and GamepadActionBarEditFrame.hooks.OnHide ~= nil)
GamepadActionBarEditFrame.shown = true
GamepadActionBarEditFrame.hooks.OnShow(GamepadActionBarEditFrame)
check("with the game's hotbar editor open, the triggers are the game's again, so its L2 and R2 bars work",
    overrides.XIVForeverBindOwner.PADLTRIGGER == nil and overrides.XIVForeverBindOwner.PADRTRIGGER == nil
    and overrides.XIVForeverBindOwner.PADRSHOULDER == "XIVForeverSetKey")
GamepadActionBarEditFrame.shown = false
GamepadActionBarEditFrame.hooks.OnHide(GamepadActionBarEditFrame)
check("and the cross hotbar takes them back when it closes", overrides.XIVForeverBindOwner.PADLTRIGGER == "XIVForeverTriggerL"
    and overrides.XIVForeverBindOwner.PADRTRIGGER == "XIVForeverTriggerR")
combat = true
GamepadActionBarEditFrame.hooks.OnShow(GamepadActionBarEditFrame)
check("in a fight the binding manager can't change them, so the cross hotbar claims again after the fight", ns.Crossbar.wanted == true
    and overrides.XIVForeverBindOwner.PADLTRIGGER == "XIVForeverTriggerL")
combat = false
ns.Crossbar.wanted = nil
ns.Crossbar.claim()
check("slot keys carry the trigger chords", header.attrs["xiv-key-8-2"] == "SHIFT-PAD1" and header.attrs["xiv-key-8-4"] == "CTRL-SHIFT-PAD1" and header.attrs["xiv-nvar"] == 4)
check("trigger indices are 1-based", header.attrs["xiv-lt-index"] == 7 and header.attrs["xiv-rt-index"] == 8)
check("set 1 left uses the game bar's page 1 LT slots", header.attrs["xiv-slot-1L-8"] == 192 and header.attrs["xiv-slot-1L-2"] == 185)
check("set 1 right uses its RT slots", header.attrs["xiv-slot-1R-1"] == 194 and header.attrs["xiv-slot-1R-8"] == 200)
check("the L2-first bar uses page 1's LT+RT slots", header.attrs["xiv-ex-LR-1"] == 202 and header.attrs["xiv-ex-LR-8"] == 208)
check("the R2-first bar uses page 2's LT+RT slots", header.attrs["xiv-ex-RL-1"] == 230 and header.attrs["xiv-ex-RL-8"] == 236)
check("double tap L2 uses set 2 left", header.attrs["xiv-ex-WXL-8"] == 220)
check("set 3 right is page 3", header.attrs["xiv-slot-3R-8"] == 256)
check("set 4 starts on keyboard bar slot 13", header.attrs["xiv-slot-4L-1"] == 13 and header.attrs["xiv-slot-4R-1"] == 21)
check("set 8 ends on keyboard bar slot 164", header.attrs["xiv-slot-8R-8"] == 164)
check("eight press buttons act on key down", _G.XIVForeverPress8 and _G.XIVForeverPress8.attrs.type == "action" and _G.XIVForeverPress8.attrs.useOnKeyDown == true)
local harm = _G.XIVForeverPress6.attrs["*macrotext-xivharm"]
check("starting auto-attack first clicks the separate cast button, down then up, as Controller Forever's macros click",
    harm == "/startattack [@target,harm,nodead]\n/click XIVForeverCast LeftButton 1\n/click XIVForeverCast LeftButton 0")
check("and never the press button it runs from", harm:find("XIVForeverPress", 1, true) == nil)
check("the cast button uses an action slot", _G.XIVForeverCast and _G.XIVForeverCast.attrs.type == "action")
check("form driver set", rawget(header, "drivers") and header.drivers.xivform == ns.Crossbar.FORM_DRIVER)
check("form sets follow the game's bonus bars, so a paladin's aura on the stance bar doesn't change the set", header.drivers.xivform:find("%[bonusbar:1%] 5") ~= nil and header.drivers.xivform:find("form:") == nil)
check("modifier driver follows the triggers", header.drivers.xivmods == "[mod:shift,mod:ctrl] LR; [mod:shift] L; [mod:ctrl] R; none")
check("the game bar is hidden while on", rawget(GamepadMainActionBarFrame, "alpha") == 0)
local pageUnit = GamepadMainActionBarFrame.PageUnit
check("the game bar stops re-checking its triggers on slot changes, so R2 held during a cast can't leave it on its R2 page", pageUnit.events.ACTIONBAR_SLOT_CHANGED == nil)
pageUnit:InitializeGamepad()
check("and stays that way when the game sets the gamepad up again", pageUnit.events.ACTIONBAR_SLOT_CHANGED == nil)
check("view is shown", ns.CrossbarView.root and rawget(ns.CrossbarView.root, "shown"))
local recastSlot = ns.CrossbarView.slots[1]
ns.CrossbarView.refreshSlots()
check("each icon is clipped to its frame's rounded corners", recastSlot.icon.mask == recastSlot.mask and recastSlot.mask ~= nil)
check("FFXIV's recast sweep is on by default", recastSlot.recastStyle == true and rawget(recastSlot.recast, "shown"))
XIVForeverDB.xhbRecastStyle = "game"
ns.CrossbarView.refreshSlots()
check("Game's own puts WoW's swipe back", recastSlot.recastStyle == false and not rawget(recastSlot.recast, "shown"))
XIVForeverDB.xhbRecastStyle = nil
ns.CrossbarView.refreshSlots()
flushTimers()
check("the first test's spell moves to set 1 left slot 8", actions[192] and actions[192][4] == 133)
check("its item moves to set 4 right slot 1", actions[21] and actions[21][2] == 6948)
check("a slot that already held something is left alone", actions[194][4] == 5)
check("the move happens once", XIVForeverCharDB.crossbar.moved == true)
check("and says so", said[#said] and said[#said]:find("onto your hotbars: 2.", 1, true) ~= nil and said[#said]:find("held something: 1.", 1, true) ~= nil)
check("the cursor is empty after moving", cursor == nil)

local function findSlot(key, index)
    for _, s in ipairs(ns.CrossbarView.slots) do if s.group.key == key and s.index == index then return s end end
end
local slot = findSlot("mainL", 7)
check("main left slot 7 shows set 1 left's action slot", slot.action == 191)
check("the both-trigger group shows the L2-first bar", findSlot("both", 1).action == 202)
check("it stays hidden until both triggers are held", not ns.CrossbarView.groups.both.shown)
header.attrs["xiv-mode"] = "RL"
ns.Crossbar.notify()
check("holding R2 then L2 shows the R2-first bar in the main row's place", ns.CrossbarView.groups.both.shown and findSlot("both", 1).action == 230 and not ns.CrossbarView.groups.mainL.shown)
check("and labels its bar", ns.CrossbarView.setText.text == "EXTRA" and ns.CrossbarView.setNumber.text == "2")
XIVForeverDB.xhbLRBar, XIVForeverDB.xhbRLBar = nil, nil
check("by default both orders show extra bar 1", ns.setting("xhbLRBar") == "X1" and ns.setting("xhbRLBar") == "X1")
XIVForeverDB.xhbLRBar, XIVForeverDB.xhbRLBar = "8L", "8R"
ns.Crossbar.refresh()
check("set 8's sides can show on the both-trigger bars", header.attrs["xiv-ex-LR-1"] == header.attrs["xiv-slot-8L-1"]
    and header.attrs["xiv-ex-RL-8"] == header.attrs["xiv-slot-8R-8"] and findSlot("both", 1).action == header.attrs["xiv-slot-8R-1"])
XIVForeverDB.xhbLRBar, XIVForeverDB.xhbRLBar = "X1", "X2"
ns.Crossbar.refresh()
header.attrs["xiv-mode"] = "none"
ns.Crossbar.notify()
check("letting go brings the sides back", ns.CrossbarView.groups.mainL.shown and not ns.CrossbarView.groups.both.shown)
local function lastLog(kind)
    local store = XIVForeverLog
    for back = 0, store.size - 1 do
        local index = (store.head - back - 1) % store.size + 1
        if store.k[index] == kind then
            return store.v[index]
        end
    end
    return nil
end
check("the event log starts a session", lastLog("session") ~= nil and lastLog("configure"):find("R2 is button 8") ~= nil)
padButtons = { [8] = true }
header:SetAttribute("xiv-mode", "R")
check("it notes each bar with the pad's buttons held and the game bar's page", (lastLog("xiv-mode") or ""):find("^R buttons 8 %-%-%- game bar ") ~= nil)
gameBindings = {}
for i, key in ipairs(ns.Pad.SLOT_KEYS) do gameBindings[key] = "CLICK XIVForeverPress" .. i .. ":LeftButton" end
gameBindings.PAD3 = "CLICK GameTopBarButton5:LeftButton"
ns.Crossbar.watcher.scripts.OnUpdate(ns.Crossbar.watcher, 0.25)
check("while a bar is up, the log notes a slot button that something else has taken", lastLog("lost") == "R PAD3>CLICK GameTopBarButton5:LeftButton")
gameBindings.PAD3 = "CLICK XIVForeverPress6:LeftButton"
ns.Crossbar.watcher.scripts.OnUpdate(ns.Crossbar.watcher, 0.25)
check("and notes when it comes back", lastLog("lost") == "R ")
gameBindings = nil
local clock = 100
local realTime = GetTime
GetTime = function() return clock end
padButtons = {}
local executedBefore = rawget(header, "executed") or 0
for _ = 1, 4 do
    clock = clock + 0.25
    ns.Crossbar.watcher.scripts.OnUpdate(ns.Crossbar.watcher, 0.25)
end
check("and a bar that stays up with its trigger let go", (lastLog("stuck") or ""):find("^R buttons  %-%-%- LT>.* RT>") ~= nil)
check("out of a fight it puts that bar away", (rawget(header, "executed") or 0) == executedBefore + 1)
header.attrs["xiv-mode"] = "none"
ns.Crossbar.watcher.scripts.OnUpdate(ns.Crossbar.watcher, 0.25)
check("the watch stops when the bar goes", not ns.Crossbar.watcher.shown)
local firedBefore = soundFired or 0
local setBefore = header.attrs["xiv-set"]
header:SetAttribute("xiv-set", setBefore == 3 and 4 or 3)
check("changing sets plays FFXIV's Change Hotbar sound", (soundFired or 0) == firedBefore + 1)
header:SetAttribute("xiv-set", header.attrs["xiv-set"])
check("but not when the set stays the same", (soundFired or 0) == firedBefore + 1)
header:SetAttribute("xiv-set", setBefore)
GetTime = realTime
check("a tap of R1 alone cycles from a live enemy target, and with none takes the enemy under the cursor, then the soft target, then the next",
    header.attrs["xiv-r1-tap"] == "/targetenemy [harm,nodead]\n/stopmacro [harm,nodead]\n/target [@mouseover,harm,nodead]\n/stopmacro [@mouseover,harm,nodead]\n/target [@softenemy,harm,nodead]\n/stopmacro [@softenemy,harm,nodead]\n/targetenemy")
check("L2/R2 + R1 targets the same way", header.attrs["xiv-target-next"] == header.attrs["xiv-r1-tap"])
XIVForeverDB.bind_nextEnemy = "TRIGGER+PADRSHOULDER"
gameBindings = { PADRSHOULDER = "TARGETNEARESTENEMYPLAYER" }
ns.Crossbar.refresh()
check("with Next Enemy off R1, the tap follows R1's game binding", header.attrs["xiv-r1-tap"] == ns.Keybinds.cycle("/targetenemyplayer")
    and header.attrs["xiv-r1-tap"]:find("^/targetenemyplayer %[harm,nodead%]\n") ~= nil and header.attrs["xiv-r1-tap"]:sub(-19) == "\n/targetenemyplayer")
gameBindings = { PADRSHOULDER = "TARGETNEARESTFRIEND" }
ns.Crossbar.refresh()
check("a friend binding looks for friends the same way, dead ones too",
    header.attrs["xiv-r1-tap"] == "/targetfriend [help]\n/stopmacro [help]\n/target [@mouseover,help]\n/stopmacro [@mouseover,help]\n/target [@softfriend,help]\n/stopmacro [@softfriend,help]\n/targetfriend")
gameBindings = { PADRSHOULDER = "CLICK SomeButton:LeftButton" }
ns.Crossbar.refresh()
check("including a click binding", header.attrs["xiv-r1-tap"] == "/click SomeButton LeftButton")
gameBindings = nil
XIVForeverDB.bind_nextEnemy = nil
ns.Controls.assign("character", 2, "PADRSHOULDER")
ns.Crossbar.refresh()
check("another action mapped to R1 alone takes the tap", header.attrs["xiv-r1-tap"] == "/click CharacterMicroButton"
    and XIVForeverDB.bind_nextEnemy == "|TRIGGER+PADRSHOULDER")
XIVForeverDB.bind_character = nil
XIVForeverDB.bind_nextEnemy = nil
ns.Crossbar.refresh()
local trigger = {}
for n = 1, header.attrs["xiv-ntc"] do
    trigger[header.attrs["xiv-tc-key-" .. n]] = header.attrs["xiv-tc-click-" .. n] or header.attrs["xiv-tc-cmd-" .. n]
end
check("L1 is ready to target the previous enemy while a trigger is held", header.attrs["xiv-target-cycle"] == 1 and trigger.PADLSHOULDER == "XIVForeverDo_prevEnemy"
    and _G.XIVForeverDo_prevEnemy.attrs.macrotext == ns.Keybinds.cycle("/targetenemy 1"))
check("cycling back keeps its direction", _G.XIVForeverDo_prevEnemy.attrs.macrotext:find("^/targetenemy %[harm,nodead%] 1\n") ~= nil
    and _G.XIVForeverDo_prevEnemy.attrs.macrotext:sub(-15) == "\n/targetenemy 1")
check("R3 with a trigger held uses the duty action, and Back the editor, not the generic list", trigger.PADRSTICK == nil and trigger.PADBACK == nil)
XIVForeverDB.targetSmart = false
ns.Crossbar.refresh()
check("with smart targeting off, R1 and L1 cycle plainly", header.attrs["xiv-r1-tap"] == "/targetenemy" and header.attrs["xiv-target-next"] == "/targetenemy"
    and _G.XIVForeverDo_prevEnemy.attrs.macrotext == "/targetenemy 1")
XIVForeverDB.targetSmart = nil
XIVForeverDB.xhbTargetCycle = false
ns.Crossbar.refresh()
check("with cycling under a trigger off, neither shoulder targets", header.attrs["xiv-target-cycle"] == 0 and header.attrs["xiv-ntc"] == 0)
XIVForeverDB.xhbTargetCycle = nil
ns.Crossbar.refresh()

local layerKeys = {}
for n = 1, header.attrs["xiv-nlayer"] do
    layerKeys[header.attrs["xiv-layer-key-" .. n]] = header.attrs["xiv-layer-click-" .. n] or header.attrs["xiv-layer-cmd-" .. n]
end
check("the L1 + R1 layer knows L1's button and every shortcut", header.attrs["xiv-layer"] == 1 and header.attrs["xiv-l1-index"] == 5
    and header.attrs["xiv-nlayer"] == 12 and layerKeys.PAD4 == "TOGGLECHARACTER0" and layerKeys.PAD2 == "OPENALLBAGS")
check("L1 + R1 + R3 looks behind, and zoom takes the stick itself", layerKeys.PADRSTICK == "XIVForeverLookBehind"
    and layerKeys.PADRSTICKUP == nil and layerKeys.PADRSTICKDOWN == nil)
local LAYER_ROWS = { "character", "bags", "map", "spellbook", "talents", "professions", "groupFinder", "friends", "autoRun", "lookBehind", "radialMenu", "hideUI", "zoom" }
for _, key in ipairs(LAYER_ROWS) do
    XIVForeverDB["bind_" .. key] = ""
end
ns.Crossbar.refresh()
check("clearing every layer row leaves L1 + R1 to sets", header.attrs["xiv-layer"] == 0)
XIVForeverDB.bind_zoom = nil
ns.Crossbar.refresh()
check("zoom alone keeps the layer", header.attrs["xiv-layer"] == 1 and header.attrs["xiv-nlayer"] == 0)
for _, key in ipairs(LAYER_ROWS) do
    XIVForeverDB["bind_" .. key] = nil
end
XIVForeverDB.bind_setPick = "PADLSHOULDER"
ns.Pad.load()
ns.Crossbar.refresh()
check("with Change Hotbar Set on L1 there is no layer", header.attrs["xiv-layer"] == 0)
XIVForeverDB.bind_setPick = nil
ns.Pad.load()
ns.Crossbar.refresh()

local bound = overrides.XIVForeverBindOwner
check("L3 draws and sheathes", bound.PADLSTICK == "TOGGLESHEATH")
check("R3 targets anything under the cursor, then the soft enemy, then the soft friend", bound.PADRSTICK == "XIVForeverDo_point"
    and _G.XIVForeverDo_point.attrs.type == "macro" and _G.XIVForeverDo_point.attrs.macrotext == "/target [@mouseover,exists][@softenemy,harm,nodead][@softfriend,help]")
XIVForeverDB.bind_point = ""
XIVForeverDB.bind_pointFriend = "PADRSTICK"
ns.Keybinds.claim()
bound = overrides.XIVForeverBindOwner
check("R3 can keep to friends", bound.PADRSTICK == "XIVForeverDo_pointFriend" and _G.XIVForeverDo_pointFriend.attrs.macrotext == "/target [@mouseover,help][@softfriend,help]")
XIVForeverDB.bind_pointFriend = nil
XIVForeverDB.bind_stance = ""
ns.Keybinds.claim()
bound = overrides.XIVForeverBindOwner
check("or both stick clicks go back to the game", bound.PADLSTICK == nil and bound.PADRSTICK == nil)
combat = true
XIVForeverDB.bind_point = nil
XIVForeverDB.bind_stance = nil
ns.Keybinds.claim()
check("a change in a fight waits for the fight to end", overrides.XIVForeverBindOwner.PADLSTICK == nil and ns.Keybinds.pending)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("and then applies", overrides.XIVForeverBindOwner.PADLSTICK == "TOGGLESHEATH" and overrides.XIVForeverBindOwner.PADRSTICK == "XIVForeverDo_point")
local editor = ns.CrossbarEdit
header.attrs["xiv-mode"] = "L"
ns.Crossbar.notify()
check("holding a side shows the Edit prompt over the divider", editor.prompt and editor.prompt.shown)
check("Back on its own reaches the editor while a side is held, even when the triggers aren't Shift or Ctrl",
    header.attrs["xiv-edit-key-1"] == "PADBACK" and header.attrs["xiv-nedit"] == #ns.Pad.variants("PADBACK"))
_G.XIVForeverEditKey.scripts.OnClick(_G.XIVForeverEditKey)
check("its button starts edit mode", editor.active and header.attrs["xiv-editing"] == 1 and editor.window.shown and editor.overlay.shown)
check("with FFXIV's Open Window sound", uiSounds[#uiSounds] == "openWindow")
check("the rest of the screen dims and the bar rises above it", rawget(ns.CrossbarView.root, "strata") == "DIALOG" or editor.strata == "DIALOG")
check("Back alone ends it again while editing", (overrides["XIVForeverBindOwner"] or {})["PADBACK"] == "XIVForeverEditKey")
local from = header.attrs["xiv-slot-1L-8"]
local to = header.attrs["xiv-slot-1L-6"]
local carried = actions[from]
actions[to] = nil
_G.XIVForeverEdit6.scripts.OnClick(_G.XIVForeverEdit6)
check("an empty slot can't be picked up, and says so with the blocked sound", editor.source == nil and uiSounds[#uiSounds] == "blocked")
_G.XIVForeverEdit8.scripts.OnClick(_G.XIVForeverEdit8)
check("pressing a slot's buttons picks its command", editor.source == from and editor.window.prompt.text:find("new slot") ~= nil)
_G.XIVForeverEdit6.scripts.OnClick(_G.XIVForeverEdit6)
check("another slot moves it there", actions[to] == carried and actions[from] == nil and editor.source == nil and cursor == nil)
check("picking and moving each play the accept sound", uiSounds[#uiSounds] == "accept" and uiSounds[#uiSounds - 1] == "accept")
actions[from] = { "spell", 1, "spell", 9 }
local other = actions[from]
_G.XIVForeverEdit6.scripts.OnClick(_G.XIVForeverEdit6)
_G.XIVForeverEdit8.scripts.OnClick(_G.XIVForeverEdit8)
check("an occupied slot swaps the two", actions[from] == carried and actions[to] == other)
_G.XIVForeverEdit8.scripts.OnClick(_G.XIVForeverEdit8)
_G.XIVForeverEdit8.scripts.OnClick(_G.XIVForeverEdit8)
check("the same slot asks before deleting", editor.dialog ~= nil and editor.dialogFrame.shown and (overrides["XIVForeverBindOwner"] or {})["PAD1"] == "XIVForeverEditConfirm")
_G.XIVForeverEditRight.scripts.OnClick(_G.XIVForeverEditRight)
_G.XIVForeverEditRight.scripts.OnClick(_G.XIVForeverEditRight)
check("right past No plays the blocked sound", uiSounds[#uiSounds] == "blocked" and editor.dialog.choice == 2)
_G.XIVForeverEditConfirm.scripts.OnClick(_G.XIVForeverEditConfirm)
check("No keeps it and goes back to choosing a slot for it", actions[from] == carried and editor.dialog == nil and editor.source == from)
check("the question opens with a window sound, the cursor ticks and No plays the back sound", uiSounds[#uiSounds] == "back"
    and uiSounds[#uiSounds - 2] == "cursor" and uiSounds[#uiSounds - 3] == "openWindow")
_G.XIVForeverEdit8.scripts.OnClick(_G.XIVForeverEdit8)
_G.XIVForeverEditConfirm.scripts.OnClick(_G.XIVForeverEditConfirm)
check("Yes deletes it", actions[from] == nil and editor.source == nil and cursor == nil)
check("with FFXIV's Remove Item sound", uiSounds[#uiSounds] == "removeItem")
actions[from] = carried
_G.XIVForeverEditKey.scripts.OnClick(_G.XIVForeverEditKey)
check("Back ends edit mode", not editor.active and uiSounds[#uiSounds] == "closeWindow")
header.attrs["xiv-mode"] = "none"
ns.Crossbar.notify()
local gameEditor = _G.GamepadActionBarEditFrame
gameEditor:BindSpellBookItem(1, 0)
check("placing from the spellbook opens our edit mode over the game's bar editor, which goes out of sight", not gameEditor.exited
    and gameEditor.alpha == 0 and editor.active and editor.outside and header.attrs["xiv-editing"] == 1)
check("showing the spell and FFXIV's prompt", editor.window.icon.shown and editor.window.name.text == "Lightning Bolt  Rank 1"
    and editor.window.prompt.text:find("Select a slot") ~= nil)
check("the icon sits in the slot's glossy frame, clipped to its rounded corners", editor.window.gloss.shown
    and editor.window.icon.mask ~= nil)
check("the footer is a rounded box", #editor.window.foot.pieces == 9 and editor.window.foot.edge > 0)
check("the triggers press the game editor's own Back, so the game closes it", overrides.XIVForeverBindOwner.PADLTRIGGER == "InputFunctionBindingButton_PAD2"
    and overrides.XIVForeverBindOwner.PADRTRIGGER == "InputFunctionBindingButton_PAD2")
local raised = rawget(header, "executed") or 0
padButtons = { [7] = true }
gameEditor:ExitBindingMode()
padButtons = {}
check("once it closes with L2 held, the triggers come back and the same press brings the cross hotbar up", editor.active
    and gameEditor.alpha == 1 and overrides.XIVForeverBindOwner.PADLTRIGGER == "XIVForeverTriggerL" and rawget(header, "executed") > raised)
header.attrs["xiv-mode"] = "L"
ns.Crossbar.notify()
local target = header.attrs["xiv-slot-1L-2"]
actions[target] = { "spell", 1, "spell", 9 }
_G.XIVForeverEdit2.scripts.OnClick(_G.XIVForeverEdit2)
check("a trigger and a slot's buttons place it there, replacing what was there", actions[target] and actions[target][4] == 403 and cursor == nil)
check("and edit mode closes, as the game's editor does", not editor.active and editor.outside == nil)
check("with one accept sound, not a closing sound on top", uiSounds[#uiSounds] == "accept")
header.attrs["xiv-mode"] = "none"
ns.Crossbar.notify()
gameEditor.exited = nil
gameEditor:BindSpellBookItem(3, 0)
check("a spell with several known ranks shows its rank, and the D-pad picks another", editor.window.name.text == "Lightning Bolt  Rank 3"
    and overrides.XIVForeverBindOwner.PADDUP == "XIVForeverEditRankUp" and overrides.XIVForeverBindOwner.PADDDOWN == "XIVForeverEditRankDown"
    and editor.window.items[1].text.text == "Change rank")
check("the game's hidden editor stops listening, so the D-pad can't place the spell there", gameEditor.listens == false)
gameEditor:StartListeningForButtons()
check("nor after L1 is let go", gameEditor.listens == false)
_G.XIVForeverEditRankUp.scripts.OnClick(_G.XIVForeverEditRankUp)
check("up past the highest rank plays the blocked sound", uiSounds[#uiSounds] == "blocked" and editor.window.name.text == "Lightning Bolt  Rank 3")
_G.XIVForeverEditRankDown.scripts.OnClick(_G.XIVForeverEditRankDown)
_G.XIVForeverEditRankDown.scripts.OnClick(_G.XIVForeverEditRankDown)
check("down steps through the lower ranks", editor.window.name.text == "Lightning Bolt  Rank 1" and uiSounds[#uiSounds] == "cursor")
gameEditor:ExitBindingMode()
check("B still drops it", not editor.active and overrides.XIVForeverBindOwner.PADDUP ~= "XIVForeverEditRankUp")
check("and the game's editor listens again", gameEditor.listens == true)
gameEditor:BindSpellBookItem(3, 0)
_G.XIVForeverEditRankDown.scripts.OnClick(_G.XIVForeverEditRankDown)
padButtons = { [7] = true }
gameEditor:ExitBindingMode()
padButtons = {}
header.attrs["xiv-mode"] = "L"
ns.Crossbar.notify()
_G.XIVForeverEditRankDown.scripts.OnClick(_G.XIVForeverEditRankDown)
check("the rank stays as it is while a side is held", editor.window.name.text == "Lightning Bolt  Rank 2")
_G.XIVForeverEdit2.scripts.OnClick(_G.XIVForeverEdit2)
check("the slot gets the chosen rank", actions[target][4] == 529 and not editor.active)
_G.XIVForeverEditKey.scripts.OnClick(_G.XIVForeverEditKey)
_G.XIVForeverEdit2.scripts.OnClick(_G.XIVForeverEdit2)
header.attrs["xiv-mode"] = "none"
ns.Crossbar.notify()
check("a command already on the bar can change rank too", editor.source == target and editor.window.name.text:find("Rank 2$") ~= nil)
_G.XIVForeverEditRankUp.scripts.OnClick(_G.XIVForeverEditRankUp)
header.attrs["xiv-mode"] = "L"
ns.Crossbar.notify()
_G.XIVForeverEdit2.scripts.OnClick(_G.XIVForeverEdit2)
check("the same slot takes the new rank instead of asking to delete", editor.dialog == nil and editor.source == nil and actions[target][4] == 548 and cursor == nil)
local neighbour = header.attrs["xiv-slot-1L-3"]
actions[neighbour] = { "spell", 1, "spell", 9 }
_G.XIVForeverEdit2.scripts.OnClick(_G.XIVForeverEdit2)
header.attrs["xiv-mode"] = "none"
ns.Crossbar.notify()
_G.XIVForeverEditRankDown.scripts.OnClick(_G.XIVForeverEditRankDown)
header.attrs["xiv-mode"] = "L"
ns.Crossbar.notify()
_G.XIVForeverEdit3.scripts.OnClick(_G.XIVForeverEdit3)
check("another slot swaps, with the new rank", actions[neighbour][4] == 529 and actions[target][4] == 9 and cursor == nil)
_G.XIVForeverEditKey.scripts.OnClick(_G.XIVForeverEditKey)
header.attrs["xiv-mode"] = "none"
ns.Crossbar.notify()
gameEditor.exited = nil
gameEditor:BindSpellBookItem(4, 0)
check("a spell without ranks shows none", editor.window.name.text == "Lightning Bolt" and overrides.XIVForeverBindOwner.PADDUP ~= "XIVForeverEditRankUp")
gameEditor:ExitBindingMode()
check("B, the game editor's own Back, drops it", not editor.active and cursor == nil and gameEditor.alpha == 1)
gameEditor:BindSpellBookItem(4, 0)
_G.XIVForeverEditKey.scripts.OnClick(_G.XIVForeverEditKey)
check("Back drops it and hands the game's editor back", not editor.active and gameEditor.alpha == 1 and gameEditor.listens and gameEditor.activeMode == "BIND_ACTION")
gameEditor:ExitBindingMode()
XIVForeverDB.xhbPlaceEdit = false
gameEditor.exited = nil
gameEditor:BindSpellBookItem(4, 0)
check("with Place from windows off, the game's editor keeps it", not gameEditor.exited and gameEditor.activeMode == "BIND_ACTION" and not editor.active)
gameEditor.activeMode = "INACTIVE"
XIVForeverDB.xhbPlaceEdit = nil
fire("PLAYER_REGEN_DISABLED")
check("a fight ends edit mode, and B goes back to the game bar's normal-page button", not editor.active and header.attrs["xiv-editing"] == nil and not editor.window.shown and (overrides["XIVForeverBindOwner"] or {})["PAD2"] == "GameTopBarButton7")
fire("PLAYER_REGEN_ENABLED")
XIVForeverDB.xhbLock = true
editor.start()
check("the padlock keeps edit mode closed", not editor.active)
XIVForeverDB.xhbLock = nil
header.attrs["xiv-mode"] = "none"
ns.Crossbar.notify()
check("the Edit prompt hides when no side is held", not editor.prompt.shown)
local geo = ns.CrossbarView.geo
check("the default layout spaces buttons 8 apart", geo.size == 40 and geo.diamondW == 136 and geo.sideW == 287
    and geo.mainW == 595 and math.abs(geo.diamondH - 93.5) < 0.01)
local view = ns.CrossbarView
XIVForeverDB.xhbShowTop = true
XIVForeverDB.xhbFadeInactive = 40
header.attrs["xiv-mode"] = "L"
ns.Crossbar.notify()
check("the held side grows to 110%", view.groups.mainL.growTarget == 1.1 and view.groups.mainR.growTarget == 0.85 and view.groups.topL.growTarget == 0.85)
check("Inactive Set transparency fades only the other slots", findSlot("mainR", 1).alpha == 0.6 and findSlot("mainL", 1).alpha == 1 and view.divider.alpha ~= 0.6)
check("the 4-button WXHB shows only its face buttons", not view.groups.topL.clusters[1].shown and view.groups.topL.clusters[2].shown)
header.attrs["xiv-mode"] = "none"
ns.Crossbar.notify()
check("letting go snaps back to full size", view.groups.mainL.grow == 1 and view.groups.mainL.plateAlpha == 0)
XIVForeverDB.xhbWXSeparate = true
ns.Crossbar.notify()
check("Position WXHB separately moves the halves to their own elements", view.tops.L:GetParent() == UIParent)
XIVForeverDB.xhbWXSeparate = nil
XIVForeverDB.xhbShowTop = nil
XIVForeverDB.xhbFadeInactive = nil
ns.Crossbar.notify()
check("and back onto the cross hotbar", view.tops.L:GetParent() == view.root)
XIVForeverDB.xhbButton = 60
XIVForeverDB.xhbDiamondGap = 40
ns.CrossbarView.refresh()
geo = ns.CrossbarView.geo
check("button size and spacing come from the settings", geo.size == 60 and geo.diamondW == 196 and geo.sideW == 432)
XIVForeverDB.xhbButton = nil
XIVForeverDB.xhbDiamondGap = nil
ns.CrossbarView.refresh()
cursor = { "spell", 12, "spell", 77 }
slot.scripts.OnReceiveDrag(slot)
check("dropping a spell places it in that action slot", actions[191] and actions[191][4] == 77 and cursor == nil)
check("the slot shows it", slot.filled and slot.icon.shown)
slot.scripts.OnDragStart(slot)
check("dragging it off picks it up", actions[191] == nil and cursor and cursor[4] == 77)
slot.scripts.OnReceiveDrag(slot)
XIVForeverDB.xhbLock = true
slot.scripts.OnDragStart(slot)
check("a locked bar keeps it", actions[191] and cursor == nil)
XIVForeverDB.xhbLock = nil

local own, free = ns.OwnActions, nil
for index = 190, 180, -1 do
    free = not actions[index] and index or free
end
local spell = 191
own.put(free, "wave")
check("our own button fills an empty slot", ns.Crossbar.hasAction(free) and not ns.Crossbar.holdsAction(free)
    and header.attrs["xiv-own-" .. free] == "/wave")
own.move(free, spell)
check("moving it onto a spell trades places", actions[free] and actions[free][4] == 77 and actions[spell] == nil
    and own.at(spell).key == "wave" and own.at(free) == nil and header.attrs["xiv-own-" .. spell] == "/wave"
    and header.attrs["xiv-own-" .. free] == nil)
own.move(free, spell)
check("and so does moving the spell onto it", actions[spell] and actions[spell][4] == 77 and own.at(free).key == "wave" and cursor == nil)
own.put(spell, "dance")
check("placing one over a spell takes the spell off", actions[spell] == nil and own.at(spell).key == "dance")
own.move(free, spell)
check("two of ours trade places too", own.at(spell).key == "wave" and own.at(free).key == "dance")
cursor = { "spell", 12, "spell", 77 }
ns.Crossbar.place(spell)
check("a spell placed over ours replaces it for good", actions[spell][4] == 77 and own.slots()[spell] == nil)
editor.placeOwn(own.byKey.wave)
local rested = overrides["XIVForeverBindOwner"]
check("placing ours keeps the window's buttons quiet and lets the set change", editor.active and rested.PAD1 == "XIVForeverEditRest"
    and rested.PAD2 == "XIVForeverEditCancel" and rested.PADRSHOULDER == "XIVForeverSetKey")
_G.XIVForeverEditCancel.scripts.OnClick(_G.XIVForeverEditCancel)
check("B drops it", not editor.active and overrides["XIVForeverBindOwner"].PAD1 ~= "XIVForeverEditRest")
own.set(free, nil)
check("a removed button leaves the slot empty", not ns.Crossbar.hasAction(free) and header.attrs["xiv-own-" .. free] == nil)

local set = { name = "SmartNavigationBindings_3", bindings = { PAD1 = {}, PADDUP = {} } }
SmartNavigation = { activeInfo = { frame = { IsVisible = function() return true end } } }
stack:AddBindingSet(set)
check("the log notes which keys a game window takes", XIVForeverLog.k[XIVForeverLog.head] == "game-keys"
    and XIVForeverLog.v[XIVForeverLog.head] == "+SmartNavigationBindings_3 PAD1 PADDUP")
combat = true
stack:RemoveSet(set)
check("and says when that happens in a fight", XIVForeverLog.v[XIVForeverLog.head] == "-SmartNavigationBindings_3 in a fight PAD1 PADDUP")
combat = false
stack:AddBindingSet(set)
flushTimers()
check("a game window marks the slot keys as the game's", header.attrs["xiv-window"] == 1)
stack:RemoveSet(set)
flushTimers()
check("closing it gives them back", header.attrs["xiv-window"] == nil)

local win = { name = "FrameControlsManagerBindings", bindings = { PADLTRIGGER = {}, PADRTRIGGER = {} } }
GamepadMode.FrameControlsManager.focusedFrame = { IsVisible = function() return true end }
stack:AddBindingSet(win)
flushTimers()
owner = overrides["XIVForeverBindOwner"]
check("a window paging with L2/R2 gets them", owner["PADLTRIGGER"] == nil)
fire("PLAYER_REGEN_DISABLED")
owner = overrides["XIVForeverBindOwner"]
check("in a fight the guard takes them back on its own, so it can let the game's hotbar editor have them",
    owner["PADLTRIGGER"] == nil and guard.drivers.xivguard == "[combat] watch; idle")
combat = true
fire("PLAYER_REGEN_ENABLED")
combat = false
fire("PLAYER_REGEN_ENABLED")
owner = overrides["XIVForeverBindOwner"]
check("after the fight the window has them again", owner["PADLTRIGGER"] == nil)
stack:RemoveSet(win)
flushTimers()

local controls = GamepadMode.FrameControlsManager
ns.Binds.yieldFocus("test-hud")
ns.Binds.claim("test-hud", { PADBACK = "XIVForeverTestHud" }, true)
check("HUD Select holds Back while no game window is up", overrides["XIVForeverBindOwner"].PADBACK == "XIVForeverTestHud")
local popup = { IsVisible = function() return true end }
controls.shownFrames = { popup }
controls:FrameShown(popup, true)
flushTimers()
check("a game window without the game's cursor on it leaves Back to HUD Select, which reaches it after the Duty List",
    overrides["XIVForeverBindOwner"].PADBACK == "XIVForeverTestHud")
check("the game's focus is watched each frame, not hooked, since a hook on SetUIFocusState taints the game's cursor",
    controls.SetUIFocusState == setUIFocusState and ns.Binds.owner.scripts.OnUpdate ~= nil)
controls.isUIFocused = true
ns.Binds.owner.scripts.OnUpdate(ns.Binds.owner, 0)
flushTimers()
check("a game pop-up with the game's cursor takes Back for the game's Focus UI", overrides["XIVForeverBindOwner"].PADBACK == nil
    and ns.Binds.stepped.PADBACK == "TOGGLEUIFOCUS")
ns.Binds.claim("test-edit", { PADBACK = "XIVForeverTestEdit" }, false)
check("a claim that doesn't yield keeps Back", overrides["XIVForeverBindOwner"].PADBACK == "XIVForeverTestEdit")
ns.Binds.release("test-edit")
controls.shownFrames = {}
controls.isUIFocused = false
controls:FrameHidden(popup)
flushTimers()
check("when it closes, HUD Select has Back again", overrides["XIVForeverBindOwner"].PADBACK == "XIVForeverTestHud")
controls.shownFrames = { popup }
controls.isUIFocused = true
local icon = newObject("Frame", "GamepadMainActionBarFrameLeftIcon")
function icon:IsShown() return self.up end
GamepadMainActionBarFrame.PageUnit.LeftIcon = icon
stack:AddBindingSet(set)
ns.Binds.claim("test-fight", { PAD1 = "XIVForeverTestPress" }, true)
ns.Binds.claim("test-fight-cmd", { PADDUP = "TESTCOMMAND" }, true, false, true)
flushTimers()
fire("PLAYER_REGEN_DISABLED")
owner = overrides["XIVForeverBindOwner"]
local binder = ns.Binds.owner
local function returned(key)
    for n = 1, binder:GetAttribute("xiv-keys") do
        if binder:GetAttribute("xiv-key-" .. n) == key then
            return binder:GetAttribute("xiv-target-" .. n), binder:GetAttribute("xiv-command-" .. n)
        end
    end
end
check("a window that has the controller when a fight starts keeps its keys", owner.PAD1 == nil and owner.PADDUP == nil and owner.PADBACK == nil)
check("they count as ours, for when it closes", ns.Binds.lent and ns.Binds.stepped.PAD1 == nil and ns.Binds.holders.PAD1 == "test-fight")
check("the way back is written down", returned("PAD1") == "XIVForeverTestPress" and not select(2, returned("PAD1"))
    and returned("PADBACK") == "XIVForeverTestHud")
check("commands too", returned("PADDUP") == "TESTCOMMAND" and select(2, returned("PADDUP")) == true)
check("the guard leaves the set key to it", guard:GetAttribute("xiv-ui") == 1)
icon.up = true
fire("PLAYER_REGEN_ENABLED")
owner = overrides["XIVForeverBindOwner"]
check("after the fight nothing is owed", not ns.Binds.lent and binder:GetAttribute("xiv-keys") == 0 and guard:GetAttribute("xiv-ui") == nil)
fire("PLAYER_REGEN_DISABLED")
owner = overrides["XIVForeverBindOwner"]
check("a window without the controller keeps nothing", owner.PAD1 == "XIVForeverTestPress" and not ns.Binds.lent)
fire("PLAYER_REGEN_ENABLED")
stack:RemoveSet(set)
ns.Binds.release("test-fight")
ns.Binds.release("test-fight-cmd")
controls.shownFrames = {}
controls.isUIFocused = false
GamepadMainActionBarFrame.PageUnit.LeftIcon = nil
flushTimers()
ns.Binds.release("test-hud")

SlashCmdList.XIVFOREVER("crossbar status")
check("status prints five lines", #said >= 5)
said = {}
XIVForeverDB.xhbWX = true
SlashCmdList.XIVFOREVER("crossbar mixed")
check("crossbar mixed sets the activation", XIVForeverDB.xhbActivation == "mixed" and header.attrs["xiv-activation"] == "mixed")
check("the WXHB double tap needs Hold, expanded hold works in Mixed", header.attrs["xiv-wxhb"] == 0 and header.attrs["xiv-lrbar"] == 1)
SlashCmdList.XIVFOREVER("crossbar toggle")
check("expanded hold can't be used with Toggle", header.attrs["xiv-lrbar"] == 0)
SlashCmdList.XIVFOREVER("crossbar hold")
check("both come back with Hold", header.attrs["xiv-wxhb"] == 1 and header.attrs["xiv-lrbar"] == 1)
XIVForeverDB.xhbWX = nil
ns.Crossbar.refresh()
SlashCmdList.XIVFOREVER("crossbar scale 140")
check("scale 140 sizes the bar", XIVForeverDB.xhbScale == 140)
SlashCmdList.XIVFOREVER("crossbar both")
check("crossbar both turns the both-trigger bars off", XIVForeverDB.xhbLR == false and header.attrs["xiv-lrbar"] == 0 and not ns.CrossbarView.groups.both.shown)
SlashCmdList.XIVFOREVER("crossbar tap 3")
check("tap 3 sets three checks", header.attrs["xiv-dtticks"] == 3)
SlashCmdList.XIVFOREVER("crossbar")
check("crossbar toggles it off and frees the triggers", not ns.Crossbar.enabled and (overrides["XIVForeverBindOwner"] or {})["PADLTRIGGER"] == nil)
check("the game bar comes back", rawget(GamepadMainActionBarFrame, "alpha") == 1)
check("and listens for slot changes again", GamepadMainActionBarFrame.PageUnit.events.ACTIONBAR_SLOT_CHANGED == true)
check("and gets its plain buttons back", (overrides["XIVForeverBindOwner"] or {})["PAD3"] == nil)
SlashCmdList.XIVFOREVER("crossbar")
check("and on again, warning about Controller Forever", ns.Crossbar.enabled and said[#said - 1] and said[#said - 1]:find("ControllerForever") ~= nil)

local function near(a, b) return math.abs(a - b) < 0.001 end
local function fills(root, zoom) return near(math.max(root.width * zoom / (788 - 32), root.height * zoom / (340 - 32)), 1) end
local function fits(root, zoom) return root.width * zoom <= 788 - 32 + 0.01 and root.height * zoom <= 340 - 32 + 0.01 end
local function copy(t) local c = {} for k, v in pairs(t) do c[k] = v end return c end
local function same(a, b)
    for k, v in pairs(a) do if b[k] ~= v then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end
XIVForeverDB.xhbScale = nil
UIParent:SetScale(0.75)
view.refresh()
view.root:Hide()
local liveSlots, liveMain, liveAnims = #view.slots, view.groups.mainL, copy(view.anims)
local stage = CreateFrame("Frame", nil, UIParent)
stage:SetSize(788, 340)
local root, zoom = view.sample(stage)
local made, drawn = #frames, regions
local panel = view.panel
local held, idle, recasts = panel.held, panel.idle, panel.recasts
local mainL, mainR = held.groups.mainL, held.groups.mainR
local g = view.measure()
check("the side panel draws the cross hotbar with L2 held, grown on its plate, and R2's side set back",
    root == panel.root and root.parent == stage and held.main.shown and not idle.main.shown and not recasts.main.shown
    and mainL.grow == 1.1 and mainL.plate[1].shown and mainL.levelBase == 1 + view.LEVEL_ACTIVE
    and mainR.grow == 0.85 and not mainR.plate[1].shown and not held.tops.L.shown)
check("its slots hold sample abilities, named over the held side, with the control guide in the middle",
    mainL.slots[1].icon.texture == 135812 and not mainL.slots[1].empty.shown and mainL.helpFrame.shown
    and mainL.help[1].text.text == "Fireball" and mainL.clusters[1].guideFrame.shown and not mainR.helpFrame.shown)
check("under the divider sit the open padlock, the set and its R1 box", held.divider.shown and held.setText.text == "SET"
    and held.setNumber.text == "1" and held.box.left.shown and held.lock.coords[1] == view.CROSS.unlocked[1] / view.CROSS.w)
check("the help names reach past the bar, and it still fits", root.width > g.mainW + 150
    and fits(root, zoom) and near(root:GetEffectiveScale(), zoom * view.root:GetEffectiveScale()))
check("the live bar stays hidden and keeps its own slots", not view.root.shown and #view.slots == liveSlots
    and view.groups.mainL == liveMain and next(view.fades) == nil)
XIVForeverDB.xhbHelp = false
XIVForeverDB.xhbGuide = false
root, zoom = view.sample(stage)
check("without help names the bar fits at its own size", zoom == 1 and not mainL.helpFrame.shown
    and not mainL.clusters[1].guideFrame.shown)
XIVForeverDB.xhbFadeActive = 30
XIVForeverDB.xhbFadeInactive = 60
XIVForeverDB.xhbSizeActive = 130
XIVForeverDB.xhbSizeInactive = 50
view.sample(stage)
check("the held side takes Active Set's size and transparency, the other side Inactive Set's", mainL.grow == 1.3
    and near(mainL.slots[1].alpha, 0.7) and mainR.grow == 0.5 and near(mainR.slots[8].alpha, 0.4))
XIVForeverDB.xhbDisplayType = 2
view.sample(stage)
check("D-pad + D-pad moves the held side's face buttons past the divider, under a second plate", mainL.split
    and mainL.plate2[1].shown and mainL.centers[2] == g.sideW + g.sideGap + g.diamondW / 2)
view.sample(stage, "wide")
check("the W cross hotbar's preview shows both halves even when they aren't always displayed",
    held.tops.L.shown and held.tops.R.shown)
view.sample(stage)
check("the others leave them out", not held.tops.L.shown and not held.tops.R.shown)
XIVForeverDB.xhbShowTop = true
root, zoom = view.sample(stage)
local topL = held.groups.topL
check("Always display WXHB adds both halves above, set back like the other side, with only face buttons",
    held.tops.L.shown and held.tops.R.shown and topL.grow == 0.5 and near(held.groups.topR.slots[5].alpha, 0.4)
    and not topL.clusters[1].shown and topL.clusters[2].shown and fits(root, zoom)
    and held.tops.L.points.CENTER[3] == g.topL[1] and held.tops.R.points.CENTER[3] == g.topR[1])
XIVForeverDB.xhbWX8 = true
view.sample(stage)
check("or all eight", topL.clusters[1].shown)
XIVForeverDB.xhbLock = true
XIVForeverDB.xhbSetChange = false
view.sample(stage)
check("Lock hotbar closes the padlock, and the R1 box goes when R1 doesn't change sets",
    held.lock.coords[1] == view.CROSS.locked[1] / view.CROSS.w and not held.box.left.shown and not held.boxText.shown)
XIVForeverDB.xhbFadeIdle = 20
root, zoom = view.sample(stage, "fade")
local resting = idle.groups.mainL
check("the transparency preview adds the bar at rest, at Standard transparency, above the held one", idle.main.shown
    and held.main.shown and near(resting.slots[1].alpha, 0.8) and resting.grow == 1 and not resting.plate[1].shown
    and idle.main.points.TOPLEFT[4] > held.main.points.TOPLEFT[4] and fills(root, zoom))
XIVForeverDB.xhbAlways = false
view.sample(stage, "fade")
check("a bar hidden at rest leaves only the held one", not idle.main.shown and held.main.shown)
root, zoom = view.sample(stage, "recast")
local slots = recasts.groups.mainL.slots
check("the recast preview shows one side up close", recasts.main.shown and not held.main.shown and not idle.main.shown
    and zoom == 2 and near(slots[1].alpha, 1) and recasts.groups.mainL.grow == 1)
check("with recasts at different points", slots[2].cooldown.start == 98 and slots[2].cooldown.duration == 8
    and slots[8].cooldown.start == 52 and slots[8].cooldown.duration == 480 and slots[1].cooldown.start == nil)
check("in XIV Forever's style, lighting back up clockwise", slots[2].recastStyle == true and slots[2].recast.shown
    and slots[2].recast.start == 98 and slots[2].cooldown.swipe == view.RECAST.dark)
check("with recast times in the corner", slots[2].cooldown.hideNumbers == false
    and slots[2].cooldown.countdownFont == "XIVForeverRecastFont" and slots[2].countdown.points.BOTTOMLEFT ~= nil)
GetTime = function() return 130 end
slots[5].cooldown.scripts.OnCooldownDone(slots[5].cooldown)
GetTime = realTime
check("a recast that runs out starts over", slots[5].cooldown.start == 130 and slots[5].cooldown.duration == 15
    and slots[5].recast.start == 130 and next(view.fades) == nil)
XIVForeverDB.xhbCooldownText = false
XIVForeverDB.xhbRecastPos = "center"
XIVForeverDB.xhbRecastStyle = "game"
view.sample(stage, "recast")
check("and follows the recast settings", slots[2].cooldown.hideNumbers == true
    and slots[2].cooldown.countdownFont == "XIVForeverRecastFontLarge" and slots[2].countdown.points.CENTER ~= nil
    and slots[2].recastStyle == false and not slots[2].recast.shown and slots[2].cooldown.swipe == view.SWIPE)
XIVForeverDB.xhbScale = 60
root, zoom = view.sample(stage, "recast")
check("a smaller hotbar zooms in further, up to 3X", zoom == 3 and near(root:GetEffectiveScale(), 3 * 0.6 * 0.75))
check("drawing again in every state makes nothing new", #frames == made and regions == drawn)
check("and never shows or animates the live bar", not view.root.shown and #view.slots == liveSlots and same(liveAnims, view.anims))
local smallRecast, largeRecast = _G.XIVForeverRecastFont, _G.XIVForeverRecastFontLarge
local liveCount, sampleCount = view.slots[1].count, recasts.groups.mainL.slots[1].count
view.sample(stage)
local label, setText = mainL.label, held.setText
local labelSize, setSize = label.fontSize, setText.fontSize
check("recast times, stack counts and labels keep the bar's own fonts by default",
    smallRecast.font == view.FONT_NUMBER and near(smallRecast.fontSize, view.SIZE * view.RECAST_FONT)
    and near(largeRecast.fontSize, view.SIZE * view.RECAST_LARGE)
    and liveCount.font == view.FONT_NUMBER and near(liveCount.fontSize, view.SIZE * view.COUNT_FONT)
    and sampleCount.font == view.FONT_NUMBER and label.font == view.FONT_CAPS and setText.font == view.FONT_CAPS)
local schema = ns.Schema
local textRows = schema.forTab("display")
local listed = {}
for _, row in ipairs(textRows) do
    if row.entry and row.entry.section == "Hotbar Text" then
        listed[#listed + 1] = row.entry.key
    end
end
check("Hotbar Text lists a font and a size for recast times, stack counts and labels",
    table.concat(listed, " ") == "xhbRecastFont xhbRecastSize xhbCountFont xhbCountSize xhbLabelFont xhbLabelSize")
local FRIZ = "Fonts\\FRIZQT__.TTF"
local made2 = #frames
schema.set(schema.byKey.xhbRecastFont, FRIZ)
schema.set(schema.byKey.xhbRecastSize, 150)
check("a recast font and size reach both recast fonts", smallRecast.font == FRIZ and largeRecast.font == FRIZ
    and near(smallRecast.fontSize, 1.5 * view.SIZE * view.RECAST_FONT) and near(largeRecast.fontSize, 1.5 * view.SIZE * view.RECAST_LARGE))
slots[2].cooldown.countdownFont = nil
view.sample(stage, "recast")
check("and recasts in the preview take the font again", slots[2].cooldown.countdownFont == "XIVForeverRecastFontLarge")
schema.set(schema.byKey.xhbCountFont, FRIZ)
schema.set(schema.byKey.xhbCountSize, 50)
check("a stack count font and size reach the live bar and the preview", liveCount.font == FRIZ and sampleCount.font == FRIZ
    and near(liveCount.fontSize, 0.5 * view.SIZE * view.COUNT_FONT) and near(sampleCount.fontSize, liveCount.fontSize))
schema.set(schema.byKey.xhbLabelFont, FRIZ)
schema.set(schema.byKey.xhbLabelSize, 200)
local liveLabel = view.groups.mainL.label
check("a label font and size reach the live bar's labels", liveLabel.font == FRIZ and near(liveLabel.fontSize, 2 * labelSize))
view.sample(stage)
check("and the preview's labels, SET and its number", label.font == FRIZ and near(label.fontSize, 2 * labelSize)
    and setText.font == FRIZ and near(setText.fontSize, 2 * setSize) and held.setNumber.font == FRIZ)
for _, key in ipairs({ "xhbRecastFont", "xhbCountFont", "xhbLabelFont" }) do
    schema.set(schema.byKey[key], "xiv")
end
for _, key in ipairs({ "xhbRecastSize", "xhbCountSize", "xhbLabelSize" }) do
    schema.set(schema.byKey[key], 100)
end
view.sample(stage)
check("XIV and 100% go back to the bar's own fonts and sizes", smallRecast.font == view.FONT_NUMBER
    and near(smallRecast.fontSize, view.SIZE * view.RECAST_FONT) and liveCount.font == view.FONT_NUMBER
    and near(liveCount.fontSize, view.SIZE * view.COUNT_FONT) and label.font == view.FONT_CAPS and near(label.fontSize, labelSize))
check("changing the text makes no new frames", #frames == made2)
local wasOn = XIVForeverDB.crossbar
XIVForeverDB.crossbar = false
check("no preview while the cross hotbar is off", view.sample(stage) == nil and view.sample(stage, "recast") == nil)
XIVForeverDB.crossbar = wasOn
for _, key in ipairs({ "xhbScale", "xhbHelp", "xhbGuide", "xhbFadeActive", "xhbFadeInactive", "xhbFadeIdle", "xhbSizeActive",
    "xhbSizeInactive", "xhbDisplayType", "xhbShowTop", "xhbWX8", "xhbLock", "xhbSetChange", "xhbAlways",
    "xhbCooldownText", "xhbRecastPos", "xhbRecastStyle", "xhbRecastFont", "xhbRecastSize", "xhbCountFont", "xhbCountSize",
    "xhbLabelFont", "xhbLabelSize" }) do
    XIVForeverDB[key] = nil
end

local zoomed, flips, taking = 0, 0, nil
local pad = { stickCount = 2, sticks = { { x = 0, y = 0 }, { x = 0, y = 0 } } }
C_GamePad = {
    GetDeviceMappedState = function() return pad end,
    StickIndexToConfigName = function(index) return index == 1 and "Camera" or "Movement" end,
}
function CameraZoomIn(amount) zoomed = zoomed + amount end
function CameraZoomOut(amount) zoomed = zoomed - amount end
function FlipCameraYaw() flips = flips + 1 end
local zoom = ns.Keybinds.zoom
function zoom:EnableGamePadStick(on) taking = on end
header:SetAttribute("xiv-layer-on", 1)
check("holding L1 + R1 watches the camera stick", zoom.shown and zoom.stick == 2 and taking == nil)
pad.sticks[2].y = 0.1
zoom.scripts.OnUpdate(zoom, 0.1)
check("a small push leaves the camera alone", zoomed == 0 and taking == nil)
pad.sticks[2].x, pad.sticks[2].y = 0.9, 0.5
zoom.scripts.OnUpdate(zoom, 0.1)
check("a sideways push still turns the camera", zoomed == 0 and taking == nil)
pad.sticks[2].x, pad.sticks[2].y = 0, 1
zoom.scripts.OnUpdate(zoom, 0.1)
check("pushing up takes the stick and zooms in", taking == true and zoomed > 0)
zoom.scripts.OnGamepadStick(zoom, "Movement", 0, 0)
zoom.scripts.OnGamepadStick(zoom, "Camera", 0, -1)
local before = zoomed
zoom.scripts.OnUpdate(zoom, 0.1)
check("pulling down zooms out", zoomed < before and taking == true)
zoom.scripts.OnGamepadStick(zoom, "Camera", 0, 0)
check("centring the stick gives it back", taking == false and zoom.taken == false)
local behind = _G.XIVForeverLookBehind
behind.scripts.OnClick(behind, "LeftButton", true)
check("R3 down looks behind", flips == 1)
behind.scripts.OnClick(behind, "LeftButton", false)
check("R3 up looks ahead again", flips == 2)
behind.scripts.OnClick(behind, "LeftButton", true)
pad.sticks[2].y = -1
zoom.scripts.OnUpdate(zoom, 0.1)
header:SetAttribute("xiv-layer-on", nil)
check("letting go of L1 or R1 looks ahead and frees the stick", flips == 4 and not zoom.shown and taking == false)

local view = ns.CrossbarView
local lightSlot = findSlot("mainL", 7)
local function showSpell(spell)
    actions[lightSlot.action] = { "spell", 1, "spell", spell }
    view.refreshSlots()
end
local function flashed()
    return rawget(lightSlot.flash, "shown") and view.fades[lightSlot.flash] ~= nil
end
lightSlot.flash:Hide()
view.fades[lightSlot.flash] = nil
showSpell(116)
check("a plain spell has no light", lightSlot.light == nil and not lightSlot.ants.shown)
overlays[116] = true
view.refreshSlots()
check("the game's proc alert lights it orange, with XIV's ants", lightSlot.light == "orange" and lightSlot.ants.shown
    and lightSlot.ants.texture == view.ANTS.orange.file)
check("and flashes it once as the light comes on", flashed())
overlays[116] = nil
view.refreshSlots()
check("the light goes out with the alert", lightSlot.light == nil and not lightSlot.ants.shown)
lightSlot.flash:Hide()
view.fades[lightSlot.flash] = nil
unusable[5308] = true
showSpell(5308)
check("Execute stays dark while the game says it can't be used", lightSlot.light == nil)
unusable[5308] = nil
view.refreshSlots()
check("and lights once it can", lightSlot.light == "orange")
cooldowns[5308] = { isActive = true, isOnGCD = true }
view.refreshSlots()
check("the global cooldown doesn't put it out", lightSlot.light == "orange")
cooldowns[5308] = { isActive = true, isOnGCD = false }
view.refreshSlots()
check("its own recast does", lightSlot.light == nil)
cooldowns[5308] = nil
showSpell(686)
check("Shadow Bolt stays dark at its usual cast time", lightSlot.light == nil)
castTimes[686] = 0
view.refreshSlots()
check("and lights when a proc makes it instant", lightSlot.light == "orange")
showSpell(5143)
check("Arcane Missiles stays dark while it costs mana", lightSlot.light == nil)
spellCosts[5143] = 0
lightSlot.flash:Hide()
view.fades[lightSlot.flash] = nil
showSpell(686)
check("a slot that changes to an already-lit action doesn't flash", lightSlot.light == "orange" and not flashed())
showSpell(5143)
check("and lights when a proc makes it free", lightSlot.light == "orange")
castTimes[116] = 0
spellCosts[116] = 0
showSpell(116)
check("instant or free counts only for spells a proc boosts", lightSlot.light == nil)
XIVForeverDB.xhbProcStyle = "glow"
showSpell(5143)
check("WoW glow swaps the ants for the game's proc alert", not lightSlot.ants.shown and lightSlot.alert
    and lightSlot.alert.template == "ActionButtonSpellAlertTemplate" and lightSlot.alert.shown
    and lightSlot.alert.ProcStartAnim.plays == 1)
view.refreshSlots()
check("and plays its burst only once", lightSlot.alert.ProcStartAnim.plays == 1)
XIVForeverDB.xhbProcStyle = "off"
view.refreshSlots()
check("Off shows nothing", lightSlot.light == nil and not lightSlot.alert.shown and not lightSlot.ants.shown)
XIVForeverDB.xhbProcStyle = nil
view.refreshSlots()
check("XIV Forever's ants are the default", lightSlot.light == "orange" and lightSlot.ants.shown and not lightSlot.alert.shown)
spellCosts[5143] = nil
local listener, listened = nil, nil
Hekili = {
    RegisterRecommendationListener = function(_, fn, display) listener, listened = fn, display return true end,
    UnregisterRecommendationListener = function(_, fn) if listener == fn then listener = nil end end,
}
local function suggest(id, name)
    listener("Primary", { { actionID = id, name = name } })
end
showSpell(116)
ns.Suggestions.apply()
check("Suggestions stay off by default", listener == nil)
XIVForeverDB.xhbSuggest = "hekili"
ns.Suggestions.apply()
check("Hekili's Primary display is followed once chosen", listener ~= nil and listened == "Primary")
local function hekiliShown()
    local profile = Hekili.DB.profile
    local shown = {}
    for _, name in ipairs({ "Primary", "AOE", "Cooldowns", "Defensives", "Interrupts" }) do
        shown[#shown + 1] = tostring(profile.displays[name].enabled)
    end
    return tostring(profile.minimapIcon) .. " " .. tostring(profile.iconStore.hide) .. " "
        .. tostring(profile.notifications.enabled) .. " " .. table.concat(shown, ",")
end
local visibility, iconShown, shutdown = 0, true, nil
Hekili.DB = { profile = { minimapIcon = false, iconStore = { hide = false }, notifications = { enabled = true },
    displays = { Primary = { enabled = true }, AOE = { enabled = true }, Cooldowns = { enabled = false },
        Defensives = { enabled = true }, Interrupts = { enabled = true } } },
    RegisterCallback = function(_, event, fn)
        assert(event == "OnDatabaseShutdown")
        shutdown = fn
    end }
Hekili.UpdateDisplayVisibility = function() visibility = visibility + 1 end
LibStub = function(name, silent)
    assert(name == "LibDBIcon-1.0" and silent)
    return { Hide = function(_, which) assert(which == "Hekili") iconShown = false end,
        Show = function(_, which) assert(which == "Hekili") iconShown = true end }
end
local hekiliBefore = hekiliShown()
ns.Suggestions.hideHekili()
check("following Hekili hides its displays, minimap button and pop-up messages",
    hekiliShown() == "true true false false,false,false,false,false" and visibility == 1 and not iconShown)
XIVForeverDB.hekiliHide = false
ns.Suggestions.hideHekili()
check("Hide Hekili off gives Hekili its own settings back", hekiliShown() == hekiliBefore and visibility == 2 and iconShown)
XIVForeverDB.hekiliHide = nil
ns.Suggestions.hideHekili()
check("hidden again when turned back on", hekiliShown() == "true true false false,false,false,false,false")
shutdown()
check("Hekili gets its settings back before its saved settings drop their defaults at logout", hekiliShown() == hekiliBefore)
suggest(116, "Frostbolt")
check("its suggestion stays dark out of a fight", lightSlot.light == nil)
lightSlot.flash:Hide()
view.fades[lightSlot.flash] = nil
fire("PLAYER_REGEN_DISABLED")
check("in a fight it lights blue", lightSlot.light == "blue" and lightSlot.ants.shown and lightSlot.ants.texture == view.ANTS.blue.file)
check("and flashes like a proc", flashed())
overlays[116] = true
view.refreshSlots()
check("blue wins over a proc on the same slot", lightSlot.light == "blue")
XIVForeverDB.xhbProcStyle = "glow"
view.refreshSlots()
check("and stays ants under WoW glow, which is for procs", lightSlot.light == "blue" and lightSlot.ants.shown and not lightSlot.alert.shown)
XIVForeverDB.xhbProcStyle = nil
lightSlot.flash:Hide()
view.fades[lightSlot.flash] = nil
suggest(133, "Fireball")
check("the proc shows again once the suggestion moves on", lightSlot.light == "orange")
check("without flashing, since the slot was lit", not flashed())
suggest(116, "Frostbolt")
showSpell(7)
spellNames[7] = "Frostbolt"
view.refreshSlots()
check("a different rank of the suggested spell lights too", lightSlot.light == "blue")
spellNames[7] = nil
listener("Primary", { { actionID = -5, name = "Healthstone" }, { actionID = 116, name = "Frostbolt" }, {}, {} })
check("a suggestion that isn't on the cross hotbar is passed over for the next one that is", lightSlot.light == "blue")
listener("Primary", { {}, {} })
check("an empty list puts the light out", lightSlot.light == nil)
suggest(116, "Frostbolt")
overlays[116] = nil
showSpell(116)
fire("PLAYER_REGEN_ENABLED")
check("the suggestion goes out when the fight ends", lightSlot.light == nil)
fire("PLAYER_REGEN_DISABLED")
XIVForeverDB.xhbSuggest = nil
ns.Suggestions.apply()
check("turning Suggestions off lets go of Hekili and puts the light out", listener == nil and lightSlot.light == nil)
ns.Suggestions.hideHekili()
check("and shows Hekili again", hekiliShown() == hekiliBefore and iconShown)
LibStub = nil
fire("PLAYER_REGEN_ENABLED")
local dispelFrame = _G.XIVForeverDispels
local containers = {}
for _, f in ipairs(frames) do if f.kind == "AuraContainer" then containers[#containers + 1] = f end end
check("the press can reach the dispel lights", header.refs["xiv-dispels"] == dispelFrame)
check("through secure holders, since the game forbids secure handlers on aura containers",
    dispelFrame.refs["xiv-light-1"].template == "SecureFrameTemplate" and containers[1].parent == dispelFrame.refs["xiv-light-1"])
check("a Priest gets one light per unit and dispel type", #containers == 15 and dispelFrame.attrs["xiv-group-1"] == 8
    and dispelFrame.attrs["xiv-group-2"] == 7)
check("Magic on your target lights for a debuff on a friend and a buff on an enemy",
    containers[1].unit == "target" and containers[1].slot.filter == "HARMFUL|RAID"
    and containers[1].slot.options.candidateFilters.includeDispelTypes.Magic
    and containers[2].unit == "target" and containers[2].slot.filter == "HELPFUL"
    and dispelFrame.attrs["xiv-light-1-if"] == "[@target,help,nodead] 1; 0"
    and dispelFrame.attrs["xiv-light-2-if"] == "[@target,harm,nodead] 1; 0")
check("then your soft target, you and your party, in that order", containers[3].unit == "softfriend"
    and containers[4].unit == "player" and containers[5].unit == "party1" and containers[8].unit == "party4"
    and dispelFrame.attrs["xiv-group-1-3"] == 3 and dispelFrame.attrs["xiv-light-4-unit"] == "player")
check("Cure Disease has lights of its own", containers[9].unit == "target"
    and containers[9].slot.options.candidateFilters.includeDispelTypes.Disease and dispelFrame.attrs["xiv-group-2-1"] == 9)
check("every rank of Dispel Magic and Cure Disease is a smart dispel", dispelFrame.attrs["xiv-spell-527"] == 1
    and dispelFrame.attrs["xiv-spell-988"] == 1 and dispelFrame.attrs["xiv-spell-528"] == 2
    and dispelFrame.attrs["xiv-groups"] == 2 and dispelFrame.drivers.xivlook == "idle" and containers[1].enabled)
local button = CreateFrame("Button")
containers[1].slot.options.initializeFrame(button)
local sheet = frames[#frames]
check("a shown aura covers the whole screen with a protected frame the press can see under the cursor",
    sheet.parent == button and sheet.template == "SecureFrameTemplate" and sheet.points.TOPLEFT[3] == -20000
    and sheet.points.BOTTOMRIGHT[4] == -20000)
fire("PLAYER_TARGET_CHANGED")
check("a new target refreshes only the target's lights", containers[1].updates == 1 and containers[2].updates == 1
    and containers[9].updates == 1 and containers[4].updates == nil)
fire("GROUP_ROSTER_UPDATE")
check("a new party refreshes the party's lights", containers[5].updates == 1 and containers[15].updates == 1
    and containers[1].updates == 1)
showSpell(527)
check("a dispel greys out while nobody has anything to remove", lightSlot.light == nil
    and lightSlot.icon.vertex[1] == view.TINT_UNUSABLE[1])
lightSlot.flash:Hide()
view.fades[lightSlot.flash] = nil
dispelFrame:SetAttribute("xiv-found", ",1,")
check("and lights blue once someone does", lightSlot.light == "blue" and lightSlot.icon.vertex[1] == 1)
check("with a flash", flashed())
dispelFrame:SetAttribute("xiv-found", ",2,")
check("another dispel's find leaves it dark", lightSlot.light == nil and lightSlot.icon.vertex[1] == view.TINT_UNUSABLE[1])
XIVForeverDB.xhbFlashBlue = false
lightSlot.flash:Hide()
view.fades[lightSlot.flash] = nil
dispelFrame:SetAttribute("xiv-found", ",1,2,")
check("Flash blue highlights off lights it without the flash", lightSlot.light == "blue" and not flashed())
XIVForeverDB.xhbFlashBlue = nil
XIVForeverDB.xhbDispel = false
ns.Crossbar.refresh()
check("turning Smart dispels off makes dispels plain spells again", dispelFrame.attrs["xiv-spell-527"] == nil
    and dispelFrame.attrs["xiv-groups"] == 0 and dispelFrame.drivers.xivlook == nil and containers[1].enabled == false
    and lightSlot.light == nil and lightSlot.icon.vertex[1] == 1)
XIVForeverDB.xhbDispel = nil
ns.Crossbar.refresh()
check("and back on", dispelFrame.attrs["xiv-spell-527"] == 1 and dispelFrame.drivers.xivlook == "idle" and containers[1].enabled)
local stage = CreateFrame("Frame")
stage:SetSize(400, 300)
view.sample(stage, "procs")
local samples = view.panel.held.groups.mainL.slots
check("the Proc highlight preview lights two sample slots", samples[3].light == "orange" and samples[6].light == "orange"
    and samples[1].light == nil and view.lit[samples[3]] and samples[3].ants.shown)
XIVForeverDB.xhbProcStyle = "glow"
view.sample(stage, "procs")
check("in the chosen style", samples[3].alert and samples[3].alert.shown and not samples[3].ants.shown and not view.lit[samples[3]])
XIVForeverDB.xhbProcStyle = nil
view.sample(stage)
check("other previews leave them dark", samples[3].light == nil and not view.lit[samples[3]] and not samples[3].alert.shown)

showSpell(116)
local pressButton = _G.XIVForeverPress7
local viewHook = pressButton.hooked.OnClick[#pressButton.hooked.OnClick]
local function pressSlot(down)
    viewHook(pressButton, "LeftButton", down)
end
local pressClock = 200
GetTime = function() return pressClock end
header.attrs["xiv-mode"] = "L"
lightSlot.flash:Hide()
view.fades[lightSlot.flash] = nil
pressSlot(true)
check("a press sinks its slot's icon and darkens it", lightSlot.pushed and lightSlot.icon.points.TOPLEFT[3] > 0
    and lightSlot.icon.vertex[1] == view.PUSH_SHADE)
check("and flashes the slot white", flashed() and lightSlot.flash.vertex[2] == 1)
fire("UI_ERROR_MESSAGE", 1, "Not enough energy")
check("a refused press keeps the white flash while Red flash on refused presses is off", lightSlot.flash.vertex[2] == 1)
header.attrs["xiv-mode"] = "none"
pressSlot(false)
check("letting go raises the icon again, even after the trigger went first", not lightSlot.pushed
    and lightSlot.icon.points.TOPLEFT[3] == 0 and lightSlot.icon.vertex[1] == 1)
XIVForeverDB.xhbRefusedFlash = true
header.attrs["xiv-mode"] = "L"
pressSlot(true)
pressClock = pressClock + 0.1
fire("UNIT_SPELLCAST_FAILED", "target")
check("another unit's failed cast leaves the flash white", lightSlot.flash.vertex[2] == 1)
fire("UI_ERROR_MESSAGE", 1, "Not enough energy")
check("with it on, the game's error just after a press turns the flash red", lightSlot.flash.vertex[2] < 0.5 and flashed())
pressSlot(false)
pressSlot(true)
pressClock = pressClock + 1
fire("UNIT_SPELLCAST_FAILED", "player")
check("an error long after the press leaves it white", lightSlot.flash.vertex[2] == 1)
pressSlot(false)
header.attrs["xiv-mode"] = "none"
pressSlot(true)
check("a press with the bar put away lights nothing", not lightSlot.pushed)
pressSlot(false)
XIVForeverDB.xhbRefusedFlash = nil
GetTime = realTime

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
