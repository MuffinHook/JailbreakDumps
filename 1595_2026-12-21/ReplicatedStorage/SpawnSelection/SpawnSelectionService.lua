local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpawnSelectionConsts = require(script.Parent.SpawnSelectionConsts)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local Settings = require(ReplicatedStorage.Resource.Settings)
local store = require(ReplicatedStorage.App.store)
local ClanUtils = require(ReplicatedStorage.Clan.ClanUtils)
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
local PrivateServerUtils = require(ReplicatedStorage.PrivateServer.PrivateServerUtils)
local Roact = require(ReplicatedStorage.Roact)
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
local SpawnSelectionService = {}

SpawnSelectionService._updateRemote = nil
SpawnSelectionService._maid = Maid.new()

function SpawnSelectionService.init()
    waitForChild(ReplicatedStorage, "SpawnSelectionUpdateSpawnData"):andThen(function(updateRemote)
        SpawnSelectionService._updateRemote = updateRemote
        updateRemote.OnClientEvent:Connect(SpawnSelectionService._receiveSpawns)
    end)
    waitForChild(ReplicatedStorage, "SpawnSelectionOffer"):andThen(function(offerRemote)
        SpawnSelectionService._offerRemote = offerRemote
        offerRemote.OnClientEvent:Connect(function()
            store:dispatch({
                type = "setSpawnSelectionOfferVisible",
                visible = true
            })
        end)
    end)
    store.changed:connect(function(newState, oldState)
        if newState.minimapSpawns ~= oldState.minimapSpawns then
            SpawnSelectionService._maid.receiveSpawnsMaid = nil
        end
    end)
end

function SpawnSelectionService.requestShowSpawns()
    SpawnSelectionService._updateRemote:FireServer()
end

function SpawnSelectionService.attemptSelect(p1)
    ReplicatedStorage:FindFirstChild("SpawnSelectionSelect"):FireServer(p1)
end

function SpawnSelectionService._receiveSpawns(p2)
    local maid = Maid.new()

    SpawnSelectionService._maid.receiveSpawnsMaid = maid

    local spawns = {}
    local currentClanId = ClanUtils.getCurrentClanId(Players.LocalPlayer)

    for _, value in p2 do
        local spawn = {}

        spawn.name = assert(value.name, "missing spawnData.name")
        spawn.useParachute = value.useParachute
        spawn.locked = value.locked
        spawn.position = assert(value.position, "missing spawnData.position")

        if PrivateServerUtils.getIsBattleServer() then
            local numEnemies, updateNumEnemies = Roact.createBinding(0)

            spawn.numEnemies = numEnemies
            maid:GiveTask(Interval.every(0.1):Connect(function()
                local n1 = 0

                for _, player in Players:GetPlayers() do
                    if ClanUtils.getCurrentClanId(player) ~= currentClanId then
                        local Character = player.Character

                        if Character then
                            local position = CharacterUtil.getPositionFromCharacter(Character)

                            if position
                                and not ((position - spawn.position).Magnitude > SpawnSelectionConsts.ENEMY_CHECK_RADIUS) then
                                n1 += 1
                            end
                        end
                    end
                end

                updateNumEnemies(n1)
            end))
        end

        if value.exclusiveTeamId then
            spawn.backgroundColor = Settings.TeamColor[value.exclusiveTeamId]
        else
            spawn.backgroundColor = Color3.new(1, 1, 1)
        end

        table.insert(spawns, spawn)
    end

    store:dispatch({
        type = "minimapSetSpawns",
        spawns = spawns
    })
    store:dispatch({
        type = "setSpawnSelectionReceivedAt",
        receivedAt = workspace:GetServerTimeNow()
    })
end

return SpawnSelectionService
