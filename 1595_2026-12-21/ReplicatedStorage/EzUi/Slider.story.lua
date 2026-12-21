local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)

return function(parent)
    local value, updateValue = Roact.createBinding(0)
    local Slider = require(script.Parent.Slider)
    local handle = Roact.mount(
        Roact.createElement(Slider, {
            min = 0,
            max = 50,
            step = 1,
            size = UDim2.new(0.5, 0, 0, 30),
            position = UDim2.new(0.25, 0, 0.5, 0),
            value = value,
            updateValue = updateValue,
            text = value:map(function(p1)
                return ("%d"):format((1 - p1) * 0 + p1 * 50)
            end)
        }),
        parent
    )

    return function()
        Roact.unmount(handle)
    end
end
