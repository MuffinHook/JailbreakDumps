local RandomString = {}

function RandomString.varSafe(count)
    local t1 = {}

    for i = 1, count do
        local v1 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"

        if i ~= 1 then
            v1 ..= "012345689"
        end

        local index = math.random(1, #v1)

        table.insert(t1, v1:sub(index, index))
    end

    return table.concat(t1)
end

return RandomString
