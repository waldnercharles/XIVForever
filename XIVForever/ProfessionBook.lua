local _, xiv = ...

local tr = xiv.text

local book = {}
xiv.ProfessionBook = book

book.LINES = { { x = 12, y = 102, width = 428 }, { x = 454, y = 102, width = 432 } }
book.WALL = { x = 447, y = 79, height = 322 }
book.HEADS = { { x = 18, y = 94 }, { x = 460, y = 94 }, size = 12 }
book.MAIN = { x = 14, width = 424, height = 118, glyph = { x = 10, y = 9 }, text = 60, name = 20, rank = 37, value = 380, lone = 410,
    bar = { x = 180, y = 33, width = 230, height = 12 }, spell = { x = 14, y = 55, pitch = 200, width = 192, height = 48, text = 54, room = 136 } }
book.SIDE = { x = 458, width = 428, height = 78, glyph = { x = 8, y = 8 }, text = 58, name = 20, rank = 37, value = 270, lone = 270,
    bar = { x = 58, y = 52, width = 212, height = 12 }, spell = { x = 376, y = 12, pitch = -46, width = 46, height = 48, text = 0, room = 0 } }
book.PLACES = {
    { key = "PrimaryProfession1", y = 110, look = book.MAIN, missing = PROFESSIONS_FIRST_PROFESSION, note = PROFESSIONS_MISSING_PROFESSION },
    { key = "PrimaryProfession2", y = 234, look = book.MAIN, missing = PROFESSIONS_SECOND_PROFESSION, note = PROFESSIONS_MISSING_PROFESSION },
    { key = "SecondaryProfession1", y = 110, look = book.SIDE, missing = PROFESSIONS_COOKING, note = PROFESSIONS_COOKING_MISSING },
    { key = "SecondaryProfession2", y = 194, look = book.SIDE, missing = PROFESSIONS_FISHING, note = PROFESSIONS_FISHING_MISSING },
    { key = "SecondaryProfession3", y = 278, look = book.SIDE, missing = PROFESSIONS_FIRST_AID, note = PROFESSIONS_FIRST_AID_MISSING },
}
book.MAINS = 2
book.CAP = 7
book.GLYPH = 40
book.NAME = { size = 14, note = 12 }
book.MISSING = { x = 18, name = 20, note = 34, leading = 3 }
book.DROP = { x = 34, y = 7, size = 24 }
book.ICON = { x = 4, y = 4, size = 38 }

local W, G, S, L = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.RecipeList
local host, page = nil, nil
local panels = {}

local function hide(part)
    for _, region in ipairs({ part:GetRegions() }) do
        region:SetAlpha(0)
    end
end

local function dressSpell(panel, button)
    local P = panel.look.spell
    G.quiet(button)
    hide(button)
    button.IconTexture:SetAlpha(1)
    local spell = { button = button, band = W.band(button, xiv.RowList.BAND, W.GOLD_BAND), name = W.text(button, "LEFT", book.NAME.note, L.CREAM),
        icon = S.newRowIcon(button, button.IconTexture) }
    button.IconTexture:SetDrawLayer("BORDER")
    W.showBand(spell.band, false)
    spell.name:SetPoint("LEFT", button, "LEFT", P.text, 0)
    spell.name:SetWidth(math.max(1, P.room))
    spell.name:SetShown(P.room > 0)
    local function dock()
        xiv.SlotCursor.dockBeside(host.face, button, GameTooltip)
    end
    hooksecurefunc(button, "OnEnter", dock)
    button:HookScript("OnEnter", function()
        W.showBand(spell.band, true)
        dock()
    end)
    button:HookScript("OnLeave", function()
        W.showBand(spell.band, false)
    end)
    return spell
end

local function dressDrop(frame)
    local button = frame.UnlearnButton
    hide(button)
    frame.GamepadUnlearnButton:SetAlpha(0)
    G.lightRound(button, W.figure(button, "ARTWORK", "cross"))
end

local function newPanel(place)
    local P, N, M, frame = place.look, book.NAME, book.MISSING, page.ProfessionsContentFrame[place.key]
    hide(frame)
    xiv.park(frame.StatusBar, xiv.hiddenParent)
    W.layoutInset(W.figureNine(frame, "BACKGROUND", "panel", book.CAP), frame, 0, 0, P.width, P.height, 1)
    local panel = { frame = frame, place = place, look = P, spells = {}, glyph = xiv.JobIcons.new(frame, "ARTWORK", book.GLYPH),
        name = W.text(frame, "LEFT", N.size, L.CREAM), rank = W.text(frame, "LEFT", N.note, L.NOTE),
        value = W.text(frame, "RIGHT", xiv.Crafting.RANK.value.size, L.WHITE, xiv.RecipeDetails.DIGITS), gauge = G.newGauge(frame, P.bar),
        missing = W.text(frame, "LEFT", N.size, L.FAINT), note = W.text(frame, "LEFT", N.note, L.FAINT) }
    panel.glyph:SetPoint("TOPLEFT", frame, "TOPLEFT", P.glyph.x, -P.glyph.y)
    panel.name:SetPoint("LEFT", frame, "TOPLEFT", P.text, -P.name)
    panel.rank:SetPoint("LEFT", frame, "TOPLEFT", P.text, -P.rank)
    panel.missing:SetPoint("LEFT", frame, "TOPLEFT", M.x, -M.name)
    panel.note:SetPoint("TOPLEFT", frame, "TOPLEFT", M.x, -M.note)
    panel.note:SetWidth(P.width - 2 * M.x)
    panel.note:SetWordWrap(true)
    panel.note:SetSpacing(M.leading)
    panel.missing:SetText(place.missing)
    panel.note:SetText(place.note)
    for index, button in ipairs(frame.spellButtons) do
        panel.spells[index] = dressSpell(panel, button)
    end
    if frame.UnlearnButton then
        dressDrop(frame)
    end
    return panel
