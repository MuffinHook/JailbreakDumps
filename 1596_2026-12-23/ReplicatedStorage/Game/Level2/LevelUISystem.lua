local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
game:GetService("UserInputService")
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local SeasonConsts = require(ReplicatedStorage.Game.Season.SeasonConsts)
local SeasonUISystem = require(ReplicatedStorage.Game.Season.SeasonUISystem)
local SeasonUtils = require(ReplicatedStorage.Game.Season.SeasonUtils)
local ContractUISystem = require(ReplicatedStorage.Game.Contract.ContractUISystem)
local SeasonSystem = require(ReplicatedStorage.Game.Season.SeasonSystem)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Signal = require(ReplicatedStorage.Std.Signal)
local HudVisibility = require(ReplicatedStorage.App.HudVisibility)
local LevelSystem = require(script.Parent.LevelSystem)
local LevelConsts = require(script.Parent.LevelConsts)
local LevelUtils = require(script.Parent.LevelUtils)
local LevelUISystem = {}

LevelUISystem.gui = nil
LevelUISystem.hidden = false
LevelUISystem.visibilityChanged = Signal.new()

local function applyBackgroundVisibility()
    if LevelUISystem.gui then
        LevelUISystem.gui.Background.Visible = not EzUtils.isSmallScreen()
            and not LevelUISystem.hidden
            and not HudVisibility.isHidden()
    end
end

