local ReplicatedStorage = game:GetService("ReplicatedStorage")
local store = require(ReplicatedStorage.App.store)
local TooltipConsts = require(script.Parent.TooltipConsts)
local TooltipData = require(script.Parent.TooltipData)
local Interval = require(ReplicatedStorage.Std.Interval)
local TooltipService = {}
local v1 = #TooltipData
local v2 = math.random(v1)

local function advanceTooltip()
    store:dispatch({
        type = "setTooltipText",
        value = TooltipData[v2]
    })
    v2 = v2 % v1 + 1
end

function TooltipService.init()
    Interval.every(TooltipConsts.TOOLTIP_CYCLE_INTERVAL):Connect(advanceTooltip)
    store:dispatch({
        type = "setTooltipText",
        value = TooltipData[v2]
    })
    v2 = v2 % v1 + 1
end

TooltipService.advanceTooltip = advanceTooltip

return TooltipService
