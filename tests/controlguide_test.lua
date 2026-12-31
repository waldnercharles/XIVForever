local dir = arg[1]
local now = 100
local frames = {}
local regions = 0
local failed = false

local function newObject(kind, name)
    local o = { kind = kind, name = name, scripts = {}, shown = true, alpha = 1, scale = 1, level = 1, points = {},
        attrs = {} }
    setmetatable(o, { __index = function(_, k)
        if type(k) == "string" and k:match("^%u") then
            return function() end
        end
        return nil
    end })
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:IsShown() return self.shown end
    function o:IsVisible() return self.shown end
    function o:SetShown(v) self.shown = v and true or false end
    function o:SetAlpha(a) self.alpha = a end
    function o:SetScale(v) self.scale = v end
    function o:GetEffectiveScale() return self.scale end
    function o:SetPoint(p, rel, relPoint, x, y) self.points[p] = { rel = rel, relPoint = relPoint, x = x, y = y } end
    function o:GetPoint()
        local p, at = next(self.points)
        return p, at.rel, at.relPoint, at.x, at.y
    end
    function o:GetScale() return self.scale end
    function o:GetSize() return self.width, self.height end
    function o:ClearAllPoints() self.points = {} end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:GetWidth() return self.width or 0 end
    function o:GetHeight() return self.height or 0 end
    function o:SetText(t) self.text = t end
    function o:GetStringWidth() return #(self.text or "") * 7 end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:SetGradient(orientation, a, b) self.gradient = { orientation, a.a, b.a, a.r, a.g, a.b } end
    function o:SetShadowOffset(x, y) self.shadow = { x, y } end
    function o:GetAttribute(k) return self.attrs[k] end
    function o:CreateTexture() regions = regions + 1 return newObject("Texture") end
    return o
end

