local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    setSavedSetting = function(state, action)
        if state[action.key] == action.value then
            return state
        end

        local newState = table.clone(state)

        newState[action.key] = action.value

        return newState
    end
})
