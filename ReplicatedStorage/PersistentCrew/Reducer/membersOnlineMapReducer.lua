local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(nil, {
    setMembersOnlineMap = function(_, action)
        return action.value
    end
})
