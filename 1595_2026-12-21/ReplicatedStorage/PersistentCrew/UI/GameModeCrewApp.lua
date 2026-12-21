local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local Utils = require(ReplicatedStorage.EzUi.Utils)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
require(ReplicatedStorage.Glicko2.Glicko2Consts)
require(ReplicatedStorage.EzUi.Dictionary)
require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)
local PersistentCrewBattleUtils = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleUtils)
local Elapsed = require(ReplicatedStorage.PersistentCrewBattle.UI.Elapsed)
local BattleCrewInfo = require(ReplicatedStorage.PersistentCrewBattle.UI.BattleCrewInfo)
local Welcome = require(ReplicatedStorage.PersistentCrewBattle.UI.Welcome)

local function playClick()
    if Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
            Volume = 0.2
        })
    end
end

local PersistentCrewApp = Roact.PureComponent:extend("PersistentCrewApp")

PersistentCrewApp.defaultProps = {
    size = UDim2.fromScale(0.9, 0.9),
    position = UDim2.fromScale(0.5, 0.5),
    anchorPoint = Vector2.new(0.5, 0.5)
}

function PersistentCrewApp.init(self)
    self.maid = Maid.new()
    self:setState({
        showRequests = false,
        countdownTil = 0,
        countdownVisible = false,
        isSmallScreen = Utils.isSmallScreen()
    })
    self.maid:GiveTask(Utils.getViewportSizeChangedSignal():Connect(function()
        self:setState({
            isSmallScreen = Utils.isSmallScreen()
        })
    end))
    self.onClickCloseWelcome = function()
        self:setState({
            welcomeVisible = false
        })

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end
    self.onCountdownElapsed = function(p3)
        if p3 < 0 then
            self:setState({
                countdownVisible = false
            })
            self.props.onCountdownFinished()
        end
    end
end

function PersistentCrewApp.render(self)
    local t1 = {}

    if self.state.welcomeVisible then
        t1.Welcome = createElement(Welcome, {
            onClickClose = self.onClickCloseWelcome
        })
    end

    local CrewBattleTeam = Players.LocalPlayer:GetAttribute("CrewBattleTeam")
    local keys = {}

    for key in self.props.clanName do
        table.insert(keys, key)
    end

    local v1 = if keys[1] == CrewBattleTeam then keys[2] else keys[1]
    local attackingClanId = self.props.attackingClanId
    local color = Color3.fromRGB(121, 251, 177)
    local backgroundColor3 = Color3.fromRGB(255, 49, 49)
    local penalty = self.props.penalty
    local v2 = penalty ~= nil

    if self.props.isBattleServer then
        t1.Container = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0)
        }, {
            BorderOuter = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -48, 1, -48),
                Position = UDim2.fromOffset(24, 24)
            }, {
                UIStroke = createElement("UIStroke", {
                    Thickness = 2,
                    Transparency = 0.75,
                    Color = if v2 then backgroundColor3 else color
                }),
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 32)
                })
            }),
            BorderInner = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -84, 1, -84),
                Position = UDim2.fromOffset(42, 42)
            }, {
                UIStroke = createElement("UIStroke", {
                    Thickness = 2,
                    Transparency = 0.5,
                    Color = color
                }),
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 32)
                })
            })
        })
        t1.Penalty = v2 and createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ZIndex = 3,
            Size = UDim2.new(0.5, 0, 0, 16),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0, 23)
        }, {
            Timer = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = backgroundColor3,
                Size = UDim2.fromScale(0.1, 1),
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.fromScale(0.5, 0)
            }, {
                UICorners = createElement("UICorner", {
                    CornerRadius = UDim.new(0.25, 0)
                }),
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Font = Enum.Font.FredokaOne,
                    Text = penalty,
                    TextColor3 = Color3.new(1, 1, 1)
                })
            })
        })

        local v3 = if self.state.isSmallScreen then 27 else 0

        t1.TopBar = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ZIndex = 3,
            Size = UDim2.new(0.5, 0, 0, 24),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0, v3 + 41)
        }, {
            Timer = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
                Size = UDim2.fromScale(0.125, 1.5),
                AnchorPoint = Vector2.new(0.5, 0.25),
                Position = UDim2.fromScale(0.5, 0.5)
            }, {
                UIStroke = createElement("UIStroke", {
                    Thickness = 2,
                    Transparency = 0.5,
                    Color = color
                }),
                UICorners = createElement("UICorner", {
                    CornerRadius = UDim.new(0.25, 0)
                }),
                ElapsedContainer = createElement(Elapsed, {
                    font = Enum.Font.FredokaOne,
                    position = UDim2.fromScale(0.5, 0.5),
                    textColor = ColorUtils.saturateBy(color, 0.8),
                    createdAt = self.props.startedAt[attackingClanId],
                    elapsed = self.props.timeTook[attackingClanId],
                    disabled = self.props.startedAt[attackingClanId] == nil
                })
            }),
            CrewOurs = createElement(BattleCrewInfo, {
                clanName = self.props.clanName[CrewBattleTeam],
                backgroundColor = color,
                size = UDim2.fromScale(0.4, 1),
                position = UDim2.fromScale(0, 0.5),
                anchorPoint = Vector2.new(0, 0.5),
                createdAt = self.props.startedAt[CrewBattleTeam],
                elapsed = if self.props.startedAt[CrewBattleTeam] == nil then 0 else self.props.timeTook[CrewBattleTeam],
                disabled = self.props.startedAt[CrewBattleTeam] == nil,
                attacking = CrewBattleTeam == attackingClanId,
                robberiesCompleted = self.props.robberiesCompleted
            }),
            CrewTheirs = createElement(BattleCrewInfo, {
                clanName = self.props.clanName[v1],
                backgroundColor = color,
                size = UDim2.fromScale(0.4, 1),
                position = UDim2.fromScale(1, 0.5),
                anchorPoint = Vector2.new(1, 0.5),
                createdAt = self.props.startedAt[v1],
                elapsed = if self.props.startedAt[v1] == nil then 0 else self.props.timeTook[v1],
                disabled = self.props.startedAt[v1] == nil,
                attacking = v1 == attackingClanId,
                robberiesCompleted = self.props.robberiesCompleted
            }, {
                Report = false
            })
        })

        if self.state.countdownVisible then
            t1.Countdown = createElement(Elapsed, {
                countDown = true,
                alwaysShowMinutes = false,
                createdAt = self.state.countdownTil,
                onElapsed = self.onCountdownElapsed,
                textColor = Color3.new(0.2, 0.2, 0.2)
            }, {
                UIStroke = createElement("UIStroke", {
                    Thickness = 2,
                    Color = Color3.fromRGB(255, 215, 0)
                })
            })
        end
    end

    return Roact.createFragment(t1)
