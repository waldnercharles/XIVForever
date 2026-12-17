local dir = arg[1]
local frames = {}
local overrides = {}
local timers = {}
local combat = false
local restricted = false
local held = {}
local units = {}
local target = nil
local role = "DAMAGER"
local inRaid = false
local roster = {}
local actions = {}
local executed = 0
local runSnippet
local protectedWrites = 0

local INDEX = { PADLSHOULDER = 4, PADRSHOULDER = 5, PADLTRIGGER = 6, PADRTRIGGER = 7, PAD1 = 0, PAD2 = 1, PAD3 = 2 }
local HELPFUL_SPELLS = { [2061] = true }
local HELPFUL_ITEMS = { [1251] = true }

local function guard(o)
    if rawget(o, "secure") and combat and not restricted then
        protectedWrites = protectedWrites + 1
    end
end

local function newObject(kind, name)
    local o = { kind = kind, name = name, attrs = {}, scripts = {}, shown = true, bindings = {}, refs = {}, wraps = {}, fired = {} }
    setmetatable(o, { __index = function(_, k)
        if type(k) ~= "string" or not k:match("^%u") then
            return nil
        end
        return function() return nil end
    end })
    function o:SetAttribute(k, v)
        guard(self)
        self.attrs[k] = v
        local hook = rawget(self, "hook")
        if hook then
            hook(self, k, v)
        end
    end
    function o:GetAttribute(k) return self.attrs[k] end
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:GetScript(k) return self.scripts[k] end
    function o:HookScript(k, fn) if k == "OnAttributeChanged" then rawset(self, "hook", fn) end end
    function o:ClearBindings() guard(self) self.bindings = {} end
    function o:SetBindingClick(_, key, target) guard(self) self.bindings[key] = target end
    function o:SetFrameRef(label, ref) self.refs[label] = ref end
    function o:RunAttribute(k) return runSnippet(self.attrs[k], self, "self", self) end
    function o:GetFrameRef(label) return self.refs[label] end
    function o:RegisterForClicks(...) self.clicks = { ... } end
    function o:RegisterEvent() end
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:IsShown() return self.shown end
    function o:IsVisible() return self.shown end
    function o:GetParent() return self.parent end
    function o:GetFrameLevel() return 2 end
    function o:CreateTexture() return newObject("Texture") end
    return o
end

CreateFrame = function(kind, name, parent, template)
    local o = newObject(kind, name)
    o.parent = parent
    o.secure = template and template:find("Secure") and true or nil
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end

UIParent = newObject("Frame", "UIParent")
GetTime = function() return 100 end
GetBindingAction = function() return "" end
C_Spell = C_Spell or {}
C_Spell.GetSpellName = C_Spell.GetSpellName or function(id) return "Spell " .. id end
InCombatLockdown = function() return combat end
securecallfunction = function(fn, ...) return fn(...) end
NamePlateDriverFrame = { UpdateSoftTargetIconInternal = function() end }
C_NamePlate = C_NamePlate or { GetNamePlates = function() return {} end }
UnitIsGameObject = function() return false end
SecureHandlerSetFrameRef = function(frame, label, ref) frame.refs[label] = ref end
hooksecurefunc = function(t, name, fn)
    if type(t) == "string" then
        return
    end
    local orig = t[name]
    t[name] = function(...)
        local r = { orig(...) }
        fn(...)
        return unpack(r)
    end
end
C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
local function flushTimers() local t = timers timers = {} for _, fn in ipairs(t) do fn() end end
SetOverrideBindingClick = function(owner, _, key, target)
    assert(not combat, "insecure binding in combat")
    overrides[owner.name] = overrides[owner.name] or {}
    overrides[owner.name][key] = target
end
SetOverrideBinding = function(owner, _, key, command)
    assert(not combat, "insecure binding in combat")
    overrides[owner.name] = overrides[owner.name] or {}
    overrides[owner.name][key] = command
