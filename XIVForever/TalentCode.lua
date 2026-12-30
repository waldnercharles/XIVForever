local _, xiv = ...

local code = {}
xiv.TalentCode = code

code.LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
code.BITS = 6
code.VERSION = 8
code.SPEC = 16
code.BYTE = 8
code.HASH = 16
code.RANKS = 6
code.CHOICE = 2

local function newWriter()
    local letters, value, used = {}, 0, 0
    local writer = {}

    function writer.add(width, number)
        for _ = 1, width do
            value = value + number % 2 * 2 ^ used
            number, used = math.floor(number / 2), used + 1
            if used == code.BITS then
                letters[#letters + 1] = string.sub(code.LETTERS, value + 1, value + 1)
                value, used = 0, 0
            end
        end
    end

    function writer.text()
        local rest = used > 0 and string.sub(code.LETTERS, value + 1, value + 1) or ""
        return table.concat(letters) .. rest
    end

    return writer
end

local function newReader(text)
    local values = {}
    for index = 1, #text do
        local at = string.find(code.LETTERS, string.sub(text, index, index), 1, true)
        if not at then
            return nil
        end
        values[index] = at - 1
    end

    local reader = { at = 0, ended = false }
    function reader.take(width)
        local number = 0
        for bit = 0, width - 1 do
            local value = values[math.floor(reader.at / code.BITS) + 1]
            if not value then
                reader.ended = true
                return 0
            end
            number = number + math.floor(value / 2 ^ (reader.at % code.BITS)) % 2 * 2 ^ bit
            reader.at = reader.at + 1
        end
        return number
    end
    return reader
end

function code.write(head, nodes)
    local writer = newWriter()
    writer.add(code.VERSION, head.version)
    writer.add(code.SPEC, head.spec)
    for index = 1, code.HASH do
        writer.add(code.BYTE, head.hash[index])
    end
    for _, node in ipairs(nodes) do
        writer.add(1, node.rank > 0 and 1 or 0)
        if node.rank > 0 then
            writer.add(1, 1)
            writer.add(1, node.rank < node.most and 1 or 0)
            if node.rank < node.most then
                writer.add(code.RANKS, node.rank)
            end
            writer.add(1, 0)
        end
    end
    return writer.text()
end

function code.read(text, nodes)
    local reader = newReader(string.gsub(text, "%s", ""))
    if not reader then
        return nil
    end
    local head, ranks = { version = reader.take(code.VERSION), spec = reader.take(code.SPEC), hash = {} }, {}
    for index = 1, code.HASH do
        head.hash[index] = reader.take(code.BYTE)
    end
    for index, node in ipairs(nodes) do
        ranks[index] = 0
        if reader.take(1) == 1 then
            ranks[index] = 1
            if reader.take(1) == 1 then
                ranks[index] = reader.take(1) == 1 and reader.take(code.RANKS) or node.most
                if reader.take(1) == 1 then
                    reader.take(code.CHOICE)
                end
            end
        end
    end
    if reader.ended then
        return nil
    end
    return head, ranks
end
