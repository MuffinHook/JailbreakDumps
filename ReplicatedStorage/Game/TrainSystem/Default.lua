local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Joint = require(ReplicatedStorage.Std.Joint)
local TrainSystemUtils = require(script.Parent.TrainSystemUtils)

local function SetVelocity(parent, velocity, rotVelocity)
    for _, child in next, parent:GetChildren() do
        if child:IsA("BasePart") then
            child.Velocity = velocity
            child.RotVelocity = rotVelocity
        end

        SetVelocity(child, velocity, rotVelocity)
    end

    return true
end

local function MakeCar(p1)
    local Model = p1.Model
    local Base = p1.Base
    local Length = p1.Length

    Joint.WeldAllTo(Model.Model, Base)
    Joint.Weld(Model.FrontBogeyRoot, Base)
    Joint.Weld(Model.BackBogeyRoot, Base)

    local bogeyMotorFront = Joint.BlankMotor(Model.FrontBogey, Model.FrontBogeyRoot)
    local bogeyMotorBack = Joint.BlankMotor(Model.BackBogey, Model.BackBogeyRoot)

    Model.FrontBogeyRoot.Anchored = false
    Model.BackBogeyRoot.Anchored = false
    Model.FrontBogey.Anchored = false
    Model.BackBogey.Anchored = false
    Base.Anchored = true

    local distance = (Model.FrontBogeyRoot.Position - Base.CFrame * Vector3.new(0, 0, -Length * 0.5)).Magnitude
    local distance2 = (Model.BackBogeyRoot.Position - Base.CFrame * Vector3.new(0, 0, Length * 0.5)).Magnitude

    p1.BogeyMotorFront = bogeyMotorFront
    p1.BogeyMotorBack = bogeyMotorBack
    p1.BogeyOffsetFront = distance
    p1.BogeyOffsetBack = distance2

    local Skeleton = Model:FindFirstChild("Skeleton")

    if Skeleton then
        p1.DoorOpenFuncs = {}

        local function setupDoor(p2)
            local Door = Skeleton:FindFirstChild("Door" .. tostring(p2))

            if not Door then
                return
            end

            Joint.WeldAllTo(Door, Door.PrimaryPart)

            local v1 = Joint.Motor(Door.PrimaryPart, Base)

            Door.PrimaryPart.Anchored = false
            p1.DoorOpenFuncs[p2] = function()
                local startTime = tick()
                local connection

                local function Heartbeat()
                    local alpha = (tick() - startTime) / 1

                    if alpha >= 1 then
                        connection:Disconnect()
                        alpha = 1
                    end

                    local Value = TweenService:GetValue(alpha, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

                    v1.C1 = CFrame.new(Door.PrimaryPart.Size.X * Value, 0, 0)
                end

                connection = RunService.Heartbeat:Connect(Heartbeat)
            end
        end

        setupDoor(1)
        setupDoor(2)
    end
end

local function MoveCar(p3, p4, _, p6)
    local Position, Position2 = TrainSystemUtils.CalculatePosition(p4, p4.Offset + p6 + p3.BogeyOffsetBack)
    local Position3, Position4 = TrainSystemUtils.CalculatePosition(
        p4,
        p4.Offset + p6 + p3.Length - p3.BogeyOffsetFront
    )
    local direction = (Position3 - Position).Unit
    local cframe2 = CFrame.new(Vector3.new(), direction)

    p3.Base.CFrame = cframe2 + (Position + Position3) * 0.5

    local cframe = Position4:toObjectSpace(cframe2)
    local goal = Position2:toObjectSpace(cframe2)

    if p3.InvertBogey then
        cframe = cframe:inverse()
        goal = goal:inverse()
    end

    p3.BogeyMotorFront.C0 = p3.BogeyMotorFront.C0:lerp(cframe, 0.1)
    p3.BogeyMotorBack.C0 = p3.BogeyMotorBack.C0:lerp(goal, 0.1)
end

return {
    MakeCar = MakeCar,
    MoveCar = MoveCar,
    DestroyCar = function(p7)
        p7.Model:Destroy()

        return true
    end
}
