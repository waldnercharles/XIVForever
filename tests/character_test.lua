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
    for _, verb in ipairs({ "Set", "Clear", "Enable", "Create", "Register" }) do
        if string.sub(name, 1, #verb) == verb then
            return noop
        end
    end
    local child = newObject(name)
    rawset(object, name, child)
    return child
end }
function newObject(name) return setmetatable({ name = name, shown = true, enabled = true, scripts = {} }, meta) end
function methods:SetShown(shown) self.shown = shown and true or false end
function methods:IsShown() return self.shown end
function methods:IsVisible() return self.shown end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetEnabled(on) self.enabled = on end
function methods:IsEnabled() return self.enabled end
function methods:SetText(text) self.text = text end
function methods:SetFormattedText(format, ...) self.text = string.format(format, ...) end
function methods:GetText() return self.text end
function methods:SetAlpha(alpha) self.alpha = alpha end
function methods:SetValue(value) self.value = value end
function methods:SetScript(script, fn) self.scripts[script] = fn end
function methods:HookScript(script, fn) self.scripts[script] = fn end
function methods:GetWidth() return 368 end
function methods:GetHeight() return 30 end
function methods:GetStringHeight() return 16 end
function methods:GetRegions() end
function methods:GetStatusBarTexture() return newObject("fill") end
function methods:GetChildren() end
function methods:CreateTexture() return newObject("texture") end
function methods:CreateFontString() return newObject("string") end
STAT_AVERAGE_ITEM_LEVEL = "Item Level"
function CreateFrame() return newObject("made") end
function hooksecurefunc(owner, name, fn)
    local before = owner[name]
    rawset(owner, name, function(...)
        before(...)
        fn(...)
    end)
end

local HIDDEN = setmetatable({}, { __eq = function() error("compared a hidden number") end, __concat = function() error("joined a hidden number") end })
function issecretvalue(value) return value == nil and false or rawequal(value, HIDDEN) end
function BreakUpLargeNumbers(number) return (string.gsub(tostring(number), "(%d)(%d%d%d)$", "%1,%2")) end
function UnitExists() return true end
function UnitPowerType() return 1 end
function UnitHealth() return 4000 end
function UnitHealthMax() return 5984 end
function UnitPower() return 5 end
function UnitPowerMax() return 100 end
C_Spell = { GetSpellTexture = function(spell) return "icon" .. spell end }
GREEN_FONT_COLOR = { WrapTextInColorCode = function(_, text) return "<green>" .. text end }
ScrollBoxListMixin = { Event = { OnUpdate = "OnUpdate" } }
STAT_FORMAT = "%s:"
for _, name in ipairs({ "PRIMARY_ATTRIBUTES", "WEAPONS", "COMBAT", "DEFENSE", "MODIFIERS", "RESISTANCE", "GENERAL" }) do
    _G["STAT_CATEGORY_" .. name] = name
end

local spots, inks, bands, slices, icons = {}, {}, {}, {}, {}
local settings = { characterScore = "score" }
local ns = {
    setting = function(key) return settings[key] end, CharacterGear = { explainLevel = noop },
    on = noop, watchFonts = noop, labelFont = function(font) return font end,
    ParameterBar = { WHITE = "white", LABELS = { hp = "HP", mp = "MP", tp = "TP" } },
    Appearance = { soften = function(color) return color end },
    GameWindow = { BAR = { height = 24 }, quiet = noop, watchLit = noop, watchEnabled = noop, keepFromCursor = noop },
    ItemSlot = { newRowIcon = function() return { layers = {}, frame = newObject("icon") } end, placeRowIcon = noop,
        paintRowIcon = function(icon, texture) icons[icon] = texture end },
    Window = { GOLD_BAND = {}, font = noop, line = newObject, layoutLine = noop, layoutInset = noop, figureNine = noop, label = newObject, setFigure = noop,
        tintSlices = noop, layoutBand = noop, band = function() return {} end,
        text = function() return newObject("text") end,
        figure = function() return newObject("figure") end,
        figureSlices = function(_, _, name) return { art = name } end,
        layoutSlices = function(part, _, _, _, width) part.width = width end,
        showSlices = function(part, shown) slices[part] = shown and true or false end,
        showBand = function(band, shown) bands[band] = shown end,
        put = function(part, _, x, y) spots[part] = { x = x, y = y } end,
        ink = function(label, color) inks[label] = color end },
}
for _, name in ipairs({ "CharacterStats.lua", "CharacterDetails.lua", "CharacterCurrency.lua", "CharacterPages.lua" }) do
    assert(loadfile(dir .. "/" .. name))("XIVForever", ns)
