local _, xiv = ...

local tr = xiv.text

local nav = {}
xiv.PartyNav = nav

nav.STEPS = {
    { name = "XIVForeverNavUp", dir = "up", key = "NAV_UP" },
    { name = "XIVForeverNavDown", dir = "down", key = "NAV_DOWN" },
    { name = "XIVForeverNavLeft", dir = "left", key = "NAV_LEFT", across = true },
    { name = "XIVForeverNavRight", dir = "right", key = "NAV_RIGHT", across = true },
}
nav.FLICKS = {
    { name = "XIVForeverNavNext", dir = "next", key = "NAV_NEXT" },
    { name = "XIVForeverNavPrev", dir = "prev", key = "NAV_PREV" },
}
nav.FLICK_TICKS = 2
nav.PARTY_SIZE = 4
nav.RAID_SIZE = 40
nav.RAID_GROUPS = 8
nav.SELF_GAP = 40
nav.CLAIM = "party-nav"
nav.FILTER = "XIVForeverFilter_"
nav.FILTERS = {
    { key = "friends", action = "filterFriends", name = tr("Friends"), next = "/targetfriend", prev = "/targetfriend 1",
        label = tr("D-pad: friends and NPCs") },
    { key = "enemies", action = "filterEnemies", name = tr("Enemies"), next = "/targetenemy", prev = "/targetenemy 1",
        label = tr("D-pad: enemies") },
    { key = "party", action = "filterParty", name = tr("Party"), next = "/targetparty", prev = "/targetparty 1",
        label = tr("D-pad: party members") },
    { key = "players", action = "filterPlayers", name = tr("Players"), next = "/targetfriendplayer",
        prev = "/targetfriendplayer 1", label = tr("D-pad: players") },
    { key = "all", action = "filterAll", name = tr("All"), next = "/targetenemy", prev = "/targetenemy 1",
        nextHarm = "/targetenemy\n/targetfriend [noharm]", prevHarm = "/targetenemy 1\n/targetfriend [noharm] 1",
        nextHelp = "/targetfriend\n/targetenemy [harm]", prevHelp = "/targetfriend 1\n/targetenemy [harm] 1",
        label = tr("D-pad: everyone") },
}
nav.PLATES = 40
nav.DEFAULT_FILTER = 2
nav.WAYS = { "next", "prev", "next-harm", "prev-harm", "next-help", "prev-help" }

nav.built = false
nav.wrapped = false
nav.pending = false
nav.crossbarOn = nil
nav.seen = {}
nav.at = nil
nav.back = false
nav.looped = false

local BIND_PICK = [[
    self:ClearBindings()
    if not self:GetAttribute("xiv-pick") then
        return
    end
    local confirm = self:GetAttribute("xiv-confirm")
    if confirm then
        self:SetBindingClick(true, confirm, "XIVForeverNavConfirm")
    end
    local cancel = self:GetAttribute("xiv-cancel")
    if cancel then
        self:SetBindingClick(true, cancel, "XIVForeverNavCancel")
    end
]]

local CYCLE = [[
        local way = (dir == "right" or dir == "next") and "xiv-target-next" or "xiv-target-prev"
        local side = SecureCmdOptionParse("[harm] harm; [exists] help; none")
        if h:GetAttribute(way .. "-" .. side) then
            way = way .. "-" .. h:RunAttribute("xiv-next-side", side)
        end
        self:SetAttribute("macrotext", h:GetAttribute(way))
]]

local NEXT_SIDE = [[
    local side = ...
    local other = side == "harm" and "help" or "harm"
    local over = self:GetAttribute("xiv-over")
    if over then
        self:SetAttribute("xiv-over", nil)
        return over == 1 and other or side
    end

    local total = 0
    for i = 1, 40 do
        local unit = "nameplate" .. i
        if UnitExists(unit) and not UnitPlayerOrPetInParty(unit) and (PlayerCanAttack(unit) and "harm" or "help") == side then
            total = total + 1
        end
    end
    for i = 1, 4 do
        if side == "help" and UnitExists("party" .. i) then
            total = total + 1
        end
    end

    local run = 1
    if self:GetAttribute("xiv-side") == side then
        run = self:GetAttribute("xiv-run")
    end
    if run < total then
        self:SetAttribute("xiv-side", side)
        self:SetAttribute("xiv-run", run + 1)
        return side
    end
    self:SetAttribute("xiv-side", other)
    self:SetAttribute("xiv-run", 1)
    return other
]]

