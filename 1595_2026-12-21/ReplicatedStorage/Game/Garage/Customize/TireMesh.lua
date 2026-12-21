local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Joint = require(ReplicatedStorage.Std.Joint)
local TireSticker = require(ReplicatedStorage.Game.Garage.Customize.TireSticker)
local Rim = require(ReplicatedStorage.Game.Garage.Customize.Rim)
local StoreData = require(ReplicatedStorage.Game.Garage.StoreData)
local t1 = {
    Trailblazer = true,
    BlackWidow = true,
    Semi = true
}

return function(t2, vehicle, p1)
    local Model = vehicle.Model

    if not t2 then
        t2 = {
            Name = "Classic"
        }
    end

    local child = ReplicatedStorage.Resource.TireMesh:FindFirstChild(t2.Name)

    if not child then
        error("Could not find tire mesh: " .. t2.Name)
    end

    local function updateWheelModel(parent)
        local TireMesh = parent:FindFirstChild("TireMesh")

        if TireMesh then
            TireMesh:Destroy()
        end

        local PrimaryPart = parent.PrimaryPart

        if not PrimaryPart then
            print(parent:GetFullName())
            print(parent:GetChildren())
            error("Vehicle wheel model is missing `Wheel` part as PrimaryPart")
        end

        local current = PrimaryPart
        local Engine

        repeat
            current = current.Parent
            Engine = current:FindFirstChild("Engine")
        until Engine ~= nil

        local v1

        if v1 == nil then
            v1 = if not (Engine.CFrame:PointToObjectSpace(PrimaryPart.Position).X < -1) then false else true
        end

        local clone = child:Clone()

        clone.Size = parent.PrimaryPart.Size
        clone.Name = "TireMesh"
        clone.Anchored = false
        clone.CanCollide = false
        clone.CanQuery = false
        clone.CanTouch = false
        clone.Massless = true
        clone.Parent = parent

        local InnerWheelScale = parent:FindFirstChild("InnerWheelScale")

        if not InnerWheelScale then
            InnerWheelScale = Instance.new("Vector3Value")
            InnerWheelScale.Name = "InnerWheelScale"
            InnerWheelScale.Parent = parent
        end

        InnerWheelScale.Value = t2.InnerWheelScale or Vector3.new(1, t2.InnerWheelPct or 0.7, t2.InnerWheelPct or 0.7)

        local c1 = CFrame.Angles(0, 0, 0)

        if not v1 then
            c1 = CFrame.Angles(0, 3.141592653589793, 0)
        end

        if Model:FindFirstChild("BoundingBox").Anchored then
            clone.Anchored = true
            clone.CFrame = PrimaryPart.CFrame * c1
        else
            local joint = Joint.BlankWeld(clone, PrimaryPart)

            joint.C1 = c1
            joint.Parent = clone
        end

        if t1[vehicle.Make] and parent.Name:find("Back") then
            for i = 1, 2 do
                local part = Instance.fromExisting(clone)

                part.Name = "Dual" .. i
                part.Size *= Vector3.new(0.5, 1, 1)

                local v2 = part.Size.X * (if i == 1 then -1 else 1) / 2

                part.CFrame = clone.CFrame * CFrame.new(v2, 0, 0)
                part.Parent = clone
                Joint.Weld(part, clone)
            end

            clone.Transparency = 1
        end
    end

    if Model:FindFirstChild("WheelModels") then
        for _, child2 in Model.WheelModels:GetChildren() do
            if child2:IsA("Model") then
                updateWheelModel(child2)
            end
        end
    else
        for _, descendant in Model:GetDescendants() do
            if descendant:IsA("Model")
                and descendant.Name:sub(1, 5) == "Wheel"
                and descendant.Name ~= "Wheels"
                and descendant.Name ~= "WheelModels" then
                updateWheelModel(descendant)
            end
        end
    end

    if p1 then
        if p1.TireSticker then
            TireSticker(StoreData.GetItemByName("TireSticker", p1.TireSticker), vehicle)
        end

        if p1.Rim then
            Rim(StoreData.GetItemByName("Rim", p1.Rim), vehicle, p1)
        end
    end
end
