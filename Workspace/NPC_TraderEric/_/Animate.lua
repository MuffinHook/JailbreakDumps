local Parent = script.Parent
local Humanoid = Parent:WaitForChild("Humanoid")
local standingName = "Standing"
local ok, result = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserNoUpdateOnLoop")
end)
local v1 = ok and result
local ok2, result2 = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserEmoteToRunThresholdChange")
end)
local v2 = ok2 and result2
local ok3, result3 = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserPlayEmoteByIdAnimTrackReturn2")
end)
local v3 = ok3 and result3
local ScaleDampeningPercent = script:FindFirstChild("ScaleDampeningPercent")
local v4 = ""
local animation, track, connection
local n1 = 1
local track2, connection2
local seen = {}
local t1 = {}
local t2 = {
    idle = {
        {
            id = "http://www.roblox.com/asset/?id=507766666",
            weight = 1
        },
        {
            id = "http://www.roblox.com/asset/?id=507766951",
            weight = 1
        },
        {
            id = "http://www.roblox.com/asset/?id=507766388",
            weight = 9
        }
    },
    walk = {
        {
            id = "http://www.roblox.com/asset/?id=507777826",
            weight = 10
        }
    },
    run = {
        {
            id = "http://www.roblox.com/asset/?id=507767714",
            weight = 10
        }
    },
    swim = {
        {
            id = "http://www.roblox.com/asset/?id=507784897",
            weight = 10
        }
    },
    swimidle = {
        {
            id = "http://www.roblox.com/asset/?id=507785072",
            weight = 10
        }
    },
    jump = {
        {
            id = "http://www.roblox.com/asset/?id=507765000",
            weight = 10
        }
    },
    fall = {
        {
            id = "http://www.roblox.com/asset/?id=507767968",
            weight = 10
        }
    },
    climb = {
        {
            id = "http://www.roblox.com/asset/?id=507765644",
            weight = 10
        }
    },
    sit = {
        {
            id = "http://www.roblox.com/asset/?id=2506281703",
            weight = 10
        }
    },
    toolnone = {
        {
            id = "http://www.roblox.com/asset/?id=507768375",
            weight = 10
        }
    },
    toolslash = {
        {
            id = "http://www.roblox.com/asset/?id=522635514",
            weight = 10
        }
    },
    toollunge = {
        {
            id = "http://www.roblox.com/asset/?id=522638767",
            weight = 10
        }
    },
    wave = {
        {
            id = "http://www.roblox.com/asset/?id=507770239",
            weight = 10
        }
    },
    point = {
        {
            id = "http://www.roblox.com/asset/?id=507770453",
            weight = 10
        }
    },
    dance = {
        {
            id = "http://www.roblox.com/asset/?id=507771019",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=507771955",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=507772104",
            weight = 10
        }
    },
    dance2 = {
        {
            id = "http://www.roblox.com/asset/?id=507776043",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=507776720",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=507776879",
            weight = 10
        }
    },
    dance3 = {
        {
            id = "http://www.roblox.com/asset/?id=507777268",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=507777451",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=507777623",
            weight = 10
        }
    },
    laugh = {
        {
            id = "http://www.roblox.com/asset/?id=507770818",
            weight = 10
        }
    },
    cheer = {
        {
            id = "http://www.roblox.com/asset/?id=507770677",
            weight = 10
        }
    }
}
local t3 = {
    wave = false,
    point = false,
    dance = true,
    dance2 = true,
    dance3 = true,
    laugh = false,
    cheer = false
}

math.randomseed(tick())

function findExistingAnimationInSet(p1, animation)
    if p1 == nil or animation == nil then
        return 0
    end

    for i = 1, p1.count do
        if p1[i].anim.AnimationId == animation.AnimationId then
            return i
        end
    end

    return 0
end

