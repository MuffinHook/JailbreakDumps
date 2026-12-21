local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    addTradeChatMessage = function(state, action)
        assert(action.displayName, "No display name")
        assert(action.text, "No text")
        assert(typeof(action.me) == "boolean", "No me value passed")

        local newState = table.clone(state)

        table.insert(newState, {
            displayName = action.displayName,
            me = action.me,
            text = action.text,
            color = action.color
        })

        return newState
    end,
    clearTradeChatMessages = function(_, _)
        return {}
    end
})
