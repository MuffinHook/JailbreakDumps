local CurrentCamera = workspace.CurrentCamera
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Time = require(ReplicatedStorage.Module.Time)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local Audio = require(ReplicatedStorage.Std.Audio)
local Turret = require(ReplicatedStorage.Turret2.Turret)
local CargoShipShared = require(script.Parent.CargoShipShared)
local vector = Vector3.new()

local function GetHumanoid(player)
    local Character = player.Character

    if Character == nil then
        return nil
    end

    return Character:FindFirstChild("Humanoid")
end

local function GetRootPart(player)
    local Character = player.Character
    local Humanoid = if Character == nil then nil else Character:FindFirstChild("Humanoid")

    return if Humanoid ~= nil then Humanoid.RootPart else nil
end

local CargoShip = {}

CargoShip.__index = CargoShip

function CargoShip.new(model)
    assert(model ~= nil)

    local self = {}

    setmetatable(self, CargoShip)
    RxInstanceUtils.yieldForProperty(model, "PrimaryPart")
    self.Model = model
    self.Maid = Maid.new()
    self.ListTurret = { Turret.new(self.Model.TurretFront), (Turret.new(self.Model.TurretBack)) }
    self.Path = CargoShipShared.GetPath()
    self._cargoShipIdObj = model:WaitForChild("CargoShipId")

    local CargoShipBornAt = model:WaitForChild("CargoShipBornAt")

    self.BornAt = CargoShipBornAt.Value
    self.Maid:GiveTask(CargoShipBornAt.Changed:Connect(function()
        self.BornAt = CargoShipBornAt.Value
    end))

    local v1 = self.Path.ApproxLength / CargoShipShared.Speed

    self.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        local NowSync = Time.GetNowSync()
        local v3 = (NowSync - self.BornAt) / v1

        if v3 > 1 then
            v3 = 1
        end

        self.SwayZ = math.cos(NowSync * 1.8) * 0.15
        self.SwayX = math.sin(NowSync * 1.5) * 0.1

        local v4 = self.Path.ApproxLength * v3
        local WorldPosition, WorldPosition2 = self.Path:GetWorldPositionAt(v4)
        local v5 = CFrame.Angles(0, 0, self.SwayZ * 3.141592653589793 * 0.05) * CFrame.Angles(
            self.SwayX * 3.141592653589793 * 0.05,
            0,
            0
        )

        self:SetPrimaryPartCFrame(CFrame.new(vector, WorldPosition2) * v5 + WorldPosition)
    end))

    local v2

    local function ChooseNextHorn()
        assert(true)
        v2 = tick() + 60 * (1 + math.random() * 1)
    end

    assert(true)
    v2 = tick() + 60 * (1 + math.random() * 1)
    self.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        if self.Model:IsDescendantOf(workspace) == false then
            self:Destroy()
        else
            for _, turret in ipairs(self.ListTurret) do
                if turret.TargetUserId ~= nil then
                    local Player = Players:GetPlayerByUserId(turret.TargetUserId)

                    if Player ~= nil then
                        local Character = Player.Character
                        local Humanoid = if Character == nil then nil else Character:FindFirstChild("Humanoid")
                        local RootPart = if Humanoid == nil then nil else Humanoid.RootPart

                        if RootPart ~= nil then
                            turret:PointAt(RootPart.Position)
                            turret:Update()
                        end
                    end
                end
            end

            if v2 < tick() then
                assert(true)
                v2 = tick() + 60 * (1 + math.random() * 1)
                self:FireHorn()
            end
        end
    end))
    self:FireHorn()
    Audio.ObjectLocal(self.Model.PrimaryPart, 5144228425, {
        Looped = true,
        Volume = 1,
        MaxDistance = 512,
        EmitterSize = 128
    })
    self:ListenForFirstPickup()

    return self
end

function CargoShip.GetId(self)
    return self._cargoShipIdObj.Value
end

function CargoShip.FireHorn(self)
    Audio.ObjectLocal(self.Model.PrimaryPart, 5128574531, {
        MaxDistance = 4000,
        EmitterSize = 256,
        Volume = 1,
        RollOffMode = Enum.RollOffMode.Linear
    })
end

function CargoShip.ListenForFirstPickup(self)
    local connection

    connection = self.Model.ChildAdded:Connect(function(child)
        if child.Name == "HasFirstRobbed" then
            connection:Disconnect()
            Audio.ObjectLocal(self.Model.PrimaryPart, 5136785479, {
                Looped = true,
                Volume = 1,
                MaxDistance = 1024,
                EmitterSize = 64
            })
        end
    end)
end

function CargoShip.SetTurretSeek(self, p6)
    for _, turret in ipairs(self.ListTurret) do
        turret.TargetUserId = p6[turret.Model.Name]
    end
end

function CargoShip.SetPrimaryPartCFrame(self, cframe)
    local v6 = false
    local Character = LocalPlayer.Character
    local Humanoid = if Character == nil then nil else Character:FindFirstChild("Humanoid")
    local RootPart = if Humanoid == nil then nil else Humanoid.RootPart

    if RootPart then
        local CFrame = RootPart.CFrame
        local hit = RayCast.RayIgnoreNonCollide(CFrame.p, -CFrame.UpVector, 16, RootPart.Parent)

        if hit and hit:IsDescendantOf(self.Model) then
            v6 = true
        end
    end

    local CFrame = self.Model.PrimaryPart.CFrame

    self.Model.PrimaryPart.CFrame = cframe

    if v6 then
        local v7 = cframe * CFrame:Inverse()

        RootPart.CFrame = v7 * RootPart.CFrame

        local v8 = CurrentCamera.CFrame:ToObjectSpace(CurrentCamera.Focus)

        CurrentCamera.CFrame = CurrentCamera.CFrame * v8 * (v7 - v7.p) * v8:Inverse()
    end
end

function CargoShip.Destroy(self)
    self.Maid:Destroy()
    self.Maid = nil
end

return CargoShip
