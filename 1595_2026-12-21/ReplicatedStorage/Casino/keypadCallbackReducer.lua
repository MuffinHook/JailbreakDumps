local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(nil, {
    setCasinoKeypadCallback = function(_, action)
        assert(action.callback ~= nil, "missing callback")

        return action.callback
    end
})
