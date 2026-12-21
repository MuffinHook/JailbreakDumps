local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(nil, {
    setTradeInfo = function(_, action)
        return action.info
    end
})
