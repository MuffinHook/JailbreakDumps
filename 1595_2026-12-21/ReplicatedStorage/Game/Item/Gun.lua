local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local CurrentCamera = workspace.CurrentCamera
local Debris = game:GetService("Debris")
game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HapticEffect = require(ReplicatedStorage.App.HapticEffect)
local Time = require(ReplicatedStorage.Module.Time)
local Joint = require(ReplicatedStorage.Std.Joint)
local R15IKv2 = require(ReplicatedStorage.Module.R15IKv2)
local Spring = require(ReplicatedStorage.Std.Spring)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local Audio = require(ReplicatedStorage.Std.Audio)
local ItemSystem = require(ReplicatedStorage.Game.ItemSystem.ItemSystem)
local ItemCamera = require(ReplicatedStorage.Game.ItemSystem.ItemCamera)
local BulletEmitter = require(ReplicatedStorage.Game.ItemSystem.BulletEmitter)
local CrossHair = require(ReplicatedStorage.Game.CrossHair)
local AmmoGui = require(ReplicatedStorage.Game.AmmoGui)
local ItemSkinIds = require(ReplicatedStorage.Game.ItemSkin.ItemSkinIds)
local UI = require(ReplicatedStorage.Game.ItemSkin.UI.UI)
local HomeItemBinder = require(ReplicatedStorage.Home.HomeItem.HomeItemBinder)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local CameraBinder = require(ReplicatedStorage.CCTV.CameraBinder)
local ExplodableBarrelBinder = require(ReplicatedStorage.ExplodableBarrel.ExplodableBarrelBinder)
local ForcefieldConsts = require(ReplicatedStorage.Forcefield.ForcefieldConsts)
local GunUtils = require(ReplicatedStorage.Game.GunShop.GunUtils)
local GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
local gameSettingType = require(ReplicatedStorage.GameSettings.gameSettingType)
local gameSettingCategory = require(ReplicatedStorage.GameSettings.gameSettingCategory)
local ItemDataUtils = require(ReplicatedStorage.App.ItemDataUtils)
local GunSystemConsts = require(ReplicatedStorage.Game.ItemSystem.GunSystemConsts)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local DestructibleConsts = require(ReplicatedStorage.Game.Destructible.DestructibleConsts)
local GunShopUtils = require(ReplicatedStorage.Game.GunShop.GunShopUtils)
local AimAssist = require(ReplicatedStorage.Game.ItemSystem.AimAssist)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local Item = require(script.Parent.Item)
local cframe = CFrame.new()

local function FromAxisAngle(axisAngle)
    local x = axisAngle.x
    local y = axisAngle.y
    local z = axisAngle.z
    local v1 = (x * x + y * y + z * z) ^ 0.5

    if v1 > 1e-5 then
        local v2 = math.sin(v1 * 0.5) / v1

        return CFrame.new(0, 0, 0, v2 * x, v2 * y, v2 * z, (math.cos(v1 * 0.5)))
    end

    return cframe
end

local function RandomVector()
    return Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit
end

local _ = {
    bullet_impact_bass = 2837091387,
    bullet_impact_metal_light_01 = 2121004076,
    bullet_impact_rock_03 = 2121004325,
    bullet_impact_wood_light_04 = 2121004681
}
local t1 = {
    [Enum.Material.Wood] = 2121004681,
    [Enum.Material.Metal] = 2121004076,
    [Enum.Material.DiamondPlate] = 2121004076,
    [Enum.Material.Slate] = 2121004325
}
local Event, remote
local n1 = 1
local Gun = {}

Gun.__ClassName = "Gun"
Gun.__index = Gun
setmetatable(Gun, Item)

local initialized = false

function Gun.Init(self)
    assert(not initialized, "gun already Init")
    initialized = true
    Event = self.Event

    local em = self.em

    waitForChild(ReplicatedStorage, "ItemSystemGunMouseMovement"):andThen(function(p2)
        remote = p2
        remote.OnClientEvent:Connect(function(thirdMousePositions)
            for key, thirdMousePosition in thirdMousePositions do
                local Player = Players:GetPlayerByUserId((tonumber(key)))

                if Player then
                    local Equipped = ItemSystem.GetEquipped(Player)

                    if Equipped ~= nil and Equipped.Local == false and Equipped.SetThirdMousePosition then
                        Equipped:SetThirdMousePosition(thirdMousePosition)
                    end
                end
            end
        end)
    end)

    function em.rua1en9u(p3, isLeaning, isLeaningRight)
        local Equipped = ItemSystem.GetEquipped(p3)

        if Equipped ~= nil and Equipped.SetLeaning then
            Equipped:SetLeaning(isLeaning, isLeaningRight)
        end
    end

    local t2 = {
        name = "scopeSens",
        title = "Scope Sensitivity",
        defaultValue = 100,
        order = 210,
        min = 10,
        max = 100,
        step = 1,
        type = gameSettingType.Slider,
        category = gameSettingCategory.Combat,
        textMap = function(p4)
            return ("%d%%"):format(p4)
        end
    }

    GameSettingsService.add(t2)

    local function handleSetting(setting)
        n1 = setting / 100
    end

    n1 = t2:getValue() / 100
    t2.onChanged:Connect(handleSetting)
end

function Gun.new(p5, inventoryItemValue, p6)
    local self = Item.new(p5, p6)

    setmetatable(self, Gun)
    self.inventoryItemValue = inventoryItemValue

    local name = InventoryItemUtils.getName(inventoryItemValue)
    local child = ReplicatedStorage.Game.ItemConfig:FindFirstChild(name)

    if child == nil then
        error(("No config file exists for item: %s"):format(name))
    end

    self.Config = require(child)
    self.LastReplicateMousePosition = tick()
    self.SimulateLocal = false
    self.MinimalFx = false

    return self
end

