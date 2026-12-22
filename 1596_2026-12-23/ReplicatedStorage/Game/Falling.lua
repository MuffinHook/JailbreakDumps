local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AlexRagdoll = require(ReplicatedStorage.Module.AlexRagdoll)
local Audio = require(ReplicatedStorage.Std.Audio)
local Signal = require(ReplicatedStorage.Std.Signal)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local Paraglide = require(ReplicatedStorage.Game.Paraglide)
local CharacterAnim = require(ReplicatedStorage.Game.CharacterAnim)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local HapticEffect = require(ReplicatedStorage.App.HapticEffect)
local LocalPlayer = Players.LocalPlayer
local JetPack
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local ControllerImage = require(ReplicatedStorage.ControllerImage)
local TagUtils = require(ReplicatedStorage.Tag.TagUtils)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local C4Consts = require(ReplicatedStorage.Game.C4.C4Consts)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
Vector3.new()
local Event, em, FallingGui

local function GuiUpdateInput()
    if UserInputService.GamepadEnabled then
        FallingGui.Button.Gamepad.Image = ControllerImage.getImageIdForKeyCode(Enum.KeyCode.ButtonA)
        FallingGui.Button.Gamepad.Visible = true
    else
        FallingGui.Button.Gamepad.Visible = false
    end
end

local function GuiPromptSkydive()
    FallingGui.Enabled = true
    FallingGui.Button.Image = ("rbxassetid://%d"):format(4915090302)

    if UserInputService.GamepadEnabled then
        FallingGui.Button.Gamepad.Image = ControllerImage.getImageIdForKeyCode(Enum.KeyCode.ButtonA)
        FallingGui.Button.Gamepad.Visible = true
    else
        FallingGui.Button.Gamepad.Visible = false
    end
end

local function GuiPromptParachute()
    FallingGui.Enabled = true
    FallingGui.Button.Image = ("rbxassetid://%d"):format(4915089706)

    if UserInputService.GamepadEnabled then
        FallingGui.Button.Gamepad.Image = ControllerImage.getImageIdForKeyCode(Enum.KeyCode.ButtonA)
        FallingGui.Button.Gamepad.Visible = true
    else
        FallingGui.Button.Gamepad.Visible = false
    end
end

local function GuiPromptNone()
    FallingGui.Enabled = false
end

local function GetHumanoid()
    local Character = LocalPlayer.Character

    if Character == nil then
        return nil
    end

    return Character:FindFirstChild("Humanoid")
end

local function getRootPart()
    local Character = LocalPlayer.Character

    if not Character then
        return
    end

    return Character.PrimaryPart
end

local function GetMass(parent)
    assert(parent)

    local total = 0

    for _, child in next, parent:GetChildren() do
        if child:IsA("BasePart") then
            total += child:GetMass()
        end

        total += GetMass(child)
    end

    return total
end

local signal = Signal.new()
local signal2 = Signal.new()
local signal3 = Signal.new()
local started = false
local v1 = false
local lastTime = 0
local v2 = false
local v3 = false

local function IsSkydiving()
    return v2
end

local function IsRagdolling()
    return started
end

local skydiveTrack, VectorForce, Mass
local n1 = 0
local n2 = 0
local n3 = 0
local sound, connection, v4

local function StartSkydiving()
    assert(v2 == false)

    local Character = LocalPlayer.Character
    local Humanoid = if Character == nil then nil else Character:FindFirstChild("Humanoid")

    if Humanoid == nil then
        return false
    end

    v2 = true

    if skydiveTrack then
        skydiveTrack:Stop()
        skydiveTrack = nil
    end

    skydiveTrack = CharacterAnim.getSkydiveTrack()
    skydiveTrack:Play(0.3)
    Mass = GetMass(Humanoid.Parent)
    VectorForce = Instance.new("VectorForce")
    VectorForce.Force = Vector3.new(0, 0, 0)
    VectorForce.Attachment0 = CharacterUtils.getRootAttachment(Humanoid.RootPart)
    VectorForce.Parent = Humanoid.RootPart
    FallingGui.Enabled = true
    FallingGui.Button.Image = ("rbxassetid://%d"):format(4915089706)

    if UserInputService.GamepadEnabled then
        FallingGui.Button.Gamepad.Image = ControllerImage.getImageIdForKeyCode(Enum.KeyCode.ButtonA)
        FallingGui.Button.Gamepad.Visible = true
    else
        FallingGui.Button.Gamepad.Visible = false
    end

    if sound ~= nil then
        sound:Stop()
        sound:Destroy()
        sound = nil
    end

    sound = Audio.ObjectLocal(LocalPlayer.PlayerGui, 9058653424, {
        Volume = 0,
        Looped = true
    })

    if connection then
        connection:Disconnect()
        connection = nil
    end

    connection = Audio.FadeTo(sound, 0.4, 4)

    if v4 then
        v4:Destroy()
    end

    v4 = HapticEffect.basic(0.15, (1/0))
