local DoorConsts = require(script.Parent.DoorConsts)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Joint = require(ReplicatedStorage.Std.Joint)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Players = game:GetService("Players")
local DoorUtils = {}

function DoorUtils.setup(parent, p1)
    local PrimaryPart = parent.PrimaryPart

    if not PrimaryPart then
        error("Missing PrimaryPart for door: " .. parent:GetFullName())
    end

    local Part = Instance.new("Part")

    Part.Size = Vector3.new(1, 1, 1)
    Part.Anchored = true
    Part.CFrame = PrimaryPart.CFrame
    Part.CanCollide = false
    Part.Transparency = 1

    local Model = Instance.new("Model")

    Model.PrimaryPart = PrimaryPart
    Model.Name = DoorConsts.INNER_MODEL_NAME

    for _, child in ipairs(parent:GetChildren()) do
        if not child:IsA("BasePart") and not child:IsA("Model") then
            task.delay(3, function()
                local v1 = false

                if RunService:IsServer() then
                    local v2 = TableUtils.map(Players:GetPlayers(), function(player)
                        return player.UserId
                    end)

                    if table.find(v2, 2025110) or table.find(v2, 25881764) then
                        v1 = true
                    end
                elseif Players.LocalPlayer.UserId == 2025110 or Players.LocalPlayer.UserId == 25881764 then
                    v1 = true
                end

                if v1 then
                    warn("ONLY SHOWN FOR ALEX: [Door2] Not recommended to have non-basepart in Door model: " .. child.ClassName .. " @ " .. child:GetFullName())
                end
            end)
        end

        child.Parent = Model
    end

    Model.Parent = parent
    Part.Parent = parent
    parent.PrimaryPart = Part

    if p1 then
        Joint.WeldAllTo(Model, PrimaryPart)

        local v3 = Joint.BlankMotor(PrimaryPart, Part)

        v3.Name = DoorConsts.MOTOR_OBJ_NAME
        v3.Parent = Part
    end

    return Model
end

function DoorUtils.getOpen(door)
    return door:GetAttribute(DoorConsts.OPEN_ATTR_NAME)
end

function DoorUtils.setOpen(door, open)
    assert(open ~= nil)
    door:SetAttribute(DoorConsts.OPEN_ATTR_NAME, open)
end

function DoorUtils.getPctOpen(door)
    return door:GetAttribute(DoorConsts.PCT_OPEN_ATTR_NAME)
end

function DoorUtils.setPctOpen(door, pctOpen)
    assert(pctOpen ~= nil, "missing pctOpen")
    door:SetAttribute(DoorConsts.PCT_OPEN_ATTR_NAME, pctOpen)
end

function DoorUtils.getDoorOpenChangedSignal(door)
    return door:GetAttributeChangedSignal(DoorConsts.OPEN_ATTR_NAME)
end

function DoorUtils.getDoorPctOpenChangedSignal(door)
    return door:GetAttributeChangedSignal(DoorConsts.PCT_OPEN_ATTR_NAME)
end

function DoorUtils.getDuration(door)
    return door:GetAttribute(DoorConsts.DURATION_ATTR_NAME)
end

function DoorUtils.setDuration(door, duration)
    assert(duration ~= nil)
    door:SetAttribute(DoorConsts.DURATION_ATTR_NAME, duration)
end

function DoorUtils.getShouldSwing(door)
    return door:GetAttribute(DoorConsts.SHOULD_SWING_ATTR_NAME)
end

function DoorUtils.setShouldSwing(door, shouldSwing)
    assert(shouldSwing ~= nil)
    door:SetAttribute(DoorConsts.SHOULD_SWING_ATTR_NAME, shouldSwing)
end

function DoorUtils.getMaxAngle(door)
    return door:GetAttribute(DoorConsts.MAX_ANGLE_ATTR_NAME)
end

function DoorUtils.setMaxAngle(door, maxAngle)
    assert(maxAngle ~= nil)
    door:SetAttribute(DoorConsts.MAX_ANGLE_ATTR_NAME, maxAngle)
end

function DoorUtils.getInnerModel(instance)
    return instance:FindFirstChild(DoorConsts.INNER_MODEL_NAME)
end

function DoorUtils.promiseInnerModel(p2)
    return waitForChild(p2, DoorConsts.INNER_MODEL_NAME, 10)
end

function DoorUtils.setValueRaw(primaryPart, innerModel, motorObj, shouldSwing, value)
    local c1 = if shouldSwing then CFrame.Angles(0, value, 0) else CFrame.new(value, 0, 0)

    if motorObj then
        motorObj.C1 = c1
    else
        innerModel:PivotTo(primaryPart.CFrame * c1)
    end
end

function DoorUtils.setValue(model, value)
    local PrimaryPart = model.PrimaryPart
    local innerModel = model:FindFirstChild(DoorConsts.INNER_MODEL_NAME)
    local shouldSwing = model:GetAttribute(DoorConsts.SHOULD_SWING_ATTR_NAME)
    local motorObj = PrimaryPart:FindFirstChild(DoorConsts.MOTOR_OBJ_NAME)

    DoorUtils.setValueRaw(PrimaryPart, innerModel, motorObj, shouldSwing, value)
end

function DoorUtils.setFreezeStateOnServer(door, freezeStateOnServer)
    door:SetAttribute(DoorConsts.FREEZE_SERVER_STATE_ATTR_NAME, freezeStateOnServer)
end

function DoorUtils.setSnapStateOnServer(door, snapStateOnServer)
    door:SetAttribute(DoorConsts.SNAP_SERVER_STATE_ATTR_NAME, snapStateOnServer)
end

function DoorUtils.setEasingDirection(door, p3)
    assert(door ~= nil)
    assert(typeof(p3) == "EnumItem")
    door:SetAttribute(DoorConsts.EASING_DIRECTION_ATTR_NAME, p3.Name)
end

function DoorUtils.setEasingStyle(door, p4)
    assert(door ~= nil)
    assert(typeof(p4) == "EnumItem")
    door:SetAttribute(DoorConsts.EASING_STYLE_ATTR_NAME, p4.Name)
end

return DoorUtils
