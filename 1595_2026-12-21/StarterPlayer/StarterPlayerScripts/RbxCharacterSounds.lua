local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local AtomicBinding = require(script:WaitForChild("AtomicBinding"))

local function loadFlag(p1: string)
    local ok, result = pcall(function()
        return UserSettings():IsUserFeatureEnabled(p1)
    end)

    return ok and result
end

local v1 = "UserSoundsUseRelativeVelocity2"
local ok, result = pcall(function()
    return UserSettings():IsUserFeatureEnabled(v1)
end)
local v2 = ok and result
local v3 = "UserNewCharacterSoundsApi3"
local ok2, result2 = pcall(function()
    return UserSettings():IsUserFeatureEnabled(v3)
end)
local v4 = ok2 and result2
local v5 = "UserFixCharSoundsEmitters"
local ok3, result3 = pcall(function()
    return UserSettings():IsUserFeatureEnabled(v5)
end)
local v6 = ok3 and result3
local v7 = "UserFixCharSoundsEmitterRootPart"
local ok4, result4 = pcall(function()
    return UserSettings():IsUserFeatureEnabled(v7)
end)
local v8 = ok4 and result4
local t1 = {
    Climbing = {
        SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3",
        Looped = true
    },
    Died = {
        SoundId = "rbxasset://sounds/uuhhh.mp3"
    },
    FreeFalling = {
        SoundId = "rbxasset://sounds/action_falling.ogg",
        Looped = true
    },
    GettingUp = {
        SoundId = "rbxasset://sounds/action_get_up.mp3"
    },
    Jumping = {
        SoundId = "rbxasset://sounds/action_jump.mp3"
    },
    Landing = {
        SoundId = "rbxasset://sounds/action_jump_land.mp3"
    },
    Running = {
        SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3",
        Looped = true,
        Pitch = 1.85
    },
    Splash = {
        SoundId = "rbxasset://sounds/impact_water.mp3"
    },
    Swimming = {
        SoundId = "rbxasset://sounds/action_swim.mp3",
        Looped = true,
        Pitch = 1.6
    }
}
local t2 = {
    Climbing = {
        AssetId = "rbxasset://sounds/action_footsteps_plastic.mp3",
        Looping = true
    },
    Died = {
        AssetId = "rbxasset://sounds/uuhhh.mp3"
    },
    FreeFalling = {
        AssetId = "rbxasset://sounds/action_falling.ogg",
        Looping = true
    },
    GettingUp = {
        AssetId = "rbxasset://sounds/action_get_up.mp3"
    },
    Jumping = {
        AssetId = "rbxasset://sounds/action_jump.mp3"
    },
    Landing = {
        AssetId = "rbxasset://sounds/action_jump_land.mp3"
    },
    Running = {
        AssetId = "rbxasset://sounds/action_footsteps_plastic.mp3",
        Looping = true,
        PlaybackSpeed = 1.85
    },
    Splash = {
        AssetId = "rbxasset://sounds/impact_water.mp3"
    },
    Swimming = {
        AssetId = "rbxasset://sounds/action_swim.mp3",
        Looping = true,
        PlaybackSpeed = 1.6
    }
}

local function map(p2: number, p3: number, p4: number, p5: number, p6: number)
    return (p2 - p3) * (p6 - p5) / (p4 - p3) + p5
end

local function getRelativeVelocity(controllerManager, p7)
    if not controllerManager then
        return p7
    end

    local ActiveController = controllerManager.ActiveController and (controllerManager.ActiveController:IsA("GroundController")
        and controllerManager.GroundSensor
        or controllerManager.ActiveController:IsA("ClimbController") and controllerManager.ClimbSensor)

    if ActiveController and ActiveController.SensedPart then
        return p7 - ActiveController.SensedPart:GetVelocityAtPosition(controllerManager.RootPart.Position)
    end

    return p7
end

local function playSound(instance, p8: boolean?)
    if not p8 then
        instance.TimePosition = 0
    end

    if v4 and instance:IsA("AudioPlayer") then
        instance:Play()
    else
        instance.Playing = true
    end
end

local function stopSound(instance)
    if v4 and instance:IsA("AudioPlayer") then
        instance:Stop()
    else
        instance.Playing = false
    end
end

local function playSoundIf(instance, playing: boolean)
    if v4 and instance:IsA("AudioPlayer") then
        if instance.IsPlaying and not playing then
            instance:Stop()
        elseif not instance.IsPlaying and playing then
            instance:Play()
        end
    else
        instance.Playing = playing
    end
end

local function setSoundLooped(instance, soundLooped: boolean)
    if v4 and instance:IsA("AudioPlayer") then
        instance.Looping = soundLooped
    else
        instance.Looped = soundLooped
    end
end

local function shallowCopy(p9)
    local t4 = {}

    for key, value in pairs(p9) do
        t4[key] = value
    end

    return t4
end

