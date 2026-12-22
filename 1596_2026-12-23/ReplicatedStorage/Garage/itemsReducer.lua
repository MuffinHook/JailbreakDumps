local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")
local GarageItemUtils = require(script.Parent.GarageItemUtils)
local GarageUtils = require(script.Parent.GarageUtils)
local ItemUtils = require(ReplicatedStorage.App.ItemUtils)
local Rodux = require(ReplicatedStorage.Rodux)
local StoreData = require(ReplicatedStorage.Game.Garage.StoreData)
local SortUtils = require(script.Parent.SortUtils)
local PopularSort = require(script.Parent.PopularSort)
local getDefaultVehicleModel = require(ReplicatedStorage.Game.getDefaultVehicleModel)
local VehicleData = require(ReplicatedStorage.Game.Garage.VehicleData)
local GarageConsts = require(ReplicatedStorage.Game.Garage.GarageConsts)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local Customize = require(ReplicatedStorage.Game.Garage.Customize)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local VehicleConf = require(ReplicatedStorage.Game.Garage.VehicleConf)
local SaleConsts = require(ReplicatedStorage.Sale.SaleConsts)
local SaleShared = require(ReplicatedStorage.Sale.SaleShared)
local CreatorValues = require(ReplicatedStorage.Trade.CreatorValues)

local function updateVehicleCamera(camera, p1)
    local v1 = os.clock() / 2

    camera.CFrame = CFrame.Angles(0, v1 % 6.283185307179586, 0) * CFrame.Angles(math.sin(v1 * 0.5) * 0.25 - 0.3, 0, 0) * CFrame.new(
        0,
        0,
        p1.BoundingBox.Size.Magnitude * 0.8
    )
end

local function cleanup(p2)
    if p2.inst then
        p2.inst:Destroy()
        p2.inst = nil
    end

    p2.updateCamera = nil
end

local function setPageSpawn(state, action)
    local t1 = {}

    for _, value in ipairs(state) do
        if value.inst then
            value.inst:Destroy()
            value.inst = nil
        end

        value.updateCamera = nil
    end

    local raw = PopularSort.getRaw()

    for i = 1, #VehicleData do
        local v2 = VehicleData[i]

        if not v2.NoGarageUI
            and (not v2.NoMainWorldGarageSpawn or not RunUtils.isMainWorld())
            and (not v2.NoTradeWorldGarageSpawn or not RunUtils.isTradeWorld()) then
            local vehicle = raw.Vehicles[v2.Make]

            if v2.Make == "Camaro" then
                vehicle = 0
            end

            local vehicleItemTable = ItemUtils.createVehicleItemTable(v2.Make)
            local fullName = ItemUtils.getFullNameFromTable(vehicleItemTable)
            local Price = v2.Price
            local Price2

            if SaleShared.isVehicleOnSale(v2.Make) then
                vehicle = -i
                Price2 = Price
                Price = math.floor(Price * SaleConsts.VEHICLE_PRICE_MULTIPLIER)
            end

            local t2 = {
                primaryIndex = i,
                salesIndex = vehicle,
                vehicleType = v2.Type,
                vehicleMake = v2.Make,
                hiddenAll = v2.HiddenAll,
                limited = GarageUtils.isVehicleLimited(v2),
                lite = v2.Lite or SaleShared.isVehicleOnSale(v2.Make),
                name = v2.Make,
                title = ItemUtils.getTranslatedTitleFromItemTable(vehicleItemTable),
                offSalePrice = Price2,
                price = Price,
                priceText = if v2.DynamicPrice then "! ! ! ! ! !" else nil,
                buyInWorldPosition = if v2.DynamicPrice then v2.DynamicPrice.buyPosition else nil,
                level = v2.Level,
                season = v2.Season,
                getInst = function()
                    return getDefaultVehicleModel(v2.Make, v2.Type)
                end,
                updateCamera = updateVehicleCamera,
                creatorName = CreatorValues[fullName] and CreatorValues[fullName].CreatorName,
                aerialOnly = v2.AerialSpawn
            }

            t2.available = if v2.NoMainWorldGarageSpawn then not RunUtils.isMainWorld()
                and (if v2.NoTradeWorldGarageSpawn then not RunUtils.isTradeWorld() and not t2.limited else not t2.limited) elseif v2.NoTradeWorldGarageSpawn then not RunUtils.isTradeWorld() and not t2.limited else not t2.limited
            table.insert(t1, t2)
        end
    end

    if action.sortId then
        table.sort(t1, SortUtils.getSortFunc(action.sortId))
    end

    return t1
end

