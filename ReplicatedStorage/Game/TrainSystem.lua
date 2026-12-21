local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Time = require(ReplicatedStorage.Module.Time)
local Signal = require(ReplicatedStorage.Std.Signal)
require(ReplicatedStorage.Module.RayCast)
local JetPack = require(ReplicatedStorage.Game.JetPack.JetPack)
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local v1, Event, em
local signals = {}

signals.OnCarCreated = Signal.new()
signals.OnCarDestroyed = Signal.new()
signals.OnCarEntered = Signal.new()
signals.OnCarExited = Signal.new()

local TrainSystemUtils = require(script.TrainSystemUtils)
local CalculateDistanceAhead = TrainSystemUtils.CalculateDistanceAhead
local MoveTrain = TrainSystemUtils.MoveTrain
local raycastParams = RaycastParams.new()

raycastParams.FilterType = Enum.RaycastFilterType.Include
raycastParams.IgnoreWater = true

local function PopulateCar(car, p1, model)
    local Base = model.Base
    local Z = Base.Size.Z
    local module = require(p1)

    car.Model = model
    car.Base = Base
    car.Length = Z
    car.InvertBogey = false
    module.MakeCar(car, Event)
    signals.OnCarCreated:Fire(car)
    assert(car.BogeyMotorFront)
    assert(car.BogeyMotorBack)
    assert(car.BogeyOffsetFront)
    assert(car.BogeyOffsetBack)
    car.MoveCar = module.MoveCar
    car.DestroyCar = module.DestroyCar
    car.Loaded = true

    return car
end

local function RenderTrain(p2, dt)
    local n1 = 0

    for i = #p2.Cars, 1, -1 do
        local car = p2.Cars[i]

        if car.Loaded then
            car:MoveCar(p2, dt, n1)
            n1 = n1 + car.Length + p2.BufferLength
        end
    end
end

local t1 = {}

local function GetSystemById(id)
    for i = 1, #t1 do
        if t1[i].Id == id then
            return t1[i]
        end
    end

    return false
end

local function GetCarById(p3, p4)
    for i = 1, #p3.Cars do
        if p3.Cars[i].Id == p4 then
            return p3.Cars[i]
        end
    end

    return false
end

