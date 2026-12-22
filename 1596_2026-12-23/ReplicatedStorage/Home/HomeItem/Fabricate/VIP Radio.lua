local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local HomeItemSystem = require(ReplicatedStorage.Home.HomeItem.HomeItemSystem)
local HomeSystem = require(ReplicatedStorage.Home.HomeSystem)
local RadioController = require(ReplicatedStorage.Radio.RadioController)
local RadioService = require(ReplicatedStorage.Radio.RadioService)
local RadioSourceBinder = require(ReplicatedStorage.Radio.RadioSourceBinder)
local t1 = {}

t1.__index = t1

function t1.new(p1)
    local self = {}

    setmetatable(self, t1)

    local _obj = p1._obj

    self._obj = _obj
    self._maid = Maid.new()

    local function isInThisHome()
        local Home = p1:GetHome()

        return Home ~= nil and HomeSystem.queryCurrentStandingHome() == Home
    end

    local function action(p2, p3)
        if not p3 then
            return false
        end

        RadioService.useHomeRadio(_obj)
        RadioController.open()
        p2.Enabled = false

        return true
    end

    local function preUpdateFun(p4)
        local enabled = not RadioController.isOpen()

        if enabled then
            enabled = not HomeItemSystem.isCustomizing()

            if enabled then
                local Home = p1:GetHome()

                enabled = Home ~= nil and HomeSystem.queryCurrentStandingHome() == Home
            end
        end

        if enabled and not p1:GetHome():HasPermissionToEdit(LocalPlayer) then
            enabled = false
        end

        p4.Enabled = enabled
    end

    self._maid:GiveTask(RxInstanceUtils.observeOneChildNamed(_obj, "Radio", function(part, maid)
        local t2 = {
            Name = "Open Radio",
            Timed = false,
            Dist = 10,
            PreUpdatePeriod = 0.1,
            Part = part,
            Callback = action,
            PreUpdateFun = preUpdateFun
        }

        CircleAction.Add(t2, part)
        maid:GiveTask(function()
            CircleAction.Remove(part)
        end)
    end))
    self._maid:GiveTask(RadioSourceBinder.setHearing(_obj, function()
        local Home = p1:GetHome()

        return if Home ~= nil and HomeSystem.queryCurrentStandingHome() == Home then "first" else nil
    end))
    self._maid:GiveTask(HomeSystem.onExited:Connect(function(p5)
        if p1:GetHome() == p5 then
            RadioService.leaveHomeRadio(_obj)
        end
    end))
    self._maid:GiveTask(function()
        RadioService.leaveHomeRadio(_obj)
    end)

    local n1 = 0
    local n2 = 0
    local v1 = false

    local function playingRig()
        local Home = p1:GetHome()

        if Home == nil or HomeSystem.queryCurrentStandingHome() ~= Home then
            return nil
        end

        if RadioService.getSource() == _obj and RadioService.isPlaying() then
            return RadioService.getRig()
        end

        return RadioSourceBinder.getRig(_obj)
    end

    self._maid:GiveTask(RunService.Heartbeat:Connect(function()
        local Home = p1:GetHome()
        local v2 = if Home == nil or HomeSystem.queryCurrentStandingHome() ~= Home then nil elseif RadioService.getSource() == _obj and RadioService.isPlaying() then RadioService.getRig() else RadioSourceBinder.getRig(_obj)

        if not v2 then
            if v1 then
                v1 = false
                n1 = 0
                n2 = 0
                CurrentCamera.FieldOfView = 70
            end

            return
        end

        v1 = true

        local v3 = v2:getLoudness() * 1000

        if v3 ~= v3 or math.abs(v3) > 999 then
            v3 = 0
        end

        n1 = n1 * 0.86 + v3 * 0.14

        local v4 = math.tanh((v3 - n1) / 150)

        n2 = n2 * 0.97 + v4 * 0.030000000000000027

        local v5 = math.clamp(n2, -1, 1)

        if v5 ~= v5 then
            v5 = 0
            n2 = 0
        end

        CurrentCamera.FieldOfView = v5 * 10 + 70
    end))
    self._maid:GiveTask(function()
        if v1 then
            CurrentCamera.FieldOfView = 70
        end
    end)

    return self
end

function t1.Destroy(self)
    local _maid = self._maid

    assert(_maid ~= nil)
    self._maid = nil
    _maid:Destroy()
end

local VIPRadio = {}

function VIPRadio.setup(p7)
    local radio = t1.new(p7)

    p7._maid:GiveTask(radio)
    p7._radio = radio
end

return VIPRadio