local function setCategory(state, action)
    assert(action.categoryName ~= nil, "missing category Name")

    for _, value in ipairs(state) do
        if value.inst then
            value.inst:Destroy()
            value.inst = nil
        end

        value.updateCamera = nil
    end

    local categoryName = action.categoryName
    local Category = StoreData.GetCategoryByName(categoryName)
    local t3 = {}
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()
    local raw = PopularSort.getRaw()

    for primaryIndex, v3 in if Category.GetItems then Category.GetItems() else Category.Items do
        local CategoryName = v3.CategoryName or categoryName
        local v4 = if CategoryName ~= categoryName then StoreData.GetCategoryByName(CategoryName) else Category
        local v5 = not v3.NoGarageUI

        if LocalVehiclePacket then
            if v3.Makes and not v3.Makes[LocalVehiclePacket.Make] then
                v5 = false
            end

            if Category.IsValidForMake and not Category.IsValidForMake(v3) then
                v5 = false
            end

            local v6 = VehicleConf.MAP_CATEGORY_TO_FUNC[CategoryName]

            if v6 and not v6(LocalVehiclePacket) then
                v5 = false
            end
        end

        if v5 then
            local Name = v3.Name
            local salesIndex = raw[CategoryName] and raw[CategoryName][Name]
            local vehicleCustomizationItemOwned = GarageItemUtils.getVehicleCustomizationItemOwned(CategoryName, Name)
            local Price = v3.Price
            local Price2

            if SaleShared.isVehicleCustomizationOnSale(CategoryName, Name) then
                Price2 = Price
                Price = math.floor(Price * SaleConsts.VEHICLE_CUSTOMIZATION_PRICE_MULTIPLIER)
                salesIndex = -primaryIndex
            end

            if v3.FakeLimited then
                salesIndex = -primaryIndex
            end

            local fullName = ItemUtils.getFullNameFromTable(vehicleCustomizationItemOwned)
            local translatedTitle = ItemUtils.getTranslatedTitleFromItemTable(vehicleCustomizationItemOwned)
            local t4 = {
                id = fullName,
                primaryIndex = primaryIndex,
                salesIndex = salesIndex,
                name = v3.Name,
                title = translatedTitle,
                offSalePrice = Price2,
                price = Price,
                hiddenAll = v3.HiddenAll,
                limited = GarageUtils.isVehicleCustomizationLimited(v3),
                isNone = v3.None,
                level = v3.Level,
                season = v3.Season,
                topPct = v3.TopPct,
                vip = v3.VIP,
                groupId = v3.GroupId,
                categoryName = CategoryName,
                getInst = function()
                    return v4.GetInstance(v3)
                end,
                updateCamera = v4.Update,
                onItemSelected = v4.onItemSelected ~= nil and function()
                    return v4.onItemSelected(v3)
                end,
                creatorName = CreatorValues[fullName] and CreatorValues[fullName].CreatorName,
                fakeLimited = v3.FakeLimited
            }

            t4.available = not t4.limited
            table.insert(t3, t4)
        end
    end

    if action.sortId then
        table.sort(t3, SortUtils.getSortFunc(action.sortId))
    end

    return t3
end

local function setPageSaves()
    local t5 = {}

    for i = 1, GarageConsts.NUM_SAVE_SLOTS do
        local t6 = {
            available = true,
            name = "s" .. i,
            title = ("Save #%d"):format(i),
            vip = GarageConsts.NUM_FREE_SAVE_SLOTS < i,
            getInstForSelection = function(p3)
                local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()
                local defaultVehicleModel = getDefaultVehicleModel(LocalVehiclePacket.Make, LocalVehiclePacket.Type)
                local Map = StoreData.GetMapFromSelection(p3)
                local t7 = {
                    Model = defaultVehicleModel,
                    Make = LocalVehiclePacket.Make,
                    Type = LocalVehiclePacket.Type
                }

                Customize.ApplyAll(Map, t7, p3)

                return defaultVehicleModel
            end,
            updateCamera = updateVehicleCamera
        }

        table.insert(t5, t6)
    end

    return t5
end

return Rodux.createReducer({}, {
    setCategory = function(state, action)
        return (setCategory(state, action))
    end,
    setSaveSlot = function()
        return (setPageSaves())
    end,
    setPage = function(state, action)
        local pageName = action.pageName

        if pageName == "Spawn" then
            return (setPageSpawn(state, action))
        end

        if pageName == "Customize" then
            return (setCategory(state, action))
        end

        if pageName == "Saves" then
            return (setPageSaves())
        end

        error("Page not handled by itemsReducer")
    end,
    setSort = function(state, action)
        assert(action.id ~= nil, "missing sort id")

        local id = action.id
        local t8 = {}

        for i = 1, #state do
            table.insert(t8, state[i])
        end

        table.sort(t8, SortUtils.getSortFunc(id))

        return t8
    end
})
