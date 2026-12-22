local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Roact = require(ReplicatedStorage.Roact)
local PlayerUtils = require(ReplicatedStorage.Std.PlayerUtils)
local Promise = require(ReplicatedStorage.Std.Promise)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local ClanConsts = require(ReplicatedStorage.Clan.ClanConsts)
local ClanMatchmakingUtils = require(ReplicatedStorage.ClanMatchmaking.ClanMatchmakingUtils)
local PersistentCrewApp = require(ReplicatedStorage.PersistentCrew.UI.PersistentCrewApp)
local PersistentCrewBattleConsts = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)
local persistentCrewStore = require(ReplicatedStorage.PersistentCrew.persistentCrewStore)
local ClanUtils = require(ReplicatedStorage.Clan.ClanUtils)
local PersistentCrewConsts = require(ReplicatedStorage.PersistentCrew.PersistentCrewConsts)
local ClanMatchmakingConsts = require(ReplicatedStorage.ClanMatchmaking.ClanMatchmakingConsts)
local PersistentCrewUtils = require(ReplicatedStorage.PersistentCrew.PersistentCrewUtils)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local Confirmation = require(ReplicatedStorage.Module.Confirmation)
require(ReplicatedStorage.Std.Debug.table2Lua)
local String = require(ReplicatedStorage.Std.String)

local function playDrums()
    if Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617487453, {
            Volume = 0.5
        })
    end
end

local function playClick()
    if Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
            Volume = 0.2
        })
    end
end

local PersistentCrewService = {}

PersistentCrewService.maid = Maid.new()

