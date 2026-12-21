local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemSystem = require(ReplicatedStorage.Game.ItemSystem.ItemSystem)
local InventoryItemOwnerBinder = require(ReplicatedStorage.Inventory.InventoryItemOwnerBinder)
local NPC = require(ReplicatedStorage.NPC.NPC)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local Maid = require(ReplicatedStorage.Std.Maid)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local GuardNPCShared = require(ReplicatedStorage.GuardNPC.GuardNPCShared)
local GuardNPCUtils = require(ReplicatedStorage.GuardNPC.GuardNPCUtils)
local GuardNPCConsts = require(ReplicatedStorage.GuardNPC.GuardNPCConsts)
local NPCConsts = require(ReplicatedStorage.NPC.NPCConsts)
local MinimapService = require(ReplicatedStorage.App.MinimapService)
local Math = require(ReplicatedStorage.Module.Math)
local Players = game:GetService("Players")
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local GuardNPCBinder = {}

GuardNPCBinder.__index = GuardNPCBinder
setmetatable(GuardNPCBinder, NPC)

local Animation = Instance.new("Animation")

Animation.AnimationId = "rbxassetid://752174810"

function GuardNPCBinder.new(p1, p2)
    local self = NPC.new(p1, p2)

    setmetatable(self, GuardNPCBinder)

    local maid = Maid.new()

    self._maid:GiveTask(maid)

    local function observePlayerObj(p3)
        maid:DoCleaning()

        if p3 then
            maid:GivePromise(InventoryItemOwnerBinder:Promise(p3):andThen(function(p4)
                local Equipped = ItemSystem.GetEquipped(p4)

                if Equipped then
                    self:_onItemEquipped(Equipped)
                end

                maid:GiveTask(ItemSystem.onItemEquipped:Connect(function(p5)
                    if p5.Player == p4 then
                        self:_onItemEquipped(p5)
                    end
                end))
            end))
        end
    end

    observePlayerObj(p2.characterToPlayerObj.Value)
    self._maid:GiveTask(p2.characterToPlayerObj.Changed:Connect(observePlayerObj))

    local t1 = {
        flash = true,
        part = self.obj.PrimaryPart,
        color = Color3.fromRGB(255, 204, 0),
        name = Math.Base85UUID(5),
        size = UDim2.new(0, 12, 0, 12)
    }

    self._maid:GiveTask(MinimapService.add(t1))

    local function initializePlayerPushing()
        local t2 = {}

        self._maid:GiveTask(RunService.Heartbeat:Connect(function()
            local characters = {}
            local ServerTimeNow = workspace:GetServerTimeNow()

            for _, player in Players:GetPlayers() do
                local Character = player.Character

                if Character then
                    local distance = (Character.PrimaryPart.Position - self.obj.PrimaryPart.Position).Magnitude
                    local v1 = if t2[player.UserId] then ServerTimeNow - t2[player.UserId] else (1/0)

                    if distance <= GuardNPCConsts.DIST_TO_PUSH_WITHIN and GuardNPCConsts.TIME_BETWEEN_PUSHES < v1 then
                        t2[player.UserId] = ServerTimeNow
                        table.insert(characters, Character)
                    end
                end
            end

            for _, character in characters do
                character.PrimaryPart:ApplyImpulse((character.PrimaryPart.Position - self.obj.PrimaryPart.Position).Unit * GuardNPCConsts.PUSH_IMPULSE_MULTIPLIER)
            end

            return true
        end))
    end

    local track

    self._maid:GiveTask(RxInstanceUtils.observeAttribute(self.obj, "IsParachuting", function(p6, maid)
        if p6 and not track then
            track = self.obj.Humanoid:LoadAnimation(Animation)
        end

        if p6 then
            track:Play()
            maid:GiveTask(function()
                track:Stop()
            end)
        end
    end))

    return self
end

function GuardNPCBinder._onItemEquipped(self, p8)
    local v2 = math.random() * 100

    p8.SimulateLocal = true
    p8.MinimalFx = true
    p8.BulletEmitter.SimulateLocal = true
    p8.BulletEmitter.IgnoreLocalPlayer = false
    p8.BulletEmitter.ShieldBlockPct = 0.75
    p8.BulletEmitter.IgnoreGuards = true
    p8.BulletEmitter.Color = Color3.fromRGB(196, 40, 28)

    local n1 = 0
    local vector = Vector3.new()
    local v3 = os.clock()
    local n2 = 0
    local canSeeTarget = false
    local v4 = os.clock()

    local function update()
        local v5 = os.clock() + v2

        if not self.obj.Humanoid or self.obj.Humanoid.Health <= 0 then
            return false
        end

        if self:GetTargetType() == NPCConsts.DEST_TYPE.IDLE then
            if v5 - n1 > 1.5 then
                local v6 = GeomUtils.randomPointInCircle()

                vector = Vector3.new(v6.X, 0, v6.Y)
                n1 = v5
            end

            local speed = self.obj.PrimaryPart.Velocity.Magnitude
            local thirdMousePosition = self.obj.PrimaryPart.Position + self.obj.PrimaryPart.CFrame.LookVector * 10

            if speed < 8 then
                thirdMousePosition += vector * 7
            end

            p8:SetThirdMousePosition(thirdMousePosition)
        else
            local Target = self:GetTarget()

            if not Target or typeof(Target) ~= "Instance" then
                return false
            end

            if v5 - v4 > 1 then
                canSeeTarget = GuardNPCShared.canSeeTarget(self.obj, Target, self.occlusionCastParams)
                v4 = v5
            end

            if not canSeeTarget then
                return false
            end

            local TargetParent = Target.Parent

            if not TargetParent then
                return false
            end

            local Position = TargetParent:FindFirstChild("Head").Position

            p8.BulletSpread = GuardNPCUtils.getBulletSpread(self.obj)
            p8:SetThirdMousePosition(Position)

            local triggerPressFreq = GuardNPCUtils.getTriggerPressFreq(self.obj)

            if v5 - v3 > 1 / triggerPressFreq then
                v3 = v5
                n2 = math.random()
                p8:InputBegan({
                    UserInputType = Enum.UserInputType.MouseButton1
                })
                task.delay(math.min(0.5, 1 / triggerPressFreq * n2), function()
                    if not p8.Destroyed then
                        p8:InputEnded({
                            UserInputType = Enum.UserInputType.MouseButton1
                        })
                    end
                end)

                return true
            end
        end

        return false
    end

    self._maid.itemHeartbeat = RunService.Heartbeat:Connect(function()
        debug.profilebegin("GuardNPC Heartbeat")
        update()
        debug.profileend()
    end)
end

return ManifestBinder.new(GuardNPCConsts.TAG_NAME, {
    humanoid = "Humanoid",
    characterToPlayerObj = GuardNPCConsts.CHARCTER_TO_PLAYER_OBJ_NAME
}, GuardNPCBinder)
