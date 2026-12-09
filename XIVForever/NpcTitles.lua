local _, xiv = ...

local titles = {}
xiv.NpcTitles = titles

titles.NONE = {}

local function levelPattern(template)
    local marked = string.gsub(template, "%%[%d%$]*[ds]", "\1")
    local plain = string.gsub(marked, "[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0")
    return "^" .. string.gsub(plain, "\1", ".-")
end

titles.LEVEL_LINES = { levelPattern(UNIT_LEVEL_TEMPLATE), "^Lv" }

local function levelLine(text)
    for _, pattern in ipairs(titles.LEVEL_LINES) do
        if string.find(text, pattern) then
            return true
        end
    end
    return false
end

local function unwrap(text)
    return (string.gsub(string.gsub(text, "^<", ""), ">$", ""))
end

local function titleOfTip(tip)
    if type(tip) ~= "table" or type(tip.lines) ~= "table" then
        return nil
    end
    local line = tip.lines[2]
    if type(line) ~= "table" or xiv.isSecret(line.leftText) or type(line.leftText) ~= "string" then
        return nil
    end
    local text = line.leftText
    if text == "" or levelLine(text) then
        return nil
    end
    return unwrap(text)
end

function titles.known(id)
    local db = xiv.QuestMarks.db
    return db ~= nil and id ~= nil and db.Npc.Exists(id)
end

function titles.serves(id)
    local N = xiv.QuestMarks.db.Npc
    return (N.npcFlags(id) or 0) ~= 0 or #(N.questStarts(id) or titles.NONE) > 0
        or #(N.questEnds(id) or titles.NONE) > 0
end

function titles.title(id, tip)
    local db = xiv.QuestMarks.db
    if db and id then
        local name = db.Npc.subName(id)
        if name and name ~= "" then
            return unwrap(name)
        end
        if db.Npc.Exists(id) then
            return nil
        end
    end
    return titleOfTip(tip)
end
