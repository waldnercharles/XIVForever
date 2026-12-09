local path = assert(arg[1], "usage: luajit tools/event_log.lua <WTF/Account/<account>/SavedVariables/XIVForever.lua> [count]")
local count = tonumber(arg[2])
dofile(path)
local store = assert(XIVForeverLog, "no XIVForeverLog in " .. path)

local order = {}
for back = store.size - 1, 0, -1 do
    local index = (store.head - back - 1) % store.size + 1
    if store.k[index] then
        order[#order + 1] = index
    end
end

local first = count and math.max(1, #order - count + 1) or 1
for n = first, #order do
    local index = order[n]
    local value = store.v[index]
    print(string.format("%10.3f  %-10s %s", store.t[index], store.k[index], value == nil and "" or tostring(value)))
end