local function initializeSoundSystem(p10: table)
    local humanoid = p10.humanoid
    local rootPart = p10.rootPart
    local AudioEmitter
    local ControllerManager = if v2 then humanoid.Parent:FindFirstChild("ControllerManager") else nil
    local t5 = {}

    if v4 and SoundService.CharacterSoundsUseNewApi == Enum.RolloutState.Enabled then
        local Character, RootPart

        if v6 then
            RootPart = if v8 then humanoid.RootPart or humanoid.Parent else humanoid.RootPart
        else
            Character = Players.LocalPlayer.Character
        end

        local distanceAttenuation = {}
        local n1 = 5

        while n1 < 150 do
            distanceAttenuation[n1] = 5 / n1
            n1 *= 1.25
        end

        distanceAttenuation[150] = 0
        AudioEmitter = if v6 then Instance.new("AudioEmitter", RootPart) else Instance.new("AudioEmitter", Character)
        AudioEmitter.Name = "RbxCharacterSoundsEmitter"
        AudioEmitter:SetDistanceAttenuation(distanceAttenuation)

        for name, value in pairs(t2) do
            local AudioPlayer = Instance.new("AudioPlayer")
            local Wire = Instance.new("Wire")

            AudioPlayer.Name = name
            Wire.Name = name .. "Wire"
            AudioPlayer.Archivable = false
            AudioPlayer.Volume = 0.65

            for key, v12 in pairs(value) do
                AudioPlayer[key] = v12
            end

            AudioPlayer.Parent = rootPart
            Wire.Parent = AudioPlayer
            Wire.SourceInstance = AudioPlayer
            Wire.TargetInstance = AudioEmitter
            t5[name] = AudioPlayer
        end
    else
        for name, value2 in pairs(t1) do
            local Sound = Instance.new("Sound")

            Sound.Name = name
            Sound.Archivable = false
            Sound.RollOffMinDistance = 5
            Sound.RollOffMaxDistance = 150
            Sound.Volume = 0.65

            for key2, value2 in pairs(value2) do
                Sound[key2] = value2
            end

            Sound.Parent = rootPart
            t5[name] = Sound
        end
    end

    local seen = {}

    local function stopPlayingLoopedSounds(p11)
        p11 = p11 or nil

        local t9 = {}

        for key, value in pairs(seen) do
            t9[key] = value
        end

        for key in pairs(t9) do
            if key ~= p11 then
                if v4 and key:IsA("AudioPlayer") then
                    key:Stop()
                else
                    key.Playing = false
                end

                seen[key] = nil
            end
        end
    end

    local t6 = {
        [Enum.HumanoidStateType.FallingDown] = function()
            stopPlayingLoopedSounds()
        end,
        [Enum.HumanoidStateType.GettingUp] = function()
            stopPlayingLoopedSounds()

            local GettingUp = t5.GettingUp

            GettingUp.TimePosition = 0

            if v4 and GettingUp:IsA("AudioPlayer") then
                GettingUp:Play()
            else
                GettingUp.Playing = true
            end
        end,
        [Enum.HumanoidStateType.Jumping] = function()
            stopPlayingLoopedSounds()

            local Jumping = t5.Jumping

            Jumping.TimePosition = 0

            if v4 and Jumping:IsA("AudioPlayer") then
                Jumping:Play()
            else
                Jumping.Playing = true
            end
        end,
        [Enum.HumanoidStateType.Swimming] = function()
            local v13 = math.abs(rootPart.AssemblyLinearVelocity.Y)

            if v13 > 0.1 then
                t5.Splash.Volume = math.clamp((v13 - 100) * 0.72 / 250 + 0.28, 0, 1)

                local Splash = t5.Splash

                Splash.TimePosition = 0

                if v4 and Splash:IsA("AudioPlayer") then
                    Splash:Play()
                else
                    Splash.Playing = true
                end
            end

            stopPlayingLoopedSounds(t5.Swimming)

            local Swimming = t5.Swimming

            if v4 and Swimming:IsA("AudioPlayer") then
                Swimming:Play()
            else
                Swimming.Playing = true
            end

            seen[t5.Swimming] = true
        end,
        [Enum.HumanoidStateType.Freefall] = function()
            t5.FreeFalling.Volume = 0
            stopPlayingLoopedSounds(t5.FreeFalling)

            local FreeFalling = t5.FreeFalling

            if v4 and FreeFalling:IsA("AudioPlayer") then
                FreeFalling.Looping = true
            else
                FreeFalling.Looped = true
            end

            if t5.FreeFalling:IsA("Sound") then
                t5.FreeFalling.PlaybackRegionsEnabled = true
            end

            t5.FreeFalling.LoopRegion = NumberRange.new(2, 9)

            local FreeFalling2 = t5.FreeFalling

            FreeFalling2.TimePosition = 0

            if v4 and FreeFalling2:IsA("AudioPlayer") then
                FreeFalling2:Play()
            else
                FreeFalling2.Playing = true
            end

            seen[t5.FreeFalling] = true
        end,
        [Enum.HumanoidStateType.Landed] = function()
            stopPlayingLoopedSounds()

            local v14 = math.abs(rootPart.AssemblyLinearVelocity.Y)

            if v14 > 75 then
                t5.Landing.Volume = math.clamp((v14 - 50) * 1 / 50 + 0, 0, 1)

                local Landing = t5.Landing

                Landing.TimePosition = 0

                if v4 and Landing:IsA("AudioPlayer") then
                    Landing:Play()
                else
                    Landing.Playing = true
                end
            end
        end,
        [Enum.HumanoidStateType.Running] = function()
            stopPlayingLoopedSounds(t5.Running)

            local Running = t5.Running

            if v4 and Running:IsA("AudioPlayer") then
                Running:Play()
            else
                Running.Playing = true
            end

            seen[t5.Running] = true
        end,
        [Enum.HumanoidStateType.Climbing] = function()
            local Climbing = t5.Climbing
            local AssemblyLinearVelocity = rootPart.AssemblyLinearVelocity

            if math.abs((if v2 then getRelativeVelocity(ControllerManager, AssemblyLinearVelocity) else AssemblyLinearVelocity).Y) > 0.1 then
                if v4 and Climbing:IsA("AudioPlayer") then
                    Climbing:Play()
                else
                    Climbing.Playing = true
                end

                stopPlayingLoopedSounds(Climbing)
            else
                stopPlayingLoopedSounds()
            end

            seen[Climbing] = true
        end,
        [Enum.HumanoidStateType.Seated] = function()
            stopPlayingLoopedSounds()
        end,
        [Enum.HumanoidStateType.Dead] = function()
            stopPlayingLoopedSounds()

            local Died = t5.Died

            Died.TimePosition = 0

            if v4 and Died:IsA("AudioPlayer") then
                Died:Play()
            else
                Died.Playing = true
            end
        end
    }
    local t7 = {
        [t5.Climbing] = function(_: number, instance, p13: vector)
            local playing = (if v2 then getRelativeVelocity(ControllerManager, p13) else p13).Magnitude > 0.1

            if v4 and instance:IsA("AudioPlayer") then
                if instance.IsPlaying and not playing then
                    instance:Stop()
                elseif not instance.IsPlaying and playing then
                    instance:Play()
                end
            else
                instance.Playing = playing
            end
        end,
        [t5.FreeFalling] = function(p14: number, sound, p15: vector)
            if p15.Magnitude > 75 then
                sound.Volume = math.clamp(sound.Volume + p14 * 0.9, 0, 1)
            else
                sound.Volume = 0
            end
        end,
        [t5.Running] = function(_: number, instance, p17: vector)
            local playing = p17.Magnitude > 0.5 and humanoid.MoveDirection.Magnitude > 0.5

            if v4 and instance:IsA("AudioPlayer") then
                if instance.IsPlaying and not playing then
                    instance:Stop()
                elseif not instance.IsPlaying and playing then
                    instance:Play()
                end
            else
                instance.Playing = playing
            end
        end
    }
    local t8 = {
        [Enum.HumanoidStateType.RunningNoPhysics] = Enum.HumanoidStateType.Running
    }
    local v9 = t8[humanoid:GetState()] or humanoid:GetState()

    local function transitionTo(p18)
        local v15 = t6[p18]

        if v15 then
            v15()
        end

        v9 = p18
    end

    local v10 = v9
    local v11 = t6[v10]

    if v11 then
        v11()
    end

    v9 = v10

    local connection = humanoid.StateChanged:Connect(function(_, newState)
        newState = t8[newState] or newState

        if newState ~= v9 then
            local v16 = t6[newState]

            if v16 then
                v16()
            end

            v9 = newState
        end
    end)
    local connection2 = RunService.Stepped:Connect(function(_, dt: number)
        for key in pairs(seen) do
            local v17 = t7[key]

            if v17 then
                v17(dt, key, rootPart.AssemblyLinearVelocity)
            end
        end
    end)

    local function terminate()
        connection:Disconnect()
        connection2:Disconnect()

        if v8 and AudioEmitter then
            AudioEmitter:Destroy()
        end

        for _, value in pairs(t5) do
            value:Destroy()
        end

        table.clear(t5)
    end

    return terminate
end

local atomicBinding = AtomicBinding.new({
    humanoid = "Humanoid",
    rootPart = "HumanoidRootPart"
}, initializeSoundSystem)
local t3 = {}

local function characterAdded(character)
    atomicBinding:bindRoot(character)
end

local function characterRemoving(character)
    atomicBinding:unbindRoot(character)
end

local function playerAdded(player)
    local t10 = t3[player]

    if not t10 then
        t10 = {}
        t3[player] = t10
    end

    if player.Character then
        local Character = player.Character

        atomicBinding:bindRoot(Character)
    end

    table.insert(t10, player.CharacterAdded:Connect(characterAdded))
    table.insert(t10, player.CharacterRemoving:Connect(characterRemoving))
end

local function playerRemoving(player)
    local v18 = t3[player]

    if v18 then
        for _, value in ipairs(v18) do
            value:Disconnect()
        end

        t3[player] = nil
    end

    if player.Character then
        local Character = player.Character

        atomicBinding:unbindRoot(Character)
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(playerAdded, player)
end

Players.PlayerAdded:Connect(playerAdded)
Players.PlayerRemoving:Connect(playerRemoving)
