local LocalPlayer = game:GetService("Players").LocalPlayer
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Maid = require(ReplicatedStorage.Std.Maid)
local Promise = require(ReplicatedStorage.Std.Promise)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local Interval = require(ReplicatedStorage.Std.Interval)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local Window = require(ReplicatedStorage.Module.Window.Window)
local ContractBinder = require(script.Parent.ContractBinder)
local ContractUI = require(script.Parent.ContractUI)
local SeasonConsts = require(ReplicatedStorage.Game.Season.SeasonConsts)
local ContractConsts = require(script.Parent.ContractConsts)
local SeasonUIUtils = require(ReplicatedStorage.Game.Season.SeasonUIUtils)
local SeasonUtils = require(ReplicatedStorage.Game.Season.SeasonUtils)
local SeasonSystem = require(ReplicatedStorage.Game.Season.SeasonSystem)
local SeasonUISystem, ContractSystem

local function SelectIfGamepad(ifGamepad)
    EzUtils.selectIfGamepad(ifGamepad)
end

local ContractUISystem = {}

function ContractUISystem.init()
    SeasonUISystem = require(ReplicatedStorage.Game.Season.SeasonUISystem)
    ContractSystem = require(script.Parent.ContractSystem)

    local ContractsGui = ReplicatedStorage.StarterGui:FindFirstChild("ContractsGui")

    ContractsGui.Parent = LocalPlayer.PlayerGui
    ContractUISystem.gui = ContractsGui

    local ContractPopupGui = ReplicatedStorage.StarterGui:FindFirstChild("ContractPopupGui")

    ContractPopupGui.Parent = LocalPlayer.PlayerGui
    ContractUISystem.popupGui = ContractPopupGui
    ContractUISystem._contractPreset = ContractsGui.Background.Body.Main.Preset
    ContractUISystem._contractPreset.Visible = false
    waitForChild(LocalPlayer, ContractConsts.DEADLINE_VALUE_NAME):andThen(function(deadlineValue)
        ContractUISystem._deadlineValue = deadlineValue
        Interval.every(1):Connect(ContractUISystem._updateDeadline)
        ContractUISystem._updateDeadline()
        ContractUISystem._deadlineValue:GetPropertyChangedSignal("Value"):Connect(ContractUISystem._updateDeadline)
    end)

    local window = Window.new()

    window:GetOnOpenedSignal():Connect(ContractUISystem._open)
    window:GetOnClosedSignal():Connect(ContractUISystem._close)
    ContractUISystem._window = window
    GameUtil.getCenterWindowGroup():Add(window)

    local function hookContract(p1)
        p1._maid:GiveTask(p1:GetOnStateChangedSignal():Connect(function(p2, _)
            if p2 == ContractConsts.enumState.COMPLETED
                or p2 == ContractConsts.enumState.FAILED
                or p2 == ContractConsts.enumState.ABORTED then
                local title

                if p2 == ContractConsts.enumState.COMPLETED then
                    Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105462848)
                    title = "COMPLETED"
                elseif p2 == ContractConsts.enumState.FAILED then
                    title = "FAILED"
                    Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105462626)
                elseif p2 == ContractConsts.enumState.ABORTED then
                    title = "ABORTED"
                    Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105462626)
                end

                local clone = ContractUISystem._contractPreset:Clone()

                clone.Size = UDim2.new(1, 0, 1, 0)
                clone.Visible = true
                clone.Parent = ContractPopupGui.Container

                local contractUI = ContractUI.new()

                contractUI:SetFrame(clone)
                contractUI:SetContract(p1)
                contractUI:SetTitle(title)
                Promise.delay(10):andThen(function()
                    contractUI:Destroy()
                    contractUI = nil
                end):andThen(function()
                    clone:Destroy()
                    clone = nil
                end)
            end
        end))
    end

    for _, value in ipairs(ContractBinder:GetAll()) do
        if value:GetPlayer() == LocalPlayer then
            value._maid:GiveTask(value:GetOnStateChangedSignal():Connect(function(p2, _)
                if p2 == ContractConsts.enumState.COMPLETED
                    or p2 == ContractConsts.enumState.FAILED
                    or p2 == ContractConsts.enumState.ABORTED then
                    local title

                    if p2 == ContractConsts.enumState.COMPLETED then
                        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105462848)
                        title = "COMPLETED"
                    elseif p2 == ContractConsts.enumState.FAILED then
                        title = "FAILED"
                        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105462626)
                    elseif p2 == ContractConsts.enumState.ABORTED then
                        title = "ABORTED"
                        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105462626)
                    end

                    local clone = ContractUISystem._contractPreset:Clone()

                    clone.Size = UDim2.new(1, 0, 1, 0)
                    clone.Visible = true
                    clone.Parent = ContractPopupGui.Container

                    local contractUI = ContractUI.new()

                    contractUI:SetFrame(clone)
                    contractUI:SetContract(value)
                    contractUI:SetTitle(title)
                    Promise.delay(10):andThen(function()
                        contractUI:Destroy()
                        contractUI = nil
                    end):andThen(function()
                        clone:Destroy()
                        clone = nil
                    end)
                end
            end))
        end
    end

    ContractBinder:GetClassAddedSignal():Connect(function(contract)
        if contract:GetPlayer() == LocalPlayer then
            contract._maid:GiveTask(contract:GetOnStateChangedSignal():Connect(function(p2, _)
                if p2 == ContractConsts.enumState.COMPLETED
                    or p2 == ContractConsts.enumState.FAILED
                    or p2 == ContractConsts.enumState.ABORTED then
                    local title

                    if p2 == ContractConsts.enumState.COMPLETED then
                        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105462848)
                        title = "COMPLETED"
                    elseif p2 == ContractConsts.enumState.FAILED then
                        title = "FAILED"
                        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105462626)
                    elseif p2 == ContractConsts.enumState.ABORTED then
                        title = "ABORTED"
                        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105462626)
                    end

                    local clone = ContractUISystem._contractPreset:Clone()

                    clone.Size = UDim2.new(1, 0, 1, 0)
                    clone.Visible = true
                    clone.Parent = ContractPopupGui.Container

                    local contractUI = ContractUI.new()

                    contractUI:SetFrame(clone)
                    contractUI:SetContract(contract)
                    contractUI:SetTitle(title)
                    Promise.delay(10):andThen(function()
                        contractUI:Destroy()
                        contractUI = nil
                    end):andThen(function()
                        clone:Destroy()
                        clone = nil
                    end)
                end
            end))
        end
    end)
