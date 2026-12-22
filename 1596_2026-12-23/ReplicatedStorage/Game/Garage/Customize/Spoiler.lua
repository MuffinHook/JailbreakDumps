local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Joint = require(ReplicatedStorage.Std.Joint)
local SpoilerColor = require(script.Parent.SpoilerColor)
require(script.Parent.InteriorDetailColor)
local cframe = CFrame.new(0, 0, 0)

return function(p1, p2, p3)
    local Model = p2.Model
    local SpoilerPart = Model:FindFirstChild("SpoilerPart")

    if p1 and not p1.None then
        local Name = p1.Name
        local n1 = 1

        if Name == "Bat Wings" then
            n1 = 1.5
        elseif Name == "5BFlag" then
            n1 = 0.75
        end

        local Spoiler = Model:FindFirstChild("Spoiler")

        if Spoiler then
            local child = ReplicatedStorage.Resource.Spoiler:FindFirstChild(Name)

            assert(child, "No spoiler named: " .. Name)

            local clone = child:Clone()

            clone.Name = "SpoilerPart"
            clone:SetAttribute("SpoilerName", Name)

            local Size = clone.Size
            local vector2 = Vector3.new(Spoiler.Size.X * n1, Spoiler.Size.Y, Spoiler.Size.Z)
            local size = Vector3.new(
                vector2.X * Size.X / Size.X,
                vector2.X * Size.Y / Size.X,
                vector2.X * Size.Z / Size.X
            )
            local vector = Vector3.new()
            local cframe2 = CFrame.Angles(3.141592653589793, 3.141592653589793, 0)

            if Name == "Bat Wings"
                or Name == "Classic"
                or Name == "Boomerang"
                or Name == "Brickset"
                or Name == "EightLeg"
                or Name == "3Billion"
                or Name == "Robowing"
                or Name == "Spare" then
                cframe2 *= CFrame.Angles(3.141592653589793, 3.141592653589793, 0)
            elseif Name == "2Billion" then
                cframe2 *= CFrame.Angles(3.141592653589793, 1.5707963267948966, 0.3)
            elseif Name == "BlueChute" or Name == "OrangeChute" then
                size = Vector3.new(clone.Size.X, clone.Size.Y, clone.Size.Z)
                cframe2 *= CFrame.Angles(0, 0, 3.141592653589793)
                vector = Vector3.new(0, -size.Y * 0.5 + 3, size.Z * 0.4)
            elseif Name == "UFO" then
                cframe2 *= CFrame.Angles(0, 0, 3.141592653589793)
                vector = Vector3.new(-size.X * 0.2, -size.Y * 0.1, -size.Z * 0.1)
            elseif Name == "TripleFin" then
                cframe2 *= CFrame.Angles(3.141592653589793, 3.141592653589793, 0)
                vector = Vector3.new(0, 0, -size.Z * 0.4)
            elseif Name == "DualRockets" then
                vector = Vector3.new(0, size.Y * 0.5, size.Z * 0.5)
            elseif Name == "BoxOCash" then
                vector = Vector3.new(size.X, size.Y, size.X / 1.9)
            end

            if p1.PctOffset then
                vector = p1.PctOffset * size
            end

            if p1.PctScale then
                size *= Vector3.new(1 + p1.PctScale.X, 1 + p1.PctScale.Y, 1 + p1.PctScale.Z)
            end

            clone.Size = size

            local v1 = size / Size

            for _, descendant in pairs(clone:GetDescendants()) do
                if descendant:IsA("Attachment") then
                    descendant.Position *= v1
                elseif descendant:IsA("ParticleEmitter") then
                    local v3 = (v1.X + v1.Y + v1.Z) / 3
                    local Keypoints = descendant.Size.Keypoints
                    local t1 = {}

                    for _, keypoint in ipairs(Keypoints) do
                        table.insert(t1, (NumberSequenceKeypoint.new(keypoint.Time, keypoint.Value * v3)))
                    end

                    descendant.Size = NumberSequence.new(t1)
                end
            end

            local cframe_2 = CFrame.new(0, clone.Size.Y * 0.5 - 0.1, 0) * cframe2 * CFrame.new(vector)

            if p1.FlipX then
                cframe_2 *= CFrame.Angles(3.141592653589793, 0, 0)
            end

            if p1.FlipY then
                cframe_2 *= CFrame.Angles(0, 3.141592653589793, 0)
            end

            if p1.FlipZ then
                cframe_2 *= CFrame.Angles(0, 0, 3.141592653589793)
            end

            clone.CFrame = Spoiler.CFrame * cframe_2
            clone.Anchored = false
            clone.Massless = true
            clone.CanCollide = false
            clone.Parent = Model

            if clone:FindFirstChildOfClass("Sound") then
                clone:FindFirstChildOfClass("Sound"):Play()
            end

            local v2 = Joint.Weld(clone, Spoiler, cframe_2:Inverse(), cframe)

            if p1.Name == "TurningKey" then
                local connection

                connection = RunService.Heartbeat:Connect(function()
                    if not clone:IsDescendantOf(workspace) then
                        connection:Disconnect()
                    end

                    local v4 = os.clock() * 1.25 % 6.283185307179586

                    v2.C1 = CFrame.Angles(0, v4, 0)
                end)
            end
        end
    end

    if SpoilerPart then
        SpoilerPart:Destroy()
    end

    if p3 and p3.SpoilerColor then
        SpoilerColor({
            Name = p3.SpoilerColor
        }, p2, p3)
    end

    return true
end
