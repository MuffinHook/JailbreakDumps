local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Maid = require(ReplicatedStorage.Std.Maid)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local TradeUtils = require(ReplicatedStorage.Trade.TradeUtils)
local TradeConsts = require(ReplicatedStorage.Trade.TradeConsts)
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local SortUtils = require(ReplicatedStorage.Garage.SortUtils)
local EnumSort = require(ReplicatedStorage.Garage.EnumSort)
local TradeInventory = require(script.Parent.TradeInventory)
local TradeOffering = require(script.Parent.TradeOffering)
local store = require(ReplicatedStorage.App.store)

local function playTick()
    if Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
            Volume = 0.15
        })
    end
end

local Trade = Roact.PureComponent:extend("Trade")

Trade.defaultProps = {
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0.5, 0, 0.5, 0),
    anchorPoint = Vector2.new(0.5, 0.5)
}

local function resetInventoryUserEditedValues()
    store:dispatch({
        type = "setTradeInventorySearchText",
        value = ""
    })
    store:dispatch({
        type = "setInventoryPlayer",
        selectedPlayer = Players.LocalPlayer
    })
end

function Trade.init(self)
    self.activeMaid = Maid.new()
    self.categories = TradeUtils.getCategories()
    self:setState({
        inventoryItems = self:_getFilteredInventoryItems(),
        category = self.categories[1]
    })
    self.onClickExitInventory = function()
        resetInventoryUserEditedValues()
        self.props.setInventoryOpen(false)
    end
    self.promptInventory = function()
        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end

        self.props.setInventoryOpen(true)
    end
    self.onClickInventoryItem = function(p2)
        if not self.props.tradeActive or self.props.inventoryPlayers.selectedPlayer ~= Players.LocalPlayer then
            return
        end

        local inventoryItem = self.state.inventoryItems[p2]

        if not self.props.tradeBlocks[inventoryItem.id] then
            local v1 = false

            for _, offerItem in ipairs(self.props.traderMe.offerItems) do
                if offerItem.id == inventoryItem.id then
                    v1 = true
                    break
                end
            end

            if not v1 then
                self.props.addTraderMeOfferItem(inventoryItem)
            else
                self.props.removeTraderMeOfferItem(inventoryItem)
            end

            self.props.setInventoryOpen(false)
            self:_updateMyOffer()
        end

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end
    end
    self.removeTraderMeOfferItemByIndex = function(p3)
        self.props.removeTraderMeOfferItemByIndex(p3)
        self:_updateMyOffer(false)
    end
    self.onClickCategory = function(category)
        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.25
            })
        end

        self:setState({
            category = category
        })

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end
    end
    self.onClickReady = function()
        self.props.onClickReady()
        self:_updateMyOffer(true)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end
    end
    self.onClickUnready = function()
        self.props.onClickUnready()
        self:_updateMyOffer(false)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end
    end
    self.onClickAccept = function()
        ReplicatedStorage:FindFirstChild(TradeConsts.ACCEPT_OFFERING_REMOTE_NAME):FireServer()

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end
    end
    self.onClickDecline = function()
        ReplicatedStorage:FindFirstChild(TradeConsts.DECLINE_OFFERING_REMOTE_NAME):FireServer()

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end
    end
    self.onClickExit = function()
        ReplicatedStorage:FindFirstChild(TradeConsts.EXIT_OFFERING_REMOTE_NAME):FireServer()

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end
    end
    self.onCardFlipped = function()
        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 9846199217, {
                Volume = 0.15
            })
        end
    end
    self.onClickInventoryPlayer = function(selectedPlayer)
        store:dispatch({
            type = "setInventoryPlayer",
            selectedPlayer = selectedPlayer
        })

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end
    end
end

function Trade._updateMyOffer(self, p5)
    if p5 == nil then
        p5 = self.props.traderMe.ready
    end

    local meOfferIds = self:_getMeOfferIds()
    local updateOfferingRemote = ReplicatedStorage:FindFirstChild(TradeConsts.UPDATE_OFFERING_REMOTE_NAME)

    if updateOfferingRemote then
        updateOfferingRemote:FireServer(p5, meOfferIds)
    end
end

function Trade._getMeOfferIds(self)
    return (TableUtils.map(self.props.traderMe.offerItems, function(p7)
        return (assert(p7.id, "missing id itemProp"))
    end))
end

function Trade._getFilteredInventoryItems(self)
    local filteredInventoryItems = {}
    local tradeInventorySearchText = self.props.tradeInventorySearchText

    for _, value in ipairs(self.props.tradeInventory) do
        if TableUtils.hasDesiredValuesShallow(value, self.state.category.match) and (not (tradeInventorySearchText and tradeInventorySearchText ~= "")
            or string.find(value.title:lower(), tradeInventorySearchText:lower(), nil, true)) then
            table.insert(filteredInventoryItems, value)
        end
    end

    table.sort(filteredInventoryItems, SortUtils.getTradeSortFunc(self.props.tradeSort))

    return filteredInventoryItems
end

function Trade._getFilteredInventoryPlayers(self)
    table.sort(self.props.inventoryPlayers.allPlayers, function(a, b)
        if a.UserId == Players.LocalPlayer.UserId then
            return true
        end

        if b.UserId == Players.LocalPlayer.UserId then
            return false
        end

        return a.DisplayName < b.DisplayName
    end)

    if not self.props.tradeActive then
        return self.props.inventoryPlayers
    end

    local filteredInventoryPlayers = {
        allPlayers = {}
    }

    for _, player in self.props.inventoryPlayers.allPlayers do
        if player.UserId == self.props.traderThem.userId or player.UserId == Players.LocalPlayer.UserId then
            table.insert(filteredInventoryPlayers.allPlayers, player)
        end
    end

    filteredInventoryPlayers.selectedPlayer = self.props.inventoryPlayers.selectedPlayer

    return filteredInventoryPlayers
