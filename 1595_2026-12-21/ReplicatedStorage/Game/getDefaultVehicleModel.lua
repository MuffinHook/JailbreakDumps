local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PartUtils = require(ReplicatedStorage.Std.PartUtils)
local Customize = require(ReplicatedStorage.Game.Garage.Customize)

local function getDefaultVehicleModel(vehicleMake, vehicleType)
    assert(vehicleMake ~= nil, "missing vehicle make")
    assert(vehicleType ~= nil, "missing vehicle type")

    if vehicleMake == "MCL36FREE" then
        vehicleMake = "MCL36"
    end

    local child = ReplicatedStorage.Resource.Vehicles:FindFirstChild(vehicleMake)
        or ReplicatedStorage.Resource.Plane:FindFirstChild(vehicleMake)
        or ReplicatedStorage.Resource.Boat:FindFirstChild(vehicleMake)

    if not child then
        error("Could not find vehicle model: " .. vehicleMake)

        return
    end

    local clone = child:Clone()

    for _, descendant in clone:GetDescendants() do
        if descendant:IsA("Model")
            and descendant.Name:sub(1, 5) == "Wheel"
            and descendant.Name ~= "Wheels"
            and descendant.Name ~= "WheelModels" then
            local primaryPart = descendant:FindFirstChild("Wheel") or descendant:FindFirstChild("WheelRoot")

            if not primaryPart then
                print("could not find wheelRoot in", descendant:GetFullName())
            end

            assert(primaryPart ~= nil, "could not find wheelRoot")
            descendant.PrimaryPart = primaryPart
        end
    end

    local WheelModels = clone:FindFirstChild("WheelModels")

    if WheelModels then
        for _, child in WheelModels:GetChildren() do
            if child:IsA("Model") then
                local Wheel = child:FindFirstChild("Wheel")

                if not Wheel then
                    print("could not find tirePart in", child:GetFullName())
                end

                assert(Wheel ~= nil, "could not find tirePart")
                child.PrimaryPart = Wheel
            end
        end
    end

    clone.PrimaryPart = clone.BoundingBox
    clone:SetPrimaryPartCFrame(CFrame.new())

    if clone:FindFirstChild("Spoiler") then
        clone.Spoiler.Transparency = 1
    end

    if clone:FindFirstChild("BodykitRoot") then
        clone.BodykitRoot.Transparency = 1
    end

    if clone:FindFirstChild("PoliceLights") then
        clone.PoliceLights.Transparency = 1
    end

    if vehicleType ~= "Chassis3" then
        local t1 = {
            Make = vehicleMake,
            Type = vehicleType,
            Model = clone
        }

        Customize.Apply({
            Name = "Classic"
        }, "Spoiler", t1)
        Customize.Apply(nil, "Bodykit", t1)
        Customize.Apply({
            Name = "Arachnid"
        }, "Rim", t1)

        if vehicleMake == "NASCAR1" then
            Customize.Apply({
                Name = "NASCAR1"
            }, "Texture", t1)
        elseif vehicleMake == "NASCAR2" then
            Customize.Apply({
                Name = "NASCAR2"
            }, "Texture", t1)
        elseif vehicleMake == "MCL36" then
            Customize.Apply({
                Name = "MCL36"
            }, "Texture", t1)
        elseif vehicleMake == "NASCAR75th" then
            Customize.Apply({
                Name = "NASCAR75th"
            }, "Texture", t1)
        else
            Customize.Apply(nil, "Texture", t1)
        end

        Customize.Apply({
            Name = "Black"
        }, "WindowColor", t1)
        Customize.Apply({
            Name = "Black"
        }, "WheelColor", t1)
        PartUtils.setAnchored(clone, true)
    end

    return clone
end

return getDefaultVehicleModel
