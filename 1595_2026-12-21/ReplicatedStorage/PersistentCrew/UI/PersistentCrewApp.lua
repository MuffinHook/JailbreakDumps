local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local Utils = require(ReplicatedStorage.EzUi.Utils)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Glicko2Consts = require(ReplicatedStorage.Glicko2.Glicko2Consts)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)
local PersistentCrewBattleUtils = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleUtils)
local JoinOrCreate = require(script.Parent.JoinOrCreate)
local Info = require(script.Parent.Info)
local BattleInvites = require(ReplicatedStorage.PersistentCrewBattle.UI.BattleInvites)
local Elapsed = require(ReplicatedStorage.PersistentCrewBattle.UI.Elapsed)
local BattleCrewInfo = require(ReplicatedStorage.PersistentCrewBattle.UI.BattleCrewInfo)
local ReportCrew = require(ReplicatedStorage.PersistentCrewBattle.UI.ReportCrew)
local Welcome = require(ReplicatedStorage.PersistentCrewBattle.UI.Welcome)
local Responses = require(ReplicatedStorage.PersistentCrewBattle.UI.Responses)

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
    self.onClickAdmin = function(p3)
        self.props.attemptAdmin(p3.userId)
    end
    self.onClickRenameCrew = function(p4)
        self.props.attemptRenameCrew(p4)
    end
    self.onClickUnAdmin = function(p5)
        self.props.attemptUnAdmin(p5.userId)
    end
    self.onClickKick = function(p6)
        self.props.attemptKick(p6.userId)
    end
    self.onClickJoinRequestAccept = function(p7)
        self.props.onClickJoinRequestAccept(p7.userId)
    end
    self.onClickJoinRequestDeny = function(p8)
        self.props.onClickJoinRequestDeny(p8.userId)
    end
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
    self.onClickToggleRequests = function()
        self:setState({
            showRequests = not self.state.showRequests
        })

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end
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
    self.onClickViewMe = function()
        self.props.attemptViewUserIdClan(Players.LocalPlayer.UserId)
        self.props.onClickViewMe()

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end
    self.onCountdownElapsed = function(p9)
        if p9 < 0 then
            self:setState({
                countdownVisible = false
            })
            self.props.onCountdownFinished()
        end
    end
    self.onReportDialogClose = function()
        self:setState({
            reportDialogVisible = false
        })
    end
    self.onReportDialogSubmit = function(p10, p11)
        self.props.attemptReportCrew(p10, p11)
    end
end

