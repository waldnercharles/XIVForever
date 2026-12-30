local _, xiv = ...

local tile = {}
xiv.TalentTile = tile

tile.GRID = { left = { 1020, 5020, 9080 }, top = 2130, step = 600 }
tile.TREE = { x = 38, y = 48, pitch = 294, step = 58 }
tile.RANK = { size = 11.5, x = -4, y = 3, layer = 5, face = xiv.wordFont("AxisMedium.ttf"),
    rings = { { key = "shade", r = 1, a = 0.5 }, { key = "shade", r = 2, a = 0.12 } },
    shade = { height = 18, alpha = 0.5 } }
tile.LOOKS = {
    learned = { ring = xiv.TalentLink.TINTS.yellow, text = { 1, 0.9, 0.6 }, alpha = 1 },
    open = { ring = { 0.42, 0.95, 0.3 }, text = { 0.62, 1, 0.45 }, alpha = 1 },
    broken = { ring = xiv.TalentLink.TINTS.red, text = { 1, 0.5, 0.4 }, alpha = 1 },
    locked = { ring = nil, text = nil, alpha = 0.95, shade = 0.85 },
    gated = { ring = nil, text = nil, alpha = 0.72, shade = 0.5 },
}
tile.SHADE = { 0, 0, 0 }
tile.MISSED = 0.3
tile.HIDDEN = { "Shadow", "DisabledOverlay", "StateBorder", "StateBorderHover", "SpendText", "SelectableIcon", "Glow", "Ghost", "BorderSheen",
    "SelectableGlow", "SearchIcon" }

local W, S, M = xiv.Window, xiv.ItemSlot, xiv.TalentMotion
local ranks, shades = {}, {}
local staged, learning = {}, {}
local seen = {}
local talents, body = nil, nil

function tile.cell(node)
    local A = tile.GRID
    local tree = 1
    for index, left in ipairs(A.left) do
        if node.posX > left - A.step then
            tree = index
        end
    end
    return tree, math.floor((node.posX - A.left[tree]) / A.step + 0.5), math.floor((node.posY - A.top) / A.step + 0.5)
end

local function look(state)
    local states, L = TalentButtonUtil.BaseVisualState, tile.LOOKS
    if state == states.RefundInvalid or state == states.DisplayError then
        return L.broken
    elseif state == states.Selectable then
        return L.open
    elseif state == states.Maxed or state == states.Normal then
        return L.learned
    elseif state == states.Gated then
        return L.gated
    end
    return L.locked
end

local function newRank(button)
    local R, glow = tile.RANK, xiv.GlowText
    local rank = glow.new(button, R.face, R.size, R.rings, xiv.Appearance.NUMBER)
    rank.fs:SetDrawLayer("OVERLAY", R.layer)
    glow.justify(rank, "RIGHT", "BOTTOM")
    rank.fs:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", R.x, R.y)
    return rank
end

local function newShade(button)
    local D, shade = tile.RANK.shade, button:CreateTexture(nil, "ARTWORK", nil, -7)
    shade:SetColorTexture(1, 1, 1)
    shade:SetGradient("VERTICAL", CreateColor(0, 0, 0, D.alpha), CreateColor(0, 0, 0, 0))
    shade:SetPoint("BOTTOMLEFT")
    shade:SetPoint("BOTTOMRIGHT")
    shade:SetHeight(D.height)
    shade:AddMaskTexture(S.skins[button].mask)
    return shade
end

local function notice(button, node, state)
    local states, before = TalentButtonUtil.BaseVisualState, seen[button]
    local config = talents:GetConfigID()
    seen[button] = { config = config, id = node.ID, rank = node.currentRank, state = state }
    if not before or before.config ~= config or before.id ~= node.ID or not button:IsVisible() then
        return
    elseif node.currentRank > before.rank then
        M.burst(button, M.BURST.gold)
    elseif state == states.Selectable and (before.state == states.Gated or before.state == states.Locked) then
        M.burst(button, M.BURST.green)
    end
end

