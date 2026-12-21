local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Promise = require(ReplicatedStorage.Std.Promise)
local Maid = require(ReplicatedStorage.Std.Maid)
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")

local function Preload(p1)
    local sounds = {}

    for _, value in next, p1 do
        local Sound = Instance.new("Sound")

        Sound.SoundId = "rbxassetid://" .. value
        table.insert(sounds, Sound)
    end

    spawn(function()
        ContentProvider:PreloadAsync(sounds)

        for _, value in next, sounds do
            value:Destroy()
        end
    end)

    return true
end

local function PreloadHash(p2)
    local t1 = {}

    for _, value in next, p2 do
        table.insert(t1, value)
    end

    return (Preload(t1))
end

local function ObjectLocal(sourceObject, soundId: number, p3: table?)
    assert(sourceObject, "SourceObject cannot be nil")
    assert(typeof(sourceObject) == "Instance", "SourceObject must be an Instance")

    if sourceObject:IsDescendantOf(workspace)
        and not sourceObject:IsA("BasePart")
        and not sourceObject:IsA("Attachment") then
        warn("SourceObject should be a BasePart or Attachment, but was a: " .. sourceObject.ClassName .. " (Name: " .. sourceObject:GetFullName() .. ")")
    end

    local Sound = Instance.new("Sound")

    Sound.RollOffMode = Enum.RollOffMode.InverseTapered
    Sound.RollOffMaxDistance = 512

    if type(soundId) == "number" then
        Sound.SoundId = "rbxassetid://" .. soundId
    else
        Sound.SoundId = soundId
    end

    Sound.Name = tostring(soundId)

    local MaxPlaybackTime
    local v1 = false

    if p3 then
        if p3.Volume then
            Sound.Volume = p3.Volume
        end

        if p3.Pitch then
            Sound.PlaybackSpeed = p3.Pitch
        end

        if p3.TimePosition then
            Sound.TimePosition = p3.TimePosition
        end

        if p3.EmitterSize then
            Sound.EmitterSize = p3.EmitterSize
        end

        if p3.MaxDistance then
            Sound.MaxDistance = p3.MaxDistance
        end

        if p3.RollOffMode then
            Sound.RollOffMode = p3.RollOffMode
        end

        if p3.RollOffMinDistance then
            Sound.RollOffMinDistance = p3.RollOffMinDistance
        end

        if p3.RollOffMaxDistance then
            Sound.RollOffMaxDistance = p3.RollOffMaxDistance
        end

        if p3.Looped then
            Sound.Looped = true
        end

        if p3.MaxPlaybackTime then
            MaxPlaybackTime = p3.MaxPlaybackTime
        end

        if p3.DoNotPlay then
            v1 = true
        end

        if p3.Group then
            Sound.SoundGroup = p3.Group
        end

        if p3.SoundGroup then
            Sound.SoundGroup = p3.SoundGroup
        end

        if p3.GroupName then
            Sound.SoundGroup = game:GetService("SoundService"):FindFirstChild(p3.GroupName)
        end

        if p3.SoundGroupName then
            Sound.SoundGroup = game:GetService("SoundService"):FindFirstChild(p3.SoundGroupName)
        end
    end

    Sound.Parent = sourceObject

    if p3 and p3.YieldForLoaded and not Sound.IsLoaded then
        Sound.Loaded:Wait()
    end

    if not v1 then
        Sound:Play()

        if not Sound.Looped then
            task.spawn(function()
                local v2 = MaxPlaybackTime

                if v2 == nil then
                    if not Sound.IsLoaded then
                        Sound.Loaded:Wait()
                    end

                    v2 = Sound.TimeLength + 1
                end

                game:GetService("Debris"):AddItem(Sound, v2)
            end)
        end
    end

    return Sound
end

local function WorldPositionLocal(position: vector, soundId: number, p4: table?)
    local Part = Instance.new("Part")

    Part.Anchored = true
    Part.CanCollide = false
    Part.Size = Vector3.new(0.1, 0.1, 0.1)
    Part.Position = position
    Part.Transparency = 1
    Part.Name = "SoundPart"
    Part.Parent = workspace

    return (ObjectLocal(Part, soundId, p4))
end

local function FadeOut(sound, p5)
    spawn(function()
        local Volume = sound.Volume

        for i = 1, 0, -0.03 / p5 do
            sound.Volume = Volume * i
            wait()
        end

        sound.Volume = 0
    end)
end

local function Ease_InOutQuad(p6)
    return p6 < 0.5 and 2 * p6 * p6 or -1 - 2 * (p6 - 2) * p6
end

local function FadeTo(sound, goal, duration, p7)
    assert(sound)
    assert(goal)
    assert(duration)

    local Volume = sound.Volume
    local startTime = tick()
    local connection

    connection = RunService.Heartbeat:Connect(function()
        if sound.Parent == nil then
            connection:Disconnect()

            return
        end

        local v3 = (tick() - startTime) / duration

        if v3 >= 1 then
            v3 = 1
            connection:Disconnect()
        end

        local v4 = v3
        local alpha = v4 < 0.5 and 2 * v4 * v4 or -1 - 2 * (v4 - 2) * v4

        sound.Volume = Volume * (1 - alpha) + goal * alpha

        if alpha == 1 and p7 ~= nil then
            p7()
        end
    end)

    return connection
end

return {
    ObjectLocal = ObjectLocal,
    WorldPositionLocal = WorldPositionLocal,
    Preload = Preload,
    PreloadHash = PreloadHash,
    FadeOut = FadeOut,
    FadeTo = FadeTo,
    promiseFadeTo = function(sound, goal, p8)
        assert(sound)
        assert(goal)
        assert(p8)

        local startTime = os.clock()

        return Promise.new(function(resolve, reject, onCancel)
            local maid = Maid.new()

            if not onCancel(function()
                maid:Destroy()
                maid = nil
            end) then
                local Volume = sound.Volume

                maid:GiveTask(RunService.Heartbeat:Connect(function()
                    local v5 = (os.clock() - startTime) / p8

                    if v5 >= 1 then
                        v5 = 1
                    end

                    local v6 = v5
                    local alpha = v6 < 0.5 and 2 * v6 * v6 or -1 - 2 * (v6 - 2) * v6

                    if not sound.Parent then
                        maid:Destroy()
                        reject("No Parent to sound")
                    else
                        sound.Volume = Volume * (1 - alpha) + goal * alpha

                        if alpha == 1 then
                            maid:Destroy()
                            resolve()
                        end
                    end
                end))
            end
        end)
    end
}
