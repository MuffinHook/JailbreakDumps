local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Promise = require(ReplicatedStorage.Std.Promise)
local RunService = game:GetService("RunService")
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local child = workspace:WaitForChild("_FocusParts"):WaitForChild(Players.LocalPlayer.Name)

child.Anchored = true

local SetReplicationFocusOverride = ReplicatedStorage:WaitForChild("SetReplicationFocusOverride")
local maid = Maid.new()

local function Update(p1)
    maid:DoCleaning()

    if workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable or p1 then
        child.Anchored = false
        maid:GiveTask(RunService.Heartbeat:Connect(function()
            local CFramePosition = workspace.CurrentCamera.CFrame.Position

            if CFramePosition.Y < -50 then
                CFramePosition += Vector3.new(0, -50 - CFramePosition.Y, 0)
            end

            child.Position = CFramePosition
        end))
        maid:GivePromise(Promise.delay(1):andThen(function()
            SetReplicationFocusOverride:FireServer(true)
        end))
    else
        SetReplicationFocusOverride:FireServer(false)
        maid:GivePromise(Promise.delay(1):andThen(function()
            child.Position = Vector3.new(0, 500, 0)
            child.Anchored = true
        end))
    end
end

RxInstanceUtils.observeProperty(workspace.CurrentCamera, "CameraType", function(_)
    Update()
end)
RxInstanceUtils.observeOneChildNamed(Players.LocalPlayer.PlayerGui, "Freecam", function(freecam)
    local FreecamScript = freecam:WaitForChild("FreecamScript")

    RxInstanceUtils.observeAttribute(FreecamScript, "FreecamEnabled", Update)
end)
