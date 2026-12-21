local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WallColor = require(script.Parent.WallColor)
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local SecondWallColor = {}
local t1 = {
    DefaultReflectance = 0,
    DisableReflectance = true,
    DefaultMaterial = Enum.Material.SmoothPlastic
}

SecondWallColor.getInstance = WallColor.getInstance
SecondWallColor.updateCamera = WallColor.updateCamera
SecondWallColor.getItems = WallColor.getItems

function SecondWallColor.apply(p1, instance)
    local SecondWallColor = instance:FindFirstChild("SecondWallColor")

    if not SecondWallColor then
        warn("Missing subModel")
    else
        local n1 = 0

        for _, child in SecondWallColor:GetChildren() do
            if child:IsA("BasePart") then
                n1 += 1

                if not p1 or p1.None then
                    child.Color = child:GetAttribute("OriginalColor")
                else
                    t1.DefaultMaterial = child.Material
                    Paint.Part(child, p1.Name, t1)
                end
            end
        end

        assert(n1 > 0, "No parts to apply to")
    end
end

return SecondWallColor
