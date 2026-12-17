local dir = arg[1]
local now = 100
local frames = {}
local failed = false
local loading = {}
local timers = {}

local function newObject(kind, name)
    local o = { kind = kind, name = name, scripts = {}, shown = true, alpha = 1, points = {}, events = {} }
    setmetatable(o, { __index = function(_, k)
        if type(k) == "string" and k:match("^%u") then
            return function() end
        end
        return nil
    end })
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:GetScript(k) return self.scripts[k] end
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:SetShown(v) self.shown = v and true or false end
    function o:IsShown() return self.shown end
    function o:SetAlpha(a) self.alpha = a end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel = rel, relPoint = relPoint, x = x or 0, y = y or 0 } end
    function o:ClearAllPoints() self.points = {} end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:CreateTexture() return newObject("Texture") end
    function o:CreateFontString() return newObject("FontString") end
    function o:SetFont(path, size, flags)
        self.font, self.size, self.flags = path, size, flags
        return not loading[path]
    end
    function o:GetFont() return self.font, self.size, self.flags end
    function o:SetText(t) assert(self.kind ~= "FontString" or self.font, "FontString:SetText(): Font not set") self.text = t end
    function o:SetTextColor(r, g, b, a) self.color = { r, g, b, a } end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:SetVertexColor(r, g, b, a) self.vertex = { r, g, b, a } end
    function o:RegisterEvent(e) self.events[e] = true end
    function o:RegisterUnitEvent(e, unit) self.events[e] = unit end
    function o:UnregisterAllEvents() self.events = {} end
    function o:GetEffectiveScale() return self.effectiveScale or 1 end
    function o:GetWidth() return self.width or 0 end
    function o:GetHeight() return self.height or 0 end
    function o:GetStringWidth() return #tostring(self.text or "") * (self.size or 0) / 2 end
    function o:SetScale(k) self.scale = k end
    function o:GetTop() return self.top end
    function o:GetCenter()
        if self.cx then return self.cx, self.cy end
        local p = self.points.CENTER
        if not p then return nil end
        local bx, by = 0, 0
        if p.relPoint == "TOP" then
            bx, by = p.rel.cx, p.rel.top
        elseif p.relPoint == "CENTER" then
            bx, by = 960, 540
        end
        return bx + p.x, by + p.y
    end
    return o
end

CreateFrame = function(kind, name)
    local o = newObject(kind, name)
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject("Frame", "UIParent")
function UIParent:GetHeight() return 1080 end
GetTime = function() return now end
C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end }
securecallfunction = function(fn, ...) return fn(...) end

local secretMeta = {
    __secret = true,
    __lt = function() error("compared a secret") end,
    __le = function() error("compared a secret") end,
    __add = function() error("added a secret") end,
    __concat = function() error("joined a secret") end,
}
local function secret(label) return setmetatable({ label = label }, secretMeta) end
issecretvalue = function(v) return type(v) == "table" and getmetatable(v) == secretMeta end

C_StringUtil = { TruncateWhenZero = function(n)
    if issecretvalue(n) then return secret("text of " .. n.label) end
    if n == 0 then return "" end
    return tostring(math.floor(n))
end }

local cvars = {
    floatingCombatTextCombatDamageDirectionalScale_v2 = "1",
    floatingCombatTextFloatMode_v2 = "1",
    floatingCombatTextCombatDamage_v2 = "1",
    floatingCombatTextCombatHealing_v2 = "1",
    floatingCombatTextPetMeleeDamage_v2 = "1",
    floatingCombatTextPetSpellDamage_v2 = "1",
    nameplateShowEnemies = "1",
    enableFloatingCombatText = "1",
}
local savedCVars = {}
C_CVar = {
    GetCVar = function(name) return cvars[name] end,
    SetCVar = function(name, value)
        if savedCVars[name] ~= nil then
            savedCVars[name] = tostring(value)
            return
        end
        cvars[name] = tostring(value)
    end,
    SetTempCVar = function(name, value)
        if savedCVars[name] == nil then
            savedCVars[name] = cvars[name]
        end
        cvars[name] = tostring(value)
    end,
    RemoveTempCVar = function(name)
        if savedCVars[name] ~= nil then
            cvars[name] = savedCVars[name]
            savedCVars[name] = nil
        end
    end,
}
local function savedCVar(name) return savedCVars[name] or cvars[name] end
local combat = false
InCombatLockdown = function() return combat end
local grouped = false
IsInGroup = function() return grouped end
DAMAGE_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
CombatTextFont = newObject("Font", "CombatTextFont")
CombatTextFont.font = { "Fonts\\FRIZQT__.TTF", 25, "OUTLINE" }
function CombatTextFont:GetFont() return self.font[1], self.font[2], self.font[3] end
function CombatTextFont:SetFont(path, size, flags) self.font = { path, size, flags } return true end

