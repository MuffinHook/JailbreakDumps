local SoundService = game:GetService("SoundService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local RunService = game:GetService("RunService")
local Animation = Instance.new("Animation")

Animation.AnimationId = "rbxassetid://3066265539"

local track, Fireworks
local maid = Maid.new()
local partyThemeModel
local started = false

local function PartyStart()
    assert(not started)
    started = true

    local lastTime = tick()
    local lastTime2 = tick()

    local function Heartbeat(dt)
        local now = tick()
        local cframe = CFrame.Angles(0, 0.3 * dt, 0)
        local Disco = partyThemeModel:FindFirstChild("Disco")

        if Disco then
            for _, child in next, partyThemeModel:GetChildren() do
                if child.Name == "Laser" then
                    child.CFrame = Disco.CFrame:toWorldSpace(cframe * Disco.CFrame:toObjectSpace(child.CFrame))
                end
            end

            Disco.CFrame *= cframe
            Disco:FindFirstChild("Music").SoundGroup = SoundService.Music
        end

        local Cloud = partyThemeModel:FindFirstChild("Cloud")

        if Cloud then
            local color3 = Color3.fromHSV(math.cos(now * 0.1) * 0.5 + 0.5, 1, 1)

            for _, child in next, Cloud:GetChildren() do
                if child:IsA("Decal") then
                    child.Color3 = color3
                end
            end
        end

        if now - lastTime > 0.5 then
            lastTime = now

            local SmallDanceFloor = partyThemeModel:FindFirstChild("SmallDanceFloor")

            if SmallDanceFloor then
                for _, child in next, SmallDanceFloor:GetChildren() do
                    if child.Name == "Color" then
                        child.Transparency = math.random() * 0.35 + 0.1
                    end
                end
            end
        end

        if now - lastTime2 > 1 then
            lastTime2 = now
            Fireworks(1)
        end
    end

    maid.Runtime = RunService.Heartbeat:Connect(Heartbeat)

    local Character = LocalPlayer.Character

    if Character then
        local Humanoid = Character:FindFirstChild("Humanoid")

        if Humanoid then
            track = Humanoid:LoadAnimation(Animation)
            track:Play()
        end
    end
end

local function PartyEnd()
    assert(started)
    started = false
    maid:Destroy()
    track:Stop()
    track:Destroy()
    track = nil
end

local function AddedFun(partyThemeModel2)
    partyThemeModel = partyThemeModel2
    PartyStart()
end

local function RemovedFun(_)
    assert(started)
    started = false
    maid:Destroy()
    track:Stop()
    track:Destroy()
    track = nil
    partyThemeModel = nil
end

return {
    Init = function(p2)
        Fireworks = p2.Fireworks

        for _, partyThemeModel2 in next, CollectionService:GetTagged("PartyThemeModel") do
            partyThemeModel = partyThemeModel2
            PartyStart()
        end

        CollectionService:GetInstanceAddedSignal("PartyThemeModel"):Connect(AddedFun)
        CollectionService:GetInstanceRemovedSignal("PartyThemeModel"):Connect(RemovedFun)
    end
}
