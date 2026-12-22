local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local Interval = require(ReplicatedStorage.Std.Interval)
local String = require(ReplicatedStorage.Std.String)
local Settings = require(ReplicatedStorage.Resource.Settings)
local SeasonSystem = require(ReplicatedStorage.Game.Season.SeasonSystem)
local Confirmation = require(ReplicatedStorage.Module.Confirmation)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local SeasonUtils = require(ReplicatedStorage.Game.Season.SeasonUtils)
local ContractConsts = require(script.Parent.ContractConsts)
local ContractSystem = require(script.Parent.ContractSystem)
local ContractUtils = require(script.Parent.ContractUtils)
local ContractUI = {}

ContractUI.__index = ContractUI
ContractUI.__ClassName = "ContractUI"

function ContractUI.new()
    local self = {}

    setmetatable(self, ContractUI)
    self._maid = Maid.new()

    return self
end

function ContractUI.SetFrame(self, frame)
    assert(frame ~= nil)
    assert(not self._frame)
    self._frame = frame
    self._maid:GiveTask(self._frame)
    self._maid:GiveTask(self._frame.Background.Body.Bottom.Action.MouseButton1Down:Connect(function()
        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105461542)

        if self._contract:GetStateId() == ContractConsts.enumState.ACTIVE then
            local confirmation = Confirmation.new(("Re-roll for a random contract for $%s?"):format(String.comma(ContractConsts.REROLL_PRICE)))

            confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
                self._contract._contractActionRemote:FireServer()
            end))
            self._contract._rerollConfirm = confirmation
        else
            self._contract._contractActionRemote:FireServer()
        end
    end))
    self._maid:GiveTask(ContractSystem.getAnyContractActiveTransitionSignal():Connect(function()
        if getmetatable(self) ~= nil and getmetatable(self._contract) ~= nil then
            self:_updateState(self._contract:GetStateId())
        end
    end))
end

function ContractUI.SetLayoutOrder(self, layoutOrder)
    assert(layoutOrder ~= nil)
    self._frame.LayoutOrder = layoutOrder
end

function ContractUI.SetContract(self, contract)
    assert(not self._contract)
    self._contract = contract
    self._maid:GiveTask(self._contract:GetProgressValue():GetPropertyChangedSignal("Value"):Connect(function()
        self:_updateProgress()
    end))
    self:_updateProgress()

    local function updateState()
        self:_updateState(self._contract:GetStateId())
    end

    self._maid:GiveTask(self._contract:GetRequireSeasonPassValue():GetPropertyChangedSignal("Value"):Connect(updateState))
    self._maid:GiveTask(self._contract:GetStateValue():GetPropertyChangedSignal("Value"):Connect(updateState))
    self._maid:GiveTask(ContractUtils.getNumTimesRerolledObject(self._contract.obj).Changed:Connect(updateState))
    self:_updateState(self._contract:GetStateId())
    self._maid:GiveTask(SeasonSystem.getSeasonPassOwnedSignal():Connect(function(player)
        if player == LocalPlayer then
            self:_updateState(self._contract:GetStateId())
        end
    end))
    self._frame.Name = self._contract:GetName()
    self:_setTeamId(self._contract:GetTeamId())
    self:_setRewardExp(self._contract:GetRewardExp())
    self:_setMessage(self._contract:GetMessage())
end

function ContractUI.SetTitle(self, text)
    self._frame.Background.Title.TextLabel.Text = text
end

function ContractUI._setMessage(self, text)
    self._frame.Background.Body.Top.ContractDesc.Text = text
end

function ContractUI._setRewardExp(self, p8)
    self._frame.Background.Body.Bottom.Reward.Amount.Text = ("REWARD: %d XP"):format(p8)
end

function ContractUI._setTeamId(self, p10)
    local assetId

    if p10 == Settings.EnumTeam.Police then
        assetId = 5955472455
    elseif p10 == Settings.EnumTeam.Criminal then
        assetId = 5955427564
    else
        error(("Invalid teamId: %d"):format(p10))
    end

    self._frame.Background.Image = ("rbxassetid://%d"):format(assetId)
