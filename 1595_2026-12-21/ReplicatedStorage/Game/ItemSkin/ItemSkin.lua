game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
require(ReplicatedStorage.Inventory.InventoryItemSystem)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local ItemSystem = require(ReplicatedStorage.Game.ItemSystem.ItemSystem)
local UI
local ItemSkin = {}

function ItemSkin.Init(p1)
    local em = p1.em
    local Event = p1.Event

    UI = require(ReplicatedStorage.Game.ItemSkin.UI.UI)

    function em.m0tkogoa(itemSkinsOwned)
        assert(itemSkinsOwned)
        ItemSkin.ItemSkinsOwned = itemSkinsOwned
        UI.UpdateOwned()
    end

    UI.OnSkinClick:Connect(function(p2)
        local LocalEquipped = ItemSystem.GetLocalEquipped()

        if LocalEquipped == nil then
            error("Player has no item equipped.")
        end

        if LocalEquipped.ApplySkin == nil then
            error(("Item %s does not suppory skins."):format(LocalEquipped.__ClassName))
        end

        if ItemSkin.DoesPlayerOwn(p2.Name) then
            LocalEquipped:ApplySkin(p2.Name)
        else
            LocalEquipped:ApplySkinLocal(p2.Name)
        end

        Audio.ObjectLocal(LocalEquipped.Model.Skeleton.BoundingBox, 4761679152)
    end)
    UI.OnSkinBuyClick:Connect(function(p3)
        local LocalEquipped = ItemSystem.GetLocalEquipped()

        if LocalEquipped == nil then
            error("Player has no item equipped.")
        end

        if LocalEquipped.ApplySkin == nil then
            error(("Item %s does not suppory skins."):format(LocalEquipped.__ClassName))
        end

        -- decoded: "legrrtns"
        Event:FireServer(
            "l" .. ("qgez3qn"):sub(2, 3):reverse() .. "" .. "" .. ("cpxnrrhzea"):sub(5, 6):reverse() .. "" .. "" .. ("intcwo3"):sub(2, 3):reverse():reverse():reverse() .. "" .. "s",
            LocalEquipped.inventoryItemValue,
            p3.Name
        )
        Audio.ObjectLocal(LocalEquipped.Model.Skeleton.BoundingBox, 4761679547)
    end)
    UI.OnClosed:Connect(function()
        local LocalEquipped = ItemSystem.GetLocalEquipped()

        if LocalEquipped ~= nil then
            if LocalEquipped.ApplySkin == nil then
                error(("Item %s does not suppory skins."):format(LocalEquipped.__ClassName))
            end

            LocalEquipped:ApplySkinLocal((InventoryItemUtils.getAttr(LocalEquipped.inventoryItemValue, "SkinName")))
        end
    end)
end

function ItemSkin.DoesPlayerOwn(name)
    if name == "None" then
        return true
    end

    if ItemSkin.ItemSkinsOwned == nil then
        error("Item skins have not been synced on client yet.")
    end

    return ItemSkin.ItemSkinsOwned[name]
end

return ItemSkin