local STEP = [[
    local h = owner
    self:SetAttribute("type", nil)
    self:SetAttribute("unit", nil)
    self:SetAttribute("macrotext", nil)
    local dir = self:GetAttribute("xiv-dir")
    local pad = GetGamePadState()
    local held = pad and pad.buttons
    local mod = held and held[h:GetAttribute("xiv-mod-index") or 0]
    local healer = h:GetAttribute("xiv-mode") == "healer"
    local across = dir == "left" or dir == "right"
    local list = "p"
    if across and mod then
        if h:GetAttribute("xiv-raid") ~= 1 then
            return false
        end
        list = "r"
    elseif healer and h:GetAttribute("xiv-spatial") == 1 then
        list = nil
    elseif across and not healer then
        self:SetAttribute("type", "macro")
]] .. CYCLE .. [[
        return
    end

    local pets = h:GetAttribute("xiv-pets") == 1
    local ok = newtable()
    for e = 1, h:GetAttribute("xiv-n") or 0 do
        local unit = h:GetAttribute("xiv-u-" .. e)
        if h:GetAttribute("xiv-s-" .. e) then
            ok[e] = true
        else
            ok[e] = unit and (pets or h:GetAttribute("xiv-pet-" .. e) ~= 1) and UnitExists(unit) and true or false
        end
    end

    local last = h:GetAttribute("xiv-last")
    local cur = h:GetAttribute("xiv-pick")
    local test = h:GetAttribute("xiv-test")
    if test and UnitExists("target") then
        test = nil
        h:SetAttribute("xiv-test", nil)
    end
    if not cur then
        cur = test
    end
    if not cur and SecureCmdOptionParse("[nocombat,@softfriend,help] 1; 0") == "1" then
        cur = h:GetAttribute("xiv-facing")
    end
    if not cur and SecureCmdOptionParse("[@target,help] 1; 0") == "1" then
        cur = last
    end
    if not (cur and ok[cur]) then
        cur = nil
    end

    local pick
    if list then
        local n = h:GetAttribute("xiv-" .. list .. "n") or 0
        local at
        for k = 1, n do
            if cur and h:GetAttribute("xiv-" .. list .. "-" .. k) == cur then
                at = k
            end
        end
        local step = (dir == "down" or dir == "right") and 1 or -1
        if at then
            for s = 1, n do
                local e = h:GetAttribute("xiv-" .. list .. "-" .. ((at - 1 + step * s) % n + 1))
                if not pick and e and ok[e] then
                    pick = e
                end
            end
        elseif list == "r" then
            for k = 1, n do
                local e = h:GetAttribute("xiv-r-" .. k)
                if not pick and e and ok[e] then
                    pick = e
                end
            end
        end
    elseif cur and h:GetAttribute("xiv-x-" .. cur) then
        local cx, cy = h:GetAttribute("xiv-x-" .. cur), h:GetAttribute("xiv-y-" .. cur)
        local vx = (dir == "right" and 1) or (dir == "left" and -1) or 0
        local vy = (dir == "up" and 1) or (dir == "down" and -1) or 0
        local best, bestScore, wrap, wrapScore
        for e = 1, h:GetAttribute("xiv-n") or 0 do
            local x, y = h:GetAttribute("xiv-x-" .. e), h:GetAttribute("xiv-y-" .. e)
            if e ~= cur and x and ok[e] then
                local along = (x - cx) * vx + (y - cy) * vy
                local side = math.abs((x - cx) * vy - (y - cy) * vx)
                if along > 1 then
                    local score = along + side * 2
                    if not best or score < bestScore then
                        best, bestScore = e, score
                    end
                elseif along < -1 then
                    local score = side * 1000 + along
                    if not wrap or score < wrapScore then
                        wrap, wrapScore = e, score
                    end
                end
            end
        end
        pick = best or wrap or cur
    end
    if not pick and list ~= "r" then
        pick = 1
        if healer and last ~= cur and last and ok[last] and (list or h:GetAttribute("xiv-x-" .. last)) then
            pick = last
        end
    end
    if not pick then
        return false
    end

    h:SetAttribute("xiv-last", pick)
    h:ClearBindings()
    if h:GetAttribute("xiv-soft") == 1 then
        h:SetAttribute("xiv-pick", pick)
        h:RunAttribute("xiv-bind-pick")
        return false
    end
    h:SetAttribute("xiv-pick", nil)
    if h:GetAttribute("xiv-s-" .. pick) then
        h:SetAttribute("xiv-test", pick)
        self:SetAttribute("type", "macro")
        self:SetAttribute("macrotext", "/cleartarget")
        return
    end
    h:SetAttribute("xiv-test", nil)
    self:SetAttribute("type", "target")
    self:SetAttribute("unit", h:GetAttribute("xiv-u-" .. pick))
]]

