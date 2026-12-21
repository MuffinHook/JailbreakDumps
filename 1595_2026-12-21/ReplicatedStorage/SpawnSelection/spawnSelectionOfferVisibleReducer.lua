local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer(false, {
    setSpawnSelectionOfferVisible = function(_, action)
        return action.visible
    end
})
