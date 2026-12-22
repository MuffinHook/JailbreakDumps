local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TradePopularSortData = require(script.Parent.TradePopularSortData)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local TradeConsts = require(ReplicatedStorage.Trade.TradeConsts)
local EnumSort = require(ReplicatedStorage.Garage.EnumSort)
local GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
local gameSettingType = require(ReplicatedStorage.GameSettings.gameSettingType)
local gameSettingCategory = require(ReplicatedStorage.GameSettings.gameSettingCategory)
local store = require(ReplicatedStorage.App.store)
local ChatService = require(ReplicatedStorage.Chat.ChatService)
require(ReplicatedStorage.Std.Debug.table2Lua)

local function playReadyDing()
    if Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 9856727426, {
            Volume = 0.2
        })
    end
end

local TradeService = {}

TradeService._tradingWithUserId = nil

local em

function TradeService.init(p1)
    em = p1.em

    if not RunUtils.isTradingEnabled() then
        return
    end

    store.changed:connect(function(newState, oldState)
        TradeService._tradingWithUserId = newState.traderThem.userId

        if newState.traderThem.userId ~= oldState.traderThem.userId then
            store:dispatch({
                type = "clearTradeChatMessages"
            })
        end

        local offerItems = oldState.traderThem.offerItems
        local offerItems2 = newState.traderThem.offerItems
        local seen = {}

        for _, offerItem in offerItems2 do
            seen[offerItem.id] = true
        end

        for _, offerItem in offerItems do
            if not seen[offerItem.id] then
                store:dispatch({
                    type = "addTradeChatMessage",
                    displayName = "SERVER",
                    me = false,
                    text = offerItem.title .. " removed from trade!",
                    color = Color3.new(1, 0, 0)
                })
            end
        end
    end)
    waitForChild(ReplicatedStorage, TradeConsts.ARE_TRADE_REQUESTS_ENABLED_REMOTE_NAME):andThen(function(remote)
        local t1 = {
            name = "areTradeRequestsEnabled",
            title = "Allow Trade Requests",
            defaultValue = true,
            order = 41,
            type = gameSettingType.Checkbox,
            category = gameSettingCategory.Trade
        }

        GameSettingsService.add(t1)

        local function handleTradeRequestsEnabled(tradeRequestsEnabled)
            remote:FireServer(tradeRequestsEnabled)
        end

        remote:FireServer((t1:getValue()))
        t1.onChanged:Connect(handleTradeRequestsEnabled)
    end)
    ChatService.onMessageIncoming:Connect(function(p2, p3)
        if p2.Status ~= Enum.TextChatMessageStatus.Success or not p2.TextSource then
            return
        end

        local Text = p3.Text
        local UserId = p2.TextSource.UserId
        local Player = Players:GetPlayerByUserId(UserId)

        if not Player or p2.TextChannel.Name ~= "RBXGeneral" then
            return
        end

        local tradingWithUserId = TradeService.getTradingWithUserId()

        if not tradingWithUserId then
            return
        end

        local isLocalPlayer = Player == Players.LocalPlayer

        if isLocalPlayer or UserId == tradingWithUserId then
            store:dispatch({
                type = "addTradeChatMessage",
                displayName = Player.DisplayName,
                text = Text,
                me = isLocalPlayer
            })
        end
    end)
    waitForChild(ReplicatedStorage, TradeConsts.UPDATE_OWNED_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(itemsOwned)
            store:dispatch({
                type = "tradeInventorySetItemsOwned",
                itemsOwned = itemsOwned,
                sortId = EnumSort.Newest
            })
        end)
    end)
    waitForChild(ReplicatedStorage, TradeConsts.TRADE_BLOCKS_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(value)
            store:dispatch({
                type = "setTradeBlocks",
                value = value
            })
        end)
    end)
    waitForChild(ReplicatedStorage, TradeConsts.UPDATE_OFFERING_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(p4, itemsOwnedOffering)
            if p4 then
                store:dispatch({
                    type = "updateTraderMe",
                    itemsOwnedOffering = itemsOwnedOffering
                })
            else
                store:dispatch({
                    type = "updateTraderThem",
                    itemsOwnedOffering = itemsOwnedOffering
                })
            end
        end)
    end)
    waitForChild(Players.LocalPlayer, TradeConsts.ACTIVE_TRADE_OBJ_NAME):andThen(function(p5)
        RxInstanceUtils.observeAttribute(p5, TradeConsts.IS_READY_ATTR_NAME, function(ready)
            store:dispatch({
                type = "updateTraderMe",
                ready = ready
            })

            if ready and Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 9856727426, {
                    Volume = 0.2
                })
            end
        end)
        RxInstanceUtils.observeAttribute(p5, TradeConsts.IS_ACCEPTED_ATTR_NAME, function(accepted)
            store:dispatch({
                type = "updateTraderMe",
                accepted = accepted
            })

            if accepted and Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 9856727426, {
                    Volume = 0.2
                })
            end
        end)
        p5.Changed:Connect(function(value)
            if value then
                store:dispatch({
                    type = "updateTraderMe",
                    userId = Players.LocalPlayer.UserId,
                    displayName = Players.LocalPlayer.DisplayName
                })
            else
                store:dispatch({
                    type = "updateTraderMe",
                    reset = true
                })
                store:dispatch({
                    type = "setTradeBlocks",
                    value = {}
                })
            end

            store:dispatch({
                type = "setTradeActive",
                value = value
            })
        end)
        RxInstanceUtils.observeAttribute(p5, TradeConsts.WITH_USER_ID_ATTR_NAME, function(userId, maid)
            if userId then
                local Player = Players:GetPlayerByUserId(userId)

                if Player then
                    local activeTradeObj = Player:FindFirstChild(TradeConsts.ACTIVE_TRADE_OBJ_NAME)

                    if activeTradeObj then
                        maid:GiveTask(RxInstanceUtils.observeAttribute(activeTradeObj, TradeConsts.IS_READY_ATTR_NAME, function(ready)
                            store:dispatch({
                                type = "updateTraderThem",
                                ready = ready
                            })

                            if ready and Players.LocalPlayer.PlayerGui then
                                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 9856727426, {
                                    Volume = 0.2
                                })
                            end
                        end))
                        maid:GiveTask(RxInstanceUtils.observeAttribute(activeTradeObj, TradeConsts.IS_ACCEPTED_ATTR_NAME, function(accepted)
                            store:dispatch({
                                type = "updateTraderThem",
                                accepted = accepted
                            })

                            if accepted and Players.LocalPlayer.PlayerGui then
                                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 9856727426, {
                                    Volume = 0.2
                                })
                            end
                        end))
                    end

                    store:dispatch({
                        type = "updateTraderThem",
                        userId = userId,
                        displayName = Player.DisplayName
                    })
                end
            end

            maid:GiveTask(function()
                store:dispatch({
                    type = "updateTraderThem",
                    reset = true
                })
            end)
        end)
    end)
    waitForChild(Players.LocalPlayer, TradeConsts.INITIATIONS_FOLDER_NAME):andThen(function(parent)
        local function updateInitiations()
            local list = {}

            for _, child in ipairs(parent:GetChildren()) do
                local num = tonumber(child.Name)

                if num then
                    local Player = Players:GetPlayerByUserId(num)

                    if Player then
                        table.insert(list, {
                            userId = Player.UserId,
                            name = Player.DisplayName,
                            obj = child,
                            isTradingVIP = Player:GetAttribute(TradeConsts.TRADING_VIP_ATTRIBUTE_NAME)
                        })

                        if Players.LocalPlayer.PlayerGui then
                            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 9781039157, {
                                Volume = 0.2
                            })
                        end
                    end
                end
            end

            store:dispatch({
                type = "tradeInitiationsSet",
                list = list
            })
        end

        updateInitiations()
        parent.ChildAdded:Connect(updateInitiations)
        parent.ChildRemoved:Connect(updateInitiations)
    end)
    waitForChild(ReplicatedStorage, TradeConsts.OFFERING_RESULT_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(p6)
            local success = false
            local title, body

            if p6.accepted then
                success = true
                title = "Trade Accepted!"
                body = "Items have been exchanged between both parties. Enjoy!"
            elseif p6.meDecline then
                title = "Trade Declined!"
                body = "You backed out of the trade. No items were exchanged."
            elseif p6.themDecline then
                title = "Trade Declined!"
                body = "The other party backed out of the trade. No items were exchanged."
            elseif p6.imbalanced then
                title = "Trade Denied!"
                body = "Trades with an unfair balance are denied. No items were exchanged."
            elseif p6.washTrade then
                title = "Trade Denied!"
                body = ("'%s' was recently traded between you two. Wait %d min or trade with someone else. No items were exchanged."):format(
                    tostring(p6.itemName),
                    tonumber(p6.minutes) or 0
                )
            elseif p6.onSale then
                title = "Trade Denied!"
                body = ("'%s' is currently on sale and cannot be traded. No items were exchanged."):format((tostring(p6.itemName)))
            else
                title = "Trade Failed"
                body = "Try again?"
            end

            if success then
                if Players.LocalPlayer.PlayerGui then
                    Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 9781040308, {
                        Volume = 0.3
                    })
                end

                em.eodszlbu(12)
            elseif Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 9781041170, {
                    Volume = 0.3
                })
            end

            store:dispatch({
                type = "setTradeResult",
                value = {
                    success = success,
                    title = title,
                    body = body
                }
            })
            task.delay(6, function()
                store:dispatch({
                    type = "setTradeResult",
                    value = nil
                })
            end)
        end)
    end)
    waitForChild(ReplicatedStorage, TradeConsts.UPDATE_OFFERING_INFO_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(info)
            store:dispatch({
                type = "setTradeInfo",
                info = info
            })
        end)
    end)
    waitForChild(ReplicatedStorage, TradeConsts.POPULAR_TRADE_ITEM_DATA_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(p7)
            TradePopularSortData.setPopularTradeItemData(p7)
        end)
    end)
    waitForChild(ReplicatedStorage, TradeConsts.OTHER_TRADE_SERVER_DATA_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(value)
            store:dispatch({
                type = "setOtherTradeServerInfo",
                value = value
            })
        end)
    end)

    local function updatePlayers()
        store:dispatch({
            type = "setInventoryPlayers",
            allPlayers = Players:GetPlayers()
        })
    end

    store:dispatch({
        type = "setInventoryPlayers",
        allPlayers = Players:GetPlayers()
    })
    Players.PlayerAdded:Connect(updatePlayers)
    Players.ChildRemoved:Connect(updatePlayers)
end

function TradeService.checkAlreadyInitiated(player, instance)
    if instance:FindFirstChild(TradeConsts.INITIATIONS_FOLDER_NAME):FindFirstChild((tostring(player.UserId))) then
        return true
    end

    return false
end

function TradeService.acceptInitiation(p8)
    ReplicatedStorage:FindFirstChild(TradeConsts.ACCEPT_TRADE_INITIATION_REMOTE_NAME):FireServer(p8)
end

function TradeService.sendInitiation(p9)
    ReplicatedStorage:WaitForChild(TradeConsts.SEND_TRADE_INITIATION_REMOTE_NAME):FireServer(p9)
end

function TradeService.getTradingWithUserId()
    return TradeService._tradingWithUserId
end

return TradeService