end

function ContractUISystem._updateDeadline()
    local v1 = math.max(0, ContractUISystem._deadlineValue.Value - DateTime.now().UnixTimestamp)
    local text = SeasonUtils.formatRemaining(v1)

    ContractUISystem.gui.Background.Timer.Time.Text = text
end

function ContractUISystem.clearContracts()
    local gui = ContractUISystem.gui
    local _contractPreset = ContractUISystem._contractPreset

    for _, child in ipairs(gui:GetChildren()) do
        if child.ClassName == _contractPreset.ClassName and child ~= _contractPreset then
            child:Destroy()
        end
    end

    if ContractUISystem._listContractUI then
        for _, contractUI in ipairs(ContractUISystem._listContractUI) do
            contractUI:Destroy()
        end

        ContractUISystem._listContractUI = nil
    end
end

function ContractUISystem.loadContracts(lastTeamIdLoaded)
    ContractUISystem._lastTeamIdLoaded = lastTeamIdLoaded

    local gui = ContractUISystem.gui
    local _contractPreset = ContractUISystem._contractPreset

    assert(not ContractUISystem._listContractUI)
    ContractUISystem._listContractUI = {}

    local contracts = ContractSystem.getContracts()
    local visible = #contracts == 0

    gui.Background.Body.Main.ThankYou.Visible = visible

    if visible then
        gui.Background.Body.Main.ThankYou.Text = ("Season %d is over! Thanks for playing!"):format(SeasonConsts.SEASON_NUM)
    else
        local n1 = 0

        for i, contract in ipairs(contracts) do
            if contract:GetTeamId() == lastTeamIdLoaded then
                n1 += 1

                local clone = _contractPreset:Clone()

                clone.Visible = true
                clone.Parent = _contractPreset.Parent

                local contractUI = ContractUI.new()

                contractUI:SetFrame(clone)
                contractUI:SetContract(contract)
                contractUI:SetLayoutOrder(i)
                contractUI:SetTitle(("CONTRACT %d"):format(n1))
                table.insert(ContractUISystem._listContractUI, contractUI)
            end
        end
    end
