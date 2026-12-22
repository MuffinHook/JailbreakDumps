local LocalPlayer = game:GetService("Players").LocalPlayer
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local Silo = require(ReplicatedStorage.Game.Silo)
require(ReplicatedStorage.Std.Signal)
local Audio = require(ReplicatedStorage.Std.Audio)
local MinimapService = require(ReplicatedStorage.App.MinimapService)
local Interval = require(ReplicatedStorage.Std.Interval)
local CargoShip = require(script.Parent.CargoShip)

local function GetRootPart()
    local Character = LocalPlayer.Character

    if Character == nil then
        return nil
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    return if Humanoid ~= nil then Humanoid.RootPart else nil
end

local t1 = {}

t1.__index = t1
setmetatable(t1, Silo)

function t1.new(cargoDepotDoor)
    local self = Silo.new(cargoDepotDoor)

    setmetatable(self, t1)
    self.BayMaid = Maid.new()
    self._door1Part = self.Model:WaitForChild("Door1")
    self._door2Part = self.Model:WaitForChild("Door2")
    self.Size = self._door1Part.Size
    self.BayMaid:GiveTask(Interval.every(0.5):Connect(function()
        local Character = LocalPlayer.Character

        if Character ~= nil then
            local Humanoid = Character:FindFirstChild("Humanoid")

            if Humanoid ~= nil then
                local RootPart = Humanoid.RootPart

                if RootPart ~= nil then
                    local v1 = (RootPart.Position - self.Model.Door1.Position).Magnitude < 128

                    if v1 ~= self.IsOpen then
                        if v1 then
                            self:Open(2)
                        else
                            self:Close(2)
                        end
                    end
                end
            end
        end
    end))

    return self
end

function t1.SetDoorOpen(self, doorOpen)
    local _door1Part = self._door1Part
    local v2 = -self.Size.Z * doorOpen

    _door1Part.Size = Vector3.new(self.Size.X, self.Size.Y, self.Size.Z + v2)
    _door1Part.CFrame = self.Door1CF * CFrame.new(0, 0, v2 * 0.5)

    local _door2Part = self._door2Part
    local v3 = -self.Size.Z * doorOpen

    _door2Part.Size = Vector3.new(self.Size.X, self.Size.Y, self.Size.Z + v3)
    _door2Part.CFrame = self.Door2CF * CFrame.new(0, 0, v3 * 0.5)
end

function t1.Destroy(self)
    self:SetDoorOpen(0)
    Silo.Destroy(self)
    self.BayMaid:DoCleaning()
    self.BayMaid = nil
end

local CargoShip2 = Binder.new("CargoShip", CargoShip)

return {
    Init = function(p3)
        local Event = p3.Event
        local em = p3.em

        local function OnRocketExploded(p4)
            local Character = LocalPlayer.Character
            local RootPart

            if Character == nil then
                RootPart = nil
            else
                local Humanoid = Character:FindFirstChild("Humanoid")

                RootPart = if Humanoid == nil then nil else Humanoid.RootPart
            end

            if RootPart == nil then
                return
            end

            if (p4 - RootPart.Position).Magnitude < 64 then
                -- decoded: "nhux3rcq"
                Event:FireServer(
                    "n" .. ("ze5x3xuhso"):sub(5, 8):reverse() .. "" .. "" .. ("k0ri"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("nwucx"):sub(4, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "q",
                    p4
                )
            end
        end

        CargoShip2:GetClassAddedSignal():Connect(function(p5)
            for _, turret in ipairs(p5.ListTurret) do
                turret.Maid:GiveTask(turret.RocketWorld.OnRocketExploded:Connect(OnRocketExploded))
            end
        end)
        CargoShip2:Start()

        function em.p1tbbw5x(p6, turretSeek)
            for _, v5 in CargoShip2:GetAll() do
                if v5:GetId() == p6 then
                    v5:SetTurretSeek(turretSeek)
                end
            end
        end

        local v4

        local function AddedFun(cargoDepotDoor)
            assert(v4 == nil, "Cargo bay already exists!")
            v4 = t1.new(cargoDepotDoor)
        end

        local function RemovedFun()
            assert(v4 ~= nil, "Cargo bay already destroyed!")
            v4:Destroy()
            v4 = nil
        end

        for _, cargoDepotDoor in ipairs(CollectionService:GetTagged("CargoDepotDoor")) do
            assert(v4 == nil, "Cargo bay already exists!")
            v4 = t1.new(cargoDepotDoor)
        end

        CollectionService:GetInstanceAddedSignal("CargoDepotDoor"):Connect(AddedFun)
        CollectionService:GetInstanceRemovedSignal("CargoDepotDoor"):Connect(RemovedFun)

        local sound, connection

        function em.rzf5ymrs(p7)
            if connection ~= nil then
                connection:Disconnect()
                connection = nil
            end

            if p7 then
                if sound == nil then
                    sound = Audio.ObjectLocal(LocalPlayer.PlayerGui, 1837327837, {
                        Looped = true,
                        Volume = 0
                    })
                    sound.SoundGroup = game.SoundService.RobberyMusic
                end

                connection = Audio.FadeTo(sound, 0.7, 2, function()
                    connection = nil
                end)
            else
                connection = Audio.FadeTo(sound, 0, 4, function()
                    sound:Destroy()
                    sound = nil
                    connection = nil
                end)
            end
        end

        function em.k1bq0ohy(p8)
            if p8 then
                if v4 ~= nil then
                    local position = (v4.Door1CF.p + v4.Door2CF.p) * 0.5

                    MinimapService.addWaypoint({
                        name = "CargoShip",
                        priority = 1000,
                        minDist = 0,
                        position = position
                    })
                end
            else
                MinimapService.removeWaypointByName("CargoShip")
            end
        end

        function em.of6kvrwg()
            Audio.ObjectLocal(LocalPlayer.PlayerGui, 1988476450)
        end
    end
}
