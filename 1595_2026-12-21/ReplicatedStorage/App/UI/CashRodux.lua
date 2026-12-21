local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Cash = require(script.Parent.Cash)

return RoactRodux.connect(function(state)
    return {
        amount = state.cash
    }
end)(Cash)
