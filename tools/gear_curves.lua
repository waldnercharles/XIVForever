local dir = arg[1]
local xiv = {
    DEFAULTS = {},
    text = function(text)
        return text
    end,
    Background = { breathe = function() end },
}

function UnitClass()
    return "Warrior", "WARRIOR"
end

function CopyTable(from)
    local to = {}
    for key, value in pairs(from) do
        to[key] = value
    end
    return to
end

for _, name in ipairs({ "GearItems.lua", "GearWeights.lua", "GearChoice.lua", "GearCurve.lua" }) do
    assert(loadfile(dir .. "/" .. name))("XIVForever", xiv)
end

local function written(class, stats)
    local marks = xiv.GearCurve.of(class, stats)
    for index, mark in ipairs(marks) do
        marks[index] = string.format("%.5g", mark)
    end
    return "{ " .. table.concat(marks, ", ") .. " }"
end

local order = {}
for class in pairs(xiv.GEAR_BUILDS) do
    order[#order + 1] = class
end
table.sort(order)

local out = { "local _, xiv = ...", "", "xiv.GEAR_CURVES = {" }
for _, class in ipairs(order) do
    out[#out + 1] = "    " .. class .. " = {"
    for _, build in ipairs(xiv.GEAR_BUILDS[class]) do
        out[#out + 1] = "        " .. build.key .. " = {"
        out[#out + 1] = "            full = " .. written(class, build.stats) .. ","
        out[#out + 1] = "            early = " .. written(class, xiv.GearChoice.early(class, build)) .. ","
        out[#out + 1] = "        },"
    end
    out[#out + 1] = "    },"
end
out[#out + 1] = "}"

local file = assert(io.open(dir .. "/GearCurves.lua", "wb"))
file:write(table.concat(out, "\n"), "\n")
file:close()