end

function Trade.render(self)
    local seen = {}

    for _, offerItem in ipairs(self.props.traderMe.offerItems) do
        seen[offerItem.id] = true
    end

    if self.props.tradeInventoryOpen then
        local isLocalPlayer = self.props.inventoryPlayers.selectedPlayer == Players.LocalPlayer
        local itemMetadata = {}

        for _, inventoryItem in ipairs(self.state.inventoryItems) do
            local t1 = {}

            if seen[inventoryItem.id] then
                t1.selected = true
            end

            if isLocalPlayer then
                t1.block = self.props.tradeBlocks[inventoryItem.id]
            end

            table.insert(itemMetadata, t1)
        end

        return createElement(TradeInventory, {
            size = self.props.size,
            position = self.props.position,
            anchorPoint = self.props.anchorPoint,
            categories = self.categories,
            category = self.state.category,
            items = self.state.inventoryItems,
            itemMetadata = itemMetadata,
            onClickExit = self.onClickExitInventory,
            onClickItem = self.onClickInventoryItem,
            onClickCategory = self.onClickCategory,
            onCardFlipped = self.onCardFlipped,
            onSelectSort = self.props.onSelectSort,
            inventoryPlayers = self:_getFilteredInventoryPlayers(),
            onClickInventoryPlayer = self.onClickInventoryPlayer,
            sortId = self.props.tradeSort,
            showChat = self.props.tradeActive,
            tradeChatMessages = self.props.tradeChatMessages
        })
    end

    if self.props.tradeActive then
        local msg = ""

        if self.props.tradeInfo then
            if self.props.tradeInfo.msg then
                msg = self.props.tradeInfo.msg
            elseif self.props.tradeInfo.debugProbability then
                msg = ("P(you better) [debug] = %.1f%%"):format(self.props.tradeInfo.debugProbability * 100)
            end
        end

        return createElement(TradeOffering, {
            size = self.props.size,
            position = self.props.position,
            anchorPoint = self.props.anchorPoint,
            traderMe = self.props.traderMe,
            traderThem = self.props.traderThem,
            promptInventory = self.promptInventory,
            removeTraderMeOfferItem = self.removeTraderMeOfferItemByIndex,
            onClickReady = self.onClickReady,
            onClickUnready = self.onClickUnready,
            onClickAccept = self.onClickAccept,
            onClickDecline = self.onClickDecline,
            onClickExit = self.onClickExit,
            onCardFlipped = self.onCardFlipped,
            infoMessage = msg,
            showChat = self.props.tradeActive,
            tradeChatMessages = self.props.tradeChatMessages
        })
    end
end

function Trade.didUpdate(self, prevProps, prevState)
    if self.state.category ~= prevState.category
        or self.props.tradeInventory ~= prevProps.tradeInventory
        or self.props.tradeInventorySearchText ~= prevProps.tradeInventorySearchText
        or self.props.tradeSort ~= prevProps.tradeSort then
        self:setState({
            inventoryItems = self:_getFilteredInventoryItems()
        })
    end

    if self.props.tradeActive ~= prevProps.tradeActive then
        if not self.props.tradeActive then
            self.activeMaid:DoCleaning()
            self:setState({
                category = self.categories[1]
            })
            self.props.setInventoryOpen(false)
            self.props.resetTradeInfo()
        end

        if self.props.tradeActive then
            self.activeMaid:GiveTask(ActionButtonService.pushHide())
        end
    end

    if self.props.tradeInventoryOpen and self.props.tradeInventoryOpen ~= prevProps.tradeInventoryOpen then
        resetInventoryUserEditedValues()
    end
end

return RoactRodux.connect(function(state, _)
    return {
        traderMe = state.traderMe,
        traderThem = state.traderThem,
        tradeInventory = state.tradeInventory,
        tradeInventorySearchText = state.tradeInventorySearchText,
        tradeCategory = state.tradeCategory,
        tradeActive = state.tradeActive,
        tradeSort = state.tradeSort,
        tradeInventoryOpen = state.tradeInventoryOpen,
        tradeInfo = state.tradeInfo,
        inventoryPlayers = state.inventoryPlayers,
        tradeChatMessages = state.tradeChatMessages,
        tradeBlocks = state.tradeBlocks
    }
end, function(dispatch)
    return {
        onClickReady = function(_)
            dispatch({
                type = "updateTraderMe",
                ready = true
            })
        end,
        onClickUnready = function()
            dispatch({
                type = "updateTraderMe",
                ready = false
            })
        end,
        addTraderMeOfferItem = function(item)
            dispatch({
                type = "addTraderMeOfferItem",
                item = item
            })
        end,
        removeTraderMeOfferItem = function(item)
            dispatch({
                type = "removeTraderMeOfferItem",
                item = item
            })
        end,
        removeTraderMeOfferItemByIndex = function(index)
            dispatch({
                type = "removeTraderMeOfferItemByIndex",
                index = index
            })
        end,
        onSelectSort = function(p14)
            if Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                    Volume = 0.15
                })
            end

            dispatch({
                type = "setTradeSortId",
                sortId = if p14 == EnumSort.Newest then EnumSort.Popular
                    elseif p14 == EnumSort.Popular then EnumSort.Alphabetical
                    elseif p14 == EnumSort.Alphabetical then EnumSort.Newest
                    else nil
            })
        end,
        setInventoryOpen = function(value)
            dispatch({
                type = "setTradeInventoryOpen",
                value = value
            })
        end,
        resetTradeInfo = function()
            dispatch({
                type = "setTradeInfo",
                info = nil
            })
        end
    }
end)(Trade)
