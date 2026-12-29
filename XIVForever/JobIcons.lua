local _, xiv = ...

local tr = xiv.text

local jobIcons = {}
xiv.JobIcons = jobIcons

jobIcons.ATLAS = xiv.MEDIA .. "Textures\\Jobs"
jobIcons.CELL = 64 / 512
jobIcons.PER_ROW = 8
jobIcons.WOW = "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes"
jobIcons.RING = 44
jobIcons.ART_INSET = 7 / 64
jobIcons.ART_CROP = 0.08
jobIcons.BACKS = { TANK = 45, HEALER = 46, DAMAGER = 47 }
jobIcons.TINT = 48
jobIcons.CHOCOBO = 49
jobIcons.GLYPHS = { file = xiv.MEDIA .. "Textures\\Window\\Glyphs", size = 56, across = 9, sheet = 512 }

jobIcons.JOBS = {
    tr("Gladiator"), tr("Pugilist"), tr("Marauder"), tr("Lancer"), tr("Archer"), tr("Conjurer"), tr("Thaumaturge"),
    tr("Carpenter"), tr("Blacksmith"), tr("Armorer"), tr("Goldsmith"), tr("Leatherworker"), tr("Weaver"), tr("Alchemist"), tr("Culinarian"),
    tr("Miner"), tr("Botanist"), tr("Fisher"),
    xiv.sense("Paladin", "job"), tr("Monk"), tr("Warrior"), tr("Dragoon"), tr("Bard"), tr("White Mage"), tr("Black Mage"), tr("Arcanist"), tr("Summoner"),
    tr("Scholar"), xiv.sense("Rogue", "job"), tr("Ninja"), tr("Machinist"), tr("Dark Knight"), tr("Astrologian"), tr("Samurai"), tr("Red Mage"), tr("Blue Mage"),
    tr("Gunbreaker"), tr("Dancer"), tr("Reaper"), tr("Sage"), tr("Viper"), tr("Pictomancer"), tr("Beastmaster"),
}
jobIcons.CRAFTERS = { first = 8, last = 18 }

jobIcons.CLASSES = {
    { token = "WARRIOR", label = tr("Warrior"), job = 21, role = "TANK", playable = true },
    { token = "PALADIN", label = tr("Paladin"), job = 19, role = "TANK", playable = true },
    { token = "HUNTER", label = tr("Hunter"), job = 5, role = "DAMAGER", playable = true },
    { token = "ROGUE", label = tr("Rogue"), job = 29, role = "DAMAGER", playable = true },
    { token = "PRIEST", label = tr("Priest"), job = 24, role = "HEALER", playable = true },
    { token = "SHAMAN", label = tr("Shaman"), job = 40, role = "HEALER", playable = true },
    { token = "MAGE", label = tr("Mage"), job = 25, role = "DAMAGER", playable = true },
    { token = "WARLOCK", label = tr("Warlock"), job = 27, role = "DAMAGER", playable = true },
    { token = "DRUID", label = tr("Druid"), job = 6, role = "HEALER", playable = true },
    { token = "DEATHKNIGHT", label = tr("Death Knight"), job = 32, role = "TANK" },
    { token = "MONK", label = tr("Monk"), job = 20, role = "DAMAGER" },
    { token = "DEMONHUNTER", label = tr("Demon Hunter"), job = 30, role = "DAMAGER" },
    { token = "EVOKER", label = tr("Evoker"), job = 35, role = "DAMAGER" },
}

jobIcons.ICONS = {}
jobIcons.BY_CLASS = {}
jobIcons.CHOICES = {}

local function xivIcon(job)
    local index = job - 1
    local C = jobIcons.CELL
    local l = (index % jobIcons.PER_ROW) * C
    local t = math.floor(index / jobIcons.PER_ROW) * C
    return { file = jobIcons.ATLAS, coords = { l, l + C, t, t + C }, job = job }
end

