local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Anim = require(ReplicatedStorage.Module.Anim)
local LightningUtils = require(ReplicatedStorage.Game.LightningUtils)
local lastTime = 0
local LightningSystem = {}

function LightningSystem.StrikePosition(origin, p1)
    local v1 = LightningUtils.strikePosition({
        Transparency = 0.6,
        Origin = origin,
        Target = p1
    })
    local Part = Instance.new("Part")

    Part.Anchored = true
    Part.CanCollide = false
    Part.Transparency = 1
    Part.Position = p1
    Part.Parent = workspace
    Audio.ObjectLocal(Part, 5042136770, {
        Volume = 2,
        EmitterSize = 60,
        MaxPlaybackTime = 8
    })
    Audio.ObjectLocal(Part, 457217618, {
        EmitterSize = 60,
        TimePosition = 1,
        MaxPlaybackTime = 8
    })
    delay(8, function()
        Part:Destroy()
    end)

    local now = tick()

    if now - lastTime > 1 then
        lastTime = now

        local outdoorAmbient = Color3.fromRGB(164, 172, 186)
        local color = Color3.fromRGB(64, 76, 93)

        Lighting.OutdoorAmbient = outdoorAmbient

        local Clouds = workspace.Terrain.Clouds

        Clouds.Density = 1
        Clouds.Cover = 0.9
        Clouds.Color = color

        local Clouds3D = workspace:FindFirstChild("Clouds3D")
        local Color, ZapColor

        if Clouds3D then
            Color = Clouds3D:GetAttribute("Color")
            ZapColor = Clouds3D:GetAttribute("ZapColor")

            for _, child in Clouds3D:GetChildren() do
                child.Color = ZapColor
            end
        end

        task.delay(0.2, function()
            local connection
            local startTime = os.clock()

            connection = RunService.Heartbeat:Connect(function()
                local alpha = (os.clock() - startTime) / 0.5

                if alpha >= 1 then
                    alpha = 1
                end

                Lighting.OutdoorAmbient = outdoorAmbient:lerp(Lighting:GetAttribute("_OutdoorAmbient"), alpha)
                Clouds.Density = math.lerp(1, Lighting:GetAttribute("_CloudsDensity"), alpha)
                Clouds.Cover = math.lerp(0.9, Lighting:GetAttribute("_CloudsCover"), alpha)
                Clouds.Color = color:lerp(Lighting:GetAttribute("_CloudsColor"), alpha)

                if Clouds3D then
                    for _, child in Clouds3D:GetChildren() do
                        child.Color = ZapColor:lerp(Color, alpha)
                    end
                end

                if alpha == 1 then
                    connection:Disconnect()
                end
            end)
        end)
    end

    task.delay(1, function()
        local Children = v1:GetChildren()
        local anim = Anim.new(4)
        local connection = RunService.Heartbeat:Connect(function()
            local v2 = anim:Update()

            for _, child in ipairs(Children) do
                child.Transparency = 0.6 * (1 - v2) + 1 * v2
            end
        end)

        anim.OnCompleted:Connect(function()
            connection:Disconnect()
            connection = nil
            anim:Destroy()
            v1:Destroy()
        end)
    end)
end

function LightningSystem.Init(p2)
    local em = p2.em

    function em.zwe30kch(origin, p3)
        LightningSystem.StrikePosition(origin, p3)
    end
end

return LightningSystem
