local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rodux = require(ReplicatedStorage.Rodux)
require(ReplicatedStorage.Tooltip.TooltipConsts)

return Rodux.createReducer(nil, {
    setTooltipText = function(state, action)
        state = state or {}

        local newState = table.clone(state)

        newState.text = action.value

        return newState
    end,
    setTooltipVisible = function(state, action)
        state = state or {}

        local newState = table.clone(state)

        newState.visible = action.value

        return newState
    end
})
