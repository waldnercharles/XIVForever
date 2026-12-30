local _, xiv = ...

local tr = xiv.text

local gear = {}
xiv.CharacterGear = gear

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

gear.CREAM = rgb(238, 225, 197)
gear.SOFT = rgb(160, 160, 160)
gear.GOLD = rgb(216, 187, 125)
gear.TEAL = rgb(69, 178, 174)
gear.HEADER = { x = 1, y = 44, width = 330, height = 56, cap = 7 }
gear.LEVEL = { x = 60, y = 57.5, size = 12 }
gear.BADGE = { x = 55, y = 60, size = 34, cap = 8 }
gear.CLASS = { x = 58, y = 65, size = 28 }
gear.NAME = { x = 89, y = 83, size = 23, width = 178 }
gear.PICTURE = { x = 65, y = 109, width = 200, height = 328, cap = 14, inset = { x = 4, y = 3, height = 8 }, level = 60 }
gear.SHADES = { { 0, 0.17 }, { 0.36, 0.2 }, { 0.68, 0.26 }, { 1, 0.36 } }
gear.ZOOM = { player = 0.7, pet = 1.2 }
gear.BROAD = { Tauren = 0.84 }
gear.STAR = { x = 5, size = 24 }
gear.RESET = { x = 242, y = 409, size = 24 }
gear.ITEM_LEVEL = { x = 257, y = 122, size = 14.5, digits = "%04d" }
gear.SCORE = { x = 257, y = 143, size = 14.5, width = 80, icon = 18, digits = "%04d" }
gear.SCORE_HELP = tr("The item level at which gear made for your talents would carry these stats. Procs, set bonuses and enchants don't count.")
gear.CELL = 44
gear.LEFT = 12
gear.RIGHT = 274
gear.TOP = 108
gear.HAND = 47
gear.PITCH = 47
gear.BELOW = { y = 441, x = 143, gap = 3 }
gear.PIECE = { x = 4, y = 3, size = 32 }
gear.DULL = { shade = 0.42, alpha = 0.75, crop = 0.12 }
gear.WEAR = { width = 8, height = 48, top = 4, room = 40, out = 1, low = 0.2 }
gear.SLOTS = {
    { "Head", "head" }, { "Neck", "neck" }, { "Shoulder" }, { "Back" }, { "Chest", "chest" }, { "Shirt" }, { "Tabard" }, { "Wrist", "wrist" },
    { "Hands", "hands" }, { "Waist", "waist" }, { "Legs", "legs" }, { "Feet", "feet" }, { "Finger0", "ring" }, { "Finger1", "ring" },
    { "Trinket0", "ears" }, { "Trinket1", "ears" },
}
gear.COLUMN = 8
gear.HIDDEN = { "BorderFrame" }

gear.slots = {}

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot
local face, cover = nil, nil
local badge = nil
local view = nil

local function hideAmmoArt()
    for _, child in ipairs({ CharacterAmmoSlot:GetChildren() }) do
        if child:GetObjectType() == "Frame" then
            child:SetAlpha(0)
        end
    end
    for _, region in ipairs({ CharacterAmmoSlot:GetRegions() }) do
        if region:GetDrawLayer() == "BACKGROUND" then
            region:SetAlpha(0)
        end
    end
end

local function newWear(button, side)
    local wear = { back = W.figure(button, "BACKGROUND", "back", 1), trough = W.figure(button, "BACKGROUND", "trough", 2),
        fill = W.figure(button, "BACKGROUND", "whole", 3), side = side }
    local E = gear.WEAR
    local x = side == "RIGHT" and S.ICON + S.ICON_X or -S.ICON_X - E.width
    for _, part in ipairs({ wear.back, wear.trough }) do
        W.put(part, button, x, -S.ICON_Y - E.out, E.width, E.height)
    end
    wear.fill:SetPoint("BOTTOMLEFT", wear.back, "BOTTOMLEFT", 0, E.height - E.top - E.room)
    wear.fill:SetWidth(E.width)
    return wear
