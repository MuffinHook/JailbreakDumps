local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local paddedScrollingGrid = require(ReplicatedStorage.Safes.UI.paddedScrollingGrid)
local Notification = require(ReplicatedStorage.Game.Notification)
require(ReplicatedStorage.Game.PlayerUtils)
local PersistentCrewBattleConsts = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)
local PersistentCrewBattleUtils = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleUtils)
local TextButton = require(script.Parent.TextButton)
local Member = require(script.Parent.Member)
local Flag = require(script.Parent.Flag)
local Info = Roact.PureComponent:extend("Info")

function Info.init(self)
    self:setState({
        searchText = "",
        isRenamingClan = false
    })
    self.onClickLeave = function()
        self.props.attemptLeave()
    end
    self.playerSearchTextBoxTextChanged = function(p3)
        self:setState({
            searchText = p3.Text
        })
    end
    self.crewSearchTextBoxFocusLost = function(_, p5)
        if p5 then
            self.onClickViewClan()
        end
    end
    self.crewSearchTextBoxRef = Roact.createRef()
    self.onClickViewClan = function()
        local value = self.crewSearchTextBoxRef:getValue()
        local Text = value.Text

        if Text == "" then
            return
        end

        value.Text = ""

        local UserId = Players:GetUserIdFromNameAsync(Text)

        if UserId then
            self.props.attemptViewUserIdClan(UserId)
        end
    end
    self.crewRenameTextBoxRef = Roact.createRef()
    self.renameCrewTextFocusLost = function()
        local value = self.crewRenameTextBoxRef:getValue()

        if not value then
            return
        end

        local Text = value.Text

        if Text == "" then
            return
        end

        value.Text = ""
        self:setState({
            isEditingClanName = false
        })
        self.props.onClickRenameCrew(Text)
    end
    self.onClickBattle = function(count: number)
        assert(typeof(count) == "number", "count must be a number")

        return function()
            if self.props.isReadiedUp then
                Notification.new({
                    Text = "Cannot start unranked battle while in ranked matchamking!"
                })
            end

            self.props.attemptBattleClanId(self.props.clanId, count)
        end
    end
    self:_buildMembers()
    self.uncurryPropsIndex = function(callback, p6)
        return function(_)
            return callback(self.lastMembers[p6])
        end
    end
end

Info.defaultProps = {
    flagColor = Color3.new(1, 0, 0)
}

