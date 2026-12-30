local dir = arg[1]
local failed = false
local noop = function() end

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

local methods, newObject = {}, nil
local meta = { __index = function(object, name)
    if methods[name] then
        return methods[name]
    elseif type(name) ~= "string" or not string.find(name, "^%u") then
        return nil
    end
    for _, verb in ipairs({ "Set", "Clear", "Enable", "Remove" }) do
        if string.sub(name, 1, #verb) == verb then
            return noop
        end
    end
    local child = newObject()
    rawset(object, name, child)
    return child
end }
function newObject() return setmetatable({ shown = true }, meta) end
function methods:SetShown(shown) self.shown = shown and true or false end
function methods:SetText(text) self.text = text end
function methods:GetText() return self.text end
function methods:SetVertexColor(red) self.shade = red end
function methods:SetTexture(texture) self.texture = texture end
function methods:SetScript(name, fn) rawset(self, name, fn) end
function methods:CreateTexture() return newObject() end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end

function hooksecurefunc(owner, name, fn)
    local before = owner[name]
    rawset(owner, name, function(...)
        before(...)
        fn(...)
    end)
end

local HIDDEN = {}
local fighting = false
local costs = {}
local level = 24
local levels = {}
local passives = {}
SPELL_PASSIVE = "Passive"
local known, unloaded, asked = {}, {}, {}
C_Spell = {
    GetSpellPowerCost = function(spell) return costs[spell] end,
    GetSpellName = function(spell) return "Spell " .. spell end,
    GetSpellSubtext = function(spell) return unloaded[spell] and "" or "Rank " .. spell % 10 end,
    GetSpellTexture = function(spell) return spell end,
    IsSpellDataCached = function(spell) return not unloaded[spell] end,
    RequestLoadSpellData = function(spell) asked[spell] = true end,
}
Enum = { SpellBookSkillLineIndex = { General = 1 } }
bit = require("bit")
TRADE_SKILLS_UNLEARNED_TAB = "Unlearned"
PlayerSpellsFrame = {}
function CreateFrame() return newObject() end
function UnitClass() return "Mage", "MAGE" end
function UnitRace() return "Gnome", "Gnome", 7 end
C_SpellBook = {
    IsSpellKnown = function(spell) return known[spell] or false end,
    GetSkillLineIndexByID = function(line) return ({ [6] = 2, [8] = 3 })[line] end,
    GetSpellBookItemLevelLearned = function(slot) return levels[slot] end,
    IsSpellBookItemPassive = function(slot) return passives[slot] or false end,
}
function UnitLevel() return level end
function WrapTextInColorCode(text, color) return "|c" .. color .. text .. "|r" end
InputUtil = { IsGamepadUIEnabled = function() return true end }
local refreshed, listening = 0, {}
SmartNavigation = { currentButton = nil, SelectButton = noop, RefreshButtonGroups = function() refreshed = refreshed + 1 end }

local spots, lines, fitted, revealed = {}, {}, nil, nil
local view = { sheet = newObject(), clip = newObject(), offset = 0, box = nil }
local ns = {
    text = function(text) return text end,
    on = function(event, fn) listening[event] = fn end,
    setting = function() return true end,
    CLASS_SPELLS = { MAGE = {
        { line = 6, spells = { 4, 101, 8, 102, 14, 103, 30, 104 } },
        { line = 6, spells = { 26, 201 } },
        { line = 6, talent = true, spells = { 20, 301, 30, 302 } },
        { line = 6, races = 1, spells = { 1, 401 } },
        { line = 8, spells = { 1, 501, 6, 502 } },
        { spells = { 6, 601 } },
    } },
    labelFont = function(font) return font end,
    isSecret = function(value) return value == HIDDEN end,
    ParameterBar = { LABELS = { hp = "HP", mp = "MP", tp = "TP" } },
    ItemSlot = { paintLoose = noop, parkKeys = noop, dress = noop },
    GameWindow = { free = function() return not fighting end },
    ClassBadge = { GOLD = {} },
    ListView = {
        new = function(_, box) view.box = box return view end,
        fit = function(_, total) fitted = total end,
        reveal = function(_, top, bottom) revealed = { top = top, bottom = bottom } end,
    },
    Window = {
        font = noop, tintSlices = noop, layoutInset = noop, spellNine = noop,
        text = newObject, spellArt = newObject, line = newObject,
        showSlices = function(line, shown) line.shown = shown end,
        layoutLine = function(line, _, _, y, width) lines[line] = { y = y, width = width } end,
        put = function(part, _, x, y) spots[part] = { x = x, y = y } end,
    },
}
for _, name in ipairs({ "SpellLessons.lua", "SpellTile.lua", "TileList.lua", "SpellPage.lua" }) do
    assert(loadfile(dir .. "/" .. name))("XIVForever", ns)
end
local tile, page, sheet = ns.SpellTile, ns.SpellPage, ns.TileList

local function newRow(slot, name, rank)
    local row = newObject()
    row.slotIndex, row.spellBank = slot, 0
    row.spellBookItemInfo = { spellID = slot, isPassive = passives[slot] or false }
    row.Name.text, row.SubName.text = name, rank
    function row:GetElementData() return { templateKey = "SPELL", slotIndex = slot, spellBank = 0 } end
    function row:HasValidData() return true end
    function row:IsFlyout() return false end
    return row
end

local function newHeader(text)
    local row = newObject()
    function row:GetElementData() return { templateKey = "HEADER", text = text } end
    return row
end

costs[1] = { { type = 0, cost = 390 } }
costs[2] = { { type = 1, cost = 15 } }
costs[3] = { { type = 0, cost = 0 } }
passives[4] = true
costs[4] = { { type = 0, cost = 5 } }
eq("rank and mana", tile.detail(newRow(1, "Arcane Explosion", "Rank 6")), "Rank 6 MP: 390")
eq("rage reads as TP", tile.detail(newRow(2, "Heroic Strike", "")), "TP: 15")
eq("a free spell shows no cost", tile.detail(newRow(3, "Attack", nil)), "")
eq("a passive shows no cost", tile.detail(newRow(4, "Dodge", "Passive")), "Passive")

costs[1] = { { type = 0, cost = HIDDEN } }
eq("a hidden cost reads as last seen", tile.detail(newRow(1, "Arcane Explosion", "Rank 6")), "Rank 6 MP: 390")
costs[1] = { { type = 0, cost = 390 } }

local later = newRow(5, "Blizzard", "")
later.isUnlearned, levels[5] = true, 30
eq("a later spell shows its level", tile.detail(later), "Lv. 30")
local ready = newRow(6, "Blink", "")
ready.isUnlearned, ready.isTrainable, levels[6] = true, true, 20
ready.RequiredLevel.text = "Visit a trainer"
eq("a spell a trainer has stands out", tile.detail(ready), "|c" .. tile.READY .. "Visit a trainer|r")

local listed, mode, tab = {}, false, 1
local book = newObject()
function book:IsInSearchResultsMode() return mode end
function book:GetTab() return tab end
local line = nil
function book:GetActiveCategoryMixin() return line and { skillLineIndex = line } end
function book.PagedSpellsFrame:EnumerateFrames() return ipairs(listed) end
local first = newObject()
rawset(first, "Layout", noop)
rawset(book.PagedSpellsFrame, "ViewFrames", { first })
page.dress(book, newObject(), newObject(), noop)

local function list(...)
    listed = { ... }
    first.Layout()
end

local a, b, c, d, dodge = newRow(1, "Arcane Explosion"), newRow(2, "Heroic Strike"), newRow(3, "Attack"), newRow(7, "Blink"), newRow(4, "Dodge")
page.resize(3)
list(newHeader("Arcane"), a, dodge, b, c, d)
local T, S = sheet.TILE, tile.SIZE
eq("the first spell is under the note", spots[a].y, sheet.NOTE.height)
eq("the second stands beside it", spots[b].x - spots[a].x, T.pitch)
eq("in the same row", spots[b].y, spots[a].y)
eq("the fourth starts the next row", spots[d].x, spots[a].x)
eq("one row down", spots[d].y - spots[a].y, T.row)
eq("passives come last, under their own heading", spots[dodge].y, sheet.NOTE.height + 2 * T.row + sheet.GAP + sheet.PART.height)
eq("a short page has nothing to scroll", fitted <= sheet.LIST.height, true)

SmartNavigation.currentButton = a.Button
SmartNavigation.SelectButton()
eq("the first row brings the top into view", revealed.top, 0)
SmartNavigation.currentButton = d.Button
SmartNavigation.SelectButton()
eq("a lower row brings itself into view", revealed.bottom, spots[d].y + S.height + sheet.GLOW)

view.offset = 120
list(a, b)
eq("the same page keeps its place", view.offset, 120)
tab = 2
list(a, b)
eq("another page starts at the top", view.offset, 0)

page.resize(2)
list(a, b, c)
eq("two columns put the third spell in the next row", spots[c].y - spots[a].y, T.row)
eq("and take a column off the width", sheet.width(3) - sheet.width(2), T.pitch)

mode = true
list(newHeader("Name Matches"), a, newHeader("Related"), b, c)
eq("a search has no note, only its headings", spots[a].y, sheet.PART.height)
eq("the next heading follows the last result", spots[b].y, 2 * sheet.PART.height + T.row + sheet.GAP)
mode = false

local function due(index)
    local found = {}
    for _, lesson in ipairs(ns.SpellLessons.of(index)) do
        found[#found + 1] = lesson.level .. ":" .. lesson.spell
    end
    return table.concat(found, " ")
end
known[101], known[102] = true, true
eq("the next rank after the highest you know, then what else comes, by level", due(2), "14:103 26:201")
known[103], known[104] = true, true
eq("a spell with every rank is left out", due(2), "26:201")
known[301] = true
eq("a talent's ranks come once you have the talent", due(2), "26:201 30:302")
eq("each category has its own", due(3), "1:501")
eq("what has no school goes under General", due(1), "6:601")
eq("no category, no list", due(nil), "")
known = { [101] = true }

local made = {}
local plainLesson = tile.newLesson
function tile.newLesson(...)
    made[#made + 1] = plainLesson(...)
    return made[#made]
end
local made_text = {}
local plainText = ns.Window.text
function ns.Window.text(...)
    made_text[#made_text + 1] = plainText(...)
    return made_text[#made_text]
end
page.resize(3)
line, unloaded[201] = 2, true
list(a, b, dodge)
eq("unlearned spells come after the passives", spots[made[1]].y > spots[dodge].y, true)
eq("side by side", spots[made[2]].y, spots[made[1]].y)
eq("the pad cursor is told about the new tiles once", refreshed, 1)
eq("they are dimmed", made[1].icon.shade, tile.DIM)
local words = {}
for _, text in ipairs(made_text) do
    words[text.text or ""] = true
end
eq("a level you have reached stands out", words["Spell 102\nRank 2 |c" .. tile.READY .. "Lv. 8|r"], true)
eq("a rank that isn't loaded yet is asked for", asked[201], true)
unloaded[201] = nil
listening.SPELL_DATA_LOAD_RESULT(nil, 201, true)
local shown = false
for _, text in ipairs(made_text) do
    shown = shown or text.text == "Spell 201\nRank 1 Lv. 26"
end
eq("and written when it comes", shown, true)
list(a, b, dodge)
eq("the same tiles are used again", #made .. " " .. refreshed, "2 1")
local listedRow = newRow(102, "Spell 102")
list(a, listedRow)
eq("a spell the game lists itself isn't listed twice", made[1].icon.texture .. " " .. tostring(made[2].shown), "201 false")
mode = true
list(newHeader("Name Matches"), a)
eq("a search hides them", made[1].shown, false)
mode, line = false, nil

page.resize(2)
list(a, b, c)
fighting = true
local before = spots[a]
list(c, a)
eq("a locked row stays where it is in a fight", spots[a], before)
fighting = false

if failed then
    os.exit(1)
end
print("ok")
