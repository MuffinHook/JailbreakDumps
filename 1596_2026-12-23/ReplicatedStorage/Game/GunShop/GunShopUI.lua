local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local InventoryItemBinder = require(ReplicatedStorage.Inventory.InventoryItemBinder)
local ItemSystem = require(ReplicatedStorage.Game.ItemSystem.ItemSystem)
require(ReplicatedStorage.Gamepass.GamepassUtils)
local GunShopSystem = require(script.Parent.GunShopSystem)
local GunShopSlider = require(script.Parent.GunShopSlider)
local GunShopItem = require(script.Parent.GunShopItem)
local GunShopUtils = require(script.Parent.GunShopUtils)
local Event, em

local function SelectIfGamepad(ifGamepad)
    EzUtils.selectIfGamepad(ifGamepad)
end

local GunShopUI = {}

GunShopUI.maid = nil
GunShopUI.currentSlider = nil

function GunShopUI.init(p1)
    local Event2 = p1.Event
    local em2 = p1.em

    Event = Event2
    em = em2

    local GunShopGui = ReplicatedStorage.StarterGui:FindFirstChild("GunShopGui")

    GunShopGui.Parent = LocalPlayer.PlayerGui
    GunShopUI.gui = GunShopGui
end

function GunShopUI.isOpen()
    return GunShopUI.maid ~= nil
end

function GunShopUI.open(openType)
    assert(not GunShopUI.isOpen())

    local maid = Maid.new()

    GunShopUI.maid = maid

    local gui = GunShopUI.gui

    gui.Enabled = true
    GunShopUI.openType = openType
    maid:GiveTask(function()
        gui.Enabled = false
        GunShopUI.openType = nil
    end)

    local Sidebar = gui.Container.Container.Sidebar
    local children = {}

    for _, child in ipairs(Sidebar:GetChildren()) do
        if child:IsA("ImageButton") then
            table.insert(children, child)
        end
    end

    local function onButtonClick(held)
        assert(held)

        for _, child in ipairs(children) do
            child.Image = "rbxassetid://5834230837"
        end

        held.Image = "rbxassetid://5834230671"

        local Name = held.Name
        local categoryData = GunShopUtils.getCategoryData(Name)

        if not categoryData then
            error(("No data for gun shop category: %s"):format(Name))
        end

        GunShopUI.displayList(categoryData)
    end

    for _, child2 in ipairs(children) do
        maid:GiveTask(child2.MouseButton1Down:Connect(function()
            onButtonClick(child2)
        end))
    end

    onButtonClick(Sidebar.Held)

    local Held = Sidebar.Held

    EzUtils.selectIfGamepad(Held)
    maid:GiveTask(gui.Container.Close.MouseButton1Down:Connect(function()
        GunShopUI.close()
    end))
end

function GunShopUI.displayList(categoryData)
    local gunShopSlider = GunShopSlider.new(categoryData)

    GunShopUI.maid.currentSlider = gunShopSlider

    local Container = GunShopUI.gui.Container.Container.Main.Container

    gunShopSlider:SetParent(Container)

    for _, value in ipairs(categoryData) do
        local Name = value.Name
        local Config = ItemSystem.GetConfig(Name)

        if not Config then
            error(("Missing item config for item: %s"):format(Name))
        end

        if not Config.Price then
            error(("Missing price data for item: %s"):format(Name))
        end

        if not Config.ImageId then
            error(("Missing image asset for item: %s"):format(Name))
        end

        local doesPlayerOwn = GunShopSystem.doesPlayerOwn(Name)

        if not Config.ShopHidden or doesPlayerOwn then
            local gunShopItem = GunShopItem.new()

            gunShopItem:SetName(Name, GunShopUtils.getTranslatedTitleFromName(Name))
            gunShopItem:SetPrice(Config.Price)

            if not Config.ImageId then
                error(("Missing image asset for item: %s"):format(Name))
            end

            gunShopItem:SetImageId(Config.ImageId)

            if Config.ImageColor then
                gunShopItem:SetImageColor(Config.ImageColor)
            end

            gunShopItem:SetLevel(Config.Level)
            gunShopItem._maid:GiveTask(gunShopItem.onMouseButton1Down:Connect(function()
                local openType = GunShopUI.openType

                if gunShopItem:GetEquipped() then
                    -- decoded: "k98jtcl1"
                    Event:FireServer(
                        "k" .. "" .. ("me8fj89m"):sub(5, 7):reverse():reverse():reverse() .. "" .. "" .. ("eplztqrsb"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "cl1",
                        Name,
                        openType
                    )
                elseif GunShopSystem.doesPlayerOwn(Name) then
                    -- decoded: "uzfo22y0"
                    Event:FireServer(
                        "u" .. ("smfzt2e8"):sub(3, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "o22y0",
                        Name,
                        openType
                    )
                else
                    -- decoded: "e2nrjhix"
                    Event:FireServer(
                        "e" .. ("o52wdn8"):sub(3, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("qhjrns"):sub(2, 5):reverse():reverse():reverse() .. "" .. "ix",
                        Name,
                        openType
                    )
                end
            end))

            if Config.RequireAnyGamepass then
                for _, v1 in ipairs(Config.RequireAnyGamepass) do
                    gunShopItem:AddRequiredGamepass(v1)
                end
            end

            if doesPlayerOwn then
                gunShopItem:SetOwned(true)
            end

            gunShopSlider:AddItem(gunShopItem)
            gunShopItem:SetLayoutOrder((Config.SortOrderPage or 0) * 100000 + Config.Price * 10)
        end
    end

    gunShopSlider._maid:GiveTask(GunShopSystem.onAnyOwned:Connect(function(p2)
        for _, item in ipairs(gunShopSlider._listItem) do
            if item:GetName() == p2 then
                item:SetOwned(true)

                return
            end
        end
    end))

    local function handleInventoryItemAdded(inventoryItem)
        if inventoryItem:GetOwner() == LocalPlayer then
            for _, item in ipairs(gunShopSlider._listItem) do
                if item:GetName() == inventoryItem:GetName() then
                    item:SetEquipped(true)

                    return
                end
            end
        end
    end

    local function handleInventoryItemRemoved(inventoryItem)
        if inventoryItem:GetOwner() == LocalPlayer then
            for _, item in ipairs(gunShopSlider._listItem) do
                if item:GetName() == inventoryItem:GetName() then
                    item:SetEquipped(false)

                    return
                end
            end
        end
    end

    gunShopSlider._maid:GiveTask(InventoryItemBinder:GetClassAddedSignal():Connect(handleInventoryItemAdded))

    for _, inventoryItem in ipairs(InventoryItemBinder:GetAll()) do
        handleInventoryItemAdded(inventoryItem)
    end

    gunShopSlider._maid:GiveTask(InventoryItemBinder:GetClassRemovingSignal():Connect(handleInventoryItemRemoved))
end

function GunShopUI.close()
    assert(GunShopUI.isOpen())

    local maid = GunShopUI.maid

    GunShopUI.maid = nil
    maid:Destroy()
end

return GunShopUI
