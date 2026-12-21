local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    battleInvitesSet = function(_, action)
        assert(action.list ~= nil, "missing list")

        return action.list
    end,
    battleInvitesRemoveByIndex = function(state, action)
        assert(action.index ~= nil, "missing index")

        local newState = table.clone(state)

        table.remove(newState, action.index)

        return newState
    end
})
