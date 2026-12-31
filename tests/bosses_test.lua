local dir = arg[1]
local LOCALES = { "deDE", "frFR", "esES", "esMX", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" }

local failed = false
local function check(name, ok)
    print((ok and "ok   " or "FAIL ") .. name)
    failed = failed or not ok
end

local ns = {}
local function load(name)
    assert(loadfile(dir .. "/" .. name))("XIVForever", ns)
end

load("Bosses.lua")
local english = ns.BOSS_NAMES

local seen, count, twice = {}, 0, false
for _, ids in pairs(ns.BOSSES) do
    assert(#ids > 0)
    for _, id in ipairs(ids) do
        twice = twice or seen[id] == true
        seen[id] = true
        count = count + 1
    end
end
check("no boss is listed twice", not twice)

local function named(names)
    local total = 0
    for id, name in pairs(names) do
        if not seen[id] or name == "" then
            return false
        end
        total = total + 1
    end
    return total == count
end
check("every boss has an English name", named(english))

local toc = assert(io.open(dir .. "/XIVForever.toc")):read("*a")
for _, locale in ipairs(LOCALES) do
    load("BossNames/" .. locale .. ".lua")
    check(locale .. " names every boss", ns.BOSS_NAMES ~= english and named(ns.BOSS_NAMES))
    check(locale .. " loads for its own players only, before the Duty List",
        string.find(toc, "Bosses.lua\n.*BossNames\\" .. locale .. ".lua %[AllowLoadTextLocale " .. locale .. "%]\n.*DutyList.lua") ~= nil)
end

local function runs(map, ...)
    local ids = ns.BOSSES[map]
    for i, name in ipairs({ ... }) do
        if english[ids[i]] ~= name then
            return false
        end
    end
    return true
end
check("The Deadmines in the order you meet them", runs(36, "Rhahk'Zor", "Sneed", "Miner Johnson", "Gilnid"))
check("Sunken Temple lists its dungeon bosses, not the season raid's", #ns.BOSSES[109] == 8)
check("Molten Core ends with Ragnaros", runs(409, "Lucifron", "Magmadar", "Gehennas", "Garr") and #ns.BOSSES[409] == 10
    and english[ns.BOSSES[409][10]] == "Ragnaros")
check("Scholomance leaves out Kormok, who has to be summoned", not seen[3055])

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
