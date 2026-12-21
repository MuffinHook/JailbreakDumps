local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({
    visible = false,
    countdownTil = 0
}, {
    setLikePromptConfig = function(state, action)
        local newState = table.clone(state)

        newState.visible = action.visible
        newState.countdownTil = action.countdownTil

        return newState
    end
})
