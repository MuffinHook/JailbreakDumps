local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VehicleConf = require(ReplicatedStorage.Game.Garage.VehicleConf)
local VehicleData = require(ReplicatedStorage.Game.Garage.VehicleData)
local SaleConsts = require(ReplicatedStorage.Sale.SaleConsts)
local SaleUtils = require(ReplicatedStorage.Sale.SaleUtils)
local GarageUtils = require(ReplicatedStorage.Garage.GarageUtils)
local OwnershipConsts = require(ReplicatedStorage.Ownership.OwnershipConsts)
local Signal = require(ReplicatedStorage.Std.Signal)
local Interval = require(ReplicatedStorage.Std.Interval)
local SaleShared = {}

SaleShared.onSaleRefresh = Signal.new()

local nextSaleTime = SaleUtils.getNextSaleTime()

Interval.every(1):Connect(function()
    local nextSaleTime2 = SaleUtils.getNextSaleTime()

    if nextSaleTime + 0.01 < nextSaleTime2 then
        nextSaleTime = nextSaleTime2
        SaleShared.onSaleRefresh:Fire()
    end
end)

local function canVehicleCustomizationGoOnSale(p1)
    local v1 = not GarageUtils.isVehicleCustomizationLimited(p1)

    if v1 then
        v1 = not p1.None

        if v1 then
            v1 = if p1.Price then p1.Price < 1000000 and p1.Price > 0 else false

            if v1 then
                v1 = not p1.NoGarageUI
            end
        end
    end

    return v1
end

local function canVehicleGoOnSale(p2)
    local v2 = not GarageUtils.isVehicleLimited(p2)

    if v2 then
        v2 = not p2.None

        if v2 then
            v2 = if p2.Price then p2.Price < 1000000 and p2.Price > 0 else false

            if v2 then
                v2 = not p2.NoGarageUI and not p2.NoMainWorldGarageSpawn and not p2.ExcludeFromSale
            end
        end
    end

    return v2
end

local function applySeededSort(list, p3: string)
    table.sort(list, function(a, b)
        return a.Pointer[p3] < b.Pointer[p3]
    end)

    local numSalesPassed = SaleUtils.getNumSalesPassed()
    local random = Random.new(numSalesPassed)

    for _, value in list do
        value.SortNumber = random:NextNumber()
    end

    table.sort(list, function(a, b)
        return a.SortNumber < b.SortNumber
    end)
end

local function _getOnSaleVehicleCustomizations()
    local list = {}
    local seen = {}

    for _, name in VehicleConf.CATEGORIES do
        if name ~= SaleConsts.CATEGORY_NAME
            and not OwnershipConsts.COLOR_CATEGORY_TYPES[name]
            and not OwnershipConsts.TEXTURE_CATEGORY_TYPES[name] then
            for _, item in require(ReplicatedStorage.Game.Garage.StoreData:FindFirstChild(name)).Items do
                table.insert(list, {
                    CategoryName = name,
                    Pointer = item
                })
            end

            seen[name] = true
        end
    end

    local n1 = 0

    for _, _ in seen do
        n1 += 1
    end

    applySeededSort(list, "Name")

    local pointer_2s = {}
    local t1 = {}
    local t2 = {}

    for _, value in list do
        local CategoryName = value.CategoryName
        local Pointer = value.Pointer
        local v3 = not GarageUtils.isVehicleCustomizationLimited(Pointer)

        if v3 then
            v3 = not Pointer.None

            if v3 then
                v3 = if Pointer.Price then Pointer.Price < 1000000 and Pointer.Price > 0 else false

                if v3 then
                    v3 = not Pointer.NoGarageUI
                end
            end
        end

        if v3 and not t2[CategoryName] then
            local Pointer = table.clone(value.Pointer)

            Pointer.CategoryName = CategoryName
            table.insert(pointer_2s, Pointer)

            if not t1[CategoryName] then
                t1[CategoryName] = {}
            end

            t1[CategoryName][value.Pointer.Name] = true
            t2[CategoryName] = true
        end

        if #pointer_2s >= SaleConsts.NUM_VEHICLE_CUSTOMIZATIONS then
            break
        end
    end

    return pointer_2s, t1
end

local function _getOnSaleVehicles()
    local list = {}

    for _, pointer in VehicleData do
        table.insert(list, {
            Pointer = pointer
        })
    end

    applySeededSort(list, "Make")

    local pointers = {}
    local seen = {}

    for _, value in list do
        local Pointer = value.Pointer
        local v4 = not GarageUtils.isVehicleLimited(Pointer)

        if v4 then
            v4 = not Pointer.None

            if v4 then
                v4 = if Pointer.Price then Pointer.Price < 1000000 and Pointer.Price > 0 else false

                if v4 then
                    v4 = not Pointer.NoGarageUI and not Pointer.NoMainWorldGarageSpawn and not Pointer.ExcludeFromSale
                end
            end
        end

        if v4 then
            table.insert(pointers, value.Pointer)
            seen[value.Pointer.Make] = true
        end

        if #pointers >= SaleConsts.NUM_VEHICLES then
            break
        end
    end

    return pointers, seen
end

SaleShared._cachedOnSaleVehicleCustomizations = nil
SaleShared._cachedOnSaleVehicleCustomizationsMap = nil

local function cacheOnSaleVehicleCustomizationsIfNeeded()
    if SaleShared._cachedOnSaleVehicleCustomizations == nil then
        SaleShared._cachedOnSaleVehicleCustomizations, SaleShared._cachedOnSaleVehicleCustomizationsMap = _getOnSaleVehicleCustomizations()

        local duration = math.min(60, SaleUtils.getTimeToNextSale() - 1)

        task.delay(duration, function()
            SaleShared._cachedOnSaleVehicleCustomizations = nil
            SaleShared._cachedOnSaleVehicleCustomizationsMap = nil
        end)
    end
end

function SaleShared.getOnSaleVehicleCustomizations()
    cacheOnSaleVehicleCustomizationsIfNeeded()

    return SaleShared._cachedOnSaleVehicleCustomizations
end

function SaleShared.isVehicleCustomizationOnSale(categoryName: string, itemName: string)
    assert(categoryName ~= nil, "categoryName must not be nil")
    assert(itemName ~= nil, "itemName must not be nil")
    cacheOnSaleVehicleCustomizationsIfNeeded()

    return SaleShared._cachedOnSaleVehicleCustomizationsMap[categoryName] ~= nil
        and SaleShared._cachedOnSaleVehicleCustomizationsMap[categoryName][itemName] == true
end

SaleShared._cachedOnSaleVehicles = nil
SaleShared._cachedOnSaleVehiclesMap = nil

local function cacheOnSaleVehiclesIfNeeded()
    if SaleShared._cachedOnSaleVehicles == nil then
        SaleShared._cachedOnSaleVehicles, SaleShared._cachedOnSaleVehiclesMap = _getOnSaleVehicles()

        local duration = math.min(60, SaleUtils.getTimeToNextSale() - 1)

        task.delay(duration, function()
            SaleShared._cachedOnSaleVehicles = nil
            SaleShared._cachedOnSaleVehiclesMap = nil
        end)
    end
end

function SaleShared.getOnSaleVehicles()
    cacheOnSaleVehiclesIfNeeded()

    return SaleShared._cachedOnSaleVehicles
end

function SaleShared.isVehicleOnSale(vehicleMake: string)
    assert(vehicleMake ~= nil, "vehicleMake must not be nil")
    cacheOnSaleVehiclesIfNeeded()

    return SaleShared._cachedOnSaleVehiclesMap[vehicleMake] == true
end

return SaleShared
