local _, xiv = ...

local tr = xiv.text

local loot = {}
xiv.Loot = loot

loot.PREFIX = "loot"
loot.TEXT = { 238 / 255, 225 / 255, 197 / 255 }
loot.FACE = { left = 8, right = 8, top = 18, bottom = 14 }
loot.ROW = { width = 202, height = 46, slot = { 0, -1 }, name = 52, room = 148, size = 14, off = 0.5,
    band = { x = 26, y = 2, width = 176, height = 42, alpha = 214 / 255 } }
loot.PILE = 36
loot.HIDDEN = { "NameFrame", "BorderFrame", "HighlightNameFrame", "PushedNameFrame", "QualityStripe", "QualityText", "Text" }
loot.PANEL = { "NineSlice", "Bg", "TitleContainer", "TopTileStreaks", "FrameGlow" }

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot
local frame = nil
local skin = nil
local rows = {}

local function dockTip(row)
    if GameTooltip:IsOwned(row) then
        xiv.SlotCursor.dockBeside(skin.face, row, GameTooltip)
    end
end

local function dressRow(row)
    local R, button = loot.ROW, row.Item
    for _, key in ipairs(loot.HIDDEN) do
        if row[key] then
            xiv.park(row[key], xiv.hiddenParent)
        end
    end
    S.dress(button, skin.face)
    S.place(button, row, R.slot[1], R.slot[2])
    row.IconQuestTexture:ClearAllPoints()
    row.IconQuestTexture:SetAllPoints(button)

    local art = { band = W.band(row, R.band.alpha, W.GOLD_BAND), name = W.text(row, "LEFT", R.size, loot.TEXT), pile = G.pile(button, loot.PILE) }
    art.name:SetWidth(R.room)
    art.name:SetWordWrap(true)
    art.name:SetMaxLines(2)
    art.name:SetPoint("LEFT", row, "TOPLEFT", R.name, -R.height / 2)
    art.pile:SetPoint("CENTER")
    W.layoutBand(art.band, row, R.band.x, R.band.y, R.band.width, R.band.height)
    W.showBand(art.band, false)

    button:HookScript("OnEnter", function()
        W.showBand(art.band, true)
        dockTip(row)
    end)
    button:HookScript("OnUpdate", function()
        dockTip(row)
    end)
    for _, script in ipairs({ "OnLeave", "OnHide" }) do
        button:HookScript(script, function()
            W.showBand(art.band, false)
        end)
    end
    rows[row] = art
    return art
end

function loot.gil(copper)
    return copper > 0 and xiv.setting("money") == "gil"
end

local function paintRow(row)
    local art = rows[row] or dressRow(row)
    local slot = row:GetSlotIndex()
    local _, _, count, _, _, locked = GetLootSlotInfo(slot)
    local copper = GetLootSlotType(slot) == Enum.LootSlotType.Money and xiv.Obtained.countCoins(row.Text:GetText()) or 0
    local quality = row:GetQuality()

    S.paintLoose(row.Item, quality, count or 1)
    S.paintUpgrade(row.Item, GetLootSlotLink(slot))
    art.pile:SetShown(loot.gil(copper))
    row.Item.icon:SetAlpha(loot.gil(copper) and 0 or 1)
    art.name:SetText(copper > 0 and xiv.Money.text(copper) or row.Text:GetText())
    W.ink(art.name, copper == 0 and S.qualityColor(quality) or loot.TEXT, locked and loot.ROW.off or 1)
end

local function arrange()
    local F, p, snap = loot.FACE, xiv.Layout.pixels(frame), xiv.Layout.snap
    local left, right, top, bottom = snap(F.left, p), snap(F.right, p), snap(F.top, p), snap(F.bottom, p)
    xiv.Layout.align(frame, "LEFT")
    skin.face:ClearAllPoints()
    skin.face:SetPoint("TOPLEFT", frame, "TOPLEFT", -left, top)
    skin.face:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", right, -bottom)
    local width, height = frame:GetWidth() + left + right, frame:GetHeight() + top + bottom
    W.layoutFrame(skin.window, skin.face, 0, 0, width, height, 1, xiv.Layout.pixels(skin.face))
    W.write(skin.title, skin.face, W.TITLE, ITEMS, G.TITLE.x, G.TITLE.y)
    G.placeClose(skin)
    skin.close:Show()
    G.keepFromCursor(skin.close)
    if not skin.prompts and frame.gamepadFooter then
        G.dressPrompts(skin, frame.gamepadFooter.inputLegend, G.same)
    end
end

local function hideShadows()
    for _, shadow in ipairs({ frame.ScrollBox:GetUpperShadowTexture(), frame.ScrollBox:GetLowerShadowTexture() }) do
        xiv.park(shadow, xiv.hiddenParent)
    end
end

local function dress()
    local F = loot.FACE
    skin = G.dressPanel(frame, frame, {})
    skin.title = W.label(skin.face)
    G.dressClose(skin, frame.ClosePanelButton)
    for _, key in ipairs(loot.PANEL) do
        if frame[key] then
            xiv.park(frame[key], xiv.hiddenParent)
        end
    end
    frame:SetHitRectInsets(-F.left, -F.right, -F.top, -F.bottom)
    frame:SetScale(xiv.Layout.scale(loot.PREFIX))
    hideShadows()
    G.dressScroll(frame.ScrollBar)
    G.watchScrollHint()
end

function loot.apply()
    if skin then
        frame:SetScale(xiv.Layout.scale(loot.PREFIX))
        for row in pairs(rows) do
            if row:IsVisible() then
                paintRow(row)
            end
        end
    end
end

function loot.needs()
    if xiv.setting("loot") ~= "ffxiv" then
        return tr("Change %1 from Default to use this setting.", tr("Loot"))
    end
    return nil
end

function loot.setup()
    if loot.needs() then
        return
    end
    frame = LootFrame
    dress()
    hooksecurefunc(LootFrameElementMixin, "Init", paintRow)
    hooksecurefunc(frame, "Resize", arrange)
end

xiv.on("PLAYER_LOGIN", loot.setup)