function configureAnimationSet(name, p2)
    if t1[name] ~= nil then
        for _, connection in pairs(t1[name].connections) do
            connection:disconnect()
        end
    end

    t1[name] = {}
    t1[name].count = 0
    t1[name].totalWeight = 0
    t1[name].connections = {}

    local AllowCustomAnimations = true

    if not pcall(function()
        AllowCustomAnimations = game:GetService("StarterPlayer").AllowCustomAnimations
    end) then
        AllowCustomAnimations = true
    end

    local child = script:FindFirstChild(name)

    if AllowCustomAnimations and child ~= nil then
        table.insert(
            t1[name].connections,
            child.ChildAdded:connect(function(_)
                configureAnimationSet(name, p2)
            end)
        )
        table.insert(
            t1[name].connections,
            child.ChildRemoved:connect(function(_)
                configureAnimationSet(name, p2)
            end)
        )

        for _, child in pairs(child:GetChildren()) do
            if child:IsA("Animation") then
                local Weight = child:FindFirstChild("Weight")
                local weight = if Weight ~= nil then Weight.Value else 1

                t1[name].count += 1

                local count = t1[name].count

                t1[name][count] = {}
                t1[name][count].anim = child
                t1[name][count].weight = weight
                t1[name].totalWeight += t1[name][count].weight
                table.insert(
                    t1[name].connections,
                    child.Changed:connect(function(_)
                        configureAnimationSet(name, p2)
                    end)
                )
                table.insert(
                    t1[name].connections,
                    child.ChildAdded:connect(function(_)
                        configureAnimationSet(name, p2)
                    end)
                )
                table.insert(
                    t1[name].connections,
                    child.ChildRemoved:connect(function(_)
                        configureAnimationSet(name, p2)
                    end)
                )
            end
        end
    end

    if t1[name].count <= 0 then
        for key, value in pairs(p2) do
            t1[name][key] = {}
            t1[name][key].anim = Instance.new("Animation")
            t1[name][key].anim.Name = name
            t1[name][key].anim.AnimationId = value.id
            t1[name][key].weight = value.weight
            t1[name].count += 1
            t1[name].totalWeight += value.weight
        end
    end

    for _, value in pairs(t1) do
        for i = 1, value.count do
            if seen[value[i].anim.AnimationId] == nil then
                Humanoid:LoadAnimation(value[i].anim)
                seen[value[i].anim.AnimationId] = true
            end
        end
    end
end

function configureAnimationSetOld(name, p8)
    if t1[name] ~= nil then
        for _, connection in pairs(t1[name].connections) do
            connection:disconnect()
        end
    end

    t1[name] = {}
    t1[name].count = 0
    t1[name].totalWeight = 0
    t1[name].connections = {}

    local AllowCustomAnimations = true

    if not pcall(function()
        AllowCustomAnimations = game:GetService("StarterPlayer").AllowCustomAnimations
    end) then
        AllowCustomAnimations = true
    end

    local child = script:FindFirstChild(name)

    if AllowCustomAnimations and child ~= nil then
        table.insert(
            t1[name].connections,
            child.ChildAdded:connect(function(_)
                configureAnimationSet(name, p8)
            end)
        )
        table.insert(
            t1[name].connections,
            child.ChildRemoved:connect(function(_)
                configureAnimationSet(name, p8)
            end)
        )

        local n5 = 1

        for _, child in pairs(child:GetChildren()) do
            if child:IsA("Animation") then
                table.insert(
                    t1[name].connections,
                    child.Changed:connect(function(_)
                        configureAnimationSet(name, p8)
                    end)
                )
                t1[name][n5] = {}
                t1[name][n5].anim = child

                local Weight = child:FindFirstChild("Weight")

                if Weight == nil then
                    t1[name][n5].weight = 1
                else
                    t1[name][n5].weight = Weight.Value
                end

                t1[name].count += 1
                t1[name].totalWeight += t1[name][n5].weight
                n5 += 1
            end
        end
    end

    if t1[name].count <= 0 then
        for key, value in pairs(p8) do
            t1[name][key] = {}
            t1[name][key].anim = Instance.new("Animation")
            t1[name][key].anim.Name = name
            t1[name][key].anim.AnimationId = value.id
            t1[name][key].weight = value.weight
            t1[name].count += 1
            t1[name].totalWeight += value.weight
        end
    end

    for _, value in pairs(t1) do
        for i = 1, value.count do
            Humanoid:LoadAnimation(value[i].anim)
        end
    end
