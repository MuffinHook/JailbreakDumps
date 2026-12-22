local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)

return function(parent)
    local maid = Maid.new()
    local distance, updateDistance = Roact.createBinding(123456)
    local speed, updateSpeed = Roact.createBinding(878)
    local barRatio, updateBarRatio = Roact.createBinding(0.3)
    local accelRatio, updateAccelRatio = Roact.createBinding(0.5)

    maid:GiveTask(RunService.Heartbeat:Connect(function()
        local v1 = math.sin(os.clock() * 2) * 0.5 + 0.5

        updateSpeed(v1 * 500)
        updateAccelRatio(v1)

        local v2 = math.cos((os.clock())) * 0.5 + 0.5

        updateBarRatio(v2)
        updateDistance((math.cos(os.clock() * 0.1) * 0.5 + 0.5) * 1000000)
    end))

    local Speedometer = require(script.Parent.Speedometer)
    local handle = Roact.mount(
        Roact.createElement(Speedometer, {
            distance = distance,
            speed = speed,
            barRatio = barRatio,
            accelRatio = accelRatio,
            color = Color3.fromRGB(252, 40, 47),
            passengers = {},
            size = UDim2.new(0.26, 0, 0.5, 0),
            position = UDim2.new(0.5, 0, 0.89, 0),
            anchorPoint = Vector2.new(0.5, 1)
        }),
        parent
    )

    return function()
        Roact.unmount(handle)
        maid:DoCleaning()
    end
end
