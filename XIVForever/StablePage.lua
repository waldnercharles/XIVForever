local _, xiv = ...

local tr = xiv.text

local page = {}
xiv.StablePage = page

page.PANEL = { x = 34, y = 44, width = 364, height = 88, cap = 7 }
page.LEVEL = { x = 48, y = 62, size = 14.5 }
page.EXP = { x = 384, y = 62, size = 13 }
page.GAUGE = { x = 48, y = 74, width = 336, height = 10, cap = 4 }
page.WELLS = { x = 47, y = 92, size = 28, pitch = 32, off = 63 / 255, face = { x = 4, y = 4, width = 20, height = 19 } }
page.BLOCKS = { y = 83, width = 116, label = { x = 2, y = 11, size = 10, gap = 6 }, value = { x = 112, y = 11, size = 14 }, back = { y = 17, height = 12 },
    fill = { y = 18, height = 8, pad = 4, room = 108 }, word = { y = 33, size = 14 },
    loyalty = { x = 148, art = "loyalty", most = 6 }, mood = { x = 270, art = "mood", most = 3 } }
page.MOODS = { PET_HAPPINESS1, PET_HAPPINESS2, PET_HAPPINESS3 }
page.HEAD = { icon = 24, name = { x = 26, y = 13, size = 12 }, line = 20 }
page.SKILLS = { x = 24, y = 350, width = 222, icon = { x = 40, y = 378, size = 36 }, pitch = 50, room = 206, name = { y = 417, size = 12, gap = 6, lines = 2 } }
page.DIET = { x = 262, y = 350, width = 146, text = { x = 272, y = 380, width = 136, size = 12, leading = 4, lines = 4 } }
page.PICTURE = { x = 226, y = 136, width = 202, height = 208, ground = 180, tall = 168, zoom = { closest = 0.75, farthest = 1.4 },
    shadow = { width = 0.9, height = 0.22, alpha = 0.6, fade = 0.3 } }
page.RESET = { x = 396, y = 320, size = 24 }
page.EMPTY = { y = 240, size = 14 }
page.NAME = { x = 390, y = 24.3, size = 23, width = 250 }
page.WHITE = { 0.8, 0.8, 0.8 }
page.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
page.FAINT = { 160 / 255, 160 / 255, 160 / 255 }
page.MAXED = "-/-"

page.SHAPES = {
    [123040] = { -0.06, -0.11, 1.76, 1.54 },
    [123090] = { 0.31, -0.06, 1.96, 1.39 },
    [123137] = { 0.10, 0.59, 6.55, 2.62 },
    [123291] = { 0.37, -0.08, 1.00, 1.33 },
    [123324] = { -0.45, -0.15, 1.71, 5.11 },
    [123388] = { -0.11, -0.14, 2.04, 1.91 },
    [123410] = { -0.09, -0.14, 2.16, 1.92 },
    [123610] = { 0.03, 1.13, 3.20, 1.14 },
    [123682] = { -0.91, -0.14, 1.46, 1.84 },
    [123831] = { 0.48, 1.45, 5.99, 4.01 },
    [123839] = { 0.31, -0.07, 2.14, 1.39 },
    [124036] = { -0.74, -0.14, 1.45, 1.75 },
    [124263] = { -0.40, -0.34, 2.26, 1.54 },
    [124601] = { -0.01, -0.13, 1.84, 1.46 },
    [124781] = { -0.86, -0.16, 1.47, 1.79 },
    [124903] = { 0.43, -0.25, 2.02, 3.13 },
    [125378] = { 0.03, 0.48, 6.84, 2.62 },
    [125395] = { 0.05, 0.90, 6.67, 2.75 },
    [125420] = { -0.01, -0.06, 1.16, 0.78 },
    [125559] = { -0.98, -0.17, 3.50, 3.43 },
    [125649] = { -0.99, -0.19, 3.75, 3.39 },
    [125815] = { 0.21, -0.19, 1.50, 1.31 },
    [125837] = { -1.03, -0.32, 2.40, 2.18 },
    [126117] = { -0.04, -0.09, 3.51, 1.36 },
    [126124] = { 0.35, -0.19, 2.47, 3.50 },
    [126171] = { -0.78, -0.11, 1.33, 1.71 },
    [126452] = { -1.50, 0.23, 5.62, 3.86 },
    [126487] = { -0.29, -0.14, 1.78, 1.77 },
    [126530] = { -0.11, 1.24, 5.54, 4.69 },
}

page.skills = {}

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot
local face = nil
local art = nil
local scene = nil
local shown = nil
local fit = { distance = 1, width = 0, grow = 0 }