end

function scriptChildModified(p12)
    local v7 = t2[p12.Name]

    if v7 ~= nil then
        configureAnimationSet(p12.Name, v7)
    end
end

script.ChildAdded:connect(scriptChildModified)
script.ChildRemoved:connect(scriptChildModified)

local Animator = if Humanoid then Humanoid:FindFirstChildOfClass("Animator") else nil

if Animator then
    local PlayingAnimationTracks = Animator:GetPlayingAnimationTracks()

    for _, playingAnimationTrack in ipairs(PlayingAnimationTracks) do
        playingAnimationTrack:Stop(0)
        playingAnimationTrack:Destroy()
    end
end

for key, value in pairs(t2) do
    configureAnimationSet(key, value)
end

local noneName = "None"
local n2 = 0
local n3 = 0
local v5 = false

function stopAllAnimations()
    local v8 = v4

    if t3[v8] ~= nil and t3[v8] == false then
        v8 = "idle"
    end

    if v5 then
        v8 = "idle"
        v5 = false
    end

    v4 = ""
    animation = nil

    if connection ~= nil then
        connection:disconnect()
    end

    if track ~= nil then
        track:Stop()
        track:Destroy()
        track = nil
    end

    if connection2 ~= nil then
        connection2:disconnect()
    end

    if track2 ~= nil then
        track2:Stop()
        track2:Destroy()
        track2 = nil
    end

    return v8
end

function getHeightScale()
    if not Humanoid or not Humanoid.AutomaticScalingEnabled then
        return 1
    end

    local heightScale = Humanoid.HipHeight / 2

    if ScaleDampeningPercent == nil then
        ScaleDampeningPercent = script:FindFirstChild("ScaleDampeningPercent")
    end

    if ScaleDampeningPercent ~= nil then
        heightScale = 1 + (Humanoid.HipHeight - 2) * ScaleDampeningPercent.Value / 2
    end

    return heightScale
end

local function rootMotionCompensation(p13)
    return p13 * 1.25 / getHeightScale()
end

local function setRunSpeed(runSpeed)
    local v9 = runSpeed * 1.25 / getHeightScale()
    local n6 = 0.0001
    local n7 = 0.0001
    local speed = v9 / 0.5
    local v10 = v9 / 1

    if v9 <= 0.5 then
        n6 = 1
    elseif v9 < 1 then
        local v11 = (v9 - 0.5) / 0.5

        n6 = 1 - v11
        n7 = v11
        speed = 1
        v10 = 1
    else
        n7 = 1
    end

    track:AdjustWeight(n6)
    track2:AdjustWeight(n7)
    track:AdjustSpeed(speed)
    track2:AdjustSpeed(v10)
end

function setAnimationSpeed(runSpeed)
    if v4 == "walk" then
        setRunSpeed(runSpeed)
    elseif runSpeed ~= n1 then
        n1 = runSpeed
        track:AdjustSpeed(n1)
    end
end

function keyFrameReachedFunc(p14)
    if p14 == "End" then
        if v4 == "walk" then
            if v1 == true then
                if track2.Looped ~= true then
                    track2.TimePosition = 0
                end

                if track.Looped ~= true then
                    track.TimePosition = 0
                end
            else
                track2.TimePosition = 0
                track.TimePosition = 0
            end
        else
            local v12 = v4

            if t3[v12] ~= nil and t3[v12] == false then
                v12 = "idle"
            end

            if v5 then
                if track.Looped then
                    return
                end

                v12 = "idle"
                v5 = false
            end

            local v13 = n1

            playAnimation(v12, 0.15, Humanoid)
            setAnimationSpeed(v13)
        end
    end
