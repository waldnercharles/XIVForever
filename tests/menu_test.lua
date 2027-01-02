local dir = arg[1]
local said = {}
local overrides = {}
local frames = {}
local combat = false
local timers = {}
local now = 100
local played = {}
local function newObject(kind, name)
    local o = { kind = kind, name = name, attrs = {}, scripts = {}, shown = kind ~= "Frame" or true, alpha = 1, text = nil }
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
    function o:SetAttribute(k, v) self.attrs[k] = v end
    function o:GetAttribute(k) return self.attrs[k] end
    function o:SetFrameRef(k, f) self.attrs["frameref-" .. k] = f end
    function o:GetFrameRef(k) return self.attrs["frameref-" .. k] end
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:GetScript(k) return self.scripts[k] end
    function o:HookScript(k, fn) rawset(self, "hook_" .. k, fn) end
    function o:CreateTexture()
        local texture = newObject("Texture")
        texture.parent = self
        return texture
    end
    function o:CreateMaskTexture() return newObject("MaskTexture") end
    function o:AddMaskTexture(m) self.mask = m end
    function o:RemoveMaskTexture(m) if self.mask == m then self.mask = nil end end
    function o:CreateFontString(_, _, template)
        local label = newObject("FontString")
        label.font = template
        return label
    end
    function o:SetFont(path, size) self.font = path self.size = size return true end
    function o:SetFontObject(font) self.font = font end
    function o:Show() self.shown = true end
    function o:SetAlpha(a) self.alpha = a end
    function o:Hide()
        local was = self.shown
        self.shown = false
        local hook = rawget(self, "hook_OnHide")
        if was and hook then hook(self) end
    end
    function o:SetShown(v) if v then self:Show() else self:Hide() end end
    function o:SetTexture(t) self.texture = t end
    function o:Click(button, down) local fn = self.scripts.OnClick if fn then fn(self, button, down) end end
    function o:SetParent(p) self.parent = p end
    function o:SetPoint(p, rel, relPoint, x, y)
        local points = rawget(self, "points") or {}
        rawset(self, "points", points)
        points[p] = { rel, relPoint, x, y }
    end
    function o:GetParent() return self.parent end
    function o:IsShown() return self.shown end
    function o:IsVisible() return self.shown end
    function o:SetText(t)
        if self.kind == "FontString" and not self.font then
            error("FontString:SetText(): Font not set", 2)
        end
        self.text = t
    end
    function o:GetText() return self.text end
    function o:SetTextColor(r, g, b) self.ink = { r, g, b } end
    function o:GetName() return self.name end
    function o:GetStringWidth() return #(tostring(self.text or "")) * 9 end
    function o:GetStringHeight() return 20 end
    function o:GetWidth() return 1920 end
    function o:GetHeight() return 1080 end
    function o:SetFrameLevel(level) self.level = level end
    function o:SetAllPoints(rel) self.allPoints = rel end
    function o:ClearAllPoints() self.allPoints = nil end
    function o:GetFrameLevel() return self.level or 1 end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:GetEffectiveScale() return 1 end
    function o:GetRect()
        local r = rawget(self, "rect")
        if r then return r[1], r[2], r[3], r[4] end
    end
    function o:RegisterEvent(e) local list = rawget(self, "events") or {} rawset(self, "events", list) list[e] = true end
    return o
end
CreateFrame = function(kind, name, parent, template)
    local o = newObject(kind, name)
    o.template = template
    o.parent = parent
    o.level = parent and parent:GetFrameLevel() + 1 or 1
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject("Frame", "UIParent")
CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end
GameTooltip = newObject("GameTooltip", "GameTooltip")
GetTime = function() return now end
UnitLevel = function() return 60 end
C_SpecializationInfo = { GetCombatConfigIDForSpecGroup = function() return nil end, GetActiveSpecGroup = function() return nil end }
GetInstanceInfo = function() return "", "none", 0, "", 0, 0, false, 0 end
C_Map = { GetBestMapForUnit = function() return nil end }
local pointerX, pointerY = 0, 0
GetCursorPosition = function() return pointerX, pointerY end
UnitClass = function() return "Mage", "MAGE" end
RAID_CLASS_COLORS = { MAGE = { r = 0.25, g = 0.78, b = 0.92 } }
GetBindingAction = function() return "" end
coreKeys = { OPENRADIAL = "PADFORWARD", TOGGLEUIFOCUS = "PADBACK", GAMEPADACTIONBUTTON8 = "PAD1" }
GetBindingKey = function(action) return coreKeys[action] end
C_KeyBindings = { active = true }
C_KeyBindings.IsBindingContextActive = function() return C_KeyBindings.active end
C_KeyBindings.DeactivateBindingContext = function() C_KeyBindings.active = false end
C_KeyBindings.ActivateBindingContext = function() C_KeyBindings.active = true end
C_Spell = C_Spell or {}
C_Spell.GetSpellName = C_Spell.GetSpellName or function(id) return "Spell " .. id end
C_Spell.GetSpellTexture = C_Spell.GetSpellTexture or function(id) return id end
C_Spell.IsSpellHarmful = function(id) return id ~= 11426 and id ~= 12051 end
C_Spell.IsSpellHelpful = function(id) return not C_Spell.IsSpellHarmful(id) end
local learned, bars = {}, {}
C_SpellBook = { IsSpellKnown = function(id) return learned[id] == true end }
GetActionInfo = function(slot) if bars[slot] then return "spell", bars[slot], "spell" end end
UnitGUID = function() return "Player-1" end
InCombatLockdown = function() return combat end
securecallfunction = function(fn, ...) return fn(...) end
hooksecurefunc = function(a, b, c)
    if type(a) == "table" then
        local orig = a[b]
        a[b] = function(...) local r = { orig(...) } c(...) return unpack(r) end
        return
    end
    local orig = _G[a]
    _G[a] = function(...) local r = { orig(...) } b(...) return unpack(r) end
