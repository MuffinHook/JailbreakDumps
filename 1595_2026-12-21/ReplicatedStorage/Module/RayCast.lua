local new = Ray.new
local FindPartOnRay = workspace.FindPartOnRay
local FindPartOnRayWithIgnoreList = workspace.FindPartOnRayWithIgnoreList

local function RayIgnoreNonCollideSpecial(p1, p2, p3, p4, list, p5, p6, p7)
    if p5 then
        assert(not p7)
    end

    if list then
        list = if type(list) == "table" then table.clone(list) else { list }
    else
        list = {}
    end

    p4 = true

    local n1 = 0
    local hit
    local position = p1
    local normal = -p2
    local material

    while p3 > 0.01 do
        if n1 >= 5 then
            return nil, position, normal, material
        end

        local ray = new(p1, p2 * p3)

        if p4 then
            hit, position, normal, material = FindPartOnRayWithIgnoreList(workspace, ray, list, false, not p6)
        else
            hit, position, normal, material = FindPartOnRay(workspace, ray, list, false, not p6)
        end

        local distance = (p1 - position).Magnitude

        if hit then
            if not p5 then
                if not p7 and hit.CanCollide or p7 and p7(hit) then
                    return hit, position, normal, material
                end

                table.insert(list, hit)
            else
                return hit, position, normal, material
            end
        else
            p1 = position
            p3 -= distance
        end

        n1 += 1
    end

    return hit, position, normal, material
end

return {
    RayIgnoreNonCollide = function(p8, p9, p10, list, p11, p12, p13)
        return RayIgnoreNonCollideSpecial(p8, p9, p10, false, list, p11, p12, p13)
    end,
    RayIgnoreNonCollideWithIgnoreList = function(p14, p15, p16, list, p17, p18, p19)
        return RayIgnoreNonCollideSpecial(p14, p15, p16, true, list, p17, p18, p19)
    end
}
