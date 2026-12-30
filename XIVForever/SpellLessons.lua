local _, xiv = ...

local lessons = {}
xiv.SpellLessons = lessons

local function forYou(row, race)
    return row.races == nil or bit.band(row.races, bit.lshift(1, race - 1)) ~= 0
end

local function following(row)
    local known = 0
    for index = 2, #row.spells, 2 do
        if C_SpellBook.IsSpellKnown(row.spells[index]) then
            known = index
        end
    end
    if known == 0 and row.talent then
        return nil, nil
    end
    return row.spells[known + 1], row.spells[known + 2]
end

local function homeOf(row)
    return row.line and C_SpellBook.GetSkillLineIndexByID(row.line) or Enum.SpellBookSkillLineIndex.General
end

local function sooner(a, b)
    if a.level ~= b.level then
        return a.level < b.level
    end
    return a.spell < b.spell
end

function lessons.of(line)
    local list = {}
    if not line or not xiv.setting("spellbookLessons") then
        return list
    end
    local _, class = UnitClass("player")
    local _, _, race = UnitRace("player")
    for _, row in ipairs(xiv.CLASS_SPELLS[class]) do
        local level, spell = following(row)
        if spell and forYou(row, race) and homeOf(row) == line then
            list[#list + 1] = { level = level, spell = spell }
        end
    end
    table.sort(list, sooner)
    return list
end
