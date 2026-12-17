local _, xiv = ...

local flytext = {}
xiv.FlyText = flytext

flytext.MAX = 48
flytext.SCREEN = 1080
flytext.FONTS = { "XIV Jupiter Figures", "XIV Jupiter", "XIV Cinzel" }
flytext.FALLBACK = xiv.MEDIA .. "Fonts\\Cinzel-Regular.ttf"
flytext.NAME_FONT = xiv.wordFont("AxisMedium.ttf")
flytext.BANG = xiv.MEDIA .. "Textures\\FlyTextBang"
flytext.NUMBER = 25
flytext.CRIT = 1.3
flytext.SIZES = { [100] = "Standard", [115] = "Large", [135] = "Maximum" }
flytext.WORD = 0.85
flytext.NAME = 18
flytext.ICON = 17
flytext.TYPES = xiv.MEDIA .. "Textures\\FlyTextTypes"
flytext.TYPE_ICON = 26
flytext.SPELL_COORDS = { xiv.ICON_CROP, 1 - xiv.ICON_CROP, xiv.ICON_CROP, 1 - xiv.ICON_CROP }
flytext.TYPE_COORDS = {
    physical = { 0, 80 / 256, 0, 80 / 128 },
    magical = { 128 / 256, 208 / 256, 0, 80 / 128 },
}
flytext.SEAM = 3
flytext.ROOM = 0.95
flytext.GAP = 2
flytext.BANG_SIZE = 64 / 52
flytext.BANG_X = 0.27
flytext.BANG_Y = 0.07
flytext.RISE = 70
flytext.LIFE = 1.95
flytext.FADE = 0.3
flytext.SHOVE = 20
flytext.RAISE = 6
flytext.SAMPLE_Y = 150
flytext.NAME_WINDOW = 1.2
flytext.SWING_WINDOW = 0.25
flytext.GRACE = 0.4
flytext.PHYSICAL = 1
flytext.PLATE = "nameplate"
flytext.SELF = "self"
flytext.SAMPLE = "sample"
flytext.GLOW = {
    { 0.05, 0, 0.45 }, { -0.05, 0, 0.45 }, { 0, 0.05, 0.45 }, { 0, -0.05, 0.45 },
    { 0.07, 0.07, 0.22 }, { -0.07, 0.07, 0.22 }, { 0.07, -0.07, 0.22 }, { -0.07, -0.07, 0.22 },
}
flytext.NAME_GLOWS = 4
flytext.NAME_GLOW = 0.6
flytext.NAME_COLOR = { 1, 0.93, 0.84 }
flytext.LOOKS = {
    dealt = { text = { 1, 1, 1 }, glow = { 1, 0.45, 0.1 }, strength = 1 },
    taken = { text = { 1, 1, 1 }, glow = { 0.9, 0.12, 0.1 }, strength = 1 },
    healed = { text = { 1, 1, 1 }, glow = { 0.3, 0.9, 0.25 }, strength = 1 },
    avoided = { text = { 0.9, 0.9, 0.92 }, glow = { 0.62, 0.62, 0.68 }, strength = 0.7 },
}
flytext.COLOR_KEYS = { dealt = "damageColorDealt", taken = "damageColorTaken", healed = "damageColorHealed" }
flytext.SELF_KINDS = { WOUND = "taken", HEAL = "healed" }
flytext.WORDS = {
    MISS = "Miss",
    DODGE = "Dodge",
    PARRY = "Parry",
    BLOCK = "Block",
    EVADE = "Evade",
    IMMUNE = "Invulnerable",
    DEFLECT = "Deflect",
    REFLECT = "Reflect",
    RESIST = "Resist",
    ABSORB = "Absorb",
}
flytext.SAMPLE_NAME = "Heavy Swing"
flytext.SAMPLE_ICON = "Interface\\Icons\\INV_Sword_04"
flytext.SAMPLES = {
    { "dealt", 1234, false, true, 1 },
    { "dealt", 2468, true, false, 4 },
    { "avoided", "MISS", false, false },
}
flytext.SELF_SAMPLES = {
    { "taken", 642, false, 32 },
    { "healed", 918, true },
}
flytext.PANEL = { pad = 16, zoom = 2, split = 14 }

