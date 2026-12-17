local _, xiv = ...

local suggestions = {}
xiv.Suggestions = suggestions

suggestions.DISPLAY = "Primary"
suggestions.HEKILI_DISPLAYS = { "Primary", "AOE", "Cooldowns", "Defensives", "Interrupts" }
suggestions.hidden = false
suggestions.following = false
suggestions.fighting = false
suggestions.names = {}
suggestions.count = 0

local function onPublish(_, payload)
    local names = suggestions.names
    local changed = false
    local count = 0
    for _, entry in ipairs(payload) do
        local id = entry.actionID
        if not id then
            break
        end
        count = count + 1
        local name = id > 0 and C_Spell.GetSpellName(id) or entry.name
        if names[count] ~= name then
            names[count] = name
            changed = true
        end
    end
    if count ~= suggestions.count then
        suggestions.count = count
        changed = true
    end
    if changed then
        xiv.CrossbarView.refreshLights()
    end
end

local function hekili()
    local addon = rawget(_G, "Hekili")
    if type(addon) == "table" and type(addon.RegisterRecommendationListener) == "function" then
        return addon
    end
    return nil
end

function suggestions.apply()
    local addon = hekili()
    local want = addon ~= nil and xiv.setting("xhbSuggest") == "hekili"
    if want == suggestions.following then
        return
    end
    if want then
        suggestions.following = addon:RegisterRecommendationListener(onPublish, suggestions.DISPLAY)
        return
    end
    addon:UnregisterRecommendationListener(onPublish)
    suggestions.following = false
    suggestions.count = 0
    xiv.CrossbarView.refreshLights()
end

local function hekiliLoans(profile)
    local loans = { { profile, "minimapIcon", true }, { profile.iconStore, "hide", true },
        { profile.notifications, "enabled", false } }
    for _, name in ipairs(suggestions.HEKILI_DISPLAYS) do
        loans[#loans + 1] = { profile.displays[name], "enabled", false }
    end
    return loans
end

function suggestions.hideHekili()
    local addon = hekili()
    local hide = addon ~= nil and xiv.setting("hekiliHide") and xiv.setting("xhbSuggest") == "hekili"
    if hide == suggestions.hidden then
        return
    end
    suggestions.hidden = hide
    addon.DB.RegisterCallback(suggestions, "OnDatabaseShutdown", xiv.giveAllBack)
    local profile = addon.DB.profile
    for _, loan in ipairs(hekiliLoans(profile)) do
        if hide then
            xiv.borrow(loan[1], loan[2], loan[3])
        else
            xiv.giveBack(loan[1], loan[2])
        end
    end
    addon:UpdateDisplayVisibility()
    local icon = LibStub("LibDBIcon-1.0", true)
    if icon and profile.iconStore.hide then
        icon:Hide("Hekili")
    elseif icon then
        icon:Show("Hekili")
    end
end

function suggestions.first(onBar)
    if not suggestions.fighting then
        return nil
    end
    local names = suggestions.names
    for index = 1, suggestions.count do
        if onBar[names[index]] then
            return names[index]
        end
    end
    return nil
end

local function fight(event)
    suggestions.fighting = event == "PLAYER_REGEN_DISABLED"
    xiv.CrossbarView.refreshLights()
end

xiv.on("PLAYER_LOGIN", suggestions.apply)
xiv.on("PLAYER_ENTERING_WORLD", suggestions.hideHekili)
xiv.on("PLAYER_REGEN_DISABLED", fight)
xiv.on("PLAYER_REGEN_ENABLED", fight)
