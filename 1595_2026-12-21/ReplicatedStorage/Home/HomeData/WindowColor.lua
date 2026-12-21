local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WallColor = require(script.Parent.WallColor)
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local WindowColor = {}
local t1 = {
    DefaultReflectance = 0,
    DisableReflectance = true,
    DefaultMaterial = Enum.Material.SmoothPlastic
}

WindowColor.getInstance = WallColor.getInstance
WindowColor.updateCamera = WallColor.updateCamera
WindowColor.getItems = WallColor.getItems

function WindowColor.apply(p1, instance)
    local Windows = instance:FindFirstChild("Windows")

    if not Windows then
        warn("Missing subModel")
    else
        local n1 = 0

        for _, child in Windows:GetChildren() do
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

return WindowColor