local strings = rawget(_G, "C_StringUtil")
flytext.truncate = strings and strings.TruncateWhenZero or function(amount)
    return amount
end

flytext.slots = {}
flytext.head = 0
flytext.running = false
flytext.dealt = false
flytext.incoming = false
flytext.names = false
flytext.icons = "type"
flytext.scale = 1
flytext.crit = flytext.CRIT
flytext.mark = true
flytext.selfX = 0
flytext.selfY = 0
flytext.face = flytext.FALLBACK
flytext.castAt = nil
flytext.castName = nil
flytext.castIcon = nil
flytext.castPlate = nil
flytext.lost = {}
flytext.panel = nil
flytext.tints = {}
for kind, look in pairs(flytext.LOOKS) do
    flytext.tints[kind] = look.glow
end

local root = CreateFrame("Frame", "XIVForeverFlyText", UIParent)
root:SetAllPoints(UIParent)
root:SetFrameStrata("LOW")
root:EnableMouse(false)
flytext.root = root

local plates = CreateFrame("Frame")
flytext.plates = plates

local selves = CreateFrame("Frame")
flytext.selves = selves

function flytext.font()
    local lsm = xiv.sharedMedia()
    if lsm then
        for _, name in ipairs(flytext.FONTS) do
            local path = lsm:Fetch("font", name, true)
            if path and xiv.loadFont(path) then
                return path, name
            end
        end
    end
    return flytext.FALLBACK, nil
end

local function fit(s)
    local A = xiv.Appearance
    local u = flytext.scale
    local size = flytext.NAME * u
    local drawn = A.scaled(size)

    A.face(s.name, flytext.NAME_FONT, size, A.TEXT)
    for i, glow in ipairs(s.nameGlows) do
        local o = flytext.GLOW[i]
        A.face(glow, flytext.NAME_FONT, size, A.TEXT)
        glow:ClearAllPoints()
        glow:SetPoint("CENTER", s.name, "CENTER", o[1] * drawn, o[2] * drawn)
    end

    s.icon:ClearAllPoints()
    s.icon:SetPoint("RIGHT", s.frame, "CENTER", -flytext.SEAM * u, 0)
end

local function setSize(s, size)
    local A = xiv.Appearance
    local drawn = A.scaled(size)
    s.size = size
    A.face(s.number, flytext.face, size, A.NUMBER)
    for i, glow in ipairs(s.glows) do
        local o = flytext.GLOW[i]
        A.face(glow, flytext.face, size, A.NUMBER)
        glow:ClearAllPoints()
        glow:SetPoint("CENTER", s.number, "CENTER", o[1] * drawn, o[2] * drawn)
    end

    local bang = drawn * flytext.BANG_SIZE
    s.bang:SetSize(bang, bang)
    s.bang:ClearAllPoints()
    s.bang:SetPoint("CENTER", s.number, "RIGHT", flytext.BANG_X * drawn, flytext.BANG_Y * drawn)
end

local function newSlot(parent)
    local s = { live = false, born = 0, push = 0, shove = 0, room = 0, speed = 0, dir = 1, x = 0, y = 0, size = 0 }

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(1, 1)
    frame:Hide()
    s.frame = frame

    s.glows = {}
    for i = 1, #flytext.GLOW do
        s.glows[i] = frame:CreateFontString(nil, "ARTWORK")
    end
    s.number = frame:CreateFontString(nil, "OVERLAY")

    s.bangGlow = frame:CreateTexture(nil, "ARTWORK")
    s.bangGlow:SetTexture(flytext.BANG)
    s.bangGlow:SetTexCoord(0.5, 1, 0, 1)
    s.bang = frame:CreateTexture(nil, "OVERLAY")
    s.bang:SetTexture(flytext.BANG)
    s.bang:SetTexCoord(0, 0.5, 0, 1)
    s.bangGlow:SetAllPoints(s.bang)

    local label = CreateFrame("Frame", nil, frame)
    label:SetAllPoints(frame)
    s.label = label

    s.icon = label:CreateTexture(nil, "OVERLAY")
    s.nameGlows = {}
    for i = 1, flytext.NAME_GLOWS do
        s.nameGlows[i] = label:CreateFontString(nil, "ARTWORK")
    end
    s.name = label:CreateFontString(nil, "OVERLAY")

    fit(s)
    setSize(s, flytext.NUMBER)
    return s