RegisterStateDriver = function() end
NamePlateDriverFrame = { UpdateSoftTargetIconInternal = function() end }
C_NamePlate = C_NamePlate or { GetNamePlates = function() return {} end }
UnitIsGameObject = function() return false end
UnitIsDead = function() return false end
hooksecurefunc = function() end
CreateFrame = function(kind, name, parent)
    local o = newObject(kind, name)
    o.parent = parent
    frames[#frames + 1] = o
    return o
end
function CreateColor(r, g, b, a)
    local color = { r = r, g = g, b = b, a = a }
    function color:SetRGBA(r2, g2, b2, a2) self.r, self.g, self.b, self.a = r2, g2, b2, a2 end
    return color
end
UIParent = newObject("Frame", "UIParent")
UIParent:SetSize(1920, 1080)
GetTime = function() return now end
securecallfunction = function(fn, ...) return fn(...) end
C_Timer = { After = function() end }

local cvars = { GamePadEmulateShift = "PADLTRIGGER", GamePadEmulateCtrl = "PADRTRIGGER",
    GamepadShowPersistentInputLegend = "1" }
local temp = {}
C_CVar = {
    GetCVar = function(name) return cvars[name] end,
    SetTempCVar = function(name, value) temp[name] = value end,
    RemoveTempCVar = function(name) temp[name] = nil end,
}
local fight, group, raid, pet = false, false, false, false
local swapFriendly = false
InCombatLockdown = function() return fight end
IsInGroup = function() return group end
IsInRaid = function() return raid end
UnitExists = function(unit) return unit == "pet" and pet end
GetCVarBool = function(name) return name == "GamepadSwapFriendlyTargetActions" and swapFriendly end

GamepadTargetingState = { NONE = 0, HOSTILE = 1, FRIENDLY = 2, BOTH = 3 }
local visual, hud = 0, false
local visualCallback
GamepadMode = {
    GetTargetingModifierVisualState = function() return visual end,
    IsHUDBindingModifierDown = function() return hud end,
    RegisterTargetModifierVisualStateChanged = function(fn, owner) visualCallback = { fn = fn, owner = owner } end,
}
GamepadRadial = newObject("Frame")
GamepadRadial.shown = false
GameMenuFrame = newObject("Frame")
GameMenuFrame.shown = false
GamepadHudMode = newObject("Frame")
GamepadHudMode.shown = false

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end

local function cells()
    local source = assert(io.open(dir .. "/MenuView.lua")):read("*a")
    local block = source:match("view%.CELLS = (%b{})")
    return assert(loadstring("return " .. block))()
end

GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
load("Layout.lua")
load("Actions.lua")
load("Controls.lua")
load("Pad.lua")
ns.Binds = { claim = function() end, release = function() end, onCommit = function() end, stepped = {}, FOCUS_KEY = "PADBACK" }
ns.AutoRun = { takes = function() return false end, apply = function() end, on = false, hold = false }
load("Keybinds.lua")

local windows, menuOpen, dutyActive = false, false, false
ns.MenuView = { CELLS = cells(), GLYPH_FILES = { Letters = "ButtonsXbox", Shapes = "ButtonsPS" }, GLYPH = 40,
    GLYPH_TEXTURE_W = 512, GLYPH_TEXTURE_H = 256, TEXTURES = "Menu\\" }
ns.Binds.uiFocused = function() return windows end
local voicing, talking = nil, false
ns.Talk = { voicing = function() return voicing end, isOpen = function() return talking end }
ns.Dialogue = { isOpen = function() return talking end }
ns.Menu = { isOpen = function() return menuOpen end }
ns.HudMenu = { isOpen = function() return false end }
ns.CrossbarEdit = { active = false }
ns.Sleep = { active = false }
ns.GameSettings = { gamepad = function() return true end }
ns.DutyList = { shows = function() return true end }
ns.DutyNav = { active = function() return dutyActive end, header = newObject("Frame") }
ns.PartyNav = { built = true, header = newObject("Frame") }
ns.PartyNav.header.attrs["xiv-mode"] = "target"
local crossbarListeners = {}
ns.Crossbar = { PICK = { 5, 8, 6, 7, 1, 4, 2, 3 }, SETS = 8, enabled = true, header = newObject("Frame"),
    onChange = function(fn) crossbarListeners[#crossbarListeners + 1] = fn end }
ns.Appearance = { TEXT = "text", watch = function() end }
ns.watchFonts = function() end
ns.GlowText = {
    new = function()
        local copies = {}
        for i = 1, 8 do
            copies[i] = newObject("FontString")
        end
        return { fs = newObject("FontString"), rings = { { copies = copies, key = "glow", a = 0.5 } } }
    end,
    set = function(text, value) text.fs.text = value end,
    show = function(text, on)
        text.fs.shown = on
        for _, copy in ipairs(text.rings[1].copies) do
            copy.shown = on
        end
    end,
    paint = function(text, palette) text.palette = palette end,
}
local party = newObject("Frame")
party.shown = false
ns.Layout.add("party", party)
load("ControlGuide.lua")

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function fire(event, ...) for _, fn in ipairs(ns.handlers[event] or {}) do fn(event, ...) end end
local function near(a, b) return math.abs(a - b) < 0.001 end

XIVForeverDB = {}
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")

local C = ns.ControlGuide
local live = C.frame
local driver
for _, f in ipairs(frames) do
    if f.scripts.OnUpdate and f ~= ns.Keybinds.zoom and f ~= ns.Keybinds.reach then
        driver = f
    end
end

local function tick()
    driver.scripts.OnUpdate(driver, C.TICK)
end

local function rows()
    local out = {}
    for i = 1, C.count do
        local row = C.list[i]
        out[i] = row.label .. "|" .. (row.a or "") .. "|" .. (row.b or "")
    end
    return table.concat(out, "\n")
end

local function same(list)
    return rows() == table.concat(list, "\n")
end

local function drawnAll()
    for i = 1, C.count do
        local row = C.list[i]
        if not row.a or not ns.MenuView.CELLS[row.a] or (row.b and not ns.MenuView.CELLS[row.b]) then
            return false
        end
    end
    return true
end

check("the game's legend is turned off for this session", temp.GamepadShowPersistentInputLegend == "0")
check("the guide follows the game's delayed L1/R1 state", visualCallback and visualCallback.fn == C.update)
check("the guide shows out of a fight", live.shown and C.mode == "play")
check("with what each button does by default", same({
    "Next Enemy, (Hold) Choose Set|PADRSHOULDER|",
    "(Tap/Hold) Friendly Targeting|PADLSHOULDER|",
    "(Hold) Shortcuts|PADLSHOULDER|PADRSHOULDER",
    "Cycle Party List|DIRPADVERTICAL|",
    "Cycle Enemies|DIRPADHORIZONTAL|",
    "Draw/Sheathe Weapon|PADLSTICK|",
    "Target Under Cursor|PADRSTICK|",
    "Main Menu|PADFORWARD|",
    "Duty List Cursor|PADBACK|",
}))
check("every button has its art", drawnAll())

XIVForeverDB.controls = "xiv"
ns.AutoRun.on, ns.AutoRun.hold = true, true
C.fill("play")
check("the XIV preset shows R1's set tap, L1's run and hold, the face buttons and the stick clicks", same({
    "Next Hotbar Set, (Hold) Choose Set|PADRSHOULDER|",
    "Auto-run, (Hold) Shortcuts|PADLSHOULDER|",
    "Cycle Party List|DIRPADVERTICAL|",
    "Cycle Enemies|DIRPADHORIZONTAL|",
    "Jump|PAD4|",
    "Cancel Target|PAD2|",
    "Map|PAD3|",
    "Select Target/Confirm|PAD1|",
    "Draw/Sheathe Weapon|PADLSTICK|",
    "Toggle between 1st/3rd Person|PADRSTICK|",
    "Main Menu|PADFORWARD|",
    "Duty List Cursor|PADBACK|",
}))
C.fill("l1")
check("and holding L1 shows its shortcuts", same({
    "Target Filter: Friends and NPCs|PAD4|",
    "Target Filter: Enemies|PAD2|",
    "Target Filter: Party Members|PAD3|",
    "Target Filter: Players|PAD1|",
    "Cycle Up through Enmity List|PADDUP|",
    "Cycle Down through Enmity List|PADDDOWN|",
    "Take Screenshot|PADFORWARD|",
    "Hide Interface|PADBACK|",
    "Zoom Camera|PADRSTICKVERTICAL|",
    "Draw/Sheathe Weapon or Dismount|PADRSHOULDER|",
}))
check("all with their art", drawnAll())
ns.Keybinds.l1Held = true
tick()
check("the guide switches to them while L1 is held", C.mode == "l1")
ns.Keybinds.l1Held = false
tick()
check("and back when it's let go", C.mode == "play")
XIVForeverDB.controls = nil
ns.AutoRun.on, ns.AutoRun.hold = false, false
C.changed()
tick()

local first = C.live.rows[1]
check("the first glyph is R1's art from the button sheet", first.glyphs[1].texture == "Menu\\ButtonsXbox"
    and near(first.glyphs[1].coords[1], 80 / 512) and first.glyphs[1].width == C.GLYPH and not first.glyphs[2].shown)
check("its label starts after the glyph", near(first.text.fs.points.LEFT.x, C.INSET + C.GLYPH + C.GAP)
    and near(first.text.fs.points.LEFT.y, -(C.INSET + C.PITCH / 2)))
local third = C.live.rows[3]
check("two glyphs overlap a little", near(third.glyphs[2].points.TOPLEFT.x, C.INSET + C.GLYPH - C.OVERLAP)
    and near(third.text.fs.points.LEFT.x, C.INSET + 2 * C.GLYPH - C.OVERLAP + C.GAP))
check("one column of nine rows", near(live.height, 2 * C.INSET + 9 * C.PITCH))

check("the default background is the blue cloud", C.live.rows[1].pill.left.shown == false)
local cloud = first.cloud
local CL = C.CLOUD
check("each row has a soft glow at the blue's strength, in the hotbar-help blue", cloud.left.shown
    and cloud.middle.shown and cloud.right.shown and cloud.left.texture == C.GLOW
    and near(cloud.left.gradient[2], C.STYLES.blue.cloud) and near(cloud.left.gradient[6], 132 / 255)
    and cloud.left.gradient[1] == "HORIZONTAL")
check("it rises before the glyph and centres on the row, tall enough to meet its neighbours",
    near(cloud.left.points.TOPLEFT.x, C.INSET - CL.left - 3 * CL.rise)
    and near(-cloud.left.points.TOPLEFT.y + cloud.left.height / 2, C.INSET + C.PITCH / 2)
    and cloud.left.height > 2 * C.PITCH)
local textRight = first.text.fs.points.LEFT.x + first.text.fs:GetStringWidth()
check("it fades past the end of the label", near(cloud.right.points.TOPLEFT.x + 3 * CL.fall, textRight + CL.right)
    and near(cloud.right.width, 6 * CL.fall) and near(cloud.middle.points.TOPLEFT.x + cloud.middle.width,
    cloud.right.points.TOPLEFT.x))
check("it weakens toward the right, with no step between pieces", near(cloud.left.gradient[3], cloud.middle.gradient[2])
    and near(cloud.middle.gradient[3], cloud.right.gradient[2]) and cloud.middle.gradient[3] < cloud.middle.gradient[2]
    and near(cloud.right.gradient[3], C.STYLES.blue.cloud * (1 - C.STYLES.blue.fade)))
check("the right cap mirrors the left", cloud.right.coords[1] == C.GLOW_CAP and cloud.right.coords[2] == 0)
local short = C.live.rows[4].cloud
check("a shorter label gets a shorter glow", short.right.points.TOPLEFT.x < cloud.right.points.TOPLEFT.x)
check("white text with a dark blue shadow and no glow", first.text.palette == C.STYLES.blue
    and first.text.fs.shadow[1] == 1 and not first.text.rings[1].copies[1].shown)

check("it sits top left, clear of the party list below it", live.points.TOPLEFT and live.points.TOPLEFT.x == 4
    and live.points.TOPLEFT.y == -10 and -10 - live.height > -300)

fight = true
tick()
check("in a fight Start isn't the main menu", C.count == 8 and not rows():find("Main Menu"))
fight = false
tick()
check("and it's back after", C.count == 9)

local made
ns.Crossbar.header.attrs["xiv-mode"] = "L"
C.update()
check("holding L2 hides it", not live.shown)
ns.Crossbar.header.attrs["xiv-mode"] = "PICK"
C.update()
check("holding R1 lists the sets", live.shown and C.mode == "pick" and same({
    "Set 1|PAD4|", "Set 2|PAD2|", "Set 3|PAD1|", "Set 4|PAD3|",
    "Set 5|PADDUP|", "Set 6|PADDRIGHT|", "Set 7|PADDDOWN|", "Set 8|PADDLEFT|",
    "(Hold) Shortcuts|PADLSHOULDER|",
}))
ns.Crossbar.header.attrs["xiv-layer-on"] = 1
C.update()
check("L1 + R1 lists the shortcut windows", C.mode == "layer" and C.count == 13 and drawnAll()
    and C.list[1].label == "Character" and C.list[13].label == "Zoom Camera" and C.list[13].a == "PADRSTICKVERTICAL")
check("in two columns of seven and six", near(live.height, 2 * C.INSET + 7 * C.PITCH)
    and C.live.rows[8].text.fs.points.LEFT.x > C.live.rows[1].text.fs.points.LEFT.x + 50)
local function glowEnd(row) return row.cloud.right.points.TOPLEFT.x + 3 * C.CLOUD.fall - C.CLOUD.right end
local function labelEnd(row) return row.text.fs.points.LEFT.x + row.text.fs:GetStringWidth() end
check("each line's glow runs from the first column through the second, filling the gap", C.live.rows[1].cloud.middle.shown
    and not C.live.rows[8].cloud.middle.shown and near(glowEnd(C.live.rows[1]), labelEnd(C.live.rows[8]))
    and near(C.live.rows[1].cloud.left.points.TOPLEFT.x, C.INSET - C.CLOUD.left - 3 * C.CLOUD.rise))
check("and a line with nothing in the second column ends at its own label", near(glowEnd(C.live.rows[7]),
    labelEnd(C.live.rows[7])))
ns.Crossbar.header.attrs["xiv-layer-on"] = nil
ns.Crossbar.header.attrs["xiv-mode"] = "none"
C.update()
check("letting go brings the usual rows back", C.mode == "play" and C.count == 9)
made = regions
ns.Crossbar.header.attrs["xiv-mode"] = "PICK"
ns.Crossbar.header.attrs["xiv-layer-on"] = 1
C.update()
ns.Crossbar.header.attrs["xiv-layer-on"] = nil
ns.Crossbar.header.attrs["xiv-mode"] = "none"
C.update()
check("redrawing reuses its rows", regions == made)

visual = GamepadTargetingState.FRIENDLY
C.update()
check("holding L1 solo lists the game's friendly actions", same({
    "Mark Target|PAD4|", "Target Yourself|PAD1|", "Assist|PAD2|", "(Hold) Shortcuts|PADRSHOULDER|",
}))
group, pet = true, true
C.update()
check("in a group with a pet it adds party members and your pet", same({
    "Target Party Members|DIRPAD|", "Mark Target|PAD4|", "Target Yourself|PAD1|", "Target Pet|PAD3|", "Assist|PAD2|",
    "(Hold) Shortcuts|PADRSHOULDER|",
}))
swapFriendly = true
visual = GamepadTargetingState.NONE
C.update()
visual = GamepadTargetingState.FRIENDLY
C.update()
check("swapped friendly actions move to the D-pad", same({
    "Mark Target|PADDUP|", "Target Yourself|PADDDOWN|", "Target Pet|PADDLEFT|", "Assist|PADDRIGHT|",
    "(Hold) Shortcuts|PADRSHOULDER|",
}))
swapFriendly, group, pet = false, false, false
visual = GamepadTargetingState.NONE
C.update()

ns.PartyNav.header.attrs["xiv-mode"] = "healer"
tick()
check("the healer D-pad moves a cursor and flicks cycle enemies",
    rows():find("Party List Cursor|DIRPAD|", 1, true) and rows():find("(Flick) Cycle Enemies|PADRSTICKHORIZONTAL|", 1, true))
ns.PartyNav.header.attrs["xiv-mode"] = "target"
tick()

XIVForeverDB.bind_mainMenu = "SHIFT-PADFORWARD"
C.changed()
check("a menu button paired with L2 shows both", rows():find("Main Menu|PADLTRIGGER|PADFORWARD", 1, true))
XIVForeverDB.bind_mainMenu = "CTRL-M"
C.changed()
check("a keyboard key is named in the label", rows():find("Ctrl + M: Main Menu||", 1, true))
XIVForeverDB.bind_mainMenu = nil

XIVForeverDB.xhbSetChange = false
C.changed()
check("without set picks R1 is the game's again", same({
    "(Tap/Hold) Enemy Targeting|PADRSHOULDER|",
    "(Tap/Hold) Friendly Targeting|PADLSHOULDER|",
    "(Hold) Shortcuts|PADLSHOULDER|PADRSHOULDER",
    "Cycle Party List|DIRPADVERTICAL|",
    "Cycle Enemies|DIRPADHORIZONTAL|",
    "Draw/Sheathe Weapon|PADLSTICK|",
    "Target Under Cursor|PADRSTICK|",
    "Main Menu|PADFORWARD|",
    "Duty List Cursor|PADBACK|",
}))
visual = GamepadTargetingState.HOSTILE
C.update()
check("and holding it lists the game's enemy actions", same({
    "Mark Target|PAD4|", "Last Enemy|PAD1|", "Ranged Attack|PAD3|", "Assist|PAD2|", "(Hold) Shortcuts|PADLSHOULDER|",
}))
check("rows it no longer needs drop their glow", C.live.rows[5].cloud.middle.shown and not C.live.rows[6].cloud.middle.shown
    and not C.live.rows[9].cloud.left.shown)
visual = GamepadTargetingState.BOTH
C.update()
check("both shoulders list the L1 + R1 rows over the game's shortcuts, which keeps zoom", C.mode == "shortcuts" and same({
    "Character|PAD4|", "Bags|PAD2|", "Map|PAD3|", "Spellbook|PAD1|", "Talents|PADDUP|", "Professions|PADDRIGHT|",
    "Group Finder|PADDDOWN|", "Friend List|PADDLEFT|", "Auto-run|PADLSTICK|", "Look Behind|PADRSTICK|",
    "Radial Menu|PADFORWARD|", "Hide Interface|PADBACK|", "Zoom|PADRSTICKVERTICAL|",
}) and drawnAll())
visual = GamepadTargetingState.NONE
XIVForeverDB.xhbSetChange = nil
XIVForeverDB.bind_stance = ""
XIVForeverDB.bind_point = ""
C.changed()
check("the sticks' own jobs come back when the shortcuts are off",
    rows():find("Auto-Run|PADLSTICK|", 1, true) and rows():find("Ping|PADRSTICK|", 1, true))
XIVForeverDB.bind_stance = nil
XIVForeverDB.bind_point = nil

XIVForeverDB.controls = "wow"
ns.Pad.load()
C.changed()
check("the WoW preset leaves L1 and R1 to the game, with auto-run on L3, ping on R3 and Start the game's", same({
    "(Tap/Hold) Enemy Targeting|PADRSHOULDER|",
    "(Tap/Hold) Friendly Targeting|PADLSHOULDER|",
    "(Hold) Shortcuts|PADLSHOULDER|PADRSHOULDER",
    "Auto-run|PADLSTICK|",
    "Ping|PADRSTICK|",
    "Duty List Cursor|PADBACK|",
}))
visual = GamepadTargetingState.BOTH
C.update()
check("and its L1 + R1 keeps the game's shortcuts, with D-pad left and right changing sets", same({
    "Buffs|PAD4|", "Bags|PAD2|", "Draw or Sheathe|PAD3|", "Focus Target|PAD1|", "Quest Tracker|PADDUP|",
    "Next Hotbar Set|PADDRIGHT|", "Chat|PADDDOWN|", "Previous Hotbar Set|PADDLEFT|", "Center Camera|PADLSTICK|",
    "Flip Camera|PADRSTICK|", "Zoom|PADRSTICKVERTICAL|",
}))
visual = GamepadTargetingState.NONE
XIVForeverDB.controls = nil
ns.Pad.load()
C.changed()

windows = true
tick()
check("a game window lists its cursor and window buttons", same({
    "Window Cursor|PADBACK|", "Previous Window|PADLTRIGGER|", "Next Window|PADRTRIGGER|",
}))
fight = true
tick()
check("in a fight the triggers stay the hotbar's", C.mode == "play")
fight, windows = false, false
tick()

dutyActive = true
local duty = ns.DutyNav.header.attrs
duty["xiv-mode"], duty["xiv-key-up"], duty["xiv-key-down"] = "list", "PADDUP", "PADDDOWN"
duty["xiv-key-left"], duty["xiv-key-right"] = "PADDLEFT", "PADDRIGHT"
duty["xiv-key-confirm"], duty["xiv-key-cancel"], duty["xiv-key-sub"] = "PAD1", "PAD2", "PAD3"
tick()
check("the Duty List cursor lists its buttons", same({
    "Move Cursor|DIRPADVERTICAL|", "Key Item|DIRPADHORIZONTAL|", "Select|PAD1|", "Quest Menu|PAD3|", "Leave|PAD2|",
}))
duty["xiv-mode"] = "menu"
tick()
check("and its menu's", same({ "Move Cursor|DIRPADVERTICAL|", "Confirm|PAD1|", "Back|PAD2|" }))
duty["xiv-mode"], duty["xiv-key-pause"], duty["xiv-key-replay"], duty["xiv-key-hud"] = "box", "PAD3", "PAD4", "PADBACK"
voicing = "playing"
tick()
check("HUD Select on the text box lists its voice buttons", same({
    "Pause|PAD3|", "Replay|PAD4|", "Stop|PAD2|", "Switch|PADBACK|",
}))
voicing = "paused"
tick()
check("and X reads Resume while the voice is paused", same({
    "Resume|PAD3|", "Replay|PAD4|", "Stop|PAD2|", "Switch|PADBACK|",
}))
dutyActive = false
voicing = nil
talking = true
tick()
check("a conversation lists its own buttons", same({ "Next|PAD1|", "Leave|PAD2|" }))
voicing = "playing"
tick()
check("with Pause and Replay while a voice reads it", same({
    "Next|PAD1|", "Pause|PAD3|", "Replay|PAD4|", "Leave|PAD2|",
}))
voicing, talking = nil, false
tick()

menuOpen = true
tick()
check("an open menu hides it", not live.shown)
C.preview()
check("a preview shows it over the menu", live.shown and C.mode == "play")
now = now + C.PREVIEW + 0.1
tick()
check("until the preview ends", not live.shown)
menuOpen = false
tick()

XIVForeverDB.guideBacking = "pills"
C.changed()
check("pills draw behind each label with no cloud", C.live.rows[1].pill.middle.shown and not cloud.middle.shown
    and near(C.live.rows[1].pill.left.points.TOPLEFT.x, C.live.rows[1].text.fs.points.LEFT.x - C.PILL_PAD))
XIVForeverDB.guideBacking = "bare"
C.changed()
check("None leaves only cream text in its glow", not C.live.rows[1].pill.middle.shown and not cloud.middle.shown
    and C.live.rows[1].text.rings[1].copies[1].shown and C.live.rows[1].text.fs.shadow[1] == 0
    and C.live.rows[1].text.palette == C.STYLES.bare)
XIVForeverDB.guideBacking = "duty"
C.changed()
check("Duty List is a fainter cloud with the Duty List's blue text", cloud.middle.shown
    and near(cloud.left.gradient[2], C.STYLES.duty.cloud) and C.live.rows[1].text.rings[1].copies[1].shown)
XIVForeverDB.guideBacking = nil

check("the room it takes in play is kept for the status bars", C.usual.width == live.width and C.usual.height == live.height
    and C.usual.points.TOPLEFT.x == live.points.TOPLEFT.x)
fight = true
local kept = C.usual.height
C.changed()
check("and doesn't follow its rows through a fight", live.height ~= kept and C.usual.height == kept)
fight = false
C.changed()

XIVForeverDB.guideScale = 150
XIVForeverDB.guideAlpha = 40
C.changed()
check("its size and transparency follow HUD Layout", near(live.scale, 1.5) and near(live.alpha, 0.6))
XIVForeverDB.guideScale, XIVForeverDB.guideAlpha = nil, nil

party.shown = true
function party:GetRect() return 24, 600, 300, 180 end
function live:GetRect() return 4, 1070 - 400, 300, 400 end
C.changed()
check("a party list it would cover pushes it below", near(live.points.TOPLEFT.y, -10 - (1070 - 600) - ns.Layout.CLEAR_GAP))
party.shown = false
live.GetRect = nil

XIVForeverDB.guide = "game"
C.changed()
check("Default gives the game's legend back", temp.GamepadShowPersistentInputLegend == nil and not live.shown)
XIVForeverDB.guide = "none"
C.changed()
check("Hidden keeps both off", temp.GamepadShowPersistentInputLegend == "0" and not live.shown)
XIVForeverDB.guide = nil
C.changed()
check("XIV Forever shows ours again", live.shown and temp.GamepadShowPersistentInputLegend == "0")

local stage = CreateFrame("Frame")
stage:SetSize(788, 300)
local root, zoom = C.sample(stage)
check("the side panel draws the usual rows", root == C.panel.root and root.points.CENTER.rel == stage
    and C.panel.shown == 9)
check("shrunk to fit the stage", zoom < 1 and near(zoom, (300 - 2 * C.SIDE.pad) / root.height)
    and near(root.scale, zoom))
check("the live guide keeps its own rows", live.shown and C.live.rows[1].text.fs.text == "Next Enemy, (Hold) Choose Set")

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
