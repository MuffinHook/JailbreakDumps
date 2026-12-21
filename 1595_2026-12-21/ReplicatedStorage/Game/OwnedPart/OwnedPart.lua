local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local OwnedPartConsts = require(script.Parent.OwnedPartConsts)
local OwnedPart = {}

OwnedPart.__index = OwnedPart
OwnedPart.__ClassName = "OwnedPart"

function OwnedPart.new(obj)
    local self = {}

    setmetatable(self, OwnedPart)
    self._maid = Maid.new()
    self._obj = obj
    self._networkOwnerIdValue = obj:WaitForChild(OwnedPartConsts.NETWORK_OWNER_ID_VALUE_NAME)
    self._maid:GiveTask(self._networkOwnerIdValue.Changed:Connect(function()
        self:_onOwnerChanged()
    end))
    self._onOwned = Signal.new()

    return self
end

function OwnedPart.GetOnOwnedSignal(self)
    local _onOwned = self._onOwned

    if not _onOwned then
        _onOwned = Signal.new()
        self._onOwned = _onOwned
    end

    return _onOwned
end

function OwnedPart._onOwnerChanged(self)
    if self:GetOwner() == LocalPlayer then
        self._maid.ownerMaid = Maid.new()

        if self._onOwned then
            self._onOwned:Fire(self._maid.ownerMaid)
        end
    else
        self._maid.ownerMaid = nil
    end
end

function OwnedPart.GetOwner(self)
    local Value = self._networkOwnerIdValue.Value

    return (Players:GetPlayerByUserId(Value))
end

function OwnedPart.Destroy(self)
    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
end

return OwnedPart
