local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DrownUtils = require(ReplicatedStorage.Drown.DrownUtils)
local ProgressBar = require(ReplicatedStorage.Drown.UI.ProgressBar)
local Roact = require(ReplicatedStorage.Roact)
require(ReplicatedStorage.Std.CharacterUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
local PlayerUtils = require(ReplicatedStorage.Std.PlayerUtils)
local createElement = Roact.createElement

local function getComponent()
    local v1 = DrownUtils.getDrownPercent(Players.LocalPlayer) or 0
    local Character = Players.LocalPlayer.Character

    if not Character then
        return createElement("Frame", {
            Active = false,
            Visible = false
        })
    end

    local Head = Character:WaitForChild("Head")
    local element = if v1 > 0 then createElement(ProgressBar, {
        aspectRatio = 0.5,
        text = "",
        barStrokeThickness = 2,
        size = UDim2.fromScale(1, 1),
        position = UDim2.fromScale(0, 0),
        progress = 1 - v1,
        filledColor = Color3.fromHex("5fcbfa"),
        unfilledColor = Color3.new(0, 0, 0)
    }) else nil

    return createElement("BillboardGui", {
        Active = true,
        ResetOnSpawn = true,
        ExtentsOffset = Vector3.new(0, 3, 0),
        AlwaysOnTop = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Adornee = Head,
        Size = UDim2.fromScale(5.25, 0.4)
    }, {
        ProgressBar = element
    })
end

local DrownGui = Roact.mount(getComponent(), Players.LocalPlayer.PlayerGui, "DrownGui")

local function updateUI()
    Roact.update(DrownGui, getComponent())
end

DrownUtils.getDrownPercentChangedSignal(Players.LocalPlayer):Connect(updateUI)
Players.LocalPlayer.CharacterAdded:Connect(updateUI)
Roact.update(DrownGui, getComponent())

local function playerAdded(player)
    local playerMaid = PlayerUtils.getPlayerMaid(player)

    local function cleanUp()
        playerMaid.drowningParticlesMaid = nil
    end

    local function updateBubbles()
        if not DrownUtils.getIsPlayerDrowning(player) then
            playerMaid.drowningParticlesMaid = nil

            return
        end

        local Character = player.Character

        if not Character then
            playerMaid.drowningParticlesMaid = nil

            return
        end

        local Head = Character:FindFirstChild("Head")

        if not Head then
            playerMaid.drowningParticlesMaid = nil

            return
        end

        if playerMaid.drowningParticlesMaid then
            return
        end

        playerMaid.drowningParticlesMaid = Maid.new()

        local clone = ReplicatedStorage.Drown.Res.AirBubbles:Clone()

        clone.Rate = 100
        playerMaid.drowningParticlesMaid:GiveTask(clone)
        clone.Parent = Head
    end

    playerMaid:GiveTask(DrownUtils.getDrownPercentChangedSignal(player):Connect(updateBubbles))
    playerMaid:GiveTask(Interval.every(1):Connect(updateBubbles))
end

for _, player in Players:GetPlayers() do
    playerAdded(player)
end

Players.PlayerAdded:Connect(playerAdded)
