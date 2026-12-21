local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local LightningUtils = {}

function LightningUtils.strikePosition(p1)
    local Origin = p1.Origin
    local Target = p1.Target
    local Model = Instance.new("Model")
    local NumSegments = p1.NumSegments or 20
    local OffsetRadius = p1.OffsetRadius or 16
    local Transparency = p1.Transparency or 0.6
    local PartWidth = p1.PartWidth or 1
    local Color = p1.Color or Color3.fromRGB(130, 148, 223)
    local current = Origin

    for i = 1, NumSegments do
        local alpha = i / NumSegments
        local v1 = Origin * (1 - alpha) + Target * alpha

        if i < NumSegments then
            local v2 = GeomUtils.randomPointInCircle() * OffsetRadius

            v1 += Vector3.new(v2.X, 0, v2.Y)
        end

        local distance = (v1 - current).Magnitude
        local Part = Instance.new("Part")

        Part.Anchored = true
        Part.CanCollide = false
        Part.CanTouch = false
        Part.CanQuery = false
        Part.Material = Enum.Material.Neon
        Part.Transparency = Transparency
        Part.Color = Color
        Part.TopSurface = 0
        Part.BottomSurface = 0
        Part.Size = Vector3.new(PartWidth, PartWidth, distance)
        Part.CFrame = CFrame.new(current, v1) * CFrame.new(0, 0, -distance * 0.5)
        Part.Parent = Model
        current = v1
    end

    Model.Parent = workspace

    return Model
end

return LightningUtils