function page.newHead(parent, text, x, y, width)
    local H = page.HEAD
    W.put(W.stable(parent, "ARTWORK", "spark"), parent, x, y, H.icon, H.icon)
    local name = W.text(parent, "LEFT", H.name.size, page.FAINT)
    name:SetPoint("LEFT", parent, "TOPLEFT", x + H.name.x, -(y + H.name.y))
    name:SetWidth(width - H.name.x)
    name:SetText(text)
    W.layoutLine(W.line(parent, "BORDER"), parent, x, y + H.line, width, 1)
end

function page.squeeze(label, room)
    label:SetTextScale(1)
    label:SetTextScale(math.min(1, room / math.max(1, label:GetStringWidth())))
end

local function newWell(index, name)
    local L = page.WELLS
    local x = L.x + (index - 1) * L.pitch
    local well = { back = W.stable(art.frame, "BORDER", "well"), glyph = name and W.stable(art.frame, "ARTWORK", name) }
    W.put(well.back, art.frame, x, L.y, L.size, L.size)
    if name then
        W.put(well.glyph, art.frame, x, L.y, L.size, L.size)
    end
    return well
end

local function lightWell(well, on)
    local alpha = on and 1 or page.WELLS.off
    well.back:SetAlpha(alpha)
    well.glyph:SetAlpha(alpha)
end

local function newMood()
    local L, mood = page.WELLS, CreateFrame("Frame", nil, art.frame, "PetFrameHappinessTemplate")
    W.put(mood, art.frame, L.x + 2 * L.pitch + L.face.x, L.y + L.face.y, L.face.width, L.face.height)
    return mood
end

local function newBlock(look, text)
    local B, frame, word = page.BLOCKS, art.frame, xiv.capitals(text)
    local block = { look = look, label = W.text(frame, "LEFT", B.label.size, page.WHITE, xiv.labelFont("MiedingerMedium.ttf", word)),
        value = W.text(frame, "RIGHT", B.value.size, page.WHITE), word = W.text(frame, "RIGHT", B.word.size, page.CREAM),
        fill = W.stable(frame, "ARTWORK", look.art) }
    block.label:SetText(word)
    block.label:SetPoint("LEFT", frame, "TOPLEFT", look.x + B.label.x, -(B.y + B.label.y))
    block.value:SetPoint("RIGHT", frame, "TOPLEFT", look.x + B.value.x, -(B.y + B.value.y))
    block.word:SetPoint("RIGHT", frame, "TOPLEFT", look.x + B.value.x, -(B.y + B.word.y))
    W.put(W.stable(frame, "BORDER", "back"), frame, look.x, B.y + B.back.y, B.width, B.back.height)
    W.put(block.fill, frame, look.x, B.y + B.fill.y, B.width, B.fill.height)
    return block
end

local function paintBlock(block, level, word)
    local B, look = page.BLOCKS, block.look
    block.value:SetText(level .. "/" .. look.most)
    block.word:SetText(word)
    page.squeeze(block.word, B.value.x)
    page.squeeze(block.label, B.value.x - B.label.x - B.label.gap - block.value:GetStringWidth())

    local width = B.fill.pad + B.fill.room * math.min(1, level / look.most)
    block.fill:SetShown(level > 0)
    block.fill:SetWidth(width)
    W.cropStable(block.fill, look.art, width / B.width)
end

local function newPanel()
    local P, L, E, C = page.PANEL, page.LEVEL, page.EXP, G.COUNT
    local frame, X = art.frame, page.GAUGE
    W.layoutInset(W.figureNine(frame, "BACKGROUND", "panel", P.cap), frame, P.x, P.y, P.width, P.height, 1)
    art.level = W.text(frame, "LEFT", L.size, page.WHITE, xiv.labelFont("MiedingerMedium.ttf", xiv.capitals(LEVEL)))
    art.level:SetPoint("LEFT", frame, "TOPLEFT", L.x, -L.y)
    art.exp = xiv.GlowText.new(frame, W.FONT, E.size, C.rings, xiv.Appearance.NUMBER)
    art.exp.fs:SetPoint("RIGHT", frame, "TOPLEFT", E.x, -E.y)
    xiv.GlowText.paint(art.exp, C.palette)
    W.layoutSlices(W.stableSlices(frame, "BORDER", "trough", X.cap), frame, X.x, X.y, X.width, X.height, 1)
    art.fill = W.stableSlices(frame, "ARTWORK", "exp", X.cap)

    art.horn, art.house = newWell(1, "horn"), newWell(2, "house")
    newWell(3)
    art.mood = newMood()
    art.loyalty = newBlock(page.BLOCKS.loyalty, tr("Loyalty"))
    art.happiness = newBlock(page.BLOCKS.mood, tr("Mood"))
end

