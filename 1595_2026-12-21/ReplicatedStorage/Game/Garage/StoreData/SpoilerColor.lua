local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local Color = require(script.Parent.Color)
local Paint = require(ReplicatedStorage.Game.Garage.Paint)

local function GetInstance(p1)
    local LocalVehicleModel = VehicleUtils.GetLocalVehicleModel()

    assert(LocalVehicleModel)

    local clone = LocalVehicleModel:Clone()

    VehicleUtils.CleanVehicleModel(clone)
    clone.PrimaryPart = clone.BoundingBox
    clone:SetPrimaryPartCFrame(CFrame.new(0, 0, 0))

    local SpoilerPart = clone:FindFirstChild("SpoilerPart")

    if SpoilerPart then
        SpoilerPart.Color = Paint.GetColor(p1.Name)
    end

    return clone
end

return {
    Items = Color.Items,
    GetInstance = GetInstance,
    Update = function(p2, model)
        local v1 = os.clock() / 2
        local v2 = v1 % 6.283185307179586

        p2.CFrame = CFrame.Angles(0, math.cos(v2) * 0.1, 0) * CFrame.Angles(math.sin(v1) * 0.1 - 0.1, 0, 0) * CFrame.new(
            0,
            0,
            model.PrimaryPart.Size.Magnitude * 0.7
        )
    end
}
