game:GetService("Debris")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatUtils = require(ReplicatedStorage.Combat.CombatUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local GuardNPCBinder = require(ReplicatedStorage.GuardNPC.GuardNPCBinder)
local Audio = require(ReplicatedStorage.Std.Audio)
require(ReplicatedStorage.Module.Time)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local ForcefieldService = require(ReplicatedStorage.Forcefield.ForcefieldService)
require(ReplicatedStorage.Std.Raycast)
local ItemSystem = require(ReplicatedStorage.Game.ItemSystem.ItemSystem)
local Math = require(ReplicatedStorage.Module.Math)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local _ = {
    bullet_flyby_01 = 2121003369,
    bullet_flyby_04 = 2121003636,
    bullet_impact_body_thump_01 = 2121003873,
    bullet_impact_bass = 2837091387
}

local function IntersectRaySphereF(x, y, z, p1, p2, p3, p4, p5, p6, p7, p8)
    local v1 = p4 * p4 * p1 * p1 + p4 * p4 * p2 * p2 + p4 * p4 * p3 * p3
    local v2 = 2 * (p4 * p1 * (x - p5) + p4 * p2 * (y - p6) + p4 * p3 * (z - p7))
    local v3 = p5 * p5 + p6 * p6 + p7 * p7 + x * x + y * y + z * z - 2 * (p5 * x + p6 * y + p7 * z) - p8 * p8
    local v4 = v2 * v2 - 4 * v1 * v3

    if math.abs(v1) < 0.001 or v4 < 0 then
        return nil, nil
    end

    local v5 = v4 ^ 0.5
    local v6 = (-v2 - v5) / (2 * v1)
    local v7 = (-v2 + v5) / (2 * v1)

    if v1 * (1 - v6) * (v7 - v6) < 0 or v1 * v7 * (v7 - v6) < 0 then
        return nil, nil
    end

    return v6, v7
end

local function IntersectRaySphere(p9, p10, p11, p12, p13)
    return IntersectRaySphereF(p9.x, p9.y, p9.z, p10.x, p10.y, p10.z, p11, p12.x, p12.y, p12.z, p13)
end

local Part = Instance.new("Part")

Part.Anchored = true
Part.CFrame = CFrame.new(0, 0, 0)
Part.CanCollide = false
Part.Transparency = 1
Part.Parent = workspace

local Folder = Instance.new("Folder")

Folder.Parent = workspace

local BulletEmitter = {}

BulletEmitter.__index = BulletEmitter

function BulletEmitter.new(p14)
    assert(p14 ~= nil)

    local self = {}

    setmetatable(self, BulletEmitter)
    self.Maid = Maid.new()

    local ignoreList = {}
    local signal = Signal.new()

    self.Maid:GiveTask(signal)

    local signal2 = Signal.new()

    self.Maid:GiveTask(signal2)

    local signal3 = Signal.new()

    self.Maid:GiveTask(signal3)

    local signal4 = Signal.new()

    self.Maid:GiveTask(signal4)
    self.BulletWhizEnabled = true
    self.Local = p14
    self.IgnoreList = ignoreList
    self.IgnoreLocalPlayer = true
    self.OnLocalHitPlayer = signal
    self.OnHitSurface = signal2
    self.OnQueueEmptied = signal3
    self.OnShieldDamage = signal4
    self.Bullets = {}
    self.LastUpdate = nil
    self.LastPlayedWhizSound = nil
    self.GravityVector = nil
    self.LifeSpan = nil
    self.Color = Color3.fromRGB(255, 235, 141)
    self._mapLastHitSurface = {}
    self._customCollidableFunc = self:_buildCustomCollidableFunc()

    return self
end

function BulletEmitter.Emit(self, p16, p17, p18)
    local LineHandleAdornment = Instance.new("LineHandleAdornment")

    LineHandleAdornment.Adornee = Part
    LineHandleAdornment.AdornCullingMode = Enum.AdornCullingMode.Automatic
    LineHandleAdornment.Transparency = 0
    LineHandleAdornment.Color3 = self.Color
    LineHandleAdornment.Thickness = 2
    LineHandleAdornment.SizeRelativeOffset = Vector3.new(0, 0, 0)
    LineHandleAdornment.Length = 0
    LineHandleAdornment.CFrame = CFrame.new()
    LineHandleAdornment.Parent = Folder

    local bullet = { p16, p17, p18, LineHandleAdornment, self.LifeSpan, p16 }
    local t4 = {}

    for _, value in ipairs(self.IgnoreList) do
        t4[#t4 + 1] = value
    end

    bullet[7] = t4
    self.Bullets[#self.Bullets + 1] = bullet
end

local t1 = { 2121003369, 2121003636 }
local t2 = {}

local function getWhizPart()
    local v8 = table.remove(t2)

    if v8 then
        return v8
    end

    local Part = Instance.new("Part")

    Part.Transparency = 1
    Part.Anchored = true
    Part.CanCollide = false
    Part.Size = Vector3.new(1, 1, 1)

    return Part
end

local function returnWhizPart(p19)
    p19.Parent = nil

    if #t2 < 8 then
        t2[#t2 + 1] = p19
    else
        p19:Destroy()
    end
end

function BulletEmitter.PlayWhiz(self, position, distance)
    local v9 = table.remove(t2)
    local v10

    if v9 then
        v10 = v9
    else
        local Part = Instance.new("Part")

        Part.Transparency = 1
        Part.Anchored = true
        Part.CanCollide = false
        Part.Size = Vector3.new(1, 1, 1)
        v10 = Part
    end

    v10.Position = position
    v10.Parent = workspace

    local volume = 0.6 * (1 - distance / 10)

    Audio.ObjectLocal(v10, t1[math.random(1, #t1)], {
        TimePosition = 0.3,
        Volume = volume,
        Pitch = 1 + math.random() * 0.1 - 0.05
    })
    task.delay(3, returnWhizPart, v10)
end

function BulletEmitter.CheckWhiz(self, bullet)
    local now = tick()
    local rootPart = PlayerUtils.getRootPart(LocalPlayer)

    if rootPart ~= nil then
        local position = bullet[1]
        local v11 = bullet[3]
        local distance = (position - rootPart.Position).Magnitude
        local LastPlayedWhizSound = self.LastPlayedWhizSound or 0

        if distance < 10 and v11 > 100 and now - LastPlayedWhizSound > 0.1 then
            self:PlayWhiz(position, distance)
            self.LastPlayedWhizSound = now
        end
    end
end

function BulletEmitter._buildCustomCollidableFunc(self)
    return function(part)
        if part:GetAttribute("InvisibleToBullets") == true then
            return false
        end

        if part.CanCollide then
            return true
        end

        if self._listRootPart then
            for _, rootPart in ipairs(self._listRootPart) do
                if part:IsDescendantOf(rootPart.Parent) then
                    return true
                end
            end
        end
    end
end

local t3 = {}

t3.HairAttachment = true
t3.HatAttachment = true
t3.FaceFrontAttachment = true
t3.FaceCenterAttachment = true

function BulletEmitter.Update(self)
    debug.profilebegin("BulletEmitter Update")

    local now = tick()
    local dt = now - (self.LastUpdate or now)

    self.LastUpdate = now

    local listRootPart
    local Local = self.Local or self.SimulateLocal

    if Local then
        listRootPart = {}

        local seen = {}
        local PrimaryPart = if LocalPlayer.Character then LocalPlayer.Character.PrimaryPart else nil

        for _, humanoid in CollectionService:GetTagged("Humanoid") do
            if humanoid:IsDescendantOf(workspace) then
                local RootPart = humanoid.RootPart

                if RootPart and not seen[RootPart] then
                    seen[RootPart] = true

                    local v13 = not self.IgnoreLocalPlayer or RootPart ~= PrimaryPart

                    if self.IgnoreGuards and GuardNPCBinder:Get(RootPart.Parent) then
                        v13 = false
                    end

                    if v13 then
                        listRootPart[#listRootPart + 1] = RootPart
                    end
                end
            end
        end

        self._listRootPart = listRootPart
    end

    local ShieldBlockPct = self.ShieldBlockPct or 1
    local numBullets = #self.Bullets
    local LifeSpan = self.LifeSpan
    local ListShields = ForcefieldService.ListShields
    local v12 = #ListShields

    if BulletEmitter._militaryForcefield
        and BulletEmitter._militaryForcefield.Part.Transparency < 1
        and not BulletEmitter._militaryForcefield.Ignore then
        ListShields = table.clone(ListShields)
        ListShields[v12 + 1] = BulletEmitter._militaryForcefield
    end

    local Players2 = Players:GetPlayers()

    for i = numBullets, 1, -1 do
        local bullet = self.Bullets[i]
        local v14 = bullet[1]
        local v15 = bullet[2]
        local v16 = bullet[3]
        local v17 = bullet[4]
        local v18 = bullet[5]

        if v18 > 0 and v15 then
            local v19 = v16 * dt
            local v20
            local current = v14
            local v21, Humanoid, v22, isHeadshot

            if not v20 then
                for _, shields in ipairs(ListShields) do
                    local Position = shields.Position
                    local Radius = shields.Radius
                    local v23 = IntersectRaySphereF(
                        v14.x,
                        v14.y,
                        v14.z,
                        v15.x,
                        v15.y,
                        v15.z,
                        v19,
                        Position.x,
                        Position.y,
                        Position.z,
                        Radius
                    )

                    if v23 ~= nil and math.random() < ShieldBlockPct then
                        v20 = true
                        current = v14 + v23 * v15 * v19

                        local direction = (current - Position).Unit

                        current += direction * 0.001
                        v15 -= 2 * v15:Dot(direction) * direction

                        if not shields.Part then
                            self.OnShieldDamage:Fire(shields, current, direction, v21)
                            break
                        end
                        break
                    end
                end

                for _, player in Players2 do
                    local Equipped = ItemSystem.GetEquipped(player)

                    if Equipped and InventoryItemUtils.getName(Equipped.inventoryItemValue) == "ShieldSWAT" then
                        local BulletCollide = Equipped.Model:FindFirstChild("Skeleton"):FindFirstChild("BulletCollide")
                        local BulletCollidePosition = BulletCollide.Position
                        local LookVector = BulletCollide.CFrame.LookVector
                        local point = Math.IntersectRayPlane(v14, v15, BulletCollidePosition, LookVector)

                        if point ~= nil then
                            local localPoint = BulletCollide.CFrame:PointToObjectSpace(point)
                            local v24 = math.abs(localPoint.X) < BulletCollide.Size.X / 2
                            local v25 = math.abs(localPoint.Y) < BulletCollide.Size.Y / 2

                            if v24 and v25 and math.random() < 0.7 then
                                v20 = true
                                current = v14 + point * v15 * v19 + LookVector * 0.001
                                v15 -= 2 * v15:Dot(LookVector) * LookVector
                                break
                            end
                        end
                    end
                end
            end

            if not v20 and Local then
                for _, v26 in ipairs(listRootPart) do
                    local Position = v26.Position
                    local rootPartHitRadius = CombatUtils.getRootPartHitRadius(v26)
                    local v27 = IntersectRaySphereF(
                        v14.x,
                        v14.y,
                        v14.z,
                        v15.x,
                        v15.y,
                        v15.z,
                        v19,
                        Position.x,
                        Position.y,
                        Position.z,
                        rootPartHitRadius
                    )

                    if v27 ~= nil then
                        v20 = v26
                        current = v14 + v27 * v15 * v19

                        local _ = (current - Position).Unit

                        Humanoid = v26.Parent:FindFirstChild("Humanoid")

                        if Humanoid then
                            if Humanoid.Health ~= 0 then
                                v22 = true
                                break
                            end

                            Humanoid = nil
                        else
                            v22 = true
                            break
                        end
                    end
                end
            end

            if not v20 then
                local hit, position, normal, material = RayCast.RayIgnoreNonCollideWithIgnoreList(
                    v14,
                    v15,
                    v19,
                    bullet[7],
                    nil,
                    nil,
                    self._customCollidableFunc
                )

                current = position

                if hit then
                    bullet[7][#bullet[7] + 1] = hit

                    if Local then
                        for _, rootPart in listRootPart do
                            if hit:IsDescendantOf(rootPart.Parent) then
                                local Humanoid2 = rootPart.Parent:FindFirstChild("Humanoid")

                                if Humanoid2 and Humanoid2.Health > 0 then
                                    Humanoid = Humanoid2
                                    break
                                end
                            end
                        end

                        if Humanoid and Players:GetPlayerFromCharacter(Humanoid.Parent) == nil then
                            if hit.Name == "Head" then
                                isHeadshot = true
                            else
                                local Attachment = hit:FindFirstChildOfClass("Attachment")

                                if Attachment and t3[Attachment.Name] then
                                    isHeadshot = true
                                end
                            end
                        end
                    end

                    self.OnHitSurface:Fire(hit, current, normal, material)
                    v22 = true
                end
            end

            if Humanoid then
                local v28 = bullet[6]
                local v29 = LifeSpan - (v18 - dt * ((current - v14).Magnitude / v19))
                local v30 = 0.7483072263887747 * v28.x - 0.6609848067581097 * v28.y - 0.055994465523689876 * v28.z
                local v31 = 0.2852117920578111 * v15.x + 0.3968011188544949 * v15.y - 0.8724695443091369 * v15.z
                local v32 = 0.7483072263887747 * current.x - 0.6609848067581097 * current.y - 0.055994465523689876 * current.z
                local v33 = 0.7483072263887747 * v29
                local v34 = 0.2852117920578111 * v28.x + 0.3968011188544949 * v28.y - 0.8724695443091369 * v28.z
                local v35 = 0.5989077797169704 * v28.x + 0.6369049829533174 * v28.y + 0.485449805936436 * v28.z
                local v36 = 0.2852117920578111 * v29
                local v37 = 0.5989077797169704 * v15.x + 0.6369049829533174 * v15.y + 0.485449805936436 * v15.z
                local v38 = 0.7483072263887747 * v15.x - 0.6609848067581097 * v15.y - 0.055994465523689876 * v15.z
                local v39 = 0.5989077797169704 * current.x + 0.6369049829533174 * current.y + 0.485449805936436 * current.z
                local v40 = 0.2852117920578111 * current.x + 0.3968011188544949 * current.y - 0.8724695443091369 * current.z
                local v41 = 0.5989077797169704 * v29
                local t5 = {
                    isHeadshot = isHeadshot
                }

                if GuardNPCBinder:Get(Humanoid.Parent) == nil then
                end

                self.OnLocalHitPlayer:Fire(Humanoid, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, t5)
            end

            if v22 then
                v18 = 0
            end

            v17.Length = (current - v14).Magnitude
            v17.CFrame = CFrame.new(current, v14)

            if self.Local == false and self.BulletWhizEnabled then
                self:CheckWhiz(bullet)
            end

            if self.GravityVector ~= nil then
                v15 += self.GravityVector * dt / v16
            end

            bullet[1] = current
            bullet[2] = v15
            bullet[3] = v16
            bullet[5] = v18 - dt
        else
            v17:Destroy()
            bullet[4] = nil
            table.remove(self.Bullets, i)
        end
    end

    if numBullets > 0 and #self.Bullets == 0 then
        self.OnQueueEmptied:Fire()
    end

    debug.profileend()
end

function BulletEmitter.Destroy(self)
    for i = #self.Bullets, 1, -1 do
        local bullet = self.Bullets[i]

        bullet[4]:Destroy()
        bullet[4] = nil
    end

    self.Bullets = nil
    self.Maid:Destroy()
    self.Maid = nil
end

return BulletEmitter
