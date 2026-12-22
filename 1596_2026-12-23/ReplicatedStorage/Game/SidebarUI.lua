local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local Notification = require(script.Parent.Notification)
local Audio = require(ReplicatedStorage.Std.Audio)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local Signal = require(ReplicatedStorage.Std.Signal)
local Utils = require(ReplicatedStorage.EzUi.Utils)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
require(ReplicatedStorage.Policy.PolicyService)
local Confirmation = require(ReplicatedStorage.Module.Confirmation)
local TeamShared = require(ReplicatedStorage.App.TeamShared)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local RunConsts = require(ReplicatedStorage.App.RunConsts)
local WorldTeleportConsts = require(ReplicatedStorage.WorldTeleport.WorldTeleportConsts)
require(ReplicatedStorage.PrivateServer.PrivateServerUtils)
local createElement = Roact.createElement
local store = require(ReplicatedStorage.App.store)
local BigButtonService = require(ReplicatedStorage.App.BigButtonService)
local HudVisibility = require(ReplicatedStorage.App.HudVisibility)
local TopbarHolder = require(ReplicatedStorage.App.UI.TopbarHolder)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local LevelUISystem = require(ReplicatedStorage.Game.Level2.LevelUISystem)
local LevelSystem = require(ReplicatedStorage.Game.Level2.LevelSystem)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local ActionButtonKeybindService = require(ReplicatedStorage.GameSettings.ActionButtonKeybindService)

local function clickSound()
    if Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
            Volume = 0.15
        })
    end
end

local SidebarUI = {}

SidebarUI.onDevPanelToggle = Signal.new()
SidebarUI.onGarageToggle = Signal.new()
SidebarUI.time, SidebarUI.updateTime = Roact.createBinding("4:00 PM")

