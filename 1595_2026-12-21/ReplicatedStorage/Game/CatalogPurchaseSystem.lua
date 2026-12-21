local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Notification = require(ReplicatedStorage.Game.Notification)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local Maid = require(ReplicatedStorage.Std.Maid)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction

local function catalogPurchase(part, p1)
    local maid = Maid.new()

    local function action(_, p3)
        if p3 then
            MarketplaceService:PromptPurchase(Players.LocalPlayer, p1.assetIdObj.Value, true)
        end

        return true
    end

    local t1 = {
        Timed = false,
        Dist = 16,
        Part = part,
        Name = ("Buy %s"):format(p1.displayNameObj.Value),
        Callback = action
    }

    CircleAction.Add(t1, part)
    maid:GiveTask(function()
        CircleAction.Remove(part)
    end)

    return maid
end

local CatalogPurchaseSystem = {}

function CatalogPurchaseSystem.init()
    ManifestBinder.new("CatalogPurchase", {
        assetIdObj = "AssetId",
        displayNameObj = "DisplayName"
    }, catalogPurchase):Start()
    MarketplaceService.PromptPurchaseFinished:Connect(function(player, _, p5)
        if player == Players.LocalPlayer and p5 then
            Notification.new({
                Text = "Go to the Roblox avatar editor to wear this item!"
            })
        end
    end)
end

return CatalogPurchaseSystem
