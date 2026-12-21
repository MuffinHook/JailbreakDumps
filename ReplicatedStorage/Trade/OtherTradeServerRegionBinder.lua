game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local store = require(ReplicatedStorage.App.store)
require(ReplicatedStorage.Gamepass.GamepassSystem)
require(ReplicatedStorage.Gamepass.GamepassUtils)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local Interval = require(ReplicatedStorage.Std.Interval)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local TradeConsts = require(ReplicatedStorage.Trade.TradeConsts)
local OtherTradeServerRegionBinder = {}

OtherTradeServerRegionBinder.__index = OtherTradeServerRegionBinder
setmetatable(OtherTradeServerRegionBinder, BaseObject)

function OtherTradeServerRegionBinder.new(part)
    local self = BaseObject.new(part)

    setmetatable(self, OtherTradeServerRegionBinder)

    local prism = RegionUtils.getPrism(part.CFrame, part.Size)

    part.Parent = ReplicatedStorage

    local value = false

    self.maid:GiveTask(Interval.every(0.1):Connect(function()
        local Character = Players.LocalPlayer.Character

        if not Character then
            return
        end

        local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

        if not HumanoidRootPart then
            return
        end

        local value2 = RegionUtils.CastPoint(prism, HumanoidRootPart.Position)

        if value2 ~= value then
            value = value2
            store:dispatch({
                type = "setOtherTradeServerListVisible",
                value = value2
            })
        end
    end))

    return self
end

return Binder.new(TradeConsts.OTHER_TRADE_SERVER_LIST_REGION_TAG_NAME, OtherTradeServerRegionBinder)