function LevelUISystem.init()
    local LevelGui2 = ReplicatedStorage.StarterGui:FindFirstChild("LevelGui2")

    LevelGui2.Parent = LocalPlayer.PlayerGui
    LevelUISystem.gui = LevelGui2
    LevelGui2.Enabled = true
    LevelUISystem.updateProgress(LocalPlayer)
    LevelSystem.getOnLevelChangedSignal():Connect(LevelUISystem.updateProgress)
    LevelSystem.getOnExpChangedSignal():Connect(LevelUISystem.updateProgress)

    local Background = LevelGui2.Background

    Background.Body.SeasonNum.Text = ("SEASON %d"):format(SeasonConsts.SEASON_NUM)
    Background.Info.MouseButton1Down:Connect(LevelUISystem.toggleInfo)
    Background.Body.MouseButton1Down:Connect(LevelUISystem.toggleInfo)
    SeasonSystem.getSeasonPassOwnedSignal():Connect(function(player)
        if player == LocalPlayer then
            LevelUISystem.updateProgress(LocalPlayer)
        end
    end)

    local UIAspectRatioConstraint = Background.UIAspectRatioConstraint
    local AspectRatio = UIAspectRatioConstraint.AspectRatio
    local Input = LevelGui2.Folder.Input
    local v1 = false
    local v2

    UIAspectRatioConstraint.AspectRatio = 30

    local function updateHover()
        task.defer(function()
            local GuiState = Input.GuiState
            local v3 = GuiState == Enum.GuiState.Hover or GuiState == Enum.GuiState.Press
            local v4 = SeasonUISystem._window:IsOpen() or ContractUISystem._window:IsOpen()
            local isTouch = InputUtils.isTouch()
            local v5 = GuiService:IsTenFootInterface()
            local v6 = v3 or v4 or v2 ~= nil or isTouch or v5

            if v1 == v6 then
                return
            end

            v1 = v6
            TweenService:Create(UIAspectRatioConstraint, TweenInfo.new(0.3), {
                AspectRatio = if v6 then AspectRatio else 30
            }):Play()
        end)
    end

    task.defer(function()
        Input:GetPropertyChangedSignal("GuiState"):Connect(updateHover)
        SeasonUISystem._window:GetOnOpenedSignal():Connect(updateHover)
        SeasonUISystem._window:GetOnClosedSignal():Connect(updateHover)
        ContractUISystem._window:GetOnOpenedSignal():Connect(updateHover)
        ContractUISystem._window:GetOnClosedSignal():Connect(updateHover)
        task.defer(function()
            local GuiState = Input.GuiState
            local v3 = GuiState == Enum.GuiState.Hover or GuiState == Enum.GuiState.Press
            local v4 = SeasonUISystem._window:IsOpen() or ContractUISystem._window:IsOpen()
            local isTouch = InputUtils.isTouch()
            local v5 = GuiService:IsTenFootInterface()
            local v6 = v3 or v4 or v2 ~= nil or isTouch or v5

            if v1 == v6 then
                return
            end

            v1 = v6
            TweenService:Create(UIAspectRatioConstraint, TweenInfo.new(0.3), {
                AspectRatio = if v6 then AspectRatio else 30
            }):Play()
        end)
        LevelSystem.getOnExpChangedSignal():Connect(function(player)
            if player ~= LocalPlayer then
                return
            end

            if v2 then
                task.cancel(v2)
            else
                task.defer(function()
                    local GuiState = Input.GuiState
                    local v3 = GuiState == Enum.GuiState.Hover or GuiState == Enum.GuiState.Press
                    local v4 = SeasonUISystem._window:IsOpen() or ContractUISystem._window:IsOpen()
                    local isTouch = InputUtils.isTouch()
                    local v5 = GuiService:IsTenFootInterface()
                    local v6 = v3 or v4 or v2 ~= nil or isTouch or v5

                    if v1 == v6 then
                        return
                    end

                    v1 = v6
                    TweenService:Create(UIAspectRatioConstraint, TweenInfo.new(0.3), {
                        AspectRatio = if v6 then AspectRatio else 30
                    }):Play()
                end)
            end

            v2 = task.delay(5, function()
                v2 = nil
                task.defer(function()
                    local GuiState = Input.GuiState
                    local v3 = GuiState == Enum.GuiState.Hover or GuiState == Enum.GuiState.Press
                    local v4 = SeasonUISystem._window:IsOpen() or ContractUISystem._window:IsOpen()
                    local isTouch = InputUtils.isTouch()
                    local v5 = GuiService:IsTenFootInterface()
                    local v6 = v3 or v4 or v2 ~= nil or isTouch or v5

                    if v1 == v6 then
                        return
                    end

                    v1 = v6
                    TweenService:Create(UIAspectRatioConstraint, TweenInfo.new(0.3), {
                        AspectRatio = if v6 then AspectRatio else 30
                    }):Play()
                end)
            end)
        end)
    end)
    EzUtils.getViewportSizeChangedSignal():Connect(applyBackgroundVisibility)
    HudVisibility.changed:Connect(applyBackgroundVisibility)
    task.spawn(applyBackgroundVisibility)

    if not SeasonConsts.SEASONS_ENABLED then
        LevelUISystem.hideTopbar()
    end
end

function LevelUISystem.toggleInfo()
    Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105461542, {
        Volume = 0.15
    })

    local hasSeenRewardsValue = LocalPlayer:FindFirstChild(SeasonConsts.HAS_SEEN_REWARDS_VALUE_NAME)

    if SeasonUISystem._window:IsOpen() then
        SeasonUISystem.close()
    elseif ContractUISystem._window:IsOpen() then
        ContractUISystem.close()
    else
        local v7 = ContractUISystem

        if not hasSeenRewardsValue.Value or SeasonUtils.getRemainingTime() <= 0 then
            v7 = SeasonUISystem
        end

        v7.open()
    end
end

function LevelUISystem.updateProgress(player)
    if player == LocalPlayer then
        local seasonProgressData = LevelUISystem.getSeasonProgressData(player)

        if seasonProgressData then
            LevelUISystem.setProgress(seasonProgressData)
        end
    end
end

