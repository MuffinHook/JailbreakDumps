game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
require(ReplicatedStorage.Policy.PolicyService)
local Binder = require(ReplicatedStorage.Std.Binder)
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
local Region = require(ReplicatedStorage.Std.Region)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local WalmartService = {}

function WalmartService.init()
end

function WalmartService.setupModel()
    local WalmartBrand = ReplicatedStorage:WaitForChild("WalmartBrand", 5)

    if not WalmartBrand then
        warn("Could not find WalmartBrand model..")

        return
    end

    WalmartBrand.Parent = workspace

    local WalmartGui = ReplicatedStorage:FindFirstChild("StarterGui"):FindFirstChild("WalmartGui")

    if not WalmartGui then
        warn("Could not find StarterGui/WalmartGui..")

        return
    end

    WalmartGui.Parent = Players.LocalPlayer:FindFirstChild("PlayerGui")
    WalmartGui.Background.Close.Activated:Connect(function()
        WalmartGui.Enabled = false
    end)
    WalmartGui.Background.Buy.Activated:Connect(function()
        GamepassUtils.PromptGamepass(GamepassUtils.EnumGamepass.Walmart)
    end)
    Binder.new("WalmartPurchaseRegion", function(p1)
        local maid = Maid.new()
        local maid2 = Maid.new()
        local region = Region.new(RegionUtils.ConditionPlayer)

        region:AddPart(p1)
        maid:GiveTask(region)
        maid:GiveTask(region.OnObjAdded:Connect(function(_)
            maid2:DoCleaning()

            if GamepassSystem.doesPlayerOwnCached(Players.LocalPlayer, GamepassUtils.EnumGamepass.Walmart) then
                return
            end

            WalmartGui.Enabled = true
            maid2:GiveTask(task.delay(2, function()
            end))
        end))
        maid:GiveTask(region.OnObjRemoved:Connect(function(_)
            maid2:DoCleaning()
            WalmartGui.Enabled = false
        end))
        maid:GiveTask(Interval.every(0.3333333333333333):Connect(function()
            region:Update({ Players.LocalPlayer })
        end))

        return maid
    end):Start()
    GamepassSystem.GetGamepassOwnedSignal(GamepassUtils.EnumGamepass.Walmart):Connect(function()
        WalmartGui.Enabled = false
    end)
end

return WalmartService