end
SecureHandlerSetFrameRef = function() end
local sits = 0
NamePlateDriverFrame = { UpdateSoftTargetIconInternal = function() end }
C_NamePlate = C_NamePlate or { GetNamePlates = function() return {} end }
softObject = false
UnitIsGameObject = function(unit) return unit == "softinteract" and softObject end
UnitIsDead = UnitIsDead or function() return false end
softReach = true
UnitIsInInteractRange = function(unit) return unit == "softinteract" and softReach end
SitStandOrDescendStart = function() sits = sits + 1 end
characterToggles = {}
ToggleCharacter = function(tab) characterToggles[#characterToggles + 1] = tab end
raidToggles = 0
ToggleRaidFrame = function() raidToggles = raidToggles + 1 end
whoToggles = 0
LFGVanilla_ToggleFrame = function() whoToggles = whoToggles + 1 end
EventUtil = { ContinueOnAddOnLoaded = function(_, run) run() end }
CanShowEncounterJournal = function() return true end
currencies = 1
C_CurrencyInfo = { GetCurrencyListSize = function() return currencies end }
PlaySoundFile = function(path) played[#played + 1] = path end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
local tickers = {}
C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end,
    NewTicker = function(_, fn)
        local ticker = { fn = fn, Cancel = function(self) self.cancelled = true end }
        tickers[#tickers + 1] = ticker
        return ticker
    end }
local function flushTimers() local t = timers timers = {} for _, fn in ipairs(t) do fn() end end
SetOverrideBindingClick = function(owner, prio, key, target) overrides[owner.name] = overrides[owner.name] or {} overrides[owner.name][key] = target end
SetOverrideBinding = function(owner, prio, key, command) overrides[owner.name] = overrides[owner.name] or {} overrides[owner.name][key] = command end
ClearOverrideBindings = function(owner) overrides[owner.name] = {} end
SecureHandlerWrapScript = function() end
SecureHandlerExecute = function() end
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
padHeld = {}
C_GamePad = { ButtonBindingToIndex = function(key) if key == "PADLTRIGGER" then return 6 end if key == "PADRTRIGGER" then return 7 end if key == "PADFORWARD" then return 9 end return nil end, GetDeviceMappedState = function() return { buttons = padHeld } end,
    ApplyConfigs = function() padConfigs = padConfigs + 1 end }
padConfigs = 0
local cvarWrites = {}
local cvarValues = {}
local baseGetCVar = C_CVar.GetCVar
C_CVar.GetCVar = function(name) if cvarValues[name] ~= nil then return cvarValues[name] end return baseGetCVar(name) end
C_CVar.SetCVar = function(name, value) cvarWrites[#cvarWrites + 1] = { name = name, value = value } cvarValues[name] = value end
C_CVar.SetTempCVar = function(name, value) cvarWrites[#cvarWrites + 1] = { name = name, value = value, temp = true } end
C_CVar.RemoveTempCVar = function() end
InputUtil = { GetCurrentInterfaceStyle = function() return 1 end, IsGamepadUIEnabled = function() return true end }
Enum = Enum or {}
Enum.InputDeviceInterfaceType = { Mkb = 0, Gamepad = 1 }
Enum.BindingContext = { GamepadModeInGameCore = 9 }
GamepadMainActionBarFrame = { PageUnit = { actionBars = { shortcutsBar = { dpadLeftButton = { GetName = function() return "GameShortcutsLeft" end },
    GetActionButtonByIndex = function(self, index)
        self.buttons = self.buttons or {}
        self.buttons[index] = self.buttons[index] or { wraps = {}, GetName = function() return "GameShortcuts" .. index end }
        return self.buttons[index]
    end } } } }
GamepadMode = { FrameControlsManager = { shown = 0 }, PopupHandler = { visiblePopups = {} } }
function GamepadMode.FrameControlsManager:GetShownFrameCount() return self.shown end
function GamepadMode.FrameControlsManager:FrameShown() end
function GamepadMode.FrameControlsManager:FrameHidden() end
GamepadRadial = { shown = false, IsShown = function(self) return self.shown end, HookScript = function() end }
GamepadMode.OpenRadial = function() end
GamepadSharedUtility = { InputBindingManager = { bindingSetStack = {} } }
GetCursorInfo = function() return nil end
ClearCursor = function() end
SlashCmdList = {}
CreateFont = function(name) local o = newObject("Font", name) _G[name] = o return o end
Settings = nil
local shift = false
IsAltKeyDown = function() return false end
IsControlKeyDown = function() return false end
IsShiftKeyDown = function() return shift end
GAMEMENU_OPTIONS = "Options"
SOUNDKIT = { IG_MAINMENU_OPTION = 1 }
PlaySound = function() end
local hiddenPanels = {}
HideUIPanel = function(frame) hiddenPanels[#hiddenPanels + 1] = frame end
local shownPanels = {}
ShowUIPanel = function(frame) shownPanels[#shownPanels + 1] = frame end
AddonList = newObject("Frame", "AddonList")
GameMenuFrame = newObject("Frame", "GameMenuFrame")
GameMenuFrame.buttonTemplate = "GameMenuFrameButtonTemplate"
GameMenuFrame.InitButtons = function(self)
    local support = newObject("Button")
    support.text = "Support"
    support.layoutIndex = 1
    local options = newObject("Button")
    options.text = "Options"
    options.layoutIndex = 2
    self.buttons = { support, options }
    self.closeButton = newObject("Button")
end
local inGroup = false
local leader = false
local panels = {}
IsInGroup = function() return inGroup end
UnitIsGroupLeader = function() return leader end
UnitIsGroupAssistant = function() return false end
BuffFrame = { HasActiveAura = function() return true end, SetGamepadFocus = function() return true end }
DebuffFrame = { HasActiveAura = function() return false end }
C_Item = { GetItemCount = function() return 1 end, RequestLoadItemDataByID = function() end,
    GetItemNameByID = function(id) return "Item " .. id end }
C_StorePublic = { IsEnabled = function() return false end }
C_CatalogShop = { IsShop2Enabled = function() return false end }
EditModeManagerFrame = { CanEnterEditMode = function() return true end }
local sheathes = 0
ToggleSheath = function() sheathes = sheathes + 1 end
local characterTabs = {}
CharacterFrame = { GetTab = function(_, index) characterTabs[index] = characterTabs[index] or { tab = index } return characterTabs[index] end }
MinimapCluster = { ZoneTextButton = { zone = true }, Tracking = { Button = { tracking = true } } }
MainMenuBarBackpackButton = { backpack = true }
QuickJoinToastButton = { friends = true }
FriendsFrame = newObject("Frame", "FriendsFrame")
FriendsFrame.shown = false
IsInCinematicScene = function() return false end
CanCancelScene = function() return false end
InCinematic = function() return false end
local micro = {}
for _, name in ipairs({ "CharacterMicroButton", "ProfessionMicroButton", "SpellbookMicroButton", "TalentMicroButton", "LegacyMicroButton",
    "QuestLogMicroButton", "GuildMicroButton", "LFDMicroButton", "CollectionsMicroButton", "EJMicroButton", "HelpMicroButton", "MainMenuMicroButton" }) do
    local button = newObject("Button", name)
    button.enabled = true
    button.clicks = 0
    function button:IsEnabled() return self.enabled end
    function button:Click() self.clicks = self.clicks + 1 end
    _G[name] = button
    micro[name] = button
end
micro.TalentMicroButton.enabled = false
local ns = {}
local function load(file)
    local chunk = assert(loadfile(dir .. "/" .. file))
    chunk("XIVForever", ns)
end
GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
load("Media.lua")
do
    local moogle, takes = ns.SOUND_BY_KEY.moogle, {}
    for _ = 1, 200 do
        takes[ns.soundPath(moogle)] = true
    end
    for take = 1, moogle.takes do
        local path = ns.soundPath(moogle, take)
        assert(string.find(path, "Sounds\\FFXIV_Moogle_" .. take .. ".ogg", 1, true), path)
        assert(takes[path], "the moogle never makes sound " .. take)
        takes[path] = nil
    end
    assert(next(takes) == nil, "the moogle makes a sound that isn't there")
    assert(string.find(ns.soundPath(ns.SOUND_BY_KEY.confirm), "FFXIV_Confirm.mp3", 1, true))
end
CLASS_ICON_TCOORDS = {}
for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID",
    "DEATHKNIGHT", "MONK", "DEMONHUNTER", "EVOKER" }) do
    CLASS_ICON_TCOORDS[class] = { 0, 0.25, 0, 0.25 }
end
load("Appearance.lua")
load("JobIcons.lua")
load("Layout.lua")
load("Log.lua")
ns.QuestMarks = {}
ns.say = function(text) said[#said + 1] = text end
ns.SOUNDS = {
    { key = "confirm", label = "Confirm", pool = "short" },
    { key = "cancel", label = "Cancel", pool = "short" },
    { key = "openWindow", label = "Open Window", pool = "short" },
    { key = "closeWindow", label = "Close Window", pool = "short" },
    { key = "aggro", label = "Aggro", pool = "short" },
    { key = "notification", label = "Notification", pool = "short" },
}
ns.SOUND_BY_KEY = {}
for _, s in ipairs(ns.SOUNDS) do ns.SOUND_BY_KEY[s.key] = s end
ns.soundPath = function(sound) return "sound/" .. sound.key end
local previews = {}
local cursors = 0
local bumps = 0
local switches = 0
ns.Sounds = {
    EVENTS = { { key = "target", label = "Target selected", sound = "aggro", pool = "short", files = { 1 } },
        { key = "open", label = "Window opens", sound = "openWindow", pool = "short" } },
    WINDOWS = {},
    byKey = {},
    fire = function() end,
    ui = function(key) played[#played + 1] = key end,
    cursor = function() cursors = cursors + 1 end,
    accept = function() end,
    switch = function() switches = switches + 1 end,
    back = function() end,
    blocked = function() bumps = bumps + 1 end,
    windowVariable = function(group) return "soundWindow_" .. group.key end,
    variable = function(event) return "sound_" .. event.key end,
    hasGameSound = function(event) return event.files ~= nil end,
    choiceLabel = function(event, value) if value == "game" then return "Game's own" end if value == "none" then return "Silent" end return ns.SOUND_BY_KEY[value] and ns.SOUND_BY_KEY[value].label or value end,
    deferred = function() return false end,
    deferNote = function() return nil end,
    applyMutes = function() end,
    preview = function(value) previews[#previews + 1] = value end,
}
local arrowUpdates = 0
ns.Arrow = { CHOICES = { { value = "ffxiv", label = "FFXIV" }, { value = "white", label = "White" } }, update = function() arrowUpdates = arrowUpdates + 1 end,
    sample = function() return nil end }
ns.Party = { update = function() end }
local bannerPreviews = {}
local bannerChanges = 0
local bannerSampled, bannerSample = nil, nil
ns.Banner = {
    note = function() return nil end,
    changed = function() bannerChanges = bannerChanges + 1 end,
    preview = function(key) bannerPreviews[#bannerPreviews + 1] = key end,
    sample = function(stage, key)
        bannerSampled = key
        bannerSample = bannerSample or CreateFrame("Frame", nil, stage)
        return bannerSample, 1
    end,
}
ns.sharedMedia = function() return nil end
ns.Countdown = { note = function() return nil end, changed = function() end, preview = function() end,
    sample = function() return nil end }
local damageSample, castSample = nil, nil
local loginNote, sinceLogin = nil, {}
ns.Damage = { note = function() return nil end, loginNote = function() return loginNote end,
    changedSinceLogin = function(key) return sinceLogin[key] == true end, changed = function() end,
    preview = function() end,
    sample = function(stage)
        damageSample = damageSample or CreateFrame("Frame", nil, stage)
        return damageSample, 2
    end }
ns.FlyText = { LOOKS = { dealt = { glow = { 1, 0.45, 0.1 } }, taken = { glow = { 0.9, 0.12, 0.1 } },
    healed = { glow = { 0.3, 0.9, 0.25 } } } }
ns.JobGauge = { owned = function(class) return class == "ROGUE" or class == "DRUID" end, changed = function() end,
    preview = function() end, sample = function() return nil end }
local paramSample, expSample = nil, nil
ns.ParameterBar ={ HP_SWATCH = { 0.45, 0.66, 0.18 }, changed = function() end,
    sample = function(stage)
        paramSample = paramSample or CreateFrame("Frame", nil, stage)
        return paramSample, 1
    end }
ns.ExpBar = { changed = function() end,
    sample = function(stage)
        expSample = expSample or CreateFrame("Frame", nil, stage)
        return expSample, 1
    end }
ns.Obtained = { note = function() return nil end, changed = function() end, preview = function() end,
    sample = function() return nil end }
ns.Rested = { refresh = function() end, preview = function() end, sample = function() return nil end }
ns.DutyList = { MOST = 10, note = function() return nil end, changed = function() end, refresh = function() end, preview = function() end,
    sample = function() return nil end }
local leftHudSelect = 0
ns.DutyNav = { leave = function() leftHudSelect = leftHudSelect + 1 end, watchMenu = function() end }
ns.QuestProgress = { changed = function() end, layout = function() end, preview = function() end,
    sample = function() return nil end }
ns.WindowCursor = { paint = function() end, sample = function() return nil end }
ns.ControlGuide = { changed = function() end, layout = function() end, preview = function() end,
    sample = function() return nil end }
ns.Talk = { previews = 0, preview = function() ns.Talk.previews = ns.Talk.previews + 1 end }
ns.CastBar = { note = function() return nil end, changed = function() end, preview = function() end,
    FILL_COLOR = { 0.71, 0.2, 0.45 }, CLASS = "class",
    sample = function(stage)
        castSample = castSample or CreateFrame("Frame", nil, stage)
        return castSample, 2
    end }
local logOutText = "/logout"
ns.Sleep = { logOutText = function() return logOutText end }
local targetPreviews = 0
local sampled, stageSample = nil, nil
local partySample = nil
ns.PartyList = { note = function() return nil end, changed = function() end, preview = function() end,
    sample = function(stage)
        partySample = partySample or CreateFrame("Frame", nil, stage)
        return partySample, 1
    end }
ns.Nameplates = { note = function() return nil end, refresh = function() end, daylight = function() return false end,
    GROUPS = {}, sample = function() return nil end }
ns.WorldNames = { loginNote = function() return nil end, refresh = function() end }
local ownPlaces, detached = 0, {}
ns.StatusInfo = { note = function() return nil end, changed = function() end, preview = function() end,
    repaint = function() end, ownPlaces = function() return ownPlaces end,
    takeOwnPlace = function(prefix) detached[#detached + 1] = prefix end,
    sample = function(stage)
        sampled = stage
        stageSample = stageSample or CreateFrame("Frame", nil, stage)
        return stageSample, 2
    end }
local targetSampled, targetSample = nil, nil
local outlined, insets, high = nil, {}, 921.6
GetPhysicalScreenSize = function() return high * 16 / 9, high end
ns.TargetBar = { note = function() return nil end, changed = function() end,
    newEdges = function(frame, layer)
        return { top = frame:CreateTexture(nil, layer), bottom = frame:CreateTexture(nil, layer),
            left = frame:CreateTexture(nil, layer), right = frame:CreateTexture(nil, layer) }
    end,
    fitEdges = function(_, frame, line) outlined = { frame = frame, line = line } end,
    inset = function(region, _, by) insets[region] = by end,
    preview = function() targetPreviews = targetPreviews + 1 end,
    sample = function(stage)
        targetSampled = stage
        targetSample = targetSample or CreateFrame("Frame", nil, stage)
        return targetSample, 1
    end }
ns.OwnActions = { at = function() return nil end, displace = function() end, stopDrag = function() end }
for _, file in ipairs({ "Actions.lua", "Controls.lua", "Pad.lua", "Binds.lua", "AutoRun.lua", "Keybinds.lua", "MapCommand.lua", "Crossbar.lua", "AuraLights.lua", "DispelSpells.lua", "Dispels.lua", "ComboLists.lua", "ComboBook.lua", "Hidden.lua", "TargetHealth.lua", "Hits.lua", "Talents.lua", "Combos.lua", "ComboEditor.lua", "CrossbarView.lua", "GameSettings.lua", "Addons.lua", "Music.lua", "GearWeights.lua", "GearEffects.lua", "GearCurves.lua", "GearChoice.lua", "OwnBuffItems.lua", "OwnBuffs.lua", "Schema.lua", "Options.lua", "MainMenu.lua", "Window.lua", "MenuView.lua", "Menu.lua", "StartGuard.lua", "CrossbarEdit.lua" }) do
    load(file)
end
load("Placement.lua")
ns.talentLine = function() return 6 end
ns.talentLines = function()
    return { { skillLineID = 237, displayName = "Arcane", icon = 1 }, { skillLineID = 8, displayName = "Fire", icon = 2 },
        { skillLineID = 6, displayName = "Frost", icon = 3 } }
end
local crossbarSampled, crossbarSample = nil, nil
function ns.CrossbarView.sample(stage, state)
    crossbarSampled = state or "held"
    crossbarSample = crossbarSample or CreateFrame("Frame", nil, stage)
    return crossbarSample, 1
end
local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end
local failed = false
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

XIVForeverDB = { crossbar = true, nav = true }
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")
local menu = ns.Menu
local schema = ns.Schema
local view = ns.MenuView
local function owner() return overrides["XIVForeverBindOwner"] or {} end
check("Start opens the main menu by default", owner()["PADFORWARD"] == "XIVForeverMenuOpen" and owner()["CTRL-SHIFT-PADFORWARD"] == "XIVForeverMenuOpen" and owner()["PADBACK"] == nil)
local binds = ns.Binds
check("the game's gamepad layer stays on, so L1's friendly targeting keeps working", C_KeyBindings.active)
binds.claim("bare", { PAD1 = "GamepadBarButton8" }, false)
check("even with the cross hotbar's own buttons on the HUD", C_KeyBindings.active)
local guard = ns.StartGuard
local function guarded() return guard.frame:GetAttribute("xiv-guard") end
check("the Start guard sits on the game's radial and is on", guard.frame.parent == GamepadRadial and guard.frame.shown and guarded() == 1)
GamepadSharedUtility.InputBindingManager.bindingSetStack = { { name = "SpellbookFooter", bindings = { PADFORWARD = true } } }
binds.commit()
check("a game window that binds Start turns the guard off", guarded() == 0)
GamepadSharedUtility.InputBindingManager.bindingSetStack = {}
binds.commit()
fire("PLAYER_REGEN_DISABLED")
check("so does a fight, where Start opens the game's radial", guarded() == 0 and owner()["PADFORWARD"] == nil)
check("and the guard leaves the radial during it, so the radial stays unprotected", guard.frame.parent == UIParent and not guard.frame.shown)
fire("PLAYER_REGEN_ENABLED")
check("and after it, Start opens the main menu again with the guard back on the radial", owner()["PADFORWARD"] == "XIVForeverMenuOpen" and guarded() == 1 and guard.frame.parent == GamepadRadial and guard.frame.shown)
local baseBindingAction = GetBindingAction
GetBindingAction = function(key)
    local target = (overrides["XIVForeverMenu"] or {})[key] or owner()[key]
    return target and ("CLICK " .. target .. ":LeftButton") or ""
end
local function radialShows()
    local radial = { hidden = false }
    function radial:Hide() self.hidden = true end
    local parent = guard.frame.parent
    guard.frame.parent = radial
    local snippet = assert(loadstring("local self = ... " .. guard.frame:GetAttribute("_onshow")))
    setfenv(snippet, setmetatable({ GetGamePadState = C_GamePad.GetDeviceMappedState }, { __index = _G }))
    if parent == GamepadRadial and guard.frame.shown then
        snippet(guard.frame)
    end
    guard.frame.parent = parent
    GamepadMode.OpenRadial()
    return radial.hidden
end
check("with Start up, the radial opens as usual", not radialShows() and not menu.isOpen())
padHeld[10] = true
check("when Start opens the radial anyway, the guard hides it and opens the main menu", radialShows() and menu.isOpen())
check("and Start closes the menu the same way", radialShows() and not menu.isOpen())
check("the guard holds the cross hotbar's header", guard.frame:GetFrameRef("xiv-crossbar") == ns.Crossbar.header)
check("Select rebinds first on a binding commit, so the cross hotbar and then the menu bind after it",
    ns.Binds.listeners[1] == ns.Keybinds.selectKeys and #ns.Binds.listeners > 2)
ns.Crossbar.header:SetAttribute("xiv-layer-on", 1)
check("with L1 + R1 held, Start's radial stays and the menu stays shut", not radialShows() and not menu.isOpen())
ns.Crossbar.header:SetAttribute("xiv-layer-on", nil)
now = now + 0.2
menu.driver.scripts.OnUpdate(menu.driver, 0.2)
fire("PLAYER_REGEN_DISABLED")
check("in a fight the radial stays", not radialShows() and not menu.isOpen())
fire("PLAYER_REGEN_ENABLED")
padHeld[10] = nil
GetBindingAction = baseBindingAction

local function key(action, down)
    local button = _G["XIVForeverMenuKey_" .. action]
    button.scripts.OnClick(button, "LeftButton", down)
end
local function tap(action) key(action, true) key(action, false) end
local function mbind() return overrides["XIVForeverMenu"] or {} end
local function selected() local rows = menu.rows() return rows[menu.state.selected].entry end
local function onTab(key) return schema.TABS[menu.state.tab].key == key end
local function tick(seconds) now = now + seconds menu.driver.scripts.OnUpdate(menu.driver, seconds) end
local function footer(label)
    for _, slot in ipairs(view.footerLeft) do
        if slot.label.shown and slot.label.text == label then return slot end
    end
    return nil
end

local function homeItems()
    local labels = {}
    for _, item in ipairs(view.homeItems) do
        if item.shown then labels[#labels + 1] = item.label.text end
    end
    return table.concat(labels, ",")
end

local function homeLabel()
    local item = menu.homeItems(menu.state.category)[menu.state.item]
    return item.menu or item.label or ns.Menu.GROUPS[item.settings].label
end

_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
check("the open button opens the main menu on Character", menu.isOpen() and menu.state.mode == "home" and menu.state.category == 1 and homeLabel() == "Character" and _G.XIVForeverMenu.shown)
check("the menu takes the pad and keyboard", mbind()["PADDUP"] == "XIVForeverMenuKey_up" and mbind()["CTRL-SHIFT-PADDDOWN"] == "XIVForeverMenuKey_down" and mbind()["ESCAPE"] == "XIVForeverMenuKey_back" and mbind()["PADBACK"] == "XIVForeverMenuKey_try")
check("the main menu shows, the settings page doesn't", view.home.shown and not view.page.shown and view.homeShade.shown)
check("FFXIV's seven categories, Character raised in gold", view.pills[1].label.text == "Character" and view.pills[7].label.text == "System" and view.pills[1].gold.left.shown and view.pills[2].blue.left.shown)
check("Character lists the game's panels, with Character in the middle as in FFXIV", homeItems() == "Stance,Sit,Spellbook,Talents,Currency,Character,Bags,Reputation,PvP,Collections,Toggle PvP")
check("the help line describes the selected entry", view.homeHelp.text:find("equipped gear") ~= nil)
check("the footer offers Use and Close", footer("Use") ~= nil and footer("Close") ~= nil and footer("Back") == nil)
local doer = _G.XIVForeverMenuDo
check("A on Character clicks the game's own Character button through a secure button", mbind()["PAD1"] == "XIVForeverMenuDo" and mbind()["ENTER"] == "XIVForeverMenuDo" and doer.attrs.type1 == "click" and doer.attrs.clickbutton == micro.CharacterMicroButton)
check("the menu's own code never clicks it", micro.CharacterMicroButton.clicks == 0)
check("the secure button lies over Character's entry, so a left click on it opens Character", doer.allPoints == view.homeItems[menu.state.item]
    and doer:GetFrameLevel() == view.homeItems[menu.state.item]:GetFrameLevel() + 1)
bumps = 0
cursors = 0
tap("left")
check("left from the first category wraps around to System", menu.state.category == 7 and bumps == 0 and cursors == 1)
tap("right")
check("and right from the last wraps back to Character, on the same entry", menu.state.category == 1 and homeLabel() == "Character")
cursors = 0
tap("up") tap("up")
check("up twice selects Talents", homeLabel() == "Talents")
check("each move ticks the cursor sound", cursors == 2)
check("while Talents' button is disabled, A stays the menu's", mbind()["PAD1"] == "XIVForeverMenuKey_activate")
tap("activate")
check("and does nothing", menu.isOpen() and micro.TalentMicroButton.clicks == 0)
tap("down")
check("Currency puts A on the game's own Currency binding", mbind()["PAD1"] == "TOGGLECURRENCY" and doer.attrs.type1 == nil)
check("and the secure button leaves the list, since no click can open the Currency tab without taint", doer.allPoints == nil)
ToggleCharacter("TokenFrame")
check("the menu closes once the game opens the tab", not menu.isOpen())
tick(0.2)
_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
check("it reopens where it was", menu.state.category == 1 and homeLabel() == "Currency")
tap("up") tap("up") tap("up")
check("Sit puts A on the game's own Sit/Stand binding, so it stands you up too", homeLabel() == "Sit" and mbind()["PAD1"] == "SITORSTAND"
    and mbind()["SHIFT-PAD1"] == "SITORSTAND" and mbind()["ENTER"] == "SITORSTAND")
check("a mouse click on Sit sits you down through the secure button, which lies over its entry", doer.attrs.type1 == "macro"
    and doer.attrs.macrotext == "/sit" and doer.allPoints == view.homeItems[menu.state.item])
SitStandOrDescendStart()
check("sitting closes the menu", sits == 1 and not menu.isOpen())
tick(0.2)
_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
tap("down")
SitStandOrDescendStart()
check("sitting some other way leaves the menu open on another entry", sits == 2 and menu.isOpen() and homeLabel() == "Spellbook")
tap("up") tap("up")
check("Stance has nothing to open, so the menu runs it itself", homeLabel() == "Stance" and mbind()["PAD1"] == "XIVForeverMenuKey_activate")
tap("up")
check("up from the first entry wraps around to the last", homeLabel() == "Toggle PvP")
tap("down")
check("and down from the last wraps back to the first", homeLabel() == "Stance")
tap("activate")
check("it sheathes and closes the menu", sheathes == 1 and not menu.isOpen())
tick(0.2)
_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
for _ = 1, 6 do tap("down") end
check("Bags clicks the game's backpack button", homeLabel() == "Bags" and doer.attrs.clickbutton == MainMenuBarBackpackButton)
tap("left") tap("right")
check("wrapping out of Character and back keeps Bags", menu.state.category == 1 and homeLabel() == "Bags")
tap("right")
check("Duty starts on the Quest Log", homeLabel() == "Quest Log" and homeItems() == "Quest Log,Group Finder,Adventure Guide,Calendar")
tap("right") tap("right")
check("Travel starts on the Map", homeLabel() == "Map" and homeItems() == "Map,Hearthstone")
check("the Map clicks the minimap's zone button", doer.attrs.type1 == "click" and doer.attrs.clickbutton == MinimapCluster.ZoneTextButton)
tap("down")
check("Hearthstone uses the item through a secure button", mbind()["PAD1"] == "XIVForeverMenuDo" and _G.XIVForeverMenuDo.attrs.type1 == "item" and _G.XIVForeverMenuDo.attrs.item == "item:6948")
tap("up")
check("moving back to the Map sets the secure button up for it again", mbind()["PAD1"] == "XIVForeverMenuDo" and doer.attrs.type1 == "click" and doer.attrs.item == nil)
tap("right")
check("Party starts on Party Members, opening it through the game's own binding or a click", homeLabel() == "Party Members" and mbind()["PAD1"] == "TOGGLERAIDTAB"
    and doer.attrs.macrotext == "/raidinfo")
ToggleRaidFrame()
check("the menu closes once the game opens the page", raidToggles == 1 and not menu.isOpen())
tick(0.2)
_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
tap("down")
check("Ready Check is greyed out of a group, and A stays the menu's", homeLabel() == "Ready Check" and mbind()["PAD1"] == "XIVForeverMenuKey_activate")
tap("up") tap("down")
inGroup = true
leader = true
tap("up") tap("down")
check("as group leader, A runs /readycheck through the secure button", mbind()["PAD1"] == "XIVForeverMenuDo" and _G.XIVForeverMenuDo.attrs.type1 == "macro" and _G.XIVForeverMenuDo.attrs.macrotext == "/readycheck")
_G.XIVForeverMenuDo.scripts.PostClick(_G.XIVForeverMenuDo, "RightButton", true)
_G.XIVForeverMenuDo.scripts.PostClick(_G.XIVForeverMenuDo, "RightButton", false)
check("a right click on the secure button goes back, as on any other entry", not menu.isOpen())
tick(0.2)
_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
check("it reopens on Ready Check", homeLabel() == "Ready Check" and _G.XIVForeverMenuDo.attrs.macrotext == "/readycheck")
_G.XIVForeverMenuDo.scripts.PostClick(_G.XIVForeverMenuDo, "LeftButton", true)
check("and the menu closes after it", not menu.isOpen())
inGroup = false
leader = false
tick(0.2)
_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
tap("right") tap("right")
check("System starts on XIV Forever Settings", menu.state.category == 7 and homeLabel() == "XIV Forever Settings"
    and view.homeHelp.text:find("hotbars") ~= nil)
check("XIV Forever has three entries in System: its settings, Keybind, then HUD Layout", homeItems():find("XIV Forever Settings,Keybind,HUD Layout,Edit Mode") ~= nil)
local function homeRow(label)
    for _, item in ipairs(view.homeItems) do
        if item.shown and item.label.text == label then return item end
    end
    return nil
end
check("XIV Forever's own entries carry the Aetheryte mark, the game's don't", homeRow("XIV Forever Settings").mark.shown
    and homeRow("HUD Layout").mark.shown and homeRow("XIV Forever Settings").markGlow.shown and not homeRow("Edit Mode").mark.shown)
local mark = homeRow("XIV Forever Settings").mark
local resting = mark.points.CENTER[4]
tick(1)
check("the mark bobs beside its label", mark.points.CENTER[2] == "RIGHT" and mark.points.CENTER[3] == view.MARK.gap
    and mark.points.CENTER[4] ~= resting and math.abs(mark.points.CENTER[4]) <= view.MARK.bob)
check("the footer says A opens it", footer("Open") ~= nil)
local function section()
    return menu.groupOf(schema.TABS[menu.state.tab].key).label
end
tap("activate")
check("A opens the settings window on its first section, with the column in focus", menu.state.mode == "window"
    and menu.state.area == "column" and view.page.shown and not view.home.shown and section() == "Control Settings")
check("the window shows its title and a tile for each of the eight sections, the current one glowing",
    view.windowTitle.text == "XIV Forever Settings" and view.tiles[8].shown and view.tiles[1].tile.glow.shown
    and not view.tiles[2].tile.glow.shown)
check("the section's name floats over its tile", view.columnLabel.shown and view.columnLabel.text == "Control Settings")
check("the hand points at the tile, with no row lit", view.cursor.shown and not view.highlight.shown)
check("the help line describes the tab", view.help.text == schema.TABS[menu.state.tab].help)
check("the hint bar offers Section, Open and Back, with Apply grey until something changes", footer("Section") ~= nil
    and footer("Open") ~= nil and footer("Back") ~= nil and footer("Apply").label.alpha == 0.35)
check("help in paragraphs keeps the first on the help line and sends the rest to the side panel",
    view.renderHelp("Short.\n\nA note.\n\nAnother.") == "A note.\n\nAnother." and view.help.text == "Short.")
check("one paragraph that fits stays on the help line alone", view.renderHelp("Short.") == nil and view.help.text == "Short.")
local tooLong = string.rep("Far too long for the help line. ", 60)
check("help too long for the help line moves to the side panel whole",
    view.renderHelp(tooLong .. "\n\nA note.") == tooLong .. "\n\nA note." and view.help.text == "")
local detailHeight = view.detailText.GetStringHeight
local stageFrame = CreateFrame("Frame")
local function staged() return stageFrame, 1 end
local function detailWith(height, sample)
    view.detailText.GetStringHeight = function(self) return height(self.size) end
    view.renderDetail({ title = "Fit", text = "Fit", values = {}, sample = sample })
    view.detailText.GetStringHeight = detailHeight
    return view.detailSize
end
check("side panel text that fits keeps its size", detailWith(function() return 20 end) == view.DETAIL_SIZE)
check("side panel text too tall steps down until it fits",
    detailWith(function(size) return size > 19 and 2000 or 20 end) == 19)
check("and stops at the smallest size", detailWith(function() return 2000 end) == view.DETAIL_MIN)
local reachesPreview = function(size) return size > 19 and view.detailEndStaged or 20 end
check("text that would reach the Preview steps down while one shows, and keeps its size without one",
    detailWith(reachesPreview, staged) == 19 and detailWith(reachesPreview) == view.DETAIL_SIZE)
local function choicesWith(bodyHeight)
    local lines = view.detailValues
    local bodyHeights = {}
    for index, line in ipairs(lines) do
        bodyHeights[index] = line.body.GetStringHeight
        line.body.GetStringHeight = function() return bodyHeight end
    end
    view.renderDetail({ title = "Fit", values = {
        { label = "One", text = "First." },
        { label = "Two", text = "Second.", current = true },
        { label = "Three", text = "Third." },
    } })
    for index, line in ipairs(lines) do
        line.body.GetStringHeight = bodyHeights[index]
    end
    return view.detailSize, lines[1].body:IsShown(), lines[2].body:IsShown(), lines[3].body:IsShown()
end
local size, first, second, third = choicesWith(100)
check("choices that fit each keep their description", size == view.DETAIL_SIZE and first and second and third)
size, first, second, third = choicesWith(300)
check("choices too tall even at the smallest size describe only the chosen one, at full size",
    size == view.DETAIL_SIZE and not first and second and not third)
cursors = 0
tap("down") tap("down") tap("down")
check("down moves through the sections, showing each one's page at once", section() == "Hotbar Settings"
    and onTab("display") and menu.state.area == "column" and view.columnLabel.text == "Hotbar Settings" and cursors == 3)
for _ = 1, 5 do tap("down") end
bumps = 0
tap("down")
check("the column ends at HUD Layout and goes no further", section() == "HUD Layout" and bumps == 1)
for _ = 1, 5 do tap("up") end
tap("activate")
check("A moves into Hotbar Settings on Display, the original's first tab", menu.state.area == "page" and onTab("display")
    and selected().key == "xhbCooldownText" and view.highlight.shown and not view.columnLabel.shown)
tap("nextTab")
check("R1 goes to Cross, on its first setting", onTab("crossbar") and selected().key == "crossbar")
check("and the side panel previews the cross hotbar with a side held", view.stage.shown and crossbarSample.shown
    and crossbarSampled == "held")
check("the hand cursor is shown", view.cursor.shown)
check("the hand pokes like FFXIV's: out in 0.07 s, back over 0.31 s, then a rest, every 0.633 s",
    view.poke(0) == 0 and math.abs(view.poke(0.035) - 0.5) < 1e-9 and math.abs(view.poke(0.07) - 1) < 1e-9
    and math.abs(view.poke(0.07 + 0.313 / 2) - 0.5) < 1e-9 and view.poke(0.5) == 0
    and math.abs(view.poke(0.633 + 0.035) - 0.5) < 1e-9)
local function cursorX()
    return view.cursor.points.RIGHT[3]
end
now = math.floor(now / 0.633) * 0.633 + 0.633 + 0.07
tick(0)
local touching = cursorX()
now = now + 0.4
tick(0)
check("it rests 9% of its width back from the row and touches it at the poke's peak",
    math.abs(touching - cursorX() - view.POKE.reach * view.CURSOR_W) < 1e-6)
check("the footer names what A does", footer("Turn off") ~= nil)
check("a toggle has no left and right hint, since only A flips it", footer("Change") == nil)
bumps = 0
tap("right")
check("right leaves a toggle as it is", ns.setting("crossbar") == true and bumps == 1)
cursors = 0
tap("nextSection") tap("nextSection") tap("nextSection")
check("R2 reaches Controls, past the section headers", selected().key == "xhbActivation")
check("which has no preview", not view.stage.shown)
check("jumping a section ticks the cursor sound", cursors == 3)
check("the footer says A picks the next value, with Reset grey at the default", footer("Next") ~= nil
    and footer("Reset").label.alpha == 0.35)
cursors = 0
tap("right")
check("right changes Trigger mode to Toggle", XIVForeverDB.xhbActivation == "toggle")
check("and ticks the cursor sound", cursors == 1)
check("the cross hotbar picks it up", _G.XIVForeverCrossbar.attrs["xiv-activation"] == "toggle")
local row = nil
for _, r in ipairs(view.rows) do if r.label.shown and r.label.text == "Controls" then row = r end end
check("the row says what it was", row and row.was.shown and row.was.text == "was Hold")
check("and shows the changed dot", row.dot.shown)
check("the detail panel explains it", view.detailTitle.text == "Controls" and view.detailNote.text:find("You changed this from Hold. Choose Apply to keep it") ~= nil)
check("with its name at the top and no trail of where it lives", view.detailPath == nil and view.detailTitle.points.TOPLEFT[4] == -view.DETAIL_TITLE_Y)
check("with a change made, Apply lights up", footer("Apply").label.alpha ~= 0.35)
tap("left") tap("left")
check("left twice wraps to Mixed", XIVForeverDB.xhbActivation == "mixed")
tap("reset")
check("reset puts back the default", ns.setting("xhbActivation") == "hold")
check("which is where it started, so Apply is grey again", footer("Apply").label.alpha == 0.35)
bumps = 0
tap("reset")
check("reset with nothing to reset plays the blocked sound", bumps == 1)

cursors = 0
for _ = 1, 5 do tap("down") end
check("WXHB input timer is a range", selected().key == "xhbTapTicks")
check("every row moved ticks the cursor sound", cursors == 5)
key("right", true)
tick(0.4)
tick(0.1)
key("right", false)
check("holding right repeats", XIVForeverDB.xhbTapTicks == 5)
tick(1)
check("letting go stops it", XIVForeverDB.xhbTapTicks == 5)
cursors = 0
bumps = 0
tap("right")
check("a range stops at its end", XIVForeverDB.xhbTapTicks == 5)
check("with the blocked sound in place of the cursor sound", cursors == 0 and bumps == 1)
key("right", true)
tick(0.4)
tick(0.1)
tick(0.1)
key("right", false)
check("holding a direction at the end plays it once", bumps == 2)

tap("nextSection")
check("R2 jumps to the next section", selected().key == "xhbSetChange")
tap("prevSection")
check("L2 jumps back a section", selected().section == "W Cross Hotbar Display Settings")
tap("prevSection")
check("and again, to Display Type", selected().key == "xhbDisplayType")
tap("prevSection")
check("and back to Controls", selected().key == "xhbActivation")
local function shownRow(label)
    for _, r in ipairs(view.rows) do if r.label.shown and r.label.text == label then return r end end
    return nil
end
for _, item in ipairs(schema.byKey.xhbActivation.values) do item.kept = item.label item.label = "A value far too long for any field" end
menu.render()
local fitted = shownRow("Controls").control.value
check("a value too long for its field steps its text down, to the smallest size at most", fitted.size == view.VALUE_MIN)
for _, item in ipairs(schema.byKey.xhbActivation.values) do item.label = "A region with a name far too long: Camp" end
menu.render()
check("a place too long for its field leaves its region off", fitted.text == "Camp" and fitted.size == view.VALUE_SIZE)
for _, item in ipairs(schema.byKey.xhbActivation.values) do item.label = item.kept item.kept = nil end
menu.render()
check("and a value that fits keeps the usual size", fitted.size == view.VALUE_SIZE)

tap("nextTab")
check("R1 goes to the Custom tab, with FFXIV's switch sound", onTab("custom") and selected().key == "xhbLR"
    and switches > 0)
tap("down")
check("the L2 then R2 bar is a route", selected().key == "xhbLRBar")
tap("activate")
check("a choice with many values opens the picker", menu.state.picker ~= nil and view.picker.shown and not view.cursor.shown)
local widestPick = 0
for _, item in ipairs(menu.state.picker.items) do widestPick = math.max(widestPick, #item.label * 9) end
check("the list is at least as wide as its field and holds its longest value", view.picker.width >= view.controlWidth
    and view.picker.width >= widestPick + view.PICK_TEXT_ROOM)
cursors = 0
tap("up") tap("up")
check("moving through the picker ticks the cursor sound", cursors == 2)
tap("activate")
check("picking from it sets the value", XIVForeverDB.xhbLRBar == "DL" and menu.state.picker == nil and not view.picker.shown and view.cursor.shown)
tap("activate") tap("down") tap("back")
check("back closes the picker without a change", XIVForeverDB.xhbLRBar == "DL" and menu.state.picker == nil)
tap("nextSection") tap("nextSection")
check("R2 reaches Set Selection", selected().key == "xhbAutoSwitch")
tap("down") tap("down")
check("the sheathed hotbars row starts on hotbar 1", selected().key == "xhbSheathedSets" and menu.state.slot == 1 and footer("Hotbar") ~= nil and footer("Untick") ~= nil)
tap("activate")
check("A unticks hotbar 1", XIVForeverDB.xhbSheathedSets == "28")
tap("right") tap("right")
check("right moves to hotbar 3", menu.state.slot == 3 and footer("Tick") ~= nil)
tap("activate")
check("A ticks it", XIVForeverDB.xhbSheathedSets == "238")
local setsRow = nil
for _, r in ipairs(view.rows) do if r.label.shown and r.label.text == "Sheathed hotbars" then setsRow = r end end
local boxes = setsRow and setsRow.control.sets
check("the row draws its eight boxes", boxes and boxes[3].on.shown and boxes[1].box.shown and not boxes[1].on.shown and boxes[8].on.shown)
for _ = 1, 9 do tap("right") end
check("the hotbar cursor stops at 8", menu.state.slot == 8)
tap("reset")
check("X puts back the default hotbars", ns.setting("xhbSheathedSets") == "128")
tap("down")
check("a new row starts on its first part again", menu.state.slot == 1)

tap("nextTab")
local combosTab = assert(loadfile((arg[0]:gsub("menu_test", "combo_editor"))))
combosTab({ ns = ns, menu = menu, schema = schema, view = view, tap = tap, check = check, selected = selected, onTab = onTab,
    footer = footer, learned = learned, bars = bars, bumps = function() return bumps end })
local queued, hotbarItems = 0, ns.OwnActions
CopyTable = CopyTable or function(source)
    local out = {}
    for key, value in pairs(source) do
        out[key] = value
    end
    return out
end
ns.OWN_ITEMS = { heal = { [858] = 200 }, food = { [117] = 21 } }
ns.OwnActions = { bagItems = function() return { [858] = true, [13452] = true, [117] = true, [2] = true } end, queue = function() queued = queued + 1 end }
tap("nextTab")
check("Items lists the buffs first", onTab("items") and selected().section == "Elixirs")
local wishRows = {}
for _, row in ipairs(menu.rows()) do
    if row.entry and row.entry.read then
        wishRows[#wishRows + 1] = row.entry
    end
end
check("then what the buttons can use from the bags", #wishRows == 3 and wishRows[1].label == "Item 117" and wishRows[2].id == "wish13452")
schema.put(wishRows[2], "never")
check("an item can be left out", ns.OwnBuffs.wish(13452) == "never" and wishRows[2].read() == "never" and queued == 1)
schema.put(wishRows[2], "auto")
check("and taken back without a trace", ns.db().itemWishes == nil and wishRows[2].read() == "auto")
local elixir = selected()
local usual = schema.get(elixir)
schema.put(elixir, not usual)
check("a buff keeps your choice", ns.db()[elixir.key] == not usual)
schema.put(elixir, usual)
check("and stores nothing when it's the role's own", ns.db()[elixir.key] == nil)
tap("nextTab")
ns.OwnActions = hotbarItems
check("R1 wraps within Hotbar Settings, back to Display", onTab("display") and selected().key == "xhbCooldownText")
check("Display holds the lock and Masque", schema.byKey.xhbLock.tab == "display" and schema.byKey.xhbMasque.tab == "display")
tap("nextTab")
check("and on to Cross, back on its row", onTab("crossbar") and selected().key == "xhbActivation")
check("the footer's B goes back", footer("Back") ~= nil)
tap("back")
check("B goes back to the column on Hotbar Settings", menu.state.mode == "window" and menu.state.area == "column"
    and section() == "Hotbar Settings" and view.columnLabel.shown and not view.highlight.shown)
for _ = 1, 3 do tap("up") end
check("Control Settings comes first", section() == "Control Settings")
tap("activate")
check("Control Settings opens on its preset", onTab("controls") and selected().key == "gamePreset")
local shownTabs = 0
for _, button in ipairs(view.tabs) do if button.shown then shownTabs = shownTabs + 1 end end
check("the tab row shows only Control Settings' tabs, as the original's sections do", shownTabs == 2
    and view.listTop == view.LIST_TOP_TABS)
local savedWrites = 0
for _, write in ipairs(cvarWrites) do
    if not write.temp then
        savedWrites = savedWrites + 1
    end
end
check("by default the XIV Forever preset changes the game's settings for this session only", ns.setting("gamePreset") == "legacy"
    and XIVForeverDB.gamePreset == nil and savedWrites == 0)
tap("nextSection") tap("nextSection")
check("R2 twice reaches the camera, which General holds as in the original", selected().key == "gameYawSpeed")
tap("nextTab")
check("R1 goes to Target", onTab("targeting") and selected().key == "gameFullAuto")
check("Target holds every auto-attack row and enemy cycling", schema.byKey.xhbAutoAttack.tab == "targeting"
    and schema.byKey.xhbAttackHold.tab == "targeting" and schema.byKey.xhbTargetCycle.tab == "targeting"
    and schema.byKey.xhbAutoAttack.needs ~= nil)
tap("nextTab")
check("R1 wraps within Control Settings", onTab("controls"))
tap("back")
for _ = 1, 5 do tap("down") end
check("Gamepad Settings follows Sound Settings, as in the original's System Configuration", section() == "Gamepad Settings")
check("with one tab it has no tab row, and its list starts higher", not view.tabs[1].shown and not view.tabs[2].shown
    and view.listTop == view.LIST_TOP_PLAIN)
tap("activate")
check("Gamepad Settings opens on its first row", onTab("gamepad") and selected().key == "mainMenu")
local function rowFor(label)
    for _, r in ipairs(view.rows) do if r.label.shown and r.label.text == label then return r end end
    return nil
end

tap("nextTab")
check("a page with one tab stays on it", onTab("gamepad"))
tap("back")
check("back on Gamepad Settings", section() == "Gamepad Settings" and menu.state.area == "column")
tap("down")
check("Keybind follows Gamepad Settings", section() == "Keybind")
tap("activate")
check("Keybind opens on Movement, on the preset", onTab("bind_movement") and selected().key == "controls")
local softIcon = newObject("Texture")
softIcon.shown = true
function softIcon:IsShown() return self.shown end
function softIcon:GetHeight() return 20 end
local soft = newObject("Frame")
soft.Icon = softIcon
local plate = newObject("Frame")
plate.UnitFrame = { SoftTargetFrame = soft }
function plate:IsForbidden() return false end
C_NamePlate.GetNamePlates = function() return { plate } end
XIVForeverDB.bind_jump = "PAD3"
tap("right")
check("the XIV preset puts every row where XIV has it and keeps your XIV Forever change for later",
    ns.setting("controls") == "xiv" and ns.Controls.value("jump") == "PAD4" and XIVForeverDB.bind_jump == nil
    and XIVForeverDB.controlsKept.xivforever.jump == "PAD3"
    and ns.Controls.value("selectTarget") == "PAD1" and ns.Controls.value("hideUI") == "PADLSHOULDER+PADBACK")
local select = _G.XIVForeverSelect
check("A acts on a target in the XIV preset: the select keys follow the row, and the driver watches the target",
    select:GetAttribute("xiv-nselect") == 1 and select:GetAttribute("xiv-select-1") == "PAD1"
    and rawget(select, "drivers").act == ns.Keybinds.ACT and owner()["PAD1"] ~= nil)
ns.Binds.claim("held-window", { PAD1 = "XIVForeverMapAct" }, false, false, false, true)
check("while a window of ours holds A, the select key leaves it alone", ns.Binds.holders.PAD1 == "held-window"
    and select:GetAttribute("xiv-nselect") == 0)
ns.Binds.release("held-window")
check("and takes it back once the window lets go", ns.Binds.holders.PAD1 == "chords" and select:GetAttribute("xiv-nselect") == 1)
ns.Binds.claim("popup-confirm", { PAD1 = "StaticPopup1Button1" }, false)
check("while Release Spirit is up, A presses it and the select key leaves it alone", owner()["PAD1"] == "StaticPopup1Button1"
    and select:GetAttribute("xiv-nselect") == 0 and select:GetAttribute("xiv-nloot") == 0)
ns.Binds.release("popup-confirm")
check("and A selects again once you've released", select:GetAttribute("xiv-nselect") == 1 and owner()["PAD1"] ~= "StaticPopup1Button1")
do
    check("A alone loots, and without the game's bar there is no button to hold", select:GetAttribute("xiv-nloot") == 1
        and select:GetAttribute("xiv-loot-1") == "PAD1" and select:GetAttribute("xiv-loot-button") == nil
        and rawget(select, "drivers").loot == ns.Keybinds.LOOT)
    local bar = GamepadMainActionBarFrame
    local interact = { GetName = function() return "GameTopBarInteract" end }
    GamepadMainActionBarFrame = { PageUnit = { actionBars = { topBar = { Right = { ActionButton1 = interact },
        GetActionButtonByIndex = function() return interact end } } } }
    XIVForeverDB.bind_interact = "PAD6"
    ns.Keybinds.selectKeys()
    check("a bound Interact loots with it, on the game's own button", select:GetAttribute("xiv-nloot") == 2
        and select:GetAttribute("xiv-loot-button") == "GameTopBarInteract" and select:GetAttribute("xiv-nselect") == 1)
    GamepadMainActionBarFrame = bar
    XIVForeverDB.bind_interact = nil
end
local crossbarOn = ns.Crossbar.enabled
ns.Crossbar.enabled = true
ns.Keybinds.selectKeys()
check("with Attack never turns off, A starts the attack on a live enemy target instead of toggling it",
    select:GetAttribute("xiv-nattack") == 1 and select:GetAttribute("xiv-attack-1") == "PAD1"
    and select:GetAttribute("xiv-attack-button") == ns.Keybinds.ATTACK_BUTTON
    and rawget(select, "drivers").attack == ns.Keybinds.ATTACK
    and _G[ns.Keybinds.ATTACK_BUTTON]:GetAttribute("macrotext") == ns.Crossbar.START_ATTACK)
XIVForeverDB.xhbAttackHold = false
ns.Keybinds.selectKeys()
check("and A interacts as before with it off", select:GetAttribute("xiv-nattack") == 0)
XIVForeverDB.interactNew = "target"
ns.Keybinds.selectKeys()
check("Target only: A on a new enemy runs the targeting macro, with the driver watching for one",
    select:GetAttribute("xiv-nattack") == 1 and select:GetAttribute("xiv-attack-1") == "PAD1"
    and select:GetAttribute("xiv-fresh-on") == 1 and select:GetAttribute("xiv-hold") == nil
    and select:GetAttribute("xiv-fresh-button") == ns.Keybinds.FRESH_BUTTON
    and rawget(select, "drivers").fresh == ns.Keybinds.FRESH
    and _G[ns.Keybinds.FRESH_BUTTON]:GetAttribute("macrotext") == ns.Keybinds.TARGET_FRESH)
local rangedItem = nil
GetInventoryItemID = function(_, slot) return slot == 18 and rangedItem or nil end
INVSLOT_RANGED = 18
Enum.ItemClass = { Weapon = 2, Armor = 4 }
local itemClasses = { [5240] = 2, [23198] = 4 }
C_Item.GetItemInfoInstant = function(id) return id, "", "", "", 0, itemClasses[id] end
XIVForeverDB.interactNew = "ranged"
ns.Keybinds.selectKeys()
check("when you'd shoot: nothing in the ranged slot leaves Interact as the game has it",
    select:GetAttribute("xiv-fresh-on") == nil and rawget(select, "drivers").fresh == ns.Keybinds.FRESH)
rangedItem = 23198
ns.Keybinds.selectKeys()
check("and so does a libram, which isn't a weapon", select:GetAttribute("xiv-fresh-on") == nil)
rangedItem = 5240
fire("PLAYER_EQUIPMENT_CHANGED", 18)
check("equipping a wand makes the first press only target", select:GetAttribute("xiv-fresh-on") == 1)
local unregistered = nil
UnregisterStateDriver = function(frame, state) unregistered = state rawget(frame, "drivers")[state] = nil end
XIVForeverDB.interactNew = nil
ns.Keybinds.selectKeys()
check("Target and attack drops the driver and the key list", unregistered == "fresh"
    and rawget(select, "drivers").fresh == nil and select:GetAttribute("xiv-fresh") == nil
    and select:GetAttribute("xiv-fresh-on") == nil and select:GetAttribute("xiv-nattack") == 0)
XIVForeverDB.xhbAttackHold = nil
ns.Crossbar.enabled = crossbarOn
ns.Keybinds.selectKeys()
check("the game's interact glyph over the thing in front gives way to A, the key that acts on it",
    softIcon.alpha == 0 and soft.xivHint.shown and soft.xivHint.texture:find("ButtonsXbox") ~= nil)
softObject = true
fire("PLAYER_SOFT_INTERACT_CHANGED")
check("a mailbox or herb in front makes A use it, since the driver can't see objects", select:GetAttribute("xiv-object") == true
    and select:GetAttribute("xiv-far") == nil and ns.Keybinds.reach:IsShown())
softReach = false
ns.Keybinds.reach.scripts.OnUpdate(ns.Keybinds.reach, 0.02)
check("one out of reach is marked, so A gives the game's own answer", select:GetAttribute("xiv-far") == true)
softReach = true
ns.Keybinds.reach.scripts.OnUpdate(ns.Keybinds.reach, 0.02)
check("and stepping up to it clears the mark", select:GetAttribute("xiv-far") == nil)
fire("PLAYER_REGEN_DISABLED")
check("but not in a fight, where the flag would go stale", select:GetAttribute("xiv-object") == nil)
fire("PLAYER_REGEN_ENABLED")
check("and it comes back after", select:GetAttribute("xiv-object") == true)
softObject = false
fire("PLAYER_SOFT_INTERACT_CHANGED")
check("and goes when the object does", select:GetAttribute("xiv-object") == nil and not ns.Keybinds.reach:IsShown())
do
    local flag, saved = nil, true
    C_AutoLoot = { SetUseAutoLootToggle = function(on) flag = on end }
    C_CVar.GetCVarBool = function(name) return name == "autoLootDefault" and saved end
    fire("CVAR_UPDATE", "autoLootDefault", "1")
    check("A loots by the game's Auto Loot setting", flag == true)
    saved = false
    fire("CVAR_UPDATE", "autoSelfCast", "1")
    check("which other settings leave alone", flag == true)
    fire("CVAR_UPDATE", "autoLootDefault", "0")
    check("and follows it when it changes", flag == false)
    saved = true
    fire("LOOT_CLOSED")
    check("a closing loot window puts it back after the bags turned it off", flag == true)
end
XIVForeverDB.buttonHints = "native"
ns.Keybinds.hints()
check("Auto (Native) leaves the game's own icon", softIcon.alpha == 1 and not soft.xivHint.shown)
XIVForeverDB.buttonHints = "shapes"
ns.Keybinds.hints()
check("Shapes draws shapes whatever the pad says", softIcon.alpha == 0 and soft.xivHint.texture:find("ButtonsPS") ~= nil)
XIVForeverDB.buttonHints = nil
ns.Keybinds.hints()
XIVForeverDB.bind_map = "PAD3|F7"
tap("left")
check("and the game's glyph comes back when nothing selects", softIcon.alpha == 1 and not soft.xivHint.shown)
check("and XIV Forever puts today's controls back with your change, keeping the XIV one",
    ns.setting("controls") == "xivforever" and ns.Controls.value("jump") == "PAD3"
    and ns.Controls.value("zoom") == "PADLSHOULDER+PADRSHOULDER+PADRSTICKVERTICAL"
    and XIVForeverDB.bind_map == nil and XIVForeverDB.controlsKept.xiv.map == "PAD3|F7" and XIVForeverDB.controlsKept.xivforever == nil)
check("A's select keys go with it", select:GetAttribute("xiv-nselect") == 0)
tap("down")
check("Reset to Preset follows the preset", selected().id == "controlsReset")
tap("activate")
check("and asks first, with No chosen", menu.state.ask ~= nil and menu.state.ask.focus == 2)
tap("activate")
check("No leaves your rows as they were", menu.state.ask == nil and ns.Controls.value("jump") == "PAD3")
tap("down")
check("Auto-run follows it", selected().key == "bind_autoRun")
padConfigs = 0
check("the footer offers to set and clear a cell, and move between the two", footer("Set button") ~= nil and footer("Clear") ~= nil
    and footer("Slot") ~= nil)
local catcher = _G.XIVForeverMenuCatcher
local function chordPress(...)
    local buttons = { ... }
    for _, button in ipairs(buttons) do catcher.scripts.OnGamePadButtonDown(catcher, button) end
    catcher.scripts.OnGamePadButtonUp(catcher, buttons[#buttons])
end
local function letGo(...)
    for _, button in ipairs({ ... }) do catcher.scripts.OnGamePadButtonUp(catcher, button) end
end
local function layerTarget(button)
    local header = ns.Crossbar.header
    for n = 1, header:GetAttribute("xiv-nlayer") or 0 do
        if header:GetAttribute("xiv-layer-key-" .. n) == button then
            return header:GetAttribute("xiv-layer-cmd-" .. n) or header:GetAttribute("xiv-layer-click-" .. n)
        end
    end
    return nil
end
tap("activate")
check("A waits for buttons", menu.state.capture ~= nil and catcher.shown and next(mbind()) == nil)
bumps = 0
chordPress("PADLTRIGGER", "PAD1")
check("a cross hotbar slot under a trigger is refused, and the wait goes on", bumps == 1 and menu.state.capture ~= nil)
letGo("PADLTRIGGER")
chordPress("PAD1", "PAD2")
check("so is a chord on a button that can't be held", bumps == 2 and menu.state.capture ~= nil)
letGo("PAD1")
chordPress("PADLSHOULDER", "PADRSHOULDER", "PAD1")
check("L1 + R1 + A, set as A is let go, takes the chord from Spellbook", XIVForeverDB.bind_autoRun == "PADLSHOULDER+PADRSHOULDER+PAD1"
    and XIVForeverDB.bind_spellbook == "" and menu.state.capture == nil and not catcher.shown)
letGo("PADLSHOULDER", "PADRSHOULDER")
check("letting go of the held buttons afterwards changes nothing", XIVForeverDB.bind_autoRun == "PADLSHOULDER+PADRSHOULDER+PAD1")
check("the menu keys come back", mbind()["PADDUP"] == "XIVForeverMenuKey_up")
check("and the L1 + R1 layer uses it at once", layerTarget("PAD1") == "TOGGLEAUTORUN" and layerTarget("PADLSTICK") == nil)
tap("right")
tap("activate")
catcher.scripts.OnKeyDown(catcher, "F9")
check("a key goes in the second cell", XIVForeverDB.bind_autoRun == "PADLSHOULDER+PADRSHOULDER+PAD1|F9" and owner()["F9"] == "TOGGLEAUTORUN")
tap("activate")
catcher.scripts.OnKeyDown(catcher, "ESCAPE")
check("Escape stops the wait and changes nothing", menu.state.capture == nil and XIVForeverDB.bind_autoRun == "PADLSHOULDER+PADRSHOULDER+PAD1|F9")
tap("activate")
tick(7)
check("the wait times out", menu.state.capture == nil and mbind()["PADDUP"] == "XIVForeverMenuKey_up")
tap("reset")
check("X clears the selected cell", XIVForeverDB.bind_autoRun == "PADLSHOULDER+PADRSHOULDER+PAD1" and owner()["F9"] == nil)
bumps = 0
tap("reset")
check("and an empty cell has nothing to clear", bumps == 1)
tap("activate")
catcher.scripts.OnGamePadButtonDown(catcher, "PADLSTICKUP")
catcher.scripts.OnGamePadButtonUp(catcher, "PADLSTICKUP")
check("moving with the left stick while it waits changes nothing", menu.state.capture ~= nil
    and XIVForeverDB.bind_autoRun == "PADLSHOULDER+PADRSHOULDER+PAD1")
chordPress("PADLSHOULDER")
check("L1 alone puts Auto-run on L1 while moving, so L1 isn't claimed outright",
    XIVForeverDB.bind_autoRun == "PADLSHOULDER+PADRSHOULDER+PAD1|PADLSHOULDER" and owner()["PADLSHOULDER"] == nil and ns.AutoRun.on
    and (overrides["XIVForeverAutoRun"] or {})["PADLSTICKRIGHT"] ~= nil and padConfigs == 1)
tap("reset")
check("and clearing it gives the stick back", XIVForeverDB.bind_autoRun == "PADLSHOULDER+PADRSHOULDER+PAD1" and not ns.AutoRun.on
    and next(overrides["XIVForeverAutoRun"] or {}) == nil and padConfigs == 2)
tap("left")
for _ = 1, 7 do tap("down") end
check("Zoom Camera is on Movement", selected().key == "bind_zoom")
tap("activate")
chordPress("PADLSHOULDER", "PADRSHOULDER", "PADRSTICKUP")
check("zoom takes L1 + R1 and a push of the right stick, which is its preset, so nothing is saved",
    ns.Controls.value("zoom") == "PADLSHOULDER+PADRSHOULDER+PADRSTICKVERTICAL" and XIVForeverDB.bind_zoom == nil and menu.state.capture == nil)
letGo("PADLSHOULDER", "PADRSHOULDER")
tap("activate")
bumps = 0
chordPress("PADRSTICKUP")
check("but not the stick alone", bumps == 1 and menu.state.capture ~= nil)
tick(7)
for _ = 1, 4 do tap("nextTab") end
check("Hotbar is the last tab, on Highlight Left Hotbar", onTab("bind_hotbar") and selected().key == "bind_xhbLeft")
tap("activate")
chordPress("PADLSHOULDER")
check("LB becomes Highlight Left Hotbar, and the alliance list hold swaps to LT", XIVForeverDB.bind_xhbLeft == "PADLSHOULDER"
    and ns.Pad.LEFT_TRIGGER == "PADLSHOULDER" and XIVForeverDB.bind_navMod == "PADLTRIGGER")
check("the modifier the cross hotbar listens for moves with it", cvarValues.GamePadEmulateShift == "PADLSHOULDER")
for _, action in ipairs(ns.Actions.LIST) do XIVForeverDB["bind_" .. action.key] = nil end
ns.Pad.apply()
check("putting the rows back puts the trigger back", ns.Pad.LEFT_TRIGGER == "PADLTRIGGER" and cvarValues.GamePadEmulateShift == "PADLTRIGGER"
    and layerTarget("PADLSTICK") == "TOGGLEAUTORUN")
tap("back")
for _ = 1, 5 do tap("up") end
tap("activate")
check("UI Settings opens on General, with Appearance first", onTab("appearance") and selected().key == "textFont")
check("Appearance previews the target bar in the side panel", view.stage.shown and targetSampled == view.stage
    and targetSample.shown and view.stage.caption.text == "Preview")
XIVForeverDB.classIcons = "custom"
tap("nextSection")
local uiSize = schema.byKey.uiSize
check("Default UI Size follows Appearance, 60 to 140% in 5% steps", selected().key == "uiSize" and uiSize.min == 60
    and uiSize.max == 140 and uiSize.step == 5)
schema.set(schema.byKey.partyScale, 150)
schema.put(schema.byKey.targetY, -100)
for _ = 1, 4 do tap("right") end
check("changing it leaves every element as it was", ns.setting("uiSize") == 120 and ns.setting("partyScale") == 150
    and ns.setting("targetScale") == 100)
tap("down")
local applyAll = selected()
check("Apply All follows it", applyAll.id == "uiSizeAll" and applyAll.button == "Apply All")
tap("activate")
check("and asks first, with No chosen", menu.state.ask ~= nil and menu.state.ask.focus == 2
    and view.ask.text.text == applyAll.ask)
tap("activate")
check("No leaves the sizes alone", menu.state.ask == nil and ns.setting("partyScale") == 150 and ns.setting("dutyScale") == 100)
tap("activate") tap("left") tap("activate")
local allSized = true
for _, key in ipairs(schema.SIZES) do
    if key ~= "restedSize" and ns.setting(key) ~= 120 then allSized = false end
end
check("Yes sets every element to it, the ones you resized included", menu.state.ask == nil and allSized
    and ns.setting("partyScale") == 120 and ns.setting("talkScale") == 120 and ns.setting("bannerZoneSize") == 120)
check("and counts as applied at once, with the Default Size, while other changes still wait for Apply",
    menu.state.session and menu.state.before.partyScale == 120 and menu.state.before.uiSize == 120
    and XIVForeverDB.xhbTapTicks == 5 and menu.state.before.xhbTapTicks ~= 5)
check("and moves each element from its anchor by the same share, so the party list stays clear of the guide",
    ns.setting("partyY") == -360 and ns.setting("guideY") == -12 and ns.setting("xhbY") == 108
    and ns.setting("expY") == 48.5 * 120 / 100 and ns.setting("bannerY") == 36 and ns.setting("partyX") == 24 * 120 / 100)
check("an element you moved moves by the same share", ns.setting("targetY") == schema.clamp(schema.byKey.targetY, -120))
check("the text box rises from the screen's bottom by the same share", ns.setting("talkY") == 27 * 120 / 100)
check("and the moved places count as applied with it", menu.state.before.partyY == -360 and menu.state.before.guideY == -12)
check("Default on a place follows the Default Size, and the places Apply All set aren't marked changed",
    schema.default(schema.byKey.partyY) == -360 and schema.default(schema.byKey.expY) == 48.5 * 120 / 100)
check("the moon on the EXP bar keeps the bar's size, and nameplates, damage numbers and text keep theirs",
    ns.setting("restedSize") == 100 and ns.setting("plateScale") == 100 and ns.setting("damageSize") == 100
    and ns.setting("textScale") == 100)
schema.set(uiSize, 110)
XIVForeverDB.expBar = "off"
local bannersBefore = #bannerPreviews
applyAll.run()
check("a moon on its own takes the size, and so does the cross hotbar", ns.setting("restedSize") == 110
    and ns.setting("dutyScale") == 110 and ns.setting("xhbScale") == 110)
check("and places move from the last size to the new one", ns.setting("partyY") == -330 and ns.setting("restedX") == 275
    and ns.setting("targetY") == schema.clamp(schema.byKey.targetY, -110))
check("banners, the zone title and the countdown take theirs quietly, sized as they next show",
    ns.setting("bannerSize") == 110 and ns.setting("countdownSize") == 110 and #bannerPreviews == bannersBefore)
XIVForeverDB.expBar = nil
schema.set(uiSize, 100)
tap("activate") tap("left") tap("activate")
check("Apply All at 100% puts every place back, and keeps the one you moved", XIVForeverDB.partyY == nil
    and XIVForeverDB.guideY == nil and XIVForeverDB.expY == nil and XIVForeverDB.restedX == nil
    and XIVForeverDB.talkY == nil and ns.setting("targetY") == -100)
schema.put(schema.byKey.targetY, -96)
check("Apply All at 100% puts every element back", XIVForeverDB.partyScale == nil and XIVForeverDB.restedSize == nil
    and XIVForeverDB.xhbScale == nil and XIVForeverDB.uiSize == nil and menu.state.before.partyScale == 100
    and menu.state.before.restedSize == 100 and menu.state.before.uiSize == 100)
tap("nextSection")
check("Class icons follows Default UI Size", selected().key == "classIcons")
tap("down")
check("Party list follows it", selected().key == "partyPortrait")
tap("down")
check("then Nameplates", selected().key == "platePortrait")
tap("down")
check("then 3D portrait background, off until the party list shows 3D portraits", selected().key == "portraitBack"
    and schema.byKey.portraitBack.needs() == "Set Party list to 3D portrait to use this setting.")
tap("down")
check("a class row shows its icon beside the value", selected().key == "classIconWARRIOR"
    and shownRow("Warrior").control.icon.shown and shownRow("Warrior").control.icon.texture == ns.JobIcons.ATLAS)
tap("activate")
local iconRows = 0
for _, row in ipairs(view.picker.rows) do
    if row.shown and row.icon.shown and row.icon.texture ~= nil then iconRows = iconRows + 1 end
end
check("its picker shows every icon beside its name", menu.state.picker ~= nil and menu.state.picker.items[1].icon ~= nil
    and iconRows == view.PICK_VISIBLE and #menu.state.picker.items == #ns.JobIcons.CHOICES)
tap("back")
check("back leaves the class's icon alone", menu.state.picker == nil and XIVForeverDB.classIconWARRIOR == nil)
XIVForeverDB.classIcons = nil
tap("prevSection")
check("and L2 goes back to Default UI Size", selected().key == "uiSize")
tap("prevSection")
check("then Appearance", selected().key == "textFont")
local function shownTabCount()
    local count = 0
    for _, button in ipairs(view.tabs) do if button.shown then count = count + 1 end end
    return count
end
check("its tab row shows UI Settings' nine tabs", shownTabCount() == 9)
local function tabsHoldLabels()
    local padding = view.TAB_EDGE_LEFT + view.TAB_EDGE_RIGHT + 2 * view.TAB_PAD
    for _, button in ipairs(view.tabs) do
        if button.shown and button.width < button.label:GetStringWidth() + padding - 0.01 then
            return false
        end
    end
    return true
end
check("every tab holds its label with room on both sides", tabsHoldLabels())
view.renderTabs({ { label = "General", index = 1 }, { label = "A label far too long for the usual tab", index = 2 } }, 1)
check("a long label widens its own tab and leaves the other at the usual width", view.tabs[1].width == view.TAB_W
    and view.tabs[2].width > view.TAB_W and tabsHoldLabels())
local crowded = {}
for index = 1, 8 do crowded[index] = { label = "Ten chars!", index = index } end
view.renderTabs(crowded, 1)
local tabsLeft = view.listLeft + view.TABS_INSET
local lastTab = view.tabs[8]
check("eight tabs narrow to fit the row and still hold their labels", view.tabs[1].width < view.TAB_W and tabsHoldLabels()
    and lastTab.points.TOPLEFT[3] + lastTab.width <= view.PANEL_RIGHT - view.TAB_END + 0.01)
for index = 1, 8 do crowded[index] = { label = "A label far too long for any row of eight", index = index } end
view.renderTabs(crowded, 1)
check("labels too long for the row shrink their text, down to the smallest size", view.tabs[1].size == view.TAB_MIN_SIZE)
menu.render()
check("and the section's own tabs go back to the usual size", view.tabs[1].size == view.TAB_SIZE and shownTabCount() == 9
    and tabsHoldLabels())
tap("nextTab")
check("R1 goes to the HP & EXP page, which previews the HP and MP bar", onTab("params")
    and selected().key == "paramBar" and view.stage.shown and paramSample.shown and not targetSample.shown)
tap("nextSection")
check("and its EXP bar section the EXP bar", selected().key == "expBar" and expSample.shown and not paramSample.shown)
tap("nextTab")
check("R1 goes to the Target page", onTab("target") and selected().key == "targetBar")
check("the Target page previews the target and focus bars", view.stage.shown and targetSample.shown)
tap("nextTab") tap("nextTab")
check("the Status page shows a live preview in the side panel", onTab("status") and selected().key == "statusInfo"
    and view.stage.shown and view.stage.caption.shown and sampled == view.stage and stageSample.shown
    and view.stage.caption.text == "Preview  2X" and not targetSample.shown)
tap("prevTab")
check("the Party List page swaps in its own preview", onTab("party") and view.stage.shown and partySample.shown
    and not stageSample.shown and view.stage.caption.text == "Preview")
tap("nextTab") tap("nextTab")
check("the Combat page previews the damage numbers", onTab("combat") and selected().key == "damageNumbers"
    and view.stage.shown and damageSample.shown and not partySample.shown)
tap("nextSection")
check("and its Cast bar section the cast bar", selected().key == "castBar" and castSample.shown and not damageSample.shown)
tap("nextTab")
check("the Banners tab, with no preview", onTab("banners") and selected().key == "banners" and not view.stage.shown
    and not castSample.shown)
tap("nextSection")
check("the banner moments section previews its own banner", selected().key == "bannerQuestAccept"
    and view.stage.shown and bannerSample.shown and bannerSampled == "questAccept")
tap("down") tap("down")
check("Level up is a moment, with its own banner", selected().key == "bannerLevelUp" and bannerSampled == "levelUp")
tap("right")
check("Level up steps to Game's own", XIVForeverDB.bannerLevelUp == "game" and bannerChanges > 0)
local shownBanners = #bannerPreviews
tap("left")
check("back to XIV Forever redraws the side panel and plays nothing on screen", ns.setting("bannerLevelUp") == "ffxiv"
    and #bannerPreviews == shownBanners and bannerSampled == "levelUp" and view.stage.shown)
tap("nextSection")
check("the banner section starts with the time shown", selected().key == "bannerHold")
tap("right")
check("which moves in half seconds", XIVForeverDB.bannerHold == 3.5)
tap("nextSection")
check("the zone title section", selected().key == "bannerZoneHold")
tap("back")
check("back on UI Settings", section() == "UI Settings")
tap("down")
check("Nameplate Settings follows", section() == "Nameplate Settings")
for _ = 1, 6 do tap("down") end
check("HUD Layout comes last, as its own entry does in the original", section() == "HUD Layout")
tap("activate")
check("HUD Layout opens on Move for the cross hotbar", onTab("hudHotbars") and selected().label == "Move"
    and selected().kind == "action" and shownTabCount() == 5)
ns.Layout.frames.xhb.rect = { 700, 960, 520, 100 }
local secret = {}
issecretvalue = function(value) return value == secret end
local fill = newObject("Texture")
fill.rect = { 700, 960, secret, 100 }
rawset(ns.Layout.frames.xhb, "GetRegions", function() return fill end)
local placed = pcall(tap, "activate")
check("a part of the bar whose size the game keeps secret, such as an HP fill, is left out of the dodge", placed)
check("Move hides the menu and outlines the bar, showing every bar", menu.state.mode == "place"
    and ns.MenuView.mover.shown and ns.CrossbarView.preview == true and not ns.MenuView.canvas.shown)
check("the outline is as many whole pixels thick on every side", outlined.frame == ns.MenuView.mover
    and math.abs(outlined.line * 1.2 - 2) < 1e-9)
local swatches = 0
for _, by in pairs(insets) do
    assert(math.abs(by * 1.2 - 2) < 1e-9, "a color swatch's border is off the pixel grid")
    swatches = swatches + 1
end
check("so are the color swatches' borders", swatches > 0)
check("and keeps the samples showing while you move it", tickers[#tickers] ~= nil and not tickers[#tickers].cancelled)
check("the outline sits above what it outlines, even in the same strata",
    ns.MenuView.mover:GetFrameLevel() == ns.Layout.frames.xhb:GetFrameLevel() + ns.MenuView.MOVER_LEVEL)
overrides["XIVForeverMenu"] = {}
ns.Binds.commit()
check("a binding change underneath while moving puts the menu's keys back on top",
    mbind()["PADDUP"] == "XIVForeverMenuKey_up" and mbind()["PAD2"] == "XIVForeverMenuKey_back"
    and mbind()["PADFORWARD"] == "XIVForeverMenuKey_close")
check("with the bar at the top, the strip starts at the bottom", view.stripBottom and view.strip.points.BOTTOM ~= nil)
ns.Layout.frames.xhb.rect = { 700, 40, 520, 100 }
tap("right") tap("right") tap("up")
check("the D-pad moves it both ways by each row's step", XIVForeverDB.xhbX == 10 and XIVForeverDB.xhbY == 95)
check("once the bar is under the strip, the strip moves back to the top", not view.stripBottom and view.strip.points.TOP ~= nil)
ns.Layout.frames.xhb.rect = nil
rawset(ns.Layout.frames.xhb, "GetRegions", nil)
issecretvalue = nil
tap("back")
check("B puts it back and returns to the list", menu.state.mode == "window" and tickers[#tickers].cancelled and ns.setting("xhbX") == 0
    and ns.setting("xhbY") == 90 and not ns.MenuView.mover.shown and ns.CrossbarView.preview == false)
tap("activate")
tap("left") tap("down")
tap("activate")
check("A keeps where it is", menu.state.mode == "window" and XIVForeverDB.xhbX == -5 and XIVForeverDB.xhbY == 85)
tap("activate")
tap("reset")
check("X moves it to where it starts", ns.setting("xhbX") == 0 and ns.setting("xhbY") == 90 and ns.setting("xhbAt") == "BOTTOM")
_G.XIVForeverMenu:Hide()
check("a fight hiding the menu ends Move too", not menu.isOpen() and not ns.MenuView.mover.shown
    and tickers[#tickers].cancelled and ns.CrossbarView.preview == false)
check("and leaves the unapplied changes waiting", menu.state.session and XIVForeverDB.xhbTapTicks == 5)
menu.open()
check("so the menu opens straight back into the window", menu.state.mode == "window" and menu.state.area == "page"
    and onTab("hudHotbars") and selected().id == "xhbMove" and view.page.shown and not view.home.shown)
tap("activate")
tap("close")
check("Start from Move ends it and asks about the changes first", menu.state.mode == "window" and menu.state.ask ~= nil
    and not ns.MenuView.mover.shown and view.ask.blocker.shown and view.canvas.shown)
check("Yes is chosen to begin with", menu.state.ask.focus == 1)
tap("activate")
check("Yes keeps the changes and closes the menu", menu.state.mode == "closed" and not menu.state.session
    and XIVForeverDB.xhbTapTicks == 5 and menu.state.ask == nil)
tick(0.2)
menu.open()
check("with nothing waiting, the menu opens on the main menu again", menu.state.mode == "home"
    and homeLabel() == "XIV Forever Settings")
tap("down") tap("down")
tap("activate")
check("the HUD Layout entry opens HUD Layout where it was, on the cross hotbar's Move", menu.state.mode == "window"
    and section() == "HUD Layout" and onTab("hudHotbars") and selected().id == "xhbMove")
tap("right")
for _ = 1, 10 do
    if selected().key == "xhbX" then break end
    tap("down")
end
check("its horizontal place sits below Move and Anchor", selected().key == "xhbX")
key("try", true)
tick(0.5)
key("try", false)
check("trying a layout setting shows every bar for the preview", ns.CrossbarView.preview == true and ns.CrossbarView.groups.topL.shown)
tap("right")
check("and changing it moves the bar", XIVForeverDB.xhbX == 5)
key("try", true) key("try", false)
check("back in the menu the preview ends", ns.CrossbarView.preview == false and not ns.CrossbarView.groups.topL.shown)
local function inHudLayout(key)
    return menu.groupOf(schema.byKey[key].tab).label == "HUD Layout"
end
check("every element's position, size and transparency sits in HUD Layout", inHudLayout("targetX") and inHudLayout("focusAlpha")
    and inHudLayout("partyScale") and inHudLayout("statusX") and inHudLayout("statusAt") and inHudLayout("castBarY")
    and inHudLayout("obtainedX") and inHudLayout("countdownSize") and inHudLayout("dutyX") and inHudLayout("restedSize"))
tap("nextTab") tap("nextTab")
check("R1 twice reaches Target & Party", onTab("hudTarget"))
for _ = 1, 80 do
    if selected().key == "targetX" then break end
    tap("down")
end
tap("right")
check("a HUD Layout range applies at once", selected().key == "targetX" and XIVForeverDB.targetX == 40 and targetPreviews > 0)
schema.set(schema.byKey.uiSize, 120)
for _ = 1, 80 do
    if selected().key == "partyScale" then break end
    tap("down")
end
tap("reset")
check("Default puts an element back to the Default Size", selected().key == "partyScale" and ns.setting("partyScale") == 120)
schema.set(schema.byKey.uiSize, 100)
tap("reset")
check("and to 100% once the Default Size is back", XIVForeverDB.partyScale == nil)
for _ = 1, 80 do
    if selected().key == "targetX" then break end
    tap("up")
end
tap("nextTab") tap("nextTab")
check("and twice more Text & Banners", onTab("hudText"))
for _ = 1, 80 do
    if selected().key == "bannerY" then break end
    tap("down")
end
tap("right")
check("a banner's height applies and shows a sample", selected().key == "bannerY" and XIVForeverDB.bannerY == 31
    and bannerPreviews[#bannerPreviews] == "questAccept")
for _ = 1, 80 do
    if selected().key == "talkX" then break end
    tap("down")
end
tap("up")
tap("up")
check("the text box has Move, Anchor, Horizontal, Vertical and Element Size on Text & Banners", selected().id == "talkMove"
    and selected().section == "Text box" and schema.byKey.talkAt.section == "Text box"
    and schema.byKey.talkY.section == "Text box" and schema.byKey.talkScale.section == "Text box"
    and schema.byKey.talkScale.tab == "hudText")
tap("down")
tap("down")
tap("right")
check("moving it applies at once and shows a sample box", XIVForeverDB.talkX == 2 and ns.Talk.previews > 0)
tap("left")
check("and back again saves nothing", XIVForeverDB.talkX == nil)
tap("back")
for _ = 1, 4 do tap("up") end
tap("activate")
check("Sound Settings opens on General", onTab("sounds") and selected().key == "sounds")
check("a row without a sound offers no Play", footer("Play") == nil)
bumps = 0
tap("play")
check("and R3 there bumps", bumps == 1)
tap("nextTab")
check("R1 goes to Moments", onTab("moments") and selected().key == "sound_target" and selected().section == "Targets and combat")
check("a sound row offers R3 to play it", footer("Play") ~= nil)
local heard = #previews
tap("play")
check("R3 plays the chosen sound without changing it", #previews == heard + 1 and previews[#previews] == "aggro"
    and XIVForeverDB.sound_target == nil)
tap("activate")
cursors = 0
tap("down")
check("moving in a sound picker previews the sound", previews[#previews] == "notification")
check("in place of the cursor sound", cursors == 0)
check("the picker offers Play too", footer("Play") ~= nil)
heard = #previews
tap("play")
check("R3 there plays the highlighted sound again", #previews == heard + 1 and previews[#previews] == "notification"
    and menu.state.picker ~= nil)
tap("back")
tap("nextTab")
check("R1 goes to Windows", onTab("windows") and selected().key == "sound_open")
check("the countdown tick sits with the group's moments", schema.byKey.countdownTick.tab == "moments"
    and schema.byKey.countdownTick.section == "Group")
tap("nextTab")
check("R1 goes to Music", onTab("music") and selected().key == "music")
for _ = 1, 20 do
    if selected().section == "Zones" then break end
    tap("down")
end
tap("activate")
local picker = menu.state.picker
check("a zone's picker lists places in groups", selected().section == "Zones" and picker ~= nil and picker.grouped
    and footer("Jump") ~= nil)
local start = picker.index
tap("right")
local items = picker.items
check("right jumps to the next group's first place", picker.index > start
    and items[picker.index].group ~= items[picker.index - 1].group and picker.first == picker.index)
local group = items[picker.index].group
tap("down")
tap("left")
check("left goes back to the start of this group", picker.index > 1 and items[picker.index].group == group
    and items[picker.index - 1].group ~= group)
tap("left")
check("and again to the start of the one before", items[picker.index].group ~= group
    and (picker.index == 1 or items[picker.index - 1].group ~= items[picker.index].group))
tap("back")
tap("prevTab")
tap("back")
for _ = 1, 3 do tap("down") end
tap("activate")
check("Other Settings opens on Merchants, with no DaylightUI section", onTab("other")
    and selected().key == "sellGreys" and schema.byKey.targetBarOverride == nil)
local resetRow = nil
for _, entry in ipairs(schema.list) do if entry.id == "resetAll" then resetRow = entry end end
check("Troubleshooting, XIV Forever Menus and Reset sit there too", schema.byKey.eventLog.tab == "other"
    and schema.byKey.menuEntries.tab == "other" and resetRow.tab == "other")
tap("activate")
check("A flips a toggle", XIVForeverDB.sellGreys == true)
tap("activate")
for _ = 1, 10 do
    if selected().id == "resetAll" then break end
    tap("down")
end
tap("activate")
check("Reset all asks in the window's own box, with No chosen to begin with", menu.state.ask ~= nil
    and menu.state.ask.focus == 2 and view.ask.blocker.shown and view.ask.text.text == resetRow.ask)
tap("left")
check("left picks Yes", menu.state.ask.focus == 1)
tap("right")
tap("activate")
check("No leaves every setting as it was", menu.state.ask == nil and not view.ask.blocker.shown
    and XIVForeverDB.xhbTapTicks == 5 and ns.setting("eventLog") == true)
for _ = 1, 10 do
    if selected().key == "eventLog" then break end
    tap("up")
end
key("left", true)
tick(0.4)
tick(0.1)
key("left", false)
check("left on a toggle goes back to the column as B does, and holding it moves no further", menu.state.mode == "window"
    and menu.state.area == "column" and section() == "Other Settings" and ns.setting("eventLog") == true)
for _ = 1, 4 do tap("up") end
check("back on Hotbar Settings", section() == "Hotbar Settings")
tap("activate")
check("Hotbar Settings remembers Cross", onTab("crossbar"))
check("a page comes back to its row", selected().key == "xhbActivation")

tap("right")
key("try", true)
check("Back starts Try it: the strip shows, the menu hides", menu.state.mode == "try" and view.strip.shown and not view.canvas.shown)
check("the strip sits at the top, clear of the cross hotbar at the bottom", not view.stripBottom and view.strip.points.TOP ~= nil)
check("only Back stays the menu's", mbind()["PADBACK"] == "XIVForeverMenuKey_try" and mbind()["PADDUP"] == nil)
check("the strip shows the setting and its old value", view.strip.label.text == "Controls" and view.strip.control.value.text == "Toggle" and view.strip.was.text == "was Hold")
key("try", false)
check("the release of that press stays in Try it", menu.state.mode == "try" and not menu.state.focus)
tick(0.5)
check("a quick press doesn't focus the strip later", not menu.state.focus)
key("try", true)
tick(0.5)
check("holding Back focuses the strip", menu.state.focus and mbind()["PADDUP"] == "XIVForeverMenuKey_up" and mbind()["PAD1"] == "XIVForeverMenuKey_activate")
check("the focused strip leaves trigger combinations and shoulders to the game", mbind()["SHIFT-PADDUP"] == nil and mbind()["PADLSHOULDER"] == nil and mbind()["PADLTRIGGER"] == nil)
key("try", false)
check("letting go of Back keeps the focus", menu.state.focus and menu.state.mode == "try")
tap("down")
check("down moves the strip to the next setting", view.strip.label.text == "Display type")
tap("right")
check("right changes it from the strip", XIVForeverDB.xhbDisplayType == 2)
tap("apply")
check("Y applies from the strip", menu.state.before.xhbDisplayType == 2 and view.strip.was.text == "")
tap("up")
tap("back")
check("B hands the controller back to the game", not menu.state.focus and menu.state.mode == "try" and mbind()["PADDUP"] == nil)
key("try", true)
key("try", false)
check("tapping Back returns to the same row", menu.state.mode == "window" and selected().key == "xhbActivation" and view.canvas.shown and mbind()["PADDUP"] == "XIVForeverMenuKey_up")
key("try", true)
key("try", false)
key("try", true)
tick(0.5)
tap("down")
key("try", false)
key("try", true)
check("from the focused strip, Back goes straight to the menu on the strip's setting", menu.state.mode == "window" and selected().key == "xhbDisplayType")
key("try", false)
check("the release stays in the menu", menu.state.mode == "window")
tap("up")
tap("reset")
key("try", true)
tick(0.5)
check("holding Back in the menu goes straight to the focused strip", menu.state.mode == "try" and menu.state.focus)
key("try", false)
check("and stays there after the release", menu.state.focus)
key("try", true)
key("try", false)
check("Back from there returns to the menu", menu.state.mode == "window")

local before = mbind()["PADDUP"]
overrides["XIVForeverMenu"] = {}
ns.Binds.commit()
check("a binding change underneath puts the menu's keys back on top", mbind()["PADDUP"] == before)

tap("close")
check("Start with unapplied changes asks first, in the window's own box", menu.isOpen() and menu.state.ask ~= nil
    and view.ask.blocker.shown and view.ask.text.text == menu.LEAVE_ASK and menu.state.ask.focus == 1)
check("the hint bar offers Choose, OK and Cancel, and the window's hand gives way to the box's", footer("OK") ~= nil
    and footer("Cancel") ~= nil and not view.cursor.shown)
check("the box's hand draws above Yes and No", view.ask.cursor.parent:GetFrameLevel() > view.ask.buttons[1]:GetFrameLevel())
tap("back")
check("B cancels it and stays in the window", menu.state.ask == nil and menu.state.mode == "window"
    and not view.ask.blocker.shown and view.cursor.shown)
tap("close")
tap("right")
check("right picks No", menu.state.ask.focus == 2)
local kept = {}
for key, value in pairs(menu.state.before) do kept[key] = value end
tap("activate")
local restored = true
for _, entry in ipairs(schema.list) do
    if entry.key and schema.get(entry) ~= kept[entry.key] then restored = false end
end
check("No puts every setting back to the last Apply, then closes and frees the pad", restored and not menu.isOpen()
    and next(mbind()) == nil and ns.setting("xhbActivation") == "toggle" and ns.setting("xhbDisplayType") == 2)
tick(0.2)
check("the fade ends with the menu hidden", not _G.XIVForeverMenu.shown)
check("it remembers the tab and row", XIVForeverDB.menu.groups["Hotbar Settings"] == "crossbar"
    and XIVForeverDB.menu.rows.crossbar == "xhbActivation")
SlashCmdList.XIVFOREVER("")
check("/xiv opens the main menu where it was", menu.isOpen() and menu.state.mode == "home" and homeLabel() == "HUD Layout")
check("opening the menu ends HUD Select so the menu keeps the pad", leftHudSelect > 0)
tap("up") tap("up")
tap("activate")
check("XIV Forever Settings reopens the last section other than HUD Layout, on its tab and row",
    section() == "Hotbar Settings" and onTab("crossbar") and selected().key == "xhbActivation")
for _ = 1, 5 do tap("down") end
tap("back")
tap("activate")
check("passing through a section counts: leaving from HUD Layout reopens on the section shown before it",
    section() == "Other Settings")
for _ = 1, 4 do tap("up") end
check("back on Hotbar Settings", section() == "Hotbar Settings")
_G.XIVForeverMenu:Hide()
check("a fight hiding it closes it cleanly", not menu.isOpen())
combat = true
SlashCmdList.XIVFOREVER("")
check("it won't open during a fight", not menu.isOpen() and said[#said]:find("after combat") ~= nil)
combat = false
SlashCmdList.XIVFOREVER("")
tap("back")
tick(0.2)
check("B on the main menu closes it", not menu.isOpen() and not _G.XIVForeverMenu.shown)
check("the window sounds play", #played >= 2)

SlashCmdList.XIVFOREVER("")
for _ = 1, #ns.MainMenu.CATEGORIES do tap("right") end
for _ = 1, 30 do if homeLabel() ~= "Addons" then tap("down") end end
check("System lists Addons just before the Game Menu", homeItems():find("Addons,Game Menu,Log Out") ~= nil)
check("Addons is the menu's own to run", homeLabel() == "Addons" and mbind()["PAD1"] == "XIVForeverMenuKey_activate")
tap("activate")
check("A on Addons closes the menu and opens the game's addon list", not menu.isOpen() and shownPanels[#shownPanels] == AddonList)
tick(0.2)
SlashCmdList.XIVFOREVER("")
tap("down")
check("A on the Game Menu runs the game's own Esc binding", homeLabel() == "Game Menu" and mbind()["PAD1"] == "TOGGLEGAMEMENU" and mbind()["SHIFT-PAD1"] == "TOGGLEGAMEMENU" and mbind()["ENTER"] == "TOGGLEGAMEMENU")
check("the secure button holds nothing for it", _G.XIVForeverMenuDo.attrs.type1 == nil)
GameMenuFrame.hook_OnShow(GameMenuFrame)
check("the Esc menu showing closes the main menu and frees the pad", not menu.isOpen() and next(mbind()) == nil)
tick(0.2)
logOutText = "/sleep"
SlashCmdList.XIVFOREVER("")
tap("down")
check("at an inn or in a city, Log Out goes to sleep first", homeLabel() == "Log Out" and mbind()["PAD1"] == "XIVForeverMenuDo"
    and doer.attrs.type1 == "macro" and doer.attrs.macrotext == "/sleep")
logOutText = "/logout"
doer.scripts.PreClick(doer, "LeftButton", true)
check("it decides again as A goes down, so walking off since logs out instead", doer.attrs.macrotext == "/logout")
doer.scripts.PostClick(doer, "LeftButton", true)
tick(0.2)

GameMenuFrame:InitButtons()
local esc = _G.XIVForeverGameMenuButton
check("the Esc menu gets an XIV Forever button after Options", esc and esc.text == "XIV Forever" and esc.layoutIndex == 2.5)
check("it closes the Esc menu by clicking the Esc menu's own Return to Game, through a secure button", esc.template:find("SecureActionButtonTemplate") ~= nil and esc.attrs.type == "click" and esc.attrs.clickbutton == GameMenuFrame.closeButton)
esc.scripts.PostClick(esc)
check("then opens the main menu, without the addon hiding the Esc menu itself", menu.isOpen() and #hiddenPanels == 0)
tap("close")
tick(0.2)
GameMenuFrame:InitButtons()
check("rebuilding the Esc menu reuses the button", _G.XIVForeverGameMenuButton == esc and esc.layoutIndex == 2.5)

ns.Controls.assign("mainMenu", 1, "PADBACK")
menu.claimOpen()
check("the main menu can move to Back, which HUD Select gives up", owner()["PADBACK"] == "XIVForeverMenuOpen" and owner()["PADFORWARD"] == nil
    and ns.Controls.cells("hudSelect")[1] == "")
SlashCmdList.XIVFOREVER("crossbar")
check("with the cross hotbar off, the open binding stays", owner()["PADBACK"] == "XIVForeverMenuOpen")
check("the game's Key Bindings name it", BINDING_NAME_XIVFOREVER_MENU ~= nil and BINDING_HEADER_XIVFOREVER == "XIV Forever")

XIVForeverDB.mainMenu = "game"
menu.claimOpen()
check("Main menu set to Default gives the open binding back", owner()["PADBACK"] == nil)
XIVForeverDB.mainMenu = nil
menu.claimOpen()
check("and XIV Forever takes it again", owner()["PADBACK"] == "XIVForeverMenuOpen")
check("with the main menu on Back, the Start guard stays off", ns.StartGuard.frame:GetAttribute("xiv-guard") == 0)
XIVForeverDB.bind_mainMenu = nil
XIVForeverDB.bind_hudSelect = nil
menu.claimOpen()

menu.open()
tap("close")
tick(0.2)
menu.state.mode = "home"
check("a menu marked open with nothing on screen", menu.isOpen() and not menu.header:IsShown())
menu.open()
check("opening it again repairs it instead of doing nothing", menu.header:IsShown() and menu.state.mode == "home" and mbind()["PADFORWARD"] ~= nil)
tap("close")
tick(0.2)

menu.open()
for category in ipairs(ns.MainMenu.CATEGORIES) do
    for index, item in ipairs(menu.homeItems(category)) do
        if item.settings == true then
            menu.state.category, menu.state.item = category, index
        end
    end
end
tap("activate")
tap("right")
key("try", true)
key("try", false)
check("a tap of Back tries the setting while you play", menu.state.mode == "try" and not menu.state.focus)
_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
check("Start then closes the menu instead of doing nothing", not menu.isOpen())
tick(0.2)

menu.open()
rawget(menu.header, "hook_OnHide")(menu.header)
check("hiding the whole interface closes the menu and frees every key", not menu.isOpen() and next(mbind()) == nil
    and not menu.header:IsShown())
UIParent.shown = false
check("it won't open while the interface is hidden", not menu.open() and not menu.isOpen() and next(mbind()) == nil)
UIParent.shown = true
check("and opens again once it's back", menu.open() and menu.isOpen())
tap("close")
tick(0.2)

local order = {}
local bindClick = SetOverrideBindingClick
SetOverrideBindingClick = function(owner, priority, key, target, ...)
    if owner.name == "XIVForeverMenu" and key == "PADDUP" then order[#order + 1] = "menu" end
    return bindClick(owner, priority, key, target, ...)
end
local execute = SecureHandlerExecute
SecureHandlerExecute = function(frame, body)
    if frame == ns.Crossbar.header then order[#order + 1] = "crossbar" end
    return execute(frame, body)
end
XIVForeverDB.crossbar = true
ns.Crossbar.enable()
ns.Crossbar.header:SetAttribute("xiv-mode", "L")
ns.Crossbar.header:SetAttribute("xiv-latch", "L")
menu.open()
order = {}
schema.set(schema.byKey.xhbActivation, "mixed")
check("changing a hotbar setting with a side locked leaves the menu's keys on top", #order > 1 and order[#order] == "menu")
SetOverrideBindingClick, SecureHandlerExecute = bindClick, execute
tap("close")
tick(0.2)

local function openSettings()
    menu.open()
    for category in ipairs(ns.MainMenu.CATEGORIES) do
        for index, item in ipairs(menu.homeItems(category)) do
            if item.settings == true then
                menu.state.category, menu.state.item = category, index
            end
        end
    end
    tap("activate")
end

local function tabAtDefaults()
    for _, row in ipairs(menu.rows()) do
        if row.entry and row.entry.key and schema.get(row.entry) ~= row.entry.default then return false end
    end
    return true
end

openSettings()
tap("right")
check("the window comes back on Cross's Controls", onTab("crossbar") and selected().key == "xhbActivation")
tap("right")
check("a change lights up Apply", ns.setting("xhbActivation") == "hold" and menu.state.before.xhbActivation == "mixed"
    and footer("Apply").label.alpha ~= 0.35)
for _ = 1, 60 do
    if menu.state.area == "footer" then break end
    tap("down")
end
check("down past the last row moves to the footer, onto Apply while there are changes", menu.state.area == "footer"
    and menu.state.button == view.BUTTON_APPLY and view.buttons[2].glow.left.shown and not view.highlight.shown)
check("the hand draws above the footer buttons, so Apply never covers it on its way to Close",
    view.cursor.parent:GetFrameLevel() > view.buttons[2]:GetFrameLevel() and view.cursor.parent:GetFrameLevel() < view.ask.blocker:GetFrameLevel())
check("the help line says what the button does", view.help.text == menu.BUTTON_HELP[view.BUTTON_APPLY])
check("and the hint bar names it", footer("Button") ~= nil and footer("Apply") ~= nil)
bumps = 0
tap("down")
check("the footer is the bottom", bumps == 1 and menu.state.area == "footer")
tap("right")
bumps = 0
tap("right")
check("right moves to Close and stops there", menu.state.button == view.BUTTON_CLOSE and bumps == 1)
tap("left") tap("left")
check("left goes back through Apply to Default", menu.state.button == view.BUTTON_DEFAULT
    and view.help.text == menu.BUTTON_HELP[view.BUTTON_DEFAULT])
tap("activate")
check("Default puts the tab's settings back to their defaults, unapplied", tabAtDefaults()
    and menu.state.before.xhbActivation == "mixed" and ns.setting("xhbActivation") == "hold")
tap("right")
tap("activate")
check("Apply keeps the changes and moves on to Close", menu.state.before.xhbActivation == "hold"
    and menu.state.button == view.BUTTON_CLOSE and footer("Apply").label.alpha == 0.35)
tap("left")
check("left skips the grey Apply", menu.state.button == view.BUTTON_DEFAULT)
tap("up")
check("up returns to the list", menu.state.area == "page" and view.highlight.shown)
tap("up") tap("up") tap("up")
key("down", true)
for _ = 1, 6 do tick(0.1) end
key("down", false)
check("a held D-pad stops at the last row instead of running on into the footer", menu.state.area == "page")

schema.set(schema.byKey.xhbActivation, "toggle")
menu.render()
view.closeButton.scripts.OnClick(view.closeButton, "LeftButton")
check("the window's × asks too", menu.state.ask ~= nil and menu.state.ask.text == menu.LEAVE_ASK)
view.ask.buttons[1].scripts.OnClick(view.ask.buttons[1], "LeftButton")
check("clicking Yes keeps the change and goes back to the main menu, on the entry that opened the window",
    menu.state.mode == "home" and ns.setting("xhbActivation") == "toggle" and not menu.state.session
    and homeLabel() == "XIV Forever Settings")
tap("activate")
schema.set(schema.byKey.xhbActivation, "mixed")
_G.XIVForeverMenu:Hide()
check("a fight closing the window keeps the change waiting", not menu.isOpen() and menu.state.session
    and XIVForeverDB.xhbActivation == "mixed")
fire("PLAYER_LOGOUT")
check("logging out with it still waiting saves the last applied value", XIVForeverDB.xhbActivation == "toggle")

XIVForeverDB.settingsColumn = "names"
openSettings()
check("with nothing waiting after the logout, the main menu opened first", menu.state.mode == "window" and not menu.state.ask)
check("Icons and names puts each section's name by its tile and moves the list over", view.tiles[1].name.shown
    and view.tiles[1].name.text == "Control" and view.tiles[4].name.text == "Hotbars"
    and view.dividerX > view.DIVIDER_X and not view.columnLabel.shown)

local reloads = 0
ReloadUI = function() reloads = reloads + 1 end
view.tiles[8].scripts.OnClick(view.tiles[8], "LeftButton")
check("clicking a tile shows its section", section() == "Other Settings" and menu.state.area == "column")
tap("right")
for _ = 1, 10 do
    if selected().id == "resetAll" then break end
    tap("down")
end
schema.set(schema.byKey.xhbTapTicks, 3)
tap("activate")
tap("left")
tap("activate")
check("Yes on Reset all ends the session, puts every setting back and reloads", reloads == 1
    and not menu.state.session and XIVForeverDB.settingsColumn == nil and XIVForeverDB.xhbTapTicks == nil)
fire("PLAYER_LOGOUT")
check("so the logout that follows writes nothing back", XIVForeverDB.xhbTapTicks == nil
    and XIVForeverDB.xhbActivation == nil)

if menu.isOpen() then
    menu.close()
    tick(0.2)
end
openSettings()
view.tiles[2].scripts.OnClick(view.tiles[2], "LeftButton")
tap("right")
for _ = 1, 12 do
    if onTab("combat") then break end
    tap("nextTab")
end
for _ = 1, 30 do
    if selected().key == "damageHideXP" then break end
    tap("up")
end
check("the Combat tab lists Hide XP over kills", onTab("combat") and selected().key == "damageHideXP")
schema.set(schema.byKey.damageHideXP, false)
loginNote, sinceLogin.damageHideXP = "The game's XP number stays hidden until you log out.", true
menu.render()
local xpRow = rowFor("Hide XP over kills")
check("before Apply the row says what it was", xpRow.was.shown and xpRow.was.text == "was On")
check("the side panel leads with the logout note in gold", view.detailNote.text:find(view.GOLD_CODE .. loginNote, 1, true) == 1)
tap("apply")
check("applying a change that waits for a login asks to log out, with No chosen", menu.state.ask ~= nil
    and menu.state.ask.logout and menu.state.ask.focus == 2 and view.ask.text.text == loginNote .. " " .. menu.LOGOUT_ASK)
check("a mouse click on Yes lands on the secure log out", doer.allPoints == view.ask.buttons[1]
    and doer.attrs.type1 == "macro" and doer.attrs.type == nil and doer.attrs.macrotext == "/logout")
check("A stays the menu's own while No is chosen", mbind()["PAD1"] == "XIVForeverMenuKey_activate")
tap("left")
check("on Yes, A and Enter run the secure log out", menu.state.ask.focus == 1 and mbind()["PAD1"] == "XIVForeverMenuDo"
    and mbind()["ENTER"] == "XIVForeverMenuDo")
doer.scripts.OnEnter(doer)
check("hovering the secure Yes keeps Yes chosen", menu.state.ask.focus == 1)
tap("right")
check("back on No, A is the menu's again", mbind()["PAD1"] == "XIVForeverMenuKey_activate")
tap("activate")
check("No keeps the change, stays in the window and puts the secure button away", menu.state.ask == nil
    and menu.state.mode == "window" and ns.setting("damageHideXP") == false and doer.attrs.type1 == nil and doer.allPoints == nil)
xpRow = rowFor("Hide XP over kills")
check("the row now says a logout applies it", xpRow.was.shown and xpRow.was.text == menu.LOGIN_TAG)
loginNote = nil
menu.render()
check("with nothing waiting for a login, the row says nothing", not rowFor("Hide XP over kills").was.shown)
loginNote = "The game's XP number stays hidden until you log out."
sinceLogin.damageHideXP = nil
menu.render()
check("a row unchanged since login gets no tag", not rowFor("Hide XP over kills").was.shown)
schema.set(schema.byKey.xhbTapTicks, 3)
tap("apply")
check("applying something else asks nothing", menu.state.ask == nil)
sinceLogin.damageHideXP = true
schema.set(schema.byKey.damageHideXP, true)
tap("close")
tap("activate")
check("Yes on leaving asks about the logout before it goes", menu.isOpen() and menu.state.ask ~= nil and menu.state.ask.logout)
tap("activate")
check("No then leaves as asked", not menu.isOpen() and not menu.state.session and ns.setting("damageHideXP") == true)
tick(0.2)
loginNote, sinceLogin = nil, {}
schema.set(schema.byKey.xhbTapTicks, schema.byKey.xhbTapTicks.default)

menu.open()
local homeAt = menu.state.item
local slidUnder = view.homeItems[homeAt % #menu.homeItems(menu.state.category) + 1]
slidUnder.scripts.OnEnter(slidUnder)
check("on the main menu, an entry that slides under a still pointer isn't chosen", menu.state.item == homeAt)
pointerX = pointerX + 10
slidUnder.scripts.OnEnter(slidUnder)
check("one the pointer moves onto is", menu.state.item == slidUnder.index)
tick(1)
check("pointing at an entry leaves the list where it is", view.homeOffset == homeAt)
tap("down")
tick(1)
check("a press slides the list to the entry after it", view.homeOffset == menu.state.item and menu.state.item ~= slidUnder.index)
menu.close()
tick(0.2)

openSettings()
view.tiles[4].scripts.OnClick(view.tiles[4], "LeftButton")
tap("right")
for _ = 1, 12 do
    if onTab("crossbar") then break end
    tap("nextTab")
end
for _ = 1, 40 do tap("up") end
local function shownRows()
    local count = 0
    for _, r in ipairs(view.rows) do if r.shown then count = count + 1 end end
    return count
end
local function settingRows()
    local out = {}
    for _, r in ipairs(view.rows) do
        if r.shown and not r.heading then out[#out + 1] = r end
    end
    return out
end
local function wheel(delta) view.canvas.scripts.OnMouseWheel(view.canvas, delta) end
view.canvas.rect = { 0, 0, 1920, 1080 }
pointerX = view.listLeft + 200
tick(0)
check("the Cross tab is longer than the list, so it scrolls", onTab("crossbar") and menu.state.first == 1
    and #menu.rows() > shownRows())

local chosen = menu.state.selected
local chosenLabel = selected().label
cursors, bumps = 0, 0
wheel(-1)
check("one wheel notch scrolls the list one row and keeps the selection, without a sound", menu.state.first == 2
    and menu.state.selected == chosen and view.rows[1].label.text == chosenLabel and view.highlightIndex == 1
    and cursors == 0 and bumps == 0)
wheel(-1)
check("the next notch takes the selection out of view, and the highlight with it", menu.state.first == 3
    and menu.state.selected == chosen and view.highlightIndex == nil and not view.highlight.shown)

local stillUnder = settingRows()[2]
tick(0)
stillUnder.scripts.OnEnter(stillUnder)
tick(0)
check("a row that scrolls under a still pointer doesn't take the selection", menu.state.selected == chosen and cursors == 0)
stillUnder.scripts.OnLeave(stillUnder)

local entered = nil
for _, r in ipairs(settingRows()) do
    local below = menu.rows()[menu.state.first + r.index]
    if not entered and r ~= stillUnder and r.index > 1 and below and below.entry then entered = r end
end
pointerX = pointerX + 30
entered.scripts.OnEnter(entered)
check("entering a row after the pointer moves selects it", menu.state.selected == menu.state.first + entered.index - 1
    and view.highlightIndex == entered.index and cursors == 1)
local hovered = menu.state.selected
tick(0)
wheel(-1)
tick(0)
check("the wheel under a resting pointer leaves that selection alone", menu.state.selected == hovered
    and view.highlightIndex == entered.index - 1)
pointerX = pointerX + 2
tick(0)
check("moving the pointer within the row now under it selects that row", menu.state.selected == hovered + 1
    and view.highlightIndex == entered.index and cursors == 2)
entered.scripts.OnLeave(entered)

for _ = 1, 8 do wheel(-1) end
check("the wheel can scroll the selection away", view.highlightIndex == nil)
local beforeKey = menu.state.selected
tap("down")
check("the next key press moves the selection as usual and brings it back into view", menu.state.selected > beforeKey
    and view.highlightIndex ~= nil and view.rows[view.highlightIndex].label.text == selected().label)
for _ = 1, 60 do wheel(-1) end
local lastRow = menu.rows()[#menu.rows()]
check("the wheel stops at the bottom with the last row in view", view.rows[shownRows()].label.text == lastRow.entry.label)
for _ = 1, 60 do wheel(1) end
check("and at the top", menu.state.first == 1)
pointerX = view.listLeft - 50
tick(0)
local page = menu.state.tab
wheel(-1)
check("over the section column the wheel leaves the list alone while the list has focus", menu.state.first == 1
    and menu.state.tab == page and menu.state.area == "page")
pointerX = view.listLeft + 200
tick(0)

local function selectedRow() return view.rows[view.highlightIndex] end
local function click(hit, mouse) hit.scripts.OnClick(hit, mouse or "LeftButton") end
schema.set(schema.byKey.xhbActivation, "hold")
for _ = 1, 40 do
    if selected().key == "xhbActivation" then break end
    tap("down")
end
check("a selected choice shows clickable arrows on its field", selected().key == "xhbActivation"
    and selectedRow().back.shown and selectedRow().forward.shown and not selectedRow().bar.shown)
click(selectedRow().forward)
check("clicking the right arrow steps to the next value, like right", ns.setting("xhbActivation") == "toggle")
click(selectedRow().back)
check("the left arrow steps back, like left", ns.setting("xhbActivation") == "hold")
click(selectedRow().back)
check("and wraps round as left does", ns.setting("xhbActivation") == "mixed")
schema.set(schema.byKey.xhbActivation, "hold")

for _ = 1, 40 do
    if selected().key == "xhbTapTicks" then break end
    tap("down")
end
schema.set(schema.byKey.xhbTapTicks, 3)
menu.render()
local slider = selectedRow()
check("a selected slider shows arrows beside its value", selected().key == "xhbTapTicks" and slider.back.shown
    and slider.forward.shown and slider.bar.shown)
cursors, bumps = 0, 0
click(slider.back)
check("its left arrow steps the value down, with the cursor sound", ns.setting("xhbTapTicks") == 2 and cursors == 1)
click(slider.forward) click(slider.forward) click(slider.forward)
check("its right arrow steps it up", ns.setting("xhbTapTicks") == 5)
click(slider.forward)
check("and stops at the end with the blocked sound, as right does", ns.setting("xhbTapTicks") == 5 and bumps == 1)
click(slider.back, "RightButton")
check("a right-click on an arrow goes back, like any right-click", menu.state.area == "column"
    and ns.setting("xhbTapTicks") == 5)
tap("right")

tap("up")
local rangeRow = rowFor("WXHB input timer:")
check("an unselected slider keeps its bar clickable, without arrows", selected().key ~= "xhbTapTicks"
    and rangeRow.bar.shown and not rangeRow.back.shown)
local bar = rangeRow.bar
bar.GetLeft = function() return 100 end
bar.GetWidth = function() return 210 end
local hideBar = bar.Hide
bar.Hide = function(self)
    local was = self.shown
    hideBar(self)
    if was then self.scripts.OnHide(self) end
end
local inner = 210 - 2 * view.KNOB_INSET
schema.set(schema.byKey.xhbTapTicks, 2)
pointerX = 100 + view.KNOB_INSET + 0.6 * inner
bar.scripts.OnMouseDown(bar, "LeftButton")
check("a click on a slider's bar selects it and sets the value under the pointer, snapped to its step",
    selected().key == "xhbTapTicks" and ns.setting("xhbTapTicks") == 4)
pointerX = 100 + view.KNOB_INSET + 0.45 * inner
tick(0)
check("dragging along the bar follows the pointer", ns.setting("xhbTapTicks") == 3)
local passing = nil
for _, r in ipairs(settingRows()) do
    if r.index ~= view.highlightIndex and not passing then passing = r end
end
pointerX = pointerX - 400
passing.scripts.OnEnter(passing)
tick(0)
check("rows the pointer crosses during a drag don't take the selection, and the value stops at the bar's end",
    selected().key == "xhbTapTicks" and ns.setting("xhbTapTicks") == 2)
passing.scripts.OnLeave(passing)
bar.scripts.OnMouseUp(bar, "LeftButton")
pointerX = 100 + view.KNOB_INSET + inner
tick(0)
check("letting go ends the drag", ns.setting("xhbTapTicks") == 2)
schema.set(schema.byKey.xhbTapTicks, schema.byKey.xhbTapTicks.default)
menu.close()
tick(0.2)

local byKey = schema.byKey
local statusMove
for _, entry in ipairs(schema.list) do
    if entry.id == "statusMove" then statusMove = entry end
end
local function optionsOf(key)
    local list = {}
    for _, item in ipairs(schema.values(byKey[key])) do list[#list + 1] = item.value end
    return table.concat(list, ",")
end
check("the status bar attaches to a corner or keeps a place of its own",
    optionsOf("statusSpot") == "TOPLEFT,TOPRIGHT,BOTTOMLEFT,BOTTOMRIGHT,own" and schema.get(byKey.statusSpot) == "TOPRIGHT")
check("and the other two can also stay with your buffs",
    optionsOf("statusDebuffsSpot") == "under,TOPLEFT,TOPRIGHT,BOTTOMLEFT,BOTTOMRIGHT,own"
    and optionsOf("statusOtherSpot") == optionsOf("statusDebuffsSpot"))
check("in a corner its place rows and Fill from say why they are off", byKey.statusX.needs() ~= nil
    and statusMove.needs() ~= nil and byKey.statusFill.needs() ~= nil and byKey.statusSpot.needs() == nil)
schema.set(byKey.statusSpot, "own")
ownPlaces = 1
check("Custom takes the place it has now and turns them on", detached[1] == "status" and byKey.statusX.needs() == nil
    and statusMove.needs() == nil and byKey.statusFill.needs() == nil)
schema.set(byKey.statusSpot, "TOPLEFT")
check("a corner takes nothing", #detached == 1 and byKey.statusX.needs() ~= nil)
ns.store("statusSpot", nil)
ownPlaces = 0
local function spacingRows()
    local list = {}
    for _, row in ipairs(schema.forTab("status")) do
        if row.entry and row.entry.key:find("Gap") then list[#list + 1] = row.entry.key end
    end
    return table.concat(list, ",")
end
check("Icon spacing is one row, whatever the layout", spacingRows() == "statusGap" and byKey.statusGap.needs() == nil)
ns.store("statusSplit", "row")
check("and One row has its own", spacingRows() == "statusRowGap" and byKey.statusRowGap.needs() == nil
    and byKey.statusSpot.needs() ~= nil)
check("One row starts from the top corners, the bottom ones or a place of its own", optionsOf("statusRowSpot") == "top,bottom,own"
    and schema.get(byKey.statusRowSpot) == "top" and byKey.statusRowSpot.needs() == nil
    and byKey.statusRowX.needs() ~= nil and byKey.statusRowLength.needs() ~= nil)
schema.set(byKey.statusRowSpot, "own")
check("which goes back above the target bar", #detached == 1 and byKey.statusRowX.needs() == nil
    and byKey.statusRowLength.needs() == nil and schema.get(byKey.statusRowY) == -42)
ns.store("statusRowSpot", nil)
ns.store("statusSplit", nil)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
