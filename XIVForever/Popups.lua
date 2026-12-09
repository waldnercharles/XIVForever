local _, xiv = ...

local popups = {}
xiv.Popups = popups

popups.CLAIM = "popup-confirm"
popups.CONFIRM = {
    DEATH = true,
    RECOVER_CORPSE = true,
}

function popups.refresh()
    local keys = {}
    for _, dialog in ipairs(GamepadMode.PopupHandler.visiblePopups) do
        local name = dialog:GetButton1():GetName()
        if popups.CONFIRM[dialog.which] and name then
            for _, key in ipairs(xiv.Pad.allVariants("PAD1")) do
                keys[key] = name
            end
        end
    end
    if next(keys) == nil then
        xiv.Binds.release(popups.CLAIM)
        return
    end
    xiv.Log.add("popup", "A presses " .. keys.PAD1)
    xiv.Binds.claim(popups.CLAIM, keys, false)
end

xiv.on("PLAYER_LOGIN", function()
    PopupEventManager:RegisterCallback("PopupOpened", function()
        C_Timer.After(0, popups.refresh)
    end, popups)
    PopupEventManager:RegisterCallback("PopupClosed", function()
        C_Timer.After(0, popups.refresh)
    end, popups)
end)
