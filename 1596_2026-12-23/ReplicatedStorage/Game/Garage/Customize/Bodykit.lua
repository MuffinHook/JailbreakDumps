local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Joint = require(ReplicatedStorage.Std.Joint)
local BodykitData = require(ReplicatedStorage.Game.Garage.BodykitData)
local BodykitColor = require(script.Parent.BodykitColor)

local function getDefaultKit(p1)
    local v1 = BodykitData[p1]

    if not v1 then
        return nil
    end

    for _, value in ipairs(v1) do
        if value.Default then
            return value
        end
    end

    return nil
end

return function(p2, vehicle, p3)
    local Model = vehicle.Model
    local BodykitRoot = Model:FindFirstChild("BodykitRoot")

    if not BodykitRoot then
        return true
    end

    local BodykitPart = Model:FindFirstChild("BodykitPart")

    if BodykitPart then
        BodykitPart:Destroy()
    end

    if p2 and not p2.None and p2.Make ~= vehicle.Make then
        local v2 = BodykitData[vehicle.Make]

        if v2 then
            for _, v3 in ipairs(v2) do
                if not v3.Default then
                    continue
                end

                p2 = v3

                if p2 == nil or p2.None then
                    return true
                end

                local Mesh = p2.Mesh
                local child = ReplicatedStorage.Resource.Bodykit:FindFirstChild(Mesh)

                assert(child, "No Bodykit mesh named: " .. tostring(Mesh))
                assert(Model:FindFirstChild("BoundingBox"), "Vehicle missing BoundingBox; cannot place bodykit")

                local clone = child:Clone()

                clone.Name = "BodykitPart"
                clone.Anchored = false
                clone.Massless = true
                clone.CanCollide = false
                clone:PivotTo(BodykitRoot.CFrame)
                clone.Parent = Model
                Joint.Weld(clone, BodykitRoot)

                if p3 and p3.BodykitColor then
                    BodykitColor({
                        Name = p3.BodykitColor
                    }, vehicle, p3)
                end

                return true
            end
        end

        p2 = nil
    end

    if p2 == nil or p2.None then
        return true
    end

    local Mesh = p2.Mesh
    local child = ReplicatedStorage.Resource.Bodykit:FindFirstChild(Mesh)

    assert(child, "No Bodykit mesh named: " .. tostring(Mesh))
    assert(Model:FindFirstChild("BoundingBox"), "Vehicle missing BoundingBox; cannot place bodykit")

    local clone = child:Clone()

    clone.Name = "BodykitPart"
    clone.Anchored = false
    clone.Massless = true
    clone.CanCollide = false
    clone:PivotTo(BodykitRoot.CFrame)
    clone.Parent = Model
    Joint.Weld(clone, BodykitRoot)

    if p3 and p3.BodykitColor then
        BodykitColor({
            Name = p3.BodykitColor
        }, vehicle, p3)
    end

    return true
end
