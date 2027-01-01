local _, xiv = ...

local craftIcons = {}
xiv.CraftIcons = craftIcons

craftIcons.JOBS = { [164] = 9, [165] = 12, [171] = 14, [182] = 17, [185] = 15, [186] = 16, [197] = 13, [356] = 18 }
craftIcons.OWN = { [129] = "seal", [202] = "cog", [333] = "rune", [393] = "pelt" }
craftIcons.CROP = { 0.06, 0.94, 0.06, 0.94 }

craftIcons.icons = {}

local W = xiv.Window

for line, job in pairs(craftIcons.JOBS) do
    craftIcons.icons[line] = xiv.JobIcons.glyph({ job = job })
end
for line, name in pairs(craftIcons.OWN) do
    craftIcons.icons[line] = { file = W.TEXTURES .. "Craft", coords = W.craftCoords(name) }
end

function craftIcons.of(line, texture)
    return craftIcons.icons[line] or { file = texture, coords = craftIcons.CROP }
end

function craftIcons.named(name)
    for line in pairs(craftIcons.icons) do
        if C_TradeSkillUI.GetTradeSkillDisplayName(line) == name then
            return line
        end
    end
    return nil
end