local CONFIRM = [[
    local h = owner
    local pick = h:GetAttribute("xiv-pick")
    h:SetAttribute("xiv-pick", nil)
    h:ClearBindings()
    self:SetAttribute("type", nil)
    self:SetAttribute("unit", nil)
    self:SetAttribute("macrotext", nil)
    if not pick then
        return false
    end
    if h:GetAttribute("xiv-s-" .. pick) then
        h:SetAttribute("xiv-test", pick)
        self:SetAttribute("type", "macro")
        self:SetAttribute("macrotext", "/cleartarget")
        return
    end
    h:SetAttribute("xiv-test", nil)
    self:SetAttribute("type", "target")
    self:SetAttribute("unit", h:GetAttribute("xiv-u-" .. pick))
]]

local CANCEL = [[
    owner:SetAttribute("xiv-pick", nil)
    owner:ClearBindings()
    return false
]]

local PRESS = [[
    self:SetAttribute("unit", nil)
    local h = owner
    local pick = h:GetAttribute("xiv-pick")
    if not pick or not down then
        return
    end
    local unit = h:GetAttribute("xiv-u-" .. pick)
    if not unit or not UnitExists(unit) then
        return
    end
    local action = self:GetAttribute("action")
    if not action then
        return
    end
    local kind, id = GetActionInfo(action)
    local helpful = (kind == "spell" and IsSpellHelpful(id)) or (kind == "item" and IsHelpfulItem(id))
    if not helpful or SecureCmdOptionParse("[@target,help] 1; 0") == "1" then
        return
    end
    self:SetAttribute("unit", unit)
    if h:GetAttribute("xiv-keep") ~= 1 then
        return nil, "used"
    end
]]

local PRESS_AFTER = [[
    self:SetAttribute("unit", nil)
    owner:SetAttribute("xiv-pick", nil)
    owner:ClearBindings()
]]

local FLICK = [[
    local h = owner
    local dir = self:GetAttribute("xiv-dir")
    self:SetAttribute("type", nil)
    if down then
        h:SetAttribute("xiv-flick", dir)
        h:SetAttribute("xiv-flick-ticks", h:GetAttribute("xiv-flick-window") or 2)
        h:SetAttribute("state-xivnavtick", "tick")
        return false
    end
    if h:GetAttribute("xiv-flick") ~= dir then
        return false
    end
    h:SetAttribute("xiv-flick", nil)
    self:SetAttribute("type", "macro")
]] .. CYCLE

local FILTER = [[
    owner:SetAttribute("xiv-target-next", self:GetAttribute("xiv-next"))
    owner:SetAttribute("xiv-target-prev", self:GetAttribute("xiv-prev"))
    owner:SetAttribute("xiv-target-next-harm", self:GetAttribute("xiv-next-harm"))
    owner:SetAttribute("xiv-target-prev-harm", self:GetAttribute("xiv-prev-harm"))
    owner:SetAttribute("xiv-target-next-help", self:GetAttribute("xiv-next-help"))
    owner:SetAttribute("xiv-target-prev-help", self:GetAttribute("xiv-prev-help"))
    owner:SetAttribute("xiv-filter", self:GetAttribute("xiv-index"))
    owner:SetAttribute("xiv-hand", 1)
    return false
]]

local TICK = [[
    if newstate ~= "idle" then
        return
    end
    local left = (self:GetAttribute("xiv-flick-ticks") or 0) - 1
    if left > 0 then
        self:SetAttribute("xiv-flick-ticks", left)
        self:SetAttribute("state-xivnavtick", "tick")
        return
    end
    self:SetAttribute("xiv-flick-ticks", nil)
    self:SetAttribute("xiv-flick", nil)
]]

function nav.showFilter()
    local header = nav.header
    local filter = nav.FILTERS[header:GetAttribute("xiv-filter")]
    if not xiv.setting("nav") or not filter then
        xiv.ParameterBar.setFilter(nil)
        return
    end
    local key = nil
    if header:GetAttribute("xiv-hand") then
        key = xiv.Controls.keyOf(xiv.Controls.first(filter.action))
    end
    xiv.ParameterBar.setFilter(filter.name, xiv.Weapon.drawn, key)
end

