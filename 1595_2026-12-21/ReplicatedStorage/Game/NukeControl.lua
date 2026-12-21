local LocalPlayer = game:GetService("Players").LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Silo = require(ReplicatedStorage.Game.Silo)
local Nuke = require(ReplicatedStorage.Game.Nuke)
local Shockwave = require(ReplicatedStorage.Game.Shockwave)
local Falling = require(ReplicatedStorage.Game.Falling)
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local Confirmation = require(ReplicatedStorage.Module.Confirmation)
local Audio = require(ReplicatedStorage.Std.Audio)
local CamShaker = require(ReplicatedStorage.Game.CamShaker.CamShaker)
local Format = require(ReplicatedStorage.Module.Format)
local UI = require(ReplicatedStorage.Module.UI)
local Joint = require(ReplicatedStorage.Std.Joint)
local CircleAction = UI.CircleAction
local Event

local function SetVisible(parent, visible)
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("BasePart") then
            child.Transparency = if visible then 0 else 1
        end

        SetVisible(child, visible)
    end
end

local NukeControl = {}

function NukeControl.Init(p1)
    Event = p1.Event

    local em = p1.em

    function em.lbn44azs(p2)
        assert(p2 ~= nil)
        assert(p2.Nuke ~= nil)
        assert(p2.Shockwave ~= nil)

        local sound = Audio.ObjectLocal(LocalPlayer, 9058580326, {
            Looped = true,
            Volume = 0,
            Pitch = 0.35
        })

        Audio.FadeTo(sound, 0.5, 5)

        local silo = Silo.new(workspace:WaitForChild("Silo", 1))
        local v1 = silo.Model.Tube.Position + Vector3.new(0, silo.Model.Tube.Size.Y * 0.5, 0)
        local renderPriority = Enum.RenderPriority.Camera.Value + 1
        local camShaker = CamShaker.new(renderPriority, function(p3)
            CurrentCamera.CFrame *= p3
        end)

        camShaker:Start()

        local nuke = Nuke.new()

        silo:Open()

        local startTime = tick()
        local connection

        connection = RunService.Heartbeat:Connect(function()
            local alpha = (tick() - startTime) / 5

            if alpha > 1 then
                alpha = 1
                connection:Disconnect()
            end

            local v2 = 48 * (1 - alpha) + 12 * alpha

            nuke.Model:SetPrimaryPartCFrame(CFrame.new(v1) * CFrame.Angles(1.5707963267948966, 0, 0) * CFrame.new(0, 0, v2))
        end)
        silo.OnOpened:Connect(function()
            p2.Nuke.Origin = nuke.Model.PrimaryPart.CFrame.p
            nuke:Launch(p2.Nuke)
            Audio.ObjectLocal(LocalPlayer, 2205008075)

            local sound2 = Audio.ObjectLocal(LocalPlayer, 4828205974, {
                Volume = 0,
                Looped = true
            })

            Audio.FadeTo(sound2, 0.8, 0.5)

            local v3 = camShaker:ShakeSustain(CamShaker.Presets.Vibration)

            nuke.OnImpact:Connect(function()
                Audio.FadeTo(sound, 0, 5)
                delay(5, function()
                    sound:Destroy()
                end)
                Audio.ObjectLocal(LocalPlayer, 2205008239, {
                    Volume = 1
                })
                camShaker:Shake(CamShaker.Presets.Explosion)
                v3:StartFadeOut(1)
                Audio.FadeTo(sound2, 0, 0.5)
                delay(0.5, function()
                    sound2:Destroy()
                    sound2 = nil
                end)

                local clone = ReplicatedStorage.Resource.MushroomCloud:Clone()

                clone.CFrame = CFrame.new(p2.Nuke.Target) + Vector3.new(0, 261.646, 0)
                clone.Transparency = 1
                clone.Parent = workspace

                local function FadeInCloud()
                    local startTime = tick()
                    local connection

                    connection = RunService.Heartbeat:Connect(function()
                        local alpha = (tick() - startTime) / 5

                        if alpha > 1 then
                            alpha = 1
                            connection:Disconnect()
                        end

                        clone.Transparency = 1 * (1 - alpha) + 0 * alpha
                    end)
                end

                local function FadeOutCloud()
                    local startTime = tick()
                    local connection

                    connection = RunService.Heartbeat:Connect(function()
                        local alpha = (tick() - startTime) / 2

                        if alpha > 1 then
                            alpha = 1
                            connection:Disconnect()
                        end

                        clone.Transparency = 0 * (1 - alpha) + 1 * alpha
                    end)
                end

                local startTime = tick()
                local connection

                connection = RunService.Heartbeat:Connect(function()
                    local alpha = (tick() - startTime) / 5

                    if alpha > 1 then
                        alpha = 1
                        connection:Disconnect()
                    end

                    clone.Transparency = 1 * (1 - alpha) + 0 * alpha
                end)

                local shockwave = Shockwave.new(p2.Nuke.Target, p2.Shockwave)

                shockwave.OnPastLocalPlayer:Connect(function()
                    Event:FireServer("wgimfu2a")

                    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

                    if LocalVehiclePacket ~= nil then
                        if LocalVehiclePacket.Make == "AdminNuke" and not LocalVehiclePacket.Passenger then
                            VehicleUtils.Classes.Chassis.runAction(true)

                            return
                        end

                        CharacterUtil.OnJump()
                        task.wait(0.1)
                    end

                    Falling.StartRagdolling(5)
                end)
                shockwave.OnDestroyed:Connect(function()
                    camShaker:Stop()

                    local startTime = tick()
                    local connection

                    connection = RunService.Heartbeat:Connect(function()
                        local alpha = (tick() - startTime) / 2

                        if alpha > 1 then
                            alpha = 1
                            connection:Disconnect()
                        end

                        clone.Transparency = 0 * (1 - alpha) + 1 * alpha
                    end)
                end)
            end)
        end)
    end

    function em.nckv306l()
        local ok, result = pcall(function()
            return MarketplaceService:GetProductInfo(980194938, Enum.InfoType.Product)
        end)
        local PriceInRobux = ok and result and result.PriceInRobux or 16000
        local confirmation = Confirmation.new("Do you want to buy Uranium to launch a Nuke?")

        confirmation.OnYes:Connect(function()
            confirmation = nil

            local confirmation2 = Confirmation.new(string.format(
                "Are you SURE? It costs %s Robux.",
                Format.Comma(PriceInRobux)
            ))

            confirmation2.OnYes:Connect(function()
                MarketplaceService:PromptProductPurchase(LocalPlayer, 980194938)
                confirmation2 = nil
            end)
            confirmation2.OnNo:Connect(function()
                confirmation2 = nil
            end)
        end)
        confirmation.OnNo:Connect(function()
            confirmation = nil
        end)
    end

    local function Action(_, p5)
        if p5 then
            -- decoded: "g4hj2pne"
            Event:FireServer("g" .. "" .. ("qc2jh4m"):sub(3, 6):reverse() .. "" .. "" .. ("ghipv1"):sub(4, 4):reverse():reverse():reverse() .. "" .. "" .. ("xhonl"):sub(4, 4):reverse() .. "" .. "e")

            return true
        end
    end

    local nukeUranium

    local function AddedFun(nukeUranium2)
        nukeUranium = nukeUranium2

        local Button = nukeUranium2:WaitForChild("Button")
        local t1 = {
            Name = "Launch Nuke",
            Timed = true,
            Duration = 3,
            Dist = 10,
            Part = Button,
            ValidRoot = Button.Parent,
            Callback = Action
        }

        CircleAction.Add(t1, nukeUranium2)
    end

    local function RemovedFun(nukeUranium2)
        nukeUranium = nil
        CircleAction.Remove(nukeUranium2)
    end

    for _, nukeUranium2 in ipairs(CollectionService:GetTagged("NukeUranium")) do
        AddedFun(nukeUranium2)
    end

    CollectionService:GetInstanceAddedSignal("NukeUranium"):Connect(AddedFun)
    CollectionService:GetInstanceRemovedSignal("NukeUranium"):Connect(RemovedFun)

    function em.grxt9i9k(visible)
        if nukeUranium ~= nil then
            local Visual = nukeUranium:FindFirstChild("Visual")

            if Visual ~= nil then
                SetVisible(Visual, visible)
            end
        end
    end

    CollectionService:GetInstanceAddedSignal("C4Nuke"):Connect(function(c4Nuke)
        local renderPriority = Enum.RenderPriority.Camera.Value + 1
        local camShaker = CamShaker.new(renderPriority, function(p6)
            CurrentCamera.CFrame *= p6
        end)

        camShaker:Start()
        Audio.ObjectLocal(LocalPlayer, 2205008075)

        local sound = Audio.ObjectLocal(LocalPlayer, 4828205974, {
            Volume = 0,
            Looped = true
        })

        Audio.FadeTo(sound, 0.8, 0.5)

        local v4 = camShaker:ShakeSustain(CamShaker.Presets.Vibration)
        local clone = ReplicatedStorage.Resource.Nuke:Clone()
        local Base = clone.Base

        clone.PrimaryPart = Base

        local Position = (c4Nuke.CFrame * CFrame.new(0, 0, -400)).Position
        local Position2 = (c4Nuke.CFrame * CFrame.new(0, 0, 0)).Position

        clone.Parent = workspace
        Joint.WeldAllTo(clone, Base)
        Base.Anchored = true
        clone:PivotTo(CFrame.new(Position, Position2))

        local v5 = Base.CFrame - Base.CFrame.Position

        TweenService:Create(
            Base,
            TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            {
                CFrame = v5 + Position2
            }
        ):Play()
        task.wait(2)
        clone:Destroy()
        Audio.ObjectLocal(LocalPlayer, 2205008239, {
            Volume = 1
        })
        v4:StartFadeOut(1)
        camShaker:Shake(CamShaker.Presets.Explosion)
        Audio.FadeTo(sound, 0, 0.5)
        task.delay(0.5, function()
            sound:Destroy()
            sound = nil
        end)
        Shockwave.new(Position2, {
            Duration = 1,
            MaxRadius = 150,
            EndTransparency = 1,
            StartTransparency = 0,
            FxDisabled = true
        }).OnDestroyed:Connect(function()
            camShaker:Stop()
        end)
    end)
end

return NukeControl
