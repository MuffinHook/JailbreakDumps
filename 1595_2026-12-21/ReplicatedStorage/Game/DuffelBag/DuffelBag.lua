local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local RobberyMoneyUI = require(ReplicatedStorage.Game.RobberyMoneyUI.RobberyMoneyUI)
local Settings = require(ReplicatedStorage.Resource.Settings)
local DuffelBagConsts = require(script.Parent.DuffelBagConsts)

local function GetDevProdByTier(tier)
    for _, value in ipairs(Settings.DevProduct) do
        if value.Type == "DuffelBagUpgrade" and value.Tier == tier then
            return value
        end
    end
end

local DuffelBag = {}

DuffelBag.__index = DuffelBag

function DuffelBag.new(obj)
    local self = {}

    setmetatable(self, DuffelBag)
    self._obj = obj
    self._maid = Maid.new()
    self._ownerMaid = Maid.new()
    self._maid:GiveTask(self._ownerMaid)
    self._ownerObj = obj:WaitForChild(DuffelBagConsts.OWNER_VALUE_NAME, 2)
    self._maid:GiveTask(self._ownerObj.Changed:Connect(function()
        self:_handleOwner()
    end))
    self:_handleOwner()

    local function updateParent(_)
        self:_handleOwner()
    end

    self._maid:GiveTask(obj.AncestryChanged:Connect(function(_, _)
        self:_handleOwner()
    end))

    local remoteEvent = obj:WaitForChild(DuffelBagConsts.REMOTE_EVENT_NAME, 2)

    self._maid:GiveTask(remoteEvent.OnClientEvent:Connect(function(...)
        self:_onClientEvent(...)
    end))
    self._remoteEvent = remoteEvent
    self._robberyEnumValue = obj:WaitForChild(DuffelBagConsts.ROBBERY_ENUM_VALUE_NAME, 2)

    return self
end

