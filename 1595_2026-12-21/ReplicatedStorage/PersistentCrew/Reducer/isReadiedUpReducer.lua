local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(false, {
    setIsReadiedUp = function(_, action)
        assert(action.value ~= nil, "isReadiedUp cannot be nil; try boolean")

        return action.value
    end
})
