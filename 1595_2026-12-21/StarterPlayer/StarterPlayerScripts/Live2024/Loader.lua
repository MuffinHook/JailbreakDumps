local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunConsts = require(ReplicatedStorage.App.RunConsts)

if require(ReplicatedStorage.App.RunUtils).getWorld() ~= RunConsts.MAIN_WORLD_NAME then
    return
end

local function getRunnerModule()
    local Live2024 = ReplicatedStorage:FindFirstChild("Live2024")

    if not Live2024 then
        return nil
    end

    local Runner = Live2024:FindFirstChild("Runner")

    if Runner then
        return if Runner:IsA("ModuleScript") then Runner else nil
    end

    return nil
end

local Runner

while true do
    Runner = nil

    local ok, result = pcall(function()
        local Live2024 = ReplicatedStorage:FindFirstChild("Live2024")
        local Runner2

        if not Live2024 then
            Runner2 = nil
        else
            local Runner3 = Live2024:FindFirstChild("Runner")

            Runner2 = if not Runner3 or not Runner3:IsA("ModuleScript") then nil else Runner3
        end

        Runner = Runner2
    end)

    if not ok then
        warn(result)
    end

    if Runner then
        break
    end

    task.wait(1)
end

task.wait(1)

local ok, result = pcall(function()
    local module = require(Runner)

    print("gonna start!")
    module.start()
end)

if not ok then
    warn(result)
end