function DuffelBag._handleOwner(self)
    self._ownerMaid:DoCleaning()

    if self:IsHeld() and self:GetOwner() == LocalPlayer then
        RobberyMoneyUI.Show()
        self._ownerMaid:GiveTask(function()
            RobberyMoneyUI.Hide()
        end)

        local _obj = self._obj
        local amountValue = _obj:WaitForChild(DuffelBagConsts.AMOUNT_VALUE_NAME)
        local maximumValue = _obj:WaitForChild(DuffelBagConsts.MAXIMUM_VALUE_NAME)
        local multValue = _obj:WaitForChild(DuffelBagConsts.MULT_VALUE_NAME)
        local multEnabledValue = _obj:WaitForChild(DuffelBagConsts.MULT_ENABLED_VALUE_NAME)
        local tierValue = _obj:WaitForChild(DuffelBagConsts.TIER_VALUE_NAME)
        local robberyEnumValue = _obj:WaitForChild(DuffelBagConsts.ROBBERY_ENUM_VALUE_NAME)

        local function setAmountValue()
            local v2 = multEnabledValue.Value and math.ceil(maximumValue.Value * multValue.Value) or maximumValue.Value

            self:_setAmount(amountValue.Value, v2)
        end

        local formatterValue = _obj:WaitForChild(DuffelBagConsts.FORMATTER_VALUE_NAME)

        self:_setFormatter(formatterValue.Value)
        self._ownerMaid:GiveTask(formatterValue:GetPropertyChangedSignal("Value"):Connect(function()
            self:_setFormatter(formatterValue.Value)
            self:_setTier(tierValue.Value, multEnabledValue.Value)

            local v3 = multEnabledValue.Value and math.ceil(maximumValue.Value * multValue.Value) or maximumValue.Value

            self:_setAmount(amountValue.Value, v3)
        end))
        self._ownerMaid:GiveTask(amountValue:GetPropertyChangedSignal("Value"):Connect(setAmountValue))
        self._ownerMaid:GiveTask(maximumValue:GetPropertyChangedSignal("Value"):Connect(setAmountValue))

        local timeValue = _obj:WaitForChild(DuffelBagConsts.TIME_VALUE_NAME)

        self:_setTime(timeValue.Value)
        self._ownerMaid:GiveTask(timeValue:GetPropertyChangedSignal("Value"):Connect(function()
            self:_setTime(timeValue.Value)
        end))
        self:_setTier(tierValue.Value, multEnabledValue.Value)
        self._ownerMaid:GiveTask(tierValue:GetPropertyChangedSignal("Value"):Connect(function()
            self:_setTier(tierValue.Value, multEnabledValue.Value)

            local v4 = multEnabledValue.Value and math.ceil(maximumValue.Value * multValue.Value) or maximumValue.Value

            self:_setAmount(amountValue.Value, v4)
        end))
        self._ownerMaid:GiveTask(multValue:GetPropertyChangedSignal("Value"):Connect(function()
            local v5 = multEnabledValue.Value and math.ceil(maximumValue.Value * multValue.Value) or maximumValue.Value

            self:_setAmount(amountValue.Value, v5)
        end))
        self._ownerMaid:GiveTask(multEnabledValue:GetPropertyChangedSignal("Value"):Connect(function()
            self:_setTier(tierValue.Value, multEnabledValue.Value)

            local v6 = multEnabledValue.Value and math.ceil(maximumValue.Value * multValue.Value) or maximumValue.Value

            self:_setAmount(amountValue.Value, v6)
        end))

        local messageValue = _obj:WaitForChild(DuffelBagConsts.MESSAGE_VALUE_NAME)

        self:_setMessage(messageValue.Value)
        self._ownerMaid:GiveTask(messageValue:GetPropertyChangedSignal("Value"):Connect(function()
            self:_setMessage(messageValue.Value)
        end))
        self._ownerMaid:GiveTask(RobberyMoneyUI.getUpgradeButton().MouseButton1Down:Connect(function()
            local tier = tierValue.Value + 1
            local v7

            for _, v8 in ipairs(Settings.DevProduct) do
                if v8.Type == "DuffelBagUpgrade" and v8.Tier == tier then
                    v7 = v8
                    break
                end
            end

            assert(v7)
            MarketplaceService:PromptProductPurchase(LocalPlayer, v7.Id)
        end))
        self:_setRobbery(robberyEnumValue.Value)
        self._ownerMaid:GiveTask(robberyEnumValue:GetPropertyChangedSignal("Value"):Connect(function()
            self:_setRobbery(robberyEnumValue.Value)
        end))

        local v1 = multEnabledValue.Value and math.ceil(maximumValue.Value * multValue.Value) or maximumValue.Value

        self:_setAmount(amountValue.Value, v1)
    end
end

function DuffelBag._setAmount(self, value, p7)
    RobberyMoneyUI.SetMoney(value, p7)
end

function DuffelBag._setFormatter(self, value)
    local v9 = assert(RobberyMoneyUI.Formatter[value])

    RobberyMoneyUI.SetFormatter(v9)
end

function DuffelBag._setTime(self, value)
    if value <= 0.001 then
        value = nil
    end

    RobberyMoneyUI.SetTime(value)
end

function DuffelBag._setTier(self, value, p11)
    assert(value ~= nil)
    assert(p11 ~= nil)
    RobberyMoneyUI.SetTier(value, p11)
end

function DuffelBag._setMessage(self, value)
    RobberyMoneyUI.SetMessage(value)
end

function DuffelBag._setRobbery(self, value)
    RobberyMoneyUI.SetRobbery(value)
end

function DuffelBag._onClientEvent(_, p15)
    if p15 == DuffelBagConsts.net.PLAY_AWARD_SOUND then
        Audio.ObjectLocal(script, 1988476450)
    end
end

function DuffelBag.IsHeld(self)
    return self:GetOwner() and self._obj:IsDescendantOf(Players)
end

function DuffelBag.GetOwner(self)
    return self._ownerObj.Value
end

function DuffelBag.GetRobbery(self)
    return self._robberyEnumValue.Value
end

function DuffelBag.GetRobberyChangedSignal(self)
    return self._robberyEnumValue.Changed
end

function DuffelBag.Destroy(self)
    self._maid:Destroy()
    self._maid = nil
end

return DuffelBag
