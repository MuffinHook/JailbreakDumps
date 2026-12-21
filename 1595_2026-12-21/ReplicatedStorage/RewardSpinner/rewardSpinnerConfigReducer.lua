local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rodux = require(ReplicatedStorage.Rodux)
local getItemPropsFromRewardData = require(ReplicatedStorage.RewardSpinner.getItemPropsFromRewardData)

return Rodux.createReducer(nil, {
    setRewardSpinnerConfig = function(_, action)
        if not action.items then
            return nil
        end

        local items = {}

        for _, item in action.items do
            table.insert(items, (getItemPropsFromRewardData(item)))
        end

        return {
            items = items,
            duration = action.duration,
            winIndex = action.winIndex,
            title = action.title,
            iconImageId = action.iconImageId,
            primaryColor = action.primaryColor,
            topic = action.topic,
            extraText = action.extraText
        }
    end
})
