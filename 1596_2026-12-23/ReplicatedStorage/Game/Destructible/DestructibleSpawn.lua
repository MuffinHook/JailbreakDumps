local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CurrentCamera = workspace.CurrentCamera
local Audio = require(ReplicatedStorage.Std.Audio)
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local RateLimiter = require(ReplicatedStorage.Std.RateLimiter)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local DestructibleConsts = require(script.Parent.DestructibleConsts)
local Folder = Instance.new("Folder")

Folder.Parent = workspace

local rateLimiter = RateLimiter.new(50)

local function getLaunchDirection(descendant, p2, p3)
    local v1 = (descendant.Position - p2) * Vector3.new(1, 0, 1)
    local Unit = v1.Magnitude > 0.01 and v1.Unit or Vector3.new(1, 0, 0)
    local v2 = p3 * Vector3.new(1, 0, 1)

    if v2.Magnitude < 1 then
        return Unit
    end

    local v3 = v2.Unit + Unit * 0.35

    return v3.Magnitude > 0.01 and v3.Unit or Unit
end

local function launchPart(descendant, unit, p4, p5)
    descendant.AssemblyLinearVelocity = unit * p4 + Vector3.new(0, 1, 0) * p4 * DestructibleConsts.HIT_LIFT_SCALE

    local Size = descendant.Size
    local v4 = math.min(p4 / math.max(Size.X, Size.Y, Size.Z), DestructibleConsts.HIT_MAX_SPIN)
    local v5 = descendant.Position.Y - p5.Y
    local v6 = if Size.Y * 0.25 < v5 then -1 else 1

    descendant.AssemblyAngularVelocity = (Vector3.new(0, 1, 0)):Cross(unit) * v4 * v6 + Vector3.new(0, 1, 0) * v4 * (math.random() - 0.5)
end

local DestructibleSpawn = {}

DestructibleSpawn.__index = DestructibleSpawn

function DestructibleSpawn.new(obj)
    local self = {}

    setmetatable(self, DestructibleSpawn)
    self._obj = obj
    self._objName = obj.Name
    self._maid = Maid.new()
    self:_setup(obj, self._maid)

    return self
end

function DestructibleSpawn.GetOnHitSignal(self)
    if not self._onHitSignal then
        self._onHitSignal = Signal.new()
        self._maid:GiveTask(self._onHitSignal)
    end

    return self._onHitSignal
end

function DestructibleSpawn.GetInst(self)
    return self._instValue.Value
end

function DestructibleSpawn.GetPrefab(self)
    return ReplicatedStorage:FindFirstChild(DestructibleConsts.PREFAB_FOLDER_NAME):FindFirstChild(self._objName)
end

function DestructibleSpawn._setup(self, parent, maid)
    local instanceValue = parent:FindFirstChild(DestructibleConsts.INSTANCE_VALUE_NAME)

    if not instanceValue then
        instanceValue = Instance.new("ObjectValue")
        instanceValue.Name = DestructibleConsts.INSTANCE_VALUE_NAME
        instanceValue.Value = nil
        instanceValue.Parent = parent
    end

    self._instValue = instanceValue
    self._wasTouched = false
    maid:GiveTask(RxInstanceUtils.observeOneChildNamed(parent, DestructibleConsts.BROADCAST_COLLIDE_REMOTE_NAME, function(broadcastCollideRemote, maid)
        self._broadcastCollideRemote = broadcastCollideRemote
        maid:GiveTask(broadcastCollideRemote.OnClientEvent:Connect(function(p10, p11)
            if not self._wasTouched then
                self:_handleHitPosition(p10, p11 or Vector3.new(0, 0, 0))
            end
        end))
    end))
    maid:GiveTask(instanceValue.Changed:Connect(function()
        self:_handleInst()
    end))
    maid:GiveTask(function()
        local Value = instanceValue.Value

        if Value then
            Value:Destroy()
        end
    end)
    self:_handleInst()
end

