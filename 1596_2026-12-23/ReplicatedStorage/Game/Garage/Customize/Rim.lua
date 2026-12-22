local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Joint = require(ReplicatedStorage.Std.Joint)
local WheelColor = require(script.Parent.WheelColor)
local StoreData = require(ReplicatedStorage.Game.Garage.StoreData)
local cframe = CFrame.new()

local function getRimAndCf(model, model2, rims, p1: boolean?)
    local PrimaryPart = model2.PrimaryPart

    if not PrimaryPart then
        print(model2:GetFullName())
        print(model2:GetChildren())
        error("Vehicle wheel model is missing `Wheel` part as PrimaryPart")
    end

    local current = PrimaryPart
    local Engine

    repeat
        current = current.Parent
        Engine = current:FindFirstChild("Engine")
    until Engine ~= nil

    if p1 == nil then
        p1 = if not (Engine.CFrame:PointToObjectSpace(PrimaryPart.Position).X < -1) then false else true
    end

    local Value = Vector3.new(1, 1, 1)
    local v1 = model2:FindFirstChild("InnerWheelPct") or model:FindFirstChild("InnerWheelPct")

    if v1 then
        Value = Vector3.new(1, v1.Value, v1.Value)
    end

    local v2 = model2:FindFirstChild("InnerWheelScale") or model:FindFirstChild("InnerWheelScale")

    if v2 then
        Value = v2.Value
    end

    local Name = rims.Name
    local child = ReplicatedStorage.Resource.Rims:FindFirstChild(Name)
    local Size = child.Size

    if not child then
        error("No rim exists under requested name")
    end

    local clone = child:Clone()

    clone.Name = "Rim"
    clone:SetAttribute("RimName", Name)
    clone.Massless = true
    clone.CanCollide = false
    clone.Size = PrimaryPart.Size

    if clone:FindFirstChildOfClass("Sound") then
        clone:FindFirstChildOfClass("Sound"):Play()
    end

    local OffsetXPct = rims.OffsetXPct or 0
    local OffsetRadiusPct = rims.OffsetRadiusPct or 0
    local X = PrimaryPart.Size.X
    local v3 = X * OffsetXPct
    local x = math.max(X + v3, 0.01)
    local v4 = PrimaryPart.Size.Y * 0.25 + PrimaryPart.Size.Z * 0.25
    local _ = clone.Size.Y * 0.25 + clone.Size.Z * 0.25
    local v5 = v4 * (1 + OffsetRadiusPct)

    clone.Size = Vector3.new(x, v5 * 2, v5 * 2) * Value

    if Value.X <= 0.02 or Value.Y <= 0.02 or Value.Z <= 0.02 then
        clone.Transparency = 1
    end

    local v6 = clone.Size / Size

    for _, descendant in clone:GetDescendants() do
        if descendant:IsA("Attachment") then
            descendant.Position *= v6
        elseif descendant:IsA("ParticleEmitter") then
            local Keypoints = descendant.Size.Keypoints
            local t3 = {}

            for _, keypoint in ipairs(Keypoints) do
                local v8 = NumberSequenceKeypoint.new(keypoint.Time, keypoint.Value * clone.Size.Y / Size.Y)

                table.insert(t3, v8)
            end

            descendant.Size = NumberSequence.new(t3)
        end
    end

    local cframe2 = CFrame.new()

    if not p1 then
        cframe2 *= CFrame.Angles(0, 3.141592653589793, 0)
    end

    local v7 = cframe2 * CFrame.new(x * 0.5 - X * 0.5 - v3 - 0.01, 0, 0) * CFrame.Angles(0, 3.141592653589793, 0)

    if rims.FlipY then
        v7 *= CFrame.Angles(0, 3.141592653589793, 0)
    end

    local BoundingBox = model:FindFirstChild("BoundingBox")

    if not (BoundingBox and BoundingBox.Anchored) then
        clone.Anchored = false
        Joint.CustomWeld(clone, PrimaryPart, cframe, v7)

        return clone
    end

    clone.Anchored = true

    if model2.Name == "WheelExtra" then
        clone.CFrame = PrimaryPart.CFrame * v7
    else
        local localPoint = Engine.CFrame:PointToObjectSpace(PrimaryPart.Position)

        clone.CFrame = Engine.CFrame * CFrame.new(localPoint) * v7
    end

    return clone
end

local t1 = {}

t1.Chassis = {}

local function setChassisRim(parent, p2, rims)
    if not parent then
        return
    end

    local Rim = parent:FindFirstChild("Rim")

    if Rim then
        Rim:Destroy()
    end

    getRimAndCf(p2.Model, parent, rims).Parent = parent
end

function t1.Chassis.SetRims(p3, rims)
    for _, descendant in p3.Model:GetDescendants() do
        if descendant:IsA("Model")
            and descendant.Name:sub(1, 5) == "Wheel"
            and descendant.Name ~= "Wheels"
            and descendant then
            local Rim = descendant:FindFirstChild("Rim")

            if Rim then
                Rim:Destroy()
            end

            getRimAndCf(p3.Model, descendant, rims).Parent = descendant
        end
    end
end

t1.Motorcycle = {}

local function setMotorcycleRim(parent, p4, rims)
    local RimLeft = parent:FindFirstChild("RimLeft")

    if RimLeft then
        RimLeft:Destroy()
    end

    local RimRight = parent:FindFirstChild("RimRight")

    if RimRight then
        RimRight:Destroy()
    end

    local rimAndCf = getRimAndCf(p4.Model, parent, rims, true)

    rimAndCf.Name = "RimLeft"
    rimAndCf.Parent = parent

    local rimAndCf2 = getRimAndCf(p4.Model, parent, rims, false)

    rimAndCf2.Name = "RimRight"
    rimAndCf2.Parent = parent
end

function t1.Motorcycle.SetRims(p5, rims)
    for _, child in p5.Model.WheelModels:GetChildren() do
        if child:IsA("Model") then
            setMotorcycleRim(child, p5, rims)
        end
    end
end

t1.DuneBuggy = {}

local t2 = {}

t2.BackLeft = true
t2.BackRight = true
t2.FrontLeft = true
t2.FrontRight = true

function t1.DuneBuggy.SetRims(p6, rims)
    for _, child in p6.Model.WheelModels:GetChildren() do
        if t2[child.Name] and child then
            local Rim = child:FindFirstChild("Rim")

            if Rim then
                Rim:Destroy()
            end

            getRimAndCf(p6.Model, child, rims).Parent = child
        end
    end
end

local function SetRimsRaw(p7, make, model, p8)
    if t1[p7] then
        t1[p7].SetRims({
            Type = p7,
            Make = make,
            Model = model
        }, p8)
    end
end

return function(p9, vehicle, p10)
    local Type = vehicle.Type
    local Make = vehicle.Make
    local Model = vehicle.Model

    if p9 then
        SetRimsRaw(Type, Make, Model, p9)
    else
        SetRimsRaw(
            Type,
            Make,
            Model,
            StoreData.GetItemByName("Rim", "Blade") or {
                Name = "Blade"
            }
        )
    end

    if p10 then
        local t4

        if p10.WheelColor then
            t4 = {}
            t4.Name = p10.WheelColor

            if not t4 then
                t4 = nil
            end
        else
            t4 = nil
        end

        WheelColor(t4, vehicle, p10)
    end
end
