game:GetService("CollectionService")
game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local StreamingHelperUtils = require(ReplicatedStorage.App.StreamingHelperUtils)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Players = game:GetService("Players")
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local LocalPlayer = Players.LocalPlayer
local _ = {}
local vehicles = {}
local t1 = {}
local t2 = {}

local function RegisterModule(module)
    assert(module.__ClassName ~= nil)
    t2[module.__ClassName] = module
end

local function Isv2(p1)
    return p1.Meta ~= nil
end

local function Init(p2)
    local em = p2.em

    local function DeepTransfer(vehicle, p3)
        for key, value in next, vehicle do
            if type(value) == "table" then
                DeepTransfer(value, p3)
            else
                p3[key] = value
            end
        end
    end

    local function ProcessPacket(vehicle)
        assert(vehicle)

        local Id = vehicle.Id

        assert(Id)

        if t1[Id] == nil then
            local v1 = t2[vehicle.ClassName]

            if v1 == nil then
                error("No vehicle module has been registered for class name: " .. vehicle.ClassName)
            end

            if v1.FromPacket then
                v1.FromPacket(vehicle)
            else
                local v2 = vehicle

                vehicle = v1.new(v2)
            end

            if vehicle.Maid == nil then
                warn("No maid for vehicle packet", vehicle)
            end

            assert(vehicle.Seats, "Vehicle needs seats")

            local Maid2 = vehicle.Maid

            for _, seat in vehicle.Seats do
                local PlayerName = seat.Part:WaitForChild("PlayerName")

                seat.Occupied = false
                seat.Maid = Maid.new()

                local function update()
                    local Occupied = seat.Occupied
                    local child = Players:FindFirstChild(PlayerName.Value)
                    local occupied = child ~= nil

                    if occupied then
                        seat.Player = child
                        seat.Occupied = occupied
                        seat.Maid:DoCleaning()
                    end

                    if occupied ~= Occupied then
                        if occupied then
                            vehicle:MountPlayer(seat.Player, seat)
                        else
                            vehicle:UnmountSeat(seat)
                        end
                    end

                    if not occupied then
                        seat.Player = child
                        seat.Occupied = occupied
                        seat.Maid:DoCleaning()
                    end
                end

                update()
                Maid2:GiveTask(PlayerName.Changed:Connect(update))
            end

            table.insert(vehicles, vehicle)
            t1[Id] = vehicle
        elseif t1[Id].Meta ~= nil then
            local v3 = vehicle

            DeepTransfer(v3, t1[Id].Meta)
        else
            DeepTransfer(vehicle, t1[Id])
        end
    end

    local function removeIdFromList(id)
        for i = #vehicles, 1, -1 do
            local vehicle = vehicles[i]
            local Id = if vehicle.Meta ~= nil then vehicle.Meta.Id else vehicle.Id

            assert(Id)

            if Id == id then
                t1[Id] = nil
                table.remove(vehicles, i)

                if vehicle.Seats then
                    for j = 1, #vehicle.Seats do
                        local seat = vehicle.Seats[j]

                        if seat.Occupied then
                            vehicle:UnmountSeat(seat)
                            seat.Maid:DoCleaning()
                        end
                    end
                end

                vehicle:Destroy()
            end
        end
    end

    Binder.new("VehicleSystemPacket", function(p4)
        task.wait()

        local maid = Maid.new()

        StreamingHelperUtils.yieldForAllValuesPopulated(p4)

        local table = TableUtils.createTableFromObjectValues(p4)
        local Id = if table.Meta ~= nil then table.Meta.Id else table.Id

        local function create()
            ProcessPacket(table)
        end

        local function destroy()
            removeIdFromList(Id)
        end

        maid:GiveTask(RxInstanceUtils.observeOneChildNamed(table.Model, "BoundingBox", function(_, maid)
            ProcessPacket(table)
            maid:GiveTask(destroy)
        end))

        return maid
    end):Start()

    function em.ufri6m3v(p6)
        local v4 = t1[p6]

        assert(v4)
        v4:FollowPlayer(LocalPlayer)
    end
end

local function GetVehiclePacket(player)
    for i = 1, #vehicles do
        local vehicle = vehicles[i]

        for j = 1, #vehicle.Seats do
            local seat = vehicle.Seats[j]

            if seat.Occupied and seat.Player == player then
                return vehicle, seat
            end
        end
    end

    return nil
end

local function WaitForVehiclePacket(player)
    local startTime = os.clock()

    while os.clock() - startTime < 5 do
        local VehiclePacket, VehiclePacket2 = GetVehiclePacket(player)

        if VehiclePacket ~= nil then
            return VehiclePacket, VehiclePacket2
        end

        task.wait()
    end

    return nil
end

return {
    Init = Init,
    RegisterModule = RegisterModule,
    GetVehiclePacket = GetVehiclePacket,
    WaitForVehiclePacket = WaitForVehiclePacket,
    GetPlayerSeat = function(p7, player)
        assert(p7 ~= nil)
        assert(player ~= nil)

        for i = 1, #p7.Seats do
            local seat = p7.Seats[i]

            if seat.Occupied and seat.Player == player then
                return seat
            end
        end

        return nil
    end
}
