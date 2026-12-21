local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local CharacterAnim = {}

function CharacterAnim.init()
    CharacterAnim._handlePlayer(Players.LocalPlayer)
end

function CharacterAnim._handlePlayer(player)
    if player.Character then
        task.spawn(CharacterAnim._handleCharacter, player.Character)
    end

    player.CharacterAdded:Connect(CharacterAnim._handleCharacter)
end

local Animation

local function getFallbackIdleAnimation()
    if not Animation then
        Animation = Instance.new("Animation")
        Animation.AnimationId = "http://www.roblox.com/asset/?id=507766666"
    end

    return Animation
end

local function getIdleAnimFromCharacter(character)
    local instance = character:FindFirstChild("Animate") or character:WaitForChild("Animate", 5)
    local v1 = instance and (instance:FindFirstChild("idle") or instance:WaitForChild("idle", 2))
    local v2 = v1
        and (v1:FindFirstChild("Animation1") or v1:FindFirstChild("Animation2") or v1:FindFirstChildOfClass("Animation"))

    if v2 and v2:IsA("Animation") then
        return v2
    end

    if not Animation then
        Animation = Instance.new("Animation")
        Animation.AnimationId = "http://www.roblox.com/asset/?id=507766666"
    end

    return Animation
end

function CharacterAnim._handleCharacter(character)
    local Animator = character:WaitForChild("Humanoid"):WaitForChild("Animator")
    local track = Animator:LoadAnimation((getIdleAnimFromCharacter(character)))

    track.Priority = Enum.AnimationPriority.Action
    track:AdjustSpeed(0)
    CharacterAnim._idleTrack = track
    CharacterAnim._skydiveTrack = Animator:LoadAnimation(ReplicatedStorage.Resource.Skydive)

    local track2 = Animator:LoadAnimation(ReplicatedStorage.Resource.RopeGrabAnimation)

    track2.Priority = Enum.AnimationPriority.Action
    track2:AdjustSpeed(0)
    CharacterAnim._ropeGrabTrack = track2

    local track3 = Animator:LoadAnimation(ReplicatedStorage.Resource.CarSitAnimation)

    track3:AdjustSpeed(0)
    CharacterAnim._carSitTrack = track3
end

function CharacterAnim.getIdleTrack()
    return CharacterAnim._idleTrack
end

function CharacterAnim.getSkydiveTrack()
    return CharacterAnim._skydiveTrack
end

function CharacterAnim.getRopeGrabTrack()
    return CharacterAnim._ropeGrabTrack
end

function CharacterAnim.getCarSitTrack()
    return CharacterAnim._carSitTrack
end

return CharacterAnim
