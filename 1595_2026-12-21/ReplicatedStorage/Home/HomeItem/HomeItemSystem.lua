local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BigButtonService = require(ReplicatedStorage.App.BigButtonService)
local CashBuyUI = require(ReplicatedStorage.Game.CashBuyUI)
local HomeConsts = require(ReplicatedStorage.Home.HomeConsts)
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local HomeApp = require(ReplicatedStorage.Home.UI.HomeApp)
local homeStore = require(ReplicatedStorage.Home.homeStore)
require(ReplicatedStorage.Module.Confirmation)
require(ReplicatedStorage.Module.Format)
local Audio = require(ReplicatedStorage.Std.Audio)
local Utils = require(ReplicatedStorage.EzUi.Utils)
local Interval = require(ReplicatedStorage.Std.Interval)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local HomeItemBinder = require(script.Parent.HomeItemBinder)
local HomeSystem = require(script.Parent.Parent.HomeSystem)
local HomeItemConsts = require(script.Parent.HomeItemConsts)
local HomeItemSystem = {}

HomeItemSystem._inventory = {}
HomeItemSystem._maid = Maid.new()
HomeItemSystem.onCustomizeStarted = Signal.new()
HomeItemSystem.onCustomizeEnded = Signal.new()
HomeItemSystem.onAttemptPlaceItem = Signal.new()
HomeItemSystem.onAttemptDeleteItem = Signal.new()

function HomeItemSystem.init()
    HomeItemBinder:Start()

    local HomeItemGui = Roact.mount(
        createElement("ScreenGui", {
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 8,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        }, {
            Roact.createElement(RoactRodux.StoreProvider, {
                store = homeStore
            }, {
                HomeContainer = createElement("Frame", {
                    BackgroundTransparency = 1,
                    Size = if Utils.isSmallScreen() then UDim2.fromScale(0.7, 0.5) else UDim2.fromScale(0.6, 0.5),
                    Position = UDim2.fromScale(0.5, 0.08),
                    AnchorPoint = Vector2.new(0.5, 0)
                }, {
                    UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
                        AspectRatio = 3
                    }),
                    HomeApp = createElement(HomeApp, {
                        aspectRatio = 3,
                        verticalPaddingRatio = 128,
                        attemptPlaceItem = function(p1)
                            if p1.module == "HomeItem" then
                                HomeItemSystem.onAttemptPlaceItem:Fire(p1)
                            else
                                HomeItemSystem.attemptEquip(p1.module, p1.name)
                            end
                        end,
                        attemptPreviewItem = function(p2)
                            HomeItemSystem.attemptPreview(p2.module, p2.name)
                        end,
                        attemptPurchaseItem = function(p3)
                            HomeItemSystem.attemptPurchase(p3.module, p3.name)
                        end,
                        attemptDeleteItem = function()
                            HomeItemSystem.onAttemptDeleteItem:Fire()
                        end,
                        promptCashPurchase = function()
                            homeStore:dispatch({
                                type = "setVisible",
                                value = false
                            })
                            CashBuyUI.Open()
                        end,
                        onSettingChanged = function(p4: string, p5: boolean)
                            HomeSystem.queryCurrentStandingHome():SetSavedSetting(p4, p5)
                        end,
                        exit = function()
                            homeStore:dispatch({
                                type = "setVisible",
                                value = false
                            })

                            local v1 = HomeSystem.queryCurrentStandingHome()

                            if v1 then
                                v1:ReplicateCustomizing(false)
                                HomeItemSystem.onCustomizeEnded:Fire(v1)
                            end
                        end
                    })
                })
            })
        }),
        Players.LocalPlayer.PlayerGui,
        "HomeItemGui"
    )

    HomeItemSystem._maid:GiveTask(function()
        Roact.unmount(HomeItemGui)
    end)

    local t1 = {
        name = "Home",
        imageId = 13218368809,
        displayOrder = 100,
        enabled = false,
        onClick = function()
            if Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                    Volume = 0.15
                })
            end

            local value = not homeStore:getState().visible

            homeStore:dispatch({
                type = "setVisible",
                value = value
            })

            local v2 = HomeSystem.queryCurrentStandingHome()

            if v2 then
                v2:ReplicateCustomizing(value)

                if value then
                    HomeItemSystem.onCustomizeStarted:Fire()
                else
                    HomeItemSystem.onCustomizeEnded:Fire(v2)
                end
            end
        end
    }

    BigButtonService.add(t1)

    local function updateButtonVisibility(p6)
        local v3 = HomeSystem.queryCurrentStandingHome()
        local v4 = (v3 and v3:HasPermissionToEdit(Players.LocalPlayer)) == true
        local enabled = t1.enabled

        if v4 == enabled then
            return
        end

        t1.enabled = v4
        BigButtonService.triggerUpdate:Fire()

        if enabled and not v4 then
            p6:ReplicateCustomizing(false)
            HomeItemSystem.onCustomizeEnded:Fire(p6)
            homeStore:dispatch({
                type = "setVisible",
                value = false
            })
        end
    end

    local maid = Maid.new()

    HomeSystem.onEntered:Connect(function(p7)
        maid:DoCleaning()
        updateButtonVisibility(p7)
        maid:GiveTask(Interval.every(1):Connect(function()
            updateButtonVisibility(p7)
        end))
    end)
    HomeSystem.onExited:Connect(function(p8)
        maid:DoCleaning()
        updateButtonVisibility(p8)
    end)
    HomeSystem.onEntered:Connect(function(value)
        homeStore:dispatch({
            type = "setHome",
            value = value
        })
    end)
    HomeSystem.onExited:Connect(function()
        homeStore:dispatch({
            type = "setHome",
            value = nil
        })
    end)
    HomeItemSystem.onCustomizeEnded:Connect(function(p9)
        HomeItemSystem.resetHomeCustomizationToEquipped(p9)
    end)
    HomeSystem.onEntered:Connect(function(p10)
        local settingsFolder = p10._obj:FindFirstChild(HomeConsts.SETTINGS_FOLDER_NAME)

        RxInstanceUtils.observeChildren(settingsFolder, function(instance, maid)
            local function update()
                homeStore:dispatch({
                    type = "setSavedSetting",
                    key = instance.Name,
                    value = instance.Value
                })
            end

            homeStore:dispatch({
                type = "setSavedSetting",
                key = instance.Name,
                value = instance.Value
            })
            maid:GiveTask(instance:GetPropertyChangedSignal("Value"):Connect(update))
        end)
    end)
    waitForChild(ReplicatedStorage, HomeItemConsts.UPDATE_INVENTORY_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(value)
            homeStore:dispatch({
                type = "setInventory",
                value = value
            })
        end)
    end):catch(warn)
    waitForChild(ReplicatedStorage, HomeItemConsts.UPDATE_EQUIPPED_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(value)
            homeStore:dispatch({
                type = "setEquipped",
                value = value
            })
        end)
    end):catch(warn)

    local function updateQuantityPlaced()
        homeStore:dispatch({
            type = "setQuantityPlaced",
            value = HomeItemSystem.getQuantityPlaced(Players.LocalPlayer)
        })
    end

    homeStore:dispatch({
        type = "setQuantityPlaced",
        value = HomeItemSystem.getQuantityPlaced(Players.LocalPlayer)
    })
    HomeItemBinder:GetClassAddedSignal():Connect(function(homeItem)
        homeStore:dispatch({
            type = "setQuantityPlaced",
            value = HomeItemSystem.getQuantityPlaced(Players.LocalPlayer)
        })
        homeItem._maid:GiveTask(updateQuantityPlaced)
    end)