end

function ContractUI._updateProgress(self)
    local Progress = if self._contract:GetStateId() == ContractConsts.enumState.ACTIVE then self._contract:GetProgress() else nil
    local Bottom = self._frame.Background.Body.Bottom

    Bottom.Progress.Visible = Progress ~= nil

    if Progress ~= nil then
        Bottom.Progress.Text = ("PROGRESS: %d/%d"):format(self._contract:GetProgress(), self._contract:GetGoal())
    end
end

function ContractUI._updateState(self, p13)
    if getmetatable(self) == nil then
        return
    end

    local assetId, text
    local v1 = GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.VIP)

    if p13 == ContractConsts.enumState.ACCEPTABLE then
        assetId = 5955426934
        text = "ACCEPT"
    elseif p13 == ContractConsts.enumState.ACTIVE and ContractUtils.canReroll(self._contract.obj, v1) then
        assetId = 5955427217
        text = "RE-ROLL"
    elseif p13 ~= ContractConsts.enumState.FAILED
        and p13 ~= ContractConsts.enumState.ABORTED
        and p13 == ContractConsts.enumState.COMPLETED then
        assetId = 5955427217
        text = "COMPLETED"
    end

    local _frame = self._frame
    local Top = _frame.Background.Body.Top
    local Bottom = _frame.Background.Body.Bottom

    if assetId and text then
        Bottom.Action.Image = ("rbxassetid://%d"):format(assetId)
        Bottom.Action.TextLabel.Text = text

        if p13 == ContractConsts.enumState.ACTIVE then
            Bottom.Action.TextLabel.TextColor3 = Color3.new(1, 0, 0)
            Bottom.Action.ImageColor3 = Color3.new(1, 0, 0)
        else
            Bottom.Action.TextLabel.TextColor3 = Color3.new(1, 1, 1)
            Bottom.Action.ImageColor3 = Color3.new(1, 1, 1)
        end
    end

    local RequireSeasonPass = self._contract:GetRequireSeasonPass()
    local doesPlayerOwnSeasonPass = SeasonSystem.doesPlayerOwnSeasonPass(LocalPlayer)
    local v2 = RequireSeasonPass and not doesPlayerOwnSeasonPass
    local activeContract = ContractSystem.getActiveContract(self._contract:GetTeamId())
    local visible = activeContract ~= nil
        and activeContract ~= self._contract
        and p13 ~= ContractConsts.enumState.COMPLETED
        and not v2
        and not ContractConsts.ALLOW_MULTIPLE_ACTIVE

    Bottom.OneActive.Visible = visible

    local v3 = if p13 ~= ContractConsts.enumState.ABORTED then p13 == ContractConsts.enumState.FAILED and not visible else not visible

    Bottom.Retry.Visible = v3

    if v3 then
        local function updateRetryTimer()
            local v5 = math.max(
                ContractConsts.COOLDOWN_DURATION - (DateTime.now().UnixTimestamp - self._contract:GetLastStateUpdate()),
                0
            )
            local v6 = SeasonUtils.formatRemaining(v5)

            Bottom.Retry.Text = ("RETRY AVAILABLE IN: %s"):format(v6)
        end

        self._maid.stateUpdateLoop = Interval.every(1):Connect(updateRetryTimer)
        updateRetryTimer()
    else
        self._maid.stateUpdateLoop = nil
    end

    local v4 = p13 ~= ContractConsts.enumState.ABORTED
        and p13 ~= ContractConsts.enumState.FAILED
        and not visible
        and not v2
        and not (p13 == ContractConsts.enumState.ACTIVE and not ContractUtils.canReroll(self._contract.obj, v1))

    Bottom.Action.Visible = v4
    Top.ContractDesc.Visible = not v2
    Top.SeasonPassIcon.Visible = v2
    Bottom.SeasonPassUnlockText.Visible = v2
    self:_updateProgress()
end

function ContractUI.Destroy(self)
    assert(self._maid ~= nil)
    self._maid:Destroy()
    self._maid = nil
    setmetatable(self, nil)
end

return ContractUI