end

function rollAnimation(p15)
    local v14 = math.random(1, t1[p15].totalWeight)
    local n8 = 1

    while t1[p15][n8].weight < v14 do
        v14 -= t1[p15][n8].weight
        n8 += 1
    end

    return n8
end

local function switchToAnim(animation2, p16, p17, p18)
    if animation2 ~= animation then
        if track ~= nil then
            track:Stop(p17)
            track:Destroy()
        end

        if track2 ~= nil then
            track2:Stop(p17)
            track2:Destroy()

            if v1 == true then
                track2 = nil
            end
        end

        n1 = 1
        track = p18:LoadAnimation(animation2)
        track.Priority = Enum.AnimationPriority.Core
        track:Play(p17)
        v4 = p16
        animation = animation2

        if connection ~= nil then
            connection:disconnect()
        end

        connection = track.KeyframeReached:connect(keyFrameReachedFunc)

        if p16 == "walk" then
            local v15 = rollAnimation("run")

            track2 = p18:LoadAnimation(t1.run[v15].anim)
            track2.Priority = Enum.AnimationPriority.Core
            track2:Play(p17)

            if connection2 ~= nil then
                connection2:disconnect()
            end

            connection2 = track2.KeyframeReached:connect(keyFrameReachedFunc)
        end
    end
end

function playAnimation(p19, p20, p21)
    local v16 = rollAnimation(p19)
    local anim = t1[p19][v16].anim

    switchToAnim(anim, p19, p20, p21)
    v5 = false
end

function playEmote(animation, p22, p23)
    switchToAnim(animation, animation.Name, p22, p23)
    v5 = true
end

local v6 = ""
local track3, anim, connection3

function toolKeyFrameReachedFunc(p24)
    if p24 == "End" then
        playToolAnimation(v6, 0, Humanoid)
    end
end

function playToolAnimation(p25, p26, p27, priority)
    local v17 = rollAnimation(p25)
    local anim2 = t1[p25][v17].anim

    if anim ~= anim2 then
        if track3 ~= nil then
            track3:Stop()
            track3:Destroy()
            p26 = 0
        end

        track3 = p27:LoadAnimation(anim2)

        if priority then
            track3.Priority = priority
        end

        track3:Play(p26)
        v6 = p25
        anim = anim2
        connection3 = track3.KeyframeReached:connect(toolKeyFrameReachedFunc)
    end
end

function stopToolAnimations()
    local v18 = v6

    if connection3 ~= nil then
        connection3:disconnect()
    end

    v6 = ""
    anim = nil

    if track3 ~= nil then
        track3:Stop()
        track3:Destroy()
        track3 = nil
    end

    return v18
end

function onRunning(p28)
    if (v2 and v5 and Humanoid.MoveDirection == Vector3.new(0, 0, 0) and Humanoid.WalkSpeed or 0.75) < p28 then
        playAnimation("walk", 0.2, Humanoid)
        setAnimationSpeed(p28 / 16)
        standingName = "Running"
    elseif t3[v4] == nil and not v5 then
        playAnimation("idle", 0.2, Humanoid)
        standingName = "Standing"
    end
end

function onDied()
    standingName = "Dead"
end

function onJumping()
    playAnimation("jump", 0.1, Humanoid)
    n3 = 0.31
    standingName = "Jumping"
end

function onClimbing(p29)
    playAnimation("climb", 0.1, Humanoid)
    setAnimationSpeed(p29 / 5)
    standingName = "Climbing"
end

function onGettingUp()
    standingName = "GettingUp"
end

function onFreeFall()
    if n3 <= 0 then
        playAnimation("fall", 0.2, Humanoid)
    end

    standingName = "FreeFall"
end

function onFallingDown()
    standingName = "FallingDown"
end

function onSeated()
    standingName = "Seated"
end

