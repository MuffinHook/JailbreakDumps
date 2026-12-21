local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Character = {}

Character.__index = Character

function Character.new(p1, manifest)
    local baseObject = BaseObject.new(p1)

    baseObject.manifest = manifest

    return baseObject
end

return ManifestBinder.new("Character", {
    HumanoidRootPart = "HumanoidRootPart",
    Head = "Head",
    UpperTorso = "UpperTorso",
    LowerTorso = "LowerTorso",
    Neck = "Head/Neck",
    Waist = "UpperTorso/Waist",
    Root = "LowerTorso/Root",
    RightUpperArm = "RightUpperArm",
    RightShoulder = "RightUpperArm/RightShoulder",
    RightLowerArm = "RightLowerArm",
    RightElbow = "RightLowerArm/RightElbow",
    RightHand = "RightHand",
    RightWrist = "RightHand/RightWrist",
    LeftUpperArm = "LeftUpperArm",
    LeftShoulder = "LeftUpperArm/LeftShoulder",
    LeftLowerArm = "LeftLowerArm",
    LeftElbow = "LeftLowerArm/LeftElbow",
    LeftHand = "LeftHand",
    LeftWrist = "LeftHand/LeftWrist"
}, Character)
