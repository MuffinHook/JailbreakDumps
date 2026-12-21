local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(nil, {
    setBattleResponseData = function(_, action)
        return action.value
    end
})
