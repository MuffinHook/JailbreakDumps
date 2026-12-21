local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local Board = require(script.Parent.Board)
    local handle = Roact.mount(Roact.createElement(Board, {}), parent)

    return function()
        Roact.unmount(handle)
    end
end
