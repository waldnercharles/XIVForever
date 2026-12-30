local dir = arg[1]
local failed = false

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

local xiv = {}
assert(loadfile(dir .. "/TalentCode.lua"))("XIVForever", xiv)
local code = xiv.TalentCode

local head = { version = 2, spec = 1484, hash = {} }
for index = 1, code.HASH do
    head.hash[index] = (index * 37) % 256
end

local most = { 5, 5, 3, 2, 2, 1, 5, 3, 1, 5, 2, 3 }
local ranks = { 5, 0, 1, 2, 0, 1, 4, 3, 0, 0, 1, 2 }
local nodes = {}
for index, limit in ipairs(most) do
    nodes[index] = { rank = ranks[index], most = limit }
end

local text = code.write(head, nodes)
local readHead, readRanks = code.read(text, nodes)
eq("version", readHead.version, 2)
eq("spec", readHead.spec, 1484)
eq("hash", table.concat(readHead.hash, " "), table.concat(head.hash, " "))
eq("ranks", table.concat(readRanks, " "), table.concat(ranks, " "))
eq("spaces are skipped", table.concat(select(2, code.read(" " .. text .. "\n", nodes)), " "), table.concat(ranks, " "))

eq("nothing", code.read("", nodes), nil)
eq("cut short", code.read(string.sub(text, 1, #text - 3), nodes), nil)
eq("not a build", code.read("hello, world!", nodes), nil)

local game = "CwcBpUhv2/yOLN4UI7kXaviD2CAYmZmZmZmBAAAMD"
local gameHead = code.read(game, {})
eq("the game's version", gameHead.version, 2)
eq("the game's text, written again", string.sub(code.write(gameHead, {}), 1, 25), string.sub(game, 1, 25))

local choice = code.write(head, {})
eq("only a head", #choice, math.ceil((code.VERSION + code.SPEC + code.BYTE * code.HASH) / code.BITS))

if failed then
    os.exit(1)
end
print("talent_code_test ok")