end

local function paintWear(wear, id)
    local E, now, most = gear.WEAR, GetInventoryItemDurability(id)
    local shown = most ~= nil and most > 0
    wear.back:SetShown(shown)
    wear.trough:SetShown(shown)
    wear.fill:SetShown(shown and now > 0)
    if shown then
        local part = now / most
        W.setFigure(wear.fill, part <= E.low and "worn" or "whole")
        wear.fill:SetHeight(math.max(1, E.room * part))
    end
end

local function newPiece(button, name)
    local P, D = gear.PIECE, gear.DULL
    if name then
        local piece = W.figure(button, "BORDER", name)
        W.put(piece, button, P.x, P.y, P.size, P.size)
        return piece
    end
    local piece = button:CreateTexture(nil, "BORDER")
    W.put(piece, button, P.x, P.y, P.size, P.size)
    piece:SetTexture(button.backgroundTextureName)
    piece:SetTexCoord(D.crop, 1 - D.crop, D.crop, 1 - D.crop)
    piece:SetDesaturated(true)
    piece:SetVertexColor(D.shade, D.shade, D.shade)
    piece:SetAlpha(D.alpha)
    return piece
end

local function paintSlot(button)
    local slot = gear.slots[button]
    if not slot then
        return
    end
    local id = button:GetID()
    local held = GetInventoryItemTexture("player", id) ~= nil
    if held then
        S.paintLoose(button, GetInventoryItemQuality("player", id), GetInventoryItemCount("player", id))
    else
        S.paintEmpty(button)
    end
    slot.piece:SetShown(not held)
    paintWear(slot.wear, id)
end

local function dockTip(button)
    if gear.slots[button] and GameTooltip:IsOwned(button) and not EquipmentFlyoutFrame:IsShown() then
        xiv.SlotCursor.dockBeside(G.skins[CharacterFrame].face, button, GameTooltip)
    end
end

local function dressSlot(name, piece, x, y, side)
    local button = _G["Character" .. name .. "Slot"]
    S.dress(button, face)
    S.place(button, face, x, y)
    for _, key in ipairs(gear.HIDDEN) do
        if button[key] then
            button[key]:SetAlpha(0)
        end
    end
    gear.slots[button] = { piece = newPiece(button, piece), wear = newWear(button, side) }
    button:HookScript("OnEnter", dockTip)
    return button
end

local function dressSlots()
    for index, slot in ipairs(gear.SLOTS) do
        local right = index > gear.COLUMN
        local y = gear.TOP + (index - 1) % gear.COLUMN * gear.PITCH
        dressSlot(slot[1], slot[2], right and gear.RIGHT or gear.LEFT, y, right and "RIGHT" or "LEFT")
    end
    hideAmmoArt()
    dressSlot("MainHand", "mainHand", gear.LEFT, gear.HAND, "LEFT")
    dressSlot("SecondaryHand", "offHand", gear.RIGHT, gear.HAND, "RIGHT")
    dressSlot("Ranged", nil, gear.BELOW.x, gear.BELOW.y, "LEFT")
    dressSlot("Ammo", nil, gear.BELOW.x, gear.BELOW.y, "RIGHT")
end

local function placeBelow()
    local B, both = gear.BELOW, CharacterAmmoSlot:IsShown()
    local shift = both and (gear.CELL + B.gap) / 2 or 0
    S.place(CharacterRangedSlot, face, B.x - shift, B.y)
    S.place(CharacterAmmoSlot, face, B.x + shift, B.y)
end

