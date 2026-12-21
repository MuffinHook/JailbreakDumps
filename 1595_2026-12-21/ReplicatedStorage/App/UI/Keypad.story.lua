local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local Keypad = require(script.Parent.Keypad)
    local handle = Roact.mount(
        Roact.createElement(Keypad, {
            size = UDim2.new(0.9, 0, 0.9, 0),
            position = UDim2.new(0.5, 0, 0.5, 0),
            onSubmit = function(p1)
                local v1 = p1 == "0000"

                print(p1, v1)
            end
        }),
        parent
    )

    return function()
        Roact.unmount(handle)
    end
end
