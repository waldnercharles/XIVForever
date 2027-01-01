local dir = arg[1]
local frames = {}
local regions = 0
local failed = false

local secretMeta = { __secret = true }
local function secret(v) return setmetatable({ v = v }, secretMeta) end
issecretvalue = function(v) return type(v) == "table" and getmetatable(v) == secretMeta end

local combat = false

local function newObject(kind, name, parent)
    local o = { kind = kind, name = name, parent = parent, scripts = {}, shown = true, alpha = 1, scale = 1,
        points = {}, level = 1, events = {}, min = 0, max = 1, value = 0, hooks = {} }
    setmetatable(o, { __index = function(_, k)
        if type(k) == "string" and k:match("^%u") then
            return function() end
        end
        return nil
    end })
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:GetScript(k) return self.scripts[k] end
    function o:HookScript(k, fn) self.hooks[k] = fn end
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:SetShown(v) self.shown = v and true or false end
    function o:IsShown() return self.shown end
    function o:SetAlpha(a) self.alpha = a end
    function o:GetAlpha() return self.alpha end
    function o:SetScale(s) self.scale = s end
    function o:GetScale() return self.scale or 1 end
    function o:GetEffectiveScale()
        if self.parent and not self.ignoreParentScale then return (self.scale or 1) * self.parent:GetEffectiveScale() end
        return self.scale or 1
    end
    function o:GetLeft() return 0 end
    function o:GetRight() return 0 end
    function o:GetTop() return 0 end
    function o:GetPoint()
        for point, v in pairs(self.points or {}) do return point, v[1], v[2], v[3], v[4] end
    end
    function o:SetIgnoreParentScale(v) self.ignoreParentScale = v end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel, relPoint, x, y } end
    function o:ClearAllPoints() self.points = {} end
    function o:SetAllPoints(rel) self.points = { all = rel } end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:SetWidth(w) self.width = w end
    function o:SetHeight(h) self.height = h end
    function o:GetWidth() return self.width end
    function o:GetHeight() return self.height end
    function o:SetFrameLevel(l) self.level = l end
    function o:GetFrameLevel() return self.level end
    function o:GetParent() return self.parent end
    function o:SetParent(p) self.parent = p end
    function o:EnableMouse(v) self.mouse = v end
    function o:CreateTexture() regions = regions + 1 return newObject("Texture", nil, self) end
    function o:CreateFontString() regions = regions + 1 return newObject("FontString", nil, self) end
    function o:SetFont(path, size, flags) self.font, self.size, self.flags = path, size, flags return true end
    function o:SetText(t) assert(self.font, "FontString:SetText(): Font not set") self.text = t end
    function o:GetStringWidth()
        if issecretvalue(self.text) then
            return secret(#self.text.v * self.size * 0.5)
        end
        return #tostring(self.text) * self.size * 0.5
    end
    function o:SetTextColor(r, g, b, a) self.color = { r, g, b, a } end
    function o:SetVertexColor(r, g, b, a) self.color = { r, g, b, a } end
    function o:SetVertexColorFromBoolean(v, yes, no) self.colorFrom = { v, yes, no } end
    function o:SetTimerDuration(d, _, direction) self.timer = { d = d, direction = direction } end
    function o:SetStatusBarColor(r, g, b, a) self.color = { r, g, b, a } end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:RegisterUnitEvent(event, unit) self.events[event] = unit end
    function o:RegisterEvent(event) self.events[event] = true end
    function o:CreateAnimationGroup()
        local g = newObject("AnimationGroup", nil, self)
        g.playing = false
        function g:Play() self.playing = true end
        function g:Stop() self.playing = false end
        function g:IsPlaying() return self.playing end
        function g:CreateAnimation(kind) return newObject(kind, nil, self) end
        return g
    end
    function o:SetMinMaxValues(a, b) self.min, self.max = a, b end
    function o:GetStatusBarTexture()
        self.barTexture = self.barTexture or newObject("Texture", nil, self)
        return self.barTexture
    end
    function o:SetValue(v, interpolation) self.value, self.interpolation = v, interpolation end
    return o
end

CreateFrame = function(kind, name, parent)
    local o = newObject(kind, name, parent)
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject("Frame", "UIParent")
function UIParent:GetEffectiveScale() return 768 / 1080 end
GetPhysicalScreenSize = function() return 1920, 1080 end
function UIParent:GetHeight() return 1080 end
function UIParent:GetEffectiveScale() return 0.75 end
securecallfunction = function(fn, ...) return fn(...) end
local watched = {}
RegisterUnitWatch = function(frame) watched[frame] = true end
UnregisterUnitWatch = function(frame) watched[frame] = nil end
GetTime = function() return 100 end
CurveConstants = { ScaleTo100 = "ScaleTo100" }
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
Enum = {
    StatusBarTimerDirection = { ElapsedTime = 0, RemainingTime = 1 },
    StatusBarInterpolation = { Immediate = 0, ExponentialEaseOut = 1 },
    LuaCurveType = { Linear = 0, Step = 1, Cosine = 2 },
    DurationTextBindingProperty = { RemainingDuration = 0 },
    CustomAuraButtonDispelTypeTextureStyle = { CustomAsset = 4 },
}
CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end
C_DurationUtil = { CreateDuration = function()
    return { SetTimeFromStart = function(self, start, length) self.start, self.length = start, length end }
end }
AnchorUtil = { FlowDirection = { Right = 1, Down = 2 } }
local function newCurve()
    local c = { points = {} }
    function c:SetType(t) self.type = t end
    function c:AddPoint(x, value) self.points[#self.points + 1] = { x = x, value = value } end
    function c:ClearPoints() self.points = {} end
    return c
end
C_CurveUtil = { CreateColorCurve = newCurve, CreateCurve = newCurve }
C_StringUtil = { CreateNumericRuleFormatter = function()
    return { AddBreakpoint = function() end }
end }
local loaded = {}
local disabled = {}
local reloads = 0
C_AddOns = {
    IsAddOnLoaded = function(name) return loaded[name] == true end,
    DisableAddOn = function(name, who) disabled[name] = who end,
}
ReloadUI = function() reloads = reloads + 1 end
C_Timer = { After = function() end, NewTicker = function() return { Cancel = function() end } end }
InCombatLockdown = function() return combat end
rawset(_G, "TargetFrame", newObject("Button", "TargetFrame", UIParent))
rawset(_G, "FocusFrame", newObject("Button", "FocusFrame", UIParent))
NamePlateSetupOptions = { setup = true }
hooksecurefunc = function(target, name, fn)
    if type(target) == "string" then
        return
    end
    local original = target[name]
    target[name] = function(...)
        original(...)
        fn(...)
    end
end

local units = {}
local function unitOf(u) return units[u] end
UnitExists = function(u) return units[u] ~= nil end
UnitName = function(u) return unitOf(u).name end
UnitLevel = function(u) return unitOf(u).level end
UnitClass = function(u) return unitOf(u).className, unitOf(u).class, unitOf(u).classId end
UnitCanAttack = function(_, u) return unitOf(u).enemy == true end
UnitIsPlayer = function(u) return unitOf(u).player == true end
UnitPlayerControlled = function(u) return unitOf(u).player == true end
UnitAffectingCombat = function(u) return unitOf(u).fighting == true end
UnitIsDeadOrGhost = function(u) return unitOf(u).dead == true end
UnitIsTapDenied = function(u) return unitOf(u).tapped == true end
UnitGUID = function(u) return unitOf(u).guid end
UnitClassification = function(u) return unitOf(u).classification or "normal" end
UnitReaction = function(u) return unitOf(u).reaction or 4 end
UNIT_LEVEL_TEMPLATE = "Level %d"
UnitPlayerOrPetInParty = function(u) return unitOf(u).party == true end
UnitPlayerOrPetInRaid = function(u) return unitOf(u).raid == true end
C_FriendList = { IsFriend = function(guid) return guid == "Player-friend" end }
UnitHealth = function(u) return unitOf(u).hp end
UnitHealthMax = function(u) return unitOf(u).max end
local castAsks = 0
UnitCastingInfo = function(u)
    castAsks = castAsks + 1
    local c = unitOf(u).cast
    if not c or c.channel then return nil end
    return c.name, c.name, 1, 0, 0, false, "Cast-1", c.locked, 1
end
UnitChannelInfo = function(u)
    local c = unitOf(u).cast
    if not c or not c.channel then return nil end
    return c.name, c.name, 1, 0, 0, false, c.locked, 1
end
UnitCastingDuration = function(u) return { cast = u } end
UnitChannelDuration = function(u) return { channel = u } end
local percentCurve = nil
UnitHealthPercent = function(_, predicted, curve)
    assert(predicted == false)
    percentCurve = curve
    return secret(1)
end
UnitNameplateShowsWidgetsOnly = function(u) return unitOf(u).widgets == true end
GetGuildInfo = function(u) return unitOf(u).guild end
GetRaidTargetIndex = function(u) return unitOf(u).mark end
SetRaidTargetIconTexture = function(texture, index) texture.raid = index end
units.player = { name = "Xivtest", level = 60, className = "Warrior", class = "WARRIOR", classId = 1 }
UnitRace = function() return "Human", "Human", 1 end
UnitQuestTrivialLevelRange = function() return 8 end
LOCALIZED_CLASS_NAMES_MALE = { WARRIOR = "Warrior", PRIEST = "Priest", MAGE = "Mage" }
Enum.TooltipDataLineType = { QuestObjective = 8, QuestTitle = 17, QuestPlayer = 18 }
local questLog, completed, questTags, requested = {}, {}, {}, {}
local tipReads = 0
local readsOf = {}
C_QuestLog = {
    GetNumQuestLogEntries = function() return #questLog end,
    GetInfo = function(i) return { title = questLog[i].title, questID = questLog[i].id, isHeader = false } end,
    IsQuestFlaggedCompleted = function(id) return completed[id] == true end,
    ReadyForTurnIn = function(id)
        for _, q in ipairs(questLog) do if q.id == id then return q.ready == true end end
        return false
    end,
    IsComplete = function() return false end,
    GetQuestTagInfo = function(id) return questTags[id] end,
    RequestLoadQuestByID = function(id) requested[id] = true end,
    UnitIsRelatedToActiveQuest = function(u) return unitOf(u).related == true end,
}
local itemReach, unitYards, itemsLoaded = {}, {}, {}
local itemChecks = 0
C_Item = {
    RequestLoadItemDataByID = function(id) itemsLoaded[id] = true end,
    IsItemInRange = function(id, u)
        itemChecks = itemChecks + 1
        local yards = unitYards[u]
        if not yards or not itemReach[id] then
            return nil
        end
        return yards <= itemReach[id]
    end,
}
C_TooltipInfo = { GetUnit = function(u)
    tipReads = tipReads + 1
    readsOf[u] = (readsOf[u] or 0) + 1
    return unitOf(u).tip
end }
local npcData = {
    [6740] = { subName = "Innkeeper", npcFlags = 128 + 2, questStarts = { 101, 102, 103 }, questEnds = {} },
    [6741] = { subName = "Warrior Trainer", npcFlags = 16 + 2, questStarts = { 104 }, questEnds = { 100 } },
    [6742] = { subName = "Blacksmithing Trainer", npcFlags = 16, questStarts = {}, questEnds = {} },
    [6743] = { subName = "Armorer", npcFlags = 4 + 16384, questStarts = { 105 }, questEnds = {} },
    [6744] = { subName = "Trade Supplies", npcFlags = 4, questStarts = {}, questEnds = {} },
    [6745] = { npcFlags = 0, questStarts = {}, questEnds = {} },
}
local questData = {
    [100] = { requiredLevel = 10, questLevel = 12 },
    [101] = { requiredLevel = 55, questLevel = 58 },
    [102] = { requiredLevel = 62, questLevel = 64 },
    [103] = { requiredLevel = 1, questLevel = 5 },
    [104] = { requiredLevel = 50, questLevel = 60, requiredClasses = 1 },
    [105] = { requiredLevel = 58, questLevel = 60, preQuestSingle = { 99 } },
}
local function field(data)
    return setmetatable({ Exists = function(id) return data[id] ~= nil end }, { __index = function(_, key)
        return function(id) return data[id] and data[id][key] end
    end })
end
LibQuestieDB = {
    RequireContract = function(n) return n == 5 end,
    Enum = { sortKeys = { WARRIOR = -81, PALADIN = -141, HUNTER = -261, ROGUE = -162, PRIEST = -262, SHAMAN = -82,
        MAGE = -161, WARLOCK = -61, DRUID = -263, DEATHKNIGHT = -372, MONK = -395 },
        classKeys = { ALL_CLASSES = 1503 }, raceMaskById = { [1] = 1, [2] = 2 } },
    Npc = field(npcData),
    Quest = field(questData),
}

local plateFor = {}
local function newPlate(unit)
    local plate = newObject("Frame", nil, UIParent)
    plate.unitToken = unit
    function plate:GetUnit() return self.unitToken end
    plate.canChange = true
    function plate:CanChangeHitTestPoints() return self.canChange end
    function plate:SetAllHitTestPoints(region) self.hit = region end
    function plate:SetStackingBoundsFrame(region) self.stacking = region end
    local game = newObject("Button", nil, plate)
    game.SoftTargetFrame = newObject("Frame", nil, game)
    game.WidgetContainer = newObject("Frame", nil, game)
    function game:UpdateHitTestArea(options) self.hitArea = options plate.hit = self end
    function game:GetNamePlateFrame() return plate end
    plate.UnitFrame = game
    return plate
end
C_NamePlate = {
    GetNamePlateForUnit = function(u)
        if u == "target" or u == "focus" then
            for token, info in pairs(units) do
                if info[u] and token:find("^nameplate") then return plateFor[token] end
            end
            return nil
        end
        return plateFor[u]
    end,
    GetNamePlates = function()
        local list = {}
        for _, plate in pairs(plateFor) do list[#list + 1] = plate end
        return list
    end,
}
NamePlateDriverFrame = newObject("Frame", "NamePlateDriverFrame", UIParent)

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end

local arrowUpdates = 0
GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
load("Media.lua")
CLASS_ICON_TCOORDS = {}
for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID",
    "DEATHKNIGHT", "MONK", "DEMONHUNTER", "EVOKER" }) do
    CLASS_ICON_TCOORDS[class] = { 0, 0.25, 0, 0.25 }
end
load("Appearance.lua")
load("JobIcons.lua")
load("Layout.lua")
ns.CastBar = { TEXT_COLOR = { 0.965, 0.949, 0.922 }, EDGE_COLOR = { 0.706, 0.592, 0.251 },
    newLabel = function(owner) return owner:CreateTexture() end }
load("DotSpells.lua")
load("Dots.lua")
load("Trails.lua")
load("TargetBar.lua")
ns.Arrow = {
    engaged = function(u) return unitOf(u).fighting == true end,
    update = function() arrowUpdates = arrowUpdates + 1 end,
}
ns.PartyList = { ATLAS = "PartyList", ATLAS_SIZE = 512, CELLS = { PRIEST = { 256, 288, 64, 64 },
    WARRIOR = { 0, 288, 64, 64 }, HUNTER = { 128, 288, 64, 64 }, ROGUE = { 192, 288, 64, 64 },
    SHAMAN = { 320, 288, 64, 64 }, MAGE = { 384, 288, 64, 64 }, DRUID = { 0, 352, 64, 64 } },
    SHIELD = { 1, 0.77, 0.08 }, HEAL = { 0.47, 0.9, 0.59, 0.59 } }
load("NamePlateGlyphs.lua")
load("NpcArt.lua")
ns.Holidays = { connect = function() end, expire = function() end, read = function() end, open = function() return true end }
load("QuestMarks.lua")
load("NpcTitles.lua")
load("Nameplates.lua")

local events = nil
for _, f in ipairs(frames) do if f.scripts.OnEvent and not events then events = f end end
local function fire(e, ...) events.scripts.OnEvent(events, e, ...) end
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function near(a, b) return math.abs(a - b) < 1e-6 end
local function colored(fs, color) return near(fs.color[1], color[1]) and near(fs.color[2], color[2]) and near(fs.color[3], color[3]) end

local plates = ns.Nameplates
local glyphs = ns.NAMEPLATE_GLYPHS
local S = plates.GLYPH_SCALE
local COLORS = plates.COLORS
local driver = NamePlateDriverFrame.hooks.OnEvent
check("hooks the game's nameplate driver so it runs after the game sets a plate up", driver ~= nil)

local function add(token, info)
    units[token] = info
    plateFor[token] = newPlate(token)
    driver(NamePlateDriverFrame, "NAME_PLATE_UNIT_ADDED", token)
    return plateFor[token]
end

local function remove(token)
    local plate = plateFor[token]
    local game = plate.UnitFrame
    plate.UnitFrame = nil
    driver(NamePlateDriverFrame, "NAME_PLATE_UNIT_REMOVED", token)
    units[token] = nil
    plateFor[token] = nil
    return plate, game
end

local function cellAt(texture, cell)
    local c = texture.coords
    return near(c[1], cell[1] / glyphs.width) and near(c[3], cell[2] / glyphs.height)
        and near(texture.width, cell[3] * S) and near(texture.height, cell[4] * S)
end

local function iconAt(texture, index)
    local A, I = plates.ART_SIZE, plates.ICON
    local x = (index % I.perRow) * I.cell
    local y = I.top + math.floor(index / I.perRow) * I.cell
    return near(texture.coords[1], x / A.w) and near(texture.coords[3], y / A.h)
end

XIVForeverDB = { plateHeals = false, plateShields = false, plateDots = false, plateOtherBar = "never", plateHostileBar = "hurt",
    plateHostileGuild = false, plateNpcBar = "never", settingsVersion = ns.SETTINGS_VERSION }
fire("ADDON_LOADED", "XIVForever")
check("on by default", plates.on and plates.shows())

local rat = add("nameplate1", { name = secret("Wharf Rat"), level = 1, enemy = true, hp = secret(40), max = secret(42),
    guid = "Creature-rat" })
local view = plates.views[rat]
local game = rat.UnitFrame
check("an enemy gets XIV Forever's name on its plate", view and view.root.parent == rat and view.root.shown
    and view.root.points.CENTER[1] == rat)
check("the game's own plate is moved out of sight", game.parent == plates.hider)
check("but the soft-target icon and widgets stay on the plate", game.SoftTargetFrame.parent == rat
    and game.WidgetContainer.parent == rat)
check("sized at 1080p no matter the UI scale", view.root.ignoreParentScale and near(view.root.scale, 0.75))
check("the text sits above the gauge, so descenders cross it as in FFXIV", view.name.fs.parent == view.words
    and view.lv.core.parent == view.words and view.words.level > view.bar.fill.level)
check("Lv and the level in FFXIV's own glyphs, then the name, even when the name is hidden from addons",
    view.lv.core.shown and view.lv.edge.shown and cellAt(view.lv.core, glyphs.glyphs.lv.core)
    and view.digits[1].core.shown and cellAt(view.digits[1].core, glyphs.glyphs["1"].core)
    and not view.digits[2].core.shown and not view.unknown.fs.shown and issecretvalue(view.name.fs.text))
check("pale yellow with a dark edge while it isn't fighting", colored(view.name.fs, COLORS.unengaged.core)
    and colored(view.lv.core, COLORS.unengaged.core) and colored(view.lv.edge, COLORS.unengaged.edge))
local lead = (glyphs.glyphs.lv.advance + glyphs.glyphs["1"].advance + glyphs.space) * S
check("the text is centred over the plate", near(view.name.fs.points.CENTER[3], lead / 2))
check("Lv starts where the text starts", near(view.lv.core.points.TOPLEFT[3], -lead + glyphs.glyphs.lv.core[5] * S)
    and view.lv.core.points.TOPLEFT[1] == view.name.fs and view.lv.core.points.TOPLEFT[2] == "LEFT")
check("a passive rank 1 icon hangs left of the text, outside the centring", view.icon.shown and iconAt(view.icon, 0)
    and view.icon.points.RIGHT[1] == view.name.fs and near(view.icon.points.RIGHT[3], plates.ICON.reach - lead))
check("clicks land on the icon and the text", rat.hit == view.bounds and rat.stacking == view.bounds
    and view.bounds.points.TOPLEFT[1] == view.icon and view.bounds.points.BOTTOMRIGHT[1] == view.name.fs)
game:UpdateHitTestArea(NamePlateSetupOptions)
check("the hidden game plate updating its click area doesn't take the clicks back", rat.hit == view.bounds)
check("FFXIV's HP gauge waits below the text, showing only once HP drops below 100%",
    view.bar.frame.shown and issecretvalue(view.bar.frame.alpha) and percentCurve == ns.TargetBar.missing
    and issecretvalue(view.bar.fill.value) and issecretvalue(view.bar.fill.max)
    and near(view.bar.frame.width, ns.Layout.snap(plates.BAR.w, view.bar.p))
    and near(view.bar.frame.height, ns.Layout.snap(plates.BAR.h, view.bar.p))
    and view.bar.frame.points.TOP[4] == -plates.BAR.drop and view.bar.glow.texture == plates.ART)
check("the gauge's frame takes the category's frame colour and its fill the name colour", colored(view.bar.glow, COLORS.unengaged.frame)
    and colored(view.bar.fill, COLORS.unengaged.core))
check("the missing-HP curve is 1 below full and 0 at full", ns.TargetBar.missing.type == Enum.LuaCurveType.Step
    and ns.TargetBar.missing.points[1].x == 0 and ns.TargetBar.missing.points[1].value == 1
    and ns.TargetBar.missing.points[2].x == 1 and ns.TargetBar.missing.points[2].value == 0)
check("no job icon, guild or letter before the fight", not view.job.shown and not view.tag.fs.shown
    and not view.letterGlyph.core.shown)

units.nameplate1.fighting = true
fire("UNIT_THREAT_LIST_UPDATE", "nameplate1")
check("pink once it's fighting you", colored(view.name.fs, COLORS.engaged.core) and colored(view.bar.glow, COLORS.engaged.frame))
check("with its enemy-list letter A right after the name", view.letter == 1 and view.letterGlyph.core.shown
    and cellAt(view.letterGlyph.core, glyphs.glyphs.A.core) and view.letterGlyph.core.points.TOPLEFT[2] == "RIGHT"
    and math.abs(view.letterGlyph.core.points.TOPLEFT[3] - (glyphs.glyphs.A.core[5] * S - plates.LETTER_PULL)) < 1e-6
    and colored(view.letterGlyph.core, COLORS.engaged.core))
local trail = glyphs.glyphs.A.advance * S - plates.LETTER_PULL
check("the letter counts in the centring", near(view.name.fs.points.CENTER[3], (lead - trail) / 2)
    and view.bounds.points.BOTTOMRIGHT[1] == view.letterGlyph.edge)

local wolf = add("nameplate7", { name = "Wolf", level = 12, enemy = true, fighting = true, reaction = 2,
    classification = "elite", guid = "Creature-wolf" })
local wolfView = plates.views[wolf]
check("the next enemy in the fight gets B", wolfView.letter == 2 and cellAt(wolfView.letterGlyph.core, glyphs.glyphs.B.core))
check("hostile elites get the aggressive rank 3 icon", iconAt(wolfView.icon, plates.AGGRESSIVE + 2))
check("two-digit levels use two digit glyphs", wolfView.digitCount == 2 and wolfView.digits[2].core.shown
    and cellAt(wolfView.digits[2].core, glyphs.glyphs["2"].core))

units.nameplate7.tapped = true
fire("UNIT_FLAGS", "nameplate7")
check("someone else's enemy turns pale pink", colored(wolfView.name.fs, COLORS.claimed.core))

units.nameplate1.target = true
fire("PLAYER_TARGET_CHANGED")
units.nameplate1.mark = 8
fire("RAID_TARGET_UPDATE")
check("a raid marker stands on the name, over the plate's middle", view.mark.shown and view.mark.raid == 8
    and near(view.mark.width, plates.MARK.size * plates.CAP_HEIGHT * ns.DEFAULTS.plateMarkSize / 100) and near(view.mark.points.BOTTOM[3], 0)
    and near(view.mark.points.BOTTOM[4], plates.MARK.rise * plates.CAP_HEIGHT))
check("and the target arrow keeps its tip on the name's capitals", plates.tipFor(rat) == view.tip
    and near(view.tip.points.CENTER[4], plates.CAP_HEIGHT - plates.TIP_OVERLAP))
XIVForeverDB.plateMarkSize = 150
plates.changed()
check("Raid marker size grows it from the same foot",
    near(view.mark.width, plates.MARK.size * plates.CAP_HEIGHT * 1.5)
    and near(view.mark.points.BOTTOM[4], plates.MARK.rise * plates.CAP_HEIGHT))
XIVForeverDB.plateMarkSize = nil
plates.changed()
units.nameplate1.mark = secret(7)
fire("RAID_TARGET_UPDATE")
check("and still shows when the game keeps it secret, as in fights and dungeons", view.mark.shown
    and issecretvalue(view.mark.raid) and view.mark.raid.v == 7)
units.nameplate1.mark = nil
fire("RAID_TARGET_UPDATE")
check("and leaves when it's cleared", not view.mark.shown)

units.nameplate1.fighting = false
units.nameplate7.fighting = false
units.nameplate7.tapped = false
fire("PLAYER_REGEN_ENABLED")
check("letters are handed back once the fight ends", view.letter == nil and not view.letterGlyph.core.shown
    and wolfView.letter == nil and next(plates.letters) == nil and colored(view.name.fs, COLORS.unengaged.core))
remove("nameplate7")

local quiet = nil
units.nameplate1.cast = { name = "Frostbolt", locked = secret(false) }
check("no cast bar is made until an enemy casts", view.cast == nil)
fire("UNIT_SPELLCAST_START", "nameplate1")
local bolt = view.cast
check("an enemy you aren't targeting shows its cast under the HP gauge", bolt.frame.shown and bolt.frame.parent == view.root
    and near(bolt.frame.points.TOPLEFT[4], -ns.TargetBar.snap(bolt, plates.BAR.drop + plates.BAR.h + plates.CAST.gap))
    and near(bolt.frame.points.TOPLEFT[3], -ns.TargetBar.snap(bolt, ns.TargetBar.CAST.w / 2)) and bolt.fill.timer.d.cast == "nameplate1")
local density = plates.scale() * 1080 / 768
check("on whole pixels at the plate's own scale, whatever the plate's distance", near(bolt.p, density)
    and near(bolt.frame.width, ns.TargetBar.snap(bolt, ns.TargetBar.CAST.w)) and near(bolt.frame.height, ns.TargetBar.snap(bolt, ns.TargetBar.CAST.h))
    and near(bolt.edges.top.height * density, 1) and bolt.edges.left.width == bolt.edges.top.height)
local function whole(units, p) return math.abs(units * p - math.floor(units * p + 0.5)) < 1e-6 end
for _, high in ipairs({ 800, 1080, 1200, 1440, 1516, 2160 }) do
    GetPhysicalScreenSize = function() return high * 16 / 9, high end
    plates.refresh()
    local gauge, p = view.bar, plates.scale() * high / 768
    local reach = gauge.glow.points.TOPLEFT[4]
    check(("the HP gauge's glow is as wide on all four sides, %.2f pixels to a unit"):format(p), near(gauge.p, p)
        and whole(gauge.frame.width, p) and whole(gauge.frame.height, p) and whole(reach, p) and reach > 0
        and gauge.glow.points.TOPLEFT[1] == gauge.frame and gauge.glow.points.TOPLEFT[3] == -reach
        and gauge.glow.points.BOTTOMRIGHT[3] == reach and gauge.glow.points.BOTTOMRIGHT[4] == -reach
        and gauge.shield.width == gauge.frame.width and gauge.heal.height == gauge.frame.height
        and gauge.shade.width == gauge.frame.width)
end
GetPhysicalScreenSize = function() return 1920, 1080 end
plates.refresh()
check("the target's own cast bar, with the spell name over its right end and CASTING under its middle",
    bolt.text.fs.text == "Frostbolt" and bolt.text.fs.points.RIGHT[1] == bolt.frame
    and bolt.text.fs.points.RIGHT[2] == "TOPRIGHT" and bolt.text.fs.points.RIGHT[4] > 0
    and bolt.label.points.CENTER[1] == bolt.frame and bolt.label.points.CENTER[2] == "BOTTOM")
check("and the ring and outline that say whether you can interrupt it, even when that's hidden",
    bolt.ring.shown and bolt.ring.scripts.OnUpdate and issecretvalue(bolt.edges.top.colorFrom[1]))
units.nameplate1.cast = nil
fire("UNIT_SPELLCAST_INTERRUPTED", "nameplate1")
check("an interrupt takes it away", not bolt.frame.shown)
units.nameplate1.cast = { name = "Drain Life", locked = false, channel = true }
fire("UNIT_SPELLCAST_CHANNEL_START", "nameplate1")
check("a channel drains in the same bar", view.cast == bolt and bolt.frame.shown and bolt.fill.timer.d.channel == "nameplate1"
    and bolt.fill.timer.direction == Enum.StatusBarTimerDirection.RemainingTime)
plates.hang(view, 14)
local nameTop = plates.CAST.nameY + plates.CAST.nameH + plates.CAST.nameGap
check("something else under the gauge pushes it down just far enough to clear the spell name",
    near(bolt.frame.points.TOPLEFT[4], -ns.TargetBar.snap(bolt, plates.BAR.drop + plates.BAR.h + 14 + nameTop)) and nameTop < plates.CAST.gap)
plates.hang(view, 5)
check("and leaves it alone while there's room", near(bolt.frame.points.TOPLEFT[4],
    -ns.TargetBar.snap(bolt, plates.BAR.drop + plates.BAR.h + plates.CAST.gap)))
plates.hang(view, 0)
XIVForeverDB.plateEnemyCasts = false
plates.changed()
check("Cast bar off hides it mid-cast", not bolt.frame.shown)
quiet = castAsks
fire("UNIT_SPELLCAST_CHANNEL_UPDATE", "nameplate1")
check("and stops asking about casts", not bolt.frame.shown and castAsks == quiet)
XIVForeverDB.plateEnemyCasts = nil
plates.changed()
check("back on, it picks the cast up partway", bolt.frame.shown)
local castPlate = plateFor.nameplate1
driver(NamePlateDriverFrame, "NAME_PLATE_UNIT_REMOVED", "nameplate1")
units.nameplate1.cast = nil
driver(NamePlateDriverFrame, "NAME_PLATE_UNIT_ADDED", "nameplate1")
check("a plate that comes back after the cast ended has no bar", plates.views[castPlate] == view and view.root.shown
    and not bolt.frame.shown)
driver(NamePlateDriverFrame, "NAME_PLATE_UNIT_REMOVED", "nameplate1")
units.nameplate1.cast = { name = "Frostbolt", locked = true }
driver(NamePlateDriverFrame, "NAME_PLATE_UNIT_ADDED", "nameplate1")
check("and one that comes into view mid-cast has it at once", bolt.frame.shown and bolt.text.fs.text == "Frostbolt"
    and bolt.edges.top.colorFrom[1] == true)
units.nameplate1.cast = nil
fire("UNIT_SPELLCAST_STOP", "nameplate1")
fire("UNIT_SPELLCAST_START", "nameplate39")
check("casts by units without a plate are ignored", not bolt.frame.shown)

local healer = add("nameplate2", { name = "Lyse", level = 60, player = true, class = "PRIEST", className = "Priest",
    guild = "Scions", party = true })
local friend = plates.views[healer]
check("party members get their job icon and «guild» instead of a level", friend.job.shown and friend.tag.fs.text == "«Scions»"
    and friend.tag.fs.shown and not friend.lv.core.shown and not friend.icon.shown)
check("in FFXIV's party colour", colored(friend.name.fs, COLORS.party.core))
units.nameplate2.cast = { name = "Heal", locked = false }
quiet = castAsks
fire("UNIT_SPELLCAST_START", "nameplate2")
check("their casts stay off their plates", friend.cast == nil and castAsks == quiet)
units.nameplate2.cast = nil
local right = plates.TAG_GAP + friend.tag.fs:GetStringWidth()
check("the job icon hangs left, outside the centring", near(friend.name.fs.points.CENTER[3], -right / 2)
    and friend.job.points.RIGHT[1] == friend.name.fs and near(friend.job.points.RIGHT[3], -plates.JOB.gap)
    and friend.job.width == plates.JOB.size)
check("their clicks cover the icon to the guild", friend.bounds.points.TOPLEFT[1] == friend.job
    and friend.bounds.points.BOTTOMRIGHT[1] == friend.tag.fs)
local measure = friend.tag.fs.GetStringWidth
friend.tag.fs.GetStringWidth = function(fs) return secret(measure(fs)) end
friend.stale = true
plates.restyleAll()
check("a guild that measures secret, as text beside a hidden name does in a dungeon, is measured on a plain string",
    near(friend.name.fs.points.CENTER[3], -right / 2) and plates.ruler.text == "«Scions»")
friend.tag.fs.GetStringWidth = measure

local stranger = add("nameplate8", { name = "Thancred", level = 60, player = true, class = "PRIEST" })
check("other players are light blue", colored(plates.views[stranger].name.fs, COLORS.other.core)
    and not plates.views[stranger].bar.frame.shown)
local pal = add("nameplate9", { name = "Alphinaud", level = 60, player = true, class = "PRIEST", guid = "Player-friend" })
check("friends are orange", colored(plates.views[pal].name.fs, COLORS.friend.core))
local ally = add("nameplate10", { name = "Alisaie", level = 60, player = true, class = "PRIEST", raid = true })
check("raid members outside your party are green", colored(plates.views[ally].name.fs, COLORS.alliance.core))
remove("nameplate8")
remove("nameplate9")
remove("nameplate10")

local npc = add("nameplate3", { name = "Innkeeper Belm", level = 30 })
local keeper = plates.views[npc]
check("NPCs show just their name, in FFXIV's pale green, without a gauge", not keeper.lv.core.shown and not keeper.job.shown
    and colored(keeper.name.fs, COLORS.npc.core) and near(keeper.name.fs.points.CENTER[3], 0) and not keeper.bar.frame.shown)

local A = ns.Appearance
local cap = A.scaled(plates.CAP_HEIGHT)
local M = ns.TargetBar.CAP * A.scaled(plates.NAME_SIZE)
local drop = (1 + plates.TITLE.gap) * cap
local art = ns.NPC_ART
local function questAt(texture, kind, state)
    local cell, Q = art.quest.cells[kind][state], art.quest
    return texture.shown and near(texture.coords[1], cell[1] / Q.width) and near(texture.coords[3], cell[2] / Q.height)
        and near(texture.width, plates.QUEST.size * cap)
end
local function questsChange()
    local after = C_Timer.After
    C_Timer.After = function(_, fn) fn() end
    fire("QUEST_LOG_UPDATE")
    C_Timer.After = after
end
local reads = tipReads

local inn = plates.views[add("nameplate20", { name = "Innkeeper Farley", level = 30,
    guid = "Creature-0-1-2-3-6740-00001" })]
check("an NPC's title sits on a line under the name between FFXIV's diamond brackets", inn.title.fs.shown
    and inn.title.fs.text == "Innkeeper" and near(inn.title.fs.points.CENTER[4], M - drop)
    and inn.open.core.shown and inn.open.core.points.TOPLEFT[1] == inn.title.fs
    and inn.open.core.points.TOPLEFT[2] == "LEFT" and inn.close.core.points.TOPLEFT[2] == "RIGHT"
    and cellAt(inn.open.core, glyphs.glyphs.open.core) and colored(inn.title.fs, COLORS.npc.core)
    and colored(inn.open.core, COLORS.npc.core))
check("from QuestieDB, without reading the tooltip", tipReads == reads)
check("a quest to take puts the side quest's ! over the name, its foot on the title line",
    questAt(inn.quest, "side", "offer") and inn.quest.points.BOTTOM[1] == inn.root
    and near(inn.quest.points.BOTTOM[4], -drop + plates.QUEST.rise * cap))
check("the clicks reach down over the title", near(inn.bounds.points.BOTTOMRIGHT[4], -(plates.HIT_PAD + drop)))
local B = plates.BAR
XIVForeverDB.plateNpcBar = "hurt"
plates.changed()
check("with a gauge the title stays under the name, and the gauge goes under the title",
    near(inn.title.fs.points.CENTER[4], M - drop) and inn.bar.frame.shown
    and near(inn.bar.frame.points.TOP[4], -(drop + B.drop))
    and near(inn.bounds.points.BOTTOMRIGHT[4], -(plates.HIT_PAD + drop + B.drop + B.h)))
XIVForeverDB.plateNpcTitleSize = 80
plates.changed()
local small = (0.8 + plates.TITLE.gap) * cap
local glyphSize = plates.GLYPH_SCALE * ns.setting("textScale") / 100
check("Title size shrinks the title and its brackets, and moves it up to keep its gap under the name",
    near(inn.title.fs.size, A.scaled(plates.NAME_SIZE) * 0.8) and near(inn.title.fs.points.CENTER[4], M * 0.8 - small)
    and near(inn.open.core.width, glyphs.glyphs.open.core[3] * glyphSize * 0.8)
    and near(inn.bar.frame.points.TOP[4], -(small + B.drop))
    and near(inn.quest.points.BOTTOM[4], -small + plates.QUEST.rise * cap))
XIVForeverDB.plateNpcTitleColor = "d9b380"
plates.changed()
local tan = { ns.Appearance.soften(ns.Appearance.color("d9b380")) }
check("Title color paints the title and its brackets and leaves the name alone", colored(inn.title.fs, tan)
    and colored(inn.open.core, tan) and colored(inn.close.core, tan) and colored(inn.name.fs, COLORS.npc.core))
XIVForeverDB.plateNpcTitleSize = nil
XIVForeverDB.plateNpcTitleColor = nil
XIVForeverDB.plateNpcBar = "never"
plates.changed()
check("XIV puts the title back at the name's size and color", near(inn.title.fs.size, A.scaled(plates.NAME_SIZE))
    and near(inn.open.core.width, glyphs.glyphs.open.core[3] * glyphSize) and colored(inn.title.fs, COLORS.npc.core)
    and near(inn.bar.frame.points.TOP[4], -(drop + B.drop)))
check("and no icon left of the name", not inn.job.shown)

questData[101].requiredLevel = 61
questsChange()
check("a quest you're a level or two short of turns the mark red with a key", questAt(inn.quest, "side", "offerLocked"))
questData[101].requiredLevel = 69
questData[102].requiredLevel = 69
questsChange()
check("too far above you, or trivially low, it isn't marked at all", not inn.quest.shown)
questData[101].requiredLevel = 55
questData[102].requiredLevel = 62

local trainer = plates.views[add("nameplate21", { name = "Bixi", level = 30, guid = "Creature-0-1-2-3-6741-00002" })]
check("a class quest wears the feature quest's +", questAt(trainer.quest, "feature", "offer"))
questLog[1] = { id = 100, title = "Warrior Business" }
questsChange()
check("a quest you're on that ends here waits in red until it's done, under a quest to take",
    questAt(trainer.quest, "feature", "offer"))
units.player.classId = 8
questsChange()
check("another class's quest isn't offered", questAt(trainer.quest, "side", "reportLocked"))
units.player.classId = 1
questLog[1].ready = true
questsChange()
check("once it's done, the green check outranks everything", questAt(trainer.quest, "side", "report"))
questTags[100] = { tagID = 81 }
ns.QuestMarks.kinds[100] = nil
questsChange()
check("a dungeon, group or elite quest uses the main scenario's flame ring", questAt(trainer.quest, "main", "report"))
check("quests the game hasn't loaded yet are asked for", requested[101] and requested[104])

local armorer = plates.views[add("nameplate23", { name = "Gerta", level = 30, guid = "Creature-0-1-2-3-6743-00004" })]
check("a quest blocked by one you haven't done isn't offered", not armorer.quest.shown)
completed[99] = true
questsChange()
check("until you've done it", questAt(armorer.quest, "side", "offer"))
completed[99] = nil

local db = ns.QuestMarks.db
ns.QuestMarks.db = nil
local banker = plates.views[add("nameplate24", { name = "Olivia", level = 30, guid = "Creature-0-1-2-3-9999-00005",
    related = true, tip = { lines = { { leftText = "Olivia" }, { leftText = "<Banker>" },
        { type = 17, leftText = "Warrior Business" }, { type = 8, leftText = "Talk to Olivia" } } } })]
check("without QuestieDB the title comes from the tooltip", banker.title.fs.text == "Banker")
check("and the next step of a quest you're on shows ▶ in that quest's frame", questAt(banker.quest, "main", "next"))
ns.QuestMarks.db = db

local rat2 = plates.views[add("nameplate25", { name = "Sewer Rat", level = 58, enemy = true, hp = 1, max = 1,
    guid = "Creature-0-1-2-3-500-00006", tip = { lines = { { leftText = "Sewer Rat" }, { leftText = "Level 58 Beast" },
        { type = 17, leftText = "Rat Problem" }, { type = 18, leftText = "Otherguy" }, { type = 8, leftText = "Rats: 1/8" },
        { type = 18, leftText = "Xivtest" }, { type = 8, leftText = "Rats: 4/10" } } } })]
check("an enemy your quest needs gets the quest's empty frame over its name", rat2.form == "enemy"
    and questAt(rat2.quest, "side", "target")
    and near(rat2.quest.points.BOTTOM[4], plates.QUEST.rise * cap) and not rat2.count.fs.shown)
units.nameplate25.mark = 8
fire("RAID_TARGET_UPDATE")
check("a raid marker takes the quest frame's place", rat2.mark.shown and not rat2.quest.shown
    and near(rat2.mark.points.BOTTOM[4], plates.MARK.rise * cap))
units.nameplate25.mark = nil
fire("RAID_TARGET_UPDATE")
check("which comes back when the marker is cleared", rat2.quest.shown and not rat2.mark.shown)
local hidden = plates.views[add("nameplate26", { name = secret("Sewer Rat"), level = 58, enemy = true, hp = 1, max = 1,
    guid = "Creature-0-1-2-3-500-00007", tip = units.nameplate25.tip })]
check("a quest enemy whose name the game keeps secret still gets its frame, spaced as if the name were gauge-wide",
    issecretvalue(hidden.name.fs.text) and questAt(hidden.quest, "side", "target") and hidden.quest.points.BOTTOM ~= nil)
remove("nameplate26")
XIVForeverDB.plateEnemyCount = true
plates.changed()
local size = plates.QUEST.size * cap
local target = art.quest.cells.side.target
check("XIV+ quest progress: your own count beside the frame, not a party member's", rat2.count.fs.shown
    and rat2.count.fs.text == "4/10" and rat2.count.fs.points.LEFT[1] == rat2.quest
    and near(rat2.count.fs.points.LEFT[3], (target[5] - 0.5) * size)
    and near(rat2.count.fs.points.LEFT[4], (2 - target[3] - target[6]) / 2 * size))

local function shownIn(region, view)
    local parent = region:GetParent()
    while parent and parent ~= view.root do
        if not parent.shown then return false end
        parent = parent:GetParent()
    end
    return region.shown and parent == view.root
end
XIVForeverDB.plateEnemyName = "never"
plates.changed()
check("the frame stays when the name is hidden, where the name would be", not rat2.words.shown
    and shownIn(rat2.quest, rat2) and shownIn(rat2.count.fs, rat2)
    and near(rat2.quest.points.BOTTOM[3], 0) and near(rat2.quest.points.BOTTOM[4], plates.QUEST.rise * cap))
XIVForeverDB.plateEnemyName = nil

local gauge = plates.BAR.w / 2 + plates.FRAME.inset * plates.HR
local middle = (2 - target[3] - target[6]) / 2 * size
XIVForeverDB.plateEnemyQuestSpot = "barLeft"
XIVForeverDB.plateEnemyQuestX = -4
XIVForeverDB.plateEnemyQuestY = 2
plates.changed()
local function rowEnds()
    local shift, half = rat2.name.fs.points.CENTER[3], rat2.name.fs:GetStringWidth() / 2
    return -shift - half - (rat2.rank and plates.ICON.size - plates.ICON.reach or 0), shift + half
end
local first, last = rowEnds()
check("Left of the HP gauge puts the frame's right edge a gap before the gauge or the level, on the gauge's middle, then nudges it",
    near(rat2.quest.points.BOTTOM[3], math.min(-gauge, first) - plates.QUEST.gap - (target[5] - 0.5) * size - 4)
    and near(rat2.quest.points.BOTTOM[4], -plates.BAR.drop - plates.BAR.h / 2 - middle + 2))
check("and the count moves to the frame's outer side", rat2.count.fs.points.RIGHT ~= nil
    and rat2.count.fs.points.RIGHT[1] == rat2.quest and near(rat2.count.fs.points.RIGHT[3], (target[4] - 0.5) * size))
units.nameplate25.mark = 8
fire("RAID_TARGET_UPDATE")
check("a raid marker leaves a frame that isn't over the name alone", rat2.mark.shown and rat2.quest.shown
    and rat2.count.fs.shown and near(rat2.mark.points.BOTTOM[4], plates.MARK.rise * cap))
units.nameplate25.mark = nil
fire("RAID_TARGET_UPDATE")
rat2.name.fs.text = "Young Nightsaber Stalker"
plates.changed()
first, last = rowEnds()
check("a level that reaches past the gauge pushes the frame further out", first < -gauge
    and near(rat2.quest.points.BOTTOM[3], first - plates.QUEST.gap - (target[5] - 0.5) * size - 4))
XIVForeverDB.plateEnemyName = "never"
plates.changed()
check("but not while the name row is hidden",
    near(rat2.quest.points.BOTTOM[3], -gauge - plates.QUEST.gap - (target[5] - 0.5) * size - 4))
XIVForeverDB.plateEnemyName = nil
XIVForeverDB.plateEnemyQuestSpot = "barRight"
plates.changed()
check("Right of the HP gauge keeps clear of the name", last > gauge
    and near(rat2.quest.points.BOTTOM[3], last + plates.QUEST.gap - (target[4] - 0.5) * size - 4))
rat2.name.fs.text = "Sewer Rat"
XIVForeverDB.plateEnemyQuestSpot = "below"
XIVForeverDB.plateEnemyQuestX = nil
XIVForeverDB.plateEnemyQuestY = nil
plates.changed()
check("Below the HP gauge hangs it a gap under the gauge", near(rat2.quest.points.BOTTOM[3], 0)
    and near(rat2.quest.points.BOTTOM[4] + (1 - target[3]) * size, -plates.BAR.drop - plates.BAR.h - plates.QUEST.gap))
XIVForeverDB.plateEnemyQuestSpot = nil
plates.changed()
units.nameplate25.tip.lines[7].leftText = "Rats: 10/10"
questsChange()
check("a finished objective takes the frame away", not rat2.quest.shown and not rat2.count.fs.shown)

XIVForeverDB.plateEnemyQuestSpot = "below"
units.nameplate25.tip.lines[7].leftText = "Rats: 3/10"
units.nameplate25.cast = { name = "Gnaw", locked = false }
plates.changed()
fire("UNIT_SPELLCAST_START", "nameplate25")
check("a cast bar goes under a quest frame placed below the HP gauge", rat2.quest.shown and rat2.cast.frame.shown
    and rat2.questBottom < -rat2.floor and near(rat2.cast.frame.points.TOPLEFT[4],
        -ns.TargetBar.snap(rat2.cast, math.max(rat2.floor + plates.CAST.gap, nameTop - rat2.questBottom))))
XIVForeverDB.plateEnemyQuestSpot = nil
units.nameplate25.tip.lines[7].leftText = "Rats: 10/10"
plates.changed()
questsChange()
check("and back up under the gauge without one", not rat2.quest.shown
    and near(rat2.cast.frame.points.TOPLEFT[4], -ns.TargetBar.snap(rat2.cast, rat2.floor + plates.CAST.gap)))
units.nameplate25.cast = nil
fire("UNIT_SPELLCAST_STOP", "nameplate25")

questLog[1] = nil
reads = readsOf.nameplate25
questsChange()
check("with an empty quest log, enemies' tooltips aren't read", readsOf.nameplate25 == reads)

local trader = plates.views[add("nameplate22", { name = "Kizzak", level = 45, enemy = true, hp = 1, max = 1,
    guid = "Creature-0-1-2-3-6744-00007" })]
check("a neutral merchant gets an NPC's plate: its title, no Lv and no gauge", trader.form == "npc"
    and trader.category == "npc" and trader.title.fs.text == "Trade Supplies" and not trader.lv.core.shown
    and not trader.bar.frame.shown and colored(trader.name.fs, COLORS.npc.core))
units.nameplate22.fighting = true
fire("UNIT_FLAGS", "nameplate22")
check("until it fights you: then it's an enemy", trader.form == "enemy" and trader.category == "engaged"
    and trader.lv.core.shown and not trader.title.fs.shown)
units.nameplate22.fighting = false
fire("UNIT_FLAGS", "nameplate22")
check("and an NPC again once the fight is over", trader.form == "npc" and trader.title.fs.shown)
local boar = plates.views[add("nameplate26", { name = "Mountain Boar", level = 12, enemy = true, hp = 1, max = 1,
    guid = "Creature-0-1-2-3-6745-00008" })]
local rival = plates.views[add("nameplate27", { name = "Kizzak", level = 45, enemy = true, reaction = 2, hp = 1,
    max = 1, guid = "Creature-0-1-2-3-6744-00009" })]
check("a neutral beast stays an enemy, and so does a hostile merchant", boar.form == "enemy"
    and boar.category == "unengaged" and rival.form == "enemy")
ns.QuestMarks.db = nil
local cook = plates.views[add("nameplate28", { name = "Nixxy", level = 40, enemy = true, hp = 1, max = 1,
    guid = "Creature-0-1-2-3-9998-00010", tip = { lines = { { leftText = "Nixxy" }, { leftText = "<Food & Drink>" },
        { leftText = "Level 40 Humanoid" } } } })]
local coyote = plates.views[add("nameplate29", { name = "Coyote", level = 8, enemy = true, hp = 1, max = 1,
    guid = "Creature-0-1-2-3-9997-00011", tip = { lines = { { leftText = "Coyote" }, { leftText = "Level 8 Beast" } } } })]
check("without QuestieDB, a neutral NPC with a title is townsfolk and one with only a level is an enemy",
    cook.form == "npc" and cook.title.fs.text == "Food & Drink" and coyote.form == "enemy")
check("reading the tooltip once", readsOf.nameplate28 == 1)
ns.QuestMarks.db = db
XIVForeverDB.plateNpcTitle = false
XIVForeverDB.plateNpcQuests = false
plates.changed()
check("Title and Quest markers turn off", not inn.title.fs.shown and not inn.open.core.shown and not inn.quest.shown)
XIVForeverDB.plateNpcTitle = nil
XIVForeverDB.plateNpcQuests = nil
XIVForeverDB.plateEnemyCount = nil
plates.changed()
for i = 20, 29 do
    remove("nameplate" .. i)
end

local widgets = add("nameplate4", { name = "Banner", widgets = true })
check("plates that only show widgets stay the game's", plates.views[widgets] == nil and widgets.UnitFrame.parent == widgets)

check("each group's settings have their defaults", ns.DEFAULTS.platePartyName == "always"
    and ns.DEFAULTS.platePartyBar == "hurt" and ns.DEFAULTS.plateAllianceBar == "never" and ns.DEFAULTS.plateEnemyBar == "fight"
    and ns.DEFAULTS.plateOtherBar == "hurt" and ns.DEFAULTS.plateHostileBar == "always" and ns.DEFAULTS.plateNpcBar == "hurt"
    and ns.DEFAULTS.plateHostileJob == true and ns.DEFAULTS.plateHostileGuild == true and ns.DEFAULTS.plateNpcJob == nil
    and ns.DEFAULTS.plateColorUnengaged == "xiv" and ns.DEFAULTS.plateHeals == true and ns.DEFAULTS.plateShields == true
    and ns.DEFAULTS.plateNpcTitle == true and ns.DEFAULTS.plateNpcTitleSize == 100
    and ns.DEFAULTS.plateNpcTitleColor == "xiv" and ns.DEFAULTS.plateNpcQuests == true and ns.DEFAULTS.plateNpcBadge == nil
    and ns.DEFAULTS.plateEnemyQuests == true and ns.DEFAULTS.plateEnemyCount == false)

local hostile = add("nameplate12", { name = "Garrosh", level = 60, player = true, enemy = true, class = "PRIEST",
    guild = "Kor'kron", guid = "Player-garrosh" })
local foe = plates.views[hostile]
local foeLead = (glyphs.glyphs.lv.advance + glyphs.glyphs["6"].advance + glyphs.glyphs["0"].advance + glyphs.space) * S
check("hostile players take their own red, apart from the mobs' colors", foe.category == "hostile" and foe.group == "hostile"
    and colored(foe.name.fs, COLORS.hostile.core) and colored(foe.lv.core, COLORS.hostile.core))
units.nameplate12.cast = { name = "Holy Light", locked = false }
fire("UNIT_SPELLCAST_START", "nameplate12")
check("their casts show on their plates", foe.cast.frame.shown and foe.cast.text.fs.text == "Holy Light")
XIVForeverDB.plateHostileCasts = false
plates.changed()
check("with their own setting", not foe.cast.frame.shown)
XIVForeverDB.plateHostileCasts = nil
units.nameplate12.cast = nil
plates.changed()
check("with Lv and their level, and their job icon left of the level", foe.lv.core.shown and foe.digitCount == 2
    and foe.job.shown and foe.job.points.RIGHT[1] == foe.name.fs and near(foe.job.points.RIGHT[3], -foeLead - plates.JOB.gap)
    and foe.bounds.points.TOPLEFT[1] == foe.job)
check("but no guild or rank icon", not foe.tag.fs.shown and not foe.icon.shown)
check("and the HP gauge once they're hurt", foe.bar.frame.shown and issecretvalue(foe.bar.frame.alpha))
units.nameplate12.fighting = true
fire("UNIT_TARGET", "nameplate12")
check("an enemy-list letter once they turn on your group, still in red", foe.letter ~= nil and foe.letterGlyph.core.shown
    and colored(foe.name.fs, COLORS.hostile.core))
units.nameplate12.fighting = false
fire("PLAYER_REGEN_ENABLED")
remove("nameplate12")

units.player.faction = "Alliance"
UnitFactionGroup = function(u) return unitOf(u).faction end
local rival = add("nameplate13", { name = "Thrall", level = 60, player = true, class = "PRIEST", faction = "Horde" })
local rivalView = plates.views[rival]
check("players of the other faction you can't attack get their own group, light blue by default",
    rivalView.category == "faction" and colored(rivalView.name.fs, COLORS.other.core) and rivalView.job.shown
    and not rivalView.bar.frame.shown)
remove("nameplate13")

units.nameplate1.target = nil
local boar = add("nameplate14", { name = "Boar", level = 4, enemy = true, mark = 2 })
local pig = plates.views[boar]
XIVForeverDB.plateEnemyName = "never"
plates.changed()
check("Name: Never hides the name, level and icon, but keeps the raid marker", not pig.words.shown and pig.mark.shown
    and pig.mark.parent == pig.root)
check("its clicks shrink to the HP gauge", boar.hit == pig.bounds and pig.bounds.points.TOPLEFT[1] == pig.bar.frame
    and pig.bounds.points.BOTTOMRIGHT[1] == pig.bar.frame)
XIVForeverDB.plateEnemyBar = "never"
plates.changed()
check("with the gauge off too, nothing shows and nothing takes clicks", not pig.bar.frame.shown
    and pig.bounds.points.TOPLEFT[1] == pig.root and pig.bounds.points.TOPLEFT[2] == "CENTER"
    and pig.bounds.points.BOTTOMRIGHT[1] == pig.root and pig.bounds.points.BOTTOMRIGHT[3] == 0)
XIVForeverDB.plateEnemyBar = "always"
plates.changed()
check("HP gauge: Always shows it even at full HP", pig.bar.frame.shown and pig.bar.frame.alpha == 1)
XIVForeverDB.plateEnemyName = "combat"
plates.changed()
check("Name: In combat waits for your fight", not pig.words.shown)
fire("PLAYER_REGEN_DISABLED")
check("and shows once it starts", pig.words.shown and pig.bounds.points.TOPLEFT[1] == pig.icon)
fire("PLAYER_REGEN_ENABLED")
check("then hides again after", not pig.words.shown)
XIVForeverDB.plateEnemyName = "target"
plates.changed()
check("Name: When targeted hides it on everything else", not pig.words.shown)
units.nameplate14.target = true
fire("PLAYER_TARGET_CHANGED")
check("and shows it on your target", pig.words.shown)
units.nameplate14.target = nil
fire("PLAYER_TARGET_CHANGED")
check("until you look away", not pig.words.shown)
XIVForeverDB.plateEnemyName = nil
XIVForeverDB.plateEnemyBar = nil
plates.changed()
check("back to Always and In a fight, which leaves a foe out of the fight to its HP",
    pig.words.shown and pig.bar.frame.shown and issecretvalue(pig.bar.frame.alpha) and pig.bounds.points.TOPLEFT[1] == pig.icon)
units.nameplate14.fighting = true
fire("UNIT_THREAT_LIST_UPDATE", "nameplate14")
check("In a fight shows the gauge at full HP once the foe fights you or your group",
    pig.category == "engaged" and pig.bar.frame.alpha == 1)
units.nameplate14.fighting = false
fire("UNIT_THREAT_LIST_UPDATE", "nameplate14")
check("and hands it back to its HP once the fight ends", pig.category == "unengaged" and issecretvalue(pig.bar.frame.alpha))
local points = 2
GetComboPoints = function(unit, target)
    assert(unit == "player" and target == "target")
    return points
end
units.nameplate14.target = true
fire("PLAYER_TARGET_CHANGED")
check("and shows it while you have combo points on your target", pig.bar.frame.alpha == 1)
local watch = plates.comboWatch
points = 0
watch.scripts.OnEvent(watch, "UNIT_POWER_FREQUENT", "player", "COMBO_POINTS")
check("until you spend them", issecretvalue(pig.bar.frame.alpha) and watch.events.UNIT_POWER_FREQUENT == "player")
points = 3
watch.scripts.OnEvent(watch, "UNIT_POWER_FREQUENT", "player", "ENERGY")
check("other power changes leave it alone", issecretvalue(pig.bar.frame.alpha))
watch.scripts.OnEvent(watch, "UNIT_POWER_FREQUENT", "player", "COMBO_POINTS")
check("and it shows again with the next point", pig.bar.frame.alpha == 1)
units.nameplate14.target = nil
fire("PLAYER_TARGET_CHANGED")
check("looking away hands your old target back to its HP", issecretvalue(pig.bar.frame.alpha))
XIVForeverDB.plateEnemyBar = "hurt"
plates.changed()
units.nameplate14.target = true
units.nameplate14.fighting = true
fire("UNIT_THREAT_LIST_UPDATE", "nameplate14")
fire("PLAYER_TARGET_CHANGED")
check("When hurt goes by HP alone, fight or points", issecretvalue(pig.bar.frame.alpha))
XIVForeverDB.plateEnemyBar = nil
plates.changed()
units.nameplate14.target = nil
units.nameplate14.fighting = false
GetComboPoints = nil
remove("nameplate14")
units.nameplate1.target = true

XIVForeverDB.platePartyJob = false
XIVForeverDB.platePartyGuild = false
XIVForeverDB.plateColorParty = "e64545"
plates.changed()
local red = { ns.Appearance.soften(ns.Appearance.color("e64545")) }
local P = plates.PICKED
check("party members can drop the job icon and guild, and the name centres again", not friend.job.shown
    and not friend.tag.fs.shown and near(friend.name.fs.points.CENTER[3], 0)
    and friend.bounds.points.TOPLEFT[1] == friend.name.fs and friend.bounds.points.BOTTOMRIGHT[1] == friend.name.fs)
check("a picked color paints the name, softened as XIV+ colors are, with a deeper gauge frame",
    colored(friend.name.fs, red) and colored(friend.bar.fill, red)
    and colored(friend.bar.glow, { red[1] * P.frame, red[2] * P.frame, red[3] * P.frame }))
XIVForeverDB.platePartyBar = "never"
plates.changed()
check("the party's gauge can be turned off", not friend.bar.frame.shown)
XIVForeverDB.platePartyJob = nil
XIVForeverDB.platePartyGuild = nil
XIVForeverDB.plateColorParty = nil
XIVForeverDB.platePartyBar = nil
plates.changed()
check("and everything comes back", friend.job.shown and friend.tag.fs.shown and colored(friend.name.fs, COLORS.party.core)
    and friend.bar.frame.shown and issecretvalue(friend.bar.frame.alpha))

check("a priest's icon is White Mage from the job atlas", friend.job.texture == ns.JobIcons.ATLAS and friend.job.coords[1] == 7 / 8)
XIVForeverDB.classIcons = "wow"
plates.changed()
check("Class icons WoW repaints shown plates with the game's class art", friend.job.shown
    and friend.job.texture == ns.JobIcons.WOW and not keeper.job.shown)
XIVForeverDB.classIcons = nil
plates.changed()
check("and XIV paints them back", friend.job.texture == ns.JobIcons.ATLAS)
UnitIsVisible = function() return true end
SetPortraitTexture = function(texture, unit) texture.texture = "portrait:" .. unit end
XIVForeverDB.partyPortrait = "model"
plates.changed()
check("portraits on the party list leave nameplates their class icons", friend.job.shown and not friend.job.art.shown
    and friend.job.texture == ns.JobIcons.ATLAS)
XIVForeverDB.partyPortrait = nil
XIVForeverDB.platePortrait = "portrait"
plates.changed()
check("Nameplates Portrait draws the flat portrait in the ring", friend.job.shown and friend.job.model == nil
    and friend.job.art.shown and friend.job.art.texture == "portrait:" .. friend.unit)
XIVForeverDB.platePortrait = nil
plates.changed()
check("and Class icon takes it away", friend.job.shown and not friend.job.art.shown)

friend.tag.fs.size = friend.tag.fs.size * 1.5
for _, fn in ipairs(ns.fontWatchers) do fn("Fonts\\late.ttf") end
check("a font that finishes loading late centres the name again with the new widths",
    near(friend.name.fs.points.CENTER[3], -(plates.TAG_GAP + friend.tag.fs:GetStringWidth()) / 2))
friend.tag.fs.size = friend.tag.fs.size / 1.5
for _, fn in ipairs(ns.fontWatchers) do fn("Fonts\\late.ttf") end

UnitGetTotalAbsorbs = function(u) return unitOf(u).absorb end
UnitGetIncomingHeals = function(u) return unitOf(u).incoming end
units.nameplate2.max = secret(100)
units.nameplate2.absorb = secret(20)
units.nameplate2.incoming = secret(15)
fire("UNIT_HEAL_PREDICTION", "nameplate2")
check("with incoming heals and shields off, both stay empty", friend.bar.heal.value == 0 and friend.bar.shield.value == 0)
XIVForeverDB.plateHeals = true
XIVForeverDB.plateShields = true
plates.changed()
local B = friend.bar
local function secretOf(v) return issecretvalue(v) and v.v or nil end
check("on, the shield stretches from the fill's end and the heal from the shield's",
    B.shield.points.TOPLEFT[1] == B.fill:GetStatusBarTexture() and B.heal.points.TOPLEFT[1] == B.shield:GetStatusBarTexture()
    and secretOf(B.shield.value) == 20 and secretOf(B.heal.value) == 15 and secretOf(B.shield.max) == 100
    and secretOf(B.heal.max) == 100)
check("both are clipped to the gauge and sit under the text", B.clip.parent == B.frame and B.shield.parent == B.clip
    and friend.words.level > B.clip.level)
units.nameplate2.incoming = nil
fire("UNIT_HEAL_PREDICTION", "nameplate2")
check("a heal landing empties its stretch", B.heal.value == 0 and secretOf(B.shield.value) == 20)
XIVForeverDB.plateHeals = false
XIVForeverDB.plateShields = false
plates.changed()
check("off again, both stretches empty", B.heal.value == 0 and B.shield.value == 0)

local kobold = add("nameplate15", { name = "Kobold", level = 5, enemy = true, guid = "Creature-kobold",
    hp = secret(250), max = secret(300) })
local koboldView = plates.views[kobold]
local Shade = koboldView.bar.shade
check("DoT damage left is on by default, and off here", ns.DEFAULTS.plateDots == true and not ns.Dots.wanted.plates)
XIVForeverDB.plateDots = true
plates.changed()
check("on, it follows your casts", ns.Dots.wanted.plates == true)
units.mouseover = units.nameplate15
ns.Dots.onSent("Kobold", "Cast-plate", 8921)
ns.Dots.onCast("Cast-plate", 8921)
check("your Moonfire darkens the enemy's gauge back from the fill's end",
    Shade.points.TOPRIGHT[1] == koboldView.bar.fill:GetStatusBarTexture() and Shade.parent == koboldView.bar.clip
    and Shade.value == 12 and secretOf(Shade.max) == 300)
check("and leaves other plates alone", friend.bar.shade.value == 0)
fire("UNIT_HEALTH", "nameplate15")
check("and keeps its size as the enemy loses HP", Shade.value == 12)
XIVForeverDB.plateDots = false
plates.changed()
check("off again, the shade empties and stops listening", Shade.value == 0 and not ns.Dots.wanted.plates)
units.mouseover = nil

local before = arrowUpdates
local focused = add("nameplate11", { name = "Ogre", level = 9, enemy = true, focus = true })
check("taking over your focus's plate moves the arrow onto the new name", arrowUpdates == before + 1)
remove("nameplate11")

combat = true
local late = add("nameplate5", { name = secret("Bandit"), level = 3, enemy = true, fighting = true, guid = "Creature-bandit" })
check("plates arriving mid-fight are taken over on the tick the game assigns them", late.hit == plates.views[late].bounds
    and late.UnitFrame.parent == plates.hider)
late.canChange = false
combat = false

local gone, oldGame = remove("nameplate1")
check("a plate leaving hides its name and gives the soft-target icon back", not view.root.shown
    and oldGame.SoftTargetFrame.parent == oldGame and oldGame.WidgetContainer.parent == oldGame
    and plates.byUnit.nameplate1 == nil and plates.held[gone] == nil and plates.tipFor(gone) == nil)

combat = true
XIVForeverDB.plateScale = 150
plates.refresh()
check("Element Size scales them, even in a fight", near(plates.views[healer].root.scale, 0.75 * 1.5) and not plates.pending)
XIVForeverDB.plateScale = nil
plates.refresh()
combat = false

combat = true
XIVForeverDB.nameplates = "game"
plates.refresh()
check("Default waits for the fight to end", plates.on and plates.pending)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("then gives every plate back to the game", not plates.on and healer.UnitFrame.parent == healer
    and healer.UnitFrame.points.all == healer and healer.UnitFrame.hitArea == NamePlateSetupOptions
    and healer.hit == healer.UnitFrame
    and healer.UnitFrame.SoftTargetFrame.parent == healer.UnitFrame and healer.stacking == healer
    and not friend.root.shown and next(plates.byUnit) == nil)
add("nameplate6", { name = "Wolf", level = 5, enemy = true })
check("and leaves new plates alone", plates.views[plateFor.nameplate6] == nil)

XIVForeverDB.nameplates = nil
plates.refresh()
check("back on, it takes over the plates already up", plates.on and plates.views[healer].root.shown
    and healer.UnitFrame.parent == plates.hider and plates.views[plateFor.nameplate6].root.shown)

loaded.DaylightUI_Nameplates = true
plates.refresh()
check("with DaylightUI's nameplates on, XIV Forever steps aside and says why", not plates.on
    and plates.note():find("AddOns list") ~= nil and healer.UnitFrame.parent == healer)
loaded.DaylightUI_Nameplates = nil

local liveViews = {}
for plate, live in pairs(plates.views) do liveViews[plate] = live end
local function liveUntouched()
    for plate, live in pairs(plates.views) do
        if liveViews[plate] ~= live or live.root.shown then return false end
    end
    for plate in pairs(liveViews) do
        if plates.views[plate] == nil then return false end
    end
    return next(plates.byUnit) == nil
end
local function pattern(get)
    local out = {}
    for i, v in ipairs(plates.panel.views) do out[i] = v.root.shown and get(v) and "S" or "-" end
    return table.concat(out)
end
local function named(v) return v.words.shown end
local function gauged(v) return v.bar.frame.shown and v.bar.frame.alpha == 1 end

local stage = newObject("Frame", nil, UIParent)
stage:SetSize(788, 340)
stage.scale = 0.75
local unit = 0.75 / stage:GetEffectiveScale()
local root, zoom = plates.sample(stage)
local panel = plates.panel
local sampleFoe, mate = panel.views[1], panel.views[2]
check("the Nameplates preview draws an enemy above a party member on the stage", root == panel.root
    and root.parent == stage and root.points.CENTER[1] == stage and sampleFoe.root.parent == root
    and sampleFoe.root.shown and mate.root.shown and not panel.views[3].root.shown and not panel.captions[1].shown
    and sampleFoe.root.points.CENTER[4] > mate.root.points.CENTER[4])
check("the enemy has its aggressive rank icon, Lv12, its letter, its fight colour and a hurt gauge",
    sampleFoe.name.fs.text == "Defias Bandit" and sampleFoe.icon.shown and iconAt(sampleFoe.icon, plates.AGGRESSIVE)
    and sampleFoe.lv.core.shown and sampleFoe.digitCount == 2 and cellAt(sampleFoe.digits[2].core, glyphs.glyphs["2"].core)
    and sampleFoe.letterGlyph.core.shown and cellAt(sampleFoe.letterGlyph.core, glyphs.glyphs.A.core)
    and colored(sampleFoe.name.fs, COLORS.engaged.core) and sampleFoe.bar.frame.shown and sampleFoe.bar.frame.alpha == 1
    and sampleFoe.bar.fill.value == plates.SIZE_CARDS[1].hp)
check("the party member has a job icon and «guild» in the party colour", mate.job.shown and mate.tag.fs.shown
    and mate.tag.fs.text == "«Forever»" and not mate.lv.core.shown and colored(mate.name.fs, COLORS.party.core)
    and mate.bar.frame.shown and mate.bar.fill.value == plates.SIZE_CARDS[2].hp)
check("the XIV+ stretches stay empty while they're off", sampleFoe.bar.shade.value == 0 and mate.bar.heal.value == 0
    and mate.bar.shield.value == 0)
check("it fits Element Size 200%, so at 100% it draws at 1X", zoom == 1 and near(root.scale, unit))
check("the live plates stay as they were", liveUntouched() and plates.views[sampleFoe.root.parent] == nil)

plates.sample(stage, "enemy")
plates.sample(stage, "hostile")
plates.sample(stage)
local made, drawn = #frames, regions
XIVForeverDB.plateScale = 200
root, zoom = plates.sample(stage)
check("Element Size 200% draws it twice as big instead of fitting it away", zoom == 1 and near(root.scale, 2 * unit))
XIVForeverDB.plateScale = 50
root, zoom = plates.sample(stage)
check("and 50% half as big", zoom == 1 and near(root.scale, unit / 2))
XIVForeverDB.plateScale = nil

XIVForeverDB.plateDots = true
XIVForeverDB.plateHeals = true
XIVForeverDB.plateShields = true
plates.changed()
plates.sample(stage)
check("DoT left darkens the enemy's gauge, heals and shields stretch past the party member's",
    sampleFoe.bar.shade.value == plates.PANEL.dot and mate.bar.heal.value == plates.PANEL.heal
    and mate.bar.shield.value == plates.PANEL.shield and sampleFoe.bar.heal.value == 0 and mate.bar.shade.value == 0)
XIVForeverDB.plateHeals = false
plates.changed()
plates.sample(stage)
check("each XIV+ toggle on its own", mate.bar.heal.value == 0 and mate.bar.shield.value == plates.PANEL.shield)
XIVForeverDB.plateDots = false
XIVForeverDB.plateShields = false
plates.changed()
plates.sample(stage)
check("redrawing makes no new frames, textures or text", #frames == made and regions == drawn)

root, zoom = plates.sample(stage, "party")
local views, captions = panel.views, panel.captions
check("Party members: out of combat, in combat and targeted, two to a row and captioned", root == panel.root
    and views[1].root.shown and views[2].root.shown and views[3].root.shown and not views[4].root.shown
    and captions[1].shown and captions[1].text == "Out of combat" and captions[3].text == "In combat, targeted"
    and not captions[4].shown and captions[2].points.TOP[1] == views[2].root
    and views[2].root.points.CENTER[3] > views[1].root.points.CENTER[3]
    and near(views[2].root.points.CENTER[4], views[1].root.points.CENTER[4])
    and near(views[3].root.points.CENTER[3], views[1].root.points.CENTER[3])
    and views[3].root.points.CENTER[4] < views[1].root.points.CENTER[4])
check("at 1X, its gauge hidden at full HP and shown once hurt", zoom == 1 and near(root.scale, unit)
    and pattern(gauged) == "-SS-" and pattern(named) == "SSS-")
local partyAt = { views[1].root.points.CENTER[3], views[3].root.points.CENTER[4] }

local ok = true
for mode, want in pairs({ always = "SSS-", combat = "-SS-", peace = "S---", target = "--S-", never = "----" }) do
    XIVForeverDB.platePartyName = mode
    plates.changed()
    plates.sample(stage, "party")
    ok = ok and pattern(named) == want
end
check("each Name choice shows the name on a different set of the three", ok)
XIVForeverDB.platePartyName = nil
ok = true
for mode, want in pairs({ always = "SSS-", hurt = "-SS-", never = "----" }) do
    XIVForeverDB.platePartyBar = mode
    plates.changed()
    plates.sample(stage, "party")
    ok = ok and pattern(gauged) == want
end
check("and each HP gauge choice a different set of gauges", ok)
XIVForeverDB.platePartyBar = nil

XIVForeverDB.platePartyJob = false
XIVForeverDB.platePartyGuild = false
XIVForeverDB.plateColorParty = "e64545"
plates.changed()
root, zoom = plates.sample(stage, "party")
check("Job icon, Guild and Color reach the preview", not views[1].job.shown and not views[2].tag.fs.shown
    and near(views[1].name.fs.points.CENTER[3], 0) and colored(views[3].name.fs, red))
check("without moving the plates or the zoom", zoom == 1 and near(views[1].root.points.CENTER[3], partyAt[1])
    and near(views[3].root.points.CENTER[4], partyAt[2]))
XIVForeverDB.platePartyJob = nil

do
    local B, J = plates.BAR, plates.JOB
    local cap = plates.CAP_HEIGHT
    local iconLow = -(J.size - cap) / 2
    local iconHigh = (J.size + cap) / 2
    local tail = -plates.DESCENT * plates.NAME_SIZE
    XIVForeverDB.plateSelfBar = "always"
    plates.changed()
    plates.sample(stage, "self")
    local me = views[1]
    local top = me.bar.frame.points.TOP[4]
    check("your own gauge sits under the class icon and the tails of g and y, never touching them",
        me.bar.frame.shown and me.job.shown and top <= iconLow - B.gap + 1e-6 and top <= tail - B.gap + 1e-6
        and near(me.floor, -top + B.h))
    plates.sample(stage, "party")
    check("while party plates keep XIV's spacing", near(views[1].bar.frame.points.TOP[4], -B.drop))

    XIVForeverDB.plateSelfBarSpot = "over"
    plates.changed()
    plates.sample(stage, "self")
    top = me.bar.frame.points.TOP[4]
    check("Over the name puts the gauge clear above the icon and the name", top - B.h >= iconHigh + B.gap - 1e-6
        and top - B.h >= cap + B.gap - 1e-6 and near(me.ceiling, top))
    check("and the plate's lowest edge is the name row's", near(me.floor, -iconLow))

    XIVForeverDB.plateSelfBarY = 5
    plates.changed()
    plates.sample(stage, "self")
    check("HP gauge up nudges it", near(me.bar.frame.points.TOP[4], top + 5))
    XIVForeverDB.plateSelfBar = nil
    XIVForeverDB.plateSelfBarSpot = nil
    XIVForeverDB.plateSelfBarY = nil
    plates.changed()
end
XIVForeverDB.platePartyGuild = nil
XIVForeverDB.plateColorParty = nil
plates.changed()

root, zoom = plates.sample(stage, "enemy")
check("Enemies: before a fight, in a fight, claimed and defeated, in their four colours",
    views[4].root.shown and colored(views[1].name.fs, COLORS.unengaged.core) and colored(views[2].name.fs, COLORS.engaged.core)
    and colored(views[3].name.fs, COLORS.claimed.core) and colored(views[4].name.fs, COLORS.defeated.core)
    and colored(views[2].bar.glow, COLORS.engaged.frame) and captions[4].shown and captions[4].text == "Defeated")
check("letters A, B and C on the three in the fight, and the defeated one's gauge empty", views[1].letter == nil
    and not views[1].letterGlyph.core.shown and views[2].letter == 1 and cellAt(views[3].letterGlyph.core, glyphs.glyphs.B.core)
    and views[4].letter == 3 and views[4].bar.fill.value == 0 and views[4].bar.frame.alpha == 1)
local caster = views[2].cast
local castDepth = -caster.frame.points.TOPLEFT[4] + ns.TargetBar.CAST.h + plates.CAST.labelY + plates.CAST.labelH / 2
check("the one in a fight is casting, with a ring for casts you can interrupt", caster.frame.shown
    and caster.text.fs.text == "Shadow Bolt" and caster.ring.shown and caster.edges.top.colorFrom[1] == false
    and near(caster.fill.value, plates.PANEL.cast) and views[1].cast == nil)
check("and its caption makes room for CASTING", captions[2].points.TOP[4] < -castDepth)
local castZoom = zoom
XIVForeverDB.plateEnemyCasts = false
plates.changed()
root, zoom = plates.sample(stage, "enemy")
check("Cast bar off takes it out of the preview and gives the room back", not caster.frame.shown and zoom > castZoom
    and zoom == 1)
XIVForeverDB.plateEnemyCasts = nil
plates.changed()
plates.sample(stage, "enemy")
ok = true
for mode, want in pairs({ always = "SSSS", combat = "-SSS", peace = "S---", target = "--S-", never = "----" }) do
    XIVForeverDB.plateEnemyName = mode
    plates.changed()
    plates.sample(stage, "enemy")
    ok = ok and pattern(named) == want
end
check("four states keep every Name choice apart for enemies too", ok)
XIVForeverDB.plateEnemyName = nil
XIVForeverDB.plateColorClaimed = "e64545"
plates.changed()
plates.sample(stage, "enemy")
check("each enemy colour has its own plate", colored(views[3].name.fs, red) and colored(views[2].name.fs, COLORS.engaged.core))
XIVForeverDB.plateColorClaimed = nil
plates.changed()

plates.sample(stage, "hostile")
check("Hostile players: Lv60 and the job icon, letters once in combat, no guild by default", views[1].lv.core.shown
    and views[1].job.shown and not views[1].tag.fs.shown and views[1].letter == nil and views[2].letter == 1
    and views[3].letter == 2 and colored(views[2].name.fs, COLORS.hostile.core) and not views[4].root.shown)
check("one of them casting too", views[2].cast.frame.shown and views[2].cast.text.fs.text == "Fireball")
root, zoom = plates.sample(stage, "npc")
check("no cast bar left over on an NPC", not views[2].cast.frame.shown)
check("NPCs: the name in pale green, their title under it and a quest to take, no gauge by default",
    not views[1].lv.core.shown and not views[1].job.shown and colored(views[1].name.fs, COLORS.npc.core)
    and pattern(gauged) == "----" and captions[2].text == "In combat" and views[1].title.fs.text == "Innkeeper"
    and questAt(views[1].quest, "side", "offer"))
check("the captions drop below the title", captions[1].points.TOP[4] < -drop)
XIVForeverDB.plateEnemyCount = true
plates.changed()
plates.sample(stage, "enemy")
check("and the enemies' quest frame and count", questAt(views[1].quest, "side", "target")
    and views[1].count.fs.shown and views[1].count.fs.text == "4/10")
XIVForeverDB.plateEnemyCount = nil
plates.changed()
ok = true
for _, group in ipairs(plates.GROUPS) do
    ok = ok and plates.sample(stage, group.key) == root and colored(views[1].name.fs, plates.COLORS[group.colors[1]].core)
end
check("every group draws in its own colour", ok)
check("all of it without new frames, textures or text, or touching the live plates", #frames == made
    and regions == drawn and liveUntouched())

stage:SetSize(300, 340)
root, zoom = plates.sample(stage, "party")
check("a stage too narrow for 1X shrinks the preview to fit", zoom < 1 and near(root.scale, zoom * unit))
stage:SetSize(788, 340)

XIVForeverDB.nameplates = "game"
check("no preview while nameplates are Default", plates.sample(stage) == nil and plates.sample(stage, "party") == nil)
XIVForeverDB.nameplates = nil
plates.sample(stage, nil, plates.PANEL.mark)
local _, markedZoom = plates.sample(stage, nil, plates.PANEL.mark)
check("the Raid marker size preview shows a marker over the enemy only", plates.panel.views[1].mark.shown
    and plates.panel.views[1].mark.raid == plates.PANEL.mark and not plates.panel.views[2].mark.shown)
local _, plainZoom = plates.sample(stage)
check("and the other previews have none and no room for one", not plates.panel.views[1].mark.shown
    and plainZoom >= markedZoom)
loaded.DaylightUI_Nameplates = true
check("or while DaylightUI draws them", plates.sample(stage, "enemy") == nil)
loaded.DaylightUI_Nameplates = nil

WorldFrame = newObject("Frame", "WorldFrame")
load("Target.lua")
local arrow = ns.Arrow
local ratio = WorldFrame:GetEffectiveScale() / plates.scale()
local function glowIs(texture, color, boost)
    local k = (boost or 1) / 2
    return near(texture.color[1], color[1] * k) and near(texture.color[2], color[2] * k) and near(texture.color[3], color[3] * k)
end

made, drawn = #frames, regions
local marks, markZoom = arrow.sample(stage)
local mp = arrow.panel
local aimed, eyed = mp.views[1], mp.views[2]
local s = ns.DEFAULTS.arrowSize / arrow.ARROW_HEIGHT
check("the Markers preview draws two enemy plates with XIV Forever's names", marks == mp.root and marks.parent == stage
    and aimed.root.shown and eyed.root.shown and aimed.root.parent == marks and colored(aimed.name.fs, COLORS.engaged.core)
    and colored(eyed.name.fs, COLORS.unengaged.core) and aimed.letter == 1 and eyed.letter == nil
    and aimed.bar.fill.value < 1 and eyed.bar.frame.alpha == 0)
check("built from the live marker art", mp.target.edge.texture == arrow.ATLAS and mp.ring.edge.texture == arrow.ATLAS
    and mp.target.spinEdge.texture == arrow.ATLAS and mp.target.edge.coords[3] == arrow.target.edge.coords[3]
    and mp.focus.edge.coords[3] == arrow.focus.edge.coords[3] and mp.ring.glow.coords[3] == arrow.softEnemy.glow.coords[3])
check("the target arrow hangs from the first name's capitals", mp.target.frame.shown
    and mp.target.frame.points.BOTTOM[1] == aimed.tip and mp.target.frame.points.BOTTOM[2] == "CENTER"
    and near(mp.target.frame.width, arrow.PARTS.arrowEdge[3] * s) and near(mp.target.frame.height, ns.DEFAULTS.arrowSize))
check("with the auto-attack ring above it", mp.target.spinner.shown and mp.target.spinner.points.CENTER[1] == mp.target.frame
    and near(mp.target.spinner.width, arrow.PARTS.autoEdge[3] * s))
check("the focus marker rests on the second name", mp.focus.frame.shown and mp.focus.frame.points.BOTTOM[1] == eyed.tip
    and near(mp.focus.frame.height, arrow.PARTS.focusEdge[4] * s))
check("and the soft target ring sits under the second plate", mp.ring.frame.shown
    and mp.ring.frame.points.CENTER[1] == mp.plates[2] and mp.ring.frame.points.CENTER[2] == "BOTTOM"
    and near(mp.ring.frame.points.CENTER[4], -ns.DEFAULTS.ringDrop)
    and near(mp.ring.frame.width, arrow.PARTS.ringEdge[3] * s * ns.DEFAULTS.ringScale / 100)
    and mp.plates[2].points.CENTER[1] == eyed.root and mp.plates[2].height == arrow.PLATE.h)
check("By combat: red for the enemy in the fight, gold for the one not in it yet", glowIs(mp.target.glow, arrow.COLORS.hostile)
    and glowIs(mp.target.spinGlow, arrow.COLORS.hostile) and glowIs(mp.focus.glow, arrow.COLORS.neutral)
    and glowIs(mp.ring.glow, arrow.COLORS.neutral, arrow.RING_BOOST))
check("at 1X, with markers in the game plate's units", markZoom == 1 and near(marks.scale, unit)
    and mp.target.frame.ignoreParentScale and near(mp.target.frame.scale, WorldFrame:GetEffectiveScale())
    and near(mp.ring.frame.scale, 1) and near(mp.plates[1].scale, 1) and mp.plates[1].ignoreParentScale)
check("each plate's column is centred, so the tall ring doesn't push the arrow off the stage",
    aimed.root.points.CENTER[4] < 0 and eyed.root.points.CENTER[4] > 0
    and aimed.root.points.CENTER[3] < 0 and eyed.root.points.CENTER[3] > 0)
check("the arrows drop in again on each redraw", mp.target.frame.scripts.OnUpdate == mp.target.step
    and mp.target.frame.alpha == 0 and mp.focus.frame.scripts.OnUpdate == mp.focus.step
    and near(mp.target.frame.points.BOTTOM[4], (arrow.LIFT - arrow.TIP_ROWS.arrowEdge) * s))
mp.target.step(nil, 1)
check("and settle on the name", mp.target.frame.scripts.OnUpdate == nil and mp.target.frame.alpha == 1
    and near(mp.target.frame.points.BOTTOM[4], -arrow.TIP_ROWS.arrowEdge * s))
check("the live markers stay hidden and on UIParent", not arrow.target.frame.shown and arrow.target.frame.parent == UIParent
    and arrow.target.plate == nil and not arrow.focus.frame.shown and not arrow.softEnemy.frame.shown
    and not arrow.target.spinner.shown and liveUntouched())

made, drawn = #frames, regions
mp.focus.step(nil, 1)
XIVForeverDB.arrowSlide = false
arrow.sample(stage)
check("Slide in off: the arrow is just there", mp.target.frame.scripts.OnUpdate == nil and mp.target.frame.alpha == 1)
XIVForeverDB.arrowColor = "reaction"
arrow.sample(stage)
check("By reaction: both red, since both are aggressive", glowIs(mp.target.glow, arrow.COLORS.hostile)
    and glowIs(mp.focus.glow, arrow.COLORS.hostile) and glowIs(mp.ring.glow, arrow.COLORS.hostile, arrow.RING_BOOST))
XIVForeverDB.arrowColor = "white"
arrow.sample(stage)
check("White: all white", glowIs(mp.target.glow, arrow.COLORS.white) and glowIs(mp.focus.glow, arrow.COLORS.white)
    and glowIs(mp.target.spinGlow, arrow.COLORS.white))
XIVForeverDB.arrowColor = nil
XIVForeverDB.arrowSize = 144
XIVForeverDB.arrowHeight = 40
marks, markZoom = arrow.sample(stage)
check("Size grows the markers, and the scene shrinks to keep them on the stage", near(mp.target.frame.height, 144)
    and near(mp.focus.frame.width, arrow.PARTS.focusEdge[3] * 144 / arrow.ARROW_HEIGHT) and markZoom < 1
    and near(marks.scale, markZoom * unit) and near(mp.target.frame.scale, markZoom) and near(mp.plates[2].scale, markZoom))
check("Height raises the arrow off XIV Forever's names by what it adds to the default 4 px",
    mp.target.frame.points.BOTTOM[1] == aimed.tip and near(mp.target.frame.points.BOTTOM[4], 36 - arrow.TIP_ROWS.arrowEdge * 144 / arrow.ARROW_HEIGHT))
XIVForeverDB.nameplates = "game"
arrow.sample(stage)
check("over Default nameplates the plates hide and Height lifts the arrow off the game plate's top",
    not aimed.root.shown and not eyed.root.shown and mp.target.frame.points.BOTTOM[1] == mp.plates[1]
    and mp.target.frame.points.BOTTOM[2] == "TOP" and near(mp.target.frame.points.BOTTOM[4], 40)
    and mp.focus.frame.points.BOTTOM[1] == mp.plates[2])
XIVForeverDB.nameplates = nil
XIVForeverDB.arrowSize = nil
XIVForeverDB.arrowHeight = nil
XIVForeverDB.ringDrop = 100
XIVForeverDB.ringScale = 150
XIVForeverDB.arrowAuto = false
arrow.sample(stage)
check("Ring offset and Ring size move and grow the ring", near(mp.ring.frame.points.CENTER[4], -100)
    and near(mp.ring.frame.width, arrow.PARTS.ringEdge[3] * s * 1.5))
check("Auto-attack marker off hides the ring of arrows", mp.target.frame.shown and not mp.target.spinner.shown)
XIVForeverDB.ringDrop = nil
XIVForeverDB.ringScale = nil
XIVForeverDB.arrowAuto = nil
XIVForeverDB.arrow = false
arrow.sample(stage)
check("Target arrow off hides just the arrow", not mp.target.frame.shown and mp.focus.frame.shown and mp.ring.frame.shown)
XIVForeverDB.arrow = nil
XIVForeverDB.focusArrow = false
arrow.sample(stage)
check("Focus marker off hides just the focus marker", mp.target.frame.shown and not mp.focus.frame.shown
    and mp.ring.frame.shown)
XIVForeverDB.focusArrow = nil
XIVForeverDB.softRing = false
arrow.sample(stage)
check("Soft target ring off hides just the ring", mp.target.frame.shown and mp.focus.frame.shown
    and not mp.ring.frame.shown)
XIVForeverDB.arrow = false
XIVForeverDB.focusArrow = false
check("no preview with every marker off", arrow.sample(stage) == nil)
XIVForeverDB.arrow = nil
XIVForeverDB.focusArrow = nil
XIVForeverDB.softRing = nil
XIVForeverDB.arrowSlide = nil
arrow.sample(stage)
check("redrawing the markers makes no new frames, textures or text", #frames == made and regions == drawn)

IsInRaid = function() return false end
units.target = units.nameplate2
units.nameplate2.target = true
plates.refresh()
local live = arrow.target.frame
check("the live target arrow still rests on XIV Forever's name", live.shown and live.parent == healer
    and live.points.BOTTOM[1] == plates.views[healer].tip and near(live.points.BOTTOM[4], -arrow.TIP_ROWS.arrowEdge * s)
    and live.alpha == 1 and live.scripts.OnUpdate == nil)
arrow.updateTarget(true)
check("and slides onto it", live.scripts.OnUpdate == arrow.target.step and live.alpha == 0
    and live.points.BOTTOM[1] == plates.views[healer].tip)
arrow.target.step(nil, 1)
check("then settles", live.scripts.OnUpdate == nil and near(live.points.BOTTOM[4], -arrow.TIP_ROWS.arrowEdge * s))
XIVForeverDB.arrowHeight = 20
arrow.updateTarget(false)
check("Height lifts the live arrow off the name too", live.points.BOTTOM[1] == plates.views[healer].tip
    and near(live.points.BOTTOM[4], 16 - arrow.TIP_ROWS.arrowEdge * s))
XIVForeverDB.arrowHeight = nil
arrow.updateTarget(false)
XIVForeverDB.nameplates = "game"
plates.refresh()
check("and moves to the game plate's top once XIV Forever's names step aside", live.shown
    and live.points.BOTTOM[1] == healer and live.points.BOTTOM[2] == "TOP"
    and near(live.points.BOTTOM[4], ns.DEFAULTS.arrowHeight))
XIVForeverDB.nameplates = nil

local foeRoot = plates.views[plateFor.nameplate7 or healer].root
check("plates sit on the game plate's centre by default", foeRoot.points.CENTER[1] ~= nil and near(foeRoot.points.CENTER[4], 0))
XIVForeverDB.plateY = -20
XIVForeverDB.plateScale = 150
plates.refresh()
check("Plates up / down moves them in screen pixels, whatever their size", near(foeRoot.points.CENTER[4] * 1.5, -20)
    and near(foeRoot.scale, plates.scale()))
XIVForeverDB.plateY, XIVForeverDB.plateScale = nil, nil
plates.refresh()

local logged = {}
ns.Log = { add = function(kind, value) logged[#logged + 1] = kind .. ": " .. value end }
local zoomNow = 10
GetCameraZoom = function() return zoomNow end
local spots = { player = { 0, 0 } }
local squares = {}
UnitDistanceSquared = function(u)
    local squared = squares[u]
    if not squared then
        return 0, false
    end
    return squared, true
end
UnitPosition = function(u)
    local spot = spots[u]
    if not spot then
        return nil
    end
    return spot[1], spot[2], 0, 0
end

local foe = add("nameplate11", { name = "Boar", level = 5, enemy = true, reaction = 2, guid = "Creature-boar" })
units.softenemy = units.nameplate11
plateFor.softenemy = foe
local ring = arrow.softEnemy
local base = arrow.PARTS.ringEdge[3] * s * ns.DEFAULTS.ringScale / 100
spots.softenemy = { 6, 8 }
arrow.retarget(ring)
check("10 yards away with the camera 10 yards back, the ring keeps its set size and offset", ring.state == "enter"
    and near(ring.reach, 1) and near(ring.frame.width, base) and near(ring.frame.points.CENTER[4], -ns.DEFAULTS.ringDrop))
zoomNow = 0
ring.step(nil, 1)
check("with the camera at the eyes it is twice the size and twice as far below the plate", ring.state == "shown"
    and near(ring.reach, 2) and near(ring.frame.width, 2 * base) and near(ring.frame.points.CENTER[4], -2 * ns.DEFAULTS.ringDrop))
zoomNow = 10
spots.softenemy = { 18, 24 }
ring.step(nil, 0.016)
check("it keeps following once landed: 30 yards away it is half the size", ring.frame.scripts.OnUpdate == ring.step
    and near(ring.reach, 0.5) and near(ring.frame.width, base / 2))
zoomNow = 0
spots.softenemy = { 0, 1 }
ring.step(nil, 0.016)
check("right up close it stops growing at four times", near(ring.reach, arrow.REACH.most))
zoomNow = 10
spots.softenemy = nil
ring.step(nil, 0.016)
check("where the game stops giving a position the ring holds its last reading", near(ring.reach, 20 / 11))
spots.softenemy = { 6, 8 }
arrow.tracing = true
ring.step(nil, 0.016)
check("a ring trace logs the distance, the camera zoom and the nearness", logged[#logged]
    and logged[#logged] == "trace: softenemy npc enemy, yards 10.0 (position), zoom 10.0, nearness 1.00")
local traced = #logged
ring.step(nil, 0.1)
check("at most twice a second", #logged == traced)
arrow.tracing = nil
units.softenemy = nil
arrow.retarget(ring)
ring.step(nil, 1)
local hardTarget = units.target
units.target = nil
local pal = add("nameplate12", { name = "Moonwhisper", level = 5, player = true, reaction = 5, guid = "Player-pal" })
units.softfriend = units.nameplate12
spots.softfriend = { 0, 30 }
check("/xiv ring falls back to the soft friend",
    arrow.probe() == "softfriend player friend, yards 30.0 (position), zoom 10.0, nearness 0.50")
spots.softfriend = nil
squares.softfriend = 900
check("where the game gives no position, the distance it gives stands in",
    arrow.probe() == "softfriend player friend, yards 30.0 (distance), zoom 10.0, nearness 0.50")
squares.softfriend = nil
check("and with neither the ring keeps its set size", arrow.probe() == "softfriend player friend, yards ? (none), zoom 10.0, nearness 1.00")
fire("PLAYER_LOGIN")
check("the range items load at login", itemsLoaded[17626] and itemsLoaded[18904] and itemsLoaded[13289])
for _, band in ipairs(arrow.BANDS) do
    itemReach[band.items[1]] = band.yards + 3
end
unitYards.softfriend = 20
check("then items in range of the friend place them between two steps, each reaching 3 yards past its range",
    arrow.probe() == "softfriend player friend, yards 20.5 (range), zoom 10.0, nearness 0.66")
unitYards.softfriend = 50
check("and past the last step a little beyond it", arrow.probe():find("yards 43.0 %(range%)") ~= nil)
unitYards.softfriend = 3
check("and inside the first between it and you", arrow.probe():find("yards 6.5 %(range%)") ~= nil)

local ally = arrow.softFriend
plateFor.softfriend = pal
units.softfriend = units.nameplate12
unitYards.softfriend = 30
arrow.retarget(ally)
check("a ring on a stranger starts at the step's middle", near(ally.yards, 30.5) and near(ally.reach, 20 / 40.5))
unitYards.softfriend = 12
ally.step(nil, 0.25)
ally.step(nil, 0.1)
local partWay = ally.yards
check("and eases to the next step instead of jumping", partWay < 30.5 and partWay > 6.5)
for _ = 1, 30 do
    ally.step(nil, 0.1)
end
check("arriving there", math.abs(ally.yards - 6.5) < 0.01)
combat = true
itemChecks = 0
unitYards.softfriend = 30
for _ = 1, 5 do
    ally.step(nil, 0.1)
end
check("in a fight it asks no range item, since the game blocks them there", itemChecks == 0)
check("and holds the last reading", math.abs(ally.yards - 6.5) < 0.01)
combat = false
unitYards.softfriend = nil
for _ = 1, 5 do
    ally.step(nil, 0.1)
end
check("when the checks go quiet, as in a fight, it holds the last reading", math.abs(ally.yards - 6.5) < 0.01)
units.softfriend = nil
arrow.retarget(ally)
ally.step(nil, 1)
units.softfriend = nil
check("and says when there is nothing to read", arrow.probe() == "no target or soft target")
units.target = hardTarget

local picked = nil
ns.PartyNav = { pick = function() return picked end }
UnitIsUnit = function(a, b) return units[a] ~= nil and units[a] == units[b] end
units.party1 = units.nameplate12
fire("NAME_PLATE_UNIT_ADDED", "nameplate12")
local pick = arrow.navPick
picked = "party1"
arrow.updatePick()
check("a D-pad party pick gets no ring by default", pick.state == "hidden")
XIVForeverDB.ringNav = true
arrow.updatePick()
check("with the option on the ring finds the party member's plate through its nameplate token",
    pick.unit == "party1" and pick.plate == pal and pick.state == "enter")
units.softfriend = units.nameplate12
arrow.retarget(ally)
check("and the soft friend ring stays off the same player", ally.state == "hidden")
picked = nil
arrow.updatePick()
check("dropping the pick lets the ring go", pick.state == "leave")
check("and hands the player back to the soft friend ring", ally.state == "enter" and ally.plate == pal)
XIVForeverDB.ringNav = nil
units.softfriend = nil
units.party1 = nil
UnitIsUnit = nil
ns.PartyNav = nil

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
