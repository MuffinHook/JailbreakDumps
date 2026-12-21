local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminPermUtils = require(ReplicatedStorage.App.AdminPermUtils)
local TradePopularSortData = require(script.Parent.TradePopularSortData)
local ItemUtils = require(ReplicatedStorage.App.ItemUtils)
local GarageTranslationUtils = require(ReplicatedStorage.Garage.GarageTranslationUtils)
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)
local StoreData = require(ReplicatedStorage.Game.Garage.StoreData)
local VehicleData = require(ReplicatedStorage.Game.Garage.VehicleData)
local _ = require(ReplicatedStorage.Safes.SafesConsts).SAFE_DATA
local PopularSort = require(ReplicatedStorage.Garage.PopularSort)
local PlayerUtils = require(ReplicatedStorage.Std.PlayerUtils)
local getViewportProps = require(ReplicatedStorage.App.getViewportProps)
local CmdrExtSystem = require(ReplicatedStorage.CmdrExt.CmdrExtSystem)

local function getVehicleDataForMake(make)
    for _, value in ipairs(VehicleData) do
        if value.Make == make then
            return value
        end
    end
end

local ItemSkinList = require(ReplicatedStorage.Game.ItemSkin.ItemSkinList)
local String = require(ReplicatedStorage.Std.String)

local function getItemSkinForName(name)
    for _, value in ipairs(ItemSkinList) do
        if value.Name == name then
            return value
        end
    end
end

local TradeReducerUtils = {}