local function newShade()
    local P, stops = gear.PICTURE, gear.SHADES
    local width, room = P.width - 2 * P.inset.x, P.height - P.inset.height
    for index = 1, #stops - 1 do
        local top, bottom = stops[index], stops[index + 1]
        local band = face:CreateTexture(nil, "BACKGROUND")
        band:SetColorTexture(1, 1, 1)
        W.put(band, face, P.x + P.inset.x, P.y + P.inset.y + room * top[1], width, room * (bottom[1] - top[1]))
        band:SetGradient("VERTICAL", CreateColor(bottom[2], bottom[2], bottom[2], 1), CreateColor(top[2], top[2], top[2], 1))
    end
end

local function dressControls()
    local R, controls = gear.RESET, CharacterModelScene.ControlFrame
    local button = controls.resetButton
    for _, key in ipairs({ "zoomInButton", "zoomOutButton", "rotateLeftButton", "rotateRightButton" }) do
        controls[key]:SetAlpha(0)
        controls[key]:EnableMouse(false)
    end
    controls:SetFrameLevel(cover:GetFrameLevel() + 1)
    controls:EnableMouse(false)
    button.Icon:SetAlpha(0)
    G.quiet(button)
    button:SetHitRectInsets(0, 0, 0, 0)
    G.lightRound(button, W.figure(button, "ARTWORK", "reset"))

    local function place()
        controls:SetAlpha(1)
        W.put(controls, face, R.x, R.y, R.size, R.size)
        button:ClearAllPoints()
        button:SetAllPoints(controls)
    end
    controls:HookScript("OnShow", place)
    controls:HookScript("OnLeave", place)
    place()
end

