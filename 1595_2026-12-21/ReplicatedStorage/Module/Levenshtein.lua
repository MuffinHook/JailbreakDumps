return function(str, str2)
    local count = string.len(str)
    local length = string.len(str2)
    local t1 = {}

    if count == 0 then
        return length
    end

    if length == 0 then
        return count
    end

    if str == str2 then
        return 0
    end

    for i = 0, count do
        t1[i] = {}
        t1[i][0] = i
    end

    for i = 0, length do
        t1[0][i] = i
    end

    for i = 1, count do
        for j = 1, length do
            local v1 = if str:byte(i) == str2:byte(j) then 0 else 1

            t1[i][j] = math.min(t1[i - 1][j] + 1, t1[i][j - 1] + 1, t1[i - 1][j - 1] + v1)
        end
    end

    return t1[count][length]
end
