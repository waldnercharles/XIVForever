local _, xiv = ...

xiv.words = {}
xiv.phrases = {}
xiv.spirits = { "spirit", "ghost", "specter", "spectre", "wraith", "phantom", "shade", "apparition", "banshee", "wisp" }
xiv.powers = { "c'thun", "yogg", "n'zoth", "y'shaarj", "old god", "sargeras", "kil'jaeden", "archimonde" }

local capitals = { ["ß"] = "SS", ["ё"] = "Ё", ["œ"] = "Œ" }
for code = 160, 190 do
    if code ~= 183 then
        capitals["\195" .. string.char(code)] = "\195" .. string.char(code - 32)
    end
end
for code = 176, 191 do
    capitals["\208" .. string.char(code)] = "\208" .. string.char(code - 32)
end
for code = 128, 143 do
    capitals["\209" .. string.char(code)] = "\208" .. string.char(code + 32)
end

local small = {}
for letter, capital in pairs(capitals) do
    small[capital] = letter
end

function xiv.text(words, ...)
    local shown = xiv.words[words] or words
    if select("#", ...) == 0 then
        return shown
    end
    local values = { ... }
    return (string.gsub(shown, "%%(%d)(%.?)", function(index, stop)
        local value = tostring(values[tonumber(index)])
        return string.sub(value, -1) == "." and value or value .. stop
    end))
end

function xiv.sense(words, sense)
    return xiv.words[words .. "@" .. sense] or xiv.words[words] or words
end

function xiv.capitals(words)
    return (string.gsub(string.upper(words), "[\195\197\208\209][\128-\191]", capitals))
end

function xiv.fold(words)
    return (string.gsub(string.lower(words), "[\195\197\208\209][\128-\191]", small))
end