function PersistentCrewService.init()
    local function optimisticallyLockNetworkMutex()
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = true
        })
    end

    local function attemptLeave()
        local v2 = ("%d days"):format(ClanConsts.CLAN_JOIN_COOLDOWN_DURATION / 86400)
        local confirmation = Confirmation.new("Are you sure you want to leave? If you joined for less than " .. v2 .. ", you'll have to wait to join another crew.")

        confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
            persistentCrewStore:dispatch({
                type = "setNetworkMutexLocked",
                value = true
            })
            ReplicatedStorage:FindFirstChild(ClanConsts.LEAVE_CLAN_REMOTE_NAME):FireServer()
        end))

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function attemptCreate(p1, p2)
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = true
        })
        ReplicatedStorage:FindFirstChild(ClanConsts.CREATE_CLAN_REMOTE_NAME):FireServer(p1, p2)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function attemptRequestJoinUserId(p3)
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = true
        })
        ReplicatedStorage:FindFirstChild(ClanConsts.REQUEST_JOIN_CLAN_REMOTE_NAME):FireServer(p3)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function attemptBattleClanId(p4, p5)
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = true
        })
        ReplicatedStorage:FindFirstChild(PersistentCrewBattleConsts.CUSTOM_BATTLE_INVITE_REMOTE_NAME):FireServer(p4, p5)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function attemptViewUserIdClan(p6)
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = true
        })
        ReplicatedStorage:FindFirstChild(PersistentCrewConsts.VIEW_CLAN_REMOTE_NAME):FireServer(p6)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function onAcceptBattleInvite(p7)
        local obj = p7.obj

        ReplicatedStorage:FindFirstChild(PersistentCrewBattleConsts.RESPONSE_REMOTE_NAME):FireServer(obj.Name, true)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function onDeclineBattleInvite(p8)
        local obj = p8.obj

        ReplicatedStorage:FindFirstChild(PersistentCrewBattleConsts.RESPONSE_REMOTE_NAME):FireServer(obj.Name, false)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function onUnAcceptBattleInvite()
        ReplicatedStorage:FindFirstChild(PersistentCrewBattleConsts.UNACCEPT_BATTLE_INVITE_REMOTE_NAME):FireServer()

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function attemptKick(p9)
        local v3, v4 = PlayerUtils.promiseNameFromUserId(p9):await()

        if not v3 then
            return
        end

        local confirmation = Confirmation.new("Are you sure you want to kick " .. v4 .. "?")

        confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
            persistentCrewStore:dispatch({
                type = "setNetworkMutexLocked",
                value = true
            })
            ReplicatedStorage:FindFirstChild(ClanConsts.REMOVE_PLAYER_FROM_CLAN_REMOTE_NAME):FireServer(p9)
        end))

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function attemptAdmin(p10)
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = true
        })
        ReplicatedStorage:FindFirstChild(ClanConsts.ADD_PLAYER_AS_ADMIN_REMOTE_NAME):FireServer(p10)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function attemptRenameCrew(p11)
        local confirmation = Confirmation.new("Are you sure you want to rename your crew? This will cost " .. "$" .. String.comma((tostring(ClanConsts.CLAN_RENAME_COST))))

        confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
            persistentCrewStore:dispatch({
                type = "setNetworkMutexLocked",
                value = true
            })
            ReplicatedStorage:FindFirstChild(ClanConsts.RENAME_CLAN_REMOTE_NAME):FireServer(p11)
        end))

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function attemptUnAdmin(p12)
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = true
        })
        ReplicatedStorage:FindFirstChild(ClanConsts.REMOVE_PLAYER_ADMIN_REMOTE_NAME):FireServer(p12)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function onClickJoinRequestAccept(p13)
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = true
        })
        ReplicatedStorage:FindFirstChild(ClanConsts.ACCEPT_JOIN_REQUEST_REMOTE_NAME):FireServer(p13)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function onClickJoinRequestDeny(p14)
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = true
        })
        ReplicatedStorage:FindFirstChild(ClanConsts.DENY_JOIN_REQUEST_REMOTE_NAME):FireServer(p14)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function onClickReadyUp()
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = true
        })
        ReplicatedStorage:FindFirstChild(ClanMatchmakingConsts.READY_UP_REMOTE_NAME):FireServer()

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function onClickUnreadyUp()
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = true
        })
        ReplicatedStorage:FindFirstChild(ClanMatchmakingConsts.UNREADY_UP_REMOTE_NAME):FireServer()

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617491114, {
                Volume = 0.2
            })
        end
    end

    local function attemptReportCrew(p15, p16)
        assert(typeof(p15) == "string", "invalid report option")
        ReplicatedStorage:FindFirstChild(PersistentCrewBattleConsts.REPORT_CLAN_REMOTE_NAME):FireServer(p15, p16)
    end

    local n1 = 0

    local function onCountdownFinished()
        if n1 < 1 and Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617487453, {
                Volume = 0.5
            })
        end

        n1 += 1
    end

    local PersistentCrewUI = Roact.mount(
        createElement("ScreenGui", {
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 0,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        }, {
            Roact.createElement(RoactRodux.StoreProvider, {
                store = persistentCrewStore
            }, {
                createElement(PersistentCrewApp, {
                    attemptLeave = attemptLeave,
                    attemptCreate = attemptCreate,
                    attemptRequestJoinUserId = attemptRequestJoinUserId,
                    attemptBattleClanId = attemptBattleClanId,
                    attemptViewUserIdClan = attemptViewUserIdClan,
                    onAcceptBattleInvite = onAcceptBattleInvite,
                    onDeclineBattleInvite = onDeclineBattleInvite,
                    onCountdownFinished = onCountdownFinished,
                    attemptKick = attemptKick,
                    attemptAdmin = attemptAdmin,
                    attemptUnAdmin = attemptUnAdmin,
                    attemptRenameCrew = attemptRenameCrew,
                    onClickJoinRequestAccept = onClickJoinRequestAccept,
                    onClickJoinRequestDeny = onClickJoinRequestDeny,
                    onClickReadyUp = onClickReadyUp,
                    onClickUnreadyUp = onClickUnreadyUp,
                    onUnAcceptBattleInvite = onUnAcceptBattleInvite,
                    optimisticallyLockNetworkMutex = optimisticallyLockNetworkMutex,
                    attemptReportCrew = attemptReportCrew
                })
            })
        }),
        Players.LocalPlayer.PlayerGui,
        "PersistentCrewUI"
    )

    PersistentCrewService.maid:GiveTask(function()
        Roact.unmount(PersistentCrewUI)
    end)
    RxInstanceUtils.observeAttribute(Players.LocalPlayer, ClanConsts.NETWORK_MUTEX_LOCKED_ATTR_NAME, function(value)
        persistentCrewStore:dispatch({
            type = "setNetworkMutexLocked",
            value = value
        })
    end)

    local v1

    persistentCrewStore.changed:connect(function(newState, oldState)
        if newState.networkMutexLocked ~= oldState.networkMutexLocked then
            if v1 then
                task.cancel(v1)
                v1 = nil
            end

            if newState.networkMutexLocked then
                v1 = task.delay(0.75, function()
                    if not Players.LocalPlayer:GetAttribute(ClanConsts.NETWORK_MUTEX_LOCKED_ATTR_NAME) then
                        persistentCrewStore:dispatch({
                            type = "setNetworkMutexLocked",
                            value = false
                        })
                    end
                end)
            end
        end

        if newState.groupVisible ~= oldState.groupVisible then
            ReplicatedStorage:FindFirstChild(PersistentCrewConsts.INFORM_UI_IS_OPEN_REMOTE_NAME):FireServer(newState.groupVisible)
        end
    end)
    RxInstanceUtils.waitForChild(ReplicatedStorage, PersistentCrewConsts.UPDATE_PERSISTENT_CREW_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(value)
            if not value then
                return
            end

            persistentCrewStore:dispatch({
                type = "setViewingClanInfo",
                value = value
            })

            if value.IsPlayersClan then
                persistentCrewStore:dispatch({
                    type = "setCurrentClanInfo",
                    value = value
                })
            end

            local AdminIdMap = value.AdminIdMap
            local v5 = AdminIdMap[tostring(Players.LocalPlayer.UserId)] == true
            local MemberBattleInfoMap = value.MemberBattleInfoMap or {}
            local t1 = {}
            local t2 = {}

            for key, _ in value.Members do
                local memberBattleInfo = MemberBattleInfoMap[key] or {}
                local BattlesWon = memberBattleInfo.BattlesWon or 0
                local BattlesPlayed = memberBattleInfo.BattlesPlayed or 0
                local num = tonumber(key)

                table.insert(
                    t2,
                    PlayerUtils.promiseNameFromUserId(num):andThen(function(displayName)
                        table.insert(t1, {
                            id = num,
                            userId = num,
                            displayName = displayName,
                            isAdmin = AdminIdMap[key],
                            showKick = v5,
                            showAdmin = v5 and not (AdminIdMap[key] == true),
                            showUnAdmin = v5 and AdminIdMap[key] == true,
                            battlesPlayed = BattlesPlayed,
                            battlesWon = BattlesWon
                        })
                    end)
                )
            end

            Promise.all(t2):andThen(function()
                persistentCrewStore:dispatch({
                    type = "setMembers",
                    value = t1
                })
            end)

            local t3 = {}

            if v5 then
                local t4 = {}

                for key2 in value.JoinRequests do
                    local num2 = tonumber(key2)

                    table.insert(
                        t4,
                        PlayerUtils.promiseNameFromUserId(num2):andThen(function(displayName)
                            table.insert(t3, {
                                id = num2,
                                userId = num2,
                                displayName = displayName,
                                showRequestAccept = v5,
                                showRequestDeny = v5
                            })
                        end):catch(function(_)
                            table.insert(t3, {
                                id = num2,
                                userId = num2,
                                displayName = "[#" .. num2 .. "]",
                                showRequestAccept = v5,
                                showRequestDeny = v5
                            })
                        end)
                    )
                end

                Promise.allSettled(t4):andThen(function()
                    persistentCrewStore:dispatch({
                        type = "setJoinRequests",
                        value = t3
                    })
                end)
            else
                persistentCrewStore:dispatch({
                    type = "setJoinRequests",
                    value = t3
                })
            end
        end)
    end)

    local function invalidateOnline()
        persistentCrewStore:dispatch({
            type = "setMembersOnlineMap",
            value = nil
        })
    end

    local maid = Maid.new()

    local function updateViewingInfo()
        maid:DoCleaning()
        persistentCrewStore:dispatch({
            type = "setMembersOnlineMap",
            value = nil
        })

        local playerViewingClanId = PersistentCrewUtils.getPlayerViewingClanId(Players.LocalPlayer)

        if not playerViewingClanId then
            persistentCrewStore:dispatch({
                type = "setViewingClanInfo",
                value = nil
            })
        end

        if playerViewingClanId then
            maid:GivePromise(waitForChild(ReplicatedStorage, ClanConsts.MEMBERS_ONLINE_OBJECT_NAME, 5):andThen(function(p18)
                return waitForChild(p18, playerViewingClanId, 5)
            end):andThen(function()
                local function updateOnline()
                    persistentCrewStore:dispatch({
                        type = "setMembersOnlineMap",
                        value = ClanUtils.getMembersOnline(playerViewingClanId)
                    })
                end

                persistentCrewStore:dispatch({
                    type = "setMembersOnlineMap",
                    value = ClanUtils.getMembersOnline(playerViewingClanId)
                })
                maid:GiveTask(ClanUtils.getMembersOnlineChangedSignal(playerViewingClanId):Connect(updateOnline))
            end))
        end
    end

    PersistentCrewUtils.getPlayerViewingClanIdChangedSignal(Players.LocalPlayer):Connect(updateViewingInfo)
    updateViewingInfo()

    local maid2 = Maid.new()

    local function updateCurrentInfo()
        local currentClanId = ClanUtils.getCurrentClanId(Players.LocalPlayer)

        if not currentClanId then
            persistentCrewStore:dispatch({
                type = "setCurrentClanInfo",
                value = nil
            })
        end

        local observingClan

        if currentClanId then
            local function dispatchReadyUpChanges()
                persistentCrewStore:dispatch({
                    type = "setIsReadiedUp",
                    value = ClanMatchmakingUtils.getIsClanReadiedUp(currentClanId)
                })
            end

            local function callbackWrapper(_, maid)
                persistentCrewStore:dispatch({
                    type = "setIsReadiedUp",
                    value = ClanMatchmakingUtils.getIsClanReadiedUp(currentClanId)
                })
                maid:GiveTask(dispatchReadyUpChanges)
            end

            observingClan = ClanMatchmakingUtils.observeIsClanReadiedUp(currentClanId, callbackWrapper)
            persistentCrewStore:dispatch({
                type = "setIsReadiedUp",
                value = ClanMatchmakingUtils.getIsClanReadiedUp(currentClanId)
            })
        end

        maid2.observingClan = observingClan
    end

    ClanUtils.getCurrentClanIdChangedSignal(Players.LocalPlayer):Connect(updateCurrentInfo)
    updateCurrentInfo()
end

return PersistentCrewService
