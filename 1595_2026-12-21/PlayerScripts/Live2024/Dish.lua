local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local RunConsts = require(ReplicatedStorage.App.RunConsts)

if require(ReplicatedStorage.App.RunUtils).getWorld() ~= RunConsts.MAIN_WORLD_NAME then
end
