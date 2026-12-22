local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)

return function(parent)
    Roact.createBinding(0)
    local Plot = require(script.Parent.Plot)
    local handle = Roact.mount(
        Roact.createElement(Plot, {
            size = UDim2.new(0.5, 0, 0.5, 0),
            position = UDim2.new(0.25, 0, 0.25, 0),
            window = { 0, 0, 100, 100 }
        }),
        parent
    )

    return function()
        Roact.unmount(handle)
    end
end
