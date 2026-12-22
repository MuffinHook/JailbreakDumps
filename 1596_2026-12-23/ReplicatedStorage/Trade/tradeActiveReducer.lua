local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(false, {
    setTradeActive = function(_, action)
        assert(action.value ~= nil, "missing value")

        return action.value
    end
})