return {
    Init = function(p5)
        local Event2 = p5.Event
        local em2 = p5.em

        Event = Event2
        em = em2

        local Folder = Instance.new("Folder")

        Folder.Name = "Trains"
        Folder.Parent = workspace
        v1 = { Folder }
        raycastParams.FilterDescendantsInstances = { Folder }

        local UnsafePositionReplication = ReplicatedStorage:FindFirstChild("UnsafePositionReplication")
        local ChangePositionReplication = ReplicatedStorage:FindFirstChild("ChangePositionReplication")

        local function PopulateTrain(p6)
            for _, car in next, p6.Cars do
                car.SystemId = p6.Id

                local Name = car.Name
                local clone = ReplicatedStorage.Resource.TrainCars[Name]:Clone()
                local v2 = script:FindFirstChild(Name) or script.Default

                clone:PivotTo(CFrame.new(0, -200, 0))
                clone.Parent = Folder
                PopulateCar(car, v2, clone)
                task.wait()
            end
        end

        function em.mlerswov(p7)
            local Id = p7.Id
            local v3 = false

            for i = 1, #t1 do
                if t1[i].Id == Id then
                    v3 = t1[i]
                    break
                end
            end

            if v3 then
                assert("This train already exists on client.")
            else
                table.insert(t1, p7)
                PopulateTrain(p7)
            end

            return true
        end

        local lastTime = 0

        local function ReplicateTrain(value)
            local SystemId = value.SystemId
            local v4 = false

            for i = 1, #t1 do
                if t1[i].Id == SystemId then
                    v4 = t1[i]
                    break
                end
            end

            if not v4 then
                local now = tick()

                if now - lastTime > 0.5 then
                    lastTime = now
                    -- decoded: "vkdmbse8"
                    Event:FireServer(
                        "v" .. "" .. ("v02kc"):sub(4, 4):reverse():reverse():reverse() .. "" .. "" .. ("c2sdx6l"):sub(4, 4):reverse():reverse():reverse() .. "" .. "" .. ("yb1mhs"):sub(4, 4):reverse():reverse():reverse() .. "" .. "bse8",
                        value.SystemId
                    )
                end

                return false
            end

            local NowSync = value.NowSync
            local v5 = Time.GetNowSync() - NowSync

            assert(value.SegmentId)
            assert(v4.SegmentsById)

            local SegmentId = value.SegmentId
            local offset = value.Offset + v5 * value.Speed
            local DistanceAhead = CalculateDistanceAhead(v4, v4.SegmentId, v4.Offset, SegmentId, value.Offset)

            v4.ServerSpeed = value.Speed

            if DistanceAhead then
                v4.ServerDistanceAhead = DistanceAhead
            else
                print("Train force replication")
                v4.ServerDistanceAhead = nil
                v4.SegmentId = SegmentId
                v4.Offset = offset
            end

            return true
        end

        function em.svs5gv53(p8)
            for _, value in next, p8 do
                ReplicateTrain(value)
            end
        end

        function em.c15fxmnh(id)
            for i = 1, #t1 do
                local v6 = t1[i]

                if v6.Id == id then
                    table.remove(t1, i)

                    for _, car in next, v6.Cars do
                        local now = os.clock()

                        repeat
                            task.wait()
                        until car.DestroyCar ~= nil or now + 5 < os.clock()

                        if car.DestroyCar then
                            signals.OnCarDestroyed:Fire(car)
                            car:DestroyCar()
                        else
                            warn("Car has no DestroyCar function")
                            print(car)
                        end
                    end

                    return true
                end
            end

            return false
        end

        function em.tppo8ssn(p9, p10, branchIndex)
            local v7 = false

            for i = 1, #t1 do
                if t1[i].Id == p9 then
                    v7 = t1[i]
                    break
                end
            end

            if not v7 then
                return false
            end

            local v8 = v7.SegmentsById[p10]

            assert(v8)
            v8.BranchIndex = branchIndex
        end

        function em.dfiwrx2z(p11)
            local v9 = false

            for i = 1, #t1 do
                if t1[i].Id == p11 then
                    v9 = t1[i]
                    break
                end
            end

            if not v9 then
                return false
            end

            for _, car in v9.Cars do
                if car.SoundHorn then
                    car.SoundHorn:Play()
                    car.LastHorn = tick()
                elseif car.SoundWhistle then
                    car.SoundWhistle:Play()
                    car.LastHorn = tick()
                end
            end
        end

        local replicateCharacterTrains = {}

        for _, replicateCharacterTrain in CollectionService:GetTagged("ReplicateCharacterTrain") do
            table.insert(replicateCharacterTrains, replicateCharacterTrain)
        end

        local t2 = {}
        local t3 = {}

        CollectionService:GetInstanceAddedSignal("ReplicateCharacterTrain"):Connect(function(replicateCharacterTrain)
            table.insert(replicateCharacterTrains, replicateCharacterTrain)

            if t3[replicateCharacterTrain] then
                task.cancel(t3[replicateCharacterTrain])
                t3[replicateCharacterTrain] = nil
            end
        end)
        CollectionService:GetInstanceRemovedSignal("ReplicateCharacterTrain"):Connect(function(replicateCharacterTrain)
            table.remove(replicateCharacterTrains, table.find(replicateCharacterTrains, replicateCharacterTrain))

            if t3[replicateCharacterTrain] then
                task.cancel(t3[replicateCharacterTrain])
            end

            t3[replicateCharacterTrain] = task.delay(2, function()
                t2[replicateCharacterTrain] = nil
                t3[replicateCharacterTrain] = nil
            end)
        end)

        local car, v10
        local lastTime2 = os.clock()
        local cframe = CFrame.new()

        local function Stepped(dt)
            if #t1 <= 0 then
                if car then
                    signals.OnCarExited:Fire(car)
                end

                car = nil
                v10 = nil

                return
            end

            debug.profilebegin("Train Update")

            local raycastResult, Base, CFrame, RootPart
            local Character = LocalPlayer.Character

            if Character then
                local Humanoid = Character:FindFirstChild("Humanoid")

                if Humanoid then
                    RootPart = Humanoid.RootPart

                    if RootPart and not JetPack.IsFlying() then
                        raycastResult = workspace:Raycast(RootPart.Position, Vector3.new(0, -20, 0), raycastParams)

                        if raycastResult and raycastResult.Instance then
                            raycastResult = raycastResult.Instance
                        end
                    end
                end
            end

            if not raycastResult then
                if car then
                    signals.OnCarExited:Fire(car)
                end

                car = nil
                v10 = nil
            end

            for _, v11 in next, t1 do
                for i = #v11.Cars, 1, -1 do
                    local car2 = v11.Cars[i]

                    if car2.Loaded and raycastResult and raycastResult:IsDescendantOf(car2.Model) then
                        Base = car2.Base
                        CFrame = Base.CFrame

                        if not car then
                            signals.OnCarEntered:Fire(car2)
                        elseif car ~= car2 then
                            signals.OnCarExited:Fire(car, true)
                            signals.OnCarEntered:Fire(car2)
                        end

                        car = car2
                        v10 = v11
                    end
                end

                local v12 = if v11.ServerDistanceAhead then v11.ServerSpeed + v11.ServerDistanceAhead elseif v11.ServerSpeed then v11.ServerSpeed else v11.Speed

                v11.Speed = v11.Speed + (v12 - v11.Speed) * 0.1
                MoveTrain(v11, dt)
                RenderTrain(v11, dt)
            end

            debug.profileend()

            if Base then
                local CFrame2 = Base.CFrame
                local v13 = CFrame2 * CFrame:Inverse()
                local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

                if not LocalVehiclePacket or not LocalVehiclePacket.Passenger then
                    RootPart.CFrame = v13 * RootPart.CFrame
                end

                local cframe2 = CurrentCamera.CFrame:ToObjectSpace(CurrentCamera.Focus)

                CurrentCamera.CFrame = CurrentCamera.CFrame * cframe2 * (v13 - v13.p) * cframe2:Inverse()
                assert(car)

                if UnsafePositionReplication and os.clock() - lastTime2 > 0.2 then
                    local v14 = CFrame2:ToObjectSpace(RootPart.CFrame)

                    if not cframe or not v14:FuzzyEq(cframe) then
                        lastTime2 = os.clock()
                        UnsafePositionReplication:FireServer("Train", car.Id, v14)
                        cframe = v14
                    end
                end

                for _, replicateCharacterTrain in replicateCharacterTrains do
                    local TrainCar = replicateCharacterTrain:GetAttribute("TrainCar")
                    local TrainOffset = replicateCharacterTrain:GetAttribute("TrainOffset")

                    if Character ~= replicateCharacterTrain
                        and replicateCharacterTrain.PrimaryPart
                        and TrainCar
                        and TrainOffset then
                        local v15 = v10
                        local Cars = v15.Cars
                        local v16 = false

                        for i = 1, #Cars do
                            if v15.Cars[i].Id == TrainCar then
                                v16 = v15.Cars[i]
                                break
                            end
                        end

                        if v16 and v16.Base then
                            local t4 = t2[replicateCharacterTrain]

                            if not t4 then
                                t4 = {
                                    LastCarId = TrainCar,
                                    LastOffset = v16.Base.CFrame:ToObjectSpace(replicateCharacterTrain.PrimaryPart.CFrame)
                                }
                                t2[replicateCharacterTrain] = t4
                            end

                            local LastOffset = t4.LastOffset

                            if t4.LastCarId ~= TrainCar then
                                local v17 = v10
                                local LastCarId = t4.LastCarId
                                local Cars = v17.Cars
                                local v18 = false

                                for i = 1, #Cars do
                                    if v17.Cars[i].Id == LastCarId then
                                        v18 = v17.Cars[i]
                                        break
                                    end
                                end

                                if v18 and v18.Base then
                                    local v19 = v18.Base.CFrame * LastOffset

                                    LastOffset = v16.Base.CFrame:ToObjectSpace(v19)
                                else
                                    LastOffset = v16.Base.CFrame:ToObjectSpace(replicateCharacterTrain.PrimaryPart.CFrame)
                                end

                                t4.LastCarId = TrainCar
                            end

                            local lastOffset = LastOffset:Lerp(TrainOffset, 1 - math.exp(-5 * dt))

                            t4.LastOffset = lastOffset
                            replicateCharacterTrain.PrimaryPart.CFrame = v16.Base.CFrame * lastOffset
                        end
                    end
                end
            end
        end

        RunService.Heartbeat:Connect(Stepped)
        signals.OnCarEntered:Connect(function(p12)
            if LocalPlayer.Character then
                local CFrame
                local Base = p12.Base and p12.Base.CFrame

                for _, descendant in LocalPlayer.Character:GetDescendants() do
                    if descendant:IsA("BasePart") then
                        if CFrame == nil and descendant.Name == "HumanoidRootPart" then
                            CFrame = descendant.CFrame
                        end

                        descendant.CollisionGroup = "PlayersInTrain"
                    end
                end

                if CFrame and Base and ChangePositionReplication then
                    ChangePositionReplication:FireServer("Train", true, p12.Id, Base:ToObjectSpace(CFrame))
                end
            end
        end)
        signals.OnCarExited:Connect(function(_, p14)
            if LocalPlayer.Character then
                for _, descendant in LocalPlayer.Character:GetDescendants() do
                    if descendant:IsA("BasePart") then
                        descendant.CollisionGroup = "Players"
                    end
                end
            end

            if not p14 and ChangePositionReplication then
                ChangePositionReplication:FireServer(nil, false)
            end
        end)
    end,
    Signals = signals,
    GetSystemById = GetSystemById,
    GetCarById = GetCarById,
    MoveTrain = MoveTrain
}
