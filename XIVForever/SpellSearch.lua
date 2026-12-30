local _, xiv = ...

local search = {}
xiv.SpellSearch = search

search.WIDTH = 250
search.DROP = 8
search.ROW = { name = 34, right = 6, size = 14, small = 12, trim = 0.07 }
search.EDGES = { "Background", "BorderAnchor", "BotRightCorner", "BottomBorder", "LeftBorder", "RightBorder" }
search.OFF = { 165 / 255, 164 / 255, 157 / 255 }

local W = xiv.Window
local bands = {}

local function dressRow(row, text)
    if bands[row] then
        return
    end
    local R, H = search.ROW, xiv.HudMenu
    row:GetNormalTexture():SetAlpha(0)
    row:GetPushedTexture():SetAlpha(0)
    row.HighlightTexture:SetAlpha(0)
    local band = W.band(row, H.BAND.alpha)
    W.layoutBand(band, row, 0, 0, search.WIDTH, row:GetHeight())
    bands[row] = band

    W.font(text, R.size)
    text:SetTextColor(H.TEXT[1], H.TEXT[2], H.TEXT[3])
    text:ClearAllPoints()
    text:SetPoint("LEFT", row, "LEFT", R.name, 0)
    text:SetPoint("RIGHT", row, "RIGHT", -R.right, 0)
    text:SetWordWrap(false)

    local function follow()
        W.showBand(band, row.HighlightTexture:IsShown())
    end
    for _, method in ipairs({ "Show", "Hide", "SetShown" }) do
        hooksecurefunc(row.HighlightTexture, method, follow)
    end
    follow()
end

local function dressResult(row)
    local trim = search.ROW.trim
    dressRow(row, row.Name)
    row.IconFrame:SetAlpha(0)
    row.Icon:SetTexCoord(trim, 1 - trim, trim, 1 - trim)
end

function search.dress(list, box)
    local F, R = xiv.HudMenu.FRAME, search.ROW
    for _, name in ipairs(search.EDGES) do
        list[name]:SetAlpha(0)
    end
    local panel = xiv.ContextMenu.panel(list)
    panel:SetFrameLevel(list:GetFrameLevel())
    panel:SetPoint("TOPLEFT", list, "TOPLEFT", -F.left, F.top + R.right)
    panel:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", F.right, -F.bottom - R.right)
    list:SetWidth(search.WIDTH)
    list:ClearAllPoints()
    list:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -search.DROP)
    W.font(list.OverflowCount.Text, R.small)
    list.OverflowCount.Text:SetTextColor(search.OFF[1], search.OFF[2], search.OFF[3])

    local function paint()
        list.ScrollBox:ForEachFrame(dressResult)
        for row in list.suggestedResultButtonsPool:EnumerateActive() do
            dressRow(row, row.Text)
        end
    end
    hooksecurefunc(list, "UpdateResultsDisplay", paint)
    list:HookScript("OnShow", paint)
end