function PersistentCrewApp.render(self)
    local currentClanInfo = self.props.currentClanInfo
    local viewingClanInfo = self.props.viewingClanInfo or currentClanInfo
    local t1 = {}

    if self.props.groupVisible then
        local t2 = {}
        local size, position

        if viewingClanInfo then
            local ClanName = viewingClanInfo.ClanName
            local DisplayRating = viewingClanInfo.DisplayRating or Glicko2Consts.DEFAULT_MU
            local BattlesPlayed = viewingClanInfo.BattlesPlayed or 0
            local BattlesWon = viewingClanInfo.BattlesWon or 0
            local UserId = if Players.LocalPlayer then Players.LocalPlayer.UserId else -1

            size = UDim2.fromScale(1, 0.5)

            local v4 = if self.props.battleResponseData ~= nil then 0.1 else 0

            position = UDim2.fromScale(0.5, 0.5 - v4)

            local crewProps = {}

            crewProps.aspectRatio = 1.7777777777777777
            crewProps.verticalPaddingRatio = 128
            crewProps.clanId = viewingClanInfo.ClanId
            crewProps.playersClanId = viewingClanInfo.PlayersClanId
            crewProps.isPlayersClan = viewingClanInfo.PlayersClanId == viewingClanInfo.ClanId
            crewProps.leaderboardRank = viewingClanInfo.LeaderboardRank
            crewProps.isAdminOfViewingClan = viewingClanInfo.AdminIdMap[tostring(UserId)] == true
            crewProps.isAdminOfCurrentClan = currentClanInfo and currentClanInfo.AdminIdMap[tostring(UserId)] == true
            crewProps.battlesPlayed = BattlesPlayed
            crewProps.battlesWon = BattlesWon
            crewProps.attemptLeave = self.props.attemptLeave
            crewProps.clanOwnerUserId = viewingClanInfo.OwnerUserId
            crewProps.clanName = ClanName
            crewProps.clanDisplayRating = DisplayRating
            crewProps.flagColor = viewingClanInfo.FlagColor
            crewProps.membersOnlineMap = self.props.membersOnlineMap
            crewProps.showRequests = self.state.showRequests
            crewProps.members = self.props.members
            crewProps.joinRequests = self.props.joinRequests
            crewProps.isReadiedUp = self.props.isReadiedUp
            crewProps.playerHasAcceptedInvite = self.props.battleResponseData ~= nil
            crewProps.playerDisplayRating = viewingClanInfo.PlayerDisplayRating
            crewProps.attemptBattleClanId = self.props.attemptBattleClanId
            crewProps.attemptViewUserIdClan = self.props.attemptViewUserIdClan
            crewProps.onClickAdmin = self.onClickAdmin
            crewProps.onClickRenameCrew = self.onClickRenameCrew
            crewProps.onClickUnAdmin = self.onClickUnAdmin
            crewProps.onClickKick = self.onClickKick
            crewProps.onClickJoinRequestAccept = self.onClickJoinRequestAccept
            crewProps.onClickJoinRequestDeny = self.onClickJoinRequestDeny
            crewProps.onClickToggleRequests = self.onClickToggleRequests
            crewProps.attemptRequestJoinUserId = self.props.attemptRequestJoinUserId
            crewProps.onClickReadyUp = self.props.onClickReadyUp
            crewProps.onClickUnreadyUp = self.props.onClickUnreadyUp
            crewProps.networkMutexLocked = self.props.networkMutexLocked
            crewProps.onClickViewMe = self.onClickViewMe
            crewProps.onClickClose = self.props.onClickClose
            t2.Crew = createElement(Info, crewProps)
        else
            size = UDim2.fromScale(1, 0.35)
            position = UDim2.fromScale(0.5, 0.5)
            t2.JoinOrCreate = createElement(JoinOrCreate, {
                aspectRatio = 1.7777777777777777,
                verticalPaddingRatio = 128,
                attemptCreate = self.props.attemptCreate,
                attemptViewUserIdClan = self.props.attemptViewUserIdClan,
                networkMutexLocked = self.props.networkMutexLocked,
                onClickClose = self.props.onClickClose
            })
        end

        t1.Group = createElement(
            "Frame",
            {
                BackgroundTransparency = 0.8,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Size = size,
                Position = position,
                AnchorPoint = self.props.anchorPoint
            },
            Dictionary.merge({
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 1.7777777777777777
                }),
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 8)
                })
            }, t2)
        )
    end

    if self.state.welcomeVisible then
        t1.Welcome = createElement(Welcome, {
            onClickClose = self.onClickCloseWelcome
        })
    end

    t1.BattleInvites = createElement(BattleInvites, {
        size = UDim2.new(0.3333333333333333, 0, 0.3333333333333333, 0),
        position = self.state.isSmallScreen and UDim2.new(0.5, 0, 0.6666666666666666, 0) or UDim2.new(1, 0, 0.5, 0),
        anchorPoint = self.state.isSmallScreen and Vector2.new(0.5, 0.5) or Vector2.new(1, 0.5),
        onAccept = self.props.onAcceptBattleInvite,
        onDecline = self.props.onDeclineBattleInvite
    })

    local v1 = viewingClanInfo and viewingClanInfo.ClanId
    local keys = {}

    for key in self.props.clanName do
        table.insert(keys, key)
    end

    local v2 = if keys[1] == v1 then keys[2] else keys[1]
    local attackingClanId = self.props.attackingClanId
    local color = Color3.fromRGB(121, 251, 177)
    local backgroundColor3 = Color3.fromRGB(255, 49, 49)
    local penalty = self.props.penalty
    local v3 = penalty ~= nil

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
                    Color = if v3 then backgroundColor3 else color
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
        t1.Penalty = v3 and createElement("Frame", {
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
        t1.TopBar = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ZIndex = 3,
            Size = UDim2.new(0.5, 0, 0, 24),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0, 41)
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
                clanName = self.props.clanName[v1],
                backgroundColor = color,
                size = UDim2.fromScale(0.4, 1),
                position = UDim2.fromScale(0, 0.5),
                anchorPoint = Vector2.new(0, 0.5),
                createdAt = self.props.startedAt[v1],
                elapsed = if self.props.startedAt[v1] == nil then 0 else self.props.timeTook[v1],
                disabled = self.props.startedAt[v1] == nil,
                attacking = v1 == attackingClanId,
                robberiesCompleted = self.props.robberiesCompleted
            }),
            CrewTheirs = createElement(BattleCrewInfo, {
                clanName = self.props.clanName[v2],
                backgroundColor = color,
                size = UDim2.fromScale(0.4, 1),
                position = UDim2.fromScale(1, 0.5),
                anchorPoint = Vector2.new(1, 0.5),
                createdAt = self.props.startedAt[v2],
                elapsed = if self.props.startedAt[v2] == nil then 0 else self.props.timeTook[v2],
                disabled = self.props.startedAt[v2] == nil,
                attacking = v2 == attackingClanId,
                robberiesCompleted = self.props.robberiesCompleted
            }, {
                Report = createElement("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 1),
                    Position = UDim2.new(1, 4, 0, 0)
                }, {
                    Image = createElement("ImageButton", {
                        BackgroundColor3 = Color3.fromRGB(251, 121, 121),
                        Size = UDim2.fromScale(1, 1),
                        Image = "rbxassetid://14280463776",
                        [Roact.Event.Activated] = function()
                            self:setState({
                                reportDialogVisible = not self.state.reportDialogVisible
                            })
                        end
                    }, {
                        Corner = createElement("UICorner", {
                            CornerRadius = UDim.new(0, 4)
                        })
                    }),
                    AspectRatio = createElement("UIAspectRatioConstraint", {
                        AspectRatio = 1
                    })
                })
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

        if self.state.reportDialogVisible then
            t1.ReportDialog = createElement(ReportCrew, {
                size = UDim2.fromScale(1, 0.45),
                onClose = self.onReportDialogClose,
                onSubmit = self.onReportDialogSubmit
            })
        end
    end

    if self.props.battleResponseData then
        local battleResponseData = self.props.battleResponseData
        local TheirClanInfo = battleResponseData.TheirClanInfo

        t1.Responses = createElement(Responses, {
            aspectRatio = 2.8,
            verticalPaddingRatio = 64,
            zIndex = 3,
            anchorPoint = Vector2.new(0.5, 1),
            position = UDim2.fromScale(0.5, 0.875),
            size = UDim2.fromScale(1, 0.2),
            numPlayersPerTeam = battleResponseData.NumPlayersPerTeam,
            clanNameOurs = battleResponseData.OurClanInfo.ClanName,
            clanOwnerOurs = battleResponseData.OurClanInfo.OwnerUserId,
            clanColorOurs = Color3.fromHex(battleResponseData.OurClanInfo.FlagColorStr),
            clanMembersOurs = battleResponseData.OurClanAccepted,
            clanNameTheirs = if TheirClanInfo then TheirClanInfo.ClanName else nil,
            clanOwnerTheirs = if TheirClanInfo then TheirClanInfo.OwnerUserId else nil,
            clanColorTheirs = if TheirClanInfo then Color3.fromHex(TheirClanInfo.FlagColorStr) else nil,
            clanMembersTheirs = battleResponseData.TheirClanAccepted,
            onUnAcceptBattleInvite = self.props.onUnAcceptBattleInvite
        })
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
        viewingClanInfo = state.viewingClanInfo,
        currentClanInfo = state.currentClanInfo,
        membersOnlineMap = state.membersOnlineMap,
        members = state.members,
        joinRequests = state.joinRequests,
        isReadiedUp = state.isReadiedUp,
        groupVisible = state.groupVisible,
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
