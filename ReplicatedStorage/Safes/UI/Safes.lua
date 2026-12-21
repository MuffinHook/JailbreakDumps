local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
require(ReplicatedStorage.Std.String)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local SafesConsts = require(ReplicatedStorage.Safes.SafesConsts)
local SAFE_DATA = SafesConsts.SAFE_DATA
local getItemPropsFromRewardData = require(ReplicatedStorage.RewardSpinner.getItemPropsFromRewardData)
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)
local ItemOwnershipUtils = require(ReplicatedStorage.App.ItemOwnershipUtils)
local SafesInventory = require(script.Parent.SafesInventory)
local SafesShop = require(script.Parent.SafesShop)
local Safes = Roact.PureComponent:extend("Safes")

Safes.defaultProps = {
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0),
    anchorPoint = Vector2.new(0, 0)
}

function Safes.init(self)
    self:_computeShopItems()
    self:_computeShopSidebarItems()
    self.onSelectBuySafes = function()
        self.props.setSafesInventoryOpen(false)
    end
    self.onSelectOpenSafes = function()
        self.props.setSafesInventoryOpen(true)
    end
    self.onSelectExit = function()
        self.props.setSafesOpen(false)
    end
    self.onSelectPurchase = function()
        local typeEnum = self.state.shopSidebarItems[self.props.safesSelectedTypeEnum].typeEnum

        assert(typeEnum ~= nil, "missing typeEnum")
        ReplicatedStorage:FindFirstChild(SafesConsts.SAFE_PURCHASE_REMOTE_NAME):FireServer(typeEnum)
    end
    self.onSafeOpen = function(p2)
        ReplicatedStorage:FindFirstChild(SafesConsts.SAFE_OPEN_REMOTE_NAME):FireServer(p2)
    end
end

function Safes._isRewardOwned(self, value)
    if value.Type ~= "UniqueItem" then
        return false
    end

    if value.ItemType == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then
        local CategoryName = value.CategoryName
        local ItemName = value.ItemName

        if not CategoryName or not ItemName then
            return false
        end

        return ItemOwnershipUtils.isVehicleCustomizationOwned(CategoryName, ItemName)
    end

    if value.ItemType == PlayerDataConsts.VEHICLE_ITEM_TYPE then
        local Make = value.Make

        if not Make then
            return false
        end

        return ItemOwnershipUtils.isVehicleOwned(Make)
    end

    if value.ItemType ~= PlayerDataConsts.HOME_ITEM_ITEM_TYPE then
        return false
    end

    local ItemName = value.ItemName

    if not ItemName then
        return false
    end

    return ItemOwnershipUtils.isHomeItemOwned(ItemName)
end

function Safes._computeShopItems(self)
    local shopItems = {}

    for _, value in SAFE_DATA[self.props.safesSelectedTypeEnum].RewardData do
        local itemProps = getItemPropsFromRewardData(value)

        itemProps.owned = self:_isRewardOwned(value)
        table.insert(shopItems, itemProps)
    end

    table.sort(shopItems, function(a, b)
        if a.rarityIndex == b.rarityIndex then
            return a.title < b.title
        end

        return a.rarityIndex > b.rarityIndex
    end)
    self:setState({
        shopItems = shopItems
    })
end

function Safes._computeShopSidebarItems(self)
    local shopSidebarItems = {}

    for typeEnum, value in SAFE_DATA do
        table.insert(shopSidebarItems, {
            typeEnum = typeEnum,
            imageId = value.ImageId
        })
    end

    self:setState({
        shopSidebarItems = shopSidebarItems
    })
end

function Safes.render(self)
    if not self.props.open then
        return
    end

    local sidebarItemMetadata = {}

    for i = 1, #self.state.shopSidebarItems do
        local typeEnum = self.state.shopSidebarItems[i].typeEnum
        local t1 = {
            count = 0
        }

        if typeEnum == self.props.safesSelectedTypeEnum then
            t1.selected = true
        end

        t1.onSelect = function()
            self.props.setSafesSelectedSafeTypeEnum(typeEnum)
        end
        sidebarItemMetadata[typeEnum] = t1
    end

    for _, safesInventoryItem in self.props.safesInventoryItems do
        sidebarItemMetadata[safesInventoryItem.typeEnum].count += 1
    end

    if not self.props.inventoryOpen then
        return createElement(SafesShop, {
            size = self.props.size,
            position = self.props.position,
            anchorPoint = self.props.anchorPoint,
            items = self.state.shopItems,
            sidebarItems = self.state.shopSidebarItems,
            sidebarItemMetadata = sidebarItemMetadata,
            selectedSafeTierData = SAFE_DATA[self.props.safesSelectedTypeEnum],
            onSelectOpenSafes = self.onSelectOpenSafes,
            onSelectExit = self.onSelectExit,
            onSelectPurchase = self.onSelectPurchase,
            policyCashAvailable = self.props.policyCashAvailable
        })
    end

    local filtered = TableUtils.filter(self.props.safesInventoryItems, function(p7)
        return p7.typeEnum == self.props.safesSelectedTypeEnum
    end)
    local itemMetadata = {}

    for i = 1, #filtered do
        local v1 = filtered[i]
        local t2 = {}

        t2.onSelect = function()
            self.onSafeOpen(v1.itemOwnedId)
        end
        table.insert(itemMetadata, t2)
    end

    return createElement(SafesInventory, {
        size = self.props.size,
        position = self.props.position,
        anchorPoint = self.props.anchorPoint,
        sidebarItems = self.state.shopSidebarItems,
        sidebarItemMetadata = sidebarItemMetadata,
        items = filtered,
        itemMetadata = itemMetadata,
        onSelectBuySafes = self.onSelectBuySafes,
        onSelectExit = self.onSelectExit
    })
end

function Safes.didUpdate(self, prevProps, _)
    if self.props.safesSelectedTypeEnum ~= prevProps.safesSelectedTypeEnum
        or self.props.garageOwned ~= prevProps.garageOwned then
        self:_computeShopItems()
    end
end

return RoactRodux.connect(function(state, _)
    return {
        safesSelectedTypeEnum = state.safesSelectedTypeEnum,
        safesInventoryItems = state.safesInventoryItems,
        inventoryOpen = state.safesInventoryOpen,
        open = state.safesOpen,
        garageOwned = state.garageOwned
    }
end, function(dispatch)
    return {
        setSafesSelectedSafeTypeEnum = function(typeEnum)
            dispatch({
                type = "setSafesSelectedSafeTypeEnum",
                typeEnum = typeEnum
            })
        end,
        setSafesInventoryOpen = function(value)
            dispatch({
                type = "setSafesInventoryOpen",
                value = value
            })
        end,
        setSafesOpen = function(value)
            dispatch({
                type = "setSafesOpen",
                value = value
            })
        end
    }
end)(Safes)