function Info._buildMembers(self)
    local lastMembers = {}
    local searchText = self.state.searchText
    local v1 = if self.props.showRequests then self.props.joinRequests else self.props.members

    if v1 then
        for _, value in v1 do
            if not (#searchText > 0) or string.find(string.lower(value.displayName), string.lower(searchText)) then
                if self.props.membersOnlineMap then
                    value.isOnline = self.props.membersOnlineMap[tostring(value.userId)]
                end

                table.insert(lastMembers, value)
            end
        end
    end

    if not self.props.showRequests then
        table.sort(lastMembers, function(a, b)
            if a.isOnline ~= b.isOnline then
                return a.isOnline
            end

            if a.isAdmin ~= b.isAdmin then
                return a.isAdmin
            end

            local v2 = a.battlesPlayed - a.battlesWon
            local v3 = b.battlesPlayed - b.battlesWon
            local v4 = a.battlesWon / v2
            local v5 = b.battlesPlayed / v3

            if v4 ~= v5 then
                return v5 < v4
            end

            return a.displayName < b.displayName
        end)
    end

    self.lastMembers = lastMembers
end

function Info.render(self)
    local children = {}

    self:_buildMembers()

    local isAdminOfCurrentClan = self.props.isAdminOfCurrentClan
        and self.props.isPlayersClan
        and self.props.playersClanId ~= nil
        and not self.props.playerHasAcceptedInvite
    local isAdminOfCurrentClan2 = self.props.isAdminOfCurrentClan
        and not self.props.isPlayersClan
        and self.props.playersClanId ~= nil
        and not self.props.playerHasAcceptedInvite
    local playerDisplayRating = self.props.playerDisplayRating or "N/A"
    local t1 = { 1, 2, 3, 4, 5 }
    local battleChildren = {}

    for key, value in t1 do
        battleChildren[key] = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingTop = 0,
            paddingBottom = 0,
            size = UDim2.fromScale(1 / #t1, 1),
            position = UDim2.fromScale((key - 1) / #t1, 0),
            paddingLeft = if key > 1 then 0.5 else 0,
            paddingRight = if key < #t1 then 0.5 else 0
        }, {
            Button = createElement(TextButton, {
                size = UDim2.new(1, 0, 1, 0),
                text = ("%dv%d"):format(value, value),
                backgroundColor = Color3.fromRGB(88, 172, 246),
                onClick = self.onClickBattle(value),
                disabled = self.props.networkMutexLocked
            })
        })
    end

    local itemDefaults = {
        networkMutexLocked = self.props.networkMutexLocked,
        showRequests = self.props.showRequests,
        uncurryPropsIndex = self.uncurryPropsIndex,
        onClickAdmin = self.props.onClickAdmin,
        onClickUnAdmin = self.props.onClickUnAdmin,
        onClickKick = self.props.onClickKick,
        onClickJoinRequestAccept = self.props.onClickJoinRequestAccept,
        onClickJoinRequestDeny = self.props.onClickJoinRequestDeny
    }
    local v6 = 0.3055555555555556 * self.props.aspectRatio / 1.5
    local LocalPlayer = Players.LocalPlayer
        and Players.LocalPlayer.UserId == self.props.clanOwnerUserId
        and not self.state.isEditingClanName
    local LocalPlayer2 = Players.LocalPlayer
        and Players.LocalPlayer.UserId == self.props.clanOwnerUserId
        and self.state.isEditingClanName
    local v7 = LocalPlayer or LocalPlayer2
    local headerProps = {
        backgroundTransparency = 0,
        paddingLeft = 0,
        paddingRight = 0,
        paddingTop = 0,
        paddingBottom = 0.5,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        size = UDim2.new(1, 0, 0.09090909090909091, 0)
    }
    local headerChildren = {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        })
    }
    local titleContainerProps = {
        backgroundTransparency = 1,
        size = UDim2.new(1, 0, 1, 0)
    }
    local titleContainerChildren = {
        ButtonContainer = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingRight = 0.5,
            paddingTop = 0,
            paddingBottom = 0,
            paddingLeft = 0,
            size = UDim2.new(0.1, 0, 1, 0)
        }, {
            RenameButton = LocalPlayer and createElement(TextButton, {
                text = "RENAME",
                size = UDim2.new(1, 0, 1, 0),
                backgroundColor = Color3.fromRGB(88, 172, 246),
                onClick = function()
                    self:setState({
                        isEditingClanName = true
                    })
                end,
                disabled = self.props.networkMutexLocked
            }),
            CancelButton = LocalPlayer2 and createElement(TextButton, {
                text = "CANCEL",
                size = UDim2.new(1, 0, 1, 0),
                backgroundColor = Color3.fromRGB(88, 172, 246),
                onClick = function()
                    self:setState({
                        isEditingClanName = false
                    })
                end,
                disabled = self.props.networkMutexLocked
            })
        }),
        RenameNameContainer = LocalPlayer2 and createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingRight = 0,
            paddingTop = 0,
            paddingBottom = 0,
            paddingLeft = 0.5,
            size = UDim2.new(0.9, 0, 1, 0),
            position = UDim2.new(0.1, 0, 0, 0)
        }, {
            RenameTextInput = createElement("TextBox", {
                BackgroundTransparency = 1,
                BackgroundColor3 = Color3.new(1, 0, 1),
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 1, 0),
                PlaceholderText = "RENAME CREW...",
                TextColor3 = Color3.new(1, 1, 1),
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "",
                Font = Enum.Font.Bangers,
                TextScaled = true,
                [Roact.Ref] = self.crewRenameTextBoxRef,
                [Roact.Event.FocusLost] = self.renameCrewTextFocusLost
            })
        })
    }

    titleContainerChildren.NameContainer = not LocalPlayer2 and createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingRight = 0,
        paddingTop = 0,
        paddingBottom = 0,
        size = if v7 then UDim2.fromScale(0.9, 1) else UDim2.fromScale(1, 1),
        position = if v7 then UDim2.fromScale(0.1, 0) else UDim2.fromScale(0, 0),
        paddingLeft = if v7 then 0.5 else 0
    }, {
        ClanName = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 1,
            TextScaled = true,
            Size = UDim2.fromScale(1, 1),
            Font = Enum.Font.Bangers,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = self.props.clanName,
            TextColor3 = Color3.new(1, 1, 1)
        })
    })
    headerChildren.TitleContainer = createElement(PaddedContainer, titleContainerProps, titleContainerChildren)
    headerChildren.PlayerRatingContainer = createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingRight = 0,
        paddingTop = 0,
        paddingBottom = 0,
        paddingLeft = 0,
        size = UDim2.fromScale(0.3, 0.8),
        position = UDim2.fromScale(0.7, 0.1)
    }, {
        PaddedClanName = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingRight = 1,
            paddingTop = 0,
            paddingBottom = 0,
            paddingLeft = 1,
            size = UDim2.fromScale(1, 1)
        }, {
            ClanName = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.fromScale(1, 1),
                Font = Enum.Font.Bangers,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "Personal Rating: " .. playerDisplayRating,
                TextColor3 = Color3.new(1, 1, 1)
            })
        }),
        UIStroke = createElement("UIStroke", {
            Thickness = 1,
            Color = Color3.new(1, 1, 1)
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        })
    })
    children.Header = createElement(PaddedContainer, headerProps, headerChildren)
    children.Flag = createElement(PaddedContainer, {
        backgroundTransparency = 0,
        paddingLeft = 0,
        paddingRight = 0.5,
        paddingTop = 0.5,
        paddingBottom = 0.5,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        position = UDim2.new(0, 0, 0.09090909090909091, 0),
        size = UDim2.new(0.25, 0, 0.8181818181818181 * v6, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Flag = createElement(Flag, {
            flagColor = self.props.flagColor,
            userId = self.props.clanOwnerUserId
        })
    })

    local wlRatio = PersistentCrewBattleUtils.calculateWLRatio(self.props.battlesWon, self.props.battlesPlayed)
    local n1 = 0

    if self.props.membersOnlineMap then
        for _, _ in self.props.membersOnlineMap do
            n1 += 1
        end
    end

    local v8 = string.find(self.props.clanDisplayRating, "?") ~= nil and self.props.isPlayersClan
    local size = if v8 then UDim2.new(1, 0, 0.1, 0) else UDim2.new(1, 0, 0.15, 0)
    local v9 = if v8 then 0.02 else 0
    local text = if self.props.leaderboardRank then ("RANK: %d, RATING: %s"):format(self.props.leaderboardRank, self.props.clanDisplayRating) else ("RATING: %s"):format(self.props.clanDisplayRating)
    local body1BottomProps = {
        backgroundTransparency = 0,
        paddingLeft = 0,
        paddingRight = 0.5,
        paddingTop = 0.5,
        paddingBottom = 0.5,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        position = UDim2.new(0, 0, 0.8181818181818181 * v6 + 0.09090909090909091, 0),
        size = UDim2.new(0.25, 0, 0.8181818181818181 * (1 - v6), 0)
    }
    local body1BottomChildren = {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Rating = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingTop = 0,
            paddingBottom = 0,
            size = size
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.FredokaOne,
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = text,
                TextColor3 = Color3.new(1, 1, 1)
            })
        }),
        ProvisionalRatingExplanation = v8 and createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingTop = 0,
            paddingBottom = 0,
            size = UDim2.new(1, 0, 0.09, 0),
            position = UDim2.new(0, 0, 0.08, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.FredokaOne,
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = ("Leaderboard unlocks at %d battles"):format(PersistentCrewBattleConsts.NUM_PROVISIONAL_RATING_BATTLES),
                TextColor3 = Color3.new(1, 1, 1)
            })
        }),
        Online = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingTop = 0,
            paddingBottom = 0,
            size = UDim2.new(1, 0, 0.125, 0),
            position = UDim2.new(0, 0, v9 + 0.15, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.FredokaOne,
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = if n1 then ("%d online"):format(n1) else "... online",
                TextColor3 = Color3.new(0.7, 0.7, 0.7)
            })
        }),
        Won = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingTop = 0,
            paddingBottom = 0,
            size = UDim2.new(1, 0, 0.125, 0),
            position = UDim2.new(0, 0, v9 + 0.275, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.FredokaOne,
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = ("%d battles"):format(self.props.battlesPlayed or 0),
                TextColor3 = Color3.new(0.7, 0.7, 0.7)
            })
        }),
        WLRatio = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingTop = 0,
            paddingBottom = 0,
            size = UDim2.new(1, 0, 0.125, 0),
            position = UDim2.new(0, 0, v9 + 0.4, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.FredokaOne,
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = wlRatio and "W/L: " .. wlRatio or "W/L: ...",
                TextColor3 = Color3.new(0.7, 0.7, 0.7)
            })
        }),
        RankedBattleTitleContainer = isAdminOfCurrentClan and createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingTop = 0,
            size = UDim2.new(1, 0, 0.1, 0),
            position = UDim2.new(0, 0, 0.6, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.FredokaOne,
                Text = ("BATTLE (RANKED, %dv%d)"):format(
                    PersistentCrewBattleConsts.RANKED_BATTLE_TEAM_SIZE,
                    PersistentCrewBattleConsts.RANKED_BATTLE_TEAM_SIZE
                ),
                TextColor3 = Color3.new(1, 1, 1)
            })
        })
    }

    body1BottomChildren.ReadyUpContainer = isAdminOfCurrentClan and createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingTop = 0,
        size = UDim2.new(1, 0, 0.15, 0),
        position = UDim2.fromScale(0, 0.7)
    }, {
        Button = createElement(TextButton, {
            size = UDim2.new(1, 0, 1, 0),
            position = UDim2.new(1, 0, 0, 0),
            anchorPoint = Vector2.new(1, 0),
            text = if self.props.isReadiedUp then "LEAVE MATCHMAKING" else "ENTER MATCHMAKING",
            backgroundColor = Color3.fromRGB(88, 172, 246),
            onClick = self.props.isReadiedUp and self.props.onClickUnreadyUp or self.props.onClickReadyUp,
            disabled = self.props.networkMutexLocked
        })
    })
    body1BottomChildren.Leave = self.props.isPlayersClan and createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingTop = 0,
        size = UDim2.fromScale(1, 0.15),
        position = UDim2.fromScale(0, 0.85)
    }, {
        Button = createElement(TextButton, {
            text = "LEAVE CREW",
            size = UDim2.new(1, 0, 1, 0),
            backgroundColor = Color3.fromRGB(233, 76, 64),
            onClick = self.onClickLeave,
            disabled = self.props.networkMutexLocked
        })
    })
    body1BottomChildren.JoinContainer = self.props.playersClanId == nil and createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingTop = 0,
        size = UDim2.new(1, 0, 0.15, 0),
        position = UDim2.fromScale(0, 0.85)
    }, {
        Button = createElement(TextButton, {
            text = "REQUEST JOIN CREW",
            size = UDim2.new(1, 0, 1, 0),
            position = UDim2.new(1, 0, 0, 0),
            anchorPoint = Vector2.new(1, 0),
            backgroundColor = Color3.fromRGB(88, 172, 246),
            onClick = function()
                self.props.attemptRequestJoinUserId(self.props.clanOwnerUserId)
            end,
            disabled = self.props.networkMutexLocked
        })
    })
    body1BottomChildren.UnrankedBattleTitleContainer = isAdminOfCurrentClan2 and createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingTop = 0,
        size = UDim2.new(1, 0, 0.15, 0),
        position = UDim2.new(0, 0, 0.7, 0)
    }, {
        Text = createElement("TextLabel", {
            BackgroundTransparency = 1,
            Text = "BATTLE (UNRANKED)",
            LineHeight = 1,
            TextScaled = true,
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Font = Enum.Font.FredokaOne,
            TextColor3 = Color3.new(1, 1, 1)
        })
    })
    body1BottomChildren.Battle = isAdminOfCurrentClan2 and createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingTop = 0,
        size = UDim2.fromScale(1, 0.15),
        position = UDim2.fromScale(0, 0.85)
    }, battleChildren)
    children.Body1Bottom = createElement(PaddedContainer, body1BottomProps, body1BottomChildren)

    local isAdminOfViewingClan = self.props.isAdminOfViewingClan

    children.Body2TopLeft = createElement(PaddedContainer, {
        backgroundTransparency = 0,
        paddingLeft = 0.5,
        paddingRight = 0.5,
        paddingTop = 0.5,
        paddingBottom = 0.5,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        position = UDim2.new(0.25, 0, 0.09090909090909091, 0),
        size = UDim2.new(0.375, 0, 0.1, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Left = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            size = if isAdminOfViewingClan then UDim2.fromScale(0.5, 1) else UDim2.fromScale(1, 1),
            paddingRight = if isAdminOfViewingClan then 0.5 else 1
        }, {
            Button = createElement(TextButton, {
                size = UDim2.new(1, 0, 1, 0),
                position = UDim2.new(1, 0, 0, 0),
                anchorPoint = Vector2.new(1, 0),
                text = ("MEMBERS (%d)"):format(#self.props.members),
                backgroundColor = Color3.fromRGB(88, 172, 246),
                disabled = not self.props.showRequests,
                onClick = self.props.onClickToggleRequests
            })
        }),
        Right = isAdminOfViewingClan and createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingLeft = 0.5,
            position = UDim2.new(0.5, 0, 0, 0),
            size = UDim2.new(0.5, 0, 1, 0)
        }, {
            Button = createElement(TextButton, {
                size = UDim2.new(1, 0, 1, 0),
                position = UDim2.new(1, 0, 0, 0),
                anchorPoint = Vector2.new(1, 0),
                text = ("REQUESTS (%d)"):format(#self.props.joinRequests),
                backgroundColor = Color3.fromRGB(88, 172, 246),
                disabled = self.props.showRequests,
                onClick = self.props.onClickToggleRequests
            })
        })
    })
    children.Search = createElement(PaddedContainer, {
        backgroundTransparency = 0,
        paddingLeft = 0.5,
        paddingRight = 0,
        paddingTop = 0.5,
        paddingBottom = 0.5,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        position = UDim2.new(0.625, 0, 0.09090909090909091, 0),
        size = UDim2.new(0.375, 0, 0.1, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Container = createElement(PaddedContainer, {
            backgroundTransparency = 1
        }, {
            UsernameContainer = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.new(1, 1, 1),
                Size = UDim2.new(1, 0, 1, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                Input = createElement("TextBox", {
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Color3.new(1, 0, 1),
                    BorderSizePixel = 0,
                    Size = UDim2.new(0.8, 0, 1, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    PlaceholderText = "Find a member...",
                    TextColor3 = Color3.new(0, 0, 0),
                    Text = "",
                    Font = Enum.Font.Bangers,
                    TextScaled = true,
                    [Roact.Change.Text] = self.playerSearchTextBoxTextChanged
                })
            })
        })
    })
    children.Body2Bottom = createElement(PaddedContainer, {
        backgroundTransparency = 0,
        paddingLeft = 0.5,
        paddingRight = 0,
        paddingTop = 0.5,
        paddingBottom = 0.5,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        position = UDim2.new(0.25, 0, 0.19090909090909092, 0),
        size = UDim2.new(0.75, 0, 0.7181818181818181, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Scrolling = createElement(paddedScrollingGrid, {
            exposePaddedContainerProps = true,
            rowsPerPage = 7.5,
            colsPerRow = 1,
            component = Member,
            items = self.lastMembers,
            itemDefaults = itemDefaults
        })
    })
    children.Footer = createElement(PaddedContainer, {
        backgroundTransparency = 0,
        paddingLeft = 0,
        paddingRight = 0,
        paddingTop = 0.5,
        paddingBottom = 0,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        position = UDim2.new(0, 0, 0.9090909090909091, 0),
        size = UDim2.new(1, 0, 0.09090909090909091, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Left = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1)
        }, {
            UIListLayout = createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                SortOrder = Enum.SortOrder.LayoutOrder
            }),
            SearchContainer = createElement("Frame", {
                BackgroundTransparency = 1,
                LayoutOrder = 10,
                Size = UDim2.new(0.3333333333333333, 0, 1, 0)
            }, {
                Search = createElement(PaddedContainer, {}, {
                    UsernameContainer = createElement("Frame", {
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        Size = UDim2.new(1, 0, 1, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0)
                    }, {
                        UICorner = createElement("UICorner", {
                            CornerRadius = UDim.new(0, 4)
                        }),
                        Input = createElement("TextBox", {
                            BackgroundTransparency = 1,
                            BackgroundColor3 = Color3.new(1, 0, 1),
                            BorderSizePixel = 0,
                            Size = UDim2.new(0.9, 0, 1, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            PlaceholderText = "Search for another player's crew",
                            TextColor3 = Color3.new(0, 0, 0),
                            Text = "",
                            Font = Enum.Font.Bangers,
                            TextScaled = true,
                            [Roact.Ref] = self.crewSearchTextBoxRef,
                            [Roact.Event.FocusLost] = self.crewSearchTextBoxFocusLost,
                            [Roact.Change.Text] = self.crewSearchTextBoxTextChanged
                        })
                    })
                })
            })
        }),
        Right = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1)
        }, {
            UIListLayout = createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                SortOrder = Enum.SortOrder.LayoutOrder
            }),
            CloseContainer = createElement("Frame", {
                BackgroundTransparency = 1,
                LayoutOrder = 10,
                Size = UDim2.new(0.15, 0, 1, 0)
            }, {
                Container = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingLeft = 0.5,
                    paddingRight = 1
                }, {
                    Button = createElement(TextButton, {
                        text = "CLOSE",
                        size = UDim2.new(1, 0, 1, 0),
                        position = UDim2.new(1, 0, 0, 0),
                        anchorPoint = Vector2.new(1, 0),
                        backgroundColor = Color3.fromRGB(233, 76, 64),
                        onClick = self.props.onClickClose
                    })
                })
            }),
            BackContainer = not self.props.isPlayersClan and createElement("Frame", {
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.new(0.15, 0, 1, 0)
            }, {
                Container = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingLeft = 0.5,
                    paddingRight = 0.5
                }, {
                    Button = createElement(TextButton, {
                        text = "BACK",
                        size = UDim2.new(1, 0, 1, 0),
                        position = UDim2.new(1, 0, 0, 0),
                        anchorPoint = Vector2.new(1, 0),
                        backgroundColor = Color3.fromRGB(88, 172, 246),
                        onClick = self.props.onClickViewMe,
                        disabled = self.props.networkMutexLocked
                    })
                })
            })
        })
    })

    return createElement(PaddedContainer, {
        backgroundTransparency = 1,
        backgroundColor = Color3.new(1, 1, 1),
        aspectRatio = self.props.aspectRatio,
        verticalPaddingRatio = self.props.verticalPaddingRatio
    }, children)
end

return Info