function Gun.Setup(self, p8)
    self:SetupModel()
    self.IgnoreList = { self.Character, self.Model, workspace.Items }

    if self.Local then
        local LocalVehicleModel = VehicleUtils.GetLocalVehicleModel()

        if LocalVehicleModel then
            table.insert(self.IgnoreList, LocalVehicleModel)
        end

        for _, v3 in CollectionService:GetTagged(DestructibleConsts.SPAWN_TAG_NAME) do
            if v3:FindFirstChild(DestructibleConsts.INSTANCE_VALUE_NAME)
                and v3[DestructibleConsts.INSTANCE_VALUE_NAME].Value then
                table.insert(self.IgnoreList, v3[DestructibleConsts.INSTANCE_VALUE_NAME].Value)
            end
        end
    end

    self:SetupArmWelds()
    self:SetupTip()
    self:AttachModelToPlayer()
    self:SetupBulletEmitter()
    self:SetupSprings(p8)
    self.IK = R15IKv2.BuildPacketArms(self.Character)

    if self.Local then
        self:SetupCrossHair()
    end

    self:SetupAmmoGui()

    if self.Local then
        local spring = Spring.new(Vector3.new(), Vector3.new(), 0.6, 75)

        self.SpringCamera = spring
        ItemCamera.SetRecoilSpring(spring)
    end

    if not self.Local then
        self.SpringThirdMousePosition = Spring.new(Vector3.new(), Vector3.new(), 0.9, 20)
    end

    self.JointNeckC0 = self.JointNeck.C0
    self.JointWaistC0 = self.JointWaist.C0
    self.IsShooting = false
    self.IsReloading = false
    self.IsEquipping = false
    self.IsScoping = false
    self.IsLeaning = false
    self.IsLeaningRight = false
    self.MousePosition = Vector3.new()
    self._lastUpdateViewDist = 0
    self:SetupShoot()
    self:Equip()
    self.Maid:GiveTask(function()
        self.Motor:Destroy()
        self.Motor = nil
        self.Model:Destroy()
        self.Model = nil
    end)
end

function Gun.SetupShoot(self)
    self.Maid:GiveTask(RxInstanceUtils.observeOneChildNamed(self.inventoryItemValue, GunSystemConsts.SHOOT_REMOTE_NAME, function(remote, maid)
        maid:GiveTask(remote.OnClientEvent:Connect(function()
            self:Shoot()
        end))
    end))
end

function Gun.SetupCrossHair(self)
    self.CrossHair = CrossHair.Make()
    self.CrossHair.Gui.Parent = self.Player.PlayerGui
    self.Maid:GiveTask(function()
        self.CrossHair:Destroy()
        self.CrossHair = nil
    end)
end

function Gun.SetupAmmoGui(self)
    if self.Local then
        local name = InventoryItemUtils.getName(self.inventoryItemValue)

        self.AmmoGui = AmmoGui.new(GunShopUtils.getTranslatedTitleFromName(name))

        local AmmoCurrent = InventoryItemUtils.getAttr(self.inventoryItemValue, "AmmoCurrent")

        if AmmoCurrent then
            InventoryItemUtils.setAttr(self.inventoryItemValue, "AmmoCurrentLocal", AmmoCurrent)
        end

        local n2 = 0

        self.Maid:GiveTask(self.inventoryItemValue:GetAttributeChangedSignal("AmmoCurrent"):Connect(function()
            local AmmoCurrent = InventoryItemUtils.getAttr(self.inventoryItemValue, "AmmoCurrent")

            if n2 < AmmoCurrent then
                InventoryItemUtils.setAttr(self.inventoryItemValue, "AmmoCurrentLocal", AmmoCurrent)
            end

            n2 = AmmoCurrent
        end))

        local function updateAmmo()
            local v5 = InventoryItemUtils.getAttr(self.inventoryItemValue, "AmmoCurrentLocal") or 0
            local config = ItemDataUtils.getConfig(name)
            local MagSize = if config and config.MagSize then config.MagSize else nil

            self.AmmoGui:Update(v5, MagSize)
        end

        self.Maid:GiveTask(self.inventoryItemValue:GetAttributeChangedSignal("AmmoCurrentLocal"):Connect(updateAmmo))
        self.Maid:GiveTask(self.inventoryItemValue:GetAttributeChangedSignal("AmmoLeft"):Connect(updateAmmo))

        local v4 = InventoryItemUtils.getAttr(self.inventoryItemValue, "AmmoCurrentLocal") or 0
        local config = ItemDataUtils.getConfig(name)
        local MagSize = if config and config.MagSize then config.MagSize else nil

        self.AmmoGui:Update(v4, MagSize)

        local Model = self.Model and self.Model:FindFirstChild("BoundingBox", true)

        self.Maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
            if Model then
                self.AmmoGui:UpdatePosition(Model, dt)
            end
        end))
        self.Maid:GiveTask(function()
            self.AmmoGui:Destroy()
            self.AmmoGui = nil
        end)
    end
end

function Gun.SetupModel(self, name)
    if name == nil then
        name = InventoryItemUtils.getName(self.inventoryItemValue)
    end

    local child = ReplicatedStorage.Resource.ItemSystem.Models:FindFirstChild(name)

    if child == nil then
        error(("Could not find model for item `%s`"):format(name))
    end

    local clone = child:Clone()

    for _, descendant in clone:GetDescendants() do
        if descendant:IsA("BasePart") then
            descendant.CanCollide = false
            descendant.CanQuery = false
            descendant.CanTouch = false
        end
    end

    self.Model = clone

    local BoundingBox = clone.Skeleton.BoundingBox

    self.BoundingBox = BoundingBox
    Joint.WeldAllTo(clone.Model, BoundingBox)

    if self.ApplySkin then
        local function updateSkin()
            self:ApplySkinLocal(self.inventoryItemValue:GetAttribute("SkinName"))
        end

        self.Maid:GiveTask(self.inventoryItemValue:GetAttributeChangedSignal("SkinName"):Connect(updateSkin))
        self:ApplySkinLocal(self.inventoryItemValue:GetAttribute("SkinName"))
    end
