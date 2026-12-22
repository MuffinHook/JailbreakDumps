local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    setEquipped = function(_, action)
        return action.value
    end
})
