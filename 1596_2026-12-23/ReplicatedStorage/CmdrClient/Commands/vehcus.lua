local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LuaEncode = require(ReplicatedStorage.App.LuaEncode)
local VehicleSystem = require(ReplicatedStorage.Game.VehicleSystem)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)

local function convertTableStr(num)
    num = num:sub(2, -2)

    local t1 = {}

    for match in num:gmatch("[^,]+") do
        table.insert(t1, (tonumber(match)))
    end

    return t1
end

local function encode(p1)
    if type(p1) == "table" then
        return LuaEncode(p1)
    end

    return tostring(p1)
end

return {
    Name = "legacyvehcus",
    Description = "Vehicle Customize!",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "string",
            Name = "key",
            Description = "Packet key",
            Optional = true
        },
        {
            Type = "string",
            Name = "value",
            Description = "Packet value",
            Optional = true
        }
    },
    ClientRun = function(context, p2, num)
        local v1 = VehicleSystem.GetVehiclePacket(Players.LocalPlayer) or VehicleUtils.GetLocalVehiclePacket()

        if not v1 then
            return "No vehicle found!"
        end

        local Model = v1.Model
        local Make = v1.Make or v1.Meta and v1.Meta.ClassName
        local v2 = v1

        if v1.Config then
            v2 = v1.Config
        end

        if num then
            local v4 = v2[p2]
            local v5 = if type(v4) == "table" then LuaEncode(v4) else tostring(v4)
            local v6 = typeof(v2[p2])

            if num == "nil" then
                num = nil
            elseif num == "true" then
                num = true
            elseif num == "false" then
                num = false
            elseif num == "os.clock" then
                num = os.clock()
            elseif num == "tick" then
                num = tick()
            elseif tonumber(num) then
                num = tonumber(num)
            elseif num:sub(1, 1) == "{" then
                num = convertTableStr(num)
            end

            if p2 == "TireHealth" then
                VehicleUtils.setTireHealth(Model, num)
            elseif p2 == "TireMaxHealth" then
                VehicleUtils.setTireMaxHealth(Model, num)
            else
                if p2 == "engineSoundConfig" then
                    local t2 = {}

                    for key, value in num do
                        if key == 1 then
                            t2.low = value
                        elseif key == 2 then
                            t2.mid = value
                        elseif key == 3 then
                            t2.high = value
                        elseif key == 4 then
                            t2.idleMult = value
                        elseif key == 5 then
                            t2.rpmMult = value
                        elseif key == 6 then
                            t2.idle = value
                        end
                    end

                    num = t2
                end

                v2[p2] = num
            end

            context:Reply("Changed " .. p2)
            context:Reply("From: " .. v5 .. " (" .. v6 .. ")")
            context:Reply("To: " .. (if type(num) == "table" then LuaEncode(num) else tostring(num)) .. " (" .. typeof(num) .. ")")

            return "Done."
        end

        local v3 = TableUtils.deepCopy(v2)

        v3.TireHealth = VehicleUtils.getTireHealth(Model)
        v3.TireMaxHealth = VehicleUtils.getTireMaxHealth(Model)
        v3.RamDisableDuration = VehicleUtils.getVehicleCombatConfig(Make).RamDisableDuration

        if not p2 then
            for key, value in v3 do
                if (typeof(value) == "table" or typeof(value) == "boolean" or typeof(value) == "number")
                    and (typeof(value) ~= "table" or not value._tasks) then
                    context:Reply(key .. ": " .. (if type(value) == "table" then LuaEncode(value) else tostring(value)))
                end
            end

            return "Done."
        end

        return encode(v3[p2])
    end
}