local plateA = newObject("Frame")
plateA.cx, plateA.top = 500, 400
local plateB = newObject("Frame")
plateB.cx, plateB.top = 800, 420
local plateFor = { nameplate1 = plateA, nameplate2 = plateB, nameplate3 = plateB, target = plateA }
local hostile = { nameplate1 = true, nameplate3 = true, target = true, softenemy = true }
C_NamePlate = { GetNamePlateForUnit = function(unit) return plateFor[unit] end }
UnitCanAttack = function(_, unit) return hostile[unit] == true end

local spells = {
    [100] = { name = "Fireball", icon = 135812, harmful = true },
    [101] = { name = "Sinister Strike", icon = 136189, harmful = true },
    [75] = { name = "Auto Shot", icon = 132369, harmful = true, auto = true },
    [6603] = { name = "Attack", icon = 135274, harmful = true, attack = true },
    [1243] = { name = "Power Word: Fortitude", icon = 135987 },
}
C_Spell = {
    IsSpellHarmful = function(id) return spells[id].harmful == true end,
    IsAutoRepeatSpell = function(id) return spells[id].auto == true end,
    IsAutoAttackSpell = function(id) return spells[id].attack == true end,
    GetSpellName = function(id) return spells[id].name end,
    GetSpellTexture = function(id) return spells[id].icon end,
}

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end

GetLocale = function() return "enUS" end
load("Core.lua")
load("Media.lua")
load("Appearance.lua")
local FIGURES = ns.MEDIA .. "Fonts\\Jupiter Pro Figures.otf"
local JUPITER = ns.MEDIA .. "Fonts\\Jupiter Pro Regular.otf"
local BLANK = ns.MEDIA .. "Fonts\\Blank.ttf"
local fonts = { ["XIV Jupiter Figures"] = FIGURES, ["XIV Jupiter"] = JUPITER }
ns.sharedMedia = function() return { Fetch = function(_, _, name) return fonts[name] end } end
load("FlyText.lua")
load("Damage.lua")

local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

local fly = ns.FlyText
local dmg = ns.Damage
local root = _G.XIVForeverFlyText
local plates, selves = fly.plates, fly.selves

local function unitCombat(unit, event, flags, amount, school)
    for _, f in ipairs({ plates, selves }) do
        local want = f.events.UNIT_COMBAT
        if want == true or want == unit then
            f.scripts.OnEvent(f, "UNIT_COMBAT", unit, event, flags, amount, school)
        end
    end
end
local function unnamed(slot) return not slot.label.shown or slot.name.text == "" end
local function typed(slot, kind)
    return slot.label.shown and slot.icon.shown and slot.icon.texture == fly.TYPES and slot.icon.coords[1] == fly.TYPE_COORDS[kind][1]
end
local function cast(spellID)
    if plates.events.UNIT_SPELLCAST_SUCCEEDED == "player" then
        plates.scripts.OnEvent(plates, "UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-1", spellID)
    end
end
local function removed(unit)
    if plates.events.NAME_PLATE_UNIT_REMOVED then
        plates.scripts.OnEvent(plates, "NAME_PLATE_UNIT_REMOVED", unit)
    end
end
local function run(seconds)
    for _ = 1, math.floor(seconds / 0.05 + 0.5) do
        now = now + 0.05
        local step = root.scripts.OnUpdate
        if step then step(root, 0.05) end
    end
end
local function live()
    local n = 0
    for _, s in ipairs(fly.slots) do if s.live then n = n + 1 end end
    return n
end
local function newest() return fly.slots[fly.head] end
local function clear() run(fly.LIFE + 0.1) end
local function near(a, b) return math.abs(a - b) < 0.001 end
local function sameGlow(s)
    for _, g in ipairs(s.glows) do
        if g.text ~= s.number.text then return false end
    end
    return true
end

XIVForeverDB = {}
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")