local function addChoice(value, label, icon)
    jobIcons.ICONS[value] = icon
    jobIcons.CHOICES[#jobIcons.CHOICES + 1] = { value = value, label = label, icon = icon }
end

local function cropped(t)
    local x = (t[2] - t[1]) * jobIcons.ART_CROP
    local y = (t[4] - t[3]) * jobIcons.ART_CROP
    return { t[1] + x, t[2] - x, t[3] + y, t[4] - y }
end

local function addJob(job)
    addChoice("xiv" .. job, jobIcons.JOBS[job], xivIcon(job))
end

for job = 1, jobIcons.CRAFTERS.first - 1 do
    addJob(job)
end
for job = jobIcons.CRAFTERS.last + 1, #jobIcons.JOBS do
    addJob(job)
end
for job = jobIcons.CRAFTERS.first, jobIcons.CRAFTERS.last do
    addJob(job)
end
local ring = xivIcon(jobIcons.RING)
jobIcons.RING_ICON = ring
jobIcons.CHOCOBO_ICON = xivIcon(jobIcons.CHOCOBO)
for _, class in ipairs(jobIcons.CLASSES) do
    local coords = CLASS_ICON_TCOORDS[class.token]
    assert(coords, class.token)
    addChoice(class.token, tr("%1 (WoW)", class.label), { file = jobIcons.WOW, coords = coords })
    class.key = "classIcon" .. class.token
    class.xiv = "xiv" .. class.job
    xiv.DEFAULTS[class.key] = class.xiv
    jobIcons.BY_CLASS[class.token] = class
end
for _, class in ipairs(jobIcons.CLASSES) do
    addChoice("framed" .. class.token, tr("%1 (WoW framed)", class.label), { file = ring.file, coords = ring.coords,
        art = { file = jobIcons.WOW, coords = cropped(CLASS_ICON_TCOORDS[class.token]) } })
end

function jobIcons.of(class)
    local entry = jobIcons.BY_CLASS[class]
    if not entry then
        return nil
    end
    local style = xiv.setting("classIcons")
    if style == "wow" then
        return jobIcons.ICONS[class]
    end
    if style == "framed" then
        return jobIcons.ICONS["framed" .. class]
    end
    if style == "custom" then
        return jobIcons.ICONS[xiv.setting(entry.key)] or jobIcons.ICONS[entry.xiv]
    end
    return jobIcons.ICONS[entry.xiv]
end

function jobIcons.glyph(icon)
    if not icon.job then
        return icon
    end
    local G, index = jobIcons.GLYPHS, icon.job - 1
    local x, y = index % G.across * G.size, math.floor(index / G.across) * G.size
    return { file = G.file, coords = { x / G.sheet, (x + G.size) / G.sheet, y / G.sheet, (y + G.size) / G.sheet } }
end

local function insetCoords(cell)
    local t = xivIcon(cell).coords
    local inset = jobIcons.CELL * jobIcons.ART_INSET
    return { t[1] + inset, t[2] - inset, t[3] + inset, t[4] - inset }
end

local BACK_COORDS = { [jobIcons.TINT] = insetCoords(jobIcons.TINT) }
for _, cell in pairs(jobIcons.BACKS) do
    BACK_COORDS[cell] = insetCoords(cell)
end

local function loadModel(model)
    model:SetUnit(model.unit, false)
    model:SetPortraitZoom(1)
end

local function newModel(parent, slot, layer)
    local model = CreateFrame("PlayerModel", nil, parent)
    model:SetScript("OnShow", loadModel)
    model:SetFrameLevel(parent:GetFrameLevel() + 1)
    model:SetAllPoints(slot.art)
    model:Hide()
    model.back = model:CreateTexture(nil, "BACKGROUND")
    model.back:SetAllPoints(model)
    local cover = CreateFrame("Frame", nil, model)
    cover:SetFrameLevel(model:GetFrameLevel() + 1)
    cover:SetAllPoints(slot)
    local frame = cover:CreateTexture(nil, layer)
    frame:SetAllPoints(cover)
    frame:SetTexture(ring.file)
    frame:SetTexCoord(ring.coords[1], ring.coords[2], ring.coords[3], ring.coords[4])
    return model
end

function jobIcons.new(parent, layer, size, models)
    local slot = parent:CreateTexture(nil, layer, nil, 1)
    slot:SetSize(size, size)
    local art = parent:CreateTexture(nil, layer, nil, 0)
    local inset = size * jobIcons.ART_INSET
    art:SetPoint("TOPLEFT", slot, "TOPLEFT", inset, -inset)
    art:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", -inset, inset)
    art:Hide()
    slot.art = art
    slot.drawn = "icon"
    if models then
        slot.model = newModel(parent, slot, layer)
    end
    return slot
end

local function paintIcon(slot, icon)
    slot:SetTexture(icon.file)
    local t = icon.coords
    slot:SetTexCoord(t[1], t[2], t[3], t[4])
end

local function roleOf(unit, class)
    local role = xiv.ask(UnitGroupRolesAssigned, unit)
    if role and role ~= "NONE" then
        return role
    end
    if xiv.ask(UnitIsUnit, unit, "player") then
        return xiv.role()
    end
    return jobIcons.BY_CLASS[class].role
end

local function paintCell(back, cell, r, g, b)
    local t = BACK_COORDS[cell]
    back:SetTexture(jobIcons.ATLAS)
    back:SetTexCoord(t[1], t[2], t[3], t[4])
    back:SetVertexColor(r, g, b)
end

local function paintBack(back, unit, class)
    local style = xiv.setting("portraitBack")
    if style == "black" then
        back:SetColorTexture(0, 0, 0)
        return
    end
    if style == "class" then
        local color = RAID_CLASS_COLORS[class]
        paintCell(back, jobIcons.TINT, color.r, color.g, color.b)
        return
    end
    paintCell(back, jobIcons.BACKS[roleOf(unit, class)], 1, 1, 1)
end

local function paintPortrait(slot, unit, class, picture)
    if not xiv.ask(UnitIsVisible, unit) then
        return false
    end
    if picture == "model" then
        assert(slot.model)
        paintBack(slot.model.back, unit, class)
        slot.model.unit = unit
        if slot.model:IsVisible() then
            loadModel(slot.model)
        end
        slot.drawn = "model"
        return true
    end
    paintIcon(slot, ring)
    SetPortraitTexture(slot.art, unit, true)
    slot.art:SetTexCoord(0, 1, 0, 1)
    slot.drawn = "art"
    return true
end

function jobIcons.paint(slot, icon, unit, class, picture)
    if unit and picture ~= "icon" and paintPortrait(slot, unit, class, picture) then
        return
    end
    paintIcon(slot, icon)
    local art = icon.art
    slot.drawn = art and "art" or "icon"
    if art then
        local a = art.coords
        slot.art:SetTexture(art.file)
        slot.art:SetTexCoord(a[1], a[2], a[3], a[4])
    end
end

function jobIcons.show(slot, shown)
    local drawn = slot.drawn
    slot:SetShown(shown and drawn ~= "model")
    slot.art:SetShown(shown and drawn == "art")
    if slot.model then
        slot.model:SetShown(shown and drawn == "model")
    end
end

function jobIcons.desaturate(slot, dim)
    slot:SetDesaturated(dim)
    slot.art:SetDesaturated(dim)
    if slot.model then
        slot.model:SetDesaturation(dim and 1 or 0)
    end
end