local function dressScore()
    local P = gear.SCORE
    local plate = CreateFrame("Frame", nil, cover)
    plate:SetSize(P.width, P.icon)
    plate:SetPoint("RIGHT", cover, "TOPLEFT", P.x, -P.y)
    plate.text = W.text(plate, "RIGHT", P.size, gear.CREAM, xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf")
    plate.text:SetPoint("RIGHT")
    plate.icon = S.newRowIcon(plate, plate:CreateTexture(nil, "BORDER"))
    plate:EnableMouse(true)
    plate:SetScript("OnEnter", function()
        GameTooltip:SetOwner(plate, "ANCHOR_RIGHT")
        GameTooltip:SetText(string.format(tr("Gear score: %s"), plate.tree))
        GameTooltip:AddLine(gear.SCORE_HELP, nil, nil, nil, true)
        GameTooltip:Show()
    end)
    plate:SetScript("OnLeave", GameTooltip_Hide)
    cover.score = plate
end

local function dressPicture()
    local P, scene = gear.PICTURE, CharacterModelScene
    for _, region in ipairs({ scene:GetRegions() }) do
        xiv.park(region, xiv.hiddenParent)
    end
    newShade()
    scene:ClearAllPoints()
    scene:SetPoint("TOPLEFT", face, "TOPLEFT", P.x + P.inset.x, -(P.y + P.inset.y))
    scene:SetSize(P.width - 2 * P.inset.x, P.height - P.inset.height)
    view = math.tan(scene:GetCameraFieldOfView() / 2)

    cover = CreateFrame("Frame", nil, face)
    cover:SetAllPoints(face)
    cover:SetFrameLevel(scene:GetFrameLevel() + gear.PICTURE.level)
    W.layoutInset(W.figureNine(cover, "BORDER", "picture", P.cap), cover, P.x, P.y, P.width, P.height, 1)

    cover.level = W.text(cover, "RIGHT", gear.ITEM_LEVEL.size, gear.TEAL, xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf")
    cover.level:SetPoint("RIGHT", cover, "TOPLEFT", gear.ITEM_LEVEL.x, -gear.ITEM_LEVEL.y)
    cover.star = W.figure(cover, "ARTWORK", "star")
    cover.star:SetSize(gear.STAR.size, gear.STAR.size)
    cover.star:SetPoint("RIGHT", cover.level, "LEFT", gear.STAR.x, 0)
    dressScore()
    dressControls()
end

local function dressHeader()
    local H, B, C, N = gear.HEADER, gear.BADGE, gear.CLASS, gear.NAME
    W.layoutInset(W.figureNine(face, "BACKGROUND", "panel", H.cap), face, H.x, H.y, H.width, H.height, 1)
    W.layoutInset(W.figureNine(face, "BORDER", "badge", B.cap), face, B.x, B.y, B.size, B.size, 1)
    badge = { icon = xiv.JobIcons.new(face, "ARTWORK", C.size), level = W.text(face, "LEFT", gear.LEVEL.size, gear.CREAM),
        name = W.text(face, "LEFT", N.size, gear.GOLD) }
    badge.icon:SetPoint("TOPLEFT", face, "TOPLEFT", C.x, -C.y)
    badge.level:SetPoint("LEFT", face, "TOPLEFT", gear.LEVEL.x, -gear.LEVEL.y)
    badge.name:SetPoint("LEFT", face, "TOPLEFT", N.x, -N.y)
end

local function zoom(unit)
    local _, race = UnitRace("player")
    local wide = unit == "player" and gear.BROAD[race] or gear.ZOOM[unit]
    CharacterModelScene:SetCameraFieldOfView(2 * math.atan(view * wide))
end

local function writeLevel(level)
    local text = xiv.capitals(string.format(UNIT_LEVEL_TEMPLATE, level))
    W.font(badge.level, gear.LEVEL.size, xiv.labelFont("MiedingerMedium.ttf", text))
    badge.level:SetText(text)
end

local function writeName(name)
    local N = gear.NAME
    W.font(badge.name, N.size, xiv.labelFont("Cinzel-Regular.ttf", name))
    badge.name:SetText(name)
    badge.name:SetTextScale(1)
    badge.name:SetTextScale(math.min(1, N.width / badge.name:GetStringWidth()))
end

local function paintScore(shown)
    local value = shown and xiv.setting("characterScore") and xiv.GearScore.worn()
    cover.score:SetShown(value and true or false)
    if value then
        local tree = C_SpellBook.GetSpellBookSkillLineInfo(C_SpellBook.GetSkillLineIndexByID(xiv.talentLine()))
        cover.score.tree = tree.name
        cover.score.text:SetFormattedText(gear.SCORE.digits, math.floor(value))
        S.placeRowIcon(cover.score.icon, cover.score, -1, gear.SCORE.icon)
        S.paintRowIcon(cover.score.icon, tree.iconID)
    end
end

function gear.paint()
    local name, class = UnitClass("player")
    local J, tame = xiv.JobIcons, xiv.CharacterPet.shown()
    zoom(tame and "pet" or "player")
    writeLevel(UnitLevel(tame and "pet" or "player"))
    writeName(tame and UnitName("pet") or name)
    xiv.CharacterPet.paint(tame)
    cover.level:SetShown(not tame)
    cover.star:SetShown(not tame)
    J.paint(badge.icon, J.glyph(J.of(class)), nil, class, "icon")
    J.show(badge.icon, true)
    local _, worn = GetAverageItemLevel()
    cover.level:SetFormattedText(gear.ITEM_LEVEL.digits, math.floor(worn))
    paintScore(not tame)
end

function gear.arrange()
    placeBelow()
    gear.paint()
end

function gear.face()
    return face
end

function gear.dress(host)
    face = CreateFrame("Frame", nil, PaperDollFrame)
    face:SetAllPoints(host)
    for _, part in ipairs({ PaperDollFrame.TopBackgroundStripHost, PaperDollLevelInfo, PaperDollPetLevelInfo }) do
        part:SetAlpha(0)
    end
    dressHeader()
    dressPicture()
    dressSlots()
    xiv.CharacterPet.dress(face)
    hooksecurefunc("PaperDollItemSlotButton_Update", paintSlot)
    hooksecurefunc("PaperDollItemSlotButton_OnEnter", dockTip)
    hooksecurefunc("PaperDollFrame_ShowSidebar", gear.paint)
    hooksecurefunc("PaperDollFrame_SetPetLevel", gear.paint)
end
