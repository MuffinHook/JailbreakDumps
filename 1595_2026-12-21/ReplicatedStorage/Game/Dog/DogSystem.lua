local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = game:GetService("Players").LocalPlayer
require(ReplicatedStorage.App.RunUtils)
local DogBinder
local DogSystem = {}

function DogSystem.init()
    local DogConsts = require(script.Parent.DogConsts)
    local mapAnimInst = {}

    for key, value in pairs(DogConsts.ANIM_ID) do
        mapAnimInst[key] = {}

        for v1, assetId in pairs(value) do
            local Animation = Instance.new("Animation")

            Animation.AnimationId = ("rbxassetid://%d"):format(assetId)
            mapAnimInst[key][v1] = Animation
        end
    end

    DogSystem._mapAnimInst = mapAnimInst
    DogBinder = require(script.Parent.DogBinder)
    DogBinder:Start()

    local function setupCharacter(character)
        DogSystem._petTrack = character:WaitForChild("Humanoid"):LoadAnimation(ReplicatedStorage.Resource.Dog.Anim.Pet)
    end

    LocalPlayer.CharacterAdded:Connect(setupCharacter)

    if LocalPlayer.Character then
        DogSystem._petTrack = LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(ReplicatedStorage.Resource.Dog.Anim.Pet)
    end
end

function DogSystem.getAnimInsts(p1)
    return DogSystem._mapAnimInst[p1]
end

function DogSystem.getAll()
    return DogBinder:GetAll()
end

function DogSystem.getPetTrack()
    return DogSystem._petTrack
end

return DogSystem