end

local function StopSkydiving()
    assert(v2 == true)
    v2 = false

    if skydiveTrack then
        skydiveTrack:Stop()
        skydiveTrack = nil
    end

    if VectorForce then
        VectorForce:Destroy()
    end

    if sound then
        local v5 = sound

        sound = nil

        if connection then
            connection:Disconnect()
            connection = nil
        end

        connection = Audio.FadeTo(v5, 0, 0.1)
        delay(1, function()
            v5:Destroy()
            v5 = nil
        end)
    end

    if v4 then
        v4:Destroy()
        v4 = nil
    end
end

local function StartRagdolling(p1)
    if started == true then
        if p1 ~= nil then
            n1 = p1
        else
            n1 = 1.2
        end

        lastTime = tick()

        return true
    end

    local Character = LocalPlayer.Character
    local Humanoid = if Character == nil then nil else Character:FindFirstChild("Humanoid")

    if Humanoid == nil or Humanoid.Sit or Humanoid.PlatformStand then
        return false
    end

    for _, value in ipairs(InventoryItemSystem.getEquippedFor(LocalPlayer)) do
        if not InventoryItemSystem.toggleEquip(value) then
            return false
        end
    end

    if p1 ~= nil then
        n1 = p1
    else
        n1 = 1.2
    end

    signal:Fire()
    started = true
    lastTime = tick()

    local HumanoidParent = Humanoid.Parent

    AlexRagdoll.Ragdoll(HumanoidParent)
    signal2:Fire()
    -- decoded: "gvqr84d8"
    Event:FireServer("g" .. "" .. ("yvnfg0"):sub(2, 2):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("z0qrqzw"):sub(4, 5):reverse() .. "" .. "84d8")

    return true
end

local function StartFalling(p2)
    assert(v3 == false)
    n2 = p2
    v3 = true
end

