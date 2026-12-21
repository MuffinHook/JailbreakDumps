local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer("", {
    setDialogueText = function(_, action)
        assert(action.text ~= nil, "missing dialogue text")

        return action.text
    end
})
