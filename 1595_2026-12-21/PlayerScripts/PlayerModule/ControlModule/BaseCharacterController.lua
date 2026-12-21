local CommonUtils = script.Parent.Parent:WaitForChild("CommonUtils")
local FlagUtil = require(CommonUtils:WaitForChild("FlagUtil"))
local ConnectionUtil = require(CommonUtils:WaitForChild("ConnectionUtil"))
local UserUpdateInputConnections = FlagUtil.getUserFlag("UserUpdateInputConnections")
local vector = Vector3.new()
local BaseCharacterController = {}

BaseCharacterController.__index = BaseCharacterController

function BaseCharacterController.new()
    local self = setmetatable({}, BaseCharacterController)

    self.enabled = false
    self.moveVector = vector
    self.moveVectorIsCameraRelative = true
    self.isJumping = false

    if UserUpdateInputConnections then
        self._connections = ConnectionUtil.new()
    end

    return self
end

function BaseCharacterController.OnRenderStepped(_: table, _: number)
    assert(not UserUpdateInputConnections)
end

function BaseCharacterController:GetMoveVector()
    return self.moveVector
end

function BaseCharacterController:IsMoveVectorCameraRelative()
    return self.moveVectorIsCameraRelative
end

function BaseCharacterController:GetIsJumping()
    return self.isJumping
end

function BaseCharacterController.Enable(_: table, _: boolean)
    error("BaseCharacterController:Enable must be overridden in derived classes and should not be called.")

    return false
end

return BaseCharacterController
