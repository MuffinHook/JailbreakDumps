local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CashBuyUI = require(ReplicatedStorage.Game.CashBuyUI)
local SafesConsts = require(ReplicatedStorage.Safes.SafesConsts)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local store = require(ReplicatedStorage.App.store)
local Notification = require(ReplicatedStorage.Game.Notification)
local Audio = require(ReplicatedStorage.Std.Audio)
local SafesService = {}

function SafesService.init(p1)
    local em = p1.em

    waitForChild(ReplicatedStorage, SafesConsts.FIREWORK_FX_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function()
            em.o31f829u(10)
        end)
    end)
    waitForChild(ReplicatedStorage, SafesConsts.SAFE_PURCHASE_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(p2)
            if p2 then
                Audio.ObjectLocal(Players.LocalPlayer, 4977134975, {
                    Volume = 0.3
                })
            elseif Players.LocalPlayer:GetAttribute("_PaidRandomItemsRestricted") then
                Notification.new({
                    Text = "You need to earn more cash to afford this safe!"
                })
            else
                store:dispatch({
                    type = "setSafesOpen",
                    value = false
                })
                CashBuyUI.Open()
            end
        end)
    end)
    waitForChild(ReplicatedStorage, SafesConsts.UPDATE_SAFES_INVENTORY_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(itemsOwned)
            store:dispatch({
                type = "setSafesInventoryItems",
                itemsOwned = itemsOwned
            })
        end)
    end)
end

return SafesService
