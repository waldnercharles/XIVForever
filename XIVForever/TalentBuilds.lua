local _, xiv = ...

local tr = xiv.text

local builds = {}
xiv.TalentBuilds = builds

builds.MOST = 10
builds.LONGEST = 30

local code, T = xiv.TalentCode, xiv.TalentTile
local talents = nil

local function nodes()
    local config, found = talents:GetConfigID(), {}
    for index, id in ipairs(C_Traits.GetTreeNodes(talents:GetTalentTreeID())) do
        local info = C_Traits.GetNodeInfo(config, id)
        found[index] = { id = id, rank = info.ranksPurchased, most = info.maxRanks, info = info }
    end
    return found
end

local function same(one, two)
    for id, rank in pairs(one) do
        if two[id] ~= rank then
            return false
        end
    end
    for id in pairs(two) do
        if not one[id] then
            return false
        end
    end
    return true
end

local function headNow()
    return { version = C_Traits.GetLoadoutSerializationVersion(), spec = PlayerUtil.GetCurrentSpecID(),
        hash = C_Traits.GetTreeHash(talents:GetTalentTreeID()) }
end

local function ordered(found)
    local list = {}
    for _, node in ipairs(found) do
        if node.most > 0 then
            node.tree, node.column, node.row = T.cell(node.info)
            list[#list + 1] = node
        end
    end
    table.sort(list, function(a, b)
        if a.row ~= b.row then
            return a.row < b.row
        elseif a.tree ~= b.tree then
            return a.tree < b.tree
        end
        return a.column < b.column
    end)
    return list
end

function builds.list()
    local db = xiv.db()
    db.talentBuilds = db.talentBuilds or {}
    local class = UnitClassBase("player")
    db.talentBuilds[class] = db.talentBuilds[class] or {}
    return db.talentBuilds[class]
end

function builds.now()
    local ranks = {}
    for _, node in ipairs(nodes()) do
        if node.rank > 0 then
            ranks[node.id] = node.rank
        end
    end
    return ranks
end

function builds.split(ranks)
    local split = { 0, 0, 0 }
    for _, node in ipairs(nodes()) do
        if ranks[node.id] then
            local tree = T.cell(node.info)
            split[tree] = split[tree] + ranks[node.id]
        end
    end
    return split
end

function builds.main(ranks)
    local split, main = builds.split(ranks), 1
    for tree = 2, #split do
        if split[tree] > split[main] then
            main = tree
        end
    end
    return main
end

function builds.twin(ranks)
    for index, build in ipairs(builds.list()) do
        if same(build.ranks, ranks) then
            return index
        end
    end
    return nil
end

local function named(name)
    for _, build in ipairs(builds.list()) do
        if build.name == name then
            return true
        end
    end
    return false
end

local function freeName(ranks)
    local base = talents.treeHeaders[builds.main(ranks)].displayInfo.displayName
    local name, number = base, 1
    while named(name) do
        number = number + 1
        name = base .. " " .. number
    end
    return name
end

function builds.add(ranks)
    local list, twin = builds.list(), builds.twin(ranks)
    if next(ranks) == nil then
        return nil, tr("Spend some points first.")
    elseif twin then
        return twin, tr("You already have this build: %1.", list[twin].name)
    elseif #list >= builds.MOST then
        return nil, tr("You can't have more than %1 builds.", builds.MOST)
    end
    list[#list + 1] = { name = freeName(ranks), ranks = ranks }
    return #list
end

function builds.rename(index, name)
    name = string.match(name, "^%s*(.-)%s*$")
    if name ~= "" then
        builds.list()[index].name = name
    end
end

function builds.replace(index)
    builds.list()[index].ranks = builds.now()
end

function builds.remove(index)
    table.remove(builds.list(), index)
end

function builds.write(index)
    local ranks, found = builds.list()[index].ranks, nodes()
    for _, node in ipairs(found) do
        node.rank = ranks[node.id] or 0
    end
    return code.write(headNow(), found)
end

function builds.read(text)
    local found = nodes()
    local head, ranks = code.read(text, found)
    if not head then
        return nil, LOADOUT_ERROR_BAD_STRING
    elseif head.spec ~= PlayerUtil.GetCurrentSpecID() then
        return nil, LOADOUT_ERROR_WRONG_SPEC
    end
    local build = {}
    for index, node in ipairs(found) do
        if ranks[index] > node.most then
            return nil, LOADOUT_ERROR_BAD_STRING
        elseif ranks[index] > 0 then
            build[node.id] = ranks[index]
        end
    end
    return build
end

local function refusal(ranks)
    if InCombatLockdown() then
        return ERR_NOT_IN_COMBAT
    elseif talents:IsCommitInProgress() then
        return SPELL_FAILED_SPELL_IN_PROGRESS
    elseif not talents:IsActiveTabSelected() then
        return tr("Activate this talent set first.")
    end
    for _, node in ipairs(nodes()) do
        if node.rank > (ranks[node.id] or 0) then
            return tr("You've learned talents this build doesn't have. A class trainer can reset them.")
        end
    end
    return nil
end

function builds.load(index)
    local ranks, config = builds.list()[index].ranks, talents:GetConfigID()
    if not InCombatLockdown() and talents:IsActiveTabSelected() then
        C_Traits.RollbackConfig(config)
    end
    local no = refusal(ranks)
    if no then
        return nil, no
    end

    local wanted, added, left = {}, 0, 0
    for _, node in ipairs(ordered(nodes())) do
        node.rank = (ranks[node.id] or 0) - node.rank
        if node.rank > 0 then
            wanted[#wanted + 1] = node
            left = left + node.rank
        end
    end
    local before = -1
    while before ~= added do
        before = added
        for _, node in ipairs(wanted) do
            while node.rank > 0 and C_Traits.PurchaseRank(config, node.id) do
                node.rank, added, left = node.rank - 1, added + 1, left - 1
            end
        end
    end
    return added, left
end

function builds.setup(frame)
    talents = frame
end
