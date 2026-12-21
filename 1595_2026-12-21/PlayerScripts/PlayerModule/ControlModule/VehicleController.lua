local ContextActionService = game:GetService("ContextActionService")
local VehicleController = {}

VehicleController.__index = VehicleController

function VehicleController.new(controlActionPriority)
    local self = setmetatable({}, VehicleController)

    self.CONTROL_ACTION_PRIORITY = controlActionPriority
    self.enabled = false
    self.vehicleSeat = nil
    self.throttle = 0
    self.steer = 0
    self.acceleration = 0
    self.decceleration = 0
    self.turningRight = 0
    self.turningLeft = 0
    self.vehicleMoveVector = Vector3.new(0, 0, 0)
    self.autoPilot = {}
    self.autoPilot.MaxSpeed = 0
    self.autoPilot.MaxSteeringAngle = 0

    return self
end

function VehicleController:BindContextActions()
    ContextActionService:BindActionAtPriority("throttleAccel", function(actionName, inputState, inputObject)
        self:OnThrottleAccel(actionName, inputState, inputObject)

        return Enum.ContextActionResult.Pass
    end, false, self.CONTROL_ACTION_PRIORITY, Enum.KeyCode.ButtonR2)
    ContextActionService:BindActionAtPriority("throttleDeccel", function(actionName, inputState, inputObject)
        self:OnThrottleDeccel(actionName, inputState, inputObject)

        return Enum.ContextActionResult.Pass
    end, false, self.CONTROL_ACTION_PRIORITY, Enum.KeyCode.ButtonL2)
    ContextActionService:BindActionAtPriority("arrowSteerRight", function(actionName, inputState, inputObject)
        self:OnSteerRight(actionName, inputState, inputObject)

        return Enum.ContextActionResult.Pass
    end, false, self.CONTROL_ACTION_PRIORITY, Enum.KeyCode.Right)
    ContextActionService:BindActionAtPriority("arrowSteerLeft", function(actionName, inputState, inputObject)
        self:OnSteerLeft(actionName, inputState, inputObject)

        return Enum.ContextActionResult.Pass
    end, false, self.CONTROL_ACTION_PRIORITY, Enum.KeyCode.Left)
end

function VehicleController:Enable(enabled: boolean, vehicleSeat)
    if enabled == self.enabled and vehicleSeat == self.vehicleSeat then
        return
    end

    self.enabled = enabled
    self.vehicleMoveVector = Vector3.new(0, 0, 0)

    if enabled then
        if vehicleSeat then
            self.vehicleSeat = vehicleSeat
            self:SetupAutoPilot()
            self:BindContextActions()
        end
    else
        ContextActionService:UnbindAction("throttleAccel")
        ContextActionService:UnbindAction("throttleDeccel")
        ContextActionService:UnbindAction("arrowSteerRight")
        ContextActionService:UnbindAction("arrowSteerLeft")
        self.vehicleSeat = nil
    end
end

function VehicleController:OnThrottleAccel(_, userInputState, _)
    if userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
        self.acceleration = 0
    else
        self.acceleration = -1
    end

    self.throttle = self.acceleration + self.decceleration
end

function VehicleController:OnThrottleDeccel(_, userInputState, _)
    if userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
        self.decceleration = 0
    else
        self.decceleration = 1
    end

    self.throttle = self.acceleration + self.decceleration
end

function VehicleController:OnSteerRight(_, userInputState, _)
    if userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
        self.turningRight = 0
    else
        self.turningRight = 1
    end

    self.steer = self.turningRight + self.turningLeft
end

function VehicleController:OnSteerLeft(_, userInputState, _)
    if userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
        self.turningLeft = 0
    else
        self.turningLeft = -1
    end

    self.steer = self.turningRight + self.turningLeft
end

function VehicleController:Update(vector: vector, p16: boolean, p17: boolean)
    if not self.vehicleSeat then
        return vector, false
    end

    if p16 then
        vector += Vector3.new(self.steer, 0, self.throttle)

        if p17 then
        end

        self.vehicleSeat.ThrottleFloat = -vector.Z
        self.vehicleSeat.SteerFloat = vector.X

        return vector, true
    end

    local localVector = self.vehicleSeat.Occupant.RootPart.CFrame:VectorToObjectSpace(vector)

    self.vehicleSeat.ThrottleFloat = self:ComputeThrottle(localVector)
    self.vehicleSeat.SteerFloat = self:ComputeSteer(localVector)

    return Vector3.new(0, 0, 0), true
end

function VehicleController.ComputeThrottle(self, vector)
    if vector ~= Vector3.new(0, 0, 0) then
        return -vector.Z
    end

    return 0
end

function VehicleController:ComputeSteer(vector)
    if vector ~= Vector3.new(0, 0, 0) then
        return -math.atan2(-vector.x, -vector.z) * 57.29577951308232 / self.autoPilot.MaxSteeringAngle
    end

    return 0
end

function VehicleController:SetupAutoPilot()
    self.autoPilot.MaxSpeed = self.vehicleSeat.MaxSpeed
    self.autoPilot.MaxSteeringAngle = 35
end

return VehicleController
