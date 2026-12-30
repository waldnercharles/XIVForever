local _, xiv = ...

local flyout = {}
xiv.SpellFlyout = flyout

flyout.LEGEND = "SpellFlyoutFrameFooterinputLegend"
flyout.ICON = 28
flyout.COUNT = 12
flyout.PAD = { x = 4, y = 4 }

local W, S = xiv.Window, xiv.ItemSlot
local dressed = {}

local function dressButton(button, dock)
    if dressed[button] then
        return
    end
    dressed[button] = true
    S.dressTool(button, button.icon, flyout.ICON)
    W.font(button.Count, flyout.COUNT)
    button.Count:SetAlpha(1)

    local function follow()
        if not SpellFlyout.isActionBar then
            dock(button, GameTooltip)
        end
    end
    hooksecurefunc(button, "SetTooltip", follow)
    button:HookScript("OnEnter", follow)
end

local function letGo()
    local shelf = CreateFrame("Frame", nil, UIParent, "SecureHandlerBaseTemplate")
    SecureHandlerSetFrameRef(shelf, "shelf", shelf)
    SecureHandlerWrapScript(SpellFlyout, "OnHide", shelf, [[ return nil, true ]], [[
        if not self:IsShown() then
            self:SetParent(control:GetFrameRef("shelf"))
            self:ClearAllPoints()
        end
    ]])
end

local function keepOpen(skin)
    SpellFlyout:HookScript("OnShow", function() skin.close:Hide() end)
    SpellFlyout:HookScript("OnHide", function()
        C_Timer.After(0, function() skin.close:Show() end)
    end)
end

function flyout.dress(skin, dock)
    local back, F, P = SpellFlyout.Background, xiv.HudMenu.FRAME, flyout.PAD
    for _, region in ipairs({ back:GetRegions() }) do
        region:SetAlpha(0)
    end
    local panel = xiv.ContextMenu.panel(back)
    panel:SetFrameLevel(back:GetFrameLevel())
    panel:SetPoint("TOPLEFT", back, "TOPLEFT", P.x - F.left, F.top - P.y)
    panel:SetPoint("BOTTOMRIGHT", back, "BOTTOMRIGHT", F.right - P.x, P.y - F.bottom)

    hooksecurefunc(SpellFlyout, "UpdateLayout", function()
        for _, button in ipairs(SpellFlyout.buttons) do
            dressButton(button, dock)
        end
    end)
    keepOpen(skin)
    letGo()
    xiv.GameWindow.dressOverPrompts(skin, SpellFlyout[flyout.LEGEND])
end
