local _, xiv = ...

local addons = {}
xiv.Addons = addons

function addons.menuGuard()
    return rawget(_G, "XIVForeverMenus")
end

function addons.holdMenus()
    local guard = addons.menuGuard()
    if guard then
        guard.hold = xiv.setting("menuEntries")
    end
end

function addons.comparable()
    return UnitIsPlayer("target") and not UnitIsUnit("target", "player") and not UnitCanAttack("player", "target")
end

function addons.compareAchievements()
    local name, surname = UnitName("target")
    if surname and surname ~= "" then
        name = name .. " " .. surname
    end
    Achievements.RequestAchievementComparison(name, "target", false)
end

function addons.browseGuide()
    Polestar.Bindings.Focus()
end

function addons.chooseGuide()
    Polestar.Bindings.Menu()
end

xiv.on("PLAYER_LOGIN", function()
    addons.holdMenus()
end)
