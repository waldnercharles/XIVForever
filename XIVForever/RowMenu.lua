local _, xiv = ...

local menu = {}
xiv.RowMenu = menu

menu.ROW = { height = 24, size = 13, x = 12, pad = 11, right = 22, least = 150, dim = 0.45, alpha = 214 / 255 }
menu.LEVEL = 80
menu.CLAIM = "row-menu"
menu.BACK = "XIVForeverRowMenuBack"

local W, G = xiv.Window, xiv.GameWindow
local cover, panel = nil, nil
local rows = {}
local now = nil

local function padStyle()
    return InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
end

local function newRow(index)
    local R, button = menu.ROW, CreateFrame("Button", nil, panel)
    local row = { button = button, band = W.band(button, R.alpha, W.GOLD_BAND), label = W.text(button, "LEFT", R.size, { 1, 1, 1 }) }
    row.label:SetPoint("LEFT", button, "LEFT", R.x, 0)
    W.showBand(row.band, false)
    button:SetScript("OnEnter", function()
        W.showBand(row.band, true)
    end)
    button:SetScript("OnLeave", function()
        W.showBand(row.band, false)
    end)
    button:SetScript("OnClick", function()
        local picked = now.rows[index]
        menu.close()
        xiv.Sounds.accept()
        picked.run()
    end)
    return row
end

local function build()
    cover = CreateFrame("Frame")
    cover:EnableMouse(true)
    cover:EnableMouseWheel(true)
    cover:SetScript("OnMouseDown", function()
        menu.close()
    end)
    cover:SetScript("OnHide", function()
        local watch = now.watch
        now = nil
        cover:Hide()
        if watch then
            xiv.Binds.release(menu.CLAIM)
            watch()
        end
    end)
    G.newPresser(cover, menu.BACK, function()
        menu.close()
    end)
    panel = xiv.ContextMenu.panel(cover)
    panel:EnableMouse(true)
end

local function arrange()
    local R, width = menu.ROW, menu.ROW.least
    for index, entry in ipairs(now.rows) do
        rows[index] = rows[index] or newRow(index)
        rows[index].label:SetText(entry.text)
        W.ink(rows[index].label, { 1, 1, 1 }, 1)
        width = math.max(width, R.x + rows[index].label:GetStringWidth() + R.right)
    end
    for index, row in ipairs(rows) do
        row.button:SetShown(index <= #now.rows)
        row.button:SetSize(width, R.height)
        row.button:SetPoint("TOPLEFT", panel, "TOPLEFT", R.pad, -R.pad - (index - 1) * R.height)
        W.layoutBand(row.band, row.button, 0, 0, width, R.height)
    end
    panel:SetSize(width + 2 * R.pad, #now.rows * R.height + 2 * R.pad)
    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT", now.beside, "TOPLEFT", now.x, now.y)
    panel:SetClampedToScreen(true)
end

local function linkCursor()
    local D, last = SMART_NAV_INPUT_DIRECTION, #now.rows
    for index = 1, last do
        local button = rows[index].button
        G.steerCursor(button, D.UP, rows[index > 1 and index - 1 or last].button)
        G.steerCursor(button, D.DOWN, rows[index < last and index + 1 or 1].button)
        G.steerCursor(button, D.LEFT, true)
        G.steerCursor(button, D.RIGHT, true)
    end
end

function menu.shown()
    return now ~= nil
end

function menu.open(asked)
    if not cover then
        build()
    end
    now = asked
    cover:SetParent(asked.host)
    cover:SetAllPoints(UIParent)
    cover:SetFrameLevel(asked.host:GetFrameLevel() + menu.LEVEL)
    panel:SetFrameLevel(cover:GetFrameLevel() + 1)
    cover:Show()
    panel:Show()
    arrange()
    if padStyle() then
        if asked.watch then
            xiv.Binds.claim(menu.CLAIM, { PAD1 = G.PRESS, PAD2 = menu.BACK }, false, true, false, true)
            asked.watch()
        end
        linkCursor()
        SmartNavigation:RefreshButtonGroups(asked.owner)
        SmartNavigation:SetTargetButtonForFrame(asked.owner, rows[1].button)
    end
end

function menu.close()
    if not now then
        return
    end
    local asked = now
    cover:Hide()
    if padStyle() then
        SmartNavigation:SetTargetButtonForFrame(asked.owner, asked.back)
    end
end
