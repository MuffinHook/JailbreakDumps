local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SeasonUtils = require(ReplicatedStorage.Game.Season.SeasonUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local Data = script.Parent.Data
local ContractConsts = require(script.Parent.ContractConsts)
require(ReplicatedStorage.Game.Season.SeasonConsts)
require(script.Parent.ContractUtils)
local Contract = {}

Contract.__index = Contract
Contract.__ClassName = "Contract"

function Contract.new(obj)
    local self = {}

    setmetatable(self, Contract)
    self._maid = Maid.new()
    self._obj = obj
    self.obj = self._obj
    self._maid:GiveTask(function()
        self._obj = nil
        self.obj = nil
    end)
    self._stateValue = obj:WaitForChild(ContractConsts.STATE_VALUE_NAME, 5)

    local StateId = self:GetStateId()

    self._maid:GiveTask(self:GetStateValue():GetPropertyChangedSignal("Value"):Connect(function()
        local StateId2 = self:GetStateId()

        if self._onStateChanged then
            self._onStateChanged:Fire(StateId2, StateId)
        end

        StateId = StateId2
    end))
    self._progressValue = obj:WaitForChild(ContractConsts.PROGRESS_VALUE_NAME, 5)
    self._goalValue = obj:WaitForChild(ContractConsts.GOAL_VALUE_NAME, 5)
    self._lastStateUpdateValue = obj:WaitForChild(ContractConsts.LAST_STATE_UPDATE_VALUE_NAME, 5)
    self._contractActionRemote = obj:WaitForChild(ContractConsts.CONTRACT_ACTION_REMOTE_NAME, 5)
    self._requireSeasonPassValue = obj:WaitForChild(ContractConsts.REQUIRE_SEASON_PASS_VALUE_NAME, 5)
    self._rerolledValue = obj:WaitForChild(ContractConsts.REROLLED_VALUE_NAME, 5)

    local Name = self:GetName()
    local child = Data:FindFirstChild(Name)

    if not child then
        error(("Cannot find client data module for contract: %s"):format(Name))
    end

    local module = require(child)

    if not module.teamId then
        error("Missing `clientData.teamId` value")
    end

    self:SetTeamId(module.teamId)

    if not module.rewardExp then
        error("Missing `clientData.rewardExp` value")
    end

    local seasonExpMult = SeasonUtils.getSeasonExpMult()

    self:SetRewardExp(module.rewardExp * seasonExpMult)

    if not module.message then
        error("Missing `clientData.message` value")
    end

    local message = if type(module.message) == "string" then module.message elseif type(module.message) == "function" then module.message(self) else nil

    self:SetMessage(message)

    return self
end

function Contract.GetPlayer(self)
    local Player = Players:GetPlayerByUserId(self._obj.Parent.Name)

    if not Player then
        return
    end

    assert(Player.Parent == game:GetService("Players"))

    return Player
end

function Contract.GetName(self)
    return self._obj.Name
end

function Contract.SetMessage(self, message)
    assert(message ~= nil)
    assert(type(message) == "string")
    self._message = message
end

function Contract.GetMessage(self)
    return self._message
end

function Contract.GetRequireSeasonPassValue(self)
    return self._requireSeasonPassValue
end

function Contract.GetRequireSeasonPass(self)
    return self:GetRequireSeasonPassValue().Value
end

function Contract.GetStateValue(self)
    return self._stateValue
end

function Contract.GetStateId(self)
    return self._stateValue.Value
end

function Contract.GetOnStateChangedSignal(self)
    if not self._onStateChanged then
        self._onStateChanged = Signal.new()
        self._maid:GiveTask(self._onStateChanged)
    end

    return self._onStateChanged
end

function Contract.GetProgressValue(self)
    return self._progressValue
end

function Contract.GetProgress(self)
    return self._progressValue.Value
end

function Contract.SetTeamId(self, teamId)
    self._teamId = teamId
end

function Contract.GetTeamId(self)
    return self._teamId
end

function Contract.SetGoal(self, value)
    assert(value ~= nil)
    assert(type(value) == "number")
    self._goalValue.Value = value
end

function Contract.GetGoal(self)
    return self._goalValue.Value
end

function Contract.GetRewardExp(self)
    return self._rewardExp
end

function Contract.SetRewardExp(self, rewardExp)
    self._rewardExp = rewardExp
end

function Contract.GetLastStateUpdate(self)
    return self._lastStateUpdateValue.Value
end

function Contract.Destroy(self)
    assert(self._maid ~= nil)
    self._maid:Destroy()
    self._maid = nil
    setmetatable(self, nil)
end

return Contract
