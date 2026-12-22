local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CurrentCamera = workspace.CurrentCamera
local Audio = require(ReplicatedStorage.Std.Audio)
local Time = require(ReplicatedStorage.Module.Time)
local C4Binder = require(ReplicatedStorage.Game.C4.C4Binder)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local WheelWorld = require(ReplicatedStorage.Module.Wheel.WheelWorld)
local Wheel = require(ReplicatedStorage.Module.Wheel.Wheel)
game:GetService("UserInputService")
local Players = game:GetService("Players")
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local LocalPlayer = Players.LocalPlayer
local Event, em
local _ = {
    tire_pop = 4534995816,
    tire_leak = 17871250897,
    tire_respawn = 77257382359638
}
local t1 = { 0, 0, 0, 0, 0, 0 }

local function GetMoveVector()
    return (Vector3.new())
end

local ControlModule = LocalPlayer.PlayerScripts:WaitForChild("PlayerModule", 5).ControlModule

if ControlModule then
    ControlModule = require(ControlModule)

    function GetMoveVector()
        return ControlModule:GetMoveVector()
    end
end

local function SetHumanoidEnabled(character, enabled)
    for _, enumItem in next, Enum.HumanoidStateType:GetEnumItems() do
        if enumItem ~= Enum.HumanoidStateType.Dead
            and enumItem ~= Enum.HumanoidStateType.None
            and enumItem ~= Enum.HumanoidStateType.Jumping then
            character.Humanoid:SetStateEnabled(enumItem, enabled)
        end
    end
end

local function GetMass(parent)
    local total = 0

    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("BasePart") then
            local Mass = child:GetMass()

            if child.CustomPhysicalProperties then
                local Density = child.CustomPhysicalProperties.Density

                if Density ~= Density then
                    Density = 0
                end

                Mass *= Density
            end

            total += Mass
        end

        total += GetMass(child)
    end

    return total
end

local lastTime = os.clock()

local function VehicleEnter(vehicle)
    t1 = { 0, 0, 0, 0, 0, 0 }
    lastTime = os.clock()

    local Character = LocalPlayer.Character

    SetHumanoidEnabled(Character, false)
    Character.Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    vehicle.Rotate.MaxTorque = Vector3.new(0, 10000000, 10000000)
    vehicle.fv = Vector3.new()
    vehicle.hv = 0
    vehicle.Mass = GetMass(vehicle.Model)
    vehicle._defaultForwardFriction = 0.01

    local wheelWorld = WheelWorld.new()

    wheelWorld:SetModel(vehicle.Model)

    local wheel = Wheel.new(vehicle.Model.SuspensionFront)

    wheel:SetSpringConstants(2, 4)
    wheel:SetVisualRadius(1)
    wheel:SetForwardFriction(vehicle._defaultForwardFriction)
    wheel:SetForwardFriction2(0)
    wheel:SetHorizontalFriction(0)
    wheel:SetSuspensionHeight(6.5)
    wheelWorld:AddWheel(wheel)

    local wheel2 = Wheel.new(vehicle.Model.SuspensionBack)

    wheel2:SetSpringConstants(2, 4)
    wheel2:SetVisualRadius(1)
    wheel2:SetForwardFriction(vehicle._defaultForwardFriction)
    wheel2:SetForwardFriction2(0.001)
    wheel2:SetHorizontalFriction(0)
    wheel2:SetSuspensionHeight(6.5)
    wheelWorld:AddWheel(wheel2)
    vehicle.WheelWorld = wheelWorld
    vehicle.setForward = function(p1)
        t1[1] = if p1 then 1 else 0
    end
    vehicle.setBackward = function(p2)
        t1[3] = if p2 then 1 else 0
    end
end

local function VehicleLeave(vehicle)
    local Character = LocalPlayer.Character

    if Character and Character:FindFirstChild("Humanoid") then
        SetHumanoidEnabled(Character, true)
    end

    vehicle.Rotate.MaxTorque = Vector3.new()
    vehicle.Force.Force = Vector3.new()
    vehicle.WheelWorld:Destroy()
    vehicle.WheelWorld = nil
    CurrentCamera.FieldOfView = 70
    t1 = { 0, 0, 0, 0, 0, 0 }
end

local vector = Vector3.new()
os.clock()

