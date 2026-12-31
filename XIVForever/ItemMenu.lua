local _, xiv = ...

local hud = xiv.HudMenu

local itemMenu = {}
xiv.ItemMenu = itemMenu

itemMenu.DISENCHANT = 13262
itemMenu.ROW = "XIVForeverDisenchantRow"
itemMenu.CAST = "XIVForeverDisenchant"
itemMenu.PRESS = "XIVForeverDisenchantPress"
itemMenu.WHOLE = { INVTYPE_BODY = true, INVTYPE_TABARD = true }
itemMenu.PLAIN = { atlas = "common-dropdown-bg", x = 10, y = 3, text = 6, light = "Interface\\QuestFrame\\UI-QuestTitleHighlight" }

local binds = xiv.Binds
local row, cast, press = nil, nil, nil
local keys = {}

itemMenu.LOOT_WAIT = 2

itemMenu.broke = -itemMenu.LOOT_WAIT
itemMenu.proxy = nil
itemMenu.bag = nil
itemMenu.slot = nil

local function breaksDown(item)
    local _, _, quality, _, _, _, _, _, place, _, _, class = C_Item.GetItemInfo(item)
    return quality ~= nil and quality >= Enum.ItemQuality.Uncommon and quality <= Enum.ItemQuality.Epic
        and (class == Enum.ItemClass.Weapon or class == Enum.ItemClass.Armor) and not itemMenu.WHOLE[place]
end

local function itemOf(region)
    if not region or region:IsForbidden() or not region.GetSlotAndBagID then
        return nil
    end
    local slot, bag = region:GetSlotAndBagID()
    if not bag or bag < BACKPACK_CONTAINER or bag > NUM_BAG_SLOTS then
        return nil
    end
    return C_Container.GetContainerItemID(bag, slot), bag, slot
end

local function aim()
    row.highlight:Show()
    if InCombatLockdown() then
        return
    end
    cast:SetAttribute("target-bag", itemMenu.bag)
    cast:SetAttribute("target-slot", itemMenu.slot)

    local left, bottom, width, height = row:GetRect()
    local scale = row:GetEffectiveScale() / UIParent:GetEffectiveScale()
    press:SetSize(width * scale, height * scale)
    press:ClearAllPoints()
    press:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left * scale, bottom * scale)
    press:Show()
    binds.claim(binds.ITEM_MENU, keys, false, true, false, true)
end

local function rest()
    binds.release(binds.ITEM_MENU)
    if not InCombatLockdown() then
        press:Hide()
    end
end

local function leave()
    row.highlight:Hide()
    C_Timer.After(0, function()
        if not row.highlight:IsShown() then
            rest()
        end
    end)
end

local function keepWindow()
    if LootFrame:IsShown() and InputUtil.IsGamepadUIEnabled() and not InCombatLockdown() then
        GamepadMode.FrameControlsManager:DisableReturnToPlayerControl(LootFrame)
    end
end

local function onEvent(_, event, _, _, spell)
    if event == "LOOT_OPENED" then
        if GetTime() - itemMenu.broke < itemMenu.LOOT_WAIT then
            C_Timer.After(0, keepWindow)
        end
    elseif not xiv.isSecret(spell) and spell == itemMenu.DISENCHANT then
        itemMenu.broke = GetTime()
    end
end

local function newSecure(name)
    local button = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyDown")
    button:SetAttribute("useOnKeyDown", true)
    button:Hide()
    return button
end

local function build()
    local plain = itemMenu.PLAIN

    row = CreateFrame("Button", itemMenu.ROW, UIParent)
    row:SetHeight(hud.ROW_H)
    row:SetScript("OnEnter", aim)
    row:SetScript("OnLeave", leave)
    row:SetScript("OnEvent", onEvent)
    row:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    row:RegisterEvent("LOOT_OPENED")
    row.back = row:CreateTexture(nil, "BACKGROUND")
    row.back:SetAtlas(plain.atlas)
    row.back:SetPoint("TOPLEFT", -plain.x, plain.y)
    row.back:SetPoint("BOTTOMRIGHT", plain.x, -plain.y)
    row.highlight = row:CreateTexture(nil, "BORDER")
    row.highlight:SetAllPoints()
    row.highlight:SetBlendMode("ADD")
    row.fontString = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")

    cast = newSecure(itemMenu.CAST)
    cast:SetAttribute("type", "spell")
    cast:SetAttribute("spell", itemMenu.DISENCHANT)

    press = newSecure(itemMenu.PRESS)
    press:SetFrameStrata("TOOLTIP")
    press:SetPropagateMouseMotion(true)
    press:SetAttribute("type", "macro")
    press:SetAttribute("macrotext", "/click InputFunctionBindingButton_" .. GAMEPAD_FACE_RIGHT .. " LeftButton 1\n/click " .. itemMenu.CAST .. " LeftButton 1")
    for _, variant in ipairs(xiv.Pad.allVariants(GAMEPAD_FACE_BOTTOM)) do
        keys[variant] = itemMenu.PRESS
    end
end

function itemMenu.dress(font)
    local plain, fs = itemMenu.PLAIN, row.fontString
    local x = font and hud.TEXT_X or plain.text
    row.back:SetShown(not font)
    row.highlight:SetTexture(not font and plain.light or nil)
    fs:SetFontObject(font or GameFontHighlight)
    fs:SetPoint("LEFT", row, "LEFT", x, font and xiv.MenuView.TEXT_LIFT or 0)
    if font then
        fs:SetTextColor(unpack(hud.TEXT))
    else
        fs:SetTextColor(1, 1, 1)
    end
    return x + fs:GetUnboundedStringWidth() + (font and hud.RIGHT or plain.text)
end

local function offer()
    if itemMenu.proxy and InputUtil.IsGamepadUIEnabled() then
        SmartNavigation:RefreshButtonGroups(itemMenu.proxy)
    end
end

function itemMenu.open(proxy)
    if itemMenu.proxy or InCombatLockdown() or not C_SpellBook.IsSpellKnown(itemMenu.DISENCHANT) then
        return nil
    end
    local item, bag, slot = itemOf(proxy:GetOwnerRegion())
    if not item or not breaksDown(item) then
        return nil
    end

    if not row then
        build()
    end
    itemMenu.proxy, itemMenu.bag, itemMenu.slot = proxy, bag, slot
    row:SetParent(proxy)
    row:SetFrameLevel(proxy:GetFrameLevel() + 2)
    row.fontString:SetText(C_Spell.GetSpellName(itemMenu.DISENCHANT))
    row.highlight:Hide()
    row:Enable()
    C_Timer.After(0, offer)
    return row
end

function itemMenu.close(proxy)
    if itemMenu.proxy ~= proxy then
        return
    end
    itemMenu.proxy = nil
    row:Hide()
    row:SetParent(UIParent)
    C_Timer.After(0, rest)
end

xiv.on("PLAYER_REGEN_DISABLED", function()
    if row then
        press:Hide()
        row:Disable()
        row.fontString:SetTextColor(unpack(hud.OFF))
    end
end)
