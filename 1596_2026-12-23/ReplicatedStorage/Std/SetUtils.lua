local SetUtils = {}

function SetUtils.fromArray(list)
    local seen = {}

    for _, value in ipairs(list) do
        seen[value] = true
    end

    return seen
end

function SetUtils.subtract(p1, p2)
    if #p1 ~= 0 then
        error("`first` has nonzero length, is it a set?")
    end

    if #p2 ~= 0 then
        error("`second` has nonzero length, is it a set?")
    end

    local seen = {}

    for key in pairs(p1) do
        if not p2[key] then
            seen[key] = true
        end
    end

    return seen
end

function SetUtils.intersect(p3, p4)
    if #p3 ~= 0 then
        error("`first` has nonzero length, is it a set?")
    end

    if #p4 ~= 0 then
        error("`second` has nonzero length, is it a set?")
    end

    local seen = {}

    for key in pairs(p3) do
        if p4[key] then
            seen[key] = true
        end
    end

    return seen
end

function SetUtils.union(p5, p6)
    if #p5 ~= 0 then
        error("`first` has nonzero length, is it a set?")
    end

    if #p6 ~= 0 then
        error("`second` has nonzero length, is it a set?")
    end

    local seen = {}

    for key in pairs(p5) do
        seen[key] = true
    end

    for key in pairs(p6) do
        seen[key] = true
    end

    return seen
end

function SetUtils.symmetricDiff(p7, p8)
    if #p7 ~= 0 then
        error("`first` has nonzero length, is it a set?")
    end

    if #p8 ~= 0 then
        error("`second` has nonzero length, is it a set?")
    end

    return SetUtils.union(SetUtils.subtract(p7, p8), SetUtils.subtract(p8, p7))
end

function SetUtils.toArray(p9)
    if #p9 ~= 0 then
        error("`set` has nonzero length, is it a set?")
    end

    local t1 = {}

    for key in pairs(p9) do
        t1[#t1 + 1] = key
    end

    return t1
end

return SetUtils
