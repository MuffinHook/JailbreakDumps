local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HumanoidUnloadConsts = require(ReplicatedStorage.HumanoidUnload.HumanoidUnloadConsts)
local Signal = require(ReplicatedStorage.Std.Signal)
local Spring = require(ReplicatedStorage.Std.Spring)
local CharacterUtil = {}

CharacterUtil.OnJump = nil
CharacterUtil.IsCrawling = false
CharacterUtil.IsCrawlingChanged = Signal.new()
CharacterUtil.OnLocalPunched = Signal.new()
CharacterUtil.WalkSpeedSpring = Spring.new(1, 0, 0.8, 10)
CharacterUtil.IsJuiced = false
CharacterUtil.LockMovement = false

function CharacterUtil.setHumanoidEnabled(p1, enabled)
    for _, enumItem in ipairs(Enum.HumanoidStateType:GetEnumItems()) do
        if enumItem ~= Enum.HumanoidStateType.Dead
            and enumItem ~= Enum.HumanoidStateType.None
            and enumItem ~= Enum.HumanoidStateType.Jumping
            and enumItem ~= Enum.HumanoidStateType.FallingDown then
            p1:SetStateEnabled(enumItem, enabled)
        end
    end
end

function CharacterUtil.stopAnims(character)
    local Animator = character:FindFirstChildOfClass("Animator")

    for _, playingAnimationTrack in ipairs(Animator:GetPlayingAnimationTracks()) do
        playingAnimationTrack:Stop(0)
    end
end

function CharacterUtil.getPositionFromCharacter(character)
    local Humanoid = character:FindFirstChild("Humanoid")

    if not Humanoid then
        return nil
    end

    local serverPositionObj = Humanoid:FindFirstChild(HumanoidUnloadConsts.SERVER_POSITION_OBJ_NAME)

    return if serverPositionObj then serverPositionObj.Value else nil
end

function CharacterUtil.getAllCharacterPositions()
    local allCharacterPositions = {}

    for _, player in Players:GetPlayers() do
        local Character = player.Character

        if Character then
            local position = CharacterUtil.getPositionFromCharacter(Character)

            if position then
                allCharacterPositions[Character] = position
            end
        end
    end

    return allCharacterPositions
end

return CharacterUtil
