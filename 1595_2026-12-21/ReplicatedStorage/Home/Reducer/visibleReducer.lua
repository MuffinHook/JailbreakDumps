local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(false, {
    setVisible = function(_, action)
        assert(action.value ~= nil, "action.value must not be nil")

        return action.value
    end,
    toggleVisible = function(state, _)
        return not state
    end
})
