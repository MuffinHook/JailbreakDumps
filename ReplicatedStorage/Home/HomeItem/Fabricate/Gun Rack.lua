local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GunShopUtils = require(ReplicatedStorage.Game.GunShop.GunShopUtils)
local HomeItemSystem = require(ReplicatedStorage.Home.HomeItem.HomeItemSystem)
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local GunRackConsts = require(script.GunRackConsts)
local t1 = {}

t1.__index = t1

function t1.new(p1)
    local self = {}

    setmetatable(self, t1)
    self._obj = p1._obj
    self._maid = Maid.new()

    local function action(_, p3)
        if p3 then
            self._obj:FindFirstChild(GunRackConsts.INTERACT_REMOTE_NAME):FireServer()

            return true
        end
    end

    local function preUpdateFun(p4)
        local ItemName = self:GetItemName()
        local v1 = InventoryItemSystem.getEquippedFor(Players.LocalPlayer)[1]
        local v2 = v1 and v1:GetName()

        if not GunRackConsts.WHITELIST[v2] then
            v2 = nil
        end

        local enabled = not HomeItemSystem.isCustomizing()

        if ItemName and v1 and ItemName == v2 then
            enabled = false
        end

        if v2 and ItemName then
            p4.Duration = 0.5
            p4.Timed = true
        else
            p4.Timed = false
        end

        if v2 and ItemName then
            p4.Name = ("Replace %s with %s"):format(
                GunShopUtils.getTranslatedTitleFromName(ItemName),
                GunShopUtils.getTranslatedTitleFromName(v2)
            )
        elseif ItemName then
            p4.Name = ("Grab %s"):format(GunShopUtils.getTranslatedTitleFromName(ItemName))
        elseif v2 then
            p4.Name = ("Mount %s"):format(GunShopUtils.getTranslatedTitleFromName(v2))
        else
            enabled = false
        end

        p4.Enabled = enabled
    end

    self._maid:GiveTask(RxInstanceUtils.observeOneChildNamed(self._obj, "Prompt", function(part, maid)
        local t2 = {
            Name = "Interact",
            Timed = false,
            Dist = 10,
            PreUpdatePeriod = 0.5,
            Part = part,
            ValidRoot = self._obj,
            Callback = action,
            PreUpdateFun = preUpdateFun
        }

        CircleAction.Add(t2, part)
        maid:GiveTask(function()
            CircleAction.Remove(part)
        end)
    end))

    return self
end

function t1.GetItemName(self)
    return self._obj:GetAttribute(GunRackConsts.ITEM_NAME_ATTR_NAME)
end

function t1.Destroy(self)
    local _maid = self._maid

    assert(_maid ~= nil)
    self._maid = nil
    _maid:Destroy()
end

local GunRack = {}

function GunRack.setup(p7)
    local gunRack = t1.new(p7)

    p7._maid:GiveTask(gunRack)
    p7._gunRack = gunRack
end

return GunRack
