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
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:GetScript(k) return self.scripts[k] end
    function o:HookScript(k, fn) rawset(self, "hook_" .. k, fn) end
    function o:CreateTexture() return newObject("Texture") end
    function o:CreateMaskTexture() return newObject("MaskTexture") end
    function o:AddMaskTexture(m) self.mask = m end
    function o:RemoveMaskTexture(m) if self.mask == m then self.mask = nil end end
    function o:CreateFontString() return newObject("FontString") end
    function o:Show() self.shown = true end
    function o:Hide()
        local was = self.shown
        self.shown = false
        local hook = rawget(self, "hook_OnHide")
        if was and hook then hook(self) end
    end
    function o:SetShown(v) if v then self:Show() else self:Hide() end end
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
    function o:SetText(t) self.text = t end
    function o:GetText() return self.text end
    function o:GetName() return self.name end
    function o:GetStringWidth() return #(tostring(self.text or "")) * 9 end
    function o:GetStringHeight() return 20 end
    function o:GetWidth() return 1920 end
    function o:GetHeight() return 1080 end
    function o:GetFrameLevel() return 1 end
    function o:RegisterEvent(e) local list = rawget(self, "events") or {} rawset(self, "events", list) list[e] = true end
    return o
end
CreateFrame = function(kind, name, parent, template)
    local o = newObject(kind, name)
    o.template = template
    o.parent = parent
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject("Frame", "UIParent")
GameTooltip = newObject("GameTooltip", "GameTooltip")
GetTime = function() return now end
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
local sits = 0
SitStandOrDescendStart = function() sits = sits + 1 end
characterToggles = {}
ToggleCharacter = function(tab) characterToggles[#characterToggles + 1] = tab end
CanShowEncounterJournal = function() return true end
currencies = 1
C_CurrencyInfo = { GetCurrencyListSize = function() return currencies end }
PlaySoundFile = function(path) played[#played + 1] = path end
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
C_GamePad = { ButtonBindingToIndex = function(key) if key == "PADLTRIGGER" then return 6 end if key == "PADRTRIGGER" then return 7 end if key == "PADFORWARD" then return 9 end return nil end, GetDeviceMappedState = function() return { buttons = padHeld } end }
local cvarWrites = {}
local cvarValues = {}
local baseGetCVar = C_CVar.GetCVar
C_CVar.GetCVar = function(name) if cvarValues[name] ~= nil then return cvarValues[name] end return baseGetCVar(name) end
C_CVar.SetCVar = function(name, value) cvarWrites[#cvarWrites + 1] = { name = name, value = value } cvarValues[name] = value end
C_CVar.SetTempCVar = function(name, value) cvarWrites[#cvarWrites + 1] = { name = name, value = value, temp = true } end
InputUtil = { GetCurrentInterfaceStyle = function() return 1 end, IsGamepadUIEnabled = function() return true end }
Enum = Enum or {}
Enum.InputDeviceInterfaceType = { Mkb = 0, Gamepad = 1 }
Enum.BindingContext = { GamepadModeInGameCore = 9 }
GamepadMainActionBarFrame = { PageUnit = { actionBars = { shortcutsBar = { dpadLeftButton = { GetName = function() return "GameShortcutsLeft" end } } } } }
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
C_Item = { GetItemCount = function() return 1 end }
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
load("Core.lua")
load("Media.lua")
load("Appearance.lua")
load("Layout.lua")
load("Log.lua")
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
ns.Sounds = {
    EVENTS = { { key = "target", label = "Target selected", sound = "aggro", pool = "short", files = { 1 } } },
    WINDOWS = {},
    byKey = {},
    fire = function() end,
    ui = function(key) played[#played + 1] = key end,
    cursor = function() cursors = cursors + 1 end,
    accept = function() end,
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
ns.Damage = { note = function() return nil end, changed = function() end, preview = function() end,
    sample = function(stage)
        damageSample = damageSample or CreateFrame("Frame", nil, stage)
        return damageSample, 2
    end }
ns.FlyText = { LOOKS = { dealt = { glow = { 1, 0.45, 0.1 } }, taken = { glow = { 0.9, 0.12, 0.1 } },
    healed = { glow = { 0.3, 0.9, 0.25 } } } }
local paramSample, expSample = nil, nil
ns.ParameterBar = { HP_SWATCH = { 0.45, 0.66, 0.18 }, changed = function() end,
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
ns.DutyList = { MOST = 10, note = function() return nil end, changed = function() end, preview = function() end,
    sample = function() return nil end }
local leftHudSelect = 0
ns.DutyNav = { leave = function() leftHudSelect = leftHudSelect + 1 end, watchMenu = function() end }
ns.QuestProgress = { changed = function() end, layout = function() end, preview = function() end,
    sample = function() return nil end }
ns.WindowCursor = { paint = function() end, sample = function() return nil end }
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
ns.StatusInfo = { note = function() return nil end, changed = function() end, preview = function() end,
    repaint = function() end,
    sample = function(stage)
        sampled = stage
        stageSample = stageSample or CreateFrame("Frame", nil, stage)
        return stageSample, 2
    end }
local targetSampled, targetSample = nil, nil
ns.TargetBar = { note = function() return nil end, changed = function() end,
    preview = function() targetPreviews = targetPreviews + 1 end,
    sample = function(stage)
        targetSampled = stage
        targetSample = targetSample or CreateFrame("Frame", nil, stage)
        return targetSample, 1
    end }
for _, file in ipairs({ "Pad.lua", "Binds.lua", "Keybinds.lua", "Crossbar.lua", "CrossbarView.lua", "GameSettings.lua", "Addons.lua", "Schema.lua", "Options.lua", "MainMenu.lua", "MenuView.lua", "Menu.lua", "StartGuard.lua", "CrossbarEdit.lua" }) do
    load(file)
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
    return item.label or ns.Menu.GROUPS[item.settings].label
end

_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
check("the open button opens the main menu on Character", menu.isOpen() and menu.state.mode == "home" and menu.state.category == 1 and homeLabel() == "Character" and _G.XIVForeverMenu.shown)
check("the menu takes the pad and keyboard", mbind()["PADDUP"] == "XIVForeverMenuKey_up" and mbind()["CTRL-SHIFT-PADDDOWN"] == "XIVForeverMenuKey_down" and mbind()["ESCAPE"] == "XIVForeverMenuKey_back" and mbind()["PADBACK"] == "XIVForeverMenuKey_try")
check("the main menu shows, the settings page doesn't", view.home.shown and not view.page.shown and view.homeShade.shown)
check("FFXIV's seven categories, Character raised in gold", view.pills[1].label.text == "Character" and view.pills[7].label.text == "System" and view.pills[1].gold.left.shown and view.pills[2].blue.left.shown)
check("Character lists the game's panels, with Character in the middle as in FFXIV", homeItems() == "Stance,Sit,Spellbook,Talents,Currency,Character,Bags,Reputation,PvP,Collections,Toggle PvP")
check("the help line describes the selected entry", view.homeHelp.text:find("vital information") ~= nil)
check("the footer offers Use and Close", footer("Use") ~= nil and footer("Close") ~= nil and footer("Back") == nil)
local doer = _G.XIVForeverMenuDo
check("A on Character clicks the game's own Character button through a secure button", mbind()["PAD1"] == "XIVForeverMenuDo" and mbind()["ENTER"] == "XIVForeverMenuDo" and doer.attrs.type == "click" and doer.attrs.clickbutton == micro.CharacterMicroButton)
check("the menu's own code never clicks it", micro.CharacterMicroButton.clicks == 0)
bumps = 0
tap("left")
check("left from the first category stays and plays the blocked sound", menu.state.category == 1 and bumps == 1)
cursors = 0
tap("up") tap("up")
check("up twice selects Talents", homeLabel() == "Talents")
check("each move ticks the cursor sound", cursors == 2)
check("while Talents' button is disabled, A stays the menu's", mbind()["PAD1"] == "XIVForeverMenuKey_activate")
tap("activate")
check("and does nothing", menu.isOpen() and micro.TalentMicroButton.clicks == 0)
tap("down")
check("Currency puts A on the game's own Currency binding", mbind()["PAD1"] == "TOGGLECURRENCY" and doer.attrs.type == nil)
ToggleCharacter("TokenFrame")
check("the menu closes once the game opens the tab", not menu.isOpen())
tick(0.2)
_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
check("it reopens where it was", menu.state.category == 1 and homeLabel() == "Currency")
tap("up") tap("up") tap("up")
check("Sit puts A on the game's own Sit/Stand binding, so it stands you up too", homeLabel() == "Sit" and mbind()["PAD1"] == "SITORSTAND"
    and mbind()["SHIFT-PAD1"] == "SITORSTAND" and mbind()["ENTER"] == "SITORSTAND" and doer.attrs.type == nil)
SitStandOrDescendStart()
check("sitting closes the menu", sits == 1 and not menu.isOpen())
tick(0.2)
_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
tap("down")
SitStandOrDescendStart()
check("sitting some other way leaves the menu open on another entry", sits == 2 and menu.isOpen() and homeLabel() == "Spellbook")
tap("up") tap("up")
check("Stance has nothing to open, so the menu runs it itself", homeLabel() == "Stance" and mbind()["PAD1"] == "XIVForeverMenuKey_activate")
tap("activate")
check("it sheathes and closes the menu", sheathes == 1 and not menu.isOpen())
tick(0.2)
_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
for _ = 1, 6 do tap("down") end
check("Bags clicks the game's backpack button", homeLabel() == "Bags" and doer.attrs.clickbutton == MainMenuBarBackpackButton)
tap("left")
check("left at the first category stays there", menu.state.category == 1)
tap("right")
check("Duty starts on the Quest Log", homeLabel() == "Quest Log" and homeItems() == "Quest Log,Group Finder,Adventure Guide,Calendar")
tap("right") tap("right")
check("Travel starts on the Map", homeLabel() == "Map" and homeItems() == "Map,Hearthstone")
check("the Map clicks the minimap's zone button", doer.attrs.type == "click" and doer.attrs.clickbutton == MinimapCluster.ZoneTextButton)
tap("down")
check("Hearthstone uses the item through a secure button", mbind()["PAD1"] == "XIVForeverMenuDo" and _G.XIVForeverMenuDo.attrs.type == "item" and _G.XIVForeverMenuDo.attrs.item == "item:6948")
tap("up")
check("moving back to the Map sets the secure button up for it again", mbind()["PAD1"] == "XIVForeverMenuDo" and doer.attrs.type == "click" and doer.attrs.item == nil)
tap("right")
check("Party starts on Party Members, opening the friends window on its Raid tab", homeLabel() == "Party Members" and doer.attrs.macrotext == "/click QuickJoinToastButton\n/click FriendsFrameTab3")
tap("down")
check("Ready Check is greyed out of a group, and A stays the menu's", homeLabel() == "Ready Check" and mbind()["PAD1"] == "XIVForeverMenuKey_activate")
tap("up") tap("down")
inGroup = true
leader = true
tap("up") tap("down")
check("as group leader, A runs /readycheck through the secure button", mbind()["PAD1"] == "XIVForeverMenuDo" and _G.XIVForeverMenuDo.attrs.type == "macro" and _G.XIVForeverMenuDo.attrs.macrotext == "/readycheck")
_G.XIVForeverMenuDo.scripts.PostClick(_G.XIVForeverMenuDo, "LeftButton", true)
check("and the menu closes after it", not menu.isOpen())
inGroup = false
leader = false
tick(0.2)
_G.XIVForeverMenuOpen.scripts.OnClick(_G.XIVForeverMenuOpen, "LeftButton", true)
tap("right") tap("right")
check("System starts on Hotbar Settings", menu.state.category == 7 and homeLabel() == "Hotbar Settings" and view.homeHelp.text:find("cross hotbar") ~= nil)
check("XIV Forever's settings sit in System, as FFXIV's Character Configuration does", homeItems():find("Hotbar Settings,Control Settings,UI Settings,Nameplate Settings,HUD Layout,Sound Settings,Addon Settings,Edit Mode") ~= nil)
check("the footer says A opens it", footer("Open") ~= nil)
tap("activate")
check("A opens the page", menu.state.mode == "list" and view.page.shown and not view.home.shown)
check("the first setting is selected", selected().key == "crossbar")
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
cursors = 0
tap("nextSection") tap("nextSection") tap("nextSection")
check("R2 reaches Controls, past the section headers", selected().key == "xhbActivation")
check("which has no preview", not view.stage.shown)
check("jumping a section ticks the cursor sound", cursors == 3)
check("the footer says A picks the next value", footer("Next") ~= nil and footer("Reset").label.alpha ~= 0.35)
cursors = 0
tap("right")
check("right changes Trigger mode to Toggle", XIVForeverDB.xhbActivation == "toggle")
check("and ticks the cursor sound", cursors == 1)
check("the cross hotbar picks it up", _G.XIVForeverCrossbar.attrs["xiv-activation"] == "toggle")
local row = nil
for _, r in ipairs(view.rows) do if r.label.shown and r.label.text == "Controls" then row = r end end
check("the row says what it was", row and row.was.shown and row.was.text == "was Hold")
check("and shows the changed dot", row.dot.shown)
check("the detail panel explains it", view.detailTitle.text == "Controls" and view.detailNote.text:find("Changed this visit from Hold") ~= nil)
tap("left") tap("left")
check("left twice wraps to Mixed", XIVForeverDB.xhbActivation == "mixed")
tap("undo")
check("undo puts back the value from when the menu opened", ns.setting("xhbActivation") == "hold")
tap("right")
tap("reset")
check("reset puts back the default", ns.setting("xhbActivation") == "hold")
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

tap("nextTab")
check("R1 goes to the XHB Custom tab", menu.state.tab == 2 and selected().key == "xhbLR")
tap("down")
check("the L2 then R2 bar is a route", selected().key == "xhbLRBar")
tap("activate")
check("a choice with many values opens the picker", menu.state.picker ~= nil and view.picker.shown and not view.cursor.shown)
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
check("R1 goes to the Hotbar Display tab", menu.state.tab == 3 and selected().key == "xhbCooldownText")
tap("nextTab")
check("R1 wraps within Hotbar Settings, back to Cross Hotbar", menu.state.tab == 1 and selected().key == "xhbActivation")
check("the footer's B goes back", footer("Back") ~= nil)
tap("back")
check("B goes back to the main menu on Hotbar Settings", menu.isOpen() and menu.state.mode == "home" and menu.state.category == 7 and homeLabel() == "Hotbar Settings" and view.home.shown and not view.page.shown)
tap("down")
tap("activate")
check("Control Settings opens on its preset", menu.state.tab == 4 and selected().key == "gamePreset")
local shownTabs = 0
for _, button in ipairs(view.tabs) do if button.shown then shownTabs = shownTabs + 1 end end
check("the tab row shows only Control Settings' tabs, as FFXIV's categories do", view.subtitle.text == "Control Settings" and shownTabs == 3)
local savedWrites = 0
for _, write in ipairs(cvarWrites) do
    if not write.temp then
        savedWrites = savedWrites + 1
    end
end
check("by default the XIV Forever preset changes the game's settings for this session only", ns.setting("gamePreset") == "legacy"
    and XIVForeverDB.gamePreset == nil and savedWrites == 0)
tap("nextSection") tap("nextSection")
check("R2 twice reaches Button Configuration", selected().key == "xhbKeyLeft" and footer("Set button") ~= nil and footer("Reset") ~= nil)
local function rowFor(label)
    for _, r in ipairs(view.rows) do if r.label.shown and r.label.text == label then return r end end
    return nil
end
check("with D-pad targeting on, its button rows show normally", menu.rows ~= nil and schema.byKey.navKeyLeft.needs() == nil)
XIVForeverDB.nav = false
menu.render()
check("with it off, its rows say so, and which switch turns them on", schema.byKey.navKeyLeft.needs() == "Off until D-pad targeting is on.")
XIVForeverDB.nav = true
XIVForeverDB.xhbDuty = false
check("the Duty Action row is off while duty action input is off", schema.byKey.xhbKeyDuty.needs() == "Off until duty action input is on.")
XIVForeverDB.xhbDuty = nil
menu.render()
local padCatcher = _G.XIVForeverMenuCatcher
tap("activate")
padCatcher.scripts.OnGamePadButtonDown(padCatcher, "PAD1")
check("a slot button can't become Highlight Left Hotbar", menu.state.capture ~= nil)
padCatcher.scripts.OnGamePadButtonDown(padCatcher, "PADLSHOULDER")
check("LB becomes Highlight Left Hotbar", XIVForeverDB.xhbKeyLeft == "PADLSHOULDER" and ns.Pad.LEFT_TRIGGER == "PADLSHOULDER" and menu.state.capture == nil)
check("the modifier the cross hotbar listens for moves with it", cvarValues.GamePadEmulateShift == "PADLSHOULDER")
tap("down") tap("down")
check("the Change Hotbar Set row", selected().key == "xhbKeySet")
tap("activate")
padCatcher.scripts.OnGamePadButtonDown(padCatcher, "PADLSHOULDER")
check("taking LB for Change Hotbar Set swaps it with Highlight Left Hotbar", XIVForeverDB.xhbKeySet == "PADLSHOULDER" and XIVForeverDB.xhbKeyLeft == "PADRSHOULDER")
check("and the modifier follows Highlight Left Hotbar to RB", cvarValues.GamePadEmulateShift == "PADRSHOULDER" and ns.Pad.SET_KEY == "PADLSHOULDER")
tap("reset")
tap("up") tap("up")
tap("reset")
check("resetting both puts LT and RB back", ns.setting("xhbKeyLeft") == "PADLTRIGGER" and ns.setting("xhbKeySet") == "PADRSHOULDER" and cvarValues.GamePadEmulateShift == "PADLTRIGGER")
tap("nextSection")
check("R2 reaches the shortcuts", selected().key == "keyLayer")
tap("nextSection")
check("R2 reaches the Main menu switch", selected().key == "mainMenu")
tap("down")
check("the open-menu binding sits under it", selected().key == "menuKey")
check("the binding row starts on its primary slot", menu.state.slot == 1 and footer("Slot") ~= nil and footer("Clear") ~= nil)
tap("activate")
check("selecting the binding waits for a button", menu.state.capture ~= nil and _G.XIVForeverMenuCatcher.shown and next(mbind()) == nil)
local catcher = _G.XIVForeverMenuCatcher
catcher.scripts.OnGamePadButtonDown(catcher, "PADLTRIGGER")
check("a trigger alone is held as a modifier, not bound", menu.state.capture ~= nil)
shift = true
catcher.scripts.OnGamePadButtonDown(catcher, "PADBACK")
shift = false
check("L2 + Back is bound to the primary slot", XIVForeverDB.menuKey == "SHIFT-PADBACK" and menu.state.capture == nil and not catcher.shown)
check("the menu keys come back after", mbind()["PADDUP"] == "XIVForeverMenuKey_up")
check("the new binding opens the menu", owner()["SHIFT-PADBACK"] == "XIVForeverMenuOpen" and owner()["PADBACK"] == nil)
tap("activate")
catcher.scripts.OnGamePadButtonDown(catcher, "PADFORWARD")
check("Start can be bound back to the main menu", ns.setting("menuKey") == "PADFORWARD" and menu.state.capture == nil and owner()["PADFORWARD"] == "XIVForeverMenuOpen")
tap("activate")
shift = true
catcher.scripts.OnGamePadButtonDown(catcher, "PADBACK")
shift = false
tap("activate")
catcher.scripts.OnKeyDown(catcher, "ESCAPE")
check("Escape cancels the wait", XIVForeverDB.menuKey == "SHIFT-PADBACK" and menu.state.capture == nil)
tap("activate")
tick(7)
check("the wait times out", menu.state.capture == nil and mbind()["PADDUP"] == "XIVForeverMenuKey_up")
tap("right")
check("right picks the secondary slot", menu.state.slot == 2)
tap("activate")
catcher.scripts.OnKeyDown(catcher, "F10")
check("a key goes in the secondary slot", XIVForeverDB.menuKey == "SHIFT-PADBACK|F10" and owner()["F10"] == "XIVForeverMenuOpen" and owner()["SHIFT-PADBACK"] == "XIVForeverMenuOpen")
tap("activate")
shift = true
catcher.scripts.OnGamePadButtonDown(catcher, "PADBACK")
shift = false
check("binding the primary's button to the secondary moves it", XIVForeverDB.menuKey == "|SHIFT-PADBACK" and owner()["F10"] == nil)
tap("reset")
check("X clears the selected slot", XIVForeverDB.menuKey == "" and owner()["SHIFT-PADBACK"] == nil)
tap("left")
tap("activate")
catcher.scripts.OnGamePadButtonDown(catcher, "PADBACK")
check("Back alone opens the menu with any trigger held", XIVForeverDB.menuKey == "PADBACK" and owner()["PADBACK"] == "XIVForeverMenuOpen" and owner()["CTRL-SHIFT-PADBACK"] == "XIVForeverMenuOpen")

tap("nextTab")
check("R1 goes to Camera", menu.state.tab == 5 and selected().key == "gameYawSpeed")
tap("nextTab")
check("R1 goes to Targeting", menu.state.tab == 6 and selected().key == "gameFullAuto")
tap("nextTab")
check("R1 wraps within Control Settings", menu.state.tab == 4)
tap("back")
check("back on Control Settings", homeLabel() == "Control Settings")
tap("down")
tap("activate")
check("UI Settings opens on Appearance", menu.state.tab == 7 and selected().key == "textFont")
check("Appearance previews the target bar in the side panel", view.stage.shown and targetSampled == view.stage
    and targetSample.shown and view.stage.caption.text == "PREVIEW")
local function shownTabCount()
    local count = 0
    for _, button in ipairs(view.tabs) do if button.shown then count = count + 1 end end
    return count
end
check("its tab row shows UI Settings' nine pages", view.subtitle.text == "UI Settings" and shownTabCount() == 9)
tap("nextTab")
check("R1 goes to the HP & EXP page, which previews the HP and MP bar", menu.state.tab == 8
    and selected().key == "paramBar" and view.stage.shown and paramSample.shown and not targetSample.shown)
tap("nextSection")
check("and its EXP bar section the EXP bar", selected().key == "expBar" and expSample.shown and not paramSample.shown)
tap("nextTab")
check("R1 goes to the Target page", menu.state.tab == 9 and selected().key == "targetBar")
check("the Target page previews the target and focus bars", view.stage.shown and targetSample.shown)
tap("nextTab") tap("nextTab")
check("the Status page shows a live preview in the side panel", menu.state.tab == 11 and selected().key == "statusInfo"
    and view.stage.shown and view.stage.caption.shown and sampled == view.stage and stageSample.shown
    and view.stage.caption.text == "PREVIEW  2X" and not targetSample.shown)
tap("prevTab")
check("the Party List page swaps in its own preview", menu.state.tab == 10 and view.stage.shown and partySample.shown
    and not stageSample.shown and view.stage.caption.text == "PREVIEW")
tap("nextTab") tap("nextTab")
check("the Combat page previews the damage numbers", menu.state.tab == 12 and selected().key == "damageNumbers"
    and view.stage.shown and damageSample.shown and not partySample.shown)
tap("nextSection")
check("and its Cast bar section the cast bar", selected().key == "castBar" and castSample.shown and not damageSample.shown)
tap("nextTab")
check("the Banners tab, with no preview", menu.state.tab == 13 and selected().key == "banners" and not view.stage.shown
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
check("back on UI Settings", homeLabel() == "UI Settings")
tap("down")
check("Nameplate Settings follows", homeLabel() == "Nameplate Settings")
tap("down")
tap("activate")
check("HUD Layout opens on Move for the cross hotbar", menu.state.tab == 20 and selected().label == "Move"
    and selected().kind == "action" and shownTabCount() == 1)
tap("activate")
check("Move hides the menu and outlines the bar, showing every bar", menu.state.mode == "place"
    and ns.MenuView.mover.shown and ns.CrossbarView.preview == true and not ns.MenuView.canvas.shown)
check("and keeps the samples showing while you move it", tickers[#tickers] ~= nil and not tickers[#tickers].cancelled)
overrides["XIVForeverMenu"] = {}
ns.Binds.commit()
check("a binding change underneath while moving puts the menu's keys back on top",
    mbind()["PADDUP"] == "XIVForeverMenuKey_up" and mbind()["PAD2"] == "XIVForeverMenuKey_back"
    and mbind()["PADFORWARD"] == "XIVForeverMenuKey_close")
tap("right") tap("right") tap("up")
check("the D-pad moves it both ways by each row's step", XIVForeverDB.xhbX == 10 and XIVForeverDB.xhbY == 95)
tap("back")
check("B puts it back and returns to the list", menu.state.mode == "list" and tickers[#tickers].cancelled and ns.setting("xhbX") == 0
    and ns.setting("xhbY") == 90 and not ns.MenuView.mover.shown and ns.CrossbarView.preview == false)
tap("activate")
tap("left") tap("down")
tap("activate")
check("A keeps where it is", menu.state.mode == "list" and XIVForeverDB.xhbX == -5 and XIVForeverDB.xhbY == 85)
tap("activate")
tap("reset")
check("X moves it to where it starts", ns.setting("xhbX") == 0 and ns.setting("xhbY") == 90 and ns.setting("xhbAt") == "BOTTOM")
_G.XIVForeverMenu:Hide()
check("a fight hiding the menu ends Move too", not menu.isOpen() and not ns.MenuView.mover.shown
    and tickers[#tickers].cancelled and ns.CrossbarView.preview == false)
menu.open()
tap("activate")
tap("activate")
tap("close")
check("closing the menu from Move ends it", menu.state.mode == "closed" and not ns.MenuView.mover.shown)
menu.open()
tap("activate")
check("the menu comes back on HUD Layout, on the cross hotbar's Move", menu.state.mode == "list" and menu.state.tab == 20
    and selected().id == "xhbMove")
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
check("every element's position, size and transparency sits in HUD Layout", schema.byKey.targetX.tab == "layout"
    and schema.byKey.focusAlpha.tab == "layout" and schema.byKey.partyScale.tab == "layout"
    and schema.byKey.statusX.tab == "layout" and schema.byKey.statusAt.tab == "layout" and schema.byKey.castBarY.tab == "layout"
    and schema.byKey.obtainedX.tab == "layout" and schema.byKey.countdownSize.tab == "layout")
for _ = 1, 80 do
    if selected().key == "targetX" then break end
    tap("down")
end
tap("right")
check("a HUD Layout range applies at once", selected().key == "targetX" and XIVForeverDB.targetX == 40 and targetPreviews > 0)
for _ = 1, 80 do
    if selected().key == "bannerY" then break end
    tap("down")
end
tap("right")
check("a banner's height applies and shows a sample", selected().key == "bannerY" and XIVForeverDB.bannerY == 31
    and bannerPreviews[#bannerPreviews] == "questAccept")
tap("back")
tap("down")
tap("activate")
check("the Sounds page", menu.state.tab == 21 and selected().key == "sounds")
check("a row without a sound offers no Play", footer("Play") == nil)
bumps = 0
tap("play")
check("and R3 there bumps", bumps == 1)
tap("nextSection")
check("the moments section", selected().key == "sound_target")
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
check("a category with one page stays on it", menu.state.tab == 21)
tap("back")
tap("down")
tap("activate")
check("Addon Settings opens on XIV Forever Menus, with no DaylightUI section", menu.state.tab == 22
    and selected().key == "menuEntries" and schema.byKey.targetBarOverride == nil)
check("Masque and XIV Forever Menus have sections there too", schema.byKey.xhbMasque.tab == "addons"
    and schema.byKey.menuEntries.tab == "addons")
tap("back")
for _ = 1, 6 do tap("up") end
check("back on Hotbar Settings", homeLabel() == "Hotbar Settings")
tap("activate")
check("Hotbar Settings remembers Cross Hotbar", menu.state.tab == 1)
check("a page comes back to its row", selected().key == "xhbActivation")

tap("right")
key("try", true)
check("Back starts Try it: the strip shows, the menu hides", menu.state.mode == "try" and view.strip.shown and not view.canvas.shown)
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
tap("undo")
check("undo works from the strip", ns.setting("xhbDisplayType") == 1)
tap("up")
tap("back")
check("B hands the controller back to the game", not menu.state.focus and menu.state.mode == "try" and mbind()["PADDUP"] == nil)
key("try", true)
key("try", false)
check("tapping Back returns to the same row", menu.state.mode == "list" and selected().key == "xhbActivation" and view.canvas.shown and mbind()["PADDUP"] == "XIVForeverMenuKey_up")
key("try", true)
key("try", false)
key("try", true)
tick(0.5)
tap("down")
key("try", false)
key("try", true)
check("from the focused strip, Back goes straight to the menu on the strip's setting", menu.state.mode == "list" and selected().key == "xhbDisplayType")
key("try", false)
check("the release stays in the menu", menu.state.mode == "list")
tap("up")
tap("undo")
key("try", true)
tick(0.5)
check("holding Back in the menu goes straight to the focused strip", menu.state.mode == "try" and menu.state.focus)
key("try", false)
check("and stays there after the release", menu.state.focus)
key("try", true)
key("try", false)
check("Back from there returns to the menu", menu.state.mode == "list")

local before = mbind()["PADDUP"]
overrides["XIVForeverMenu"] = {}
ns.Binds.commit()
check("a binding change underneath puts the menu's keys back on top", mbind()["PADDUP"] == before)

tap("close")
check("Start closes it and frees the pad at once", not menu.isOpen() and next(mbind()) == nil)
tick(0.2)
check("the fade ends with the menu hidden", not _G.XIVForeverMenu.shown)
check("it remembers the tab and row", XIVForeverDB.menu.tab == "crossbar" and XIVForeverDB.menu.rows.crossbar == "xhbActivation")
SlashCmdList.XIVFOREVER("")
check("/xiv opens the main menu where it was", menu.isOpen() and menu.state.mode == "home" and homeLabel() == "Hotbar Settings")
check("opening the menu ends HUD Select so the menu keeps the pad", leftHudSelect > 0)
tap("activate")
check("and the page on its last row", selected().key == "xhbActivation")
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
check("the secure button holds nothing for it", _G.XIVForeverMenuDo.attrs.type == nil)
GameMenuFrame.hook_OnShow(GameMenuFrame)
check("the Esc menu showing closes the main menu and frees the pad", not menu.isOpen() and next(mbind()) == nil)
tick(0.2)
logOutText = "/sleep"
SlashCmdList.XIVFOREVER("")
tap("down")
check("at an inn or in a city, Log Out goes to sleep first", homeLabel() == "Log Out" and mbind()["PAD1"] == "XIVForeverMenuDo"
    and doer.attrs.type == "macro" and doer.attrs.macrotext == "/sleep")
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
        if item.settings == menu.groupIndex("crossbar") then
            menu.state.category, menu.state.item = category, index
        end
    end
end
tap("activate")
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

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
