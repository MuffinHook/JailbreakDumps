local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpectateSelector = require(script.Parent.SpectateSelector)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement

return function(parent)
    local handle = Roact.mount(createElement(SpectateSelector, {}), parent)

    return function()
        Roact.unmount(handle)
    end
end
