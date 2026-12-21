local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Maid = require(ReplicatedStorage.Std.Maid)
local Notification = require(ReplicatedStorage.Game.Notification)
local Interval = require(ReplicatedStorage.Std.Interval)
local LevelSystem = require(ReplicatedStorage.Game.Level2.LevelSystem)
local LevelUtils = require(ReplicatedStorage.Game.Level2.LevelUtils)
local Window = require(ReplicatedStorage.Module.Window.Window)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local Utils = require(ReplicatedStorage.EzUi.Utils)
local ContractUtils = require(ReplicatedStorage.Game.Contract.ContractUtils)
local LevelConsts = require(ReplicatedStorage.Game.Level2.LevelConsts)
local SeasonUIUtils = require(ReplicatedStorage.Game.Season.SeasonUIUtils)
local SeasonConsts = require(script.Parent.SeasonConsts)
local SeasonUtils = require(script.Parent.SeasonUtils)
local SeasonSystem, ContractUISystem

local function SelectIfGamepad(ifGamepad)
    EzUtils.selectIfGamepad(ifGamepad)
end

local SeasonUISystem = {}

function SeasonUISystem.init()
    SeasonSystem = require(script.Parent.SeasonSystem)
    ContractUISystem = require(ReplicatedStorage.Game.Contract.ContractUISystem)

    local SeasonGui = ReplicatedStorage.StarterGui:FindFirstChild("SeasonGui")

    SeasonGui.Parent = LocalPlayer.PlayerGui
    SeasonUISystem.gui = SeasonGui
    SeasonUISystem._seasonState = -1
    SeasonGui.Background.Title.Frame.SeasonNumWelcome.Text = ("Welcome to SEASON %d"):format(SeasonConsts.SEASON_NUM)
    SeasonGui.Background.Title.Frame.SeasonNumWelcome.TextLabel.Text = SeasonGui.Background.Title.Frame.SeasonNumWelcome.Text
    SeasonGui.Background.Title.Frame.SeasonTitle.Text = SeasonConsts.SEASON_TITLE

    local window = Window.new()

    window:GetOnOpenedSignal():Connect(SeasonUISystem._open)
    window:GetOnClosedSignal():Connect(SeasonUISystem._close)
    SeasonUISystem._window = window
    GameUtil.getCenterWindowGroup():Add(window)
    waitForChild(ReplicatedStorage, SeasonConsts.PRIZE_PURCHASE_REMOTE_NAME, 30):andThen(function(prizePurchaseRemote)
        SeasonSystem._prizePurchaseRemote = prizePurchaseRemote
    end):catch(warn)
    SeasonGui.Background.BonusAwards.Visible = SeasonConsts.SEASON_BONUS_ENABLED
end

function SeasonUISystem._updateSeasonUi(seasonState)
    SeasonUISystem._seasonState = seasonState

    local gui = SeasonUISystem.gui

    if seasonState == 0 then
        gui.Background.Timer.Title.Text = "SEASON ENDS"
        gui.Background.Help.Text = SeasonConsts.SEASON_SUBTITLE
        gui.Background.Bottom.Container.ReviewButton.TextLabel.Text = "CONTRACTS"
    elseif seasonState == 1 then
        gui.Background.Timer.Title.Text = "BUYING ENDS"
        gui.Background.Help.Text = SeasonConsts.BUY_SUBTITLE
        gui.Background.Bottom.Container.ReviewButton.TextLabel.Text = "COMING SOON"
    elseif seasonState == 2 then
        gui.Background.Timer.Title.Text = "SEASON ENDS"
        gui.Background.Help.Text = SeasonConsts.POST_SUBTITLE
        gui.Background.Bottom.Container.ReviewButton.TextLabel.Text = "COMING SOON"
    else
        error(("Invalid season state: %d"):format(seasonState))
    end
end

function SeasonUISystem._updateDeadline()
    local gui = SeasonUISystem.gui
    local remainingTime = SeasonUtils.getRemainingTime()
    local v1 = remainingTime < 0
    local isBuyEnabled = SeasonUtils.isBuyEnabled()

    if isBuyEnabled then
        local remainingBuyTime = SeasonUtils.getRemainingBuyTime()
        local text = SeasonUtils.formatRemaining(remainingBuyTime)

        gui.Background.Timer.Time.Text = text
    else
        local text = SeasonUtils.formatRemaining(remainingTime)

        gui.Background.Timer.Time.Text = text
    end

    local seasonState = not v1 and not isBuyEnabled and 0 or isBuyEnabled and 1 or 2

    if SeasonUISystem._seasonState ~= seasonState then
        SeasonUISystem._updateSeasonUi(seasonState)
    end

    local Container = gui.Background.Body.Line.Container

    for i = 2, SeasonConsts.MAX_REWARD_LEVEL do
        local Buy = Container:FindFirstChild(("%02d"):format(i)).Reward:FindFirstChild("Buy")

        if Buy then
            Buy.Visible = isBuyEnabled
        end
    end

    local DailyExpRefreshHelp = gui.Background.DailyExpRefreshHelp
    local quantizedBlock = ContractUtils.getQuantizedBlock(
        LevelConsts.DAILY_EXP_DURATION,
        LevelConsts.DAILY_EXP_DURATION_OFFSET
    )

    DailyExpRefreshHelp.Text = ("Daily XP reloads in <font color=\"rgb(255, 207, 0)\">%s</font>!"):format(SeasonUtils.formatRemaining(quantizedBlock - workspace:GetServerTimeNow()))