end

for i = 1, flytext.MAX do
    flytext.slots[i] = newSlot(root)
end

local function readTints()
    local A = xiv.Appearance
    for kind, look in pairs(flytext.LOOKS) do
        local key = flytext.COLOR_KEYS[kind]
        local chosen = key and xiv.setting(key) or A.XIV
        if chosen == A.XIV then
            flytext.tints[kind] = look.glow
        else
            flytext.tints[kind] = { A.soften(A.color(chosen)) }
        end
    end
end

function flytext.sizeText(value)
    local name = flytext.SIZES[value]
    if name then
        return name .. " (" .. value .. "%)"
    end
    return value .. "%"
end

local function refit()
    readTints()
    for _, s in ipairs(flytext.slots) do
        s.size, s.kind = 0, nil
        fit(s)
    end
end

local function placeSelf()
    local unit = UIParent:GetHeight() / flytext.SCREEN
    flytext.selfX = xiv.setting("damageSelfX") * unit
    flytext.selfY = xiv.setting("damageSelfY") * unit
end

local function restyle()
    placeSelf()
    local face = flytext.font()
    local scale = UIParent:GetHeight() * xiv.setting("damageSize") / 100 / flytext.SCREEN
    if face == flytext.face and scale == flytext.scale then
        return
    end

    flytext.face, flytext.scale = face, scale
    for _, s in ipairs(flytext.slots) do
        s.size = 0
        fit(s)
    end
end

local function setLook(s, kind)
    local look = flytext.LOOKS[kind]
    local text, glow, name = look.text, flytext.tints[kind], flytext.NAME_COLOR
    s.kind = kind

    local glowAlpha = xiv.Appearance.glowAlpha
    s.number:SetTextColor(text[1], text[2], text[3])
    for i, g in ipairs(s.glows) do
        g:SetTextColor(glow[1], glow[2], glow[3], glowAlpha(flytext.GLOW[i][3] * look.strength))
    end

    s.bang:SetVertexColor(text[1], text[2], text[3])
    s.bangGlow:SetVertexColor(glow[1], glow[2], glow[3], look.strength)

    s.name:SetTextColor(name[1], name[2], name[3])
    for i, g in ipairs(s.nameGlows) do
        g:SetTextColor(glow[1], glow[2], glow[3], glowAlpha(flytext.GLOW[i][3] * look.strength * flytext.NAME_GLOW))
    end
end

local function stack(new)
    local reach, room = 0, new.room
    for k = 1, flytext.MAX - 1 do
        local s = flytext.slots[(flytext.head - 1 - k) % flytext.MAX + 1]
        if s.live and s.key == new.key then
            local at = s.speed * (new.born - s.born) + s.push
            local want = reach + (room + s.room) / 2
            if at < want then
                s.push = s.push + want - at
                at = want
            end
            reach, room = at, s.room
        end
    end
end

local function step(_, elapsed)
    local now = GetTime()
    local ease = math.min(1, elapsed * flytext.SHOVE)
    local any = false
    for _, s in ipairs(flytext.slots) do
        if s.live then
            local age = now - s.born
            if age >= flytext.LIFE then
                s.live = false
                s.frame:Hide()
            else
                any = true
                s.shove = s.shove + (s.push - s.shove) * ease
                s.frame:SetPoint("CENTER", s.anchor, s.point, s.x, s.y + s.dir * (s.speed * age + s.shove))
                if age > flytext.LIFE - flytext.FADE then
                    s.frame:SetAlpha((flytext.LIFE - age) / flytext.FADE)
                end
            end
        end
    end

    if not any then
        root:SetScript("OnUpdate", nil)
        flytext.running = false
    end
end

local function sizeFor(word, crit)
    local size = flytext.NUMBER * flytext.scale
    if word then
        return size * flytext.WORD
    end
    if crit then
        return size * flytext.crit
    end
    return size
end

