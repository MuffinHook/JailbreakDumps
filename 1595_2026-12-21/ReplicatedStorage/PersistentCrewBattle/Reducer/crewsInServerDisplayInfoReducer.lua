local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    setCrewsInServerDisplayInfo = function(_, action)
        assert(action.value ~= nil, "missing value")

        return action.value
    end
})
