local root = arg[1]
local locale = "enUS"
GetLocale = function() return locale end

local failed = 0
local function check(name, ok)
    print((ok and "ok   " or "FAIL ") .. name)
    failed = failed + (ok and 0 or 1)
end

local LOCALES = { "deDE", "frFR", "esES", "esMX", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" }

local function load(name)
    locale = name
    local ns = {}
    assert(loadfile(root .. "/Words.lua"))("XIVForever", ns)
    for _, language in ipairs(LOCALES) do
        assert(loadfile(root .. "/Locales/" .. language .. ".lua"))("XIVForever", ns)
    end
    return ns
end

local file = assert(io.open(root .. "/Schema.lua"))
local source = file:read("*a")
file:close()

file = assert(io.open(root .. "/Dialogue.lua"))
local options = file:read("*a")
file:close()

local pages, tabs = {}, {}
for page in string.gmatch(source, '{ label = tr%("([^"]+)"%), short = ') do
    pages[#pages + 1] = page
end
for page, label in string.gmatch(source, 'page = tr%("([^"]+)"%), label = tr%("([^"]+)"%)') do
    tabs[page] = tabs[page] or {}
    table.insert(tabs[page], label)
end
check("the settings have their pages and tabs", #pages > 5 and tabs[pages[1]] and #tabs[pages[2]] > 5)

local function distinct(ns, list)
    local seen = {}
    for _, english in ipairs(list) do
        local shown = ns.text(english)
        if seen[shown] then
            return false
        end
        seen[shown] = true
    end
    return true
end

local english = load("enUS")
check("English loads no other words", next(english.words) == nil)
check("a string without words shows as it is", english.text("Move") == "Move")
check("numbered places take their values", english.text("%2 of %1", 5, 3) == "3 of 5")
check("a value with a percent sign stays whole", english.text("size %1.", "50%2") == "size 50%2.")
check("a value that ends its own sentence adds no second stop", english.text("Default: %1.", "Вкл.") == "Default: Вкл."
    and english.text("Default: %1.", "On") == "Default: On.")
check("a second meaning falls back to the word itself", english.sense("Move", "cursor") == "Move")
check("capitals reach accents", english.capitals("Général ñ œuvre") == "GÉNÉRAL Ñ ŒUVRE")
check("and Cyrillic", english.capitals("Ещё эффекты щит") == "ЕЩЁ ЭФФЕКТЫ ЩИТ")
check("a sharp s becomes two", english.capitals("Größe") == "GRÖSSE")
check("and leave other scripts alone", english.capitals("단축바 热键栏 ×2") == "단축바 热键栏 ×2")

for _, name in ipairs(LOCALES) do
    local ns = load(name)
    local count = 0
    for _ in pairs(ns.words) do
        count = count + 1
    end
    check(name .. " has its words", count > 2000)
    check(name .. " tells its pages apart", distinct(ns, pages))
    local apart = true
    for _, page in ipairs(pages) do
        apart = apart and distinct(ns, tabs[page] or {})
    end
    check(name .. " tells the tabs of a page apart", apart)
    local broken = nil
    for key, shown in pairs(ns.words) do
        local plain = string.match(key, "^(.-)@%a+$") or key
        for number in string.gmatch(plain, "%%%d") do
            if not string.find(shown, number, 1, true) then
                broken = key
            end
        end
    end
    local lost = nil
    for _, option in pairs(ns.phrases) do
        if not string.find(options, '"' .. option .. '"', 1, true) then
            lost = option
        end
    end
    check(name .. " knows the shops and guards by our names: " .. tostring(lost), lost == nil and next(ns.phrases) ~= nil)
    check(name .. " keeps every value: " .. tostring(broken), broken == nil)
end
check("Mexico starts from Spain's words", load("esMX").text("Yes") == load("esES").text("Yes"))

os.exit(failed == 0 and 0 or 1)
