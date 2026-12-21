local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local CamShaker = require(ReplicatedStorage.Game.CamShaker.CamShaker)
local Promise = require(ReplicatedStorage.Std.Promise)
local C4Consts = require(script.Parent.C4Consts)
local C4Utils = require(script.Parent.C4Utils)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local C4Binder = require(script.Parent.C4Binder)
local CurrentCamera = workspace.CurrentCamera
local C4System = {}
local em
local initialized = false

function C4System.onExplode(p1, p2, start, goal, p3, p4)
    if not initialized then
        return
    end

    if not start then
        start = 24
    end

    if not goal then
        goal = 128
    end

    local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
    local RootPart = Humanoid.RootPart
    local v1 = RootPart.Position - p1

    if v1.Magnitude < p2 then
        if Humanoid.SeatPart then
            Humanoid.Jump = true
            task.wait(0.1)
        end

        task.spawn(em.qndoepz3, p4)

        local CFrame = CurrentCamera.CFrame
        local camShaker = CamShaker.new(Enum.RenderPriority.Camera.Value + 2, function(p5)
            CFrame = CurrentCamera.CFrame
            CurrentCamera.CFrame *= p5
        end)
        local connection = RunService.Heartbeat:Connect(function()
            CurrentCamera.CFrame = CFrame
        end)

        camShaker:Start()
        camShaker:Shake(CamShaker.Presets.Explosion)
        Promise.delay(2):andThen(function()
            camShaker:Stop()
            connection:Disconnect()
        end)

        if not p3 then
            local alpha = 1 - v1.Magnitude / p2
            local v2 = (goal - start) * alpha + start

            RootPart:ApplyImpulse(RootPart.AssemblyMass * v1.Unit * v2)
        end
    end
end

function C4System.init(p6)
    em = p6.em
    initialized = true
    C4Binder:Start()

    local function hide(p7)
        p7._obj.PrimaryPart.Anchored = true
        p7._obj:SetPrimaryPartCFrame(CFrame.new(0, -100, 0))
    end

    C4Binder:GetClassAddedSignal():Connect(function(c4)
        RxInstanceUtils.yieldForProperty(c4.obj, "PrimaryPart")

        if c4:GetCreator() == LocalPlayer then
            c4._obj.PrimaryPart.Anchored = true
            c4._obj:SetPrimaryPartCFrame(CFrame.new(0, -100, 0))
        end

        c4._maid:GiveTask(c4._creatorIdValue:GetPropertyChangedSignal("Value"):Connect(function()
            if c4:GetCreator() == LocalPlayer then
                c4._obj.PrimaryPart.Anchored = true
                c4._obj:SetPrimaryPartCFrame(CFrame.new(0, -100, 0))
            end
        end))
    end)
    ReplicatedStorage:FindFirstChild(C4Consts.PLAY_EXPLOSION_REMOTE_NAME).OnClientEvent:Connect(function(p8, _)
        C4Utils.explosionVisual(p8)
    end)
    ReplicatedStorage:FindFirstChild("C4ExplodedRemote").OnClientEvent:Connect(C4System.onExplode)
end

return C4System
