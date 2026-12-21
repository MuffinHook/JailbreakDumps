local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(false, {
    setSafesOpen = function(_, action)
        assert(action.value ~= nil, "missing value")

        return action.value
    end,
    toggleSafesOpen = function(state)
        return not state
    end
})
