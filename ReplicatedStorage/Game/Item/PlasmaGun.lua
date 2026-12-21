local _ = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GunUtils = require(ReplicatedStorage.Game.GunShop.GunUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local GunSystemConsts = require(ReplicatedStorage.Game.ItemSystem.GunSystemConsts)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local Gun = require(script.Parent.Gun)
local random = Random.new()

local function RandomBilateral()
    return random:NextNumber() * 2 - 1
end

local function RandomVector()
    return GeomUtils.randomPointOnSphere()
end

local PlasmaGun = {}

PlasmaGun.__ClassName = "PlasmaGun"
PlasmaGun.__index = PlasmaGun
setmetatable(PlasmaGun, Gun)

function PlasmaGun.new(p1, p2, p3)
    local self = Gun.new(p1, p2, p3)

    setmetatable(self, PlasmaGun)
    self.ListZap = {}

    return self
end

function PlasmaGun.UpdateZap(self, zap)
    local Origin = zap.Origin
    local Target = zap.Target
    local OffsetRadius = zap.OffsetRadius
    local PerDistance = zap.PerDistance
    local Width = zap.Width
    local elapsed = tick() - zap.BornAt
    local v1 = math.min(1 / self.Config.FireFreq, 0.1)
    local v2 = math.ceil((Target - Origin).Magnitude / PerDistance)
    local v3 = 0.3333333333333333 + 0.6666666666666666 * elapsed / v1
    local lastPositionIndex = math.ceil(v3 * v2)
    local LastPositionIndex = zap.LastPositionIndex

    for i = LastPositionIndex, lastPositionIndex do
        if zap.NextPosition == nil then
            local alpha = i / v2
            local nextPosition = Origin * (1 - alpha) + Target * alpha

            if i < v2 then
                nextPosition += GeomUtils.randomPointInSphere() * OffsetRadius
            end

            zap.NextPosition = nextPosition

            local LastPosition = zap.LastPosition
            local distance = (nextPosition - LastPosition).Magnitude
            local Part = Instance.new("Part")

            Part.Anchored = true
            Part.CanCollide = false
            Part.Material = Enum.Material.Neon
            Part.Transparency = 0.1
            Part.Color = Color3.fromRGB(173, 110, 125)
            Part.TopSurface = 0
            Part.BottomSurface = 0
            Part.Size = Vector3.new(Width, Width, distance)
            Part.CFrame = CFrame.new(LastPosition, nextPosition) * CFrame.new(0, 0, -distance * 0.5)
            Part.Parent = workspace.Items

            local SurfaceLight = Instance.new("SurfaceLight")

            SurfaceLight.Angle = 81
            SurfaceLight.Brightness = 2.5
            SurfaceLight.Color = Color3.fromRGB(173, 110, 125)
            SurfaceLight.Face = Enum.NormalId.Bottom
            SurfaceLight.Range = 16
            SurfaceLight.Shadows = false
            SurfaceLight.Parent = Part
            zap.Part = Part
            table.insert(zap.Parts, Part)
        end

        if i == LastPositionIndex then
            local v4 = math.clamp(v3 * v2 - i + 1, 0, 1)
            local LastPosition = zap.LastPosition
            local v5 = zap.NextPosition * v4 + LastPosition * (1 - v4)
            local Part = zap.Part
            local distance = (v5 - LastPosition).Magnitude

            Part.Size = Vector3.new(Width, Width, distance)
            Part.CFrame = CFrame.new(LastPosition, v5) * CFrame.new(0, 0, -distance * 0.5)
        else
            zap.LastPosition = zap.NextPosition
            zap.NextPosition = nil
        end
    end

    zap.LastPositionIndex = lastPositionIndex

    return v3 >= 1
end

function PlasmaGun.DestroyZap(self, zap)
    for _, part in ipairs(zap.Parts) do
        part:Destroy()
    end

    zap.Parts = nil
end

function PlasmaGun.DestroyZaps(self)
    for i = #self.ListZap, 1, -1 do
        local zap = self.ListZap[i]

        table.remove(self.ListZap, i)
        self:DestroyZap(zap)
    end
end

function PlasmaGun.UpdateZaps(self)
    for i = #self.ListZap, 1, -1 do
        local zap = self.ListZap[i]

        if self:UpdateZap(zap) then
            table.remove(self.ListZap, i)
            self:DestroyZap(zap)
        end
    end
end

function PlasmaGun.Heartbeat(self)
    self:UpdateZaps()
end

function PlasmaGun.Zap(self, origin, target, width, offsetRadius, perDistance)
    local zap = {}

    zap.Width = width
    zap.OffsetRadius = offsetRadius
    zap.PerDistance = perDistance
    zap.Origin = origin
    zap.Target = target
    zap.LastPosition = zap.Origin
    zap.NextPosition = nil
    zap.LastPositionIndex = 1
    zap.Parts = {}
    zap.BornAt = tick()
    table.insert(self.ListZap, zap)
end

function PlasmaGun.ShootOther(self)
    local Tip = self.Tip

    self.SpringItemOffset:Accelerate(Vector3.new(0, 0, 30) + GeomUtils.randomPointOnSphere() * 3)
    self.SpringItemRotation:Accelerate(Vector3.new(-1, 2, 0).Unit * 12 + GeomUtils.randomPointOnSphere() * 2)

    local raycastParams = RaycastParams.new()

    raycastParams.FilterDescendantsInstances = self.IgnoreList
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude

    local function collidableFunc(part)
        if part:GetAttribute("InvisibleToBullets") == true then
            return false
        end

        if CharacterUtils.getAncestorPartHumanoid(part) then
            return true
        end

        return part.CanCollide
    end

    for _ = 1, self.Config.BulletsPerShot or 1 do
        local BulletSpread = self.Config.BulletSpread or 0
        local CFrame = Tip.CFrame
        local TipDirection = self.TipDirection or CFrame.LookVector

        if not self.TipDirection then
            warn("No cached tipDirection")
        end

        local bulletDirection = GunUtils.getBulletDirection(CFrame, TipDirection, BulletSpread)
        local hit = Raycast.collidable(Tip.Position, bulletDirection, self.Config.Range, raycastParams, collidableFunc)
        local Instance, Position

        if hit then
            Instance = hit.Instance
            Position = hit.Position
        else
            Position = Tip.Position + bulletDirection * self.Config.Range
        end

        if (self.Local or self.SimulateLocal) and Instance then
            local ancestorPartHumanoid = CharacterUtils.getAncestorPartHumanoid(Instance)

            if ancestorPartHumanoid then
                self.inventoryItemValue:FindFirstChild(GunSystemConsts.DAMAGE_REMOTE_NAME):FireServer(Position, ancestorPartHumanoid)

                if self.CrossHair then
                    self.CrossHair:Flare()
                end

                local soundDebounce = self.soundDebounce or 0

                if os.clock() - soundDebounce > 0.1 then
                    Audio.ObjectLocal(self.Tip, self.Config.Sound.bullet_impact_bass, {
                        TimePosition = 0,
                        Volume = 1,
                        Pitch = 1
                    })
                    self.soundDebounce = os.clock()
                end
            end
        end

        self:Zap(Tip.Position, Position, 0.2, 0.5, 6)
    end

    self:Zap(Tip.Position, Tip.CFrame * Vector3.new(0, 0, -4) + GeomUtils.randomPointOnSphere() * 3, 0.06, 0.2, 1)
    self:Zap(Tip.Position, Tip.CFrame * Vector3.new(0, 0, -4) + GeomUtils.randomPointOnSphere() * 3, 0.06, 0.2, 1)
    self:Zap(Tip.Position, Tip.CFrame * Vector3.new(0, 0, -4) + GeomUtils.randomPointOnSphere() * 3, 0.06, 0.2, 1)
end

function PlasmaGun.ShootSound(self, p12)
    if not p12 then
        Audio.ObjectLocal(self.Tip, 4752401149)
    end
end

function PlasmaGun.ReloadDropAmmoVisual(_)
end

function PlasmaGun.ReloadRefillAmmoVisual(_)
end

function PlasmaGun.ReloadDropAmmoSound(self)
    Audio.ObjectLocal(self.Tip, 16652902841, {
        Volume = 1
    })
end

function PlasmaGun.ReloadRefillAmmoSound(_)
end

function PlasmaGun.Unequip(self)
    Gun.Unequip(self)
    self:DestroyZaps()
end

return PlasmaGun