function DestructibleSpawn._handleHitPosition(self, p13, p14)
    local Value = self._instValue.Value

    if not Value then
        return
    end

    self._wasTouched = true

    if self._onHitSignal then
        self._onHitSignal:Fire()
    end

    local PrimaryPart = Value.PrimaryPart

    PrimaryPart.Anchored = false

    local v7 = (p13 + PrimaryPart.Position) * 0.5
    local direction = (PrimaryPart.Position - p13).Unit
    local Part = Instance.new("Part")

    Part.Name = "CrashParticles"
    Part.Transparency = 1
    Part.Anchored = true
    Part.CanCollide = false
    Part.CFrame = CFrame.lookAt(v7, v7 + direction)
    Part.Size = Vector3.new(4, 1, 1)
    Part.Parent = workspace

    local clone = ReplicatedStorage.Resource.CrashParticle:Clone()

    clone.Parent = Part
    clone:Emit(10)
    Debris:AddItem(Part, 5)
    Audio.ObjectLocal(PrimaryPart, 7018764077, {
        Volume = 0.15,
        RollOffMaxDistance = 128,
        PlaybackSpeed = math.random() * 0.1 + 0.95
    })
    Value:BreakJoints()

    local v8 = (PrimaryPart.Position - p13) * Vector3.new(1, 0, 1)
    local Unit = v8.Magnitude > 0.01 and v8.Unit or Vector3.new(1, 0, 0)
    local v9 = p14 * Vector3.new(1, 0, 1)
    local Unit2

    if v9.Magnitude < 1 then
        Unit2 = Unit
    else
        local v11 = v9.Unit + Unit * 0.35

        Unit2 = v11.Magnitude > 0.01 and v11.Unit or Unit
    end

    local v10 = math.clamp(
        p14.Magnitude * DestructibleConsts.HIT_SPEED_SCALE,
        DestructibleConsts.HIT_MIN_SPEED,
        DestructibleConsts.HIT_MAX_SPEED
    )

    for _, descendant in Value:GetDescendants() do
        if descendant:IsA("BasePart") and not descendant.Anchored then
            launchPart(
                descendant,
                Unit2,
                v10 * (if descendant ~= PrimaryPart then math.lerp(DestructibleConsts.HIT_SECONDARY_SCALE_MIN, DestructibleConsts.HIT_SECONDARY_SCALE_MAX, math.random()) else 1),
                p13
            )
        end
    end

    task.wait(DestructibleConsts.DURATION)
    Value:Destroy()
end

function DestructibleSpawn._handleInst(self)
    debug.profilebegin("DestructibleSpawn.handleInst")

    local _instValue = self._instValue
    local _obj = self._obj
    local _maid = self._maid
    local Value = _instValue.Value

    if not rateLimiter:CanUseBudget(1) then
        return
    end

    local distance = (CurrentCamera.CFrame.p - _obj.Value.p).Magnitude

    if not Value and distance < DestructibleConsts.MAX_DIST_TO_LOAD then
        rateLimiter:UseBudget(1)

        local maid = Maid.new()

        _maid._instMaid = maid
        maid:GiveTask(function()
            self._wasTouched = false
        end)

        local clone = ReplicatedStorage:FindFirstChild(DestructibleConsts.PREFAB_FOLDER_NAME):FindFirstChild(_obj.Name):Clone()

        clone:SetPrimaryPartCFrame(_obj.Value)
        clone.Parent = Folder
        _instValue.Value = clone
        maid:GiveTask(clone.PrimaryPart.Touched:Connect(function(hit)
            if hit:IsDescendantOf(Folder)
                or not hit:IsDescendantOf(workspace:FindFirstChild("Vehicles"))
                or self._wasTouched then
                return
            end

            self._wasTouched = true

            local Position = hit.Position
            local AssemblyLinearVelocity = hit.AssemblyLinearVelocity

            self._broadcastCollideRemote:FireServer(Position, AssemblyLinearVelocity)
            self:_handleHitPosition(Position, AssemblyLinearVelocity)
        end))
        maid:GiveTask(clone.AncestryChanged:Connect(function(_, parent)
            if not parent then
                _instValue.Value = nil
            end
        end))
    elseif Value and DestructibleConsts.MAX_DIST_TO_LOAD < distance then
        rateLimiter:UseBudget(1)
        Value:Destroy()
    end

    debug.profileend()
end

DestructibleSpawn.Update = DestructibleSpawn._handleInst

function DestructibleSpawn.Destroy(self)
    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
    setmetatable(self, nil)
end

return DestructibleSpawn
