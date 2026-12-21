local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(false, {
    toggleGroupVisible = function(state)
        return not state
    end,
    setGroupVisible = function(_, action)
        return action.value
    end
})