function onPlatformStanding()
    standingName = "PlatformStanding"
end

function onSwimming(p30)
    if p30 > 1 then
        playAnimation("swim", 0.4, Humanoid)
        setAnimationSpeed(p30 / 10)
        standingName = "Swimming"
    else
        playAnimation("swimidle", 0.4, Humanoid)
        standingName = "Standing"
    end
end

function animateTool()
    if noneName == "None" then
        playToolAnimation("toolnone", 0.1, Humanoid, Enum.AnimationPriority.Idle)
    elseif noneName == "Slash" then
        playToolAnimation("toolslash", 0, Humanoid, Enum.AnimationPriority.Action)
    elseif noneName == "Lunge" then
        playToolAnimation("toollunge", 0, Humanoid, Enum.AnimationPriority.Action)
    end
end

function getToolAnim(parent)
    for _, child in ipairs(parent:GetChildren()) do
        if child.Name == "toolanim" and child.className == "StringValue" then
            return child
        end
    end

    return nil
end

local n4 = 0

function stepAnimate(p31)
    local v19 = p31 - n4

    n4 = p31

    if n3 > 0 then
        n3 -= v19
    end

    if standingName == "FreeFall" and n3 <= 0 then
        playAnimation("fall", 0.2, Humanoid)
    else
        if standingName == "Seated" then
            playAnimation("sit", 0.5, Humanoid)

            return
        end

        if standingName == "Running" then
            playAnimation("walk", 0.2, Humanoid)
        elseif standingName == "Dead"
            or standingName == "GettingUp"
            or standingName == "FallingDown"
            or standingName == "Seated"
            or standingName == "PlatformStanding" then
            stopAllAnimations()
        end
    end

    local Tool = Parent:FindFirstChildOfClass("Tool")

    if Tool and Tool:FindFirstChild("Handle") then
        local toolAnim = getToolAnim(Tool)

        if toolAnim then
            noneName = toolAnim.Value
            toolAnim.Parent = nil
            n2 = p31 + 0.3
        end

        if n2 < p31 then
            n2 = 0
            noneName = "None"
        end

        animateTool()
    else
        stopToolAnimations()
        noneName = "None"
        anim = nil
        n2 = 0
    end
end

Humanoid.Died:connect(onDied)
Humanoid.Running:connect(onRunning)
Humanoid.Jumping:connect(onJumping)
Humanoid.Climbing:connect(onClimbing)
Humanoid.GettingUp:connect(onGettingUp)
Humanoid.FreeFalling:connect(onFreeFall)
Humanoid.FallingDown:connect(onFallingDown)
Humanoid.Seated:connect(onSeated)
Humanoid.PlatformStanding:connect(onPlatformStanding)
Humanoid.Swimming:connect(onSwimming)
game:GetService("Players").LocalPlayer.Chatted:connect(function(message)
    local v20 = ""

    if string.sub(message, 1, 3) == "/e " then
        v20 = string.sub(message, 4)
    elseif string.sub(message, 1, 7) == "/emote " then
        v20 = string.sub(message, 8)
    end

    if standingName == "Standing" and t3[v20] ~= nil then
        playAnimation(v20, 0.1, Humanoid)
    end
end)

local PlayEmote = script:WaitForChild("PlayEmote")

function PlayEmote.OnInvoke(p32)
    if standingName ~= "Standing" then
        return
    end

    if t3[p32] ~= nil then
        playAnimation(p32, 0.1, Humanoid)

        if v3 then
            return true, track
        end
    else
        if not (typeof(p32) == "Instance" and p32:IsA("Animation")) then
            return false
        end

        playEmote(p32, 0.1, Humanoid)

        if v3 then
            return true, track
        end
    end

    return true
end

if Parent.Parent ~= nil then
    playAnimation("idle", 0.1, Humanoid)
    standingName = "Standing"
end

while Parent.Parent ~= nil do
    local _, v21 = wait(0.1)

    stepAnimate(v21)
end
