local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(false, {
    setNetworkMutexLocked = function(_, action)
        return action.value
    end
})