local function StopFalling(p3)
    assert(v3 == true)
    v3 = false

    if v2 == true then
        StopSkydiving()
    end

    FallingGui.Enabled = false

    if p3 then
        local v6 = n2 - p3

        if v6 > 32 and started == false then
            local Character = LocalPlayer.Character
            local PrimaryPart = if not Character then nil else Character.PrimaryPart

            if PrimaryPart and not TagUtils.isPointInTag(PrimaryPart.Position, "NoRagdoll") then
                StartRagdolling()
            end
        end

        if v6 > 24 and not RunUtils.isTradeWorld() then
            local Character = LocalPlayer.Character
            local PrimaryPart = if not Character then nil else Character.PrimaryPart

            if PrimaryPart and not TagUtils.isPointInTag(PrimaryPart.Position, "NoFallDamage") then
                -- decoded: "f2uzisuo"
                Event:FireServer(
                    "f" .. ("h3a2k83"):sub(4, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("c5dzun"):sub(4, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("qivi8"):sub(2, 2):reverse() .. "" .. "" .. ("it36usfo"):sub(5, 6):reverse():reverse():reverse() .. "" .. "o",
                    v6
                )
            end
        end
    end

    n3 = 0
end

local function StartParachuting()
    assert(Paraglide.IsFlying() == false)

    if v3 == true then
        StopFalling()
    end

    Paraglide.Parachute()
    FallingGui.Enabled = true
    FallingGui.Button.Image = ("rbxassetid://%d"):format(4915090302)

    if UserInputService.GamepadEnabled then
        FallingGui.Button.Gamepad.Image = ControllerImage.getImageIdForKeyCode(Enum.KeyCode.ButtonA)
        FallingGui.Button.Gamepad.Visible = true
    else
        FallingGui.Button.Gamepad.Visible = false
    end
end

local function StopParachuting()
    assert(Paraglide.IsFlying() == true)
    Paraglide.ParachuteStop()
end

local t1 = {}
local raycastParams = RaycastParams.new()

raycastParams.FilterType = Enum.RaycastFilterType.Exclude

local Position, lastTime2

local function Heartbeat()
    local now = tick()

    if lastTime2 ~= nil then
        local _ = now - lastTime2
    end

    lastTime2 = now

    local Character = LocalPlayer.Character
    local Humanoid = if Character == nil then nil else Character:FindFirstChild("Humanoid")

    if Humanoid
        and Humanoid.RootPart
        and Humanoid.Health > 0.001
        and not Humanoid.Sit
        and not Humanoid.PlatformStand
        and Humanoid:GetState() ~= Enum.HumanoidStateType.Climbing then
        local RootPart = Humanoid.RootPart
        local CFrame = RootPart.CFrame
        local v7 = Humanoid.HipHeight + RootPart.Size.Y * 0.5

        if workspace:FindFirstChild("NetworkFixPart1") and not table.find(t1, workspace.NetworkFixPart1) then
            table.insert(t1, workspace.NetworkFixPart1)
        end

        raycastParams.FilterDescendantsInstances = t1

        local hit = Raycast.collidable(CFrame.p, Vector3.new(0, -1, 0), v7 + 2, raycastParams)

        if hit == nil then
            local v8 = Paraglide.IsFlying() ~= true

            if JetPack.IsFlying() == true then
                v8 = false
            end

            if VehicleUtils.GetLocalVehiclePacket() ~= nil then
                v8 = false
            end

            if v8 then
                if v3 == false then
                    local Y = CFrame.Y

                    assert(v3 == false)
                    n2 = Y
                    v3 = true
                end
            elseif v3 == true then
                StopFalling(CFrame.Y)
            end

            if v3 == true and n2 < CFrame.Y then
                n2 = CFrame.Y
            end
        elseif v3 == true then
            local Y = CFrame.Y

            if hit.Instance:IsA("Terrain") and hit.Material == Enum.Material.Water then
                Y = nil
            end

            StopFalling(Y)
        end

        local RootPart_2Position = RootPart.Position
        local AssemblyLinearVelocity = RootPart.AssemblyLinearVelocity

        if v3 == true then
            local v9 = math.abs(AssemblyLinearVelocity.Y)

            if n3 < v9 then
                n3 = v9
            end

            if v9 >= 50
                and n2 - CFrame.Y >= 30
                and v2 == false
                and not TagUtils.isPointInTag(RootPart_2Position, "NoParachute") then
                StartSkydiving()
            end

            if v2 == true and VectorForce then
                local y = v9 * 0.6 * math.abs(v9)
                local v10 = 196.20000000000002 * Mass * 10

                if y < 0 then
                    y = 0
                elseif v10 < y then
                    y = v10
                end

                if AssemblyLinearVelocity.Y > 0 then
                    RootPart.AssemblyLinearVelocity *= Vector3.new(1, 0, 1)
                end

                VectorForce.Force = Vector3.new(0, y, 0)
            end
        end

        Position = RootPart_2Position
    else
        if v3 == true then
            StopFalling()
        end

        if Position ~= nil then
            Position = nil
        end
    end

    if started == true and v1 == false and n1 < now - lastTime then
        v1 = true
        -- decoded: "tqarlu6e"
        Event:FireServer("t" .. ("fulraqbmun"):sub(2, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("h6o9n9"):sub(2, 2):reverse():reverse():reverse() .. "" .. "e")
    end
end

local function AttemptUseParachute()
    if Paraglide.IsFlying() == true then
        assert(Paraglide.IsFlying() == true)
        Paraglide.ParachuteStop()
    end

    if v2 and Paraglide.IsFlying() == false then
        assert(Paraglide.IsFlying() == false)

        if v3 == true then
            StopFalling()
        end

        Paraglide.Parachute()
        FallingGui.Enabled = true
        FallingGui.Button.Image = ("rbxassetid://%d"):format(4915090302)

        if UserInputService.GamepadEnabled then
            FallingGui.Button.Gamepad.Image = ControllerImage.getImageIdForKeyCode(Enum.KeyCode.ButtonA)
            FallingGui.Button.Gamepad.Visible = true
        else
            FallingGui.Button.Gamepad.Visible = false
        end
    end
end

local DefaultActions = require(ReplicatedStorage.Game.DefaultActions)

return {
    Init = function(p4)
        local Event2 = p4.Event
        local em2 = p4.em

        Event = Event2
        em = em2
        FallingGui = ReplicatedStorage.StarterGui:FindFirstChild("FallingGui")
        FallingGui.Parent = LocalPlayer.PlayerGui
        JetPack = require(ReplicatedStorage.Game.JetPack.JetPack)

        function em.tqarlu6e(p5)
            if p5 then
                local Character = LocalPlayer.Character
                local Humanoid = if Character == nil then nil else Character:FindFirstChild("Humanoid")

                if Humanoid and Humanoid.Health > 0 then
                    AlexRagdoll.Unragdoll(Humanoid.Parent)
                    signal3:Fire()
                end
            end

            started = false
            v1 = false
        end

        DefaultActions.onJumpPressed:Connect(function()
            if Paraglide.IsFlying() == true then
                assert(Paraglide.IsFlying() == true)
                Paraglide.ParachuteStop()
            end

            if v2 and Paraglide.IsFlying() == false then
                assert(Paraglide.IsFlying() == false)

                if v3 == true then
                    StopFalling()
                end

                Paraglide.Parachute()
                FallingGui.Enabled = true
                FallingGui.Button.Image = ("rbxassetid://%d"):format(4915090302)

                if UserInputService.GamepadEnabled then
                    FallingGui.Button.Gamepad.Image = ControllerImage.getImageIdForKeyCode(Enum.KeyCode.ButtonA)
                    FallingGui.Button.Gamepad.Visible = true
                else
                    FallingGui.Button.Gamepad.Visible = false
                end
            end
        end)
        FallingGui.Button.MouseButton1Down:Connect(function()
            if Paraglide.IsFlying() == true then
                assert(Paraglide.IsFlying() == true)
                Paraglide.ParachuteStop()
            end

            if v2 and Paraglide.IsFlying() == false then
                assert(Paraglide.IsFlying() == false)

                if v3 == true then
                    StopFalling()
                end

                Paraglide.Parachute()
                FallingGui.Enabled = true
                FallingGui.Button.Image = ("rbxassetid://%d"):format(4915090302)

                if UserInputService.GamepadEnabled then
                    FallingGui.Button.Gamepad.Image = ControllerImage.getImageIdForKeyCode(Enum.KeyCode.ButtonA)
                    FallingGui.Button.Gamepad.Visible = true
                else
                    FallingGui.Button.Gamepad.Visible = false
                end
            end
        end)
        waitForChild(ReplicatedStorage, "AttemptUseParachute"):andThen(function(remote)
            remote.OnClientEvent:Connect(function(p6)
                if p6 then
                    assert(Paraglide.IsFlying() == false)

                    if v3 == true then
                        StopFalling()
                    end

                    Paraglide.Parachute()
                    FallingGui.Enabled = true
                    FallingGui.Button.Image = ("rbxassetid://%d"):format(4915090302)

                    if UserInputService.GamepadEnabled then
                        FallingGui.Button.Gamepad.Image = ControllerImage.getImageIdForKeyCode(Enum.KeyCode.ButtonA)
                        FallingGui.Button.Gamepad.Visible = true
                    else
                        FallingGui.Button.Gamepad.Visible = false
                    end
                else
                    if Paraglide.IsFlying() == true then
                        assert(Paraglide.IsFlying() == true)
                        Paraglide.ParachuteStop()
                    end

                    if v2 and Paraglide.IsFlying() == false then
                        assert(Paraglide.IsFlying() == false)

                        if v3 == true then
                            StopFalling()
                        end

                        Paraglide.Parachute()
                        FallingGui.Enabled = true
                        FallingGui.Button.Image = ("rbxassetid://%d"):format(4915090302)

                        if UserInputService.GamepadEnabled then
                            FallingGui.Button.Gamepad.Image = ControllerImage.getImageIdForKeyCode(Enum.KeyCode.ButtonA)
                            FallingGui.Button.Gamepad.Visible = true
                        else
                            FallingGui.Button.Gamepad.Visible = false
                        end
                    end
                end
            end)
        end)
        RunService.Heartbeat:Connect(function()
            Heartbeat()
        end)
        Paraglide.OnParachuteStopped:Connect(function()
            FallingGui.Enabled = false
        end)
        Players.LocalPlayer.CharacterAdded:Connect(function(character)
            started = false
            table.insert(t1, character)
        end)
        Players.LocalPlayer.CharacterRemoving:Connect(function(character)
            local index = table.find(t1, character)

            if index then
                table.remove(t1, index)
            end
        end)

        if Players.LocalPlayer.Character then
            table.insert(t1, Players.LocalPlayer.Character)
        end

        CollectionService:GetInstanceAddedSignal(C4Consts.TAG_NAME):Connect(function(p7)
            table.insert(t1, p7)
        end)
        CollectionService:GetInstanceRemovedSignal(C4Consts.TAG_NAME):Connect(function(p8)
            local index = table.find(t1, p8)

            if index then
                table.remove(t1, index)
            end
        end)
    end,
    IsSkydiving = IsSkydiving,
    IsRagdolling = IsRagdolling,
    StopSkydiving = StopSkydiving,
    StartRagdolling = StartRagdolling,
    OnRagdoll = signal,
    OnRagdolled = signal2,
    OnUnragdolled = signal3
}
