local LocalPlayer = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local Spring = require(ReplicatedStorage.Std.Spring)
local SimulatedPhysicsProjectile = require(ReplicatedStorage.Module.SimulatedPhysicsProjectile)
local DartDispenserConsts = require(script.Parent.DartDispenserConsts)
local random = Random.new()
local Folder = Instance.new("Folder")

Folder.Name = "Darts"
Folder.Parent = workspace

local DartDispenser = {}

DartDispenser.__index = DartDispenser

function DartDispenser.new(part)
    local self = {}

    setmetatable(self, DartDispenser)
    self._maid = Maid.new()

    local fireRemote = part:WaitForChild(DartDispenserConsts.FIRE_REMOTE_NAME)

    self._maid:GiveTask(fireRemote.OnClientEvent:Connect(function()
        self:_fire(part)
    end))
    self._damageRemote = part:WaitForChild(DartDispenserConsts.DAMAGE_REMOTE_NAME)

    return self
end

function DartDispenser._fire(self, part)
    local v1 = random:NextInteger(1, 1000000000)
    local v2 = ("update_%d"):format(v1)
    local v3 = ("part_%d"):format(v1)
    local v4 = part.CFrame * Vector3.new(0, 0, -part.Size.Z * 0.5)
    local clone = ReplicatedStorage.Resource.Robbery.Tomb:FindFirstChild("Arrow"):Clone()

    clone.Parent = Folder

    local PrimaryPart = clone.PrimaryPart

    self._maid[v3] = clone
    Audio.ObjectLocal(part, 6856219972, {
        Volume = 0.6,
        RollOffMaxDistance = 128
    })

    local simulatedPhysicsProjectile = SimulatedPhysicsProjectile.new(v4)

    function simulatedPhysicsProjectile.CollidableFunc(instance)
        return instance.Parent == LocalPlayer.Character or instance:IsA("Terrain")
    end

    simulatedPhysicsProjectile.IgnoreList = { Folder }
    simulatedPhysicsProjectile._GravityVector /= 20
    simulatedPhysicsProjectile.Velocity = part.CFrame.LookVector * 300

    local v5 = v4
    local LookVector2 = part.CFrame.LookVector
    local v6, v7, cross
    local spring = Spring.new(0, 0, 0.3, 30)
    local startTime = os.clock()

    self._maid[v2] = RunService.Heartbeat:Connect(function()
        if not v6 then
            local v8, v9, v10 = simulatedPhysicsProjectile:Step(simulatedPhysicsProjectile:_GetNow(), v5)
            local cframe = CFrame.new(v5, v8) * CFrame.new(0, 0, PrimaryPart.Size.Z * 0.5)
            local LookVector = cframe.LookVector

            if v9 then
                cross = LookVector2:Cross(LookVector)
                spring:Accelerate(20)

                local cframe2 = CFrame.new(v8, v8 + LookVector)

                cframe = cframe2 * CFrame.new(0, 0, PrimaryPart.Size.Z * 0.5)
                v6 = v10
                v7 = v10.CFrame:ToObjectSpace(cframe2)
                Audio.ObjectLocal(PrimaryPart, 6856219902, {
                    Volume = 0.6,
                    RollOffMaxDistance = 128
                })

                if v10:IsDescendantOf(LocalPlayer.Character) then
                    self._damageRemote:FireServer()
                end
            end

            clone:SetPrimaryPartCFrame(cframe)
            LookVector2 = LookVector
            v5 = v8
        else
            local v11, v12 = spring:Update()

            if math.abs(v11) < 0.001 and math.abs(v12) < 0.001 then
                self._maid[v2] = nil
                self._maid[v3] = nil

                return
            end

            local cframe = v6.CFrame * v7 * CFrame.fromAxisAngle(cross, v11) * CFrame.new(0, 0, PrimaryPart.Size.Z * 0.5)

            clone:SetPrimaryPartCFrame(cframe)
        end

        if os.clock() - startTime > 3 then
            self._maid[v2] = nil
            self._maid[v3] = nil
        end
    end)
end

function DartDispenser.Destroy(self)
    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
end

return DartDispenser
