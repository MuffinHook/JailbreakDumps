local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)

return function(parent)
    local text, updateText = Roact.createBinding("hello, world!")
    local TextButton = require(script.Parent.TextButton)
    local handle = Roact.mount(
        Roact.createElement(TextButton, {
            size = UDim2.new(0.5, 0, 0, 30),
            position = UDim2.new(0.25, 0, 0.5, 0),
            text = text,
            onClick = function(_, _, p3)
                updateText(("click %d"):format(p3))
            end
        }),
        parent
    )

    return function()
        Roact.unmount(handle)
    end
end