function TradeReducerUtils.buildItemProps(value)
    local itemProps
    local raw = PopularSort.getRaw()
    local v1 = TradePopularSortData.getPopularTradeItemData() or {}
    local fullName = ItemUtils.getFullNameFromTable(value)
    local viewportProps = getViewportProps(value)
    local v2, v4

    if value.ItemType == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then
        local CategoryName = value.CategoryName
        local ItemName = value.ItemName
        local Item = StoreData.GetItemByName(CategoryName, ItemName)

        if Item then
            if typeof(Item) ~= "table" then
                warn("Missing vehCust for: " .. CategoryName .. "/" .. ItemName)

                return
            end

            if Item.NoTrade then
                return
            end

            local translatedTitle = ItemUtils.getTranslatedTitleFromItemTable(value)
            local categoryTitle = GarageTranslationUtils.getCategoryTitle(CategoryName)

            itemProps = {
                salesIndex = raw[CategoryName] and raw[CategoryName][ItemName],
                categoryName = CategoryName,
                categoryTitle = categoryTitle,
                title = translatedTitle,
                price = Item.Price,
                level = Item.Level,
                season = Item.Season,
                topPct = Item.TopPct,
                vip = Item.VIP,
                getInst = viewportProps.getInst,
                getInstCompare = viewportProps.getInstCompare,
                updateCamera = viewportProps.updateCamera
            }
        else
            warn("Missing vehCust for: " .. CategoryName .. "/" .. ItemName)

            return
        end
    elseif value.ItemType == PlayerDataConsts.VEHICLE_ITEM_TYPE then
        local Make = value.Make

        for _, v5 in ipairs(VehicleData) do
            if v5.Make ~= Make then
                continue
            end

            v2 = v5

            if not v2 then
                warn("Missing vehicleConf for: " .. Make)

                return
            end

            if v2.NoTrade then
                return
            end

            itemProps = {
                categoryTitle = "Vehicle",
                salesIndex = raw.Vehicles[Make],
                title = ItemUtils.getTranslatedTitleFromItemTable(value),
                season = v2.Season,
                level = v2.Level,
                vip = v2.VIP,
                topPct = v2.TopPct,
                getInst = viewportProps.getInst,
                getInstCompare = viewportProps.getInstCompare,
                updateCamera = viewportProps.updateCamera
            }

            if value.Id then
                itemProps.id = value.Id
            end

            itemProps.itemType = assert(value.ItemType, "missing ItemType")
            itemProps.info = {}

            local isOriginalOwner = false

            if value.History then
                local UserId = value.History[1].UserId
                local UserId2 = value.History[#value.History].UserId

                if UserId and UserId2 then
                    isOriginalOwner = if UserId ~= UserId2 then false else true
                end
            end

            itemProps.isOriginalOwner = isOriginalOwner

            local v3 = v1[fullName]

            itemProps.uniqueCirculation = if v3 then v3.UniqueCirculation else 0
            itemProps.timesTraded = if v3 then v3.TimesTraded else 0

            if itemProps.uniqueCirculation > 0 then
                itemProps.tradePopularMetric = itemProps.timesTraded / itemProps.uniqueCirculation
            end

            table.insert(itemProps.info, {
                title = "Monthly Traded",
                value = String.comma(itemProps.timesTraded)
            })
            table.insert(itemProps.info, {
                title = "Monthly Unique",
                value = String.comma(itemProps.uniqueCirculation)
            })

            if value.History then
                local UserId3 = value.History[1].UserId
                local t1 = {
                    title = "Original Owner",
                    value = tostring(UserId3)
                }

                table.insert(itemProps.info, t1)

                if UserId3 then
                    PlayerUtils.promiseNameFromUserId(UserId3):andThen(function(value)
                        t1.value = value
                    end):catch(warn)
                end
            end

            if value.CreationTime then
                table.insert(itemProps.info, {
                    title = "Created At",
                    value = DateTime.fromUnixTimestamp(value.CreationTime):FormatLocalTime("ll", "en-us")
                })
            end

            if AdminPermUtils.hasPerms(Players.LocalPlayer) then
                table.insert(itemProps.info, {
                    title = "Item Id",
                    copy = true,
                    value = value.Id
                })
                table.insert(itemProps.info, {
                    title = "Sign Item",
                    value = "Click To Sign",
                    buttonCallback = function()
                        local UserId = value.History[#value.History].UserId
                        local Id = value.Id
                        local Name = Players.LocalPlayer.Name
                        local v6 = UserId and Players:GetPlayerByUserId(UserId)

                        if v6 and Id and Name then
                            local v7 = ("signItem %s %s %s"):format(v6.Name, Id, Name)

                            CmdrExtSystem.processEntry(v7)
                        end
                    end
                })
            end

            if value.Sign then
                itemProps.signed = value.Sign
            end

            return itemProps
        end

        v2 = nil

        if not v2 then
            warn("Missing vehicleConf for: " .. Make)

            return
        end

        if v2.NoTrade then
            return
        end

        itemProps = {
            categoryTitle = "Vehicle",
            salesIndex = raw.Vehicles[Make],
            title = ItemUtils.getTranslatedTitleFromItemTable(value),
            season = v2.Season,
            level = v2.Level,
            vip = v2.VIP,
            topPct = v2.TopPct,
            getInst = viewportProps.getInst,
            getInstCompare = viewportProps.getInstCompare,
            updateCamera = viewportProps.updateCamera
        }
    elseif value.ItemType == PlayerDataConsts.HOME_ITEM_ITEM_TYPE then
        local ItemName2 = value.ItemName
        local child = ReplicatedStorage.Resource.HomeItem:FindFirstChild(ItemName2)

        if not child then
            warn("Missing homeItemModel for: " .. ItemName2)

            return
        end

        if child:FindFirstChild("NoTrade") then
            return
        end

        local Level = child:FindFirstChild("Level")
        local Season = child:FindFirstChild("Season")
        local TopPct = child:FindFirstChild("TopPct")

        itemProps = {
            categoryTitle = "Furniture",
            title = ItemUtils.getTranslatedTitleFromItemTable(value),
            level = Level ~= nil and Level.Value or nil,
            season = Season ~= nil and Season.Value or nil,
            topPct = TopPct ~= nil and TopPct.Value or nil,
            getInst = viewportProps.getInst,
            getInstCompare = viewportProps.getInstCompare,
            updateCamera = viewportProps.updateCamera
        }
    elseif value.ItemType == PlayerDataConsts.ITEM_SKIN_ITEM_TYPE then
        local SkinName = value.SkinName

        for _, v8 in ipairs(ItemSkinList) do
            if v8.Name ~= SkinName then
                continue
            end

            v4 = v8

            if not v4 or v4.NoTrade then
                return
            end

            itemProps = {
                categoryTitle = "Item Skin",
                title = ItemUtils.getTranslatedTitleFromItemTable(value),
                season = v4.Season,
                level = v4.Level,
                vip = v4.VIP,
                topPct = v4.TopPct,
                getInst = viewportProps.getInst,
                getInstCompare = viewportProps.getInstCompare,
                updateCamera = viewportProps.updateCamera
            }

            if value.Id then
                itemProps.id = value.Id
            end

            itemProps.itemType = assert(value.ItemType, "missing ItemType")
            itemProps.info = {}

            local isOriginalOwner = false

            if value.History then
                local UserId = value.History[1].UserId
                local UserId2 = value.History[#value.History].UserId

                if UserId and UserId2 then
                    isOriginalOwner = if UserId ~= UserId2 then false else true
                end
            end

            itemProps.isOriginalOwner = isOriginalOwner

            local v3 = v1[fullName]

            itemProps.uniqueCirculation = if v3 then v3.UniqueCirculation else 0
            itemProps.timesTraded = if v3 then v3.TimesTraded else 0

            if itemProps.uniqueCirculation > 0 then
                itemProps.tradePopularMetric = itemProps.timesTraded / itemProps.uniqueCirculation
            end

            table.insert(itemProps.info, {
                title = "Monthly Traded",
                value = String.comma(itemProps.timesTraded)
            })
            table.insert(itemProps.info, {
                title = "Monthly Unique",
                value = String.comma(itemProps.uniqueCirculation)
            })

            if value.History then
                local UserId3 = value.History[1].UserId
                local t1 = {
                    title = "Original Owner",
                    value = tostring(UserId3)
                }

                table.insert(itemProps.info, t1)

                if UserId3 then
                    PlayerUtils.promiseNameFromUserId(UserId3):andThen(function(value)
                        t1.value = value
                    end):catch(warn)
                end
            end

            if value.CreationTime then
                table.insert(itemProps.info, {
                    title = "Created At",
                    value = DateTime.fromUnixTimestamp(value.CreationTime):FormatLocalTime("ll", "en-us")
                })
            end

            if AdminPermUtils.hasPerms(Players.LocalPlayer) then
                table.insert(itemProps.info, {
                    title = "Item Id",
                    copy = true,
                    value = value.Id
                })
                table.insert(itemProps.info, {
                    title = "Sign Item",
                    value = "Click To Sign",
                    buttonCallback = function()
                        local UserId = value.History[#value.History].UserId
                        local Id = value.Id
                        local Name = Players.LocalPlayer.Name
                        local v6 = UserId and Players:GetPlayerByUserId(UserId)

                        if v6 and Id and Name then
                            local v7 = ("signItem %s %s %s"):format(v6.Name, Id, Name)

                            CmdrExtSystem.processEntry(v7)
                        end
                    end
                })
            end

            if value.Sign then
                itemProps.signed = value.Sign
            end

            return itemProps
        end

        v4 = nil

        if not v4 or v4.NoTrade then
            return
        end

        itemProps = {
            categoryTitle = "Item Skin",
            title = ItemUtils.getTranslatedTitleFromItemTable(value),
            season = v4.Season,
            level = v4.Level,
            vip = v4.VIP,
            topPct = v4.TopPct,
            getInst = viewportProps.getInst,
            getInstCompare = viewportProps.getInstCompare,
            updateCamera = viewportProps.updateCamera
        }
    elseif value.ItemType == PlayerDataConsts.SAFE_ITEM_TYPE then
        itemProps = {
            categoryTitle = "Safe",
            title = ItemUtils.getTranslatedTitleFromItemTable(value),
            image = viewportProps.image,
            getInstCompare = viewportProps.getInstCompare
        }
    elseif value.ItemType == PlayerDataConsts.CONSUMABLE_ITEM_TYPE then
        itemProps = {
            categoryTitle = "Consumable",
            title = ItemUtils.getTranslatedTitleFromItemTable(value),
            image = viewportProps.image,
            getInstCompare = viewportProps.getInstCompare
        }
    else
        error("Unsupported ItemType", value.ItemType)
    end

    if value.Id then
        itemProps.id = value.Id
    end

    itemProps.itemType = assert(value.ItemType, "missing ItemType")
    itemProps.info = {}

    local isOriginalOwner = false

    if value.History then
        local UserId = value.History[1].UserId
        local UserId2 = value.History[#value.History].UserId

        if UserId and UserId2 then
            isOriginalOwner = if UserId ~= UserId2 then false else true
        end
    end

    itemProps.isOriginalOwner = isOriginalOwner

    local v3 = v1[fullName]

    itemProps.uniqueCirculation = if v3 then v3.UniqueCirculation else 0
    itemProps.timesTraded = if v3 then v3.TimesTraded else 0

    if itemProps.uniqueCirculation > 0 then
        itemProps.tradePopularMetric = itemProps.timesTraded / itemProps.uniqueCirculation
    end

    table.insert(itemProps.info, {
        title = "Monthly Traded",
        value = String.comma(itemProps.timesTraded)
    })
    table.insert(itemProps.info, {
        title = "Monthly Unique",
        value = String.comma(itemProps.uniqueCirculation)
    })

    if value.History then
        local UserId3 = value.History[1].UserId
        local t1 = {
            title = "Original Owner",
            value = tostring(UserId3)
        }

        table.insert(itemProps.info, t1)

        if UserId3 then
            PlayerUtils.promiseNameFromUserId(UserId3):andThen(function(value)
                t1.value = value
            end):catch(warn)
        end
    end

    if value.CreationTime then
        table.insert(itemProps.info, {
            title = "Created At",
            value = DateTime.fromUnixTimestamp(value.CreationTime):FormatLocalTime("ll", "en-us")
        })
    end

    if AdminPermUtils.hasPerms(Players.LocalPlayer) then
        table.insert(itemProps.info, {
            title = "Item Id",
            copy = true,
            value = value.Id
        })
        table.insert(itemProps.info, {
            title = "Sign Item",
            value = "Click To Sign",
            buttonCallback = function()
                local UserId = value.History[#value.History].UserId
                local Id = value.Id
                local Name = Players.LocalPlayer.Name
                local v6 = UserId and Players:GetPlayerByUserId(UserId)

                if v6 and Id and Name then
                    local v7 = ("signItem %s %s %s"):format(v6.Name, Id, Name)

                    CmdrExtSystem.processEntry(v7)
                end
            end
        })
    end

    if value.Sign then
        itemProps.signed = value.Sign
    end

    return itemProps
end

function TradeReducerUtils.getDefaults()
    return {
        userId = nil,
        displayName = nil,
        ready = false,
        accepted = false,
        offerItems = {}
    }
end

function TradeReducerUtils.update(p1, p2)
    local v9 = if p2.reset == true then TradeReducerUtils.getDefaults() else table.clone(p1)

    if p2.userId ~= nil then
        v9.userId = p2.userId
    end

    if p2.displayName ~= nil then
        v9.displayName = p2.displayName
    end

    if p2.ready ~= nil then
        v9.ready = p2.ready
    end

    if p2.accepted ~= nil then
        v9.accepted = p2.accepted
    end

    if p2.itemsOwnedOffering ~= nil then
        local offerItems = {}

        for _, value in ipairs(p2.itemsOwnedOffering) do
            local itemProps = TradeReducerUtils.buildItemProps(value)

            if itemProps then
                table.insert(offerItems, itemProps)
            end
        end

        v9.offerItems = offerItems
    end

    return v9
end

function TradeReducerUtils.addItem(p3, p4)
    local item = p4.item

    assert(item ~= nil, "missing item")

    local v10 = false

    for _, offerItem in ipairs(p3.offerItems) do
        if offerItem.id == item.id then
            v10 = true
            break
        end
    end

    if v10 then
        return p3
    end

    local v11 = table.clone(p3)

    table.insert(v11.offerItems, item)

    return v11
end

function TradeReducerUtils.removeItem(p5, p6)
    local item = p6.item

    assert(item ~= nil, "missing item")

    for i = #p5.offerItems, 1, -1 do
        if p5.offerItems[i].id == item.id then
            local v12 = table.clone(p5)

            table.remove(v12.offerItems, i)

            return v12
        end
    end

    return p5
end

function TradeReducerUtils.removeItemByIndex(p7, p8)
    assert(p8.index ~= nil, "missing item id")

    local v13 = table.clone(p7)

    p7 = nil
    table.remove(v13.offerItems, p8.index)

    return v13
end

return TradeReducerUtils
