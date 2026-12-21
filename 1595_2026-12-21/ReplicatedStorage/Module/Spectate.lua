local CurrentCamera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CinematicCamera = require(ReplicatedStorage.Module.CinematicCamera)
require(ReplicatedStorage.Std.Signal)
local Maid = require(ReplicatedStorage.Std.Maid)
local SpectateGui = ReplicatedStorage.Resource.SpectateGui

local function GetHumanoid(player)
    assert(player)

    local Character = player.Character

    if Character then
        local Humanoid = Character:FindFirstChild("Humanoid")

        if Humanoid then
            return Humanoid
        end
    end

    return nil
end

local function GetRootPart(player)
    assert(player)
    assert(player)

    local Character = player.Character
    local Humanoid = Character and Character:FindFirstChild("Humanoid") or nil

    if Humanoid then
        local RootPart = Humanoid.RootPart

        if RootPart then
            return RootPart
        end
    end
end

local function SetCenterText(text)
    SpectateGui.Spectate.Center.TextLabel.Text = text
end

local CinematicCamera2 = CinematicCamera.MakeCinematicCamera()
local Spectate = {}

Spectate.IsOpen = false
Spectate.NameList = nil
Spectate.SpectatingName = nil
Spectate.Viewing = false
Spectate.Maid = nil
Spectate.Signal = {}

local function GetIndexFromName()
    if Spectate.SpectatingName == nil or Spectate.NameList == nil then
        return nil
    end

    for i = 1, #Spectate.NameList do
        if Spectate.NameList[i] == Spectate.SpectatingName then
            return i
        end
    end
end

local function CycleRight()
    local v1

    if Spectate.SpectatingName ~= nil and Spectate.NameList ~= nil then
        for i = 1, #Spectate.NameList do
            if Spectate.NameList[i] == Spectate.SpectatingName then
                v1 = i
                break
            end
        end
    end

    assert(v1)

    if v1 == #Spectate.NameList then
        Spectate.SpectatingName = Spectate.NameList[1]
    else
        Spectate.SpectatingName = Spectate.NameList[v1 + 1]
    end

    SpectateGui.Spectate.Center.TextLabel.Text = Spectate.SpectatingName
end

local function CycleLeft()
    local v2

    if Spectate.SpectatingName ~= nil and Spectate.NameList ~= nil then
        for i = 1, #Spectate.NameList do
            if Spectate.NameList[i] == Spectate.SpectatingName then
                v2 = i
                break
            end
        end
    end

    assert(v2)

    if v2 == 1 then
        Spectate.SpectatingName = Spectate.NameList[#Spectate.NameList]
    else
        Spectate.SpectatingName = Spectate.NameList[v2 - 1]
    end

    SpectateGui.Spectate.Center.TextLabel.Text = Spectate.SpectatingName
end

local function ToggleView()
    if Spectate.Viewing then
        Spectate.Viewing = false
    elseif Spectate.NameList and #Spectate.NameList > 0 then
        print("Cannot spectate, no NameList")
        Spectate.Viewing = true
    end

    if Spectate.Viewing then
        SpectateGui.Spectate.ButtonRight.Visible = true
        SpectateGui.Spectate.ButtonLeft.Visible = true
    else
        SpectateGui.Spectate.ButtonRight.Visible = false
        SpectateGui.Spectate.ButtonLeft.Visible = false
        SpectateGui.Spectate.Center.TextLabel.Text = "Spectate"
    end

    if Spectate.Viewing then
        local v3

        if Spectate.SpectatingName ~= nil and Spectate.NameList ~= nil then
            for i = 1, #Spectate.NameList do
                if Spectate.NameList[i] == Spectate.SpectatingName then
                    v3 = i
                    break
                end
            end
        end

        if v3 == nil then
            Spectate.SpectatingName = Spectate.NameList[1]
        end

        SpectateGui.Spectate.Center.TextLabel.Text = Spectate.SpectatingName
    end
end

local function Heartbeat(dt)
    if Spectate.Viewing then
        if CurrentCamera.CameraType ~= Enum.CameraType.Scriptable then
            CurrentCamera.CameraType = Enum.CameraType.Scriptable
        end

        local v4 = false

        if Spectate.SpectatingName then
            local child = Players:FindFirstChild(Spectate.SpectatingName)

            if child then
                assert(child)
                assert(child)

                local Character = child.Character
                local Humanoid = Character and Character:FindFirstChild("Humanoid") or nil
                local RootPart = Humanoid and Humanoid.RootPart or nil

                if RootPart then
                    CinematicCamera2.TargetFocus = RootPart.Position
                    CinematicCamera2.TargetPosition = RootPart.Position + RootPart.CFrame.LookVector * -10 + Vector3.new(0, 5, 0)
                    CinematicCamera.StepCinematicCamera(dt, CinematicCamera2, 3, 2)
                    v4 = true
                end
            end
        end

        if v4 == false then
            if Spectate.NameList and #Spectate.NameList > 0 then
                print("Choosing new player")
                Spectate.SpectatingName = Spectate.NameList[math.random(1, #Spectate.NameList)]
                SpectateGui.Spectate.Center.TextLabel.Text = Spectate.SpectatingName
            else
                print("Could not find new player")
                Spectate.SpectatingName = nil
                ToggleView()
            end
        end
    elseif CurrentCamera.CameraType ~= Enum.CameraType.Custom then
        CurrentCamera.CameraType = Enum.CameraType.Custom
        assert(LocalPlayer)

        local Character = LocalPlayer.Character

        CurrentCamera.CameraSubject = Character and Character:FindFirstChild("Humanoid") or nil
    end
end

function Spectate.Start()
    assert(Spectate.IsOpen == false)
    Spectate.IsOpen = true
    Spectate.Maid = Maid.new()
    SpectateGui.Parent = LocalPlayer.PlayerGui
    SpectateGui.Spectate.Center.TextLabel.Text = "Spectate"
    Spectate.SpectatingName = nil
    Spectate.Viewing = false
    Spectate.Maid:GiveTask(SpectateGui.Spectate.Center.MouseButton1Down:Connect(ToggleView))
    Spectate.Maid:GiveTask(SpectateGui.Spectate.ButtonRight.MouseButton1Down:Connect(CycleRight))
    Spectate.Maid:GiveTask(SpectateGui.Spectate.ButtonLeft.MouseButton1Down:Connect(CycleLeft))
    Spectate.Maid:GiveTask(RunService.Heartbeat:Connect(Heartbeat))
end

function Spectate.Stop()
    assert(Spectate.IsOpen == true)
    SpectateGui.Parent = script
    Spectate.Maid:Destroy()
    Spectate.Maid = nil
    CurrentCamera.CameraType = Enum.CameraType.Custom
    assert(LocalPlayer)

    local Character = LocalPlayer.Character

    CurrentCamera.CameraSubject = Character and Character:FindFirstChild("Humanoid") or nil
    Spectate.IsOpen = false
end

function Spectate.Update(nameList)
    Spectate.NameList = nameList

    if Spectate.Viewing and Spectate.SpectatingName then
        local v5

        if Spectate.SpectatingName ~= nil and Spectate.NameList ~= nil then
            for i = 1, #Spectate.NameList do
                if Spectate.NameList[i] == Spectate.SpectatingName then
                    v5 = i
                    break
                end
            end
        end

        if v5 == nil then
            print("Player no longer exists, will look for new one")
            Spectate.SpectatingName = nil
        end
    end
end

return Spectate
