local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local C4System = require(ReplicatedStorage.Game.C4.C4System)
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
local Falling = require(ReplicatedStorage.Game.Falling)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local BulletEmitter = require(ReplicatedStorage.Game.ItemSystem.BulletEmitter)
local Paraglide = require(ReplicatedStorage.Game.Paraglide)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local InventoryItemBinder = require(ReplicatedStorage.Inventory.InventoryItemBinder)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Audio = require(ReplicatedStorage.Std.Audio)
local Binder = require(ReplicatedStorage.Std.Binder)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local Fade = require(ReplicatedStorage.Std.Fade)
local Maid = require(ReplicatedStorage.Std.Maid)
local RateLimiter = require(ReplicatedStorage.Std.RateLimiter)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local LocalPlayer = Players.LocalPlayer
local rateLimiter = RateLimiter.new(1, 3)

local function flingPlayer(p1, callback)
    local PrimaryPart = LocalPlayer.Character.PrimaryPart

    if not PrimaryPart or PrimaryPart.CollisionGroup == "PlayersInTrain" or not rateLimiter:UseBudget(1) then
        return
    end

    Audio.ObjectLocal(PrimaryPart, 17183453324, {
        Volume = 0.5
    })

    if Falling.IsSkydiving() then
        Falling.StopSkydiving()
    end

    if Paraglide.IsFlying() then
        Paraglide.ParachuteStop()
    end

    if VehicleUtils.GetLocalVehiclePacket() ~= nil then
        CharacterUtil.OnJump()
        task.wait(0.3)
    end

    C4System.onExplode(p1, 100000, 98, 98, false)
    callback(true)
    task.delay(0.2, function()
        callback(false)
    end)
end

