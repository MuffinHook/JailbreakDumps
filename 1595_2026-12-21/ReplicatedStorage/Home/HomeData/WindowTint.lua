local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WindowTint = require(ReplicatedStorage.Game.Garage.StoreData.WindowTint)
local WindowTint2 = {}

function WindowTint2.getInstance(p1)
    local Part = Instance.new("Part")

    Part.Shape = Enum.PartType.Ball
    Part.Size = Vector3.new(4, 4, 4)
    Part.TopSurface = 0
    Part.BottomSurface = 0
    Part.Color = Color3.new(p1.Value, p1.Value, p1.Value)
    Part.Anchored = true
    Part.CFrame = CFrame.new()

    return Part
end

function WindowTint2.updateCamera(camera, _)
    local v1 = os.clock() / 2
    local v2 = v1 % 6.283185307179586

    camera.CFrame = CFrame.Angles(0, v2, 0) * CFrame.Angles(math.sin(v1) * 0.25 - 0.3, 0, 0) * CFrame.new(0, 0, 8)
end

function WindowTint2.getItems()
    return WindowTint.Items
end

function WindowTint2.apply(p3, instance)
    local Windows = instance:FindFirstChild("Windows")

    if not Windows then
        warn("Missing subModel")
    else
        local n1 = 0

        for _, child in Windows:GetChildren() do
            if child:IsA("BasePart") then
                n1 += 1

                if not p3 or p3.None then
                    child.Transparency = child:GetAttribute("OriginalTransparency")
                else
                    child.Transparency = p3.Value
                end
            end
        end

        assert(n1 > 0, "No parts to apply to")
    end
end

return WindowTint2
