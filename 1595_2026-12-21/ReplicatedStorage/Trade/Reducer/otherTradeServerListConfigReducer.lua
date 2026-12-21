local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    setOtherTradeServerInfo = function(state, action)
        local newState = table.clone(state)

        newState.otherTradeServerInfo = action.value

        return newState
    end,
    setOtherTradeServerListVisible = function(state, action)
        local newState = table.clone(state)

        newState.visible = action.value

        return newState
    end
})
