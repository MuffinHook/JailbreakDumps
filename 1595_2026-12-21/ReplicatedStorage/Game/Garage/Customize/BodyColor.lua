local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local PaintUtils = require(ReplicatedStorage.Game.Garage.PaintUtils)
local HyperChromeConsts = require(ReplicatedStorage.HyperChrome.HyperChromeConsts)
local HyperChromeUtils = require(ReplicatedStorage.HyperChrome.HyperChromeUtils)

local function getPaintConfig(p1)
    local DefaultVehiclePart = PaintUtils.GetDefaultVehiclePart(p1)

    return {
        DefaultReflectance = DefaultVehiclePart.Reflectance,
        DefaultMaterial = DefaultVehiclePart.Material
    }
end

return function(p2, vehicle)
    local Model = vehicle.Model
    local Type = vehicle.Type
    local Make = vehicle.Make

    if p2 then
        local Name = p2.Name
        local Color = Paint.GetColor(Name)

        if Color == nil then
            error("No color value exists for: " .. Name)
        end

        if Type == "Chassis"
            or Type == "Chassis3"
            or Type == "Heli"
            or Type == "Custom"
            or Type == "Motorcycle"
            or Type == "DuneBuggy" then
            local t1 = {}
            local defaultReflectance

            if Make == "Volt" then
                table.insert(t1, Model.Model.Lines)
            elseif Make == "UFO" then
                table.insert(t1, Model.Model.Detail)
                table.insert(t1, Model.Model.Body)
            elseif Make == "Volt4x4" then
                table.insert(t1, Model.Model.Lines)
            elseif Type == "Motorcycle" then
                table.insert(t1, Model.Model.Body)

                if Make == "Dirtbike" then
                    table.insert(t1, Model.Model.FrontGuard)
                    table.insert(t1, Model.WheelModels.FrontHold)
                    table.insert(t1, Model.WheelModels.BackHold)
                elseif Make == "Patrol" then
                    table.insert(t1, Model.Model.Bags)
                    table.insert(t1, Model.WheelModels.FrontHold)
                end

                defaultReflectance = 0

                if Name == "Chrome" then
                    defaultReflectance = 1
                elseif Name == "FallChrome" then
                    defaultReflectance = 0.4
                end
            elseif Type == "DuneBuggy" then
                table.insert(t1, Model.Model.BodySide)
                table.insert(t1, Model.WheelModels.FrontRightBar)
                table.insert(t1, Model.WheelModels.FrontLeftBar)
                table.insert(t1, Model.WheelModels.BackRightBar)
                table.insert(t1, Model.WheelModels.BackLeftBar)
                table.insert(t1, Model.Model.Body)

                if Name == "Chrome" then
                    defaultReflectance = 1
                else
                    defaultReflectance = if Name == "FallChrome" then 0.4 else 0
                end
            elseif Make == "Sloop" then
                table.insert(t1, Model.Visual.Body)
                table.insert(t1, Model.Visual.FrontDecoration)
                table.insert(t1, Model.Visual.Roof)
                table.insert(t1, Model.Visual.Mast)
                table.insert(t1, Model.Visual.MastFront)
                table.insert(t1, Model.Visual.MastFrontB)
                table.insert(t1, Model.Physics.SailBack.Top)
                table.insert(t1, Model.Physics.SailBack.Bottom)
            elseif Make == "Wedge" then
                for _, descendant in ipairs(Model:GetDescendants()) do
                    if descendant.Name == "Body" then
                        table.insert(t1, descendant)
                    end
                end

                table.insert(t1, Model.Model.BodyBottom)
                table.insert(t1, Model.Model.BodyWing)
            else
                for _, descendant2 in ipairs(Model:GetDescendants()) do
                    if descendant2.Name == "Body" then
                        table.insert(t1, descendant2)
                    end
                end
            end

            if Make == "Jet" then
                table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("Left"))
                table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("Right"))
                table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("Tail"))
            elseif Make == "Stunt" then
                table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("TailLeft"))
                table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("TailRight"))
                table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("Tail"))
                table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("WingLeft"))
                table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("WingRight"))

                for _, descendant3 in ipairs(Model:FindFirstChild("Wheels"):GetDescendants()) do
                    if descendant3.Name == "Arm2" then
                        table.insert(t1, descendant3)
                    end
                end

                for _, descendant4 in ipairs(Model:FindFirstChild("Physics"):GetDescendants()) do
                    if descendant4.Name == "RearGearDoor" then
                        table.insert(t1, descendant4:FindFirstChild("Primary", true))
                    end
                end
            end

            if Make == "Velociraptor" then
                table.insert(t1, Model.Model.SuspensionSupports)

                for _, descendant5 in ipairs(Model:GetDescendants()) do
                    if descendant5.Name == "Bridge" then
                        for _, descendant6 in ipairs(descendant5:GetDescendants()) do
                            if descendant6:IsA("BasePart") then
                                table.insert(t1, descendant6)
                            end
                        end
                    end
                end
            end

            local Preset = Model:FindFirstChild("Preset")

            if Preset then
                local DoorLeft = Preset:FindFirstChild("DoorLeft")

                if DoorLeft then
                    local Frame = DoorLeft:FindFirstChild("Frame")
                    local Body = DoorLeft:FindFirstChild("Body")

                    if Frame then
                        table.insert(t1, Frame)
                    elseif Body then
                        table.insert(t1, Body)
                    end
                end

                local DoorRight = Preset:FindFirstChild("DoorRight")

                if DoorRight then
                    local Frame2 = DoorRight:FindFirstChild("Frame")
                    local Body2 = DoorRight:FindFirstChild("Body")

                    if Frame2 then
                        table.insert(t1, Frame2)
                    elseif Body2 then
                        table.insert(t1, Body2)
                    end
                end
            end

            if Model:FindFirstChild("Turret") and Model:FindFirstChild("Turret"):FindFirstChild("Back") then
                table.insert(t1, Model:FindFirstChild("Turret"):FindFirstChild("Back"))
            end

            for _, value in t1 do
                local DefaultVehiclePart = PaintUtils.GetDefaultVehiclePart(value)
                local t2 = {}

                if DefaultVehiclePart then
                    t2.DefaultReflectance = DefaultVehiclePart.Reflectance
                    t2.DefaultMaterial = DefaultVehiclePart.Material
                else
                    t2.DefaultReflectance = 0.1
                    t2.DefaultMaterial = Enum.Material.Plastic
                end

                if defaultReflectance then
                    t2.DefaultReflectance = defaultReflectance
                end

                Paint.Part(value, Name, t2)

                if not CollectionService:HasTag(value, "VehicleColorPart") then
                    CollectionService:AddTag(value, "VehicleColorPart")
                end

                if HyperChromeUtils.isHyperChromeName(Name) then
                    value:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, Name)
                    Model:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, Name)
                else
                    value:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, nil)
                    Model:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, nil)
                end
            end

            if Make == "Volt" or Make == "Volt4x4" then
                for _, child in ipairs(Model.Model:GetChildren()) do
                    if child.Name == "Trail" then
                        local Trail = child:FindFirstChildOfClass("Trail")

                        if Trail then
                            Trail.Color = ColorSequence.new(Color)
                        end
                    end
                end
            elseif Make == "UFO" then
                Model.Model.Beam.Color = Color
                Model.Model.Lights.Color = Color
            elseif Make == "Ambulance" then
                local DoorRight2 = Model:FindFirstChild("DoorRight", true)

                if DoorRight2 then
                    DoorRight2.Color = Color
                end

                local DoorLeft2 = Model:FindFirstChild("DoorLeft", true)

                if DoorLeft2 then
                    DoorLeft2.Color = Color
                end
            elseif Make == "Torpedo" then
                Model.Model.Spoiler.Color = Color
            elseif Make == "Jeep" then
                Model.Model.Top.Color = Color
            elseif Make == "CrewCapsule" then
                local Part = Paint.Part
                local Door = Model.Preset.Door
                local Door2 = Model.Preset.Door
                local DefaultVehiclePart2 = PaintUtils.GetDefaultVehiclePart(Door2)

                Part(Door, Name, {
                    DefaultReflectance = DefaultVehiclePart2.Reflectance,
                    DefaultMaterial = DefaultVehiclePart2.Material
                })
            elseif Make == "TowTruck" then
                Model.Model.BodyBumpers.Color = Color
            end
        end

        if Type == "Heli" then
            if Make ~= "Heli" and Make ~= "BlackHawk" then
                if Make == "Raptor" then
                    local color = Color3.new(
                        math.clamp(Color.r + -0.25390625, 0, 1),
                        math.clamp(Color.g + -0.25390625, 0, 1),
                        (math.clamp(Color.b + -0.25390625, 0, 1))
                    )

                    Model.Model.Detail.Color = color
                elseif Type == "DuneBuggy" then
                    local color2 = Color3.new(
                        math.clamp(Color.r * 1.4, 0, 1),
                        math.clamp(Color.g * 1.4, 0, 1),
                        (math.clamp(Color.b * 1.4, 0, 1))
                    )

                    Model.Model.Body.Color = color2
                end
            else
                local color3 = Color3.new(
                    math.clamp(Color.r + 0.25390625, 0, 1),
                    math.clamp(Color.g + 0.25390625, 0, 1),
                    (math.clamp(Color.b + 0.25390625, 0, 1))
                )

                for _, child2 in next, Model.Model.Body:GetChildren() do
                    if child2:IsA("Decal") then
                        child2.Color3 = color3
                    end
                end
            end
        elseif Make == "Raptor" then
            local color = Color3.new(
                math.clamp(Color.r + -0.25390625, 0, 1),
                math.clamp(Color.g + -0.25390625, 0, 1),
                (math.clamp(Color.b + -0.25390625, 0, 1))
            )

            Model.Model.Detail.Color = color
        elseif Type == "DuneBuggy" then
            local color2 = Color3.new(
                math.clamp(Color.r * 1.4, 0, 1),
                math.clamp(Color.g * 1.4, 0, 1),
                (math.clamp(Color.b * 1.4, 0, 1))
            )

            Model.Model.Body.Color = color2
        end
    end
end
