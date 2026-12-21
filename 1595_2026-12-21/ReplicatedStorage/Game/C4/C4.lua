local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(script.Parent.C4Utils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
require(ReplicatedStorage.Game.CamShaker.CamShaker)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Promise = require(ReplicatedStorage.Std.Promise)
local C4Consts = require(script.Parent.C4Consts)

local function closestPointToPart(position, part1)
    local CFrame = part1.CFrame
    local localPoint = CFrame:PointToObjectSpace(position)

    return CFrame * Vector3.new(
        math.clamp(localPoint.X, -part1.Size.X * 0.5, part1.Size.X * 0.5),
        math.clamp(localPoint.Y, -part1.Size.Y * 0.5, part1.Size.Y * 0.5),
        (math.clamp(localPoint.Z, -part1.Size.Z * 0.5, part1.Size.Z * 0.5))
    )
end

local C4 = {}

C4.__index = C4
C4.__ClassName = "C4"
setmetatable(C4, BaseObject)

function C4.new(obj)
    local self = BaseObject.new(obj)

    setmetatable(self, C4)
    self._maid = Maid.new()
    self.maid = self._maid
    self._obj = obj
    self.obj = obj
    self._stickRemote = obj:WaitForChild(C4Consts.STICK_REMOTE_NAME)
    self._detonateRemote = obj:WaitForChild(C4Consts.DETONATE_REMOTE_NAME)
    self._stuckValue = obj:WaitForChild(C4Consts.STUCK_VALUE_NAME)
    self._maid:GiveTask(self._stuckValue:GetPropertyChangedSignal("Value"):Connect(function()
        if self._stuckValue.Value then
            Audio.ObjectLocal(self._obj.PrimaryPart, 6036721389, {
                TimePosition = 0.1
            })
            Audio.ObjectLocal(self._obj.PrimaryPart, 6036730402, {
                RollOffMaxDistance = 24,
                RollOffMinDistance = 8,
                Volume = 0.3,
                Looped = true
            })
        end
    end))
    self._creatorIdValue = obj:WaitForChild(C4Consts.CREATOR_ID_VALUE_NAME)
    self._detonatedValue = obj:WaitForChild(C4Consts.DETONATED_VALUE_NAME)
    self._locallyDetonated = false

    return self
end

function C4.GetStuck(self)
    return self._locallyStuck or self._stuckValue.Value
end

function C4.GetCreator(self)
    local Value = self._creatorIdValue.Value

    return (Players:GetPlayerByUserId(Value))
end

function C4.Detonate(self, p5)
    self._detonateRemote:FireServer(p5)
    self._locallyDetonated = true
    Promise.delay(1):andThen(function()
        self._locallyDetonated = self._detonatedValue.Value
    end)
end

function C4.GetDetonated(self)
    return self._locallyDetonated or self._detonatedValue.Value
end

function C4.SetVelocity(self, velocity)
    assert(velocity ~= nil)
    self._obj.PrimaryPart.Velocity = velocity
end

function C4.SetRotVelocity(self, rotVelocity)
    assert(rotVelocity ~= nil)
    self._obj.PrimaryPart.RotVelocity = rotVelocity
end

function C4.IsListening(self)
    return self._maid.attach ~= nil
end

function C4.ListenForAttach(self)
    if not self:GetStuck() then
        self._maid.attach = self._obj.PrimaryPart.Touched:Connect(function(part1)
            if part1:IsDescendantOf(self._obj)
                or LocalPlayer.Character and part1:IsDescendantOf(LocalPlayer.Character)
                or not part1.CanCollide then
                return
            end

            self._locallyStuck = true
            self._maid.attach = nil
            Promise.delay(1):andThen(function()
                self._locallyStuck = self._stuckValue.Value
            end)

            local raycastParams = RaycastParams.new()

            raycastParams.FilterDescendantsInstances = { part1 }
            raycastParams.FilterType = Enum.RaycastFilterType.Whitelist

            local PrimaryPart = self._obj.PrimaryPart
            local v1 = closestPointToPart(PrimaryPart.Position, part1) - PrimaryPart.Position
            local raycastResult = workspace:Raycast(PrimaryPart.Position - v1.Unit * 5, v1.Unit * 10, raycastParams)

            if raycastResult then
                PrimaryPart.CFrame = CFrame.new(Vector3.new(), raycastResult.Normal) * CFrame.Angles(
                    0,
                    0,
                    math.random() * 2 * 3.141592653589793
                ) + raycastResult.Position
            end

            local v2 = PrimaryPart.CFrame:ToObjectSpace(part1.CFrame)
            local Anchored = part1.Anchored

            if Anchored then
                for _, player in ipairs(Players:GetPlayers()) do
                    if part1:IsDescendantOf(player.Character) then
                        Anchored = false
                        break
                    end
                end
            end

            if Anchored then
                PrimaryPart.Anchored = true
            else
                assert(not self._tempJoint)

                local WeldConstraint = Instance.new("WeldConstraint")

                WeldConstraint.Name = C4Consts.TEMP_WELD_NAME
                WeldConstraint.Part0 = PrimaryPart
                WeldConstraint.Part1 = part1
                WeldConstraint.Parent = PrimaryPart
                Promise.delay(0.1):andThen(function()
                    WeldConstraint:Destroy()
                end)
            end

            self._stickRemote:FireServer(part1, v2)
        end)
    end
end

return C4
