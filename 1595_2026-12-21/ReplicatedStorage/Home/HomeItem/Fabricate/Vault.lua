local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VaultUtils = require(script.VaultUtils)
local DoorBinder = require(ReplicatedStorage.Door2.DoorBinder)
local Maid = require(ReplicatedStorage.Std.Maid)
local Time = require(ReplicatedStorage.Module.Time)
local Interval = require(ReplicatedStorage.Std.Interval)
local Format = require(ReplicatedStorage.Module.Format)
local VaultConsts = require(script.VaultConsts)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
require(ReplicatedStorage.Game.PlayerUtils)
require(ReplicatedStorage.Resource.Settings)
local BinderUtils = require(ReplicatedStorage.Std.Binder.BinderUtils)
local LocalPlayer = Players.LocalPlayer
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local t1 = {}

t1.__index = t1

function t1.new(homeItem)
    local self = {}

    setmetatable(self, t1)
    self._homeItem = homeItem
    self._obj = self._homeItem._obj
    self.obj = self._obj
    self._maid = Maid.new()
    self.maid = self._maid
    self._deadlineValue = self._obj:WaitForChild(VaultConsts.DEADLINE_VALUE_NAME)
    self._maid:GiveTask(self._deadlineValue.Changed:Connect(function()
        self:_onDeadlineChanged()
    end))
    self:_onDeadlineChanged()
    self._amountValue = self._obj:WaitForChild(VaultConsts.AMOUNT_VALUE_NAME)
    self._maid:GiveTask(self._amountValue.Changed:Connect(function()
        self:_onAmountChanged()
    end))
    self:_onAmountChanged()
    self._vaultInteractRemote = self._obj:WaitForChild(VaultConsts.VAULT_INTERACT_REMOTE_NAME)
    self:_findDoor()

    return self
end

function t1._setArmJ(self, p3)
    local innerModel = DoorUtils.getInnerModel(self._doorModel)

    for _, child in ipairs(innerModel:GetChildren()) do
        if child.Name == "Arm" then
            local CFrame = child.CFrame

            child.Size = Vector3.new(p3 * 7.6 + (1 - p3) * 4, 0.5, 0.5)
            child.CFrame = CFrame
        end
    end
end

function t1._onDeadlineChanged(self)
    local NowSync = Time.GetNowSync()

    if NowSync < self:GetDeadline() then
        self._maid._deadlineLoop = Interval.every(1):Connect(function()
            NowSync = Time.GetNowSync()

            local v1 = self:GetDeadline() - NowSync

            if v1 < 0 then
                v1 = 0
            end

            self:_updateDeadlineUi(v1)

            if v1 == 0 then
                self._maid._deadlineLoop = nil
            end
        end)
    else
        self:_updateDeadlineUi(0)
    end
end

function t1._findDoor(self)
    local Door = self._obj:WaitForChild("Door")

    self._doorModel = Door
    BinderUtils.promiseBoundClass(DoorBinder, Door):andThen(function(p6)
        self:_receiveDoor(p6)
    end):catch(warn)
end

function t1._receiveDoor(self, _)
    local function preUpdateFun(p9)
        local open = DoorUtils.getOpen(self._doorModel)
        local v2 = self:IsCounting()
        local enabled = false
        local Home = self._homeItem:GetHome()

        if Home and Home:HasPermissionToEnter(LocalPlayer) and not v2 then
            enabled = true
            p9.Name = "Arm"
        end

        if self._homeItem:IsBeingDragged() then
            enabled = false
        end

        if not open then
            enabled = false
        end

        p9.Enabled = enabled
    end

    local function action(_, p11)
        if p11 then
            self._vaultInteractRemote:FireServer()

            return true
        end
    end

    local Body = DoorUtils.getInnerModel(self.obj.Door).Body
    local t2 = {
        Name = "",
        NoRay = true,
        Timed = true,
        Duration = 3,
        Dist = 10,
        Part = Body,
        Callback = action,
        PreUpdateFun = preUpdateFun
    }

    self.maid:GiveTask(function()
    end)
    CircleAction.Add(t2, Body)
    self._maid:GiveTask(function()
        CircleAction.Remove(Body)
    end)
end

function t1.GetIsVaultArmed(self)
    return not DoorUtils.getOpen(self.obj.Door)
end

function t1.GetArmingTeamId(self)
    return VaultUtils.getArmingTeamId(self.obj)
end

function t1._updateDeadlineUi(self, p15)
    local v3 = math.floor(p15 / 60)
    local v4 = p15 % 60

    DoorUtils.getInnerModel(self._obj.Door).Timer.SurfaceGui.TextLabel.Text = ("%02d:%02d"):format(v3, v4)
end

function t1._onAmountChanged(self)
    local SurfaceGui = DoorUtils.getInnerModel(self._obj.Door).Cash.SurfaceGui

    if self._amountValue.Value > 0 then
        SurfaceGui.TextLabel.BackgroundColor3 = Color3.fromRGB(115, 250, 121)
        SurfaceGui.TextLabel.BackgroundTransparency = 0
        SurfaceGui.TextLabel.TextColor3 = Color3.new(0, 0, 0)
    else
        SurfaceGui.TextLabel.BackgroundTransparency = 1
    end

    SurfaceGui.TextLabel.Text = ("%s"):format(Format.Currency(self._amountValue.Value))
end

function t1.GetDeadline(self)
    return self._deadlineValue.Value
end

function t1.IsCounting(self)
    return self:GetDeadline() > Time.GetNowSync()
end

function t1.Destroy(self)
    local _maid = self._maid

    assert(_maid ~= nil)
    self._maid = nil
    _maid:Destroy()
end

local Vault = {}

function Vault.setup(homeItem)
    local vault = t1.new(homeItem)

    homeItem._maid:GiveTask(vault)
    homeItem._vault = vault
end

return Vault