local function paint(button)
    local node = button:GetNodeInfo()
    if not node then
        return
    end
    local state = button:CalculateVisualState()
    local face, alpha, rank = look(state), 1, ranks[button]
    notice(button, node, state)
    if talents:IsSearchActive() and not button.matchType then
        alpha = tile.MISSED
    end
    S.paintTile(button, face.ring, face.alpha * alpha)
    S.skins[button].ring:SetAlpha(alpha)
    button.Icon:SetDesaturated(face.text == nil)
    local shade = face.shade or 1
    button.Icon:SetVertexColor(shade, shade, shade)
    if face.text then
        xiv.GlowText.set(rank, node.currentRank .. "/" .. node.maxRanks)
        xiv.GlowText.paint(rank, { core = face.text, shade = tile.SHADE }, alpha)
    end
    xiv.GlowText.show(rank, face.text ~= nil)
    shades[button]:SetShown(face.text ~= nil)
    shades[button]:SetAlpha(alpha)
end

function tile.paintAll()
    for button in talents:EnumerateAllTalentButtons() do
        if ranks[button] then
            paint(button)
        end
    end
end

local function dress(button, face)
    S.parkKeys(button, tile.HIDDEN)
    for _, shadow in ipairs(button.spendTextShadows) do
        xiv.park(shadow, xiv.hiddenParent)
    end
    button.Icon:RemoveMaskTexture(button.IconMask)
    button.Icon:SetDrawLayer("BORDER")
    S.dress(button, face, nil, button.Icon)
    ranks[button], shades[button] = newRank(button), newShade(button)

    hooksecurefunc(button, "ApplyVisualState", paint)
    hooksecurefunc(button, "UpdateSpendText", paint)
end

function tile.place(button, face)
    if not ranks[button] then
        dress(button, face)
    end
    local T, tree, column, row = tile.TREE, tile.cell(button:GetNodeInfo())
    button:SetSize(S.ICON, S.ICON)
    S.place(button, body, T.x + (tree - 1) * T.pitch + column * T.step, T.y + row * T.step)
    paint(button)
end

local function covered(cells, cell)
    for _, other in pairs(cells) do
        if other.tree == cell.tree and other.row > cell.row and math.abs(other.column - cell.column) <= 1 then
            return true
        end
    end
    return false
end

function tile.steerBelow(target)
    local D, cells, lowest = SMART_NAV_INPUT_DIRECTION, {}, nil
    for button in talents:EnumerateAllTalentButtons() do
        if ranks[button] then
            local tree, column, row = tile.cell(button:GetNodeInfo())
            cells[button] = { tree = tree, column = column, row = row }
        end
    end
    for button, cell in pairs(cells) do
        if covered(cells, cell) then
            SmartNavigation_ClearJumpNavigationOverridesInDirection(button, D.DOWN)
        else
            xiv.GameWindow.steerCursor(button, D.DOWN, target)
        end
        if cell.tree == #tile.GRID.left and (not lowest or cell.row > cells[lowest].row) then
            lowest = button
        end
    end
    return lowest
end

function tile.markStaged(config)
    local bought = config and C_Traits.GetStagedChanges(config) or {}
    wipe(staged)
    for _, node in ipairs(bought) do
        staged[node] = true
    end
    for button in talents:EnumerateAllTalentButtons() do
        if ranks[button] then
            S.flash(button, staged[button:GetNodeID()] == true)
        end
    end
end

function tile.startLearning()
    if next(staged) == nil then
        return
    end
    wipe(learning)
    for button in talents:EnumerateAllTalentButtons() do
        if ranks[button] and staged[button:GetNodeID()] then
            local _, _, row = tile.cell(button:GetNodeInfo())
            learning[#learning + 1] = { node = button:GetNodeID(), row = row }
        end
    end
end

function tile.finishLearning()
    M.sweep(learning, function(node)
        return talents:GetTalentButtonByNodeID(node)
    end)
    learning = {}
end

function tile.refuse(button)
    if ranks[button] and not button:CanPurchaseRank() and not talents:IsInspecting() then
        M.shake(button)
        xiv.Sounds.blocked()
    end
end

function tile.setup(frame, holder)
    talents, body = frame, holder
end