end

function SeasonUISystem._open()
    assert(SeasonUISystem._maid == nil)

    local maid = Maid.new()

    SeasonUISystem._maid = maid

    local gui = SeasonUISystem.gui

    if Utils.isSmallScreen() then
        gui.Background.BonusAwards.Position = UDim2.new(-0.15, 0, 0, 2)
    else
        gui.Background.BonusAwards.Position = UDim2.new(1.01, 0, 0, 2)
    end

    gui.Enabled = true
    maid:GiveTask(function()
        gui.Enabled = false
    end)
    maid:GiveTask(Interval.every(1):Connect(SeasonUISystem._updateDeadline))
    SeasonUISystem._updateDeadline()
    SeasonUISystem.updateProgress(LocalPlayer)
    maid:GiveTask(LevelSystem.getOnLevelChangedSignal():Connect(SeasonUISystem.updateProgress))
    maid:GiveTask(LevelSystem.getOnExpChangedSignal():Connect(SeasonUISystem.updateProgress))
    maid:GiveTask(SeasonSystem.getSeasonPassOwnedSignal():Connect(function(player)
        if player == LocalPlayer then
            SeasonUISystem.updateProgress(LocalPlayer)
        end
    end))
    maid:GiveTask(gui.Background.Bottom.Container.ReviewButton.MouseButton1Down:Connect(function()
        if SeasonUtils.getRemainingTime() < 0 then
            return
        end

        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105461542)
        SeasonUISystem.close()
        ContractUISystem.open()
    end))

    local ReviewButton = gui.Background.Bottom.Container.ReviewButton

    EzUtils.selectIfGamepad(ReviewButton)
    gui.Background.Bottom.Container.SeasonPass.Title.Text = ("SEASON %d: %s"):format(
        SeasonConsts.SEASON_NUM,
        SeasonConsts.SEASON_TITLE
    )
    maid:GiveTask(gui.Background.Bottom.Container.SeasonPass.MouseButton1Down:Connect(function()
        if not RunUtils.isStudio() and SeasonUtils.getRemainingTime() <= 0 then
            Notification.new({
                Text = "Season is over! Wait until next season."
            })
        else
            Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105461542)

            local SeasonPass = Settings.getFirstProductByType("SeasonPass")

            assert(SeasonPass ~= nil)

            if not SeasonSystem.doesPlayerOwnSeasonPass(LocalPlayer) then
                MarketplaceService:PromptProductPurchase(LocalPlayer, SeasonPass.Id)
            end
        end
    end))
    SeasonUIUtils.hookGiftContainer(gui.Background.GiftContainer, maid)

    local function setOwnsSeasonPass()
        gui.Background.Bottom.Container.SeasonPass.Buy.Visible = false
        gui.Background.Bottom.Container.SeasonPass.Price.Visible = false
        gui.Background.Bottom.Container.SeasonPass.Owned.Visible = true
    end

    if SeasonSystem.doesPlayerOwnSeasonPass(LocalPlayer) then
        gui.Background.Bottom.Container.SeasonPass.Buy.Visible = false
        gui.Background.Bottom.Container.SeasonPass.Price.Visible = false
        gui.Background.Bottom.Container.SeasonPass.Owned.Visible = true
    else
        maid:GiveTask(SeasonSystem.getSeasonPassOwnedSignal():Connect(function(player)
            if player ~= LocalPlayer then
                return
            end

            gui.Background.Bottom.Container.SeasonPass.Buy.Visible = false
            gui.Background.Bottom.Container.SeasonPass.Price.Visible = false
            gui.Background.Bottom.Container.SeasonPass.Owned.Visible = true
        end))
    end

    maid:GiveTask(gui.Background.Close.MouseButton1Down:Connect(SeasonUISystem.close))

    local function updatePrice()
        local SeasonPass = Settings.getFirstProductByType("SeasonPass")

        if SeasonPass and SeasonPass.Robux then
            gui.Background.Bottom.Container.SeasonPass.Price.Text = tostring(SeasonPass.Robux)
        end
    end

    local SeasonPass = Settings.getFirstProductByType("SeasonPass")

    if SeasonPass and SeasonPass.Robux then
        gui.Background.Bottom.Container.SeasonPass.Price.Text = tostring(SeasonPass.Robux)
    end

    Settings.OnProductsFetched:Connect(updatePrice)

    local Container = gui.Background.Body.Line.Container

    for i = 2, SeasonConsts.MAX_REWARD_LEVEL do
        local clientLevelAward = SeasonSystem.getClientLevelAward(i)

        Container:FindFirstChild(("%02d"):format(i)).Reward.Icon.Image = ("rbxassetid://%d"):format(clientLevelAward.imageId)
    end

    local Container2 = gui.Background.BonusAwards.Container
    local n1 = 0

    for i = 1, SeasonConsts.NUM_BONUS_AWARDS do
        local clientBonusAward = SeasonSystem.getClientBonusAward(i)
        local child = Container2:FindFirstChild(("Bonus%02d"):format(i))

        child.Icon.Image = ("rbxassetid://%d"):format(clientBonusAward.imageId)
        child.Desc.Text = ("TOP %d%%"):format(clientBonusAward.scoreLte * 100)
        n1 = math.max(n1, clientBonusAward.scoreLte)
    end

    if SeasonConsts.SEASON_BONUS_ENABLED then
        local SeasonBonusScore = LocalPlayer:FindFirstChild("SeasonBonusScore")
        local text = if SeasonBonusScore then ("YOU: TOP %.2f%%"):format(SeasonBonusScore.Value * 100) else "CHECK LATER..."

        gui.Background.BonusAwards.Score.Text = text
        gui.Background.BonusAwards.Desc.Text = ("Players in the top %d%% win this prize when the season ends."):format(n1 * 100)
    end
