local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    setTradeBlocks = function(_, action)
        return action.value or {}
    end
})
