local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local CinematicCamera = require(ReplicatedStorage.Module.CinematicCamera)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local LocalPlayer = Players.LocalPlayer
local CinematicCamera2 = CinematicCamera.MakeCinematicCamera()
local CurrentCamera = workspace.CurrentCamera
local character
local maid = Maid.new()

local function heartbeat(p1, p2)
    CinematicCamera2.TargetFocus = p2.Position
    CinematicCamera2.TargetPosition = p2.Position + p2.CFrame.LookVector * -10 + Vector3.new(0, 5, 0)
    CinematicCamera.StepCinematicCamera(p1, CinematicCamera2, 4, 3)
end

local function characterDied(character2)
    task.wait(1)

    if character2.Parent == nil or character2 ~= character then
        return
    end

    local KilledByHumanoid = character2:FindFirstChild("KilledByHumanoid")
    local v1 = KilledByHumanoid and KilledByHumanoid.Value
    local v2 = v1 and v1.RootPart

    if v2 then
        CinematicCamera2.Position = CurrentCamera.CFrame.Position
        CinematicCamera2.LookVector = CurrentCamera.CFrame.LookVector

        if CurrentCamera.CameraType ~= Enum.CameraType.Scriptable then
            CurrentCamera.CameraType = Enum.CameraType.Scriptable
        end

        maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
            CinematicCamera2.TargetFocus = v2.Position
            CinematicCamera2.TargetPosition = v2.Position + v2.CFrame.LookVector * -10 + Vector3.new(0, 5, 0)
            CinematicCamera.StepCinematicCamera(dt, CinematicCamera2, 4, 3)
        end))
        maid:GiveTask(function()
            if CurrentCamera.CameraType ~= Enum.CameraType.Custom then
                CurrentCamera.CameraType = Enum.CameraType.Custom
                CurrentCamera.CameraSubject = CharacterUtils.getHumanoid(LocalPlayer.Character)
            end
        end)
    end
end

GameUtil.removeDeathGui:Connect(function()
    maid:Destroy()
end)

local function characterAdded(character2)
    character = character2
    maid:Destroy()

    local Humanoid = character2:WaitForChild("Humanoid")
    local connection

    connection = Humanoid.Died:Connect(function()
        connection:Disconnect()
        characterDied(character2)
    end)
end

LocalPlayer.CharacterAdded:Connect(characterAdded)

if LocalPlayer.Character then
    task.spawn(characterAdded, LocalPlayer.Character)
end
