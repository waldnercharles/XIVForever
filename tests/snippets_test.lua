local dir = arg[1]
local failed = false
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

local files = {}
local list = io.popen('ls "' .. dir .. '"/*.lua')
for path in list:lines() do
    files[#files + 1] = path
end
list:close()

local count = 0
for _, path in ipairs(files) do
    local source = assert(io.open(path)):read("*a")
    local line = 1
    local at = 1
    while true do
        local start, stop, body = source:find("%[%[(.-)%]%]", at)
        if not start then
            break
        end
        count = count + 1
        local _, lines = source:sub(at, start):gsub("\n", "")
        line = line + lines
        local name = path:match("[^/]+$") .. ":" .. line
        check(name .. " has no function keyword, which the game's secure snippets refuse", body:find("%f[%w_]function%f[^%w_]") == nil)
        local _, inside = body:gsub("\n", "")
        line = line + inside
        at = stop + 1
    end
end
check("found the snippets", count > 10)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