end

function SeasonUISystem._close()
    assert(SeasonUISystem._maid ~= nil)

    local _maid = SeasonUISystem._maid

    SeasonUISystem._maid = nil
    _maid:Destroy()
end

function SeasonUISystem.open()
    SeasonUISystem._window:Open()
end

function SeasonUISystem.close()
    SeasonUISystem._window:Close()
end

function SeasonUISystem.updateProgress(player)
    if player == LocalPlayer then
        local v2 = LevelUtils.yieldLevel(player)
        local progress = LevelUtils.yieldExp(player)

        SeasonUISystem.setProgress(v2, progress)
    end
end

local function setProgressFrameScale(progress2, p1: number, p2: number?)
    local Parent = progress2.Parent

    if Parent == nil then
        return
    end

    local Scale = Parent.Size.X.Scale
    local v3 = (Scale - 1) * (1 / Scale) / 2
    local v4 = (p1 - 1) / (Scale * (SeasonConsts.MAX_REWARD_LEVEL - 1)) + v3

    if p2 then
        local v5 = (p2 - 1) / (Scale * (SeasonConsts.MAX_REWARD_LEVEL - 1)) + v3

        v4 -= v5
        progress2.Position = UDim2.new(UDim.new(v5, progress2.Position.X.Offset), progress2.Position.Y)
    end

    progress2.Size = UDim2.new(UDim.new(v4, progress2.Size.X.Offset), progress2.Size.Y)
    progress2.Visible = true
end

function SeasonUISystem.setProgress(p3, progress)
    local MAX_DAILY_EXP = LevelConsts.MAX_DAILY_EXP

    if SeasonSystem.doesPlayerOwnSeasonPass(LocalPlayer) then
        MAX_DAILY_EXP = LevelConsts.MAX_DAILY_EXP_SEASON_PASS
    end

    local v6 = MAX_DAILY_EXP * SeasonUtils.getSeasonExpMult()
    local dailyExpValue = Players.LocalPlayer:FindFirstChild(LevelConsts.DAILY_EXP_VALUE_NAME)

    if dailyExpValue then
        v6 -= dailyExpValue.Value
    end

    if SeasonUtils.getRemainingTime() < 0 then
        v6 = 0
    end

    if SeasonConsts.MAX_REWARD_LEVEL <= p3 then
        p3 = SeasonConsts.MAX_REWARD_LEVEL
        progress = 0
    end

    local gui = SeasonUISystem.gui
    local v7 = p3 + progress / LevelUtils.calculateExpNextLevel(p3)
    local v8, v10 = LevelUtils.calculateLevelFromExp(LevelUtils.calculateExpOfLevel(p3) + progress + v6)

    if SeasonConsts.MAX_REWARD_LEVEL <= v8 then
        v8 = SeasonConsts.MAX_REWARD_LEVEL
        v10 = 0
    end

    local v9 = v8 + v10 / LevelUtils.calculateExpNextLevel(v8)
    local Progress1 = gui.Background.Body.Line.Bg.Progress1
    local Progress1Parent = Progress1.Parent

    if Progress1Parent ~= nil then
        local Scale = Progress1Parent.Size.X.Scale
        local v11 = (Scale - 1) * (1 / Scale) / 2
        local v12 = (v7 - 1) / (Scale * (SeasonConsts.MAX_REWARD_LEVEL - 1)) + v11

        Progress1.Size = UDim2.new(UDim.new(v12, Progress1.Size.X.Offset), Progress1.Size.Y)
        Progress1.Visible = true
    end

    setProgressFrameScale(gui.Background.Body.Line.Bg.Progress2, v9, v7)
end

return SeasonUISystem
