local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local PrivateServerUtils = require(ReplicatedStorage.PrivateServer.PrivateServerUtils)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local LevelUISystem = require(ReplicatedStorage.Game.Level2.LevelUISystem)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local GameModeCrewApp = require(ReplicatedStorage.PersistentCrew.UI.GameModeCrewApp)
local PersistentCrewBattleConsts = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)
local PersistentCrewBattleUtils = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleUtils)
local persistentCrewStore = require(ReplicatedStorage.PersistentCrew.persistentCrewStore)
local persistentCrewBattleStore = require(ReplicatedStorage.PersistentCrewBattle.persistentCrewBattleStore)
require(ReplicatedStorage.Std.Debug.table2Lua)

local function playHover()
    if Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617498616, {
            Volume = 0.5
        })
    end
end

local function playLost()
    if Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617493597, {
            Volume = 0.7
        })
    end
end

local function playWon()
    if Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617488605, {
            Volume = 1
        })
    end
end

local function playDrums()
    if Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617487453, {
            Volume = 0.5
        })
    end
end

local PersistentCrewBattleService = {}

function PersistentCrewBattleService.init()
    local v1 = false

    PrivateServerUtils.promiseGetIsBattleServer():timeout(10):andThen(function(p1)
        if p1 then
            v1 = true
            PersistentCrewBattleService.initBattleServer()
        end
    end)
end

local n1 = 0

function PersistentCrewBattleService.initBattleServer()
    LevelUISystem.hideTopbar()

    Roact.mount(
        createElement("ScreenGui", {
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = -5,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            ScreenInsets = Enum.ScreenInsets.None
        }, {
            Roact.createElement(RoactRodux.StoreProvider, {
                store = persistentCrewStore
            }, {
                createElement(GameModeCrewApp, {
                    onCountdownFinished = function()
                        if n1 < 1 and Players.LocalPlayer.PlayerGui then
                            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617487453, {
                                Volume = 0.5
                            })
                        end

                        n1 += 1
                    end
                })
            })
        }),
        Players.LocalPlayer.PlayerGui,
        "PersistentCrewUI"
    )

    persistentCrewStore:dispatch({
        type = "setIsBattleServer",
        value = true
    })
    waitForChild(ReplicatedStorage, PersistentCrewBattleConsts.ALL_CREW_BATTLE_DATA_OBJ_NAME):andThen(function(p2)
        RxInstanceUtils.observeChildren(p2, function(instance, maid)
            local function handleChange()
                local crewStartTime = PersistentCrewBattleUtils.getCrewStartTime(instance)
                local crewPenaltyDuration = PersistentCrewBattleUtils.getCrewPenaltyDuration(instance)

                if crewStartTime and crewPenaltyDuration then
                    persistentCrewStore:dispatch({
                        type = "setStartedAt",
                        clanId = instance.Name,
                        value = crewStartTime - crewPenaltyDuration
                    })
                end

                local crewTimeTook = PersistentCrewBattleUtils.getCrewTimeTook(instance)

                if crewTimeTook then
                    persistentCrewStore:dispatch({
                        type = "setTimeTook",
                        clanId = instance.Name,
                        value = crewTimeTook
                    })
                end
            end

            handleChange()
            maid:GiveTask(instance:GetAttributeChangedSignal(PersistentCrewBattleConsts.ROUND_START_ATTR_NAME):Connect(handleChange))
            maid:GiveTask(instance:GetAttributeChangedSignal(PersistentCrewBattleConsts.ROUND_PENALTY_DURATION_ATTR_NAME):Connect(handleChange))
            maid:GiveTask(instance:GetAttributeChangedSignal(PersistentCrewBattleConsts.ROUND_TIME_TOOK_ATTR_NAME):Connect(handleChange))

            local function handleClanName()
                local clanName = instance:GetAttribute(PersistentCrewBattleConsts.CLAN_NAME_ATTR_NAME)

                persistentCrewStore:dispatch({
                    type = "setClanName",
                    clanId = instance.Name,
                    value = clanName
                })
            end

            local clanName = instance:GetAttribute(PersistentCrewBattleConsts.CLAN_NAME_ATTR_NAME)

            persistentCrewStore:dispatch({
                type = "setClanName",
                clanId = instance.Name,
                value = clanName
            })
            maid:GiveTask(instance:GetAttributeChangedSignal(PersistentCrewBattleConsts.CLAN_NAME_ATTR_NAME):Connect(handleClanName))
        end)

        local function updateAttackingClanId()
            persistentCrewStore:dispatch({
                type = "setAttackingClanId",
                value = PersistentCrewBattleUtils.getAttackingClanId()
            })
        end

        persistentCrewStore:dispatch({
            type = "setAttackingClanId",
            value = PersistentCrewBattleUtils.getAttackingClanId()
        })
        PersistentCrewBattleUtils.getAttackingClanIdChangedSignal():Connect(updateAttackingClanId)
    end)
    waitForChild(ReplicatedStorage, PersistentCrewBattleConsts.ROBBERIES_COMPLETED_REMOTE_NAME):andThen(function(remote)
        local function receiveRobberiesCompleted(value)
            persistentCrewStore:dispatch({
                type = "setRobberiesCompleted",
                value = value
            })
        end

        remote.OnClientEvent:Connect(receiveRobberiesCompleted)
    end)
    waitForChild(ReplicatedStorage, PersistentCrewBattleConsts.ANNOUNCE_PENALTY_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(p3, p4)
            persistentCrewStore:dispatch({
                type = "setPenaltyText",
                value = ("%s +%ss"):format(p4, p3)
            })
        end)
    end)
    waitForChild(ReplicatedStorage, PersistentCrewBattleConsts.ANNOUNCE_WIN_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(p5)
            if p5 then
                if Players.LocalPlayer.PlayerGui then
                    Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617488605, {
                        Volume = 1
                    })
                end
            elseif Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617493597, {
                    Volume = 0.7
                })
            end
        end)
    end)

    local v2

    persistentCrewStore.changed:connect(function(newState, oldState)
        if newState.penalty ~= oldState.penalty then
            if v2 then
                task.cancel(v2)
                v2 = nil
            end

            if newState.penalty then
                v2 = task.delay(5, function()
                    persistentCrewStore:dispatch({
                        type = "setPenaltyText",
                        value = nil
                    })
                end)
            end
        end
    end)