local function spawn(key, kind, size)
    flytext.head = flytext.head % flytext.MAX + 1
    local s = flytext.slots[flytext.head]

    if s.size ~= size then
        setSize(s, size)
    end
    if s.kind ~= kind then
        setLook(s, kind)
    end

    s.key = key
    s.born = GetTime()
    s.push, s.shove = 0, 0
    s.room = size * flytext.ROOM + flytext.GAP * flytext.scale
    s.speed = flytext.RISE * flytext.scale
    s.live = true
    stack(s)

    s.frame:SetAlpha(1)
    s.frame:Show()
    if not flytext.running then
        root:SetScript("OnUpdate", step)
        flytext.running = true
    end
    return s
end

local function place(s, anchor, point, x, y, dir, unit)
    s.anchor, s.point, s.x, s.y, s.dir, s.unit = anchor, point, x, y, dir, unit
    s.frame:ClearAllPoints()
    s.frame:SetPoint("CENTER", anchor, point, x, y)
end

local function setText(s, text)
    s.number:SetText(text)
    for _, glow in ipairs(s.glows) do
        glow:SetText(text)
    end
end

local function showAmount(s, amount, crit)
    local mark = crit and flytext.mark
    setText(s, flytext.truncate(amount))
    s.bang:SetShown(mark)
    s.bangGlow:SetShown(mark)
end

local function showWord(s, word)
    setText(s, word)
    s.bang:Hide()
    s.bangGlow:Hide()
end

local function label(s, name, icon, coords, iconSize)
    s.number:ClearAllPoints()
    if not name and not icon then
        s.label:Hide()
        s.number:SetPoint("CENTER", s.frame, "CENTER", 0, 0)
        return
    end

    local u = flytext.scale
    local seam = flytext.SEAM * u
    local text = name or ""
    s.name:SetText(text)
    for _, glow in ipairs(s.nameGlows) do
        glow:SetText(text)
    end

    s.name:ClearAllPoints()
    if icon then
        s.icon:SetTexture(icon)
        s.icon:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
        s.icon:SetSize(iconSize * u, iconSize * u)
        s.icon:Show()
        s.name:SetPoint("RIGHT", s.icon, "LEFT", -seam, 0)
    else
        s.icon:Hide()
        s.name:SetPoint("RIGHT", s.frame, "CENTER", -seam, 0)
    end

    s.label:Show()
    s.number:SetPoint("LEFT", s.frame, "CENTER", seam, 0)
end

local function typeLabel(s, name, school)
    if xiv.isSecret(school) or school == 0 then
        label(s, name, nil)
        return
    end
    local coords = flytext.TYPE_COORDS[school == flytext.PHYSICAL and "physical" or "magical"]
    label(s, name, flytext.TYPES, coords, flytext.TYPE_ICON)
end

local function hitLabel(s, name, spellIcon, school)
    local mode = flytext.icons
    if mode == "type" then
        typeLabel(s, name, school)
    elseif mode == "spell" and spellIcon then
        label(s, name, spellIcon, flytext.SPELL_COORDS, flytext.ICON)
    else
        label(s, name, nil)
    end
end

local function pairCast(plate, school, now)
    local age = now - flytext.castAt
    if age > flytext.NAME_WINDOW then
        flytext.castAt = nil
        return nil, nil
    end
    if school == flytext.PHYSICAL and age > flytext.SWING_WINDOW then
        return nil, nil
    end
    if flytext.castPlate and flytext.castPlate ~= plate then
        return nil, nil
    end

    flytext.castAt = nil
    return flytext.castName, flytext.castIcon
end

local function onPlateCombat(unit, event, flags, amount, school)
    if string.find(unit, flytext.PLATE, 1, true) ~= 1 then
        return
    end
    local word = flytext.WORDS[event]
    if event ~= "WOUND" and not word then
        return
    end

    local now = GetTime()
    local raise = flytext.RAISE * flytext.scale
    local plate = C_NamePlate.GetNamePlateForUnit(unit)
    local anchor, point, x, y, key = plate, "TOP", 0, raise, plate
    if not plate then
        local spot = flytext.lost[unit]
        if not spot or now - spot.at > flytext.GRACE then
            return
        end
        anchor, key = spot.plate, spot.plate
        unit = nil
    elseif not UnitCanAttack("player", unit) then
        return
    end

    local name, icon = nil, nil
    if flytext.castAt then
        name, icon = pairCast(plate, school, now)
    end

    local crit = flags == "CRITICAL"
    local s = spawn(key, word and "avoided" or "dealt", sizeFor(word, crit))
    place(s, anchor, point, x, y, 1, unit)
    if word then
        showWord(s, word)
        label(s, name, nil)
        return
    end
    showAmount(s, amount, crit)
    hitLabel(s, name, icon, school)
