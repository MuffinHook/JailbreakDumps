local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Time = require(ReplicatedStorage.Module.Time)
local RunService = game:GetService("RunService")
local CurrentCamera = workspace.CurrentCamera
local MilitaryIsland = {}

MilitaryIsland.Maid = Maid.new()

function MilitaryIsland.Init()
    for _, militaryLasers in ipairs(CollectionService:GetTagged("MilitaryLasers")) do
        MilitaryIsland.StartSpin(militaryLasers)
    end

    CollectionService:GetInstanceAddedSignal("MilitaryLasers"):Connect(MilitaryIsland.StartSpin)
    CollectionService:GetInstanceRemovedSignal("MilitaryLasers"):Connect(MilitaryIsland.StopSpin)
end

function MilitaryIsland.StartSpin(model)
    assert(model)

    local cframe = CFrame.new(model.PrimaryPart.Position)
    local Position = cframe.Position

    MilitaryIsland.Maid.ConnectionSpin = RunService.Heartbeat:Connect(function()
        local distance = (CurrentCamera.CFrame.Position - Position).Magnitude

        if distance * distance > 250000 then
            return
        end

        debug.profilebegin("MilitaryIsland Laser Spin")

        local NowSync = Time.GetNowSync()
        local v1 = (NowSync + math.sin(2 * NowSync) * 0.1) * 1 % 6.283185307179586

        model:SetPrimaryPartCFrame(cframe * CFrame.Angles(0, v1, 0))
        debug.profileend()
    end)
end

function MilitaryIsland.StopSpin()
    MilitaryIsland.Maid.ConnectionSpin = nil
end

return MilitaryIsland