check("FFXIV flying text is the default", dmg.mode() == "ffxiv" and fly.dealt and fly.incoming and fly.names)
check("Hide XP over kills is on by default: the game's number font is blank for the next login",
    DAMAGE_TEXT_FONT == BLANK and CombatTextFont.font[1] == FIGURES and not dmg.blank
    and dmg.loginNote():find("next time you log in") ~= nil)
XIVForeverDB.damageHideXP = false
dmg.changed()
check("the game's numbers use Jupiter Figures", DAMAGE_TEXT_FONT == FIGURES and CombatTextFont.font[1] == FIGURES
    and dmg.loginNote() == nil)
check("ours too", fly.face == FIGURES)
check("the game's own numbers over enemies are off",
    cvars.floatingCombatTextCombatDamage_v2 == "0" and cvars.floatingCombatTextCombatHealing_v2 == "0"
    and cvars.floatingCombatTextPetMeleeDamage_v2 == "0" and cvars.floatingCombatTextPetSpellDamage_v2 == "0")
check("and so is the game's text over you", cvars.enableFloatingCombatText == "0" and savedCVar("enableFloatingCombatText") == "1")
check("only for this session: the saved values stay the player's", savedCVar("floatingCombatTextCombatDamage_v2") == "1"
    and savedCVar("floatingCombatTextPetSpellDamage_v2") == "1" and XIVForeverDB.damageWorld == nil)
check("it listens to nameplates, casts and the player", plates.events.UNIT_COMBAT == true and plates.events.NAME_PLATE_UNIT_REMOVED and plates.events.NAME_PLATE_UNIT_ADDED
    and plates.events.UNIT_SPELLCAST_SUCCEEDED == "player" and selves.events.UNIT_COMBAT == "player")
