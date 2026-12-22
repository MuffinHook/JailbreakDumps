local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    setStartedAt = function(state, action)
        assert(action.clanId ~= nil, "missing clanId")

        local newState = table.clone(state)

        newState[action.clanId] = action.value

        return newState
    end
})
