local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local RadioStoryHarness = require(script.Parent.RadioStoryHarness)
    local handle = Roact.mount(
        Roact.createElement(RadioStoryHarness, {
            hasRadioPass = true
        }),
        parent
    )

    return function()
        Roact.unmount(handle)
    end
end