function SidebarUI.Init(p1)
    local em = p1.em
    local Event = p1.Event
    local CashBuyUI = require(ReplicatedStorage.Game.CashBuyUI)
    local ref = Roact.createRef()
    local t1 = {
        name = "Garage",
        imageId = 127190489611923,
        displayOrder = 10,
        ref = ref,
        onClick = function()
            if Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                    Volume = 0.15
                })
            end

            SidebarUI.onGarageToggle:Fire()
        end
    }

    BigButtonService.add(t1)
    UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
        if gameProcessed then
            return
        end

        if ActionButtonKeybindService.matchesInput("garage", input.KeyCode) then
            SidebarUI.onGarageToggle:Fire()
        end
    end)

    local function updateControllerIcon()
        local v2 = false
        local isGamepad = InputUtils.isGamepad()
        local effectiveKeyCode = ActionButtonKeybindService.getEffectiveKeyCodeForInput("garage", true)

        if isGamepad and effectiveKeyCode then
            if t1.controllerKeybind ~= effectiveKeyCode then
                t1.controllerKeybind = effectiveKeyCode
                v2 = true
            end
        elseif t1.controllerKeybind ~= nil then
            t1.controllerKeybind = nil
            v2 = true
        end

        if v2 then
            BigButtonService.triggerUpdate:Fire()
        end
    end

    task.spawn(updateControllerIcon)
    InputUtils.onInputTypeChanged:Connect(updateControllerIcon)
    ActionButtonKeybindService.onChanged:Connect(updateControllerIcon)

    local confirmation

    TeamShared.promiseIsTeamSwitchingEnabled():andThen(function(p2)
        if p2 then
            BigButtonService.add({
                name = "TeamSwitch",
                imageId = 115837254591479,
                displayOrder = 20,
                onClick = function()
                    if Players.LocalPlayer.PlayerGui then
                        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                            Volume = 0.15
                        })
                    end

                    local ChoosingTeam = Players.LocalPlayer:FindFirstChild("ChoosingTeam")

                    if ChoosingTeam and ChoosingTeam.Value then
                        return
                    end

                    if confirmation ~= nil then
                        confirmation:Destroy()
                        confirmation = nil
                    else
                        confirmation = Confirmation.new("Are you sure you want to switch teams?")
                        confirmation.OnYes:Connect(function()
                            confirmation = nil
                            -- decoded: "k9lzh4or"
                            Event:FireServer("k" .. ("ymf5zl9t4z"):sub(5, 7):reverse():reverse():reverse() .. "" .. "" .. ("o8ahjbh"):sub(4, 4):reverse():reverse():reverse() .. "" .. "4or")
                        end)
                        confirmation.OnNo:Connect(function()
                            confirmation = nil
                        end)
                    end
                end
            })
        end
    end)

    function SidebarUI.ToggleCashUI()
        if SidebarUI.ShopAlreadyLoading then
            return
        end

        if CashBuyUI.IsOpen == false then
            if not CashBuyUI.Loaded then
                SidebarUI.ShopAlreadyLoading = true
                Notification.new({
                    Text = "Loading Store... Please wait!"
                })
                CashBuyUI.OnLoaded:Wait()
                SidebarUI.ShopAlreadyLoading = false
            end

            CashBuyUI.Open()
        else
            CashBuyUI.Close()
        end
    end

    SidebarUI.safesButton = {
        name = "Safes",
        imageId = 130811404959887,
        imageScale = 0.9,
        displayOrder = 40,
        onClick = function()
            if Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                    Volume = 0.15
                })
            end

            store:dispatch({
                type = "toggleSafesOpen"
            })
        end
    }
    BigButtonService.add(SidebarUI.safesButton)
    SidebarUI.settingsButton = {
        name = "Settings",
        imageId = 137380993854206,
        displayOrder = 50,
        onClick = function()
            if Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                    Volume = 0.15
                })
            end

            SidebarUI.onDevPanelToggle:Fire()
        end
    }
    BigButtonService.add(SidebarUI.settingsButton)

    local t2

    if RunUtils.isMainWorld() then
        t2 = {
            name = "Season",
            imageId = 89022856077615,
            displayOrder = 5,
            imageScale = 0.77,
            count = 0,
            circularProgress = 0,
            dailyCircularProgress = 0,
            enabled = false,
            onClick = function()
                LevelUISystem.toggleInfo()
            end
        }
        BigButtonService.add(t2)

        local function updateSeasonButtonProgress()
            local seasonProgressData = LevelUISystem.getSeasonProgressData(Players.LocalPlayer)

            if not seasonProgressData then
                return
            end

            t2.count = seasonProgressData.level
            t2.circularProgress = seasonProgressData.seasonProgress
            t2.dailyCircularProgress = seasonProgressData.dailyProgress
            BigButtonService.triggerUpdate:Fire()
        end

        local seasonProgressData = LevelUISystem.getSeasonProgressData(Players.LocalPlayer)

        if seasonProgressData then
            t2.count = seasonProgressData.level
            t2.circularProgress = seasonProgressData.seasonProgress
            t2.dailyCircularProgress = seasonProgressData.dailyProgress
            BigButtonService.triggerUpdate:Fire()
        end

        LevelSystem.getOnLevelChangedSignal():Connect(function(player)
            if player == Players.LocalPlayer then
                local seasonProgressData = LevelUISystem.getSeasonProgressData(Players.LocalPlayer)

                if not seasonProgressData then
                    return
                end

                t2.count = seasonProgressData.level
                t2.circularProgress = seasonProgressData.seasonProgress
                t2.dailyCircularProgress = seasonProgressData.dailyProgress
                BigButtonService.triggerUpdate:Fire()
            end
        end)
        LevelSystem.getOnExpChangedSignal():Connect(function(player)
            if player == Players.LocalPlayer then
                local seasonProgressData = LevelUISystem.getSeasonProgressData(Players.LocalPlayer)

                if not seasonProgressData then
                    return
                end

                t2.count = seasonProgressData.level
                t2.circularProgress = seasonProgressData.seasonProgress
                t2.dailyCircularProgress = seasonProgressData.dailyProgress
                BigButtonService.triggerUpdate:Fire()
            end
        end)
    elseif RunUtils.isTradeWorld() then
        BigButtonService.add({
            name = "Trade",
            imageId = 9857392770,
            displayOrder = 60,
            onClick = function()
                if Players.LocalPlayer.PlayerGui then
                    Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                        Volume = 0.15
                    })
                end

                store:dispatch({
                    type = "setTradeInventoryOpen",
                    value = not store:getState().tradeInventoryOpen
                })
            end
        })
    end

    if RunUtils.isTradeWorld() then
        local function doesHaveVIP()
            return GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.TradingVIP)
        end

        local t3 = {
            name = "GoHome",
            displayOrder = 70,
            onClick = function()
                if Players.LocalPlayer.PlayerGui then
                    Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                        Volume = 0.15
                    })
                end

                if GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.TradingVIP) then
                    if confirmation ~= nil then
                        confirmation:Destroy()
                        confirmation = nil
                    else
                        confirmation = Confirmation.new("Are you sure you want to return to Jailbreak?")
                        confirmation.OnYes:Connect(function()
                            confirmation = nil
                            ReplicatedStorage:FindFirstChild(WorldTeleportConsts.TELEPORT_TO_WORLD_FROM_TEAM_SWITCH_NAME):FireServer(RunConsts.MAIN_WORLD_NAME)
                        end)
                        confirmation.OnNo:Connect(function()
                            confirmation = nil
                        end)
                    end
                else
                    GamepassUtils.PromptGamepass(GamepassUtils.EnumGamepass.TradingVIP)
                end
            end
        }

        local function updateProps()
            t3.imageId = if GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.TradingVIP) then 10087230550 else 10087230159
        end

        t3.imageId = if GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.TradingVIP) then 10087230550 else 10087230159
        BigButtonService.add(t3)
        GamepassSystem.GetGamepassOwnedSignal(GamepassUtils.EnumGamepass.TradingVIP):Connect(function()
            t3.imageId = if GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.TradingVIP) then 10087230550 else 10087230159
            BigButtonService.triggerUpdate:Fire()
        end)
    end

    function em.zyr1laiy(p3)
        if p3 ~= "Criminal" then
            GameUtil.bounty = 0
            GameUtil.onBountyChanged:Fire(GameUtil.bounty)
        end
    end

    function em.azhvq6if(bounty)
        GameUtil.bounty = bounty
        GameUtil.onBountyChanged:Fire(GameUtil.bounty)
    end

    SidebarUI.SetSafeCount(0)
    store.changed:connect(function(newState, oldState)
        if newState.safesInventoryItems ~= oldState.safesInventoryItems then
            SidebarUI.SetSafeCount(#newState.safesInventoryItems)
        end
    end)
    UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Gamepad1
            and input.KeyCode == Enum.KeyCode.ButtonSelect
            and GuiService.SelectedObject ~= nil then
            Utils.selectIfGamepad(ref:getValue())
        end
    end)

    local CurrentCamera = workspace.CurrentCamera

    local function getComponent()
        local color = Settings.TeamColor[GameUtil.Team]
        local v3 = CurrentCamera.ViewportSize.X > 1 and CurrentCamera.ViewportSize.Y > 1
        local isSmallScreen = Utils.isSmallScreen()

        return createElement(RoactRodux.StoreProvider, {
            store = store
        }, {
            Root = createElement("ScreenGui", {
                ResetOnSpawn = false,
                Enabled = not HudVisibility.isHidden(),
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
            }, {
                Buttons = if isSmallScreen and v3 then createElement(TopbarHolder, {
                    color = color,
                    buttons = BigButtonService.active,
                    toggleCashUI = SidebarUI.ToggleCashUI
                }) else nil
            })
        })
    end

    local SidebarGui = Roact.mount(getComponent(), Players.LocalPlayer.PlayerGui, "SidebarGui")
    local v1

    local function updateSeason()
        local enabled = Utils.isSmallScreen() and not LevelUISystem.hidden

        if t2 and t2.enabled ~= enabled then
            t2.enabled = enabled
            ActionButtonService.triggerUpdate:Fire()
        end
    end

    Utils.getViewportSizeChangedSignal():Connect(function()
        if v1 then
            task.cancel(v1)
        end

        v1 = task.delay(0.1, function()
            Roact.update(SidebarGui, getComponent())
            v1 = nil
        end)

        local enabled = Utils.isSmallScreen() and not LevelUISystem.hidden

        if t2 and t2.enabled ~= enabled then
            t2.enabled = enabled
            ActionButtonService.triggerUpdate:Fire()
        end
    end)
    task.spawn(updateSeason)
    LevelUISystem.visibilityChanged:Connect(updateSeason)
    GameUtil.OnTeamChanged:Connect(function(_)
        Roact.update(SidebarGui, getComponent())
    end)
    HudVisibility.changed:Connect(function()
        Roact.update(SidebarGui, getComponent())
    end)
end

function SidebarUI.SetTime(time)
    SidebarUI.updateTime(time)
end

function SidebarUI.SetSafeCount(count)
    if SidebarUI.safesButton then
        SidebarUI.safesButton.count = count
        BigButtonService.triggerUpdate:Fire()
    end
end

return SidebarUI
