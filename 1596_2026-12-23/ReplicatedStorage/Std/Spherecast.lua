local Spherecast = {}

function Spherecast.collidable(position: vector, radius: number, direction: vector, length: number, raycastParams, p1: ((...any) -> ...any)?)
    assert(position, "missing position")
    assert(direction.Magnitude - 1 <= 0.001, "direction is not unit length")
    assert(length > 0, "length is not non zero")
    assert(radius > 0, "radius is not non zero")

    if not raycastParams then
        raycastParams = RaycastParams.new()
    end

    if not raycastParams then
        return
    end

    local FilterDescendantsInstances = raycastParams.FilterDescendantsInstances
    local n1 = 0
    local raycastResult

    while length >= 0.001 and n1 <= 10 do
        raycastResult = workspace:Spherecast(position, radius, direction * length, raycastParams)

        if not raycastResult then
            break
        end

        if p1 then
            if p1(raycastResult.Instance) then
                break
            end
        elseif raycastResult.Instance.CanCollide then
            break
        end

        table.insert(FilterDescendantsInstances, raycastResult.Instance)
        raycastParams.FilterDescendantsInstances = FilterDescendantsInstances
        n1 += 1
    end

    return raycastResult
end

return Spherecast
