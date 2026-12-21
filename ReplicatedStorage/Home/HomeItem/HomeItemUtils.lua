local HomeItemUtils = {}

local function isPointInPrism(prism, cframe, p1)
    local v1 = cframe:pointToObjectSpace(prism) + p1 * 0.5

    return v1.x >= 0 and v1.x <= p1.x and v1.y >= 0 and v1.y <= p1.y and v1.z >= 0 and v1.z <= p1.z
end

function HomeItemUtils.isWithinBounds(bounds, p2, list)
    local Size = bounds.Size

    for i = -4, 4 do
        for j = -4, 4 do
            local x = i / 4
            local z = j / 4
            local v2 = p2 * (Vector3.new(x, -1, z) * Size * 0.5)
            local v3 = false

            for _, value in ipairs(list) do
                local PlacementPrism, PlacementPrism2 = value:GetPlacementPrism()
                local v4 = PlacementPrism2 * 1.001
                local v5 = PlacementPrism:pointToObjectSpace(v2) + v4 * 0.5

                if v5.x >= 0 and v5.x <= v4.x and v5.y >= 0 and v5.y <= v4.y and v5.z >= 0 and v5.z <= v4.z then
                    v3 = true
                    break
                end
            end

            if not v3 then
                return false
            end
        end
    end

    return true
end

return HomeItemUtils
