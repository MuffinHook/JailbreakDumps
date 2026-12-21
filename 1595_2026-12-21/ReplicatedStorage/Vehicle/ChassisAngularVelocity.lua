local RunService = game:GetService("RunService")
local ChassisAngularVelocity = {}

ChassisAngularVelocity.__index = ChassisAngularVelocity

function ChassisAngularVelocity.new(part, name: string)
    local Attachment = Instance.new("Attachment")

    Attachment.Name = name
    Attachment.CFrame = CFrame.fromMatrix(Vector3.new(0, 0, 0), Vector3.new(0, 0, -1), Vector3.new(0, 1, 0))

    local AlignOrientation = Instance.new("AlignOrientation")

    AlignOrientation.Name = "Yaw"
    AlignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    AlignOrientation.AlignType = Enum.AlignType.PrimaryAxisPerpendicular
    AlignOrientation.Attachment0 = Attachment
    AlignOrientation.Responsiveness = 200
    AlignOrientation.Enabled = false
    AlignOrientation.Parent = Attachment

    local AngularVelocity = Instance.new("AngularVelocity")

    AngularVelocity.Name = "Air"
    AngularVelocity.Attachment0 = Attachment
    AngularVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    AngularVelocity.Enabled = false
    AngularVelocity.Parent = Attachment
    Attachment.Parent = part

    local self = setmetatable({
        MaxTorque = Vector3.new(0, 0, 0),
        AngularVelocity = Vector3.new(0, 0, 0),
        _part = part,
        _attachment = Attachment,
        _yaw = AlignOrientation,
        _air = AngularVelocity
    }, ChassisAngularVelocity)

    self._connection = RunService.PreSimulation:Connect(function()
        self:_update()
    end)

    return self
end

function ChassisAngularVelocity:_update()
    local MaxTorque = self.MaxTorque
    local AngularVelocity = self.AngularVelocity
    local _yaw = self._yaw
    local _air = self._air
    local maxTorque = math.max(MaxTorque.X, MaxTorque.Z)

    if maxTorque > 0 then
        _yaw.Enabled = false
        _air.MaxTorque = maxTorque
        _air.AngularVelocity = AngularVelocity
        _air.Enabled = true

        return
    end

    _air.Enabled = false

    local LookVector = self._part.CFrame.LookVector
    local vector = Vector3.new(LookVector.X, 0, LookVector.Z)

    if not (MaxTorque.Y > 0) or vector.Magnitude < 0.001 then
        _yaw.Enabled = false

        return
    end

    local Y = AngularVelocity.Y

    if Y ~= Y then
        Y = 0
    end

    local v1 = if Y >= 0 then 0.7853981633974483 else -0.7853981633974483
    local worldVector = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), v1):VectorToWorldSpace(vector.Unit)

    _yaw.CFrame = CFrame.fromMatrix(
        Vector3.new(0, 0, 0),
        (Vector3.new(0, 1, 0)):Cross(worldVector),
        Vector3.new(0, 1, 0)
    )
    _yaw.MaxTorque = MaxTorque.Y
    _yaw.MaxAngularVelocity = math.abs(Y)
    _yaw.Enabled = true
end

function ChassisAngularVelocity:Destroy()
    self._connection:Disconnect()
    self._attachment:Destroy()
end

return ChassisAngularVelocity
