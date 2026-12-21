local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(nil, {
    setAttackingClanId = function(_, action)
        return action.value
    end
})