local function paintPanel(info, slot)
    local X, maxed = page.GAUGE, info.level >= GetMaxPlayerLevel()
    local share = maxed and 0 or math.min(1, info.experience / math.max(1, info.experienceNeeded))
    art.level:SetText(tr("%1: %2", xiv.capitals(LEVEL), info.level))
    xiv.GlowText.set(art.exp, maxed and page.MAXED or info.experience .. "/" .. info.experienceNeeded)
    W.showSlices(art.fill, share > 0)
    if share > 0 then
        W.layoutSlices(art.fill, art.frame, X.x, X.y, math.max(1, X.width * share), X.height, 1)
    end

    lightWell(art.horn, slot == 1)
    lightWell(art.house, slot > 1)
    art.mood.stabledPetID = slot
    art.mood:UpdateHappiness()
    paintBlock(art.loyalty, info.loyaltyLevel, info.loyaltyName)
    paintBlock(art.happiness, info.happinessLevel, page.MOODS[info.happinessLevel])
end

local function suits(new, old, level)
    local fits = new.level <= level
    if fits ~= (old.level <= level) then
        return fits
    elseif fits then
        return new.level > old.level
    end
    return new.level < old.level
end

function page.lessons(info)
    local found, byName = {}, {}
    for _, spell in ipairs(info.petAbilities) do
        local name = C_Spell.GetSpellName(spell)
        local rank = { spell = spell, name = name, level = C_Spell.GetSpellLevelLearned(spell) }
        if not byName[name] then
            found[#found + 1] = name
        end
        if not byName[name] or suits(rank, byName[name], info.level) then
            byName[name] = rank
        end
    end
    for index, name in ipairs(found) do
        found[index] = byName[name]
    end
    return found
end

local function newSkill()
    local K = page.SKILLS
    local button = CreateFrame("Button", nil, art.frame)
    button:SetSize(K.icon.size, K.icon.size)
    local skill = { button = button, icon = S.newRowIcon(button, button:CreateTexture(nil, "BORDER")), name = W.text(button, "CENTER", K.name.size, page.CREAM),
        spell = nil }
    skill.name:SetWordWrap(true)
    skill.name:SetJustifyV("TOP")
    skill.name:SetMaxLines(K.name.lines)
    button:SetScript("OnEnter", function()
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetSpellByID(skill.spell)
        GameTooltip:Show()
        xiv.SlotCursor.dockBeside(face, button, GameTooltip)
    end)
    button:SetScript("OnLeave", GameTooltip_Hide)
    return skill
end

local function widestWord(label, text)
    local most = 0
    label:SetTextScale(1)
    label:SetWidth(0)
    for word in string.gmatch(text, "%S+") do
        label:SetText(word)
        most = math.max(most, label:GetStringWidth())
    end
    return most
end

local function paintSkills(info)
    local K, lessons = page.SKILLS, page.lessons(info)
    local N, widest, widths = K.name, 0, {}
    for index, lesson in ipairs(lessons) do
        page.skills[index] = page.skills[index] or newSkill()
        widths[index] = widestWord(page.skills[index].name, lesson.name)
        widest = math.max(widest, widths[index])
    end

    local pitch = math.min(K.room / math.max(1, #lessons), math.max(K.pitch, widest + N.gap))
    local first = math.max(K.icon.x + K.icon.size / 2, K.x + pitch / 2)
    for index, skill in ipairs(page.skills) do
        local lesson = lessons[index]
        skill.button:SetShown(lesson ~= nil)
        if lesson then
            skill.spell = lesson.spell
            skill.button:ClearAllPoints()
            skill.button:SetPoint("TOP", art.frame, "TOPLEFT", first + (index - 1) * pitch, -K.icon.y)
            S.placeRowIcon(skill.icon, skill.button, 0, K.icon.size)
            S.paintRowIcon(skill.icon, C_Spell.GetSpellTexture(lesson.spell))

            local size = math.min(1, (pitch - N.gap) / math.max(1, widths[index]))
            skill.name:SetTextScale(size)
            skill.name:SetWidth((pitch - N.gap) / size + 1)
            skill.name:SetText(lesson.name)
            skill.name:ClearAllPoints()
            skill.name:SetPoint("TOP", skill.button, "TOP", 0, -(N.y - K.icon.y))
        end
    end
end

local function shapeOf(actor)
    local shape = page.SHAPES[actor:GetModelFileID()]
    if shape then
        return shape[1], shape[2], shape[3], shape[4]
    end
    local back, right, low, front, left, high = actor:GetActiveBoundingBox()
    return (back + front) / 2, low, high, math.max(front - back, left - right) / 2
end

local function placeShadow()
    local P, grow = page.PICTURE, fit.distance / scene:GetActiveCamera():GetInterpolatedZoomDistance()
    if grow == fit.grow then
        return
    end
    fit.grow = grow

    local L, shadow, width = P.shadow, scene.PetShadow, fit.width * grow
    shadow:SetSize(width, width * L.height)
    shadow:SetPoint("CENTER", scene, "CENTER", 0, -(P.ground - P.height / 2) * grow)
    shadow:SetAlpha(L.alpha * math.max(0, 1 - math.max(0, grow - 1) / L.fade))
end

local function fitPicture()
    local P, camera, actor = page.PICTURE, scene:GetActiveCamera(), scene:GetActorByTag("pet")
    actor:UpdateScale()
    local middle, low, high, reach = shapeOf(actor)
    local x, y, z = actor:GetPosition()
    local scale, yaw = actor:GetScale(), actor:GetYaw()

    local distance = camera:GetZoomDistance()
    camera:SetMinZoomDistance(distance * P.zoom.closest)
    camera:SetMaxZoomDistance(distance * P.zoom.farthest)
    camera:SetZoomDistance(distance)
    camera:SnapToTargetInterpolationZoom()

    local size = math.min(P.width / (2 * reach), P.tall / (high - low))
    local corner = math.sqrt(P.width * P.width + P.height * P.height) / 2
    scene:SetCameraFieldOfView(2 * math.atan(corner * scale / (size * distance)))
    camera:SetTarget((x + middle * math.cos(yaw)) * scale, (y + middle * math.sin(yaw)) * scale, (z + low + (P.ground - P.height / 2) / size) * scale)
    camera:SnapToTargetInterpolationTarget()

    fit.distance, fit.width, fit.grow = distance, 2 * reach * size * P.shadow.width, 0
    placeShadow()
end

local function dressPicture()
    local P = page.PICTURE
    local shadow = scene.PetShadow
    for _, region in ipairs({ scene:GetRegions() }) do
        if region ~= shadow then
            xiv.park(region, xiv.hiddenParent)
        end
    end
    xiv.park(scene.Inset, xiv.hiddenParent)
    xiv.park(scene.PetModelSceneShadow, xiv.hiddenParent)
    W.put(scene, face, P.x, P.y, P.width, P.height)
    shadow:ClearAllPoints()
    scene:HookScript("OnUpdate", placeShadow)
    scene:SetResetCallback(fitPicture)
    G.dressModelControls(scene, face, page.RESET, scene:GetFrameLevel() + 2)
end

local function paintPicture(info)
    if shown == info.petNumber then
        return
    end
    shown = info.petNumber
    scene:SetPet(info)

    local actor = scene:GetActorByTag("pet")
    actor:SetOnModelLoadedCallback(function()
        fitPicture()
        actor:Show()
    end)
    if actor:IsLoaded() then
        fitPicture()
        actor:Show()
    end
end

local function writeName(name)
    local N = page.NAME
    xiv.ClassBadge.letters(art.name, N.size, name)
    page.squeeze(art.name, N.width)
end

function page.paint(info, slot)
    art.frame:SetShown(info ~= nil)
    art.empty:SetShown(info == nil)
    scene:SetShown(info ~= nil)
    if not info then
        return
    end
    writeName(info.name)
    paintPanel(info, slot)
    paintSkills(info)
    paintPicture(info)

    local foods = C_StableInfo.GetStablePetFoodTypes(slot)
    art.diet:SetText(#foods > 0 and table.concat(foods, PET_FOOD_DELIMIT) or NONE)
end

function page.forget()
    shown = nil
end

function page.skillButtons()
    local buttons = {}
    for _, skill in ipairs(page.skills) do
        if skill.button:IsShown() then
            buttons[#buttons + 1] = skill.button
        end
    end
    return buttons
end

function page.dress(host, modelScene)
    local K, D, N, E = page.SKILLS, page.DIET, page.NAME, page.EMPTY
    face, scene = host, modelScene
    art = { frame = CreateFrame("Frame", nil, face) }
    art.frame:SetAllPoints(face)
    newPanel()
    page.newHead(art.frame, tr("Can Learn"), K.x, K.y, K.width)
    page.newHead(art.frame, tr("Diet"), D.x, D.y, D.width)
    art.diet = W.text(art.frame, "LEFT", D.text.size, page.CREAM)
    art.diet:SetPoint("TOPLEFT", art.frame, "TOPLEFT", D.text.x, -D.text.y)
    art.diet:SetWidth(D.text.width)
    art.diet:SetWordWrap(true)
    art.diet:SetSpacing(D.text.leading)
    art.diet:SetMaxLines(D.text.lines)
    art.name = W.text(art.frame, "RIGHT", N.size, xiv.ClassBadge.GOLD)
    art.name:SetPoint("RIGHT", art.frame, "TOPLEFT", N.x, -N.y)

    art.empty = W.text(face, "CENTER", E.size, page.FAINT)
    art.empty:SetPoint("CENTER", face, "TOPLEFT", page.PICTURE.x + page.PICTURE.width / 2, -E.y)
    art.empty:SetWidth(page.PICTURE.width)
    art.empty:SetWordWrap(true)
    art.empty:SetText(tr("You have no pets."))
    dressPicture()
end
