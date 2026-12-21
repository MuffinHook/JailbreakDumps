local RunService = game:GetService("RunService")
local NorthernLights = {}

NorthernLights._color = nil
NorthernLights._targetColor = Color3.new(1, 1, 1)

function NorthernLights.init()
    task.spawn(function()
        local SkyLights = workspace:WaitForChild("SkyLights", 20)

        if SkyLights then
            local lastTime = 0

            RunService.Heartbeat:Connect(function()
                local now = tick()

                if now - lastTime > 5 then
                    lastTime = now
                    NorthernLights._color = NorthernLights._targetColor
                    NorthernLights._targetColor = Color3.fromHSV(math.random(), 1, 1.5)
                end

                local color3 = NorthernLights._color:lerp(NorthernLights._targetColor, (now - lastTime) / 5)

                for _, child in ipairs(SkyLights:GetChildren()) do
                    child.Decal.Color3 = color3
                end
            end)
        end
    end)
end

return NorthernLights