end
ClearOverrideBindings = function(owner) assert(not combat) overrides[owner.name] = {} end
SecureHandlerWrapScript = function(frame, _, header, pre, post)
    frame.wraps[#frame.wraps + 1] = { header = header, pre = pre, post = post }
end
SecureHandlerExecute = function(frame, body)
    executed = executed + 1
    if frame == rawget(_G, "XIVForeverPartyNav") then
        runSnippet(body, frame, "self", frame)
    end
end
RegisterStateDriver = function(frame, state, value) frame.attrs["driver-" .. state] = value end
C_CVar = { GetCVar = function(name)
    if name == "GamePadEmulateShift" then return "PADLTRIGGER" end
    if name == "GamePadEmulateCtrl" then return "PADRTRIGGER" end
    return "none"
end, SetCVar = function() end, SetTempCVar = function() end, RemoveTempCVar = function() end }
date = date or os.date
GetBuildInfo = GetBuildInfo or function() return "1.60.1" end
IsShiftKeyDown = IsShiftKeyDown or function() return false end
IsControlKeyDown = IsControlKeyDown or function() return false end
IsAltKeyDown = IsAltKeyDown or function() return false end
GetBindingKey = function() return nil end
GamepadMainActionBarFrame = { PageUnit = { actionBars = { shortcutsBar = { dpadLeftButton = { GetName = function() return "GameShortcutsLeft" end },
    GetActionButtonByIndex = function(self, index)
        self.buttons = self.buttons or {}
        self.buttons[index] = self.buttons[index] or { wraps = {}, GetName = function() return "GameShortcuts" .. index end }
        return self.buttons[index]
    end } } } }
C_GamePad = { ButtonBindingToIndex = function(key) return INDEX[key] end, GetDeviceMappedState = function() return { buttons = {} } end, ApplyConfigs = function() end }
InputUtil = { GetCurrentInterfaceStyle = function() return 0 end, IsGamepadUIEnabled = function() return false end }
Enum = { InputDeviceInterfaceType = { Mkb = 0, Gamepad = 1 }, BindingContext = { GamepadModeInGameCore = 9 } }
C_KeyBindings = { active = true }
C_KeyBindings.IsBindingContextActive = function() return C_KeyBindings.active end
C_KeyBindings.DeactivateBindingContext = function() C_KeyBindings.active = false end
C_KeyBindings.ActivateBindingContext = function() C_KeyBindings.active = true end
IsAltKeyDown = function() return false end
IsControlKeyDown = function() return false end
IsShiftKeyDown = function() return false end
GetCursorInfo = function() return nil end
C_SpecializationInfo = {
    GetActiveSpecGroup = function() return 1 end,
    GetCombatConfigIDForSpecGroup = function() return 41 end,
}
C_Traits = {
    GetConfigInfo = function() return { ID = 41, treeIDs = { 1114 } } end,
    GetGroupDisplayInfoByTreeID = function()
        return { { groupID = 11608, skillLineID = 613 }, { groupID = 11615, skillLineID = 56 }, { groupID = 11622, skillLineID = 78 } }
    end,
    GetGroupCurrencyInfo = function()
        local healing = role == "HEALER" and 31 or 0
        return {
            { traitNodeGroupID = 11608, currencyInfos = { { spent = 5 } } },
            { traitNodeGroupID = 11615, currencyInfos = { { spent = healing } } },
            { traitNodeGroupID = 11622, currencyInfos = { { spent = 31 - healing } } },
        }
    end,
}
IsInInstance = function() return false, "none" end
UnitGroupRolesAssigned = function() return "NONE" end
IsInRaid = function() return inRaid end
UIErrorsFrame = { AddMessage = function(_, text) errorText = text end }
GetRaidRosterInfo = function(index)
    local entry = roster[index]
    if not entry then
        return nil
    end
    return entry.name, 0, entry.group
end
UnitClass = function() return "Priest", "PRIEST" end
local softFriend = nil
UnitExists = function(unit)
    if unit == "target" then unit = target end
    if unit == "softfriend" then unit = softFriend end
    return unit ~= nil and units[unit] ~= nil
end
UnitIsUnit = function(a, b)
    if a == "target" then a = target end
    if b == "target" then b = target end
    if a == "softfriend" then a = softFriend end
    return a ~= nil and units[a] ~= nil and units[a] == units[b]
end
UnitInParty = function(unit) if unit == "target" then unit = target end return unit ~= nil and units[unit] ~= nil end
UnitInRaid = function() return false end

local unitFrames = {}
EnumerateFrames = function(after)
    local list = {}
    for _, f in ipairs(frames) do list[#list + 1] = f end
    for _, f in ipairs(unitFrames) do list[#list + 1] = f end
    if not after then return list[1] end
    for i, f in ipairs(list) do if f == after then return list[i + 1] end end
    return nil
end

local container = newObject("Frame", "PartyContainer")
local function unitFrame(unit, x, y)
    local f = newObject("Button", "Frame_" .. unit)
    f.attrs.unit = unit
    f.parent = container
    f.cx, f.cy = x, y
    function f:GetCenter() return self.cx, self.cy end
    function f:GetEffectiveScale() return 1 end
    unitFrames[#unitFrames + 1] = f
    return f
end

local env = {}
env.newtable = function(...) return { ... } end
env.GetGamePadState = function() local b = {} for k, v in pairs(held) do b[k] = v end return { buttons = b } end
env.PlayerInCombat = function() return combat end
env.UnitExists = function(unit)
    if unit == "target" then unit = target end
    return unit ~= nil and units[unit] ~= nil
end
env.GetActionInfo = function(action)
    local a = actions[action]
    if a then return a[1], a[2] end
    return nil
end
env.IsSpellHelpful = function(id) return HELPFUL_SPELLS[id] or false end
env.IsHelpfulItem = function(id) return HELPFUL_ITEMS[id] or false end
env.IsSpellHarmful = function() return false end
env.math, env.ipairs, env.pairs, env.tonumber = math, ipairs, pairs, tonumber

runSnippet = function(body, header, args, ...)
    local fn = assert(loadstring("local " .. args .. " = ...\n" .. body))
    setfenv(fn, env)
    local owner, was = env.owner, restricted
    env.owner = header
    restricted = true
    local results = { fn(...) }
    restricted = was
    env.owner = owner
    return unpack(results)
end

local function fires(button, down)
    local useOnKeyDown = button.attrs.useOnKeyDown ~= false
    return (down and useOnKeyDown) or (not down and not useOnKeyDown)
end

local function invoke(button, level, down)
    if level == 0 then
        if fires(button, down) then
            button.fired[#button.fired + 1] = { type = button.attrs.type, unit = button.attrs.unit,
                macrotext = button.attrs.macrotext, action = button.attrs.action }
        end
        return
    end
    local wrap = button.wraps[level]
    local newbutton, message = runSnippet(wrap.pre, wrap.header, "self, button, down", button, "LeftButton", down)
    if newbutton == false then
        return
    end
    invoke(button, level - 1, down)
    if wrap.post and message ~= nil then
        runSnippet(wrap.post, wrap.header, "self, message, button, down", button, message, "LeftButton", down)
    end
end

local function registered(button, down)
    for _, kind in ipairs(button.clicks or { "AnyUp" }) do
        if kind == (down and "AnyDown" or "AnyUp") then
            return true
        end
    end
    return false
end

local function click(button, down)
    button.fired = {}
    if registered(button, down) then
        invoke(button, #button.wraps, down)
    end
    return button.fired[1]
end

local function tap(button)
    local fired = click(button, true)
    click(button, false)
    return fired
end

local ns = {}
ns.Sounds = { EVENTS = {}, WINDOWS = {}, byKey = {}, fire = function(event) soundFired = (soundFired or 0) + 1 end, ui = function(key) uiSounds = uiSounds or {} uiSounds[#uiSounds + 1] = key end, cursor = function() uiSounds = uiSounds or {} uiSounds[#uiSounds + 1] = "cursor" end, accept = function() uiSounds = uiSounds or {} uiSounds[#uiSounds + 1] = "accept" end, back = function() uiSounds = uiSounds or {} uiSounds[#uiSounds + 1] = "back" end, blocked = function() uiSounds = uiSounds or {} uiSounds[#uiSounds + 1] = "blocked" end }
ns.Nameplates = { GROUPS = {} }
ns.FlyText = { LOOKS = { dealt = { glow = { 1, 0.45, 0.1 } }, taken = { glow = { 0.9, 0.12, 0.1 } },
    healed = { glow = { 0.3, 0.9, 0.25 } } } }
ns.loadFont = function() return true end
ns.watchFonts = function() end
local pickRings = 0
ns.Arrow = { updatePick = function() pickRings = pickRings + 1 end }
CLASS_ICON_TCOORDS = {}
for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID",
    "DEATHKNIGHT", "MONK", "DEMONHUNTER", "EVOKER" }) do
    CLASS_ICON_TCOORDS[class] = { 0, 0.25, 0, 0.25 }
end
GetLocale = function() return "enUS" end
for _, file in ipairs({ "Core.lua", "Appearance.lua", "JobIcons.lua", "Layout.lua", "Log.lua", "Actions.lua", "Controls.lua", "Pad.lua", "Binds.lua", "AutoRun.lua", "Keybinds.lua", "Party.lua", "Crossbar.lua", "DispelSpells.lua", "Dispels.lua", "GameSettings.lua", "PartyNav.lua", "Music.lua", "Schema.lua" }) do
    local chunk = assert(loadfile(dir .. "/" .. file))
    chunk("XIVForever", ns)
end

local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end

local failed = false
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

local nav = ns.PartyNav
local schema = ns.Schema
local function set(key, value) schema.set(schema.byKey[key], value) end
local function bind(key, chord) ns.Controls.assign(key, 1, chord) ns.Pad.apply() end
local function owner() return overrides["XIVForeverBindOwner"] or {} end
local function header() return _G.XIVForeverPartyNav end
local function pickUnit() return nav.pick() end
local function partyList()
    local h = header()
    local list = {}
    for k = 1, h.attrs["xiv-pn"] or 0 do list[#list + 1] = h.attrs["xiv-u-" .. h.attrs["xiv-p-" .. k]] end
    return table.concat(list, " ")
end
local function raidList()
    local h = header()
    local list = {}
    for k = 1, h.attrs["xiv-rn"] or 0 do list[#list + 1] = h.attrs["xiv-u-" .. h.attrs["xiv-r-" .. k]] end
    return table.concat(list, " ")
end
local function softMark(frame)
    local marks = ns.Party.marks[frame]
    return marks and marks.soft and marks.soft.shown or false
end
local function hold(key, down) held[INDEX[key] + 1] = down or nil end

local function party()
    inRaid = false
    roster = {}
    units = { player = "me", party1 = "ann", party2 = "tank", party3 = "cid", party4 = "dee", pet = "imp", partypet2 = "wolf", boss = "boss" }
    unitFrames = {}
    local made = {
        party2 = unitFrame("party2", 100, 500),
        player = unitFrame("player", 100, 450),
        party1 = unitFrame("party1", 100, 400),
        party4 = unitFrame("party4", 100, 350),
        party3 = unitFrame("party3", 100, 300),
        pet = unitFrame("pet", 100, 250),
    }
    ns.Party.scan()
    return made
end

local ENEMY = "boss"
local function aimAt(unit)
    target = unit
end

local enemyUnits = { boss = true }
env.SecureCmdOptionParse = function(text)
    if text == "[@target,exists] 1; 0" then
        return target and "1" or "0"
    end
    if text == "[@target,help] 1; 0" then
        return (target and not enemyUnits[target]) and "1" or "0"
    end
    if text == "[nocombat,@softfriend,help] 1; 0" then
        return (softFriend and not combat) and "1" or "0"
    end
    error("unexpected conditional " .. text)
end

check("its defaults are in xiv.DEFAULTS", ns.DEFAULTS.nav == true and ns.DEFAULTS.navDpad == "spec" and ns.DEFAULTS.navTargetSelect == false
    and ns.DEFAULTS.navPets == true and ns.DEFAULTS.navRaid == true and ns.Controls.value("navMod") == "PADLSHOULDER")
check("each button is a row in the action list", ns.Actions.get("navUp").pad == "NAV_UP" and ns.Actions.get("navPrev").pad == "NAV_PREV")
check("schema rows read the defaults", schema.byKey.navDpad.default == "spec" and ns.Controls.value("navConfirm") == ""
    and schema.byKey.navTargetSelect.label == "Switch target circle to target select.")

check("on by default, as in FFXIV and the design doc", schema.byKey.nav.default == true)
check("Keep the target circle is on by default", ns.DEFAULTS.navKeep == true)
XIVForeverDB = { crossbar = true, nav = false, bind_navConfirm = "PAD1", navKeep = false, settingsVersion = ns.SETTINGS_VERSION }
fire("ADDON_LOADED", "XIVForever")
check("pad fields load from the settings", ns.Pad.NAV_UP == "PADDUP" and ns.Pad.NAV_MOD == "PADLSHOULDER" and ns.Pad.NAV_NEXT == "PADRSTICKRIGHT")
local frameOf = party()
fire("PLAYER_LOGIN")
check("turned off, the D-pad stays with the game", owner().PADDUP == nil and nav.built)
check("off: the press buttons are left alone", #_G.XIVForeverPress1.wraps == 1)

set("nav", true)
check("on: the D-pad goes to the step buttons", owner().PADDUP == "XIVForeverNavUp" and owner().PADDDOWN == "XIVForeverNavDown"
    and owner().PADDLEFT == "XIVForeverNavLeft" and owner().PADDRIGHT == "XIVForeverNavRight")
check("on, out of a raid: L1 stays with the game", owner().PADLSHOULDER == nil)
check("on: no right-stick flicks outside Healer mode", owner().PADRSTICKRIGHT == nil)
check("on: the cross hotbar's press buttons get the target-circle wrap", #_G.XIVForeverPress1.wraps == 2 and _G.XIVForeverPress8.wraps[2].header == header())
check("Per spec on a damage spec is Targeting", header().attrs["xiv-mode"] == "target")
check("the party list follows the frames, then pets in their owners' order", partyList() == "party2 player party1 party4 party3 partypet2 pet partypet1 partypet4 partypet3")
check("frame positions are stored for the Healer D-pad", header().attrs["xiv-spatial"] == 1 and header().attrs["xiv-y-1"] == 450)

local up, down, left, right = _G.XIVForeverNavUp, _G.XIVForeverNavDown, _G.XIVForeverNavLeft, _G.XIVForeverNavRight
local confirm, cancel = _G.XIVForeverNavConfirm, _G.XIVForeverNavCancel

aimAt(ENEMY)
local ringsBefore = pickRings
check("the first press lands on you, as FFXIV starts on your name", tap(down) == nil and pickUnit() == "player")
check("a new circle moves the soft target ring", pickRings > ringsBefore)
check("with an enemy targeted it's a target circle: the enemy stays", target == ENEMY)
check("the target circle binds Confirm and Cancel", header().bindings.PAD1 == "XIVForeverNavConfirm" and header().bindings.PAD2 == "XIVForeverNavCancel")
header().bindings = {}
ns.Binds.commit()
check("a binding change underneath puts Confirm and Cancel back on top while the circle is up",
    header().bindings.PAD1 == "XIVForeverNavConfirm" and header().bindings.PAD2 == "XIVForeverNavCancel")
GamepadSharedUtility = { InputBindingManager = { bindingSetStack = { { name = "SmartNavigation", bindings = { PAD2 = true } } } } }
header().bindings = {}
ns.Binds.commit()
check("but a game window that opens over the circle keeps B", header().bindings.PAD2 == nil)
GamepadSharedUtility = nil
ns.Binds.commit()
check("and the circle has it back once the window closes", header().bindings.PAD2 == "XIVForeverNavCancel")
check("the party list shows the soft glow on your frame", softMark(frameOf.player) and not softMark(frameOf.party1))
tap(down)
check("down moves to the next frame down", pickUnit() == "party1" and softMark(frameOf.party1) and not softMark(frameOf.player))
tap(up) tap(up)
check("up goes back up the list", pickUnit() == "party2")
tap(up)
check("up from the top wraps past members who aren't there to the last pet that is", pickUnit() == "pet")
set("navPets", false)
aimAt(ENEMY)
tap(down) tap(up) tap(up)
check("with pets off, up from the top wraps to the last member", pickUnit() == "party3")

_G.XIVForeverPress1.attrs.type = "action"
_G.XIVForeverPress1.attrs.action = 300
actions[300] = { "spell", 2061 }
actions[301] = { "spell", 585 }
actions[302] = { "macro", 7 }
actions[303] = { "item", 1251 }
local press = _G.XIVForeverPress1
local function use(action)
    press.attrs.action = action
    local fired = click(press, true)
    click(press, false)
    return fired
end
local fired = use(301)
check("a harmful action goes to your enemy and keeps the circle", fired.unit == nil and pickUnit() == "party3")
fired = use(302)
check("a macro decides for itself and keeps the circle", fired.unit == nil and pickUnit() == "party3")
fired = use(300)
check("a helpful action goes to the circled member", fired.unit == "party3" and fired.action == 300)
check("then the circle is gone and your enemy is still your target", pickUnit() == nil and target == ENEMY and next(header().bindings) == nil)
check("the party list drops the soft glow", not softMark(frameOf.party3))
check("the press button forgets the member", press.attrs.unit == nil)
tap(down)
fired = use(303)
check("a helpful item (a bandage) goes to the member too", fired.unit == "player")

set("navKeep", true)
aimAt(ENEMY)
tap(down) tap(down)
use(300)
fired = use(300)
check("Keep the target circle: every heal goes to the member", fired.unit == "party1" and pickUnit() == "party1")
aimAt("party4")
fired = use(300)
check("with a friend targeted, a heal goes to your target and the circle waits", fired.unit == nil and pickUnit() == "party1")
aimAt(ENEMY)
fired = use(300)
check("and with an enemy targeted again, it goes to the circle", fired.unit == "party1")
set("navKeep", false)

aimAt(ENEMY)
tap(down) tap(down)
fired = tap(confirm)
check("Confirm makes the circled member your target", fired.type == "target" and fired.unit == "party1" and pickUnit() == nil)
check("and lets go of Confirm and Cancel", next(header().bindings) == nil)
aimAt(ENEMY)
tap(down)
check("Cancel drops the circle without targeting", tap(cancel) == nil and pickUnit() == nil and next(header().bindings) == nil)

aimAt(nil)
fired = tap(down)
check("with no target the pick is a target circle too, so the game's interact still attacks the enemy in front of you", fired == nil and pickUnit() == "player" and target == nil)
tap(cancel)
aimAt("player")
tap(down)
check("then the next press is a target circle again, moving on from them", pickUnit() == "party1" and target == "player")

tap(cancel)
aimAt(ENEMY)
softFriend = "party4"
fire("PLAYER_SOFT_FRIEND_CHANGED")
tap(down)
check("out of a fight the D-pad moves on from the friend you face, whose frame already shows the circle", pickUnit() == "party3")
tap(cancel)
tap(up)
check("and up moves up from them", pickUnit() == "party1")
tap(cancel)
softFriend = nil
fire("PLAYER_SOFT_FRIEND_CHANGED")

aimAt("party4")
fire("PLAYER_TARGET_CHANGED")
tap(down)
check("a member targeted some other way is where the D-pad moves on from", pickUnit() == "party3")
tap(cancel)
aimAt(ENEMY)
fire("PLAYER_TARGET_CHANGED")

softFriend = "party4"
fire("PLAYER_SOFT_FRIEND_CHANGED")
combat = true
tap(down)
check("in a fight a faced friend's place isn't trusted, since nothing can update it", pickUnit() == "player")
tap(cancel)
combat = false
softFriend = nil
fire("PLAYER_SOFT_FRIEND_CHANGED")

set("navTargetSelect", true)
aimAt(ENEMY)
fired = tap(down)
check("target select: the D-pad changes your target", fired.type == "target" and fired.unit == "player" and pickUnit() == nil)
aimAt("player")
fired = tap(down)
check("target select: and moves on from the member you targeted", fired.unit == "party1")
set("navTargetSelect", false)

ns.Crossbar.disable()
aimAt(ENEMY)
fired = tap(down)
check("without the cross hotbar nothing would use a circle, so the D-pad targets", fired and fired.type == "target")
ns.Crossbar.enable()
aimAt(ENEMY)
check("with the cross hotbar back, circles return", tap(down) == nil and pickUnit() == "player")

aimAt(ENEMY)
fired = tap(right)
check("Targeting: right cycles on from a live enemy target, pointed-at ones first only without one", fired.type == "macro" and fired.macrotext == ns.Keybinds.cycle("/targetenemy")
    and fired.macrotext:find("^/targetenemy %[harm,nodead%]\n/stopmacro %[harm,nodead%]\n/target %[@mouseover,harm,nodead%]") ~= nil)
fired = tap(left)
check("Targeting: left cycles back", fired.macrotext == ns.Keybinds.cycle("/targetenemy 1") and fired.macrotext:sub(-15) == "\n/targetenemy 1")
combat = true
tap(_G.XIVForeverFilter_party)
check("a target filter, even in a fight, turns right and left to party members",
    tap(right).macrotext == "/targetparty" and tap(left).macrotext == "/targetparty 1" and errorText == "D-pad: party members")
combat = false
nav.refresh()
check("and it stays through a refresh", tap(right).macrotext == "/targetparty")
tap(_G.XIVForeverFilter_enemies)
check("Enemies puts the usual cycling back", tap(right).macrotext == ns.Keybinds.cycle("/targetenemy"))

combat = true
units.party4 = nil
aimAt(ENEMY)
tap(cancel)
tap(down) tap(down) tap(down)
check("in a fight a member who left is skipped", pickUnit() == "party3")
units.party4 = "dee"
tap(up)
check("and one who joins is reachable again", pickUnit() == "party4")
fired = use(300)
check("in a fight a helpful action still goes to the circle", fired.unit == "party4" and pickUnit() == nil)
fire("GROUP_ROSTER_UPDATE")
flushTimers()
check("a roster change in a fight waits for the fight to end", nav.pending == true)
check("no insecure code touched a protected frame in the fight", protectedWrites == 0)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("after the fight the layout is rebuilt", nav.pending == false and partyList():find("^party2 player") ~= nil)

inRaid = true
units = { player = "me", pet = "imp" }
roster = {}
unitFrames = {}
local raidFrames = {}
for index = 1, 10 do
    units["raid" .. index] = index == 3 and "me" or ("r" .. index)
    roster[index] = { name = "r" .. index, group = index <= 5 and 1 or 2 }
    local column = index <= 5 and 0 or 1
    local row = (index - 1) % 5
    raidFrames[index] = unitFrame("raid" .. index, 100 + column * 100, 500 - row * 50)
end
units.boss = "boss"
set("navPets", true)
ns.Party.scan()
check("in a raid your party list is your group, in frame order, then their pets", partyList() == "raid1 raid2 player raid4 raid5 raidpet1 raidpet2 pet raidpet4 raidpet5")
check("in a raid, Cycle through Alliance List (L1) and its chords go to the do-nothing button", owner().PADLSHOULDER == "XIVForeverNavMod" and owner()["SHIFT-PADLSHOULDER"] == "XIVForeverNavMod")
local function preset(name)
    ns.store("controls", name)
    ns.Controls.switch()
    ns.Pad.apply()
end
preset("xiv")
check("with L1 holding the XIV preset's shortcuts, the raid leaves L1 to them", owner().PADLSHOULDER == nil)
preset("wow")
local function barTarget(key)
    local bar = _G.XIVForeverBarShortcuts
    for n = 1, bar:GetAttribute("xiv-keys") do
        if bar:GetAttribute("xiv-key-" .. n) == key then
            return bar:GetAttribute("xiv-cmd-" .. n) or bar:GetAttribute("xiv-click-" .. n)
        end
    end
    return nil
end
check("the WoW preset leaves the D-pad, L1 and R1 to the game and claims no empty key", ns.Pad.SET_KEY == ""
    and owner().PADDUP == nil and owner().PADLSHOULDER == nil and owner().PADRSHOULDER == nil and owner()[""] == nil
    and owner().PADLSTICK == "TOGGLEAUTORUN" and owner().PADRSTICK == "TOGGLEPINGSYSTEM")
check("and the game's L1 + R1 shortcuts change sets on D-pad left and right",
    barTarget("PADDRIGHT") == "XIVForeverSetNext" and barTarget("PADDLEFT") == "XIVForeverSetPrev")
preset("xivforever")
check("and takes it back on XIV Forever", owner().PADLSHOULDER == "XIVForeverNavMod")
check("the raid list is the other groups, group by group, then empty slots for anyone joining mid-fight", raidList():find("^raid6 raid7 raid8 raid9 raid10 raid11 ") ~= nil and raidList():find("raid40$") ~= nil)
aimAt("boss")
enemyUnits.boss = true
hold("PADLSHOULDER", true)
tap(right)
check("Auto-Run + right starts on the first member of the other groups", pickUnit() == "raid6")
tap(right)
check("and steps on through the raid", pickUnit() == "raid7")
tap(left) tap(left)
check("Auto-Run + left wraps to the end of the raid list", pickUnit() == "raid10")
hold("PADLSHOULDER", false)
tap(down)
check("without Auto-Run, down goes back to your own group, starting on you", pickUnit() == "player")
set("navRaid", false)
check("raid stepping off frees Auto-Run", owner().PADLSHOULDER == nil)
hold("PADLSHOULDER", true)
aimAt("boss")
tap(down)
check("and Auto-Run + right does nothing", tap(right) == nil and pickUnit() == "player")
hold("PADLSHOULDER", false)
set("navRaid", true)

role = "HEALER"
fire("TRAIT_CONFIG_UPDATED", 41)
check("Per spec with Holy talents is Healer", header().attrs["xiv-mode"] == "healer")
check("Healer: the right stick's flicks are claimed", owner().PADRSTICKRIGHT == "XIVForeverNavNext" and owner().PADRSTICKLEFT == "XIVForeverNavPrev")
aimAt("boss")
tap(down)
check("Healer: the first press lands on your frame", pickUnit() == "player")
tap(down)
check("Healer: down moves to the frame below", pickUnit() == "raid4")
tap(right)
check("Healer: right moves to the next group's frame on that row", pickUnit() == "raid9")
tap(right)
check("Healer: right from the last column wraps to the first on that row", pickUnit() == "raid4")
tap(up) tap(up) tap(up)
check("Healer: up climbs the column", pickUnit() == "raid1")
tap(up)
check("Healer: up from the top wraps to the bottom of the column", pickUnit() == "raid5")
tap(left)
check("Healer: left from the first column wraps to the last", pickUnit() == "raid10")
use(300)
check("a heal uses up the circle", pickUnit() == nil)
tap(down)
check("Healer: the next press lands back where you were, not on you", pickUnit() == "raid10")
hold("PADLSHOULDER", true)
tap(right)
check("Healer: Auto-Run + right still steps through the raid list", pickUnit() == "raid6")
hold("PADLSHOULDER", false)

local nextEnemy, prevEnemy = _G.XIVForeverNavNext, _G.XIVForeverNavPrev
local function tick()
    local h = header()
    if h.attrs["state-xivnavtick"] == "tick" then
        restricted = true
        h.attrs["state-xivnavtick"] = "idle"
        restricted = false
        runSnippet(h.attrs["_onstate-xivnavtick"], h, "self, name, value, newstate", h, "state-xivnavtick", "idle", "idle")
    end
end
check("a flick does nothing on the way out", click(nextEnemy, true) == nil)
fired = click(nextEnemy, false)
check("a quick flick cycles to the next enemy when the stick comes back", fired and fired.macrotext == ns.Keybinds.cycle("/targetenemy"))
click(prevEnemy, true)
tick()
fired = click(prevEnemy, false)
check("a flick back within the window cycles back", fired and fired.macrotext == ns.Keybinds.cycle("/targetenemy 1"))
click(nextEnemy, true)
tick() tick()
check("holding the stick (turning the camera) past the window does nothing", click(nextEnemy, false) == nil)

role = "DAMAGER"
fire("TRAIT_CONFIG_UPDATED", 41)
check("back on Shadow talents the flicks are freed", header().attrs["xiv-mode"] == "target" and owner().PADRSTICKRIGHT == nil)
set("navDpad", "healer")
check("D-pad mode Healer forces Healer on any spec", header().attrs["xiv-mode"] == "healer")
set("navDpad", "target")
check("D-pad mode Targeting forces Targeting", header().attrs["xiv-mode"] == "target")
set("navDpad", "spec")

bind("navUp", "PADPADDLE1")
check("rebinding moves the claim to the new button", owner().PADPADDLE1 == "XIVForeverNavUp" and owner().PADDUP == nil)
bind("navUp", "PADDUP")
bind("navMod", "PADRSHOULDER")
check("picking Change Hotbar Set's button swaps the two", ns.Controls.value("setPick") == "PADLSHOULDER" and ns.Pad.SET_KEY == "PADLSHOULDER")
check("Auto-Run now listens on R1 and the set key moved to L1", header().attrs["xiv-mod-index"] == 6
    and owner().PADRSHOULDER == "XIVForeverNavMod" and owner().PADLSHOULDER == "XIVForeverSetKey")
bind("navMod", "PADLSHOULDER")
check("and swapping back restores both", ns.Controls.value("setPick") == "PADRSHOULDER" and owner().PADLSHOULDER == "XIVForeverNavMod")
bind("navConfirm", "PAD3")
aimAt("boss")
tap(down)
check("a rebound Confirm is the one the circle binds", header().bindings.PAD3 == "XIVForeverNavConfirm" and header().bindings.PAD1 == nil)
bind("navConfirm", "")
aimAt("boss")
tap(down)
check("with Confirm not set, the circle leaves A to jump", header().bindings.PAD1 == nil and header().bindings.PAD3 == nil
    and header().bindings.PAD2 == "XIVForeverNavCancel")
bind("navConfirm", "PAD1")

local xhb = _G.XIVForeverCrossbar
xhb.attrs["xiv-mode"] = "L"
local before = executed
ns.Binds.commit()
check("a bind refresh while L2 is held puts the cross hotbar's slot keys back on top", executed == before + 1)
xhb.attrs["xiv-mode"] = "none"
before = executed
ns.Binds.commit()
check("and leaves them alone with no trigger held", executed == before)

combat = false
local tiles = {}
for i = 1, 5 do
    local f = newObject("Frame", "PartyListTile" .. i)
    f.cx, f.cy = 50, 500 - i * 40
    function f:GetCenter() return self.cx, self.cy end
    function f:GetEffectiveScale() return 1 end
    tiles[i] = f
end
ns.Party.samples = { { frame = tiles[1], unit = "player" } }
for i = 2, 5 do
    ns.Party.samples[i] = { frame = tiles[i], sample = i }
end
nav.refresh()
local function hardMark(frame)
    local marks = ns.Party.marks[frame]
    return marks and marks.hard and marks.hard.shown or false
end
check("party list test: you, then the four samples", partyList() == "player" and header().attrs["xiv-pn"] == 5
    and header().attrs["xiv-s-2"] == 2 and header().attrs["xiv-s-5"] == 5 and header().attrs["xiv-u-2"] == nil)
check("test rows keep their places for the Healer D-pad", header().attrs["xiv-spatial"] == 1 and header().attrs["xiv-y-3"] == 380)

set("navTargetSelect", true)
aimAt(ENEMY)
fired = tap(down)
check("test: the first press targets you", fired.type == "target" and fired.unit == "player")
aimAt("player")
fired = tap(down)
check("test: down onto a sample clears your target in its place", fired.type == "macro" and fired.macrotext == "/cleartarget"
    and header().attrs["xiv-test"] == 2)
aimAt(nil)
fire("PLAYER_TARGET_CHANGED")
check("test: the sample wears the target tile", nav.sampleTarget() == 2 and hardMark(tiles[2]) and not hardMark(tiles[1]))
fired = tap(down)
check("test: down moves on from the sample", fired.macrotext == "/cleartarget" and nav.sampleTarget() == 3
    and hardMark(tiles[3]) and not hardMark(tiles[2]))
tap(up)
fired = tap(up)
check("test: up past the samples targets you again", fired.type == "target" and fired.unit == "player" and header().attrs["xiv-test"] == nil)
aimAt("player")
tap(down)
aimAt(nil)
aimAt(ENEMY)
fire("PLAYER_TARGET_CHANGED")
check("test: a real target takes the tile off the sample", nav.sampleTarget() == nil and not hardMark(tiles[2]))
fired = tap(down)
check("test: and the next press starts from you", fired.unit == "player" and header().attrs["xiv-test"] == nil)

set("navTargetSelect", false)
aimAt(ENEMY)
tap(down) tap(down)
check("test: target circles land on samples too", nav.pickSample() == 2 and softMark(tiles[2]) and target == ENEMY)
fired = use(300)
check("test: a heal on a circled sample goes nowhere and keeps the circle", fired.unit == nil and nav.pickSample() == 2)
fired = tap(confirm)
check("test: Confirm on a sample makes it the target", fired.type == "macro" and fired.macrotext == "/cleartarget"
    and header().attrs["xiv-test"] == 2 and nav.pickSample() == nil)

ns.Party.samples = nil
nav.refresh()
check("test over: the real party list comes back", partyList():find("^raid1 raid2 player") ~= nil and header().attrs["xiv-s-2"] == nil
    and header().attrs["xiv-test"] == nil)

set("nav", false)
check("off again: the D-pad and Auto-Run go back to the game", owner().PADDUP == nil and owner().PADLSHOULDER == nil and pickUnit() == nil)

local lines = nav.describe()
check("describe reports the lists for /dump", #lines == 5)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