local function onAttribute(header, name, value)
    if name == "xiv-pick" then
        xiv.Log.add("nav-pick", value and (header:GetAttribute("xiv-u-" .. value) or "sample") or "dropped")
        xiv.Party.update()
        xiv.Arrow.updatePick()
    elseif name == "xiv-test" then
        xiv.Party.update()
    elseif name == "xiv-filter" then
        nav.showFilter()
    elseif name == "xiv-hand" and value then
        nav.showFilter()
        if not xiv.ParameterBar.showsFilter() then
            UIErrorsFrame:AddMessage(nav.FILTERS[header:GetAttribute("xiv-filter")].label, 1, 1, 1)
        end
    end
end

local function unseen(unit, foe)
    if not UnitExists(unit) or UnitIsDead(unit) or UnitCanAttack("player", unit) ~= foe then
        return false
    end
    local guid = xiv.ask(UnitGUID, unit)
    return guid ~= nil and not nav.seen[guid]
end

local function sideUsedUp()
    if not C_NamePlate.GetNamePlateForUnit("target") and not UnitInParty("target") then
        return false
    end
    local foe = UnitCanAttack("player", "target")
    for index = 1, nav.PLATES do
        if unseen("nameplate" .. index, foe) then
            return false
        end
    end
    for index = 1, nav.PARTY_SIZE do
        if UnitIsVisible("party" .. index) and unseen("party" .. index, foe) then
            return false
        end
    end
    return true
end

local function acts(button, down)
    return down == button:GetAttribute("useOnKeyDown") and not InCombatLockdown()
        and nav.header:GetAttribute("xiv-target-next-harm") ~= nil
end

local function beforeStep(button, _, down)
    if not acts(button, down) then
        return
    end
    local guid = xiv.ask(UnitGUID, "target")
    if not guid then
        nav.header:SetAttribute("xiv-over", nil)
        return
    end

    local dir = button:GetAttribute("xiv-dir")
    local back = dir == "left" or dir == "prev"
    if guid ~= nav.at or back ~= nav.back then
        wipe(nav.seen)
        nav.seen[guid] = true
        nav.looped = false
    end
    nav.back = back

    local over = nav.looped or sideUsedUp()
    if over then
        wipe(nav.seen)
    end
    nav.header:SetAttribute("xiv-over", over and 1 or 0)
end

local function afterStep(button, _, down)
    if not acts(button, down) then
        return
    end
    nav.at = xiv.ask(UnitGUID, "target")
    nav.looped = nav.at ~= nil and nav.seen[nav.at] == true
    if nav.at then
        nav.seen[nav.at] = true
    end
end

local function watchSteps(button)
    button:SetScript("PreClick", beforeStep)
    button:SetScript("PostClick", afterStep)
end

local function makeButton(name, snippet, both)
    local button = CreateFrame("Button", name, nav.header, "SecureActionButtonTemplate")
    if both then
        button:RegisterForClicks("AnyDown", "AnyUp")
    else
        button:RegisterForClicks("AnyDown")
    end
    SecureHandlerWrapScript(button, "OnClick", nav.header, snippet)
    return button
end

function nav.build()
    if nav.built then
        return true
    end
    if InCombatLockdown() then
        return false
    end
    local header = CreateFrame("Frame", "XIVForeverPartyNav", UIParent, "SecureHandlerStateTemplate")
    header:SetAttribute("_onstate-xivnavtick", TICK)
    header:SetAttribute("xiv-bind-pick", BIND_PICK)
    header:SetAttribute("xiv-next-side", NEXT_SIDE)
    nav.header = header
    for _, step in ipairs(nav.STEPS) do
        local button = makeButton(step.name, STEP)
        button:SetAttribute("xiv-dir", step.dir)
        button:SetAttribute("useOnKeyDown", true)
        if step.across then
            watchSteps(button)
        end
    end
    for _, flick in ipairs(nav.FLICKS) do
        local button = makeButton(flick.name, FLICK, true)
        button:SetAttribute("xiv-dir", flick.dir)
        button:SetAttribute("useOnKeyDown", false)
        watchSteps(button)
    end
    for index, filter in ipairs(nav.FILTERS) do
        local button = makeButton(nav.FILTER .. filter.key, FILTER)
        button:SetAttribute("xiv-index", index)
        button:SetAttribute("useOnKeyDown", true)
    end
    makeButton("XIVForeverNavConfirm", CONFIRM):SetAttribute("useOnKeyDown", true)
    makeButton("XIVForeverNavCancel", CANCEL)
    CreateFrame("Button", "XIVForeverNavMod", header, "SecureActionButtonTemplate"):RegisterForClicks("AnyDown")
    RegisterStateDriver(header, "xivnavtick", "idle")
    header:HookScript("OnAttributeChanged", onAttribute)
    nav.built = true
    return true
