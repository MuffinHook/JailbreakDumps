local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
require(ReplicatedStorage.Std.Promise)
game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local function EphThread(duration, callback)
    local startTime = tick()
    local connection

    connection = RunService.Heartbeat:Connect(function()
        local now = tick()

        if duration then
            local alpha = (now - startTime) / duration
            local v1 = false

            if alpha >= 1 then
                alpha = 1
                v1 = true
            end

            if callback(alpha) then
                v1 = true
            end

            if v1 then
                connection:Disconnect()
            end
        else
            local elapsed = now - startTime

            if callback(elapsed) then
                connection:Disconnect()
            end
        end
    end)
end

local seen = {}

local function AnimateDoor(parent, p1, p2)
    if seen[parent] then
        return false
    end

    seen[parent] = true

    local Children = parent:GetChildren()
    local child = Children[1]
    local part = Children[2]
    local direction = (part.Position - child.Position).Unit
    local CFrame = child.CFrame
    local CFrame2 = part.CFrame
    local v2 = CFrame - direction * p1
    local v3 = CFrame2 + direction * p1

    child.CanCollide = false
    part.CanCollide = false

    local duration = p2 * 0.5

    local function callback(alpha)
        child.CFrame = CFrame:lerp(v2, alpha)
        part.CFrame = CFrame2:lerp(v3, alpha)
    end

    local startTime = tick()
    local connection

    connection = RunService.Heartbeat:Connect(function()
        local now = tick()

        if duration then
            local alpha = (now - startTime) / duration
            local v1 = false

            if alpha >= 1 then
                alpha = 1
                v1 = true
            end

            if callback(alpha) then
                v1 = true
            end

            if v1 then
                connection:Disconnect()
            end
        else
            local elapsed = now - startTime

            if callback(elapsed) then
                connection:Disconnect()
            end
        end
    end)
    delay(p2 * 0.5 + 1, function()
        local duration = p2 * 0.5

        local function callback(alpha)
            child.CFrame = v2:lerp(CFrame, alpha)
            part.CFrame = v3:lerp(CFrame2, alpha)
        end

        local startTime = tick()
        local connection

        connection = RunService.Heartbeat:Connect(function()
            local now = tick()

            if duration then
                local alpha = (now - startTime) / duration
                local v1 = false

                if alpha >= 1 then
                    alpha = 1
                    v1 = true
                end

                if callback(alpha) then
                    v1 = true
                end

                if v1 then
                    connection:Disconnect()
                end
            else
                local elapsed = now - startTime

                if callback(elapsed) then
                    connection:Disconnect()
                end
            end
        end)
    end)
    delay(p2 + 1.1, function()
        child.CanCollide = true
        part.CanCollide = true
        seen[parent] = nil
    end)
end

return {
    Init = function(p3)
        local em = p3.em

        function em.vltegv4v(parent, p4, p5)
            AnimateDoor(parent, p4, p5)
        end

        function em.bfwvxil6(p6, p7)
            DoorUtils.setOpen(p6, p7)
        end

        local v4 = false

        function em.m5f92wso(model, p8)
            if v4 then
                return false
            end

            v4 = true
            delay(0, function()
                local function callback(p9)
                    model:SetPrimaryPartCFrame(p8 + Vector3.new(0, 20, 0) * p9)
                end

                local startTime = tick()
                local connection
                local Heartbeat = RunService.Heartbeat
                local duration = 2

                connection = Heartbeat:Connect(function()
                    local now = tick()

                    if duration then
                        local alpha = (now - startTime) / duration
                        local v1 = false

                        if alpha >= 1 then
                            alpha = 1
                            v1 = true
                        end

                        if callback(alpha) then
                            v1 = true
                        end

                        if v1 then
                            connection:Disconnect()
                        end
                    else
                        local elapsed = now - startTime

                        if callback(elapsed) then
                            connection:Disconnect()
                        end
                    end
                end)
            end)
            delay(4, function()
                local function callback(p10)
                    model:SetPrimaryPartCFrame(p8 + Vector3.new(0, 20, 0) * (1 - p10))
                end

                local startTime = tick()
                local connection
                local Heartbeat = RunService.Heartbeat
                local duration = 2

                connection = Heartbeat:Connect(function()
                    local now = tick()

                    if duration then
                        local alpha = (now - startTime) / duration
                        local v1 = false

                        if alpha >= 1 then
                            alpha = 1
                            v1 = true
                        end

                        if callback(alpha) then
                            v1 = true
                        end

                        if v1 then
                            connection:Disconnect()
                        end
                    else
                        local elapsed = now - startTime

                        if callback(elapsed) then
                            connection:Disconnect()
                        end
                    end
                end)
            end)
            wait(6)
            v4 = false
        end
    end
}