end

local function onSelfCombat(event, flags, amount, school)
    local kind = flytext.SELF_KINDS[event]
    local word = flytext.WORDS[event]
    if not kind and not word then
        return
    end

    local crit = flags == "CRITICAL" or flags == "CRUSHING"
    local s = spawn(flytext.SELF, kind or "avoided", sizeFor(word, crit))
    place(s, root, "BOTTOM", flytext.selfX, flytext.selfY, -1, nil)
    if word then
        showWord(s, word)
        label(s, nil, nil)
        return
    end
    showAmount(s, amount, crit)
    if kind == "taken" and flytext.icons == "type" then
        typeLabel(s, nil, school)
        return
    end
    label(s, nil, nil)
end

local function lose(unit)
    local plate = C_NamePlate.GetNamePlateForUnit(unit)
    if not plate then
        return
    end
    local spot = flytext.lost[unit]
    if not spot then
        spot = {}
        flytext.lost[unit] = spot
    end
    spot.plate, spot.at = plate, GetTime()
    for _, s in ipairs(flytext.slots) do
        if s.live and s.unit == unit then
            s.unit = nil
        end
    end
end

local function reuse(unit)
    local spot = flytext.lost[unit]
    if not spot then
        return
    end
    flytext.lost[unit] = nil
    for _, s in ipairs(flytext.slots) do
        if s.live and s.anchor == spot.plate and not s.unit then
            s.live = false
            s.frame:Hide()
        end
    end
end

local function onCast(spellID)
    if xiv.isSecret(spellID) or not xiv.ask(C_Spell.IsSpellHarmful, spellID) then
        return
    end
    if xiv.ask(C_Spell.IsAutoRepeatSpell, spellID) or xiv.ask(C_Spell.IsAutoAttackSpell, spellID) then
        return
    end
    local name = xiv.ask(C_Spell.GetSpellName, spellID)
    if not name then
        return
    end

    flytext.castName = name
    flytext.castIcon = xiv.ask(C_Spell.GetSpellTexture, spellID)
    flytext.castPlate = xiv.ask(C_NamePlate.GetNamePlateForUnit, "target")
    flytext.castAt = GetTime()
end

local function listen()
    plates:UnregisterAllEvents()
    selves:UnregisterAllEvents()
    if flytext.dealt then
        plates:RegisterEvent("UNIT_COMBAT")
        plates:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
        plates:RegisterEvent("NAME_PLATE_UNIT_ADDED")
        if flytext.names then
            plates:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
        end
    end
    if flytext.incoming then
        selves:RegisterUnitEvent("UNIT_COMBAT", "player")
    end
end

function flytext.enable(dealt, incoming)
    flytext.dealt = dealt
    flytext.incoming = incoming
    flytext.names = xiv.setting("damageNames")
    flytext.icons = xiv.setting("damageIcon")
    flytext.crit = xiv.setting("damageCritSize") / 100
    flytext.mark = xiv.setting("damageCritMark")
    flytext.castAt = nil
    readTints()
    for _, s in ipairs(flytext.slots) do
        s.kind = nil
    end
    restyle()
    listen()
end

local function showValue(s, value, crit)
    local word = flytext.WORDS[value]
    if word then
        showWord(s, word)
    else
        showAmount(s, value, crit)
    end
end

local function sampleLabel(s, v)
    if flytext.WORDS[v[2]] then
        label(s, nil, nil)
        return
    end
    hitLabel(s, v[4] and flytext.names and flytext.SAMPLE_NAME or nil, flytext.SAMPLE_ICON, v[5])
end

local function selfLabel(s, v)
    if v[4] and flytext.icons == "type" then
        typeLabel(s, nil, v[4])
        return
    end
    label(s, nil, nil)