end

local function drop(header)
    if header:GetAttribute("xiv-pick") then
        header:SetAttribute("xiv-pick", nil)
    end
    ClearOverrideBindings(header)
end

function nav.role()
    return xiv.role()
end

function nav.healer()
    local choice = xiv.setting("navDpad")
    if choice ~= "spec" then
        return choice == "healer"
    end
    return nav.role() == "HEALER"
end

local function keyOrNil(key)
    if key == "" then
        return nil
    end
    return key
end

local function weaponFilter()
    local wanted = xiv.setting(xiv.Weapon.drawn and "filterDrawn" or "filterSheathed")
    for index, filter in ipairs(nav.FILTERS) do
        if filter.key == wanted then
            return index
        end
    end
    return nil
end

local function applyFilter()
    local header = nav.header
    local current = header:GetAttribute("xiv-filter") or nav.DEFAULT_FILTER
    local index = current
    if not header:GetAttribute("xiv-hand") then
        index = weaponFilter() or current
    end
    local button = _G[nav.FILTER .. nav.FILTERS[index].key]
    for _, way in ipairs(nav.WAYS) do
        header:SetAttribute("xiv-target-" .. way, button:GetAttribute("xiv-" .. way))
    end
    header:SetAttribute("xiv-over", nil)
    header:SetAttribute("xiv-filter", index)
end

function nav.weaponChanged()
    if not nav.built or not xiv.setting("nav") then
        return
    end
    if InCombatLockdown() then
        nav.showFilter()
        return
    end
    if weaponFilter() then
        nav.header:SetAttribute("xiv-hand", nil)
    end
    applyFilter()
end

function nav.configure()
    local header = nav.header
    local pad = xiv.Pad
    nav.crossbarOn = xiv.Crossbar.enabled
    header:SetAttribute("xiv-mode", nav.healer() and "healer" or "target")
    header:SetAttribute("xiv-soft", (not xiv.setting("navTargetSelect") and xiv.Crossbar.enabled) and 1 or 0)
    header:SetAttribute("xiv-keep", xiv.setting("navKeep") and 1 or 0)
    header:SetAttribute("xiv-pets", (xiv.setting("navPets") and not xiv.PartyList.skipsPets()) and 1 or 0)
    header:SetAttribute("xiv-raid", xiv.setting("navRaid") and 1 or 0)
    header:SetAttribute("xiv-mod-index", pad.index(pad.NAV_MOD) or 0)
    header:SetAttribute("xiv-confirm", keyOrNil(pad.NAV_CONFIRM))
    header:SetAttribute("xiv-cancel", keyOrNil(pad.NAV_CANCEL))
    header:SetAttribute("xiv-flick-window", nav.FLICK_TICKS)
    for index, filter in ipairs(nav.FILTERS) do
        local button = _G[nav.FILTER .. filter.key]
        local nextText, prevText = xiv.Keybinds.cycle(filter.next), xiv.Keybinds.cycle(filter.prev)
        if filter.nextHarm then
            nextText = nextText .. "\n/targetfriend [noharm]"
            prevText = prevText .. "\n/targetfriend [noharm] 1"
        end
        button:SetAttribute("xiv-next-harm", filter.nextHarm)
        button:SetAttribute("xiv-prev-harm", filter.prevHarm)
        button:SetAttribute("xiv-next-help", filter.nextHelp)
        button:SetAttribute("xiv-prev-help", filter.prevHelp)
        button:SetAttribute("xiv-next", nextText)
        button:SetAttribute("xiv-prev", prevText)
    end
    applyFilter()
end