end
local stats, details, pages = ns.CharacterStats, ns.CharacterDetails, ns.CharacterPages

local order, listed = {}, {}
local function add(name, header, label)
    local row = newObject(name)
    row.Label.text = label or name .. ":"
    function row:GetElementData() return { name = name, isHeader = header } end
    listed[name] = row
    order[#order + 1] = row
end
local function group(name, ...)
    add(name, true)
    for _, stat in ipairs({ ... }) do
        add(stat, false)
    end
end
group("GENERAL", "HEALTH", "POWER", "SPEED")
group("PRIMARY_ATTRIBUTES", "STRENGTH", "AGILITY", "STAMINA", "INTELLECT", "SPIRIT")
group("WEAPONS", "MAINHAND", "OFFHAND")
group("MODIFIERS", "HIT")
group("DEFENSE", "ARMOR", "DODGE", "PARRY")
group("RESISTANCE", "FIRE")

local update = nil
local pane = newObject("pane")
function pane.ScrollBox:RegisterCallback(_, fn) update = fn end
function pane.ScrollBox:EnumerateFrames() return ipairs(order) end
function pane.ScrollBox:FindFrameElementDataIndex(row)
    for index, other in ipairs(order) do
        if other == row then
            return index
        end
    end
end
local handed = nil
local page = stats.dress(pane, "player", newObject("host"), function(rows) handed = rows end)
update()

stats.paintLevel(57)
eq("the item level joins the general attributes while the gear score is at the top", page.level.Value.text, 57)
eq("above the other general rows", spots[page.level].y < spots[listed.SPEED].y, true)
eq("strength is a body attribute", inks[listed.STRENGTH.Label], stats.BODY)
eq("intellect is a mind attribute", inks[listed.INTELLECT.Label], stats.MIND)
eq("the mind attributes stand beside the body's", spots[listed.INTELLECT].y, spots[listed.STRENGTH].y)
eq("a name loses its colon", listed.STRENGTH.Label.text, "STRENGTH")
eq("the weapons start below the attributes", spots[listed.MAINHAND].y > spots[listed.STAMINA].y, true)
eq("defense stands beside the weapons", spots[listed.ARMOR].y, spots[listed.MAINHAND].y)
eq("in the right column", spots[listed.ARMOR].x > spots[listed.MAINHAND].x, true)
eq("the next pair starts level under the longer one", spots[listed.HIT].y, spots[listed.FIRE].y)
eq("below the last defense row", spots[listed.FIRE].y > spots[listed.PARRY].y, true)
eq("the health row is under the HP gauge", spots[listed.HEALTH].x, stats.GAUGE.hp)
eq("and shows only the gauge", listed.HEALTH.alpha, 0)
eq("health now", page.hp.now.text, "4000")
eq("health at most", page.hp.most.text, "5984")
eq("rage reads as TP", page.power.label.text, "TP")
eq("the cursor gets every stat but no heading", #handed, 16)

eq("a standing loses the spaces around its slash", details.bare("|cffffffff1,500 / 6,000|r"), "1,500/6,000")
eq("and named colors too", details.bare("|cnGREEN_FONT_COLOR:5|r"), "5")
local pill = details.newPill(newObject("parent"))
details.paintPill(pill, nil, 0, 0, 104, 0.5, 0, 0.6, 0.1)
eq("a good standing has the green bar", slices[pill.green] and not slices[pill.pale], true)
eq("half full", pill.green.width, 50)
details.paintPill(pill, nil, 0, 0, 104, 0.5, 0.8, 0.1, 0.1)
eq("a bad standing has the tinted one", slices[pill.pale] and not slices[pill.green], true)
details.paintPill(pill, nil, 0, 0, 104, 0, 0, 0.6, 0.1)
eq("an empty bar shows no fill", slices[pill.green] or slices[pill.pale], false)

local open, off = newObject("open"), newObject("off")
off.enabled = false
eq("the cursor skips a tick box you can't use", #details.targets({ boxes = { { button = open }, { button = off } } }), 1)

local plans = {}
for _, plan in ipairs(pages.PLANS) do
    plans[plan.frame] = plan
end
local function rowOf(plan, data, prepare)
    local row, art = newObject("row"), {}
    rawset(row, "ToggleCollapseButton", false)
    row.elementData = data
    prepare(row)
    plan.dress(row, art)
    plan.paint(row, art)
    return art
end

local function standing(data, rank, value)
    return rowOf(plans.ReputationFrame, data, function(row)
        local bar = row.Content.ReputationBar
        bar.reputationStandingText, bar.barProgressText, bar.fillPercent = rank, value, 0.25
        function bar.Fill:GetVertexColor() return 0, 0.6, 0.1 end
    end)
end
local friendly = standing({ name = "Booty Bay" }, "Friendly", "1,500 / 6,000")
eq("a faction's rank", friendly.rank.text, "Friendly")
eq("and its progress", friendly.value.text, "1,500/6,000")
eq("a faction at war is red", inks[standing({ name = "Bloodsail", atWarWith = true }, "Hated", "").name], pages.WAR)
eq("a heading has no rank", standing({ name = "Alliance", isHeader = true }, "Friendly", "1 / 2").rank.text, "")

local function skill(data)
    return rowOf(plans.SkillsFrame, data, function(row)
        row.Content.SkillsBar.barProgressText, row.Content.SkillsBar.fillPercent = "300 / 300", 1
    end)
end
eq("a skill's most", skill({ skillID = 164, rank = 300, maxRank = 300, modifier = 0 }).value.text, "/300")
eq("with its bonus", skill({ skillID = 43, rank = 300, maxRank = 300, modifier = 5 }).value.text, "<green>+5 /300")
eq("a bonus hidden in a fight shows the game's text", skill({ skillID = 95, rank = 300, maxRank = 300, modifier = HIDDEN }).value.text, "300 / 300")
local plate = skill({ skillID = 293, rank = 1, maxRank = 1, modifier = 0 })
eq("a skill with one rank has no number", plate.number.text, "")
eq("and no bar", slices[plate.gauge.back], false)
eq("but its icon", icons[plate.icon], "icon750")

local function currency(quantity, most, watched)
    return rowOf(plans.TokenFrame, { name = "Marks", quantity = quantity, maxQuantity = most, iconFileID = 5, isShowInBackpack = watched }, noop)
end
local marks = currency(1250, 0, true)
eq("a currency's amount", marks.count.text, "1,250")
eq("one you watch has the check", marks.check.shown, true)
local honor = currency(3000, 9500, false)
eq("one with a limit shows it", honor.count.text, "3,000/9,500")
eq("without the check", honor.check.shown, false)
eq("one you have none of is grey", inks[currency(0, 0, false).count], ns.CharacterCurrency.SOFT)

local function shelf(isHead)
    local row = newObject("row")
    rawset(row, "StateIcon", isHead)
    return row
end
local shelves = { shelf(true), shelf(false), shelf(false), shelf(true), shelf(false) }
plans.TokenFrame.place(nil, shelves)
eq("the first category starts at the top", spots[shelves[1]].y, 0)
eq("its currencies follow", spots[shelves[2]].y, 30)
eq("one below the other", spots[shelves[3]].y, 70)
eq("the next category keeps its distance", spots[shelves[4]].y, 120)
eq("currencies are set in from their heading", spots[shelves[5]].x > spots[shelves[4]].x, true)

local listing = { { isHeader = true, isHeaderExpanded = false }, { isHeader = true, isHeaderExpanded = true }, { isHeader = false }, { isHeader = true, isHeaderExpanded = false } }
local opened = {}
C_CurrencyInfo = {
    GetCurrencyListSize = function() return #listing end,
    GetCurrencyListInfo = function(index) return listing[index] end,
    ExpandCurrencyList = function(index, open) opened[#opened + 1] = index .. tostring(open) end,
    SetCurrencyUnused = noop,
}
ns.CharacterCurrency.setup()
C_CurrencyInfo.SetCurrencyUnused(3, true)
eq("folded categories open from the bottom up", table.concat(opened, " "), "4true 1true")

local function counted(value)
    function GetStatistic(id) return id == 7 and value end
    return rowOf(plans.StatisticsFrame, { statID = 7, value = "--" }, noop).value.text
end
local function coin(name) return "|TInterface\\MoneyFrame\\UI-" .. name .. "Icon:0:0:2:0|t" end
ns.Money = { text = function(copper) return copper .. " copper" end }
eq("a statistic's number", counted("5875"), "5,875")
eq("one never counted", counted("0"), "--")
eq("one the game has nothing for", counted("--"), "--")
eq("gold the game's page leaves out", counted("1,753" .. coin("Gold") .. " 28" .. coin("Silver") .. " 50" .. coin("Copper")), "17532850 copper")
eq("a number with a name", counted("5 (Beasts)"), "5 (Beasts)")
eq("a hidden statistic is passed on", rawequal(counted(HIDDEN), HIDDEN), true)

print(failed and "character: FAILED" or "character: ok")
os.exit(failed and 1 or 0)