Binder.new("MilitaryForcefield", function(part)
    local maid = Maid.new()
    local v1 = part.Size.X / 2

    local function getSphereCenter()
        return part.Position - Vector3.new(0, 1, 0) * (part.Size.Y / 2)
    end

    local Size = part.Size
    local Position = part.Position
    local militaryForcefield = {
        Position = part.Position - Vector3.new(0, 1, 0) * (part.Size.Y / 2),
        Radius = v1,
        Part = part
    }

    BulletEmitter._militaryForcefield = militaryForcefield
    maid:GiveTask(function()
        if BulletEmitter._militaryForcefield == militaryForcefield then
            BulletEmitter._militaryForcefield = nil
        end
    end)

    local decals = {}

    local function toggleFlash(p2)
        for _, decal in decals do
            decal.Transparency = if p2 then 0 else 1
        end
    end

    for _, enumItem in Enum.NormalId:GetEnumItems() do
        local Decal = Instance.new("Decal")

        Decal.Face = enumItem
        Decal.Texture = "rbxassetid://50282315"
        Decal.Color3 = Color3.fromRGB(475, 280, 510)
        Decal.Transparency = 1
        Decal.Parent = part
        table.insert(decals, Decal)
        maid:GiveTask(Decal)
    end

    maid:GiveTask(Audio.ObjectLocal(part, 17183453324, {
        DoNotPlay = true
    }))

    local function isServerDisabled()
        return part:GetAttribute("Disabled") == true
    end

    local function isOpen()
        return part:GetAttribute("Open") == true
    end

    local function shouldBeActive()
        return not (part:GetAttribute("Disabled") == true) and not (part:GetAttribute("Open") == true)
    end

    local v2
    local v3 = false
    local v4 = InventoryItemSystem.playerHasItem(LocalPlayer, "Key") == true
    local v5 = true

    local function updatePermsToEnter()
        v3 = v4 or PlayerUtils.getTeamId(LocalPlayer) == Settings.EnumTeam.Police
        part.CanCollide = not v3 and v5

        if not v3 and not v5 and part:GetAttribute("Disabled") ~= true and part:GetAttribute("Open") ~= true and v2 then
            v2()
        end
    end

    v3 = v4 or PlayerUtils.getTeamId(LocalPlayer) == Settings.EnumTeam.Police
    part.CanCollide = not v3 and v5

    if not v3 and not v5 and part:GetAttribute("Disabled") ~= true and part:GetAttribute("Open") ~= true and v2 then
        v2()
    end

    maid:GiveTask(GameUtil.OnTeamChanged:Connect(updatePermsToEnter))
    maid:GiveTask(InventoryItemBinder:GetClassAddedSignal():Connect(function(inventoryItem)
        if inventoryItem:GetOwner() == LocalPlayer and inventoryItem:GetName() == "Key" then
            v4 = true
            v3 = v4 or PlayerUtils.getTeamId(LocalPlayer) == Settings.EnumTeam.Police
            part.CanCollide = not v3 and v5

            if not v3 and not v5 and part:GetAttribute("Disabled") ~= true and part:GetAttribute("Open") ~= true and v2 then
                v2()
            end
        end
    end))
    maid:GiveTask(InventoryItemBinder:GetClassRemovingSignal():Connect(function(inventoryItem)
        if inventoryItem:GetOwner() == LocalPlayer and inventoryItem:GetName() == "Key" then
            v4 = false
            v3 = v4 or PlayerUtils.getTeamId(LocalPlayer) == Settings.EnumTeam.Police
            part.CanCollide = not v3 and v5

            if not v3 and not v5 and part:GetAttribute("Disabled") ~= true and part:GetAttribute("Open") ~= true and v2 then
                v2()
            end
        end
    end))

    local function getSoundAttachment()
        local SoundAttachment = part:FindFirstChild("SoundAttachment")

        if not SoundAttachment then
            SoundAttachment = Instance.new("Attachment")
            SoundAttachment.Name = "SoundAttachment"
            SoundAttachment.Parent = part
            SoundAttachment.Position = Vector3.new(0, -1, 0) * v1 / 2
        end

        return SoundAttachment
    end

    local v6
    local ignore = false
    local ObjectLocal2 = Audio.ObjectLocal
    local SoundAttachment = part:FindFirstChild("SoundAttachment")

    if not SoundAttachment then
        SoundAttachment = Instance.new("Attachment")
        SoundAttachment.Name = "SoundAttachment"
        SoundAttachment.Parent = part
        SoundAttachment.Position = Vector3.new(0, -1, 0) * v1 / 2
    end

    local sound = ObjectLocal2(SoundAttachment, 104027245185669, {
        Volume = 2,
        Looped = true,
        RollOffMaxDistance = v1 + 200,
        RollOffMinDistance = v1
    })

    maid:GiveTask(function()
        if v6 then
            v6:cancel()
        end

        sound:Destroy()
    end)

    local function safeActiveFadeTo(p3, p4)
        if v6 then
            v6:cancel()
        end

        v6 = Audio.promiseFadeTo(sound, p3, p4)
    end

    local v7 = false

    maid:GiveTask(CharacterUtils.observeLocalCharacterAdded(function(_, _)
        if v6 then
            v6:cancel()
        end

        sound.Volume = 0.2
        v7 = true
    end))

    local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Bounce, Enum.EasingDirection.In)
    local tweenInfo2 = TweenInfo.new(0.8, Enum.EasingStyle.Bounce, Enum.EasingDirection.In)
    local tweenInfo3 = TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local function disableForcefield()
        if not v5 then
            return
        end

        v5 = false
        v3 = v4 or PlayerUtils.getTeamId(LocalPlayer) == Settings.EnumTeam.Police
        part.CanCollide = not v3 and v5

        if not v3 and not v5 and part:GetAttribute("Disabled") ~= true and part:GetAttribute("Open") ~= true and v2 then
            v2()
        end

        local ObjectLocal = Audio.ObjectLocal
        local SoundAttachment = part:FindFirstChild("SoundAttachment")

        if not SoundAttachment then
            SoundAttachment = Instance.new("Attachment")
            SoundAttachment.Name = "SoundAttachment"
            SoundAttachment.Parent = part
            SoundAttachment.Position = Vector3.new(0, -1, 0) * v1 / 2
        end

        maid:GiveTask(ObjectLocal(SoundAttachment, 2992428082, {
            Volume = 0.6,
            RollOffMaxDistance = v1 + 200,
            RollOffMinDistance = v1
        }))
        TweenService:Create(part, tweenInfo2, {
            Transparency = 1
        }):Play()

        for _, beam in part.Parent:QueryDescendants("Beam") do
            beam.Enabled = false
        end

        if v6 then
            v6:cancel()
        end

        v6 = Audio.promiseFadeTo(sound, 0, 1)
    end

    function v2()
        if v5 then
            return
        end

        v5 = true
        v3 = v4 or PlayerUtils.getTeamId(LocalPlayer) == Settings.EnumTeam.Police
        part.CanCollide = not v3 and v5

        if not v3 and not v5 and part:GetAttribute("Disabled") ~= true and part:GetAttribute("Open") ~= true and v2 then
            v2()
        end

        local ObjectLocal = Audio.ObjectLocal
        local SoundAttachment = part:FindFirstChild("SoundAttachment")

        if not SoundAttachment then
            SoundAttachment = Instance.new("Attachment")
            SoundAttachment.Name = "SoundAttachment"
            SoundAttachment.Parent = part
            SoundAttachment.Position = Vector3.new(0, -1, 0) * v1 / 2
        end

        maid:GiveTask(ObjectLocal(SoundAttachment, 4058366615, {
            Volume = 0.45,
            RollOffMaxDistance = v1 + 200,
            RollOffMinDistance = v1 - 50
        }))
        TweenService:Create(part, tweenInfo, {
            Transparency = -5
        }):Play()
        task.delay(0.5, function()
            for _, beam in part.Parent:QueryDescendants("Beam") do
                beam.Enabled = true
            end
        end)
        part.Size = Size * 0.7
        part.Position -= Vector3.new(0, (Size.Y - part.Size.Y) / 2, 0)
        TweenService:Create(part, tweenInfo3, {
            Size = Size,
            Position = Position
        }):Play()

        if ignore then
            if v6 then
                v6:cancel()
            end

            v6 = Audio.promiseFadeTo(sound, 0.2, 1)
        else
            if v6 then
                v6:cancel()
            end

            v6 = Audio.promiseFadeTo(sound, 1.7, 1)
        end
    end

    local function updateServerState()
        if part:GetAttribute("Disabled") ~= true and part:GetAttribute("Open") ~= true then
            if not v5 then
                v2()
            end
        elseif v5 then
            disableForcefield()
        end
    end

    maid:GiveTask(part:GetAttributeChangedSignal("Disabled"):Connect(updateServerState))
    maid:GiveTask(part:GetAttributeChangedSignal("Open"):Connect(updateServerState))
    task.spawn(updateServerState)
    part.Transparency = -5
    part.LocalTransparencyModifier = 1

    for _, beam in part.Parent:QueryDescendants("Beam") do
        beam.LocalTransparencyModifier = 1
        beam.Enabled = true
    end

    local n1 = 0
    local v8 = false

    maid:GiveTask(RunService.Heartbeat:Connect(function()
        local now = os.clock()

        if now < n1 then
            return
        end

        local Character = LocalPlayer.Character
        local v9 = Character and Character.PrimaryPart

        if not v9 then
            return
        end

        local Position = v9.Position
        local position = part.Position - Vector3.new(0, 1, 0) * (part.Size.Y / 2)

        militaryForcefield.Position = position

        local distance = (Position - position).Magnitude
        local v10 = if 400 + v1 < distance then 1 else 0.05

        n1 = now + v10

        local v11 = distance < 1800 + v1

        if v11 and not v8 then
            v8 = true
            maid._distFade = Maid.new()

            for _, beam in part.Parent:QueryDescendants("Beam, BasePart#Forcefield") do
                maid._distFade:GiveTask(Fade.linear(beam, "LocalTransparencyModifier", 0, 3))
            end
        elseif not v11 and v8 then
            v8 = false
            maid._distFade = Maid.new()

            for _, beam in part.Parent:QueryDescendants("Beam, BasePart#Forcefield") do
                maid._distFade:GiveTask(Fade.linear(beam, "LocalTransparencyModifier", 1, 3))
            end
        end

        if v10 ~= 0.05 then
            return
        end

        local ignore2 = distance < v1 and Position.Y >= position.Y

        militaryForcefield.Ignore = ignore2

        if ignore2 == ignore and not v7 then
            return
        end

        v7 = false
        ignore = ignore2

        if v5 then
            if ignore2 then
                if v6 then
                    v6:cancel()
                end

                v6 = Audio.promiseFadeTo(sound, 0.2, 1)
            else
                if v6 then
                    v6:cancel()
                end

                v6 = Audio.promiseFadeTo(sound, 1.7, 1)
            end
        end
    end))

    return maid
end):Start()