end

function PersistentCrewApp.didMount(self)
    self:_updateWelcomeVisible()

    local function updateCountdown()
        local roundStarts = PersistentCrewBattleUtils.getRoundStartsAt()

        if roundStarts and workspace:GetServerTimeNow() < roundStarts then
            self:setState({
                countdownVisible = true,
                countdownTil = roundStarts
            })
        end
    end

    self.maid:GiveTask(PersistentCrewBattleUtils.getRoundStartsAtAttributeChangedSignal():Connect(updateCountdown))
    updateCountdown()
end

function PersistentCrewApp._updateWelcomeVisible(self)
    if self.props.isBattleServer then
        self:setState({
            welcomeVisible = true
        })
    end
end

function PersistentCrewApp.didUpdate(self, prevProps, _)
    if self.props.isBattleServer ~= prevProps.isBattleServer then
        self:_updateWelcomeVisible()
    end
end

function PersistentCrewApp.willUnmount(self)
    self.maid:DoCleaning()
end

return RoactRodux.connect(function(state, _)
    return {
        timeTook = state.timeTook,
        startedAt = state.startedAt,
        isBattleServer = state.isBattleServer,
        clanName = state.clanName,
        networkMutexLocked = state.networkMutexLocked,
        robberiesCompleted = state.robberiesCompleted,
        attackingClanId = state.attackingClanId,
        battleResponseData = state.battleResponseData,
        penalty = state.penalty
    }
end, function(dispatch)
    return {
        onClickClose = function()
            dispatch({
                type = "setGroupVisible",
                value = false
            })

            if Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                    Volume = 0.2
                })
            end
        end,
        onClickViewMe = function()
            dispatch({
                type = "setMembers",
                value = {}
            })
            dispatch({
                type = "setViewingClanInfo",
                value = nil
            })
        end
    }
end)(PersistentCrewApp)