end

function ContractUISystem.reloadContracts()
    local _lastTeamIdLoaded = ContractUISystem._lastTeamIdLoaded

    ContractUISystem.clearContracts()
    ContractUISystem.loadContracts(_lastTeamIdLoaded)
end

function ContractUISystem._open()
    assert(not ContractUISystem._maid)

    local maid = Maid.new()

    ContractUISystem._maid = maid

    local gui = ContractUISystem.gui

    gui.Enabled = true
    maid:GiveTask(function()
        gui.Enabled = false
    end)

    local lastTeamIdLoaded = if GameUtil.Team == Settings.EnumTeam.Police then Settings.EnumTeam.Police else Settings.EnumTeam.Criminal

    ContractUISystem.clearContracts()
    ContractUISystem.loadContracts(lastTeamIdLoaded)
    maid:GiveTask(ContractBinder:GetClassAddedSignal():Connect(function(contract)
        if contract:GetPlayer() == LocalPlayer then
            ContractUISystem.reloadContracts()
        end
    end))
    maid:GiveTask(ContractBinder:GetClassRemovingSignal():Connect(function(contract)
        if contract:GetPlayer() == LocalPlayer then
            Promise.delay(0.1):andThenCall(ContractUISystem.reloadContracts)
        end
    end))
    maid:GiveTask(gui.Background.Body.Side.Criminal.Button.MouseButton1Down:Connect(function()
        ContractUISystem.clearContracts()
        ContractUISystem.loadContracts(Settings.EnumTeam.Criminal)
        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105461542)
    end))
    maid:GiveTask(gui.Background.Body.Side.Police.Button.MouseButton1Down:Connect(function()
        ContractUISystem.clearContracts()
        ContractUISystem.loadContracts(Settings.EnumTeam.Police)
        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105461542)
    end))
    maid:GiveTask(gui.Background.Bottom.Container.RewardButton.MouseButton1Down:Connect(function()
        ContractUISystem.close()
        SeasonUISystem.open()
        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105461542)
    end))
    gui.Background.Bottom.Container.SeasonPass.Title.Text = ("SEASON %d: %s"):format(
        SeasonConsts.SEASON_NUM,
        SeasonConsts.SEASON_TITLE
    )
    maid:GiveTask(gui.Background.Bottom.Container.SeasonPass.MouseButton1Down:Connect(function()
        local SeasonPass = Settings.getFirstProductByType("SeasonPass")

        assert(SeasonPass ~= nil)
        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105461542)

        if not SeasonSystem.doesPlayerOwnSeasonPass(LocalPlayer) then
            MarketplaceService:PromptProductPurchase(LocalPlayer, SeasonPass.Id)
        end
    end))

    local SeasonPass = gui.Background.Bottom.Container.SeasonPass

    EzUtils.selectIfGamepad(SeasonPass)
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

    maid:GiveTask(gui.Background.Close.MouseButton1Down:Connect(ContractUISystem.close))

    local function updatePrice()
        local SeasonPass = Settings.getFirstProductByType("SeasonPass")

        if SeasonPass and SeasonPass.Robux then
            gui.Background.Bottom.Container.SeasonPass.Price.Text = tostring(SeasonPass.Robux)
        end
    end

    local SeasonPass2 = Settings.getFirstProductByType("SeasonPass")

    if SeasonPass2 and SeasonPass2.Robux then
        gui.Background.Bottom.Container.SeasonPass.Price.Text = tostring(SeasonPass2.Robux)
    end

    Settings.OnProductsFetched:Connect(updatePrice)
end

function ContractUISystem._close()
    local _maid = ContractUISystem._maid

    assert(_maid)
    ContractUISystem._maid = nil
    _maid:Destroy()
end

function ContractUISystem.open()
    ContractUISystem._window:Open()
end

function ContractUISystem.close()
    ContractUISystem._window:Close()
end

return ContractUISystem