end

function Gun.SetupTip(self)
    local Tip = self.Model.Skeleton.Tip

    self.Tip = Tip
    self.TipOffset = self.BoundingBox.CFrame:PointToObjectSpace(Tip.Position)
    Joint.Weld(self.Model.Skeleton.Tip, self.BoundingBox)
    self.Model.Skeleton.Tip.Anchored = false
end

function Gun.SetupArmWelds(self)
    Joint.Weld(self.Model.Skeleton.LeftArm, self.BoundingBox)
    Joint.Weld(self.Model.Skeleton.RightArm, self.BoundingBox)
    self.Model.Skeleton.LeftArm.Anchored = false
    self.Model.Skeleton.RightArm.Anchored = false
end

function Gun.ApplySkinLocal(self, p16)
    local textureID = ""

    if p16 ~= nil and p16 ~= "None" then
        local v6 = ItemSkinIds[p16]

        if v6 == nil then
            error(("No skin by name of %s exists."):format(p16))
        end

        local assetId = v6[self.__ClassName]

        if assetId == nil then
            error(("Skin %s has no image id for item: %s"):format(p16, self.__ClassName))
        end

        textureID = ("rbxassetid://%d"):format(assetId)
    end

    for _, descendant in self.Model:GetDescendants() do
        if descendant:IsA("MeshPart") and descendant:GetAttribute("ApplyGunTexture") == true then
            descendant.TextureID = textureID
        end
    end
end

function Gun.ApplySkin(self, p18)
    if self.Local then
        -- decoded: "ts30gx6c"
        Event:FireServer("t" .. "" .. ("hwn03sp19b"):sub(4, 6):reverse() .. "" .. "gx6c", self.inventoryItemValue, p18)
    end
end

function Gun.AttachModelToPlayer(self)
    local UpperTorso = self.UpperTorso

    self.BoundingBox.CFrame = UpperTorso.CFrame

    local motor = Joint.BlankMotor6D(self.BoundingBox, UpperTorso)

    self.Model.Parent = workspace.Items
    self.Motor = motor
end

function Gun.BulletEmitterOnLocalHitPlayer(self: table, p21, p22: number, p23: number, p24: number, p25: number, p26: number, p27: number, p28: number, p29: number, p30: number, p31: number, p32: number, p33: number, p34)
    local NowSync = Time.GetNowSync()

    self.inventoryItemValue:FindFirstChild(GunSystemConsts.DAMAGE_REMOTE_NAME):FireServer(
        p21,
        p22,
        p23,
        p24,
        p25 - 0.6609848067581097 * NowSync,
        p26,
        p27,
        p28 + 0.3968011188544949 * NowSync,
        p29,
        p30,
        p31,
        p32,
        p33 + 0.6369049829533174 * NowSync,
        p34
    )

    if self.CrossHair then
        self.CrossHair:Flare()
    end

    if not self.MinimalFx then
        Audio.ObjectLocal(self.Tip, 2837091387, {
            TimePosition = 0,
            Volume = 1,
            Pitch = 1
        })
    end
end

function Gun.BulletEmitterShieldDamage(self, p36)
    if not self.Local then
        return
    end

    local Id = p36.Id

    ReplicatedStorage.Forcefield:FindFirstChild(ForcefieldConsts.DAMAGE_REMOTE_NAME):FireServer(Id, self.__ClassName)
end

