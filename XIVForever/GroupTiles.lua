local _, xiv = ...

local tiles = {}
xiv.GroupTiles = tiles

tiles.PLACE = { x = 18, y = 76, size = 36, pitch = 40, icon = 32, inset = 2 }
tiles.NAME = { gap = 14, y = 86, size = 14, note = { y = 105, size = 12 } }
tiles.LIT = 0.35
tiles.OFF = 0.4
tiles.ART = { [2] = "dungeon", [114] = "raid", [116] = "quest", [118] = "battle", [120] = "custom" }

local W = xiv.Window

function tiles.art(category)
    return tiles.ART[category] or "custom"
end

function tiles.categoryName(category)
    return C_LFGList.GetLfgCategoryInfo(category).name
end

function tiles.dress(button, name)
    local P = tiles.PLACE
    local tile = { button = button, icon = W.finder(button, "ARTWORK", "custom"), lit = W.finder(button, "HIGHLIGHT", "custom"),
        ring = W.finder(button, "OVERLAY", "picked"), category = 0 }
    for _, art in ipairs({ tile.icon, tile.lit }) do
        W.put(art, button, P.inset, P.inset, P.icon, P.icon)
    end
    tile.lit:SetBlendMode("ADD")
    tile.lit:SetAlpha(tiles.LIT)
    tile.ring:SetAllPoints(button)
    tile.ring:Hide()

    button:HookScript("OnEnter", function()
        name.title:SetText(tiles.categoryName(tile.category))
        name.note:SetText(tile.category == name.category and name.detail or "")
    end)
    button:HookScript("OnLeave", function()
        name.title:SetText(name.text)
        name.note:SetText(name.detail)
    end)
    return tile
end

function tiles.seat(tile, face, index)
    local P = tiles.PLACE
    W.put(tile.button, face, P.x + (index - 1) * P.pitch, P.y, P.size, P.size)
end

function tiles.paint(tile, category, picked)
    tile.category = category
    W.setFinder(tile.icon, tiles.art(category))
    W.setFinder(tile.lit, tiles.art(category))
    tile.ring:SetShown(picked)
    tile.icon:SetAlpha((picked or tile.button:IsEnabled()) and 1 or tiles.OFF)
end

function tiles.newName(face)
    local N, L = tiles.NAME, xiv.CardList
    return { face = face, title = W.text(face, "LEFT", N.size, L.CREAM), note = W.text(face, "LEFT", N.note.size, L.FAINT), text = "", detail = "", category = 0 }
end

function tiles.write(name, count, right, category, title, note)
    local P, N = tiles.PLACE, tiles.NAME
    local x = P.x + count * P.pitch - (P.pitch - P.size) + N.gap
    for label, y in pairs({ [name.title] = N.y, [name.note] = N.note.y }) do
        label:ClearAllPoints()
        label:SetPoint("LEFT", name.face, "TOPLEFT", x, -y)
        label:SetWidth(right - x)
    end
    name.category, name.text, name.detail = category, title, note
    name.title:SetText(title)
    name.note:SetText(note)
end
