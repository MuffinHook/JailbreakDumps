local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HomeItemSystem = require(ReplicatedStorage.Home.HomeItem.HomeItemSystem)
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local VendingMachineConsts = require(script.VendingMachineConsts)
local _VendingMachine = {}

_VendingMachine.__index = _VendingMachine

function _VendingMachine.new(p1, p2)
    local self = {}

    setmetatable(self, _VendingMachine)
    self._obj = p1._obj
    self._maid = Maid.new()

    local function action(_, p4)
        if p4 then
            self._obj:FindFirstChild(VendingMachineConsts.GRAB_REMOTE_NAME):FireServer()

            return true
        end
    end

    local function preUpdateFun(p5)
        p5.Enabled = not HomeItemSystem.isCustomizing()
    end

    self._maid:GiveTask(RxInstanceUtils.observeOneChildNamed(self._obj, "Prompt", function(part, maid)
        local t1 = {
            Timed = false,
            Dist = 10,
            PreUpdatePeriod = 0.1,
            Part = part,
            Name = ("Grab %s"):format(p2),
            Callback = action,
            PreUpdateFun = preUpdateFun
        }

        CircleAction.Add(t1, part)
        maid:GiveTask(function()
            CircleAction.Remove(part)
        end)
    end))

    return self
end

function _VendingMachine.Destroy(self)
    local _maid = self._maid

    assert(_maid ~= nil)
    self._maid = nil
    _maid:Destroy()
end

return _VendingMachine