end

local function placeSpell(panel, index)
    local P, I, spell = panel.look.spell, book.ICON, panel.spells[index]
    local button = spell.button
    button:SetSize(P.width, P.height)
    button:ClearAllPoints()
    button:SetPoint("BOTTOMLEFT", panel.frame, "BOTTOMLEFT", P.x + (index - 1) * P.pitch, panel.look.height - P.y - P.height)
    W.layoutBand(spell.band, button, 0, 0, P.width, P.height)
    S.placeRowIcon(spell.icon, button, I.y, I.size, I.x)
end

local function placePanel(panel)
    local P, D, frame = panel.look, book.DROP, panel.frame
    W.put(frame, host.frame, P.x, panel.place.y, P.width, P.height)
    for index in ipairs(panel.spells) do
        placeSpell(panel, index)
    end
    if frame.UnlearnButton then
        W.put(frame.UnlearnButton, frame, P.width - D.x, D.y, D.size, D.size)
    end
end

local function rankName(most)
    local name = ""
    for _, rank in ipairs(PROFESSION_RANKS) do
        if most < rank[1] then
            break
        end
        name = rank[2]
    end
    return name
end

function book.rank(rank, most, bonus)
    return rankName(most), bonus > 0 and string.format(TRADESKILL_RANK_WITH_MODIFIER, rank, bonus, most) or rank .. "/" .. most
end

local function paintPanel(panel, index)
    local P = panel.look
    for _, part in ipairs({ panel.name, panel.rank, panel.value, panel.gauge }) do
        part:SetShown(index ~= nil)
    end
    panel.missing:SetShown(index == nil)
    panel.note:SetShown(index == nil)
    xiv.JobIcons.show(panel.glyph, index ~= nil)
    if not index then
        return
    end

    local name, texture, rank, most, _, _, line, bonus = GetProfessionInfo(index)
    local title, value = book.rank(rank, most, bonus)
    xiv.JobIcons.paint(panel.glyph, xiv.CraftIcons.of(line, texture))
    panel.name:SetText(name)
    panel.rank:SetText(title)
    panel.value:SetPoint("RIGHT", panel.frame, "TOPLEFT", panel.frame.UnlearnButton and P.value or P.lone, -P.name)
    panel.value:SetText(value)
    G.fillGauge(panel.gauge, most > 0 and rank / most or 0)
    for _, spell in ipairs(panel.spells) do
        spell.name:SetText(spell.button.spellString:GetText() or "")
        S.paintRowIcon(spell.icon, spell.button.IconTexture:GetTexture())
    end
end

local function shownSpells(panel, backward)
    local found = {}
    for _, spell in ipairs(panel.spells) do
        if spell.button:IsShown() then
            table.insert(found, backward and 1 or #found + 1, spell.button)
        end
    end
    return found
end

local function columns()
    local sides = { {}, {} }
    for index, panel in ipairs(panels) do
        local buttons = shownSpells(panel, panel.look == book.SIDE)
        if #buttons > 0 then
            table.insert(sides[index <= book.MAINS and 1 or 2], buttons)
        end
    end
    return sides
end

local function steer()
    local D, sides = SMART_NAV_INPUT_DIRECTION, columns()
    for side, rows in ipairs(sides) do
        local other = sides[3 - side]
        for row, buttons in ipairs(rows) do
            local beside = #other > 0 and other[math.min(row, #other)] or nil
            for place, button in ipairs(buttons) do
                local above, below = rows[row - 1], rows[row + 1]
                G.steerCursor(button, D.UP, above and above[math.min(place, #above)] or true)
                G.steerCursor(button, D.DOWN, below and below[math.min(place, #below)] or true)
                G.steerCursor(button, D.LEFT, buttons[place - 1] or side == 2 and beside and beside[#beside] or true)
                G.steerCursor(button, D.RIGHT, buttons[place + 1] or side == 1 and beside and beside[1] or true)
            end
        end
    end
end

function book.refresh()
    local first, second, aid, fish, cook = GetProfessions()
    for index, panel in ipairs(panels) do
        if G.free(panel.frame) then
            placePanel(panel)
        end
        paintPanel(panel, select(index, first, second, cook, fish, aid))
    end
    if InputUtil.IsGamepadUIEnabled() then
        steer()
    end
end

function book.build(crafting)
    local H, V = book.HEADS, book.WALL
    host, page = crafting, crafting.frame.BookPage
    hide(page)
    hide(page.ProfessionsContentFrame)
    for index, text in ipairs({ tr("Main Professions"), tr("Secondary Skills") }) do
        local head, line = W.text(host.cover, "LEFT", H.size, L.FAINT), book.LINES[index]
        head:SetPoint("LEFT", host.cover, "TOPLEFT", H[index].x, -H[index].y)
        head:SetText(text)
        W.layoutLine(W.line(host.cover, "ARTWORK"), host.cover, line.x, line.y, line.width, 1)
    end
    W.wall(host.cover, "ARTWORK", V.x, V.y, V.height)
    for index, place in ipairs(book.PLACES) do
        panels[index] = newPanel(place)
    end
    hooksecurefunc(page, "Update", host.queue)
end
