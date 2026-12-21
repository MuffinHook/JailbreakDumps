local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(nil, {
    setPenaltyText = function(_, action)
        return action.value
    end
})
