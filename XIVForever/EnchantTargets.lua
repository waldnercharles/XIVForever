local _, xiv = ...

local targets = {}
xiv.EnchantTargets = targets

targets.BOX = { width = 340, top = 44, bottom = 12, level = 60 }
targets.VIEW = { x = 10, width = 306, thumb = 322, thumbWidth = 8, step = 37, most = 7, least = 3 }
targets.ROW = { row = 37, icon = { x = 2, y = 3, size = 30 }, name = { x = 42, y = 12, size = 14, width = 256 }, note = { y = 27, size = 12 },
    band = { x = 36, y = 0, width = 270, height = 36 } }
targets.EMPTY = { size = 14, width = 260 }
targets.CLAIM = "enchant-targets"
targets.BACK = "XIVForeverEnchantBack"

local W, G, S, R, L = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.RowList, xiv.RecipeList
local cover, panel, skin, stage, list, empty = nil, nil, nil, nil, nil, nil
local now = nil

local function padStyle()
    return InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
end

local function gather(entry)
    local found = {}
    for _, guid in ipairs(C_TradeSkillUI.GetEnchantItems(entry.id)) do
        local location = C_Item.GetItemLocation(guid)
        if location then
            local quality = C_Item.GetItemQuality(location)
            found[#found + 1] = { guid = guid, link = C_Item.GetItemLink(location), name = C_Item.GetItemName(location), icon = C_Item.GetItemIcon(location),
                color = S.qualityColor(quality), quality = quality, level = C_Item.GetCurrentItemLevel(location), worn = location:IsEquipmentSlot() }
        end
    end
    table.sort(found, function(a, b)
        if a.worn ~= b.worn then
            return a.worn
        elseif a.level ~= b.level then
            return a.level > b.level
        end
        return strcmputf8i(a.name, b.name) < 0
    end)
    return found
end

function targets.close()
    if not now then
        return
    end
    local asked = now
    cover:Hide()
    if padStyle() then
        SmartNavigation:SetTargetButtonForFrame(asked.host.frame, asked.back)
    end
end

local function newRow(slot)
    local P, button = targets.ROW, slot.button
    slot.picture = button:CreateTexture(nil, "BORDER")
    slot.icon = S.newRowIcon(button, slot.picture)
    slot.name = W.text(button, "LEFT", P.name.size, L.CREAM)
    slot.note = W.text(button, "LEFT", P.note.size, L.NOTE)
    slot.name:SetPoint("LEFT", button, "TOPLEFT", P.name.x, -P.name.y)
    slot.name:SetWidth(P.name.width)
    slot.note:SetPoint("LEFT", button, "TOPLEFT", P.name.x, -P.note.y)
end

local function paintRow(slot, entry)
    local P = targets.ROW
    S.placeRowIcon(slot.icon, slot.button, P.icon.y, P.icon.size, P.icon.x)
    S.paintRowIcon(slot.icon, entry.icon)
    slot.name:SetText(entry.name)
    W.ink(slot.name, entry.color or L.CREAM)
    local level = STAT_AVERAGE_ITEM_LEVEL .. " " .. entry.level
    slot.note:SetText(entry.worn and level .. PLAYER_LIST_DELIMITER .. CURRENTLY_EQUIPPED or level)
end

local function tip(slot)
    GameTooltip:SetOwner(slot.button, "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink(slot.entry.link)
    GameTooltip:Show()
    xiv.SlotCursor.dockBeside(skin.face, slot.button, GameTooltip)
end

local function pick(slot)
    local done, entry = now.done, slot.entry
    xiv.Sounds.accept()
    targets.close()
    done(entry)
end

local function build()
    local V = targets.VIEW
    cover = CreateFrame("Frame")
    cover:EnableMouse(true)
    cover:EnableMouseWheel(true)
    cover:Hide()
    cover:SetScript("OnMouseDown", targets.close)
    cover:SetScript("OnHide", function()
        local host = now.host
        now = nil
        cover:Hide()
        xiv.Binds.release(targets.CLAIM)
        host.reprompt()
    end)
    G.newPresser(cover, targets.BACK, targets.close)

    panel = CreateFrame("Frame", nil, cover)
    panel:EnableMouse(true)
    skin = G.dressPanel(panel, panel, {})
    G.addTitleLine(skin)
    skin.title = W.label(skin.face)
    local close = CreateFrame("Button", nil, panel)
    close:SetScript("OnClick", targets.close)
    G.dressClose(skin, close)
    stage = CreateFrame("Frame", nil, panel)
    stage:SetAllPoints(panel)
    empty = W.text(panel, "CENTER", targets.EMPTY.size, L.FAINT)
    empty:SetWidth(targets.EMPTY.width)
    empty:SetWordWrap(true)
    empty:SetText(xiv.text("You have no item for this enchantment."))

    local box = { x = V.x, y = targets.BOX.top, width = V.width, height = V.most * V.step, thumb = V.thumb, thumbWidth = V.thumbWidth, step = V.step }
    list = R.new(stage, box, { row = targets.ROW.row, head = 0, gap = 0, bar = { x = 0, width = 1 }, band = targets.ROW.band, new = newRow, paint = paintRow,
        tip = tip, click = pick, enter = function(slot)
            R.choose(list, slot.entry)
        end })
end

function targets.shown()
    return now ~= nil
end

function targets.open(host, entry, back, done)
    if not cover then
        build()
    end
    local B, V, found = targets.BOX, targets.VIEW, gather(entry)
    local rows = math.max(V.least, math.min(#found, V.most))
    now = { host = host, back = back, done = done }
    cover:SetParent(host.frame)
    cover:SetAllPoints(host.face)
    cover:SetFrameLevel(host.frame:GetFrameLevel() + B.level)
    panel:SetFrameLevel(cover:GetFrameLevel() + 1)
    G.layout(skin, B.width, B.top + rows * V.step + B.bottom, PROFESSIONS_ADD_ENCHANT)
    panel:ClearAllPoints()
    panel:SetPoint("CENTER", host.face, "CENTER", 0, 0)
    empty:SetPoint("CENTER", panel, "TOP", 0, -(B.top + rows * V.step / 2))
    empty:SetShown(#found == 0)
    cover:Show()

    R.fill(list, found)
    xiv.ListView.scroll(list.view, 0)
    R.choose(list, R.nearest(list, 1))
    xiv.Binds.claim(targets.CLAIM, { PAD1 = G.PRESS, PAD2 = targets.BACK, ESCAPE = targets.BACK }, false, true, false, true)
    if padStyle() then
        SmartNavigation:RefreshButtonGroups(host.frame)
        if list.chosen then
            SmartNavigation:SetTargetButtonForFrame(host.frame, R.button(list, list.chosen))
        end
    end
    host.reprompt()
end
