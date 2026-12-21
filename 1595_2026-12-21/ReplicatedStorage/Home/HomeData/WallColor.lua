local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local Color = require(ReplicatedStorage.Game.Garage.StoreData.Color)
local WallColor = {}
local t1 = {
    DefaultReflectance = 0,
    DisableReflectance = true,
    DefaultMaterial = Enum.Material.SmoothPlastic
}

function WallColor.getInstance(p1)
    local Part = Instance.new("Part")

    Part.Shape = Enum.PartType.Ball
    Part.Size = Vector3.new(4, 4, 4)
    Part.TopSurface = 0
    Part.BottomSurface = 0

    if p1.None then
        Part.Color = Color3.new(1, 1, 1)
    else
        Part.Color = Paint.GetColor(p1.Name)
    end

    Part.Anchored = true
    Part.CFrame = CFrame.new()

    return Part
end

function WallColor.updateCamera(camera, _)
    local v1 = os.clock() / 2
    local v2 = v1 % 6.283185307179586

    camera.CFrame = CFrame.Angles(0, v2, 0) * CFrame.Angles(math.sin(v1) * 0.25 - 0.3, 0, 0) * CFrame.new(0, 0, 8)
end

local Items = table.clone(Color.Items)

table.insert(Items, 1, {
    Name = "Default",
    None = true
})

function WallColor.getItems()
    return Items
end

function WallColor.apply(p3, instance)
    local WallColor = instance:FindFirstChild("WallColor")

    if not WallColor then
        warn("Missing subModel")
    else
        local n1 = 0

        for _, child in WallColor:GetChildren() do
            if child:IsA("BasePart") then
                n1 += 1

                if not p3 or p3.None then
                    child.Color = child:GetAttribute("OriginalColor")
                else
                    t1.DefaultMaterial = child.Material
                    Paint.Part(child, p3.Name, t1)
                end
            end
        end

        assert(n1 > 0, "No parts to apply to")
    end
end

return WallColor