check("the pool is made once at its bound", #fly.slots == fly.MAX)

fonts["XIV Jupiter Figures"] = nil
dmg.changed()
check("with no Figures font registered it falls back to Jupiter", DAMAGE_TEXT_FONT == JUPITER and fly.face == JUPITER)
fonts["XIV Jupiter Figures"] = FIGURES
dmg.changed()

loading[FIGURES] = true
dmg.changed()
check("while the Figures file still loads, Jupiter stands in", DAMAGE_TEXT_FONT == JUPITER and fly.face == JUPITER)
loading[FIGURES] = nil
now = now + ns.FONT_STEP
local due = timers
timers = {}
for _, t in ipairs(due) do t.fn() end
check("and Figures takes over once it loads", DAMAGE_TEXT_FONT == FIGURES and fly.face == FIGURES
    and next(ns.fontWaits) == nil)

unitCombat("nameplate1", "WOUND", "", 1234, 1)
unitCombat("target", "WOUND", "", 1234, 1)
unitCombat("softenemy", "WOUND", "", 1234, 1)
unitCombat("party1", "WOUND", "", 1234, 1)
local s = newest()
check("a hit on an enemy's nameplate draws once", live() == 1 and s.number.text == "1234" and sameGlow(s))
check("at the top of that nameplate", s.frame.points.CENTER.rel == plateA and s.frame.points.CENTER.relPoint == "TOP")
check("orange, unnamed, no !", s.kind == "dealt" and s.glows[1].color[1] == 1 and unnamed(s) and not s.bang.shown)
check("with FFXIV's blue sword for a physical hit, as on its auto-attacks", typed(s, "physical") and s.number.points.LEFT ~= nil)
check("in 25 px Jupiter Figures at 1080p", s.number.size == 25 and s.number.font == FIGURES and s.glows[8].font == FIGURES)

local y0 = s.frame.points.CENTER.y
run(1)
check("it rises about 70 px a second", math.abs(s.frame.points.CENTER.y - y0 - 70) < 1 and s.frame.alpha == 1)
run(fly.LIFE - 1 - 0.15)
check("it fades at the end", s.frame.alpha < 1 and s.frame.alpha > 0)
run(0.3)
check("then it's gone and nothing updates", not s.live and not s.frame.shown and root.scripts.OnUpdate == nil)

local hidden = secret("amount")
local ok = pcall(unitCombat, "nameplate1", "WOUND", "", hidden, 1)
s = newest()
check("a secret amount shows without being read", ok and issecretvalue(s.number.text) and sameGlow(s))
unitCombat("nameplate1", "WOUND", "ABSORB", 0, 1)
check("a zero hit shows no number", newest().number.text == "")
unitCombat("nameplate1", "WOUND", "CRITICAL", 4321, 1)
s = newest()
check("a crit is larger with FFXIV's !", s.bang.shown and s.bangGlow.shown and s.number.size == 25 * fly.CRIT)
unitCombat("nameplate1", "DODGE", "", 0, 1)
s = newest()
check("a dodge says so in grey", s.number.text == "Dodge" and s.kind == "avoided" and not s.bang.shown and s.number.size == 25 * fly.WORD)
unitCombat("nameplate1", "IMMUNE", "", 0, 1)
check("immune reads Invulnerable", newest().number.text == "Invulnerable")
local before = live()
unitCombat("nameplate2", "WOUND", "", 50, 1)
unitCombat("nameplate1", "HEAL", "", 50, 1)
unitCombat("nameplate1", "ENERGIZE", "", 50, 1)
check("friendly plates, heals on enemies and power gains draw nothing", live() == before)
clear()

unitCombat("nameplate1", "WOUND", "", 100, 1)
unitCombat("nameplate1", "WOUND", "", 200, 1)
local older, newer = fly.slots[fly.head - 1], newest()
check("a second hit pushes the first up a line", older.push >= newer.room - 0.01)
run(0.5)
check("older text stays above newer", older.frame.points.CENTER.y - newer.frame.points.CENTER.y >= newer.room - 0.5)
clear()

cast(100)
now = now + 0.6
unitCombat("nameplate1", "WOUND", "", 900, 4)
s = newest()
check("your cast names its hit", s.label.shown and s.name.text == "Fireball")
check("with FFXIV's purple wand for a magical one", typed(s, "magical"))
check("name and icon left of the number", s.name.points.RIGHT.rel == s.icon and s.number.points.LEFT ~= nil)
check("with the name's glow", s.nameGlows[1].text == "Fireball")
unitCombat("nameplate1", "WOUND", "", 900, 4)
check("only once", unnamed(newest()))
cast(101)
now = now + 0.6
unitCombat("nameplate1", "WOUND", "", 300, 1)
check("a physical hit long after a cast is a swing, unnamed", unnamed(newest()))
cast(101)
now = now + 0.1
unitCombat("nameplate1", "WOUND", "", 300, 1)
check("a physical hit right after a strike takes its name", newest().name.text == "Sinister Strike" and newest().label.shown)
cast(100)
now = now + 0.2
unitCombat("nameplate3", "WOUND", "", 300, 4)
check("a hit on another enemy than your target stays unnamed", unnamed(newest()))
unitCombat("nameplate1", "WOUND", "", 300, 4)
check("the target's hit takes the name", newest().label.shown)
cast(100)
now = now + 1.5
unitCombat("nameplate1", "WOUND", "", 300, 4)
check("a hit after the window stays unnamed", unnamed(newest()) and fly.castAt == nil)
cast(75)
cast(6603)
cast(1243)
unitCombat("nameplate1", "WOUND", "", 300, 1)
check("auto attacks, auto shots and buffs lend no name", unnamed(newest()))
cast(secret("spell"))
unitCombat("nameplate1", "WOUND", "", 300, 4)
check("a secret spell is skipped", unnamed(newest()))
XIVForeverDB.damageIcon = "spell"
dmg.changed()
cast(100)
now = now + 0.6
unitCombat("nameplate1", "WOUND", "", 900, 4)
check("Ability icon shows the paired cast's own icon instead", newest().icon.texture == 135812 and newest().name.text == "Fireball")
unitCombat("nameplate1", "WOUND", "", 900, 1)
check("and nothing beside an unpaired hit", not newest().label.shown)
XIVForeverDB.damageIcon = "none"
dmg.changed()
cast(100)
now = now + 0.6
unitCombat("nameplate1", "WOUND", "", 900, 4)
check("None leaves just the name", newest().name.text == "Fireball" and not newest().icon.shown)
XIVForeverDB.damageIcon = nil
dmg.changed()
XIVForeverDB.damageNames = false
dmg.changed()
check("Ability names off stops listening to casts", plates.events.UNIT_SPELLCAST_SUCCEEDED == nil)
XIVForeverDB.damageNames = nil
dmg.changed()
clear()

unitCombat("player", "WOUND", "", 300, 1)
s = newest()
check("damage you take drifts down at you in red", live() == 1 and s.kind == "taken" and s.dir == -1
    and s.frame.points.CENTER.rel == root and s.frame.points.CENTER.relPoint == "BOTTOM" and s.frame.points.CENTER.x == 40
    and s.frame.points.CENTER.y == 476)
y0 = s.frame.points.CENTER.y
run(0.5)
check("with its damage-type icon, as in FFXIV", typed(s, "physical"))
check("downward", s.frame.points.CENTER.y < y0 - 30)
unitCombat("player", "HEAL", "CRITICAL", 900, 2)
check("a heal on you is green with its !", newest().kind == "healed" and newest().bang.shown)
unitCombat("player", "PARRY", "", 0, 1)
check("so is a parry, in grey words", newest().number.text == "Parry" and newest().kind == "avoided")
unitCombat("player", "ENERGIZE", "", 20, 1)
check("power gains draw nothing", live() == 3)
clear()

for i = 1, 60 do unitCombat("nameplate1", "WOUND", "", i, 1) end
check("a flood of hits keeps to the pool and recycles the oldest", live() == fly.MAX and #fly.slots == fly.MAX and newest().number.text == "60")
clear()

unitCombat("nameplate1", "WOUND", "", 77, 1)
s = newest()
run(0.5)
local measured = 0
local plateCenter, plateTop = plateA.GetCenter, plateA.GetTop
plateA.GetCenter = function() measured = measured + 1 error("Can't measure restricted regions") end
plateA.GetTop = plateA.GetCenter
removed("nameplate1")
plateFor.nameplate1 = nil
check("text whose plate goes away never measures the plate, which Midnight forbids", measured == 0)
check("and stays on the hidden plate, which keeps its last spot", s.live and s.frame.points.CENTER.rel == plateA and s.unit == nil)
run(0.2)
check("and keeps rising from there", s.live and s.frame.points.CENTER.y > fly.RAISE + 10)
unitCombat("nameplate1", "WOUND", "", 88, 1)
local blow = newest()
check("a killing blow just after the plate goes still shows there", blow.number.text == "88" and blow.frame.points.CENTER.rel == plateA and blow.live)
plateFor.nameplate1 = plateA
plates.scripts.OnEvent(plates, "NAME_PLATE_UNIT_ADDED", "nameplate1")
check("when the plate comes back for another enemy, the old text ends", not s.live and not blow.live and fly.lost.nameplate1 == nil)
plateFor.nameplate1 = nil
now = now + 1
before = live()
unitCombat("nameplate1", "WOUND", "", 99, 1)
check("later ones don't", live() <= before and newest().number.text ~= "99")
plateA.GetCenter, plateA.GetTop = plateCenter, plateTop
plateFor.nameplate1 = plateA
clear()

check("in groups ours stay by default", ns.setting("damageGroups") == "ffxiv")
XIVForeverDB.damageGroups = "game"
grouped = true
fire("GROUP_ROSTER_UPDATE")
check("with Default in groups the game's numbers take over what you hit", not fly.dealt and plates.events.UNIT_COMBAT == nil
    and cvars.floatingCombatTextCombatDamage_v2 == "1" and cvars.floatingCombatTextPetMeleeDamage_v2 == "1")
check("in FFXIV's font", DAMAGE_TEXT_FONT == FIGURES)
check("text about you stays ours", fly.incoming and selves.events.UNIT_COMBAT == "player")
XIVForeverDB.damageGroups = "ffxiv"
dmg.changed()
check("FFXIV in groups keeps ours", fly.dealt and cvars.floatingCombatTextCombatDamage_v2 == "0")
XIVForeverDB.damageGroups = "game"
dmg.changed()
combat = true
grouped = false
fire("GROUP_ROSTER_UPDATE")
check("leaving the group mid-fight brings ours back", fly.dealt)
check("the game's switches wait for the fight to end", cvars.floatingCombatTextCombatDamage_v2 == "1")
combat = false
fire("PLAYER_REGEN_ENABLED")
check("and then turn off", cvars.floatingCombatTextCombatDamage_v2 == "0")
XIVForeverDB.damageGroups = nil

cvars.nameplateShowEnemies = "0"
fire("CVAR_UPDATE", "nameplateShowEnemies", "0")
check("with enemy nameplates off the game's numbers show", not fly.dealt and cvars.floatingCombatTextCombatDamage_v2 == "1"
    and dmg.note():find("nameplates") ~= nil)
cvars.nameplateShowEnemies = "1"
fire("CVAR_UPDATE", "NAMEPLATESHOWENEMIES", "1")
check("turning them on brings ours back", fly.dealt and cvars.floatingCombatTextCombatDamage_v2 == "0")

XIVForeverDB.damageIncoming = false
dmg.changed()
unitCombat("player", "WOUND", "", 300, 1)
check("Text about you off draws nothing at you", not fly.incoming and selves.events.UNIT_COMBAT == nil and live() == 0)
check("and gives the game's text over you back", cvars.enableFloatingCombatText == "1")
XIVForeverDB.damageIncoming = nil
dmg.changed()

check("Size names the original's three sizes", fly.sizeText(100) == "Standard (100%)" and fly.sizeText(115) == "Large (115%)"
    and fly.sizeText(135) == "Maximum (135%)" and fly.sizeText(90) == "90%")
XIVForeverDB.damageSize = 135
dmg.changed()
unitCombat("nameplate1", "WOUND", "", 5, 1)
check("Maximum scales the text", near(newest().number.size, 25 * 1.35) and near(newest().name.size, 18 * 1.35))
XIVForeverDB.damageSize = 50
dmg.changed()
unitCombat("nameplate1", "WOUND", "", 5, 1)
check("and smaller than Standard shrinks it", near(newest().number.size, 25 * 0.5) and near(newest().name.size, 18 * 0.5))
XIVForeverDB.damageSize = nil
dmg.changed()
clear()

XIVForeverDB.damageCritSize = 160
XIVForeverDB.damageCritMark = false
dmg.changed()
unitCombat("nameplate1", "WOUND", "CRITICAL", 4321, 1)
check("Critical hit size sets how much bigger a crit is", near(newest().number.size, 25 * 1.6))
check("and the ! can be turned off", not newest().bang.shown and not newest().bangGlow.shown)
XIVForeverDB.damageCritSize = nil
XIVForeverDB.damageCritMark = nil
clear()

local A = ns.Appearance
XIVForeverDB.damageColorDealt = "66b3ff"
XIVForeverDB.damageColorHealed = "ffcc33"
dmg.changed()
local sky = { A.soften(A.color("66b3ff")) }
local gold = { A.soften(A.color("ffcc33")) }
unitCombat("nameplate1", "WOUND", "CRITICAL", 50, 1)
s = newest()
check("a color tints the glow around your hits, softened", near(s.glows[1].color[1], sky[1]) and near(s.glows[1].color[3], sky[3])
    and s.number.color[1] == 1 and near(s.bangGlow.vertex[2], sky[2]))
unitCombat("player", "HEAL", "", 90, 2)
check("healing on you takes its own", near(newest().glows[1].color[2], gold[2]))
unitCombat("player", "WOUND", "", 30, 1)
check("damage you take keeps the XIV red", newest().glows[1].color[1] == fly.LOOKS.taken.glow[1])
XIVForeverDB.damageColorDealt = nil
XIVForeverDB.damageColorHealed = nil
dmg.changed()
unitCombat("nameplate1", "WOUND", "", 50, 1)
check("XIV brings the orange back", newest().glows[1].color[2] == fly.LOOKS.dealt.glow[2])
clear()

XIVForeverDB.damageSelfX = -200
XIVForeverDB.damageSelfY = 300
dmg.changed()
unitCombat("player", "WOUND", "", 30, 1)
check("text about you starts where its position puts it", newest().frame.points.CENTER.x == -200
    and newest().frame.points.CENTER.y == 300)
XIVForeverDB.damageSelfX = nil
XIVForeverDB.damageSelfY = nil
dmg.changed()
clear()

dmg.preview()
check("a preview shows samples without a nameplate", live() == 5 and newest().frame.points.CENTER.rel == root)
local named = 0
for _, slot in ipairs(fly.slots) do if slot.live and slot.label.shown and slot.name.text == fly.SAMPLE_NAME then named = named + 1 end end
check("one of them named", named == 1)
clear()

local stage = CreateFrame("Frame")
stage:SetSize(788, 340)
local made = #frames
local panelRoot, zoom = dmg.sample(stage)
local lines = fly.panel.slots
check("the side panel draws the sample hits", panelRoot == fly.panel.root and lines[1].frame.shown
    and lines[1].number.text == "1234" and lines[1].name.text == fly.SAMPLE_NAME and typed(lines[1], "physical"))
check("a crit with its !", lines[2].bang.shown and near(lines[2].number.size, 25 * fly.CRIT))
check("a miss", lines[3].number.text == "Miss" and lines[3].kind == "avoided")
check("and the text about you", lines[4].frame.shown and lines[4].kind == "taken" and lines[5].kind == "healed")
check("stacked down from the top", lines[2].frame.points.CENTER.y < lines[1].frame.points.CENTER.y
    and lines[5].frame.points.CENTER.y < lines[4].frame.points.CENTER.y and lines[4].frame.points.CENTER.y < lines[3].frame.points.CENTER.y)
check("at the largest whole zoom that fits", zoom == 2 and panelRoot.scale == 2)
check("nothing flies on screen", live() == 0)
made = #frames
dmg.sample(stage)
check("drawing it again makes nothing new", #frames == made)
XIVForeverDB.damageIncoming = false
XIVForeverDB.damageNames = false
XIVForeverDB.damageCritMark = false
dmg.changed()
dmg.sample(stage)
check("the preview follows the settings", not lines[4].frame.shown and not lines[5].frame.shown and unnamed(lines[1])
    and not lines[2].bang.shown)
XIVForeverDB.damageIncoming = nil
XIVForeverDB.damageNames = nil
XIVForeverDB.damageCritMark = nil
XIVForeverDB.damageNumbers = "styled"
dmg.changed()
check("no preview unless the numbers are XIV Forever's", dmg.sample(stage) == nil)
XIVForeverDB.damageNumbers = nil
dmg.changed()

cvars.floatingCombatTextCombatDamageDirectionalScale_v2 = "1"
XIVForeverDB.damageNumbers = "styled"
dmg.changed()
check("Styled is the game's numbers in Jupiter Figures", not fly.dealt and not fly.incoming and DAMAGE_TEXT_FONT == FIGURES
    and cvars.floatingCombatTextCombatDamage_v2 == "1")
check("with FFXIV's motion", cvars.floatingCombatTextCombatDamageDirectionalScale_v2 == "0" and cvars.floatingCombatTextFloatMode_v2 == "2")
dmg.preview()
check("and no preview of ours", live() == 0)
XIVForeverDB.damageNumbers = "game"
dmg.changed()
check("Game's own puts everything back", DAMAGE_TEXT_FONT == "Fonts\\FRIZQT__.TTF" and CombatTextFont.font[1] == "Fonts\\FRIZQT__.TTF"
    and cvars.floatingCombatTextFloatMode_v2 == "1" and cvars.floatingCombatTextCombatDamage_v2 == "1"
    and next(savedCVars) == nil and dmg.note() == nil)
XIVForeverDB.damageNumbers = nil
dmg.changed()
savedCVars.floatingCombatTextCombatDamage_v2 = nil
cvars.floatingCombatTextCombatDamage_v2 = "0"
XIVForeverDB.damageWorld = "1"
dmg.changed()
check("a value an earlier version saved goes back to the player's, once", savedCVar("floatingCombatTextCombatDamage_v2") == "1"
    and cvars.floatingCombatTextCombatDamage_v2 == "0" and XIVForeverDB.damageWorld == nil)

XIVForeverDB.damageHideXP = nil
dmg.changed()
fire("PLAYER_ENTERING_WORLD", true, false)
check("logging in with the blank font hides the XP number for the session", dmg.blank and XIVForeverCharDB.blankFont == true
    and dmg.loginNote() == nil)
check("and notes the settings the game read as you logged in", XIVForeverCharDB.loginSettings.damageHideXP == true
    and XIVForeverCharDB.loginSettings.damageNumbers == "ffxiv" and not dmg.changedSinceLogin("damageHideXP"))
XIVForeverDB.damageNumbers = "game"
dmg.changed()
check("while it does, Damage numbers waits for the next login", dmg.mode() == "ffxiv" and fly.dealt
    and cvars.floatingCombatTextCombatDamage_v2 == "0" and dmg.loginNote():find("until you log out") ~= nil)
XIVForeverDB.damageNumbers = nil
XIVForeverDB.damageGroups = "game"
grouped = true
fire("GROUP_ROSTER_UPDATE")
check("so does In groups > Default", fly.dealt and cvars.floatingCombatTextCombatDamage_v2 == "0"
    and dmg.loginNote():find("until you log out") ~= nil and DAMAGE_TEXT_FONT == FIGURES)
grouped = false
XIVForeverDB.damageGroups = nil
fire("GROUP_ROSTER_UPDATE")
cvars.nameplateShowEnemies = "0"
fire("CVAR_UPDATE", "nameplateShowEnemies", "0")
check("enemy nameplates off leave no numbers over enemies until then, and say so", not fly.dealt
    and dmg.loginNote():find("nameplates off") ~= nil)
cvars.nameplateShowEnemies = "1"
fire("CVAR_UPDATE", "nameplateShowEnemies", "1")
XIVForeverDB.damageHideXP = false
dmg.changed()
check("turning it off keeps the number hidden until you log out", dmg.blank and DAMAGE_TEXT_FONT == FIGURES
    and dmg.loginNote():find("stays hidden until you log out") ~= nil)
check("the change counts as made since login", dmg.changedSinceLogin("damageHideXP") and not dmg.changedSinceLogin("damageNumbers"))
dmg.blank = false
dmg.atLogin = {}
fire("PLAYER_ENTERING_WORLD", false, true)
check("a reload keeps the session's blank font", dmg.blank)
check("and the settings it logged in with", dmg.changedSinceLogin("damageHideXP") and not dmg.changedSinceLogin("damageGroups"))
fire("PLAYER_ENTERING_WORLD", false, false)
check("and so does a loading screen", dmg.blank)
fire("PLAYER_ENTERING_WORLD", true, false)
check("logging in with it off shows the XP number again", not dmg.blank and XIVForeverCharDB.blankFont == nil)
XIVForeverDB.damageHideXP = nil
cvars.nameplateShowEnemies = "0"
fire("CVAR_UPDATE", "nameplateShowEnemies", "0")
check("it needs enemy nameplates on as you log in", DAMAGE_TEXT_FONT == FIGURES and dmg.loginNote() == nil)
cvars.nameplateShowEnemies = "1"
fire("CVAR_UPDATE", "nameplateShowEnemies", "1")
XIVForeverDB.damageGroups = "game"
dmg.changed()
check("and In groups on XIV Forever", DAMAGE_TEXT_FONT == FIGURES)
XIVForeverDB.damageGroups = nil
XIVForeverDB.damageHideXP = false
dmg.changed()

local daylight = { general = { ["sct.enabled"] = true } }
local overrides, listeners = {}, {}
DaylightUI = { API = {
    GetSetting = function(scope, path)
        local h = overrides[scope .. "." .. path]
        if h then return h.value end
        return daylight[scope][path]
    end,
    For = function() return { Override = function(scope, path, value)
        local h = { scope = scope, path = path, value = value }
        overrides[scope .. "." .. path] = h
        return h
    end } end,
    Off = function(h) overrides[h.scope .. "." .. h.path] = nil end,
    On = function(event, fn) listeners[event] = fn end,
} }
ns.watchDaylight()
dmg.changed()
check("DaylightUI's combat text over you is held off while ours shows", overrides["general.sct.enabled"] and overrides["general.sct.enabled"].value == false and fly.incoming)
check("its damage fonts follow Figures and its spread goes straight", overrides["general.damage.font"].value == "lsm:XIV Jupiter Figures"
    and overrides["general.damage.sctFont"] and overrides["general.damage.spread"].value == 0)
check("the setting says so", dmg.note():find("combat text over you is off") ~= nil)
listeners.SettingChanged("general", "sct.enabled", true)
overrides["general.sct.enabled"] = nil
grouped = true
fire("GROUP_ROSTER_UPDATE")
check("turning DaylightUI's back on in DaylightUI wins", not fly.incoming and overrides["general.sct.enabled"] == nil and dmg.note():find("You turned") == 1)
grouped = false
dmg.changed()
check("until a setting here changes", overrides["general.sct.enabled"] ~= nil and fly.incoming)
XIVForeverDB.damageNumbers = "styled"
dmg.changed()
check("Styled doesn't touch DaylightUI's combat text", overrides["general.sct.enabled"] == nil and overrides["general.damage.font"] ~= nil)
XIVForeverDB.damageNumbers = nil
dmg.changed()
DaylightUI = nil
ns.daylightHolds = {}

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
