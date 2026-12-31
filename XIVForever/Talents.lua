local _, xiv = ...

local talents = { heal = {}, seconds = {}, stretch = {} }
xiv.Talents = talents

function talents.read()
    wipe(talents.heal)
    wipe(talents.seconds)
    wipe(talents.stretch)

    local _, class = UnitClass("player")
    local configID = C_SpecializationInfo.GetCombatConfigIDForSpecGroup(C_SpecializationInfo.GetActiveSpecGroup())
    if not configID then
        return
    end
    for _, boost in ipairs(xiv.TALENT_BOOSTS[class]) do
        local node = C_Traits.GetNodeInfo(configID, boost.node)
        local by = node and boost.by[node.currentRank]
        if by then
            local into = talents[boost.is]
            for _, key in ipairs(boost.spells) do
                if boost.is == "seconds" then
                    into[key] = (into[key] or 0) + by
                else
                    into[key] = (into[key] or 1) * by
                end
            end
        end
    end
end

function talents.lasts(key, seconds)
    return (seconds + (talents.seconds[key] or 0)) * (talents.stretch[key] or 1)
end

function talents.heals(key, amount)
    return amount * (talents.heal[key] or 1)
end
