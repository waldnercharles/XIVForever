local _, xiv = ...

local tr = xiv.text

local pet = {}
xiv.CharacterPet = pet

pet.SOFT = { 160 / 255, 160 / 255, 160 / 255 }
pet.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
pet.MOOD = { x = 74, y = 116, width = 30 }
pet.LABEL = { x = 68, y = 452, size = 12 }
pet.COUNT = { x = 263, y = 452 }
pet.BAR = { x = 69, y = 464, width = 192, height = 8 }
pet.RIM = { x = 65, y = 464, width = 200, height = 12, cap = 8 }
pet.TRUST = { x = 165, y = 488, size = 12, width = 250 }

local W, G = xiv.Window, xiv.GameWindow
local bar = nil
local trust = nil

function pet.shown()
    return CharacterStatsPanePetScrollBox:IsShown()
end

local function newBar(face)
    local L, C, B, R = pet.LABEL, pet.COUNT, pet.BAR, pet.RIM
    local frame = CreateFrame("Frame", nil, face)
    frame:SetAllPoints(face)
    local word = tr("EXP")
    local label = W.text(frame, "LEFT", L.size, pet.SOFT, xiv.labelFont("MiedingerMedium.ttf", word))
    label:SetPoint("LEFT", frame, "TOPLEFT", L.x, -L.y)
    label:SetText(word)
    local count = G.newCount(frame)
    count.fs:SetPoint("RIGHT", frame, "TOPLEFT", C.x, -C.y)

    local fill = W.figure(frame, "ARTWORK", "tp")
    fill:SetPoint("TOPLEFT", frame, "TOPLEFT", B.x, -B.y)
    fill:SetHeight(B.height)
    W.layoutSlices(W.figureSlices(frame, "BORDER", "gauge", R.cap), frame, R.x, R.y, R.width, R.height, 1)
    return { frame = frame, count = count, fill = fill }
end

local function paintBar()
    local now, most = GetPetExperience()
    bar.frame:SetShown(most > 0)
    if most > 0 then
        xiv.GlowText.set(bar.count, now .. "/" .. most)
        bar.fill:SetShown(now > 0)
        bar.fill:SetWidth(math.max(1, pet.BAR.width * now / most))
    end
end

function pet.paint(shown)
    if not shown then
        bar.frame:Hide()
        trust:Hide()
        return
    end
    paintBar()
    local name, parts = UnitName("pet"), {}
    for _, part in ipairs({ UnitCreatureFamily("pet") or "", C_PetInfo.GetPetLoyalty() or "" }) do
        if part ~= "" and part ~= name then
            parts[#parts + 1] = part
        end
    end
    trust:SetText(table.concat(parts, "  "))
    trust:Show()
end

function pet.dress(face)
    local M, T = pet.MOOD, pet.TRUST
    bar = newBar(face)
    trust = W.text(face, "CENTER", T.size, pet.CREAM)
    trust:SetPoint("CENTER", face, "TOPLEFT", T.x, -T.y)
    trust:SetWidth(T.width)
    PetPaperDollFrameExpBar:SetAlpha(0)
    local mood, shape = PetPaperDollPetHappinessInfo, PetPaperDollPetHappinessInfo:GetHeight() / PetPaperDollPetHappinessInfo:GetWidth()
    mood:ClearAllPoints()
    mood:SetPoint("TOPLEFT", face, "TOPLEFT", M.x, -M.y)
    mood:SetSize(M.width, M.width * shape)
end
