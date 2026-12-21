local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Module.Time)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Event
local t1 = {}

local function FromPart(part)
    return {
        Part = part
    }
end

local Position

local function Check()
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    if LocalVehiclePacket ~= nil then
        if LocalVehiclePacket.Model:IsDescendantOf(workspace) then
            local PrimaryPartPosition = LocalVehiclePacket.Model.PrimaryPart.Position

            if Position ~= nil then
                for _, value in ipairs(t1) do
                    local Part = value.Part
                    local CFrame = Part.CFrame
                    local p = CFrame.p
                    local dot = (Position - p).Unit:Dot(CFrame.LookVector)
                    local dot2 = (PrimaryPartPosition - p).Unit:Dot(CFrame.LookVector)

                    if math.sign(dot) ~= math.sign(dot2)
                        and math.abs(((PrimaryPartPosition - p):Dot(CFrame.RightVector))) <= Part.Size.X * 0.5
                        and math.abs(((PrimaryPartPosition - p):Dot(CFrame.UpVector))) < 16 then
                        -- decoded: "a66gotce"
                        Event:FireServer(
                            "a" .. ("rvzw66mb"):sub(5, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "gotce",
                            Part
                        )
                    end
                end
            end

            Position = PrimaryPartPosition
        end
    elseif Position then
        Position = nil
    end
end

local lastTime = 0

local function Stepped()
    local now = tick()

    if now - lastTime > 0.1 then
        lastTime = now
        Check()
    end
end

return {
    Init = function(p1)
        Event = p1.Event
        RunService.Heartbeat:Connect(Stepped)

        local function AddedFun(part)
            local t2 = {
                Part = part
            }

            table.insert(t1, t2)
        end

        local function RemovedFun(roadSpike)
            for i = #t1, 1, -1 do
                if t1[i].Part == roadSpike then
                    table.remove(t1, i)

                    return
                end
            end
        end

        for _, roadSpike in ipairs(CollectionService:GetTagged("RoadSpike")) do
            local t3 = {
                Part = roadSpike
            }

            table.insert(t1, t3)
        end

        CollectionService:GetInstanceAddedSignal("RoadSpike"):Connect(AddedFun)
        CollectionService:GetInstanceRemovedSignal("RoadSpike"):Connect(RemovedFun)
    end
}
