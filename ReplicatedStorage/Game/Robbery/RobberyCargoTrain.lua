local LocalPlayer = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local TrainSystem = require(ReplicatedStorage.Game.TrainSystem)
local Event, em

local function Ease_InOutQuad(p1)
    return p1 < 0.5 and 2 * p1 * p1 or -1 - 2 * (p1 - 2) * p1
end

local function OpenRoofDoorRaw(car)
    if car.RoofDoorOpen then
        return
    end

    car.RoofDoorOpen = true

    local startTime = tick()
    local connection

    local function Heartbeat()
        local v1 = (tick() - startTime) * 0.5

        if v1 >= 1 then
            connection:Disconnect()
            v1 = 1
        end

        local alpha = v1 < 0.5 and 2 * v1 * v1 or -1 - 2 * (v1 - 2) * v1

        car.RoofDoorMotor.C1 = CFrame.new():lerp(car.RoofDoorOpenC1, alpha)
    end

    connection = RunService.Heartbeat:Connect(Heartbeat)
    car.RoofDoorSpec.Kill = true

    return true
end

local function OpenSideDoorRaw(car)
    if car.DoorOpen then
        return
    end

    car.DoorOpen = true

    local startTime = tick()
    local connection

    local function Heartbeat()
        local v2 = (tick() - startTime) * 0.5

        if v2 >= 1 then
            connection:Disconnect()
            v2 = 1
        end

        local alpha = v2 < 0.5 and 2 * v2 * v2 or -1 - 2 * (v2 - 2) * v2

        car.DoorMotor.C1 = CFrame.new():Lerp(car.DoorOpenC1, alpha)
    end

    connection = RunService.Heartbeat:Connect(Heartbeat)
    car.SideDoorSpec.Kill = true

    return true
end

local function OpenVaultDoorRaw(car)
    if not car.VaultOpenC1 or car.VaultOpened or not car.RoofDoorOpen then
        return
    end

    car.VaultOpened = true

    local Root = car.Model.Skeleton.Vault.Root
    local Sound = Instance.new("Sound")

    Sound.SoundId = "rbxassetid://55224766"
    Sound.Parent = Root
    Sound.Volume = 0.6
    Sound.RollOffMode = Enum.RollOffMode.InverseTapered
    Sound:Play()
    game.Debris:AddItem(Sound, 5)

    local Explosion = Instance.new("Explosion")

    Explosion.Position = Root.Position
    Explosion.DestroyJointRadiusPercent = 0
    Explosion.BlastPressure = 5000
    Explosion.Parent = Root
    game.Debris:AddItem(Explosion, 5)
    wait(0.1)

    local startTime = tick()
    local connection

    local function Heartbeat()
        local v3 = (tick() - startTime) * 0.5

        if v3 >= 1 then
            connection:Disconnect()
            v3 = 1
        end

        local alpha = v3 < 0.5 and 2 * v3 * v3 or -1 - 2 * (v3 - 2) * v3

        car.VaultMotor.C1 = CFrame.new():Lerp(car.VaultOpenC1, alpha)
    end

    connection = RunService.Heartbeat:Connect(Heartbeat)
    car.VaultDoorSpec.Kill = true

    return true
end