end

function HomeItemSystem.getQuantityPlaced(player)
    assert(player ~= nil)

    local quantityPlaced = {}

    for _, value in ipairs(HomeItemBinder:GetAll()) do
        if value:GetOwner() == player then
            local Name = value._obj.Name

            quantityPlaced[Name] = (quantityPlaced[Name] or 0) + 1
        end
    end

    return quantityPlaced
end

function HomeItemSystem.attemptPurchase(module, name)
    ReplicatedStorage:FindFirstChild(HomeItemConsts.PURCHASE_HOME_ITEM_REMOTE_NAME):FireServer(module, name)
end

local function getItem(p11, name)
    for _, value in p11 do
        if value.Name == name then
            return value
        end
    end

    return nil
end

function HomeItemSystem.attemptEquip(module, name)
    ReplicatedStorage:FindFirstChild(HomeItemConsts.EQUIP_HOME_ITEM_REMOTE_NAME):FireServer(module, name)
end

function HomeItemSystem.attemptPreview(name: string, itemName: string)
    assert(itemName, "itemName is nil")
    assert(name, "moduleName is nil for itemName: " .. tostring(itemName))

    local child = ReplicatedStorage.Home.HomeData:FindFirstChild(name)

    if not child then
        return
    end

    assert(child, "Module path does not exist")

    local module = require(child)

    assert(module.getItems ~= nil, "Module does not have a getItems function")
    assert(module.apply ~= nil, "Module does not have an apply function")

    local items = module.getItems()
    local item

    for _, item2 in items do
        if item2.Name == itemName then
            item = item2
            break
        end
    end

    assert(item ~= nil, "Item does not exist")

    local v5 = HomeSystem.queryCurrentStandingHome()

    module.apply(item, v5:GetObj())
end

function HomeItemSystem.resetHomeCustomizationToEquipped(p12)
    local equipped = homeStore:getState().equipped
    local item

    for _, child in ReplicatedStorage.Home.HomeData:GetChildren() do
        assert(child, "Module path does not exist")

        local module = require(child)
        local name = equipped[child.Name]

        assert(module.getItems ~= nil, "Module does not have a getItems function")
        assert(module.apply ~= nil, "Module does not have an apply function")

        for _, item2 in (module.getItems()) do
            if item2.Name == name then
                item = item2
                module.apply(item, p12:GetObj())

                --[[ unverified: irreducible region — fallback structurer emitted blocks [13] ]]
                --[[ end unverified ]]
            end
        end

        item = nil
        module.apply(item, p12:GetObj())
    end
end

function HomeItemSystem.isCustomizing()
    return homeStore:getState().visible
end

return HomeItemSystem