function nav.roster()
    local members = {}
    local pets = { "pet" }
    local groups = {}
    local mine = nil
    if IsInRaid() then
        for index = 1, nav.RAID_SIZE do
            local unit = "raid" .. index
            local _, _, subgroup = GetRaidRosterInfo(index)
            if xiv.ask(UnitIsUnit, unit, "player") then
                mine = subgroup
            else
                members[#members + 1] = unit
                pets[#pets + 1] = "raidpet" .. index
                groups[unit] = subgroup
            end
        end
        return members, pets, groups, mine
    end
    for index = 1, nav.PARTY_SIZE do
        members[#members + 1] = "party" .. index
        pets[#pets + 1] = "partypet" .. index
    end
    return members, pets, groups, mine
end

function nav.spots()
    local list = {}
    for _, entry in ipairs(xiv.Party.candidates()) do
        local frame = entry.frame
        if entry.unit and frame:IsVisible() then
            local x, y = frame:GetCenter()
            if x then
                local scale = frame:GetEffectiveScale()
                list[#list + 1] = { unit = entry.unit, x = x * scale, y = y * scale }
            end
        end
    end
    return list
end

local function canonical(unit, index)
    if index[unit] then
        return unit
    end
    for name in pairs(index) do
        if xiv.ask(UnitIsUnit, unit, name) then
            return name
        end
    end
    return nil
end

local function axisOf(entries, list)
    local minX, maxX, minY, maxY
    for _, e in ipairs(list) do
        local entry = entries[e]
        if entry.x then
            minX = math.min(minX or entry.x, entry.x)
            maxX = math.max(maxX or entry.x, entry.x)
            minY = math.min(minY or entry.y, entry.y)
            maxY = math.max(maxY or entry.y, entry.y)
        end
    end
    if not minX then
        return nil
    end
    if maxX - minX > maxY - minY then
        return "x"
    end
    return "y"
end

local function placeSelf(entries, members)
    local me = entries[1]
    if me.x then
        return
    end
    local axis = axisOf(entries, members)
    if not axis then
        return
    end
    local count, lo, hi, first = 0, nil, nil, nil
    for _, e in ipairs(members) do
        local entry = entries[e]
        if entry.x then
            local along = axis == "x" and entry.x or entry.y
            count = count + 1
            lo = math.min(lo or along, along)
            hi = math.max(hi or along, along)
            first = first or entry
        end
    end
    local gap = nav.SELF_GAP
    if count > 1 then
        gap = (hi - lo) / (count - 1)
    end
    if axis == "x" then
        me.x, me.y = lo - gap, first.y
        return
    end
    me.x, me.y = first.x, hi + gap
end

local function sortBySpot(entries, list)
    local axis = axisOf(entries, list)
    local order = {}
    for position, e in ipairs(list) do
        order[e] = position
    end
    table.sort(list, function(a, b)
        local ea, eb = entries[a], entries[b]
        if ea.x and eb.x then
            local ka = axis == "x" and ea.x or -ea.y
            local kb = axis == "x" and eb.x or -eb.y
            if ka ~= kb then
                return ka < kb
            end
            local sa = axis == "x" and -ea.y or ea.x
            local sb = axis == "x" and -eb.y or eb.x
            if sa ~= sb then
                return sa < sb
            end
            return order[a] < order[b]
        end
        if ea.x or eb.x then
            return ea.x ~= nil
        end
        return order[a] < order[b]
    end)
end

local function petOf(unit)
    if unit == "player" then
        return "pet"
    end
    local kind, index = string.match(unit, "^(%a-)(%d+)$")
    return kind .. "pet" .. index
end

function nav.sampleLayout(samples)
    local entries = {}
    local party = {}
    for _, sample in ipairs(samples) do
        local frame = sample.frame
        local x, y = frame:GetCenter()
        local scale = frame:GetEffectiveScale()
        entries[#entries + 1] = { unit = sample.unit, sample = sample.sample, x = x * scale, y = y * scale }
        party[#party + 1] = #entries
    end
    return entries, party, {}
end

function nav.layout()
    if xiv.Party.samples then
        return nav.sampleLayout(xiv.Party.samples)
    end
    local members, pets, groups, mine = nav.roster()
    local entries = { { unit = "player" } }
    local index = { player = 1 }
    for _, unit in ipairs(members) do
        entries[#entries + 1] = { unit = unit }
        index[unit] = #entries
    end
    local skip = xiv.PartyList.skipsPets()
    for _, unit in ipairs(pets) do
        entries[#entries + 1] = { unit = unit, pet = skip or not xiv.PartyList.lists(unit) }
        index[unit] = #entries
    end

    for _, spot in ipairs(nav.spots()) do
        local unit = canonical(spot.unit, index)
        local entry = unit and entries[index[unit]]
        if entry and not entry.x then
            entry.x, entry.y = spot.x, spot.y
        end
    end

    local mates = {}
    local others = {}
    for _, unit in ipairs(members) do
        if mine == nil or groups[unit] == mine then
            mates[#mates + 1] = index[unit]
        else
            others[#others + 1] = index[unit]
        end
    end
    placeSelf(entries, mates)

    local party = { 1 }
    for _, e in ipairs(mates) do
        party[#party + 1] = e
    end
    sortBySpot(entries, party)
    local owners = #party
    for k = 1, owners do
        party[#party + 1] = index[petOf(entries[party[k]].unit)]
    end

    local raid = {}
    for group = 1, nav.RAID_GROUPS do
        local bucket = {}
        for _, e in ipairs(others) do
            if groups[entries[e].unit] == group then
                bucket[#bucket + 1] = e
            end
        end
        sortBySpot(entries, bucket)
        for _, e in ipairs(bucket) do
            raid[#raid + 1] = e
        end
    end
    for _, e in ipairs(others) do
        if not groups[entries[e].unit] then
            raid[#raid + 1] = e
        end
    end
    return entries, party, raid
end

local function writeList(header, prefix, list)
    local old = header:GetAttribute("xiv-" .. prefix .. "n") or 0
    for k, e in ipairs(list) do
        header:SetAttribute("xiv-" .. prefix .. "-" .. k, e)
    end
    for k = #list + 1, old do
        header:SetAttribute("xiv-" .. prefix .. "-" .. k, nil)
    end
    header:SetAttribute("xiv-" .. prefix .. "n", #list)
end

function nav.write(entries, party, raid)
    local header = nav.header
    local old = header:GetAttribute("xiv-n") or 0
    for e, entry in ipairs(entries) do
        header:SetAttribute("xiv-u-" .. e, entry.unit)
        header:SetAttribute("xiv-s-" .. e, entry.sample)
        header:SetAttribute("xiv-pet-" .. e, entry.pet and 1 or nil)
        header:SetAttribute("xiv-x-" .. e, entry.x)
        header:SetAttribute("xiv-y-" .. e, entry.y)
    end
    for e = #entries + 1, old do
        header:SetAttribute("xiv-u-" .. e, nil)
        header:SetAttribute("xiv-s-" .. e, nil)
        header:SetAttribute("xiv-pet-" .. e, nil)
        header:SetAttribute("xiv-x-" .. e, nil)
        header:SetAttribute("xiv-y-" .. e, nil)
    end
    header:SetAttribute("xiv-n", #entries)
    writeList(header, "p", party)
    writeList(header, "r", raid)
    header:SetAttribute("xiv-spatial", entries[1].x and 1 or nil)
    header:SetAttribute("xiv-last", nil)
    header:SetAttribute("xiv-test", nil)
end

local function entryOf(header, unit)
    if not xiv.ask(UnitExists, unit) then
        return nil
    end
    for e = 1, header:GetAttribute("xiv-n") or 0 do
        if not header:GetAttribute("xiv-s-" .. e) and xiv.ask(UnitIsUnit, unit, header:GetAttribute("xiv-u-" .. e)) then
            return e
        end
    end
    return nil
end

function nav.follow()
    if not nav.built or InCombatLockdown() then
        return
    end
    local header = nav.header
    header:SetAttribute("xiv-facing", entryOf(header, "softfriend"))

    local targeted = entryOf(header, "target")
    if targeted then
        header:SetAttribute("xiv-last", targeted)
    end
end

function nav.wrapPresses()
    local crossbar = xiv.Crossbar
    if nav.wrapped or not crossbar.built then
        return
    end
    for index = 1, crossbar.SLOTS do
        SecureHandlerWrapScript(_G["XIVForeverPress" .. index], "OnClick", nav.header, PRESS, PRESS_AFTER)
    end
    nav.wrapped = true
end

function nav.keys()
    local pad = xiv.Pad
    local keys = {}
    for _, step in ipairs(nav.STEPS) do
        if pad[step.key] ~= "" then
            keys[pad[step.key]] = step.name
        end
    end
    if xiv.setting("navRaid") and pad.NAV_MOD ~= "" and IsInRaid() then
        if not xiv.AutoRun.claims(pad.NAV_MOD) then
            for _, key in ipairs(pad.allVariants(pad.NAV_MOD)) do
                keys[key] = "XIVForeverNavMod"
            end
        end
        local prefix = pad.modifierOf(pad.NAV_MOD)
        if prefix and pad.NAV_LEFT ~= "" and pad.NAV_RIGHT ~= "" then
            keys[prefix .. "-" .. pad.NAV_LEFT] = "XIVForeverNavLeft"
            keys[prefix .. "-" .. pad.NAV_RIGHT] = "XIVForeverNavRight"
        end
    end
    if nav.header:GetAttribute("xiv-mode") == "healer" then
        for _, flick in ipairs(nav.FLICKS) do
            if pad[flick.key] ~= "" then
                keys[pad[flick.key]] = flick.name
            end
        end
    end
    return keys
end

function nav.refresh()
    if InCombatLockdown() then
        nav.pending = true
        return false
    end
    nav.pending = false
    nav.build()
    drop(nav.header)
    if not xiv.setting("nav") then
        xiv.Binds.release(nav.CLAIM)
        nav.showFilter()
        return true
    end
    nav.configure()
    nav.write(nav.layout())
    nav.follow()
    nav.wrapPresses()
    xiv.Binds.claim(nav.CLAIM, nav.keys(), true)
    return true
end

function nav.pick()
    if not nav.built then
        return nil
    end
    local index = nav.header:GetAttribute("xiv-pick")
    if not index then
        return nil
    end
    return nav.header:GetAttribute("xiv-u-" .. index)
end

function nav.pickSample()
    if not nav.built then
        return nil
    end
    local index = nav.header:GetAttribute("xiv-pick")
    if not index then
        return nil
    end
    return nav.header:GetAttribute("xiv-s-" .. index)
end

function nav.sampleTarget()
    if not nav.built then
        return nil
    end
    local index = nav.header:GetAttribute("xiv-test")
    if not index or UnitExists("target") then
        return nil
    end
    return nav.header:GetAttribute("xiv-s-" .. index)
end

function nav.describe()
    local header = nav.header
    local lines = {
        (xiv.setting("nav") and "on" or "off") .. ", mode " .. tostring(header:GetAttribute("xiv-mode"))
            .. ", soft " .. tostring(header:GetAttribute("xiv-soft")) .. ", spatial " .. tostring(header:GetAttribute("xiv-spatial"))
            .. ", pick " .. tostring(nav.pick()) .. ", Auto-Run button " .. tostring(header:GetAttribute("xiv-mod-index")),
    }
    local party = {}
    for k = 1, header:GetAttribute("xiv-pn") or 0 do
        party[#party + 1] = header:GetAttribute("xiv-u-" .. header:GetAttribute("xiv-p-" .. k))
    end
    lines[#lines + 1] = "party list: " .. table.concat(party, " ")
    local raid = {}
    for k = 1, header:GetAttribute("xiv-rn") or 0 do
        raid[#raid + 1] = header:GetAttribute("xiv-u-" .. header:GetAttribute("xiv-r-" .. k))
    end
    lines[#lines + 1] = "raid list: " .. table.concat(raid, " ")
    local spots = {}
    for e = 1, header:GetAttribute("xiv-n") or 0 do
        local x = header:GetAttribute("xiv-x-" .. e)
        if x then
            spots[#spots + 1] = header:GetAttribute("xiv-u-" .. e) .. "@" .. math.floor(x) .. "," .. math.floor(header:GetAttribute("xiv-y-" .. e))
        end
    end
    lines[#lines + 1] = "frames: " .. table.concat(spots, " ")
    lines[#lines + 1] = xiv.Binds.describe()
    return lines
end

local function relayout()
    if xiv.setting("nav") then
        nav.refresh()
    end
end

local function crossbarChanged()
    if xiv.Crossbar.enabled == nav.crossbarOn and (nav.wrapped or not xiv.Crossbar.built) then
        return
    end
    relayout()
end

hooksecurefunc(xiv.Party, "scan", relayout)

xiv.Crossbar.onChange(crossbarChanged)

xiv.Weapon.watch(nav.weaponChanged)

xiv.on("PLAYER_LOGIN", function()
    nav.refresh()
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if nav.pending then
        nav.refresh()
        return
    end
    nav.follow()
end)

xiv.on("PLAYER_TARGET_CHANGED", nav.follow)

xiv.on("PLAYER_SOFT_FRIEND_CHANGED", nav.follow)

xiv.on("TRAIT_CONFIG_LIST_UPDATED", relayout)

xiv.on("TRAIT_CONFIG_UPDATED", relayout)

xiv.on("PLAYER_TALENT_UPDATE", relayout)

xiv.on("ACTIVE_TALENT_GROUP_CHANGED", relayout)

xiv.on("GAME_PAD_CONNECTED", relayout)

xiv.on("UNIT_PET", function(_, unit)
    if unit == "player" then
        relayout()
    end
end)

local function heldByWindow(game, key)
    return key ~= nil and game[xiv.Pad.baseKey(key)] ~= nil
end

xiv.Binds.onCommit(function(game)
    local header = nav.header
    if not nav.built or not header:GetAttribute("xiv-pick") then
        return
    end
    if heldByWindow(game, header:GetAttribute("xiv-confirm")) or heldByWindow(game, header:GetAttribute("xiv-cancel")) then
        return
    end
    SecureHandlerExecute(header, [[self:RunAttribute("xiv-bind-pick")]])
end)
