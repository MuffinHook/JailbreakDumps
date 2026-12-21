local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enumer = require(ReplicatedStorage.Std.Enumer)
local VehicleData = require(script.Parent.VehicleData)
local t1 = {}

for i, value in ipairs(VehicleData) do
    t1[i] = value.Make
end

return Enumer(t1)