function Gun.SetupBulletEmitter(self)
    self.LastImpactSound = 0
    self.LastImpact = 0
    self.BulletEmitter = BulletEmitter.new(self.Local)
    self.BulletEmitter.IgnoreList = assert(self.IgnoreList)
    self.BulletEmitter.LifeSpan = 1
    self.BulletEmitter.GravityVector = (self.Config.GravityMultiplier or 1) * Vector3.new(0, -workspace.Gravity / 10, 0)

    local BulletEmitterOnLocalHitPlayer = self.BulletEmitterOnLocalHitPlayer

    self.BulletEmitter.OnLocalHitPlayer:Connect(function(...)
        BulletEmitterOnLocalHitPlayer(self, ...)
    end)

    local BulletEmitterShieldDamage = self.BulletEmitterShieldDamage

    self.BulletEmitter.OnShieldDamage:Connect(function(...)
        BulletEmitterShieldDamage(self, ...)
    end)
    self.BulletEmitter.OnHitSurface:Connect(function(p38, p39, p40, p41)
        local now = tick()

        if not self.MinimalFx then
            local Part = Instance.new("Part")

            Part.Color = p38.Color
            Part.Massless = true
            Part.Size = Vector3.new(0.5, 0.5, 0.1)
            Part.Anchored = false
            Part.CanCollide = false
            Part.Transparency = 1
            Part.CFrame = CFrame.new(Vector3.new(), p40) * CFrame.Angles(0, 0, math.random() * 3.141592653589793 * 2) + p39

            local Decal = Instance.new("Decal")

            Decal.Texture = "rbxassetid://2078626"
            Decal.Color3 = p38.Color
            Decal.Face = Enum.NormalId.Front
            Decal.Parent = Part
            Joint.Weld(Part, p38)
            Part.Parent = workspace.Items
            Debris:AddItem(Part, 2)

            if self.Local and now - self.LastImpactSound > 0.03 then
                local v7 = t1[p41]

                if v7 ~= nil then
                    self.LastImpactSound = now
                    Audio.ObjectLocal(Part, v7, {
                        Volume = 0.4
                    })
                end
            end

            local clone = ReplicatedStorage.Resource.ItemSystem.Projectiles.Debris:Clone()

            clone.EmissionDirection = Enum.NormalId.Front
            clone.Size = NumberSequence.new(0.1)
            clone.SpreadAngle = Vector2.new(15, 15)
            clone.Parent = Part
            clone:Emit(3)
        end

        if self.Local and now - self.LastImpact > 0.1 then
            self.LastImpact = now

            local current = p38

            if current:IsDescendantOf(workspace.Vehicles) then
                local n3 = 0

                repeat
                    current = current.Parent
                    n3 += 1
                until current ~= nil and current:FindFirstChild("BoundingBox") or n3 >= 5

                local v8 = current ~= nil and current:FindFirstChild("BoundingBox")

                if v8 then
                    -- decoded: "chqi4p69"
                    Event:FireServer(
                        "c" .. "" .. ("b1c8hv1p"):sub(5, 5):reverse() .. "" .. "" .. ("lqlz"):sub(2, 2):reverse():reverse():reverse():reverse():reverse() .. "" .. "i4p69",
                        v8.Parent,
                        self.__ClassName
                    )
                end
            elseif current.Name == "ShootingRangePart" then
                Audio.ObjectLocal(current, 737592495, {
                    Volume = 1,
                    EmitterSize = 15,
                    Pitch = 2 + math.random() * 0.2
                })
                Audio.ObjectLocal(current, 690530166, {
                    MaxPlaybackTime = 0.8
                })
            elseif workspace:FindFirstChild("Museum") and current:IsDescendantOf(workspace.Museum) then
                -- decoded: "qqmhx34w"
                Event:FireServer(
                    "q" .. "" .. ("sx253xhmqxik6"):sub(5, 9):reverse():reverse():reverse():reverse():reverse() .. "" .. "4w",
                    current
                )
            else
                local v9 = p38

                repeat
                    local homeItemBinder = HomeItemBinder:Get(v9)

                    if homeItemBinder then
                        homeItemBinder:Damage()

                        return
                    end

                    local cameraBinder = CameraBinder:Get(v9)

                    if cameraBinder then
                        cameraBinder:Damage()

                        return
                    end

                    local explodableBarrelBinder = ExplodableBarrelBinder:Get(v9)

                    if explodableBarrelBinder then
                        -- decoded: "qqmhx34w"
                        Event:FireServer(
                            "q" .. "" .. ("evqe"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("g6nxhmf1p"):sub(4, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("f4x3e"):sub(4, 4):reverse():reverse():reverse() .. "" .. "4w",
                            explodableBarrelBinder.obj,
                            self.__ClassName
                        )

                        return
                    end

                    v9 = v9.Parent
                until v9 == workspace
            end
        end
    end)

    local connection = RunService.Heartbeat:Connect(function()
        debug.profilebegin("Gun Bullet Emitter Update")
        self.BulletEmitter:Update()
        debug.profileend()
    end)

    self.Maid:GiveTask(function()
        if #self.BulletEmitter.Bullets > 0 then
            self.BulletEmitter.OnQueueEmptied:Connect(function()
                connection:Disconnect()
                connection = nil
                self.BulletEmitter:Destroy()
            end)
        else
            connection:Disconnect()
            connection = nil
            self.BulletEmitter:Destroy()
        end
    end)
end

function Gun.SetupSprings(self, p43)
    if self.Local and p43 and p43.SpringItemOffset then
        self.SpringItemOffset = p43.SpringItemOffset
        self.SpringItemOffset.Damp = 0.7
        self.SpringItemOffset.Freq = 50
        self.SpringItemOffset:SetTarget(self.Config.Motion.Hip.Springs.ItemOffset)
    else
        self.SpringItemOffset = Spring.new(self.Config.Motion.Hip.Springs.ItemOffset, Vector3.new(), 0.7, 50)
    end

    if self.Local and p43 and p43.SpringItemRotation then
        self.SpringItemRotation = p43.SpringItemRotation
        self.SpringItemRotation.Damp = 0.9
        self.SpringItemRotation.Freq = 25
        self.SpringItemRotation:SetTarget(self.Config.Motion.Hip.Springs.ItemRotation)
    else
        self.SpringItemRotation = Spring.new(self.Config.Motion.Hip.Springs.ItemRotation, Vector3.new(), 0.9, 25)
    end

    if self.Local and p43 and p43.SpringNeckRotation then
        self.SpringNeckRotation = p43.SpringNeckRotation
        self.SpringNeckRotation.Damp = 0.9
        self.SpringNeckRotation.Freq = 25
        self.SpringNeckRotation:SetTarget(self.Config.Motion.Hip.Springs.NeckRotation)
    else
        self.SpringNeckRotation = Spring.new(self.Config.Motion.Hip.Springs.NeckRotation, Vector3.new(), 0.9, 25)
    end
end

function Gun.UpdateItemSprings(self)
    local itemOffset = self.SpringItemOffset:Update()
    local axisAngle, v10 = self.SpringItemRotation:Update()
    local itemRotationCFrame = FromAxisAngle(axisAngle)
    local itemRotationVelocityCFrame = FromAxisAngle(v10 * 0.01)

    self.ItemOffsetPosition = itemOffset
    self.ItemRotationCFrame = itemRotationCFrame
    self.ItemRotationVelocityCFrame = itemRotationVelocityCFrame
end

function Gun.UpdateItemJoints(self)
end

function Gun.ApplyItemJointsC1(self)
    if self.Motor then
        self.Motor.C1 = self.ItemRotationCFrame * CFrame.new(self.ItemOffsetPosition) * self.JointWaist.C1
    end
end

function Gun.ApplyItemJointsTransform(self)
    if self.Motor then
        self.Motor.Transform = (self.ItemRotationCFrame * CFrame.new(self.ItemOffsetPosition) * self.JointWaist.C1):Inverse()
    end
end

function Gun.UpdateBodySprings(self)
    self.NeckRotationPosition = self.SpringNeckRotation:Update()
end

function Gun.UpdateMousePosition(self)
    local now = tick()
    local mousePosition = if self.Local then self:ProjectMouseLocationToWorld((self:GetMouseLocation())) else self.SpringThirdMousePosition:Update()

    self.MousePosition = mousePosition

    if self.Local and remote and now - self.LastReplicateMousePosition > 0.25 then
        self.LastReplicateMousePosition = now
        remote:FireServer(mousePosition)
    end
end

function Gun.ComputeBodyJoints(self)
    local JointRoot = self.JointRoot
    local JointWaist = self.JointWaist
    local localPoint = (self.RootPart.CFrame * JointRoot.C0 * JointRoot.Transform * JointRoot.C1:Inverse() * self.JointWaistC0):PointToObjectSpace(self.MousePosition)
    local x = localPoint.x
    local y = localPoint.y
    local z = localPoint.z
    local v11 = self.ItemRotationCFrame:Inverse() * JointWaist.C1:Inverse() * self.ItemRotationCFrame * CFrame.new(self.ItemOffsetPosition + self.TipOffset) * JointWaist.C1
    local x2 = v11.x
    local y2 = v11.y
    local z2 = v11.z
    local offsetLookAtTarget = GeomUtils.offsetLookAtTarget
    local v12, v13

    v13, v12 = offsetLookAtTarget(x2, y2, z2, x, y, z)

    if v12 < -1.382300767579509 then
        v12 = -1.382300767579509
    end

    self.JointWaistTransform = CFrame.Angles(0, v13, 0) * CFrame.Angles(v12, 0, 0) * self.ItemRotationCFrame:inverse()
    self.JointNeckTransform = self.ItemRotationCFrame * FromAxisAngle(self.NeckRotationPosition) * self.ItemRotationVelocityCFrame
end

function Gun.ApplyBodyJointsTransform(self)
    if self.JointWaistTransform then
        self.JointWaist.Transform = self.JointWaistTransform
        self.JointNeck.Transform = self.JointNeckTransform
    end
end

function Gun.ClearBodyTransform(self)
    local JointWaist = self.JointWaist
    local JointNeck = self.JointNeck

    JointWaist.Transform = CFrame.new()
    JointNeck.Transform = CFrame.new()
end

function Gun.UpdateTipDirection(self)
    local Tip = self.Tip

    if Tip == nil then
        return
    end

    local v14 = self.MousePosition - Tip.Position

    if v14.Magnitude > 0.001 then
        self.TipDirection = v14.Unit
    else
        self.TipDirection = Tip.CFrame.LookVector
    end
end

function Gun.UpdateArmIK(self)
    local IK = self.IK
    local Model = self.Model

    IK.RightArm = Model.Skeleton.RightArm.Position
    IK.LeftArm = Model.Skeleton.LeftArm.Position
    IK.RightAngle = self.Config.Motion.RightElbowAngle
    IK.LeftAngle = self.Config.Motion.LeftElbowAngle
end

function Gun.ComputeArmJoints(self)
    if not self.Model:IsDescendantOf(workspace) or not self.Character.PrimaryPart then
        return
    end

    self:UpdateArmIK()
    R15IKv2.ComputeArms(self.IK)
end

function Gun.ApplyArmJoints(self)
    local IK = self.IK

    R15IKv2.ApplyArms(IK)

    if self.Config.Motion.RightWristRotation then
        IK.RightWrist.Transform = self.Config.Motion.RightWristRotation
    end

    if self.Config.Motion.LeftWristRotation then
        IK.LeftWrist.Transform = self.Config.Motion.LeftWristRotation
    end
end

function Gun.ReloadDropAmmoVisual(self)
    local Ammo = self.Model.Model:FindFirstChild("Ammo")

    if not Ammo then
        return
    end

    local clone = Ammo:Clone()

    clone:ClearAllChildren()
    clone.CFrame = Ammo.CFrame
    clone.CanCollide = true
    clone.CollisionGroup = "NoCollide"
    clone.Velocity = Vector3.new(0, -20, 0)
    clone.Parent = workspace
    Debris:AddItem(clone, 6)
    Ammo.Transparency = 1
end

function Gun.ReloadRefillAmmoVisual(self)
    local Ammo = self.Model.Model:FindFirstChild("Ammo")

    if Ammo then
        Ammo.Transparency = 0
    end
end

function Gun.ReloadDropAmmoSound(self)
    error("TODO: Implement")
end

function Gun.ReloadRefillAmmoSound(_)
    error("TODO: Implement")
end

function Gun._reloadBroadcast(self)
    local reloadRemote = self.inventoryItemValue:FindFirstChild(GunSystemConsts.RELOAD_REMOTE_NAME)

    if reloadRemote then
        reloadRemote:FireServer()
    end
end

function Gun.ReloadLocal(self, _)
    self:StartReloadProgressCircle()

    return true
end

function Gun.ReloadAnyone(self)
    self:ReloadDropAmmoVisual()
    self:ReloadDropAmmoSound()
    task.delay(
        self.Config.ReloadTime - (self.Config.LocalReloadOffset or 0),
        function()
            if self.Destroyed then
                return false
            end

            self:ReloadRefillAmmoVisual()

            if self.Destroyed then
                return false
            end

            self:ReloadRefillAmmoSound()

            if self.Destroyed then
                return false
            end

            return true
        end
    )
end

function Gun._checkReloadCondition(self)
    if self.IsReloading or self.Local and self.inventoryItemValue:GetAttribute("IsReloading") or self:GetAmmoLeft() <= 0 then
        return false
    end

    return true
end

function Gun.Reload(self)
    if not self:_checkReloadCondition() then
        return false
    end

    self.IsReloading = true
    task.delay(self.Config.ReloadTime, function()
        if self.Destroyed then
            return false
        end

        self.IsReloading = false

        return true
    end)

    if self.Local or self.SimulateLocal then
        self:_reloadBroadcast()
    end

    if self.Local then
        self:ReloadLocal()
    end

    self:ReloadAnyone()

    return true
end

function Gun.GetAmmoLeft(self)
    return InventoryItemUtils.getAttr(self.inventoryItemValue, "AmmoLeft") or (1/0)
end

function Gun.ShootCheckConditions(self)
    local Tip = self.Tip

    if self.IsReloading or self.IsEquipping or self.BlockFire or self.inventoryItemValue:GetAttribute("IsReloading") then
        return false
    end

    if self.Local then
        if InventoryItemUtils.getAttr(self.inventoryItemValue, "AmmoCurrentLocal") <= 0 then
            self:ShootSound(true)

            if self.IsReloading == false then
                self:InputBegan({
                    UserInputType = Enum.UserInputType.Keyboard,
                    KeyCode = Enum.KeyCode.R
                })
            end

            return false
        end

        if Tip then
            local RootPartPosition = self.RootPart.Position
            local v15 = Tip.Position - RootPartPosition
            local _, position = RayCast.RayIgnoreNonCollideWithIgnoreList(
                RootPartPosition,
                v15.Unit,
                v15.Magnitude,
                self.IgnoreList,
                nil,
                nil,
                self._customCollideFunc
            )

            if (position - Tip.Position).Magnitude > 0.1 then
                return false
            end
        end
    end

    if not self:CheckNextShotPossible() then
        return false
    end

    return true
end

function Gun.CheckNextShotPossible(self)
    local Player = self.Player
    local ServerTimeNow = workspace:GetServerTimeNow()
    local nextShotPossible = GunUtils.getNextShotPossible(Player)

    if nextShotPossible and ServerTimeNow < nextShotPossible then
        return false
    end

    return true
end

function Gun.SetNextShotPossible(self)
    local FireFreq = self.Config.FireFreq
    local Player = self.Player
    local ServerTimeNow = workspace:GetServerTimeNow()

    GunUtils.setLastShotTime(Player, ServerTimeNow)

    if FireFreq then
        GunUtils.setNextShotPossible(Player, ServerTimeNow + 1 / FireFreq)

        return true
    end

    warn("No FireFreq")

    return false
end

function Gun.ShootLocal(self)
    if not self.Local then
        return false
    end

    HapticEffect.basic(0.2, 0.25)

    local v16 = if self.IsScoping then 0.3 else 1
    local CamShakeMagnitude = self.Config.CamShakeMagnitude

    self.SpringCamera:Accelerate(Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit * 0.15 * CamShakeMagnitude * v16)
    self.CrossHair.Spring:Accelerate(600 * (if self.IsScoping then 0.3 else 1))

    return true
end

function Gun.ShootOther(self)
    local Tip = self.Tip

    self.SpringItemOffset:Accelerate(Vector3.new(0, 0, 50) + Vector3.new(
        math.random() * 2 - 1,
        math.random() * 2 - 1,
        math.random() * 2 - 1
    ).Unit * 3)
    self.SpringItemRotation:Accelerate(Vector3.new(-1, 2, 0).Unit * 12 + Vector3.new(
        math.random() * 2 - 1,
        math.random() * 2 - 1,
        math.random() * 2 - 1
    ).Unit * 2)

    local CFrame = Tip.CFrame
    local TipDirection = self.TipDirection

    if not TipDirection then
        return
    end

    local function getLocalBulletDirection()
        local v17 = (self.BulletSpread or 0) + (self.Config.BulletSpread or 0)

        return GunUtils.getBulletDirection(CFrame, TipDirection, v17)
    end

    if self.Config.BulletsPerShot then
        for _ = 1, self.Config.BulletsPerShot do
            local v18 = (self.BulletSpread or 0) + (self.Config.BulletSpread or 0)
            local bulletDirection = GunUtils.getBulletDirection(CFrame, TipDirection, v18)

            self.BulletEmitter:Emit(CFrame.Position, bulletDirection, self.Config.BulletSpeed)
        end
    else
        local v19 = (self.BulletSpread or 0) + (self.Config.BulletSpread or 0)
        local bulletDirection = GunUtils.getBulletDirection(CFrame, TipDirection, v19)

        self.BulletEmitter:Emit(CFrame.Position, bulletDirection, self.Config.BulletSpeed)
    end

    return true
end

function Gun.ShootFx(self)
    local Tip = self.Tip

    if not Tip then
        return
    end

    if not ({
        Flintlock = 1,
        NerfRevolver = 20,
        Revolver = 20,
        Shotgun = 20,
        Sniper = 3
    })[self.__ClassName] then
    end

    local ParticleEmitter = Tip:FindFirstChild("ParticleEmitter")

    if ParticleEmitter then
        ParticleEmitter:Emit(1)
    end

    local ParticleEmitterFlash = Tip:FindFirstChild("ParticleEmitterFlash")

    if ParticleEmitterFlash then
        ParticleEmitterFlash:Emit(1)
    end

    local PointLight = Tip:FindFirstChild("PointLight", true)

    if PointLight then
        PointLight.Enabled = true
        task.delay(0.1, function()
            PointLight.Enabled = false
        end)
    end
end

function Gun.Shoot(self)
    self:ShootLocal()
    self:ShootOther()
    self:ShootSound(false)
    self:ShootFx()

    return true
end

function Gun.ShootSound(self, _)
    error("TODO: Implement")
end

function Gun._attemptShoot(self)
    if not self:ShootCheckConditions() then
        return false
    end

    if self.PreFireFunc then
        self:PreFireFunc()

        if self.Destroyed or not self:ShootCheckConditions() then
            return false
        end

        if self.Local or self.SimulateLocal then
            self:UpdateMousePosition()
            self:UpdateTipDirection()
        end

        self:DecrementAmmo()
        self:SetNextShotPossible()

        if self.Local or self.SimulateLocal then
            self:_shootBroadcast()
        end

        self:Shoot()

        return true
    end

    if self.Local or self.SimulateLocal then
        self:UpdateMousePosition()
        self:UpdateTipDirection()
    end

    self:DecrementAmmo()
    self:SetNextShotPossible()

    if self.Local or self.SimulateLocal then
        self:_shootBroadcast()
    end

    self:Shoot()

    return true
end

function Gun._startReloading(self)
    if self.IsReloading == false then
        self:InputBegan({
            FlagReload = true
        })
    end
end

function Gun.DecrementAmmo(self)
    if not self.Local and not self.SimulateLocal then
        return false
    end

    local v20 = InventoryItemUtils.getAttr(self.inventoryItemValue, "AmmoCurrent") - 1

    InventoryItemUtils.setAttr(self.inventoryItemValue, "AmmoCurrentLocal", v20)

    if v20 <= 0 then
        self:_startReloading()
    end

    return true
end

function Gun._shootBroadcast(self)
    local shootRemote = self.inventoryItemValue:FindFirstChild(GunSystemConsts.SHOOT_REMOTE_NAME)

    if shootRemote then
        shootRemote:FireServer()
    end
end

function Gun.UpdateCrossHair(self)
    if self.CrossHair then
        self.CrossHair:Update(self:GetMouseLocation())
    end
end

function Gun.RenderStepped(self)
    if self.Local then
        self:UpdateCrossHair()
    end

    debug.profilebegin("UpdateMousePosition")
    self:UpdateMousePosition()
    debug.profileend()
    debug.profilebegin("UpdateItemSprings")
    self:UpdateItemSprings()
    debug.profileend()
    debug.profilebegin("UpdateBodySprings")
    self:UpdateBodySprings()
    debug.profileend()
    debug.profilebegin("ComputeBodyJoints")
    self:ComputeBodyJoints()
    debug.profileend()

    if self.Local then
        debug.profilebegin("ApplyItemJoints")
        self:ApplyItemJointsC1()
        debug.profileend()
    end

    self:UpdateItemJoints()
    debug.profilebegin("ComputeArmJoints")
    self:ComputeArmJoints()
    debug.profileend()
    self:UpdateTipDirection()

    if (self.Local or self.SimulateLocal) and self.IsShooting == true then
        self:_attemptShoot()
    end
end

function Gun.Stepped(self)
    self:ClearBodyTransform()
    debug.profilebegin("ApplyBodyJoints")
    self:ApplyBodyJointsTransform()
    debug.profileend()

    if not self.Local then
        debug.profilebegin("ApplyItemJoints")
        self:ApplyItemJointsTransform()
        debug.profileend()
    end

    self:ApplyArmJoints()
end

function Gun.ShootBegin(self, _)
    if self.Config.FireAuto or InputUtils.isTouch() and self.Config.FireAutoMobile then
    else
        self:_attemptShoot()

        return
    end

    self.IsShooting = true
end

function Gun.ShootEnd(self, _)
    if self.IsShooting == true then
        self.IsShooting = false
    end
end

function Gun.LocalScopeChanged(self)
    if AimAssist.canAimAssist() then
        local maid = self.maid

        local function finishedCallback()
            maid.aimAssistMaid = nil
        end

        if self.IsScoping then
            maid.aimAssistMaid = AimAssist.aimAssist(self, finishedCallback)
            maid.aimAssistScan = Interval.every(0.25):Connect(function()
                if maid.aimAssistMaid == nil then
                    maid.aimAssistMaid = AimAssist.aimAssist(self, finishedCallback)
                end
            end)
        else
            maid.aimAssistMaid = nil
            maid.aimAssistScan = nil
        end
    end
end

function Gun.ScopeBegin(self)
    if self.IsLeaning or VehicleUtils.GetLocalVehiclePacket() or self.IsScoping then
        return false
    end

    self.SpringItemOffset:SetTarget(self.Config.Motion.Scope.Springs.ItemOffset)
    self.SpringItemRotation:SetTarget(self.Config.Motion.Scope.Springs.ItemRotation)
    self.SpringNeckRotation:SetTarget(self.Config.Motion.Scope.Springs.NeckRotation)

    if self.Local then
        local FOV = self.Config.Motion.Scope.FOV or 50

        ItemCamera.Zoom(FOV)
        self.CrossHair:ADS(true)

        if math.abs(n1 - 1) > 0.001 then
            ItemCamera.setSensitivity(n1)
        end
    end

    self.IsScoping = true

    if self.Local then
        self:LocalScopeChanged()
    end

    return true
end

function Gun.ScopeEnd(self)
    if self.IsLeaning or not self.IsScoping then
        return false
    end

    self.SpringItemOffset:SetTarget(self.Config.Motion.Hip.Springs.ItemOffset)
    self.SpringItemRotation:SetTarget(self.Config.Motion.Hip.Springs.ItemRotation)
    self.SpringNeckRotation:SetTarget(self.Config.Motion.Hip.Springs.NeckRotation)

    if self.Local then
        ItemCamera.Zoom(70)
        self.CrossHair:ADS(false)
        ItemCamera.setSensitivity(1)
    end

    self.IsScoping = false

    if self.Local then
        self:LocalScopeChanged()
    end

    return true
end

function Gun.SetLeaning(self, isLeaning, isLeaningRight)
    self.IsLeaning = isLeaning
    self.IsLeaningRight = isLeaningRight

    if self.IsLeaning then
        if self.IsLeaningRight == true then
            self.SpringItemOffset:SetTarget(Vector3.new(0.9, 1, -1.9))
            self.SpringItemRotation:SetTarget(Vector3.new(0.2, 0, 0.6))
            self.SpringNeckRotation:SetTarget(Vector3.new(0, 0, -0.5))
        else
            self.SpringItemOffset:SetTarget(Vector3.new(-0.6, 1, -1.9))
            self.SpringItemRotation:SetTarget(Vector3.new(0.2, 0, -0.6))
            self.SpringNeckRotation:SetTarget(Vector3.new(0, 0, 0.5))
        end
    else
        self.SpringItemOffset:SetTarget(self.Config.Motion.Hip.Springs.ItemOffset)
        self.SpringItemRotation:SetTarget(self.Config.Motion.Hip.Springs.ItemRotation)
        self.SpringNeckRotation:SetTarget(self.Config.Motion.Hip.Springs.NeckRotation)
    end

    if self.Local then
        -- decoded: "rua1en9u"
        Event:FireServer(
            "r" .. "" .. ("qdmm1aui"):sub(5, 7):reverse():reverse():reverse() .. "" .. "" .. ("xgner0i"):sub(4, 4):reverse() .. "" .. "" .. ("ocj2nc"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "9u",
            isLeaning,
            isLeaningRight
        )
    end
end

function Gun.InputBegan(self, input, p93)
    if p93 then
        return false
    end

    local v21 = input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2
    local v22 = input.UserInputType == Enum.UserInputType.MouseButton2
    local v23 = type(input) == "table" and input.FlagReload ~= nil
    local v24 = input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.V
    local v25 = type(input) == "table" and input.FlagToggleSkins ~= nil

    if v21 then
        self:ShootBegin(input)
    elseif v22 and self.ScopeBegin then
        self:ScopeBegin()

        if self.Local then
            self:BroadcastInputBegan(input)
        end
    elseif v23 and self.Reload then
        task.spawn(self.Reload, self)

        if self.Local then
            self:BroadcastInputBegan(input)
        end
    elseif v24 then
        if UI.IsOpen == false then
            Item.InputBegan(self, input, p93)
        end
    elseif v25 then
        if UI.IsOpen == false then
            UI.Open()
            self.CrossHair:Disable()

            if ItemCamera.Locked == true then
                ItemCamera.setLocked(false)

                function self.Maid.undoCameraLock()
                    ItemCamera.setLocked(true)
                end
            end
        else
            UI.Close()
            self.CrossHair:Enable()
            self.Maid.undoCameraLock = nil
        end
    end
end

function Gun.InputEnded(self, input, p95)
    if p95 then
        return false
    end

    local v26 = input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2
    local v27 = input.UserInputType == Enum.UserInputType.MouseButton2

    if v26 then
        self:ShootEnd(input)
    elseif v27 and self.ScopeEnd then
        self:ScopeEnd()

        if self.Local then
            self:BroadcastInputEnded(input)
        end
    end
end

function Gun.SetThirdMousePosition(self, thirdMousePosition)
    self.SpringThirdMousePosition:SetTarget(thirdMousePosition)
end

function Gun._getUncachedViewDist(self)
    return (self.RootPart.Position - CurrentCamera.CFrame.Position).Magnitude
end

function Gun._getViewDist(self)
    local now = os.clock()

    if not (now - self._lastUpdateViewDist > 0.1) then
        return self._viewDist
    end

    self._lastUpdateViewDist = now

    local uncachedViewDist = self:_getUncachedViewDist()

    self._viewDist = uncachedViewDist

    return uncachedViewDist
end

function Gun._getUpdateRate(self, p100)
    if not self.Model:IsDescendantOf(workspace) then
        return 1
    end

    p100 = p100 or 512

    local viewDist = self:_getViewDist()

    if viewDist < p100 then
        return 0
    end

    return (viewDist - p100) / (1024 - p100)
end

function Gun.Equip(self)
    self:RenderStepped()
    self:Stepped()

    local name = InventoryItemUtils.getName(self.inventoryItemValue)
    local duration = GunUtils.getEquipTime(name) or GunSystemConsts.GUN_EQUIP_TIME

    if GunUtils.getShouldAddEquipTime(self) and duration > 0 then
        if InventoryItemUtils.getAttr(self.inventoryItemValue, "AmmoCurrent") <= 0 then
            self.maid:GiveTask(task.defer(function()
                self:_startReloading()
            end))
        else
            self.IsEquipping = true
            self:StartReloadProgressCircle(duration)
            self.maid:GiveTask(task.delay(duration, function()
                self.IsEquipping = false
            end))
        end
    end

    self.maid:GiveTask(function()
        local Player = self.Player

        if Player and Player.SetAttribute then
            GunUtils.setNextShotPossible(Player, nil)
        end
    end)

    local lastTime = 0

    if self.Local then
        self.Maid:GiveTask(RunService.RenderStepped:Connect(function()
            if not self.Destroyed then
                local now = os.clock()

                if now - lastTime > self:_getUpdateRate() then
                    lastTime = now
                    debug.profilebegin("Gun RenderStepped")
                    self:RenderStepped()
                    debug.profileend()
                end
            end
        end))
    else
        self.Maid:GiveTask(RunService.Heartbeat:Connect(function()
            if not self.Destroyed then
                local now = os.clock()

                if now - lastTime > self:_getUpdateRate() then
                    lastTime = now
                    debug.profilebegin("Gun RenderStepped")
                    self:RenderStepped()
                    debug.profileend()
                end
            end
        end))
    end

    local n4 = 0

    self.Maid:GiveTask(RunService.Stepped:Connect(function()
        if not self.Destroyed then
            local now = os.clock()
            local updateRate = self:_getUpdateRate()

            if self.Local or self.SimulateLocal then
                updateRate = 0
            end

            if updateRate < now - n4 then
                n4 = now
                debug.profilebegin("Gun Stepped")
                self:Stepped()
                debug.profileend()
            end
        end
    end))

    if self.Heartbeat then
        self.Maid:GiveTask(RunService.Heartbeat:Connect(function()
            if not self.Destroyed then
                debug.profilebegin("Gun Heartbeat")
                self:Heartbeat()
                debug.profileend()
            end
        end))
    end
end

function Gun.Unequip(self)
    if self.IsLeaning then
        self:SetLeaning(false)
    end

    if self.IsScoping then
        self:ScopeEnd()
        CurrentCamera.FieldOfView = 70
    end

    if self.Local and UI.IsOpen == true then
        UI.Close()
    end
end

function Gun.Destroy(self)
    self:Unequip()
    Item.Destroy(self)
end

return Gun
