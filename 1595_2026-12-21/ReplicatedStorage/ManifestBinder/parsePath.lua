local function parsePath(path)
    local parts = string.split(path, "/")

    for i = #parts, 1, -1 do
        if parts[i] == "" then
            table.remove(parts, i)
        end
    end

    return parts
end

return parsePath
