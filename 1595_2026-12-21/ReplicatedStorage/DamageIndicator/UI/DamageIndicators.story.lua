local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local DamageIndicatorService = require(script.Parent.Parent.DamageIndicatorService)
    local v1 = DamageIndicatorService.add({
        worldPosition = Vector3.new(0, 0, 0),
        lifetime = 30
    })
    local v2 = DamageIndicatorService.add({
        worldPosition = Vector3.new(100, 0, 100),
        strength = 0.1,
        lifetime = 30,
        color = Color3.new(1, 1, 0)
    })
    local DamageIndicators = require(script.Parent.DamageIndicators)
    local handle = Roact.mount(
        Roact.createElement(DamageIndicators, {
            size = UDim2.new(0.95, 0, 0.95, 0)
        }),
        parent
    )

    return function()
        if v1 then
            v1()
        end

        if v2 then
            v2()
        end

        Roact.unmount(handle)
    end
end
