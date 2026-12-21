local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local RunService = game:GetService("RunService")

return function(parent)
    local maid = Maid.new()
    local AnimationsFolder = parent:FindFirstChild("AnimationsFolder")

    if not AnimationsFolder then
        AnimationsFolder = Instance.new("Folder")
        AnimationsFolder.Name = "AnimationsFolder"
        AnimationsFolder.Parent = parent

        for _, child in script.Parent:FindFirstChild("Res"):FindFirstChild("DefaultAnimations"):GetChildren() do
            child:Clone().Parent = AnimationsFolder
        end
    end

    local Humanoid = parent:FindFirstChild("Humanoid")
    local standingName = "Standing"
    local ScaleDampeningPercent = Humanoid:FindFirstChild("ScaleDampeningPercent")
    local n1 = 0
    local n2 = 0
    local t1 = {
        x = 0,
        y = 0
    }
    local n3 = 0
    local v1 = ""
    local anim, track, connection
    local n4 = 1
    local seen = {}
    local t2 = {}
    local t3 = {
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
    local t4 = {}
    local t5 = {}
    local v2 = t4
    local t6 = {
        wave = false,
        point = false,
        dance = true,
        dance2 = true,
        dance3 = true,
        laugh = false,
        cheer = false
    }

    math.randomseed(tick())

    local function destroyWalkAnimations()
        for _, value in pairs(t4) do
            if value.track then
                value.track:Stop()
                value.track:Destroy()
                value.track = nil
            end
        end

        for _, value in pairs(t5) do
            if value.track then
                value.track:Stop()
                value.track:Destroy()
                value.track = nil
            end
        end

        n2 = 0
    end

    local playAnimation, x, x2, y, y2

    local function resetVelocityBounds(_)
        x2 = 0
        x = 0
        y2 = 0
        y = 0
    end

    local function updateVelocityBounds(p2)
        if p2 then
            if x < p2.x then
                x = p2.x
            end

            if y < p2.y then
                y = p2.y
            end

            if p2.x < x2 then
                x2 = p2.x
            end

            if p2.y < y2 then
                y2 = p2.y
            end
        end
    end

    local function checkStrafingEnabled(_)
        if x == 0 or x2 == 0 or y == 0 or y2 == 0 then
            if v2 ~= t4 then
            end
        else
            if t4.run and t4.walk then
                if v2 ~= t4 then
                    v2 = t4
                    warn("Strafing reenabled")
                end

                return
            end

            if v2 == t4 then
                warn("Strafe blending disabled.  Run and walk must be strafing-friendly.")
            end
        end

        v2 = t5
    end

    local function setupWalkAnimations()
        x2 = 0
        x = 0
        y2 = 0
        y = 0

        for _, value in pairs(t4) do
            local lv = value.lv

            if lv then
                if x < lv.x then
                    x = lv.x
                end

                if y < lv.y then
                    y = lv.y
                end

                if lv.x < x2 then
                    x2 = lv.x
                end

                if lv.y < y2 then
                    y2 = lv.y
                end
            end
        end

        checkStrafingEnabled()

        for key, value in pairs(v2) do
            value.track = Humanoid:LoadAnimation(t2[key][1].anim)
            value.track.Priority = Enum.AnimationPriority.Core
        end
    end

    local function replaceLocomotionTrack(name, lv)
        local v5 = false

        if v1 == "walk" and v2[name] then
            destroyWalkAnimations()
            v5 = true
        end

        if lv then
            t4[name] = {
                lv = lv,
                speed = lv.Magnitude
            }
        else
            t4[name] = nil
        end

        if name == "run" or name == "walk" then
            if lv then
                t5[name] = t4[name]
            else
                local speed = if name == "run" then 12.8 else 6.4

                t5[name] = {
                    lv = Vector2.new(0, speed),
                    speed = speed
                }
                t4[name] = nil
            end
        end

        if v5 then
            setupWalkAnimations()
            n3 = 0
        end
    end

    local function configureAnimationSet(name, p4)
        if t2[name] ~= nil then
            for _, connection in pairs(t2[name].connections) do
                connection:disconnect()
            end
        end

        t2[name] = {}
        t2[name].count = 0
        t2[name].totalWeight = 0
        t2[name].connections = {}

        local child = AnimationsFolder:FindFirstChild(name)

        if child ~= nil then
            table.insert(
                t2[name].connections,
                child.ChildAdded:connect(function(_)
                    configureAnimationSet(name, p4)
                end)
            )
            table.insert(
                t2[name].connections,
                child.ChildRemoved:connect(function(_)
                    configureAnimationSet(name, p4)
                end)
            )

            for _, child in pairs(child:GetChildren()) do
                if child:IsA("Animation") then
                    local Weight = child:FindFirstChild("Weight")
                    local weight = if Weight ~= nil then Weight.Value else 1

                    t2[name].count += 1

                    local count = t2[name].count

                    t2[name][count] = {}
                    t2[name][count].anim = child
                    t2[name][count].weight = weight
                    t2[name].totalWeight += t2[name][count].weight
                    table.insert(
                        t2[name].connections,
                        child.Changed:connect(function(_)
                            configureAnimationSet(name, p4)
                        end)
                    )
                    table.insert(
                        t2[name].connections,
                        child.ChildAdded:connect(function(_)
                            configureAnimationSet(name, p4)
                        end)
                    )
                    table.insert(
                        t2[name].connections,
                        child.ChildRemoved:connect(function(_)
                            configureAnimationSet(name, p4)
                        end)
                    )
                    replaceLocomotionTrack(name, (child:GetAttribute("LinearVelocity")))
                end
            end
        end

        if t2[name].count <= 0 then
            for key, value in pairs(p4) do
                t2[name][key] = {}
                t2[name][key].anim = Instance.new("Animation")
                t2[name][key].anim.Name = name
                t2[name][key].anim.AnimationId = value.id
                t2[name][key].weight = value.weight
                t2[name].count += 1
                t2[name].totalWeight += value.weight
            end
        end

        for _, value in pairs(t2) do
            for i = 1, value.count do
                if seen[value[i].anim.AnimationId] == nil then
                    Humanoid:LoadAnimation(value[i].anim)
                    seen[value[i].anim.AnimationId] = true
                end
            end
        end
    end

    local function scriptChildModified(child)
        local v6 = t3[child.Name]

        if v6 ~= nil then
            configureAnimationSet(child.Name, v6)
        elseif child:isA("StringValue") then
            t3[child.Name] = {}
            configureAnimationSet(child.Name, t3[child.Name])
        end
    end

    maid:GiveTask(AnimationsFolder.ChildAdded:connect(scriptChildModified))
    maid:GiveTask(AnimationsFolder.ChildRemoved:connect(scriptChildModified))
    maid:GiveTask(function()
        for _, value in t2 do
            for _, connection in value.connections do
                connection:Disconnect()
            end
        end
    end)

    local Animator = if Humanoid then Humanoid:FindFirstChildOfClass("Animator") else nil

    if not Animator then
        if RunService:IsServer() then
            Animator = Instance.new("Animator")
            assert(Animator).Parent = Humanoid
        else
            Animator = Humanoid
        end
    end

    if Animator then
        local PlayingAnimationTracks = Animator:GetPlayingAnimationTracks()

        for _, playingAnimationTrack in ipairs(PlayingAnimationTracks) do
            playingAnimationTrack:Stop(0)
            playingAnimationTrack:Destroy()
        end
    end

    for name, value in pairs(t3) do
        configureAnimationSet(name, value)
    end

    for _, child2 in AnimationsFolder:GetChildren() do
        if child2:isA("StringValue") then
            t3[child2.Name] = {}
            configureAnimationSet(child2.Name, t3[child2.Name])
        end
    end

    local noneName = "None"
    local n5 = 0
    local n6 = 0
    local v3 = false

    local function stopAllAnimations()
        local v7 = v1

        if t6[v7] ~= nil and t6[v7] == false then
            v7 = "idle"
        end

        if v3 then
            v7 = "idle"
            v3 = false
        end

        v1 = ""
        anim = nil

        if connection ~= nil then
            connection:disconnect()
        end

        if track ~= nil then
            track:Stop()
            track:Destroy()
            track = nil
        end

        for _, value in pairs(v2) do
            if value.track then
                value.track:Stop()
                value.track:Destroy()
                value.track = nil
            end
        end

        return v7
    end

    local function getHeightScale()
        if not Humanoid or not Humanoid.AutomaticScalingEnabled then
            return 1
        end

        local heightScale = Humanoid.HipHeight / 2

        if ScaleDampeningPercent == nil then
            ScaleDampeningPercent = Humanoid:FindFirstChild("ScaleDampeningPercent")
        end

        if ScaleDampeningPercent ~= nil then
            heightScale = 1 + (Humanoid.HipHeight - 2) * ScaleDampeningPercent.Value / 2
        end

        return heightScale
    end

    local function signedAngle(p10, p11)
        return -math.atan2(p10.x * p11.y - p10.y * p11.x, p10.x * p11.x + p10.y * p11.y)
    end

    local function get2DWeight(p12, lv, p13, p14, speed, p15)
        local v8 = 0.5 * (speed + p15)
        local t8 = {
            x = (p14 - speed) / v8,
            y = 2 * -math.atan2(lv.x * p12.y - lv.y * p12.x, lv.x * p12.x + lv.y * p12.y)
        }
        local t9 = {
            x = (p15 - speed) / v8,
            y = 2 * -math.atan2(lv.x * p13.y - lv.y * p13.x, lv.x * p13.x + lv.y * p13.y)
        }
        local v9 = 0.0001 + (t9.x * t9.x + t9.y * t9.y)

        return (math.clamp(1 - (t8.x * t9.x + t8.y * t9.y) / v9, 0, 1))
    end

    local function blend2D(p16, p17)
        local t10 = {}
        local n8 = 0

        for key, value in pairs(v2) do
            if p16.x * value.lv.x < 0 or p16.y * value.lv.y < 0 then
                t10[key] = 0
            else
                t10[key] = (1/0)

                for _, v13 in pairs(v2) do
                    if not (p16.x * v13.lv.x < 0 or p16.y * v13.lv.y < 0) then
                        t10[key] = math.min(t10[key], (get2DWeight(p16, value.lv, v13.lv, p17, value.speed, v13.speed)))
                    end
                end

                n8 += t10[key]
            end
        end

        local n9 = 0
        local n10 = 0
        local n11 = 0

        for key, value in pairs(v2) do
            if t10[key] / n8 > 0.1 then
                n9 += t10[key]
                n10 += t10[key] * value.lv.x
                n11 += t10[key] * value.lv.y
            else
                t10[key] = 0
            end
        end

        local v10 = n10 * n10 + n11 * n11
        local v11 = if v10 > 0.0001 then math.sqrt(p17 * p17 / v10) else 0
        local v12

        if not Humanoid or not Humanoid.AutomaticScalingEnabled then
            v12 = 1
        else
            local v14 = Humanoid.HipHeight / 2

            if ScaleDampeningPercent == nil then
                ScaleDampeningPercent = Humanoid:FindFirstChild("ScaleDampeningPercent")
            end

            if ScaleDampeningPercent ~= nil then
                v14 = 1 + (Humanoid.HipHeight - 2) * ScaleDampeningPercent.Value / 2
            end

            v12 = v14
        end

        local speed = v11 / v12
        local TimePosition = 0

        for _, value in pairs(v2) do
            if value.track.IsPlaying then
                TimePosition = value.track.TimePosition
                break
            end
        end

        for key, value in pairs(v2) do
            if t10[key] > 0 then
                if not value.track.IsPlaying then
                    value.track:Play(0.2)
                    value.track.TimePosition = TimePosition
                end

                local weight = math.max(0.0001, t10[key] / n9)

                value.track:AdjustWeight(weight, 0.2)
                value.track:AdjustSpeed(speed)
            else
                value.track:Stop(0.2)
            end
        end
    end

    local function getWalkDirection()
        local WalkToPoint = Humanoid.WalkToPoint
        local WalkToPart = Humanoid.WalkToPart

        if Humanoid.MoveDirection ~= Vector3.new(0, 0, 0) or not WalkToPart and WalkToPoint == Vector3.new(0, 0, 0) then
            return Humanoid.MoveDirection
        end

        local v15 = if WalkToPart then WalkToPart.CFrame:PointToWorldSpace(WalkToPoint) else WalkToPoint
        local walkDirection = Vector3.new(0, 0, 0)

        if Humanoid.RootPart then
            local v16 = v15 - Humanoid.RootPart.CFrame.Position

            walkDirection = Vector3.new(v16.x, 0, v16.z)

            local Magnitude = walkDirection.Magnitude

            if Magnitude > 0.01 then
                walkDirection /= Magnitude
            end
        end

        return walkDirection
    end

    local function updateVelocity(p18)
        if v2 == t4 then
            local walkDirection = getWalkDirection()

            if not Humanoid.RootPart then
                return
            end

            local CFrame = Humanoid.RootPart.CFrame

            if not (math.abs(CFrame.UpVector.Y) < 0.0001 or standingName ~= "Running" or n1 < 0.001) then
                local LookVector = CFrame.LookVector
                local vector = Vector3.new(LookVector.X, 0, LookVector.Z)

                vector /= vector.Magnitude

                local dot = walkDirection:Dot(vector)

                if dot <= 0 and dot > -0.05 then
                    dot = 0.0001
                end

                local x = vector.X * walkDirection.Z - vector.Z * walkDirection.X
                local vector2 = Vector2.new(x, dot)
                local v17 = Vector2.new(vector2.x - t1.x, vector2.y - t1.y)

                if v17:Dot(v17) > 0.001 or math.abs(n1 - n2) > 0.01 or p18 - n3 > 1 then
                    t1 = vector2
                    n2 = n1
                    n3 = p18
                    blend2D(t1, n2)
                end
            else
                for _, value in pairs(v2) do
                    if value.track then
                        value.track:AdjustWeight(0.0001, 0.2)
                    end
                end
            end
        elseif math.abs(n1 - n2) > 0.01 or p18 - n3 > 1 then
            n2 = n1
            n3 = p18
            blend2D(Vector2.yAxis, n2)
        end
    end

    local function setAnimationSpeed(animationSpeed)
        if v1 ~= "walk" and animationSpeed ~= n4 then
            n4 = animationSpeed
            track:AdjustSpeed(n4)
        end
    end

    local function keyFrameReachedFunc(p19)
        if p19 == "End" then
            local v18 = v1

            if t6[v18] ~= nil and t6[v18] == false then
                v18 = "idle"
            end

            if v3 then
                if track.Looped then
                    return
                end

                v18 = "idle"
                v3 = false
            end

            local v19 = n4

            playAnimation(v18, 0.15, Humanoid)

            if v1 ~= "walk" and v19 ~= n4 then
                n4 = v19
                track:AdjustSpeed(n4)
            end
        end
    end

    local function rollAnimation(p20)
        local v20 = math.random(1, t2[p20].totalWeight)
        local n12 = 1

        while t2[p20][n12].weight < v20 do
            v20 -= t2[p20][n12].weight
            n12 += 1
        end

        return n12
    end

    local function switchToAnim(anim2, p21, p22, humanoid)
        if anim2 ~= anim then
            if track ~= nil then
                track:Stop(p22)
                track:Destroy()
            end

            if connection ~= nil then
                connection:disconnect()
            end

            n4 = 1
            v1 = p21
            anim = anim2

            if p21 == "walk" then
                setupWalkAnimations()
            else
                destroyWalkAnimations()
                track = humanoid:LoadAnimation(anim2)
                track.Priority = Enum.AnimationPriority.Core
                track:Play(p22)
                connection = track.KeyframeReached:connect(keyFrameReachedFunc)
            end
        end
    end

    function playAnimation(p23, p24, humanoid)
        local v21 = rollAnimation(p23)
        local anim = t2[p23][v21].anim

        switchToAnim(anim, p23, p24, humanoid)
        v3 = false
    end

    local v4 = ""
    local track2, anim2, connection2, playToolAnimation

    local function toolKeyFrameReachedFunc(p25)
        if p25 == "End" then
            playToolAnimation(v4, 0, Humanoid)
        end
    end

    function playToolAnimation(p26, p27, humanoid, priority)
        local v22 = rollAnimation(p26)
        local anim3 = t2[p26][v22].anim

        if anim2 ~= anim3 then
            if track2 ~= nil then
                track2:Stop()
                track2:Destroy()
                p27 = 0
            end

            track2 = humanoid:LoadAnimation(anim3)

            if priority then
                track2.Priority = priority
            end

            track2:Play(p27)
            v4 = p26
            anim2 = anim3
            connection2 = track2.KeyframeReached:connect(toolKeyFrameReachedFunc)
        end
    end

    local function stopToolAnimations()
        local v23 = v4

        if connection2 ~= nil then
            connection2:disconnect()
        end

        v4 = ""
        anim2 = nil

        if track2 ~= nil then
            track2:Stop()
            track2:Destroy()
            track2 = nil
        end

        return v23
    end

    local function onRunning(p28)
        local WalkSpeed = v3 and Humanoid.MoveDirection == Vector3.new(0, 0, 0) and Humanoid.WalkSpeed or 0.75

        n1 = p28

        if WalkSpeed < p28 then
            playAnimation("walk", 0.2, Humanoid)

            if standingName ~= "Running" then
                standingName = "Running"
                updateVelocity(0)
            end
        elseif t6[v1] == nil and not v3 then
            playAnimation("idle", 0.2, Humanoid)
            standingName = "Standing"
        end
    end

    local function onDied()
        standingName = "Dead"
    end

    local function onJumping()
        playAnimation("jump", 0.1, Humanoid)
        n6 = 0.31
        standingName = "Jumping"
    end

    local function onClimbing(p29)
        playAnimation("climb", 0.1, Humanoid)

        local v24 = p29 / 5

        if v1 ~= "walk" and v24 ~= n4 then
            n4 = v24
            track:AdjustSpeed(n4)
        end

        standingName = "Climbing"
    end

    local function onGettingUp()
        standingName = "GettingUp"
    end

    local function onFreeFall()
        if n6 <= 0 then
            playAnimation("fall", 0.2, Humanoid)
        end

        standingName = "FreeFall"
    end

    local function onFallingDown()
        standingName = "FallingDown"
    end

    local function onSeated()
        standingName = "Seated"
    end

    local function onPlatformStanding()
        standingName = "PlatformStanding"
    end

    local function onSwimming(p30)
        if p30 > 1 then
            playAnimation("swim", 0.4, Humanoid)

            local v25 = p30 / 10

            if v1 ~= "walk" and v25 ~= n4 then
                n4 = v25
                track:AdjustSpeed(n4)
            end

            standingName = "Swimming"
        else
            playAnimation("swimidle", 0.4, Humanoid)
            standingName = "Standing"
        end
    end

    local function animateTool()
        if noneName == "None" then
            playToolAnimation("toolnone", 0.1, Humanoid, Enum.AnimationPriority.Idle)
        elseif noneName == "Slash" then
            playToolAnimation("toolslash", 0, Humanoid, Enum.AnimationPriority.Action)
        elseif noneName == "Lunge" then
            playToolAnimation("toollunge", 0, Humanoid, Enum.AnimationPriority.Action)
        end
    end

    local function getToolAnim(tool)
        for _, child in ipairs(tool:GetChildren()) do
            if child.Name == "toolanim" and child.className == "StringValue" then
                return child
            end
        end

        return nil
    end

    local n7 = 0

    local function stepAnimate(p31)
        local v26 = p31 - n7

        n7 = p31

        if n6 > 0 then
            n6 -= v26
        end

        if standingName == "FreeFall" and n6 <= 0 then
            playAnimation("fall", 0.2, Humanoid)
        else
            if standingName == "Seated" then
                playAnimation("sit", 0.5, Humanoid)

                return
            end

            if standingName == "Running" then
                playAnimation("walk", 0.2, Humanoid)
                updateVelocity(p31)
            elseif standingName == "Dead"
                or standingName == "GettingUp"
                or standingName == "FallingDown"
                or standingName == "Seated"
                or standingName == "PlatformStanding" then
                stopAllAnimations()
            end
        end

        local Tool = parent:FindFirstChildOfClass("Tool")

        if Tool and Tool:FindFirstChild("Handle") then
            local toolAnim = getToolAnim(Tool)

            if toolAnim then
                noneName = toolAnim.Value
                toolAnim.Parent = nil
                n5 = p31 + 0.3
            end

            if n5 < p31 then
                n5 = 0
                noneName = "None"
            end

            animateTool()

            return
        end

        if connection2 ~= nil then
            connection2:disconnect()
        end

        v4 = ""
        anim2 = nil

        if track2 ~= nil then
            track2:Stop()
            track2:Destroy()
            track2 = nil
        end

        noneName = "None"
        anim2 = nil
        n5 = 0
    end

    maid:GiveTask(Humanoid.Died:connect(onDied))
    maid:GiveTask(Humanoid.Running:connect(onRunning))
    maid:GiveTask(Humanoid.Jumping:connect(onJumping))
    maid:GiveTask(Humanoid.Climbing:connect(onClimbing))
    maid:GiveTask(Humanoid.GettingUp:connect(onGettingUp))
    maid:GiveTask(Humanoid.FreeFalling:connect(onFreeFall))
    maid:GiveTask(Humanoid.FallingDown:connect(onFallingDown))
    maid:GiveTask(Humanoid.Seated:connect(onSeated))
    maid:GiveTask(Humanoid.PlatformStanding:connect(onPlatformStanding))
    maid:GiveTask(Humanoid.Swimming:connect(onSwimming))

    if parent.Parent ~= nil then
        playAnimation("idle", 0.1, Humanoid)
        standingName = "Standing"
    end

    maid:GiveTask(RunService.Heartbeat:Connect(function()
        if parent.Parent == nil then
            maid:DoCleaning()
        else
            stepAnimate(os.clock())
        end
    end))
    maid:GiveTask(function()
        task.defer(function()
            if Animator then
                for _, playingAnimationTrack in Animator:GetPlayingAnimationTracks() do
                    playingAnimationTrack:Stop(0)
                    playingAnimationTrack:Destroy()
                end
            end
        end)
    end)

    local t7 = {}

    function t7.Destroy(_)
        maid:DoCleaning()
    end

    return t7
end