end

local function sample(key, v, anchor, point, x, y, dir)
    local s = spawn(key, v[1], sizeFor(flytext.WORDS[v[2]], v[3]))
    place(s, anchor, point, x, y, dir, nil)
    showValue(s, v[2], v[3])
    return s
end

function flytext.preview()
    for _, v in ipairs(flytext.SAMPLES) do
        sampleLabel(sample(flytext.SAMPLE, v, root, "CENTER", 0, flytext.SAMPLE_Y * flytext.scale, 1), v)
    end

    if not flytext.incoming then
        return
    end
    for _, v in ipairs(flytext.SELF_SAMPLES) do
        selfLabel(sample(flytext.SELF, v, root, "BOTTOM", flytext.selfX, flytext.selfY, -1), v)
    end
end

local function newPanel(stage)
    local panelRoot = CreateFrame("Frame", nil, stage)
    panelRoot:SetSize(1, 1)
    local panel = { root = panelRoot, slots = {} }
    for i = 1, #flytext.SAMPLES + #flytext.SELF_SAMPLES do
        panel.slots[i] = newSlot(panelRoot)
    end
    return panel
end

local function drawLine(s, v)
    s.size, s.kind = 0, nil
    fit(s)
    setSize(s, sizeFor(flytext.WORDS[v[2]], v[3]))
    setLook(s, v[1])
    showValue(s, v[2], v[3])
    s.frame:SetAlpha(1)
    s.frame:Show()
end

local function lineWidth(s)
    local seam = flytext.SEAM * flytext.scale
    local right = s.number:GetStringWidth()
    if s.bang:IsShown() then
        right = right + s.bang:GetWidth()
    end
    if not s.label:IsShown() then
        return right
    end
    local left = s.name:GetStringWidth()
    if s.icon:IsShown() then
        left = left + s.icon:GetWidth() + seam
    end
    return 2 * (math.max(left, right) + seam)
end

local function stackLine(panel, s, y)
    local height = s.size * flytext.ROOM + flytext.GAP * flytext.scale
    s.frame:ClearAllPoints()
    s.frame:SetPoint("CENTER", panel.root, "TOP", 0, -(y + height / 2))
    return y + height
end

function flytext.sample(stage)
    local panel = flytext.panel
    if not panel then
        panel = newPanel(stage)
        flytext.panel = panel
    end

    local slots, count = panel.slots, #flytext.SAMPLES
    local width, height = 0, 0
    for i, v in ipairs(flytext.SAMPLES) do
        local s = slots[i]
        drawLine(s, v)
        sampleLabel(s, v)
        width = math.max(width, lineWidth(s))
        height = stackLine(panel, s, height)
    end
    if flytext.incoming then
        height = height + flytext.PANEL.split * flytext.scale
    end
    for i, v in ipairs(flytext.SELF_SAMPLES) do
        local s = slots[count + i]
        drawLine(s, v)
        selfLabel(s, v)
        s.frame:SetShown(flytext.incoming)
        if flytext.incoming then
            width = math.max(width, lineWidth(s))
            height = stackLine(panel, s, height)
        end
    end

    local P = flytext.PANEL
    local unit = root:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit),
        (stage:GetHeight() - 2 * P.pad) / (height * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local k = zoom * unit
    panel.root:SetScale(k)
    panel.root:ClearAllPoints()
    panel.root:SetPoint("TOP", stage, "TOP", 0, -P.pad / k)
    return panel.root, zoom
end

plates:SetScript("OnEvent", function(_, event, a, b, c, d, e)
    if event == "UNIT_COMBAT" then
        onPlateCombat(a, b, c, d, e)
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        lose(a)
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        reuse(a)
    else
        onCast(c)
    end
end)

selves:SetScript("OnEvent", function(_, _, _, event, flags, amount, school)
    onSelfCombat(event, flags, amount, school)
end)

xiv.on("PLAYER_ENTERING_WORLD", restyle)
xiv.Appearance.watch(refit)
xiv.on("UI_SCALE_CHANGED", restyle)
xiv.on("DISPLAY_SIZE_CHANGED", restyle)