local function SetupBoxCar(car)
    local circleActionSpecs = {}
    local Model = car.Model

    local function Action(_, p3)
        if p3 then
            local v4 = car
            local v5

            if v4.RoofDoorOpen then
                v5 = nil
            else
                v4.RoofDoorOpen = true

                local startTime = tick()
                local connection

                local function Heartbeat()
                    local v1 = (tick() - startTime) * 0.5

                    if v1 >= 1 then
                        connection:Disconnect()
                        v1 = 1
                    end

                    local alpha = v1 < 0.5 and 2 * v1 * v1 or -1 - 2 * (v1 - 2) * v1

                    v4.RoofDoorMotor.C1 = CFrame.new():lerp(v4.RoofDoorOpenC1, alpha)
                end

                connection = RunService.Heartbeat:Connect(Heartbeat)
                v4.RoofDoorSpec.Kill = true
                v5 = true
            end

            if not v5 then
                return false
            end

            Event:FireServer("uehipzd4", car.SystemId, car.Id)
        end

        return true
    end

    local RoofDoorClosed = Model.Skeleton.RoofDoorClosed
    local roofDoorSpec = {
        Name = "Open Door",
        Timed = true,
        NoRay = true,
        Duration = 2,
        Dist = 10,
        Part = RoofDoorClosed,
        ValidRoot = car.Model,
        Callback = Action
    }

    CircleAction.Add(roofDoorSpec, RoofDoorClosed)
    car.RoofDoorSpec = roofDoorSpec
    table.insert(circleActionSpecs, roofDoorSpec)

    local function Action2(_, p5)
        if p5 then
            local v6 = car
            local v7

            if v6.DoorOpen then
                v7 = nil
            else
                v6.DoorOpen = true

                local startTime = tick()
                local connection

                local function Heartbeat()
                    local v2 = (tick() - startTime) * 0.5

                    if v2 >= 1 then
                        connection:Disconnect()
                        v2 = 1
                    end

                    local alpha = v2 < 0.5 and 2 * v2 * v2 or -1 - 2 * (v2 - 2) * v2

                    v6.DoorMotor.C1 = CFrame.new():Lerp(v6.DoorOpenC1, alpha)
                end

                connection = RunService.Heartbeat:Connect(Heartbeat)
                v6.SideDoorSpec.Kill = true
                v7 = true
            end

            if not v7 then
                return false
            end

            -- decoded: "coa1ef5l"
            Event:FireServer(
                "c" .. ("bokg"):sub(2, 2):reverse() .. "" .. "" .. ("f3561at6"):sub(5, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("bq5ferxyh"):sub(3, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "l",
                car.SystemId,
                car.Id
            )
        end

        return true
    end

    local LeftDoorClosed = Model.Skeleton.LeftDoorClosed
    local sideDoorSpec = {
        Name = "Open Door",
        Timed = true,
        NoRay = true,
        Duration = 2,
        Dist = 10,
        Part = LeftDoorClosed,
        ValidRoot = car.Model,
        Callback = Action2
    }

    CircleAction.Add(sideDoorSpec, LeftDoorClosed)
    car.SideDoorSpec = sideDoorSpec
    table.insert(circleActionSpecs, sideDoorSpec)

    local function Action3(_, p7)
        if p7 then
            if not OpenVaultDoorRaw(car) then
                return false
            end

            -- decoded: "hp8pts0l"
            Event:FireServer(
                "h" .. ("lbpyke"):sub(3, 3):reverse() .. "" .. "" .. ("mbv8m"):sub(4, 4):reverse():reverse():reverse() .. "" .. "" .. ("hdpv69j"):sub(3, 3):reverse() .. "" .. "" .. ("e0stjks3"):sub(2, 4):reverse():reverse():reverse() .. "" .. "l",
                car.SystemId,
                car.Id
            )
        end

        return true
    end

    local Root = Model.Skeleton.Vault.Root
    local vaultDoorSpec = {
        Name = "Breach Vault",
        Timed = true,
        NoRay = true,
        Duration = 3,
        Dist = 20,
        Part = Root,
        Callback = Action3
    }

    CircleAction.Add(vaultDoorSpec, Root)
    car.VaultDoorSpec = vaultDoorSpec
    table.insert(circleActionSpecs, vaultDoorSpec)
    car.CircleActionSpecs = circleActionSpecs
end

local function OnCarCreated(car)
    if car.Name:find("BoxCar") then
        SetupBoxCar(car)
    end
end

local function OnCarDestroyed(car)
    if car.Name:find("BoxCar") then
        for _, circleActionSpec in next, car.CircleActionSpecs do
            if not circleActionSpec.Kill then
                circleActionSpec.Kill = true
            end
        end
    end
end

local connection

local function OnCarEntered(p8)
    if p8.Name:find("BoxCar") then
        local lastTime = 0

        connection = RunService.Heartbeat:Connect(function()
            local now = tick()

            if now - lastTime > 1 then
                lastTime = now

                if p8.VaultOpened
                    and (p8.Model.Model.Rob.Gold.Position - LocalPlayer.Character.Humanoid.RootPart.Position).Magnitude < 6 then
                    Event:FireServer("hgfxottr", p8.SystemId, p8.Id)
                end
            end
        end)
    end
end

local function OnCarExited(p9)
    if p9.Name:find("BoxCar") then
        if connection then
            connection:Disconnect()
            connection = nil
        end

        -- decoded: "mlrvraky"
        Event:FireServer(
            "m" .. ("nrld5hw"):sub(2, 3):reverse():reverse():reverse() .. "" .. "" .. ("t9vxi"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("v0ztro"):sub(5, 5):reverse() .. "" .. "" .. ("kq50ax6"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("y3g0kb"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "y",
            p9.SystemId,
            p9.Id
        )
    end
end

return {
    Init = function(p10)
        local Event2 = p10.Event
        local em2 = p10.em

        Event = Event2
        em = em2
        TrainSystem.Signals.OnCarCreated:Connect(OnCarCreated)
        TrainSystem.Signals.OnCarDestroyed:Connect(OnCarDestroyed)
        TrainSystem.Signals.OnCarEntered:Connect(OnCarEntered)
        TrainSystem.Signals.OnCarExited:Connect(OnCarExited)

        function em.uehipzd4(p11, p12)
            local System = TrainSystem.GetSystemById(p11)
            local Car = TrainSystem.GetCarById(System, p12)

            if not System or not Car then
                return nil
            end

            if not Car.RoofDoorOpen then
                Car.RoofDoorOpen = true

                local startTime = tick()
                local connection

                local function Heartbeat()
                    local v1 = (tick() - startTime) * 0.5

                    if v1 >= 1 then
                        connection:Disconnect()
                        v1 = 1
                    end

                    local alpha = v1 < 0.5 and 2 * v1 * v1 or -1 - 2 * (v1 - 2) * v1

                    Car.RoofDoorMotor.C1 = CFrame.new():lerp(Car.RoofDoorOpenC1, alpha)
                end

                connection = RunService.Heartbeat:Connect(Heartbeat)
                Car.RoofDoorSpec.Kill = true
            end

            return true
        end

        function em.coa1ef5l(p13, p14)
            local System = TrainSystem.GetSystemById(p13)
            local Car = TrainSystem.GetCarById(System, p14)

            if not System or not Car then
                return nil
            end

            if not Car.DoorOpen then
                Car.DoorOpen = true

                local startTime = tick()
                local connection

                local function Heartbeat()
                    local v2 = (tick() - startTime) * 0.5

                    if v2 >= 1 then
                        connection:Disconnect()
                        v2 = 1
                    end

                    local alpha = v2 < 0.5 and 2 * v2 * v2 or -1 - 2 * (v2 - 2) * v2

                    Car.DoorMotor.C1 = CFrame.new():Lerp(Car.DoorOpenC1, alpha)
                end

                connection = RunService.Heartbeat:Connect(Heartbeat)
                Car.SideDoorSpec.Kill = true
            end

            return true
        end

        function em.hp8pts0l(p15, p16)
            local System = TrainSystem.GetSystemById(p15)
            local Car = TrainSystem.GetCarById(System, p16)

            if not System or not Car or not OpenVaultDoorRaw(Car) then
                return nil
            end

            OpenVaultDoorRaw(Car)

            return true
        end
    end
}