local function Update(vehicle)
    local now = os.clock()
    local dt = now - lastTime

    lastTime = now

    local v1 = t1[1] - t1[3]
    local v2 = t1[2] - t1[4]

    if InputUtils.isTouch() then
        local Character = LocalPlayer.Character

        if Character and Character:FindFirstChild("Humanoid") then
            local v11 = math.clamp(GetMoveVector().X, -1, 1)

            v2 = -v11 * math.abs(v11)
        end
    end

    local Model = vehicle.Model
    local Engine = Model:FindFirstChild("Engine")

    if not Engine then
        return
    end

    local BoundingBox = Model.BoundingBox
    local ignoreList = {}

    for _, v12 in C4Binder:GetAll() do
        table.insert(ignoreList, v12.obj)
    end

    ignoreList[#ignoreList + 1] = Model
    ignoreList[#ignoreList + 1] = LocalPlayer.Character

    for _, wheel in ipairs(vehicle.WheelWorld.Wheels) do
        wheel.IgnoreModel = ignoreList
        wheel:Update(dt, 0)
    end

    local DisableDuration = vehicle.DisableDuration
    local VehicleTiresLastPop = Model:GetAttribute("VehicleTiresLastPop") or 0
    local areTiresPopped = math.min((Time.GetNowSync() - VehicleTiresLastPop) / DisableDuration, 1) < 0.999

    if areTiresPopped then
        v1 = 0
    end

    if vehicle.AreTiresPopped ~= areTiresPopped then
        local t3 = {
            Volume = 1
        }

        if vehicle.AreTiresPopped ~= nil and areTiresPopped then
            Audio.ObjectLocal(Engine, 4534995816, t3)
            Audio.ObjectLocal(Engine, 17871250897, t3)
        elseif vehicle.AreTiresPopped ~= nil and areTiresPopped ~= nil then
            Audio.ObjectLocal(Engine, 77257382359638, t3)
        end

        for _, wheel in ipairs(vehicle.WheelWorld.Wheels) do
            wheel:SetForwardFriction(vehicle._defaultForwardFriction * (if areTiresPopped then 50 else 1))
        end

        vehicle.AreTiresPopped = areTiresPopped
    end

    if vehicle.LockMovement then
        v1 = 0
        v2 = 0
    end

    local dot = Engine.Velocity:Dot(Engine.CFrame.LookVector)
    local v3 = dot * dt / 1.7035

    vehicle.FrontWheelMotor.C1 = vehicle.FrontWheelMotor.C1 * vehicle.FrontWheelMotor.C0:Inverse() * CFrame.Angles(-v3, 0, 0) * vehicle.FrontWheelMotor.C0
    vehicle.BackWheelMotor.C1 = vehicle.BackWheelMotor.C1 * vehicle.BackWheelMotor.C0:Inverse() * CFrame.Angles(-v3, 0, 0) * vehicle.BackWheelMotor.C0

    local v4 = dot / 200

    if v4 ~= v4 then
        v4 = 0
    end

    local v5 = math.clamp(v4, 0, 3)
    local v6 = (v5 < 0.825155 and v5 * v5 * v5 or 1 - math.exp(-v5)) * 30 + 70
    local FieldOfView = CurrentCamera.FieldOfView

    CurrentCamera.FieldOfView = FieldOfView + (v6 - FieldOfView) * 0.7

    local n1 = 145

    if v1 < 0 then
        n1 *= if dot > 0 then 0.5 else 0.15
    end

    local v7 = Engine.CFrame.LookVector * v1 * Engine.AssemblyMass * n1

    if vehicle.Nitro then
        v7 += Engine.CFrame.LookVector * Engine.AssemblyMass * 50
    end

    if not RayCast.RayIgnoreNonCollideWithIgnoreList(
        BoundingBox.CFrame * Vector3.new(0, -BoundingBox.Size.Y * 0.5, 0),
        Vector3.new(0, -1, 0),
        10,
        ignoreList
    ) then
        v7 = vector
    end

    vehicle.Force.Force = v7 - math.min(50, Engine.Velocity:Dot(Engine.CFrame.RightVector)) * 10 * Engine.CFrame.RightVector * Engine.AssemblyMass

    local v8 = math.min(dt * 60, 4)
    local v9 = v2
    local hv = vehicle.hv

    hv += (v9 - hv) * (1 - 0.9 ^ v8)

    if v9 * v9 <= 0.01 then
        hv *= 0.9 ^ v8
    else
        hv *= 0.99 ^ v8
    end

    vehicle.hv = hv

    local v10 = if Engine.Velocity:Dot(Engine.CFrame.LookVector) < -5 then -1 else 1

    vehicle.Rotate.CFrame = CFrame.new(vector, Engine.CFrame.LookVector) * CFrame.Angles(0, 0.5 * hv * v10, 0.8 * hv * v10)
end

local t2 = {
    [Enum.KeyCode.A] = 2,
    [Enum.KeyCode.D] = 4,
    [Enum.KeyCode.Q] = 5,
    [Enum.KeyCode.E] = 6,
    [Enum.KeyCode.ButtonR2] = 1,
    [Enum.KeyCode.ButtonL2] = 3,
    [Enum.KeyCode.Left] = 2,
    [Enum.KeyCode.Right] = 4
}

local function InputBegan(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local KeyCode = input.KeyCode

        if t2[KeyCode] then
            t1[t2[KeyCode]] = 1
        end
    end
end

local function InputEnded(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local KeyCode = input.KeyCode

        if t2[KeyCode] then
            t1[t2[KeyCode]] = 0
        end
    elseif input.UserInputType == Enum.UserInputType.Gamepad1 then
        local KeyCode = input.KeyCode

        if KeyCode == Enum.KeyCode.ButtonR2 or KeyCode == Enum.KeyCode.ButtonL2 then
            t1[t2[KeyCode]] = 0
        end
    end
end

local function InputChanged(input, _)
    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        local KeyCode = input.KeyCode

        if KeyCode == Enum.KeyCode.Thumbstick1 then
            local Position = input.Position
            local X = Position.X

            t1[2] = X < -0.24 and (-X) ^ 2 or 0
            t1[4] = X > 0.24 and X ^ 2 or 0
        elseif KeyCode == Enum.KeyCode.ButtonR2 or KeyCode == Enum.KeyCode.ButtonL2 then
            local Z = input.Position.Z

            t1[t2[KeyCode]] = Z > 0.05 and Z ^ 0.5 or 0
        end
    end
end

return {
    Init = function(p4)
        local Event2 = p4.Event
        local em2 = p4.em

        Event = Event2
        em = em2
    end,
    VehicleEnter = VehicleEnter,
    VehicleLeave = VehicleLeave,
    InputBegan = InputBegan,
    InputEnded = InputEnded,
    InputChanged = InputChanged,
    Update = Update
}