local function tweenFrameFromLastFracToFrac(p1, xScale: number, p2: boolean)
    if p2 then
        p1.Size = UDim2.fromScale(0, 1)
        p1.Position = UDim2.fromScale(0, 0)
    end

    local Scale = p1.Size.X.Scale
    local v8 = (Scale < xScale and xScale - Scale or xScale) / 1

    p1:TweenSize(UDim2.new(xScale, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, v8, true)

    return v8
end

function LevelUISystem.getSeasonProgressData(player)
    local instance = player or LocalPlayer
    local level = LevelUtils.getLevel(instance)
    local exp = LevelUtils.getExp(instance)

    if not level or not exp then
        return nil
    end

    local expNextLevel = LevelUtils.calculateExpNextLevel(level)
    local n1 = 0
    local n2 = 0

    if expNextLevel > 0 then
        n1 = math.clamp(exp / expNextLevel, 0, 1)

        local MAX_DAILY_EXP = LevelConsts.MAX_DAILY_EXP

        if SeasonSystem.doesPlayerOwnSeasonPass(instance) then
            MAX_DAILY_EXP = LevelConsts.MAX_DAILY_EXP_SEASON_PASS
        end

        local v9 = MAX_DAILY_EXP * SeasonUtils.getSeasonExpMult()

        if SeasonUtils.getRemainingTime() < 0 then
            v9 = 0
        end

        local dailyExpValue = instance:FindFirstChild(LevelConsts.DAILY_EXP_VALUE_NAME)

        if dailyExpValue then
            v9 -= dailyExpValue.Value
        end

        n2 = math.clamp((exp + math.max(0, v9)) / expNextLevel, 0, 1)
    end

    return {
        level = level,
        exp = exp,
        expNextLevel = expNextLevel,
        seasonProgress = n1,
        dailyProgress = n2
    }
end

function LevelUISystem.setProgress(seasonProgressData)
    local level = seasonProgressData.level
    local exp = seasonProgressData.exp
    local expNextLevel = seasonProgressData.expNextLevel
    local seasonProgress = seasonProgressData.seasonProgress
    local gui = LevelUISystem.gui
    local Scale = gui.Background.Body.Progress.Size.X.Scale

    if seasonProgress < Scale then
        gui.Background.Body.Progress.Size = UDim2.fromScale(0, 1)
        gui.Background.Body.ProgressDaily.Size = UDim2.fromScale(0, 1)
        gui.Background.Body.ProgressDaily.Position = UDim2.fromScale(0, 0)
    end

    local v10 = (Scale < seasonProgress and seasonProgress - Scale or seasonProgress) / 1

    gui.Background.Body.Progress:TweenSize(
        UDim2.new(seasonProgress, 0, 1, 0),
        Enum.EasingDirection.Out,
        Enum.EasingStyle.Quad,
        v10,
        true
    )
    gui.Background.Body.Level.Text = ("LEVEL %d"):format(level)
    gui.Background.Body.ExpProgress.Text = ("%d/%d"):format(exp, expNextLevel)

    local dailyProgress = seasonProgressData.dailyProgress

    gui.Background.Body.ProgressDaily:TweenSize(
        UDim2.new(dailyProgress, 0, 1, 0),
        Enum.EasingDirection.Out,
        Enum.EasingStyle.Quad,
        v10,
        true
    )
end

function LevelUISystem.hideTopbar()
    LevelUISystem.hidden = true

    if LevelUISystem.gui then
        LevelUISystem.gui.Background.Visible = not EzUtils.isSmallScreen()
            and not LevelUISystem.hidden
            and not HudVisibility.isHidden()
    end

    LevelUISystem.visibilityChanged:Fire()
end

function LevelUISystem.showTopbar()
    if not SeasonConsts.SEASONS_ENABLED then
        return
    end

    LevelUISystem.hidden = false

    if LevelUISystem.gui then
        LevelUISystem.gui.Background.Visible = not EzUtils.isSmallScreen()
            and not LevelUISystem.hidden
            and not HudVisibility.isHidden()
    end

    LevelUISystem.visibilityChanged:Fire()
end

return LevelUISystem
