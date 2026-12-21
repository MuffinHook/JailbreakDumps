return function(p1, p2)
    return function(p3, p4)
        if p3 == nil then
            p3 = p1
        end

        local v1 = p2[p4.type]

        if v1 then
            return v1(p3, p4)
        end

        return p3
    end
end
