local _, xiv = ...

local tr = xiv.text

local tile = {}
xiv.SpellTile = tile

tile.SIZE = { width = 226, height = 52 }
tile.BACK = { x = -2, y = -2, width = 230, height = 56, cap = 10 }
tile.ICON = { x = 5, y = 5 }
tile.TEXT = { x = 57, width = 164, size = 14, spacing = 2 }
tile.ARROW = { x = 207, y = 14, width = 13, height = 24 }
tile.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
tile.DIM = 0.45
tile.READY = "ffd8bb7d"
tile.MANA = 0
tile.HIDDEN = { "Arrow", "Border", "BorderShadow", "BorderSheen", "IconHighlight", "TrainableShadow", "TrainableBackplate",
    "ActionBarHighlight" }

local W, S = xiv.Window, xiv.ItemSlot
local arts = {}
local costs = {}
local lessons = {}

local function costOf(spell)
    local labels = xiv.ParameterBar.LABELS
    for _, entry in ipairs(C_Spell.GetSpellPowerCost(spell) or {}) do
        if xiv.isSecret(entry.cost) or xiv.isSecret(entry.type) then
            return costs[spell]
        end
        if entry.cost > 0 then
            costs[spell] = string.format("%s: %d", entry.type == tile.MANA and labels.mp or labels.tp, entry.cost)
            return costs[spell]
        end
    end
    return nil
end

local function toLearn(row)
    local level = C_SpellBook.GetSpellBookItemLevelLearned(row.slotIndex, row.spellBank)
    if level and level > UnitLevel("player") then
        return string.format(tr("Lv. %d"), level)
    end
    local text = row.RequiredLevel:GetText()
    if row.isTrainable then
        return WrapTextInColorCode(text, tile.READY)
    end
    return text
end

function tile.detail(row)
    local parts, info = {}, row.spellBookItemInfo
    local rank = row.SubName:GetText()
    if rank and rank ~= "" then
        parts[1] = rank
    end
    if row.isUnlearned then
        parts[#parts + 1] = toLearn(row)
    end
    if info and info.spellID and not info.isPassive then
        parts[#parts + 1] = costOf(info.spellID)
    end
    return table.concat(parts, " ")
end

local function paint(row)
    if not row:HasValidData() then
        return
    end
    local art, icon = arts[row], row.Button.Icon
    S.paintLoose(row.Button, nil, 1)
    local shade = row.isUnlearned and tile.DIM or 1
    icon:SetDesaturated(false)
    icon:SetVertexColor(shade, shade, shade)

    local detail = tile.detail(row)
    art.text:SetText(detail == "" and row.Name:GetText() or row.Name:GetText() .. "\n" .. detail)
    art.arrow:SetShown(row.spellBookItemInfo ~= nil and row:IsFlyout())
end

local function newText(row)
    local B, T = tile.BACK, tile.TEXT
    W.layoutInset(W.spellNine(row, "BACKGROUND", "tile", B.cap), row, B.x, B.y, B.width, B.height, 1)
    local text = W.text(row, "LEFT", T.size, tile.CREAM)
    text:SetPoint("LEFT", row, "LEFT", T.x, 0)
    text:SetWidth(T.width)
    text:SetWordWrap(true)
    text:SetSpacing(T.spacing)
    return text
end

local function placeIcon(row)
    row.Button:ClearAllPoints()
    row.Button:SetPoint("TOPLEFT", row, "TOPLEFT", tile.ICON.x, -tile.ICON.y)
end

local function writeLesson(row)
    local lesson = lessons[row]
    local level = string.format(tr("Lv. %d"), lesson.level)
    if lesson.level <= UnitLevel("player") then
        level = WrapTextInColorCode(level, tile.READY)
    end
    local rank = C_Spell.GetSpellSubtext(lesson.spell)
    if rank and rank ~= "" then
        level = rank .. " " .. level
    end
    arts[row].text:SetText((C_Spell.GetSpellName(lesson.spell) or "") .. "\n" .. level)
end

function tile.showLesson(row, lesson)
    lessons[row] = lesson
    row.icon:SetTexture(C_Spell.GetSpellTexture(lesson.spell))
    writeLesson(row)
    if not C_Spell.IsSpellDataCached(lesson.spell) then
        C_Spell.RequestLoadSpellData(lesson.spell)
    end
    row:Show()
end

function tile.newLesson(parent, face, dock)
    local row = CreateFrame("Frame", nil, parent)
    row.Button = CreateFrame("Button", nil, row)
    row.icon = row.Button:CreateTexture(nil, "BORDER")
    S.dress(row.Button, face, nil, row.icon)
    S.paintLoose(row.Button, nil, 1)
    placeIcon(row)
    row.icon:SetVertexColor(tile.DIM, tile.DIM, tile.DIM)
    arts[row] = { text = newText(row) }

    row.Button:SetScript("OnEnter", function(button)
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetSpellByID(lessons[row].spell)
        dock(button, GameTooltip)
    end)
    row.Button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return row
end

function tile.dress(row, face, dock)
    if arts[row] then
        return
    end
    local A, button = tile.ARROW, row.Button
    row.TextContainer:SetAlpha(0)
    S.parkKeys(row, { "Backplate" })
    S.parkKeys(button, tile.HIDDEN)
    button.FxModelScene:SetAlpha(0)
    button.Icon:RemoveMaskTexture(button.IconMask)
    button.Icon:SetDrawLayer("BORDER")
    S.dress(button, face, nil, button.Icon)
    placeIcon(row)

    local art = { text = newText(row), arrow = W.spellArt(row, "ARTWORK", "arrow") }
    W.put(art.arrow, row, A.x, A.y, A.width, A.height)
    arts[row] = art

    hooksecurefunc(row, "UpdateVisuals", paint)
    hooksecurefunc(row, "UpdateSubName", paint)
    hooksecurefunc(row, "UpdateIcon", paint)
    hooksecurefunc(row, "UpdateClickBindState", paint)
    hooksecurefunc(row, "GamepadAdjustTooltipAnchor", function(_, tooltip)
        dock(button, tooltip)
    end)
end

xiv.on("SPELL_DATA_LOAD_RESULT", function(_, spell, loaded)
    for row, lesson in pairs(lessons) do
        if loaded and lesson.spell == spell then
            writeLesson(row)
        end
    end
end)