end

function PersistentCrewBattleService.initNonBattleServer()
    persistentCrewStore:dispatch({
        type = "setIsBattleServer",
        value = false
    })
    waitForChild(Players.LocalPlayer, PersistentCrewBattleConsts.INVITES_FOLDER_NAME):andThen(function(parent)
        local function updateInitiations()
            local list = {}

            for _, child in parent:GetChildren() do
                table.insert(list, {
                    clanName = child:GetAttribute(PersistentCrewBattleConsts.INVITE_OPPOSING_CLAN_NAME_ATTR_NAME),
                    battleNumPlayersPerTeam = child:GetAttribute(PersistentCrewBattleConsts.INVITE_NUM_PLAYERS_PER_TEAM_ATTR_NAME),
                    clanRating = child:GetAttribute(PersistentCrewBattleConsts.INVITE_CLAN_DISPLAY_RATING_ATTR_NAME),
                    ranked = child:GetAttribute(PersistentCrewBattleConsts.INVITE_RANKED_ATTR_NAME),
                    opposingClanOwnerName = child:GetAttribute(PersistentCrewBattleConsts.INVITE_OPPOSING_CLAN_OWNER_NAME_ATTR_NAME),
                    obj = child
                })
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 9781039157, {
                    Volume = 0.2
                })
            end

            persistentCrewStore:dispatch({
                type = "battleInvitesSet",
                list = list
            })
        end

        updateInitiations()
        parent.ChildAdded:Connect(updateInitiations)
        parent.ChildRemoved:Connect(updateInitiations)
    end)
    waitForChild(ReplicatedStorage, PersistentCrewBattleConsts.LEADERBOARD_INFO_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(value)
            persistentCrewBattleStore:dispatch({
                type = "setCrewLeaderboard",
                value = value
            })
        end)
    end)
    waitForChild(ReplicatedStorage, PersistentCrewBattleConsts.CREWS_IN_SERVER_DISPLAY_INFO_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function(value)
            persistentCrewBattleStore:dispatch({
                type = "setCrewsInServerDisplayInfo",
                value = value
            })
        end)
    end)
    waitForChild(ReplicatedStorage, PersistentCrewBattleConsts.UPDATE_BATTLE_RESPONSES_REMOTE_NAME):andThen(function(remote)
        local n2 = 0

        remote.OnClientEvent:Connect(function(battleUniqueId: string, value)
            local battleResponseData = persistentCrewStore:getState().battleResponseData

            if value == nil and battleResponseData ~= nil and battleUniqueId ~= battleResponseData.BattleUniqueId then
                return
            end

            if value then
                local v3 = (if value.OurClanAccepted then #value.OurClanAccepted else 0) + (if value.TheirClanAccepted then #value.TheirClanAccepted else 0)

                if n2 < v3 and Players.LocalPlayer.PlayerGui then
                    Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 12617498616, {
                        Volume = 0.5
                    })
                end

                n2 = v3
            end

            persistentCrewStore:dispatch({
                type = "setBattleResponseData",
                value = value
            })
        end)
    end)
end

return PersistentCrewBattleService
