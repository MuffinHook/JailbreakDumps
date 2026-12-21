local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local Joint = require(ReplicatedStorage.Std.Joint)
local Maid = require(ReplicatedStorage.Std.Maid)

CharacterUtils.observeLocalCharacterAdded(function(character, maid)
    local Humanoid = character:FindFirstChild("Humanoid")
    local PlayEmote = character:WaitForChild("Animate"):WaitForChild("PlayEmote")

    task.wait(1)

    local track

    local function StopAnimation(p1)
        maid.emoteBallConnection = nil

        if track then
            track:Stop(if p1 then 0 else nil)
            track = nil
        end
    end

    function PlayEmote.OnInvoke(animation)
        maid.emoteBallConnection = nil

        if track then
            track:Stop(nil)
            track = nil
        end

        if Humanoid:GetState() ~= Enum.HumanoidStateType.Running then
            return
        end

        track = Humanoid:LoadAnimation(animation)
        track.Priority = Enum.AnimationPriority.Action
        track:Play()

        local rootPart = CharacterUtils.getRootPart(character)

        if rootPart then
            local Part = Instance.new("Part")

            Part.Shape = Enum.PartType.Ball
            Part.Size = Vector3.new(4, 4, 4)
            Part.Name = "EmoteBall"
            Part.CanCollide = true
            Part.CollisionGroup = rootPart.CollisionGroup
            Part.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 1, 1)
            Part.CFrame = rootPart.CFrame * CFrame.new(0, 0, 1)
            Part.Transparency = 1
            Part.Parent = character
            Joint.CustomWeld(Part, rootPart, CFrame.new(0, 0, 0), CFrame.new(0, 0, 0))

            local maid2 = Maid.new()

            maid2:GiveTask(function()
                task.delay(0.25, function()
                    Part:Destroy()
                end)
            end)
            maid2:GiveTask(track.Stopped:Connect(function()
                maid.emoteBallConnection = nil

                if track then
                    track:Stop(nil)
                    track = nil
                end
            end))
            maid2:GiveTask(RunService.Heartbeat:Connect(function()
                if (character.LowerTorso.Position - rootPart.Position).Magnitude > 3 then
                    maid.emoteBallConnection = nil

                    if track then
                        track:Stop(0)
                        track = nil
                    end
                end
            end))
            maid.emoteBallConnection = maid2
        end

        return true
    end

    maid:GiveTask(Humanoid.StateChanged:Connect(function(_, _)
        maid.emoteBallConnection = nil

        if track then
            track:Stop(nil)
            track = nil
        end
    end))
    maid:GiveTask(Humanoid.Running:Connect(function(_)
        maid.emoteBallConnection = nil

        if track then
            track:Stop(nil)
            track = nil
        end
    end))
end)
