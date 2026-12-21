local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
local VehicleLinkUtils = require(ReplicatedStorage.VehicleLink.VehicleLinkUtils)
local LoadingBar = require(ReplicatedStorage.Game.LoadingBar)
local VehicleLink = {}

VehicleLink.__index = VehicleLink
setmetatable(VehicleLink, BaseObject)

function VehicleLink.new(p1, manifest)
    local self = BaseObject.new(p1)

    setmetatable(self, VehicleLink)
    self.manifest = manifest

    local function checkOwner()
        self:_updateSeeking()
    end

    self:_updateSeeking()
    self.maid:GiveTask(self.manifest.networkOwnerIdObj.Changed:Connect(checkOwner))

    return self
end

function VehicleLink._updateSeeking(self)
    if self:GetOwner() == Players.LocalPlayer then
        self.maid.seeking = Interval.every(0.25):Connect(function()
            if VehicleLinkUtils.getDisabled(self.obj) then
                return
            end

            if not VehicleLinkUtils.getIsLinked(self.obj) then
                local nearestObj = self:_getNearestObj(8)

                if nearestObj ~= self.nearestObj then
                    self.nearestObj = nearestObj

                    if nearestObj then
                        local maid = Maid.new()

                        self.maid.nearestMaid = maid
                        self:_hookNearest(maid)
                    else
                        self.maid.nearestMaid = nil
                    end
                end
            end
        end)
    else
        self.maid.seeking = nil
        self.maid.nearestMaid = nil
    end
end

function VehicleLink._hookNearest(self, maid)
    local nearestObj = self.nearestObj
    local primaryPart = VehicleLinkUtils.getPrimaryPart(nearestObj)
    local partVisualBall = self:_makePartVisualBall()

    partVisualBall.Parent = workspace
    maid:GiveTask(partVisualBall)

    local partVisualBlock = self:_makePartVisualBlock()

    partVisualBlock.Parent = workspace
    maid:GiveTask(partVisualBlock)

    local loadingBar = LoadingBar.new()

    maid:GiveTask(loadingBar)
    loadingBar:SetPosition(UDim2.new(0.5, 0, 0.6666666666666666, 0))

    local lastTime = 0
    local startTime = os.clock()

    local function update()
        local v1 = if nearestObj:GetAttribute("VehicleHasDriver") == true then 5 else 1
        local point = GeomUtils.closestPointInPart(primaryPart, self.obj.Position)

        partVisualBall.CFrame = CFrame.new(point)
        partVisualBlock.Size = primaryPart.Size * 1.02
        partVisualBlock.CFrame = primaryPart.CFrame

        local now = os.clock()
        local elapsed = now - startTime

        loadingBar:SetValue((math.min(1, elapsed / v1)))

        if v1 < elapsed and now - lastTime > 1 then
            lastTime = now
            self.manifest.reqLinkRemote:FireServer(nearestObj, primaryPart.CFrame:PointToObjectSpace(point))
        end
    end

    maid:GiveTask(RunService.Heartbeat:Connect(update))
    update()
    maid:GiveTask(VehicleLinkUtils.getIsLinkedChangedSignal(self.obj):Connect(function()
        if VehicleLinkUtils.getIsLinked(self.obj) then
            maid:DoCleaning()
        end
    end))
    maid:GiveTask(VehicleLinkUtils.getDisabledChangedSignal(self.obj):Connect(function()
        if VehicleLinkUtils.getDisabled(self.obj) then
            maid:DoCleaning()
        end
    end))
end

function VehicleLink._makePartVisualBall(self)
    local Part = Instance.new("Part")

    Part.Size = Vector3.new(1, 1, 1)
    Part.CanCollide = false
    Part.Color = Color3.new(1, 0, 0)
    Part.Shape = Enum.PartType.Ball
    Part.Transparency = 0.3
    Part.TopSurface = 0
    Part.BottomSurface = 0
    Part.Anchored = true

    return Part
end

function VehicleLink._makePartVisualBlock(self)
    local Part = Instance.new("Part")

    Part.CanCollide = false
    Part.Color = Color3.new(0, 1, 0)
    Part.Transparency = 0.8
    Part.TopSurface = 0
    Part.BottomSurface = 0
    Part.Anchored = true

    return Part
end

function VehicleLink._getPrimaryPart(_, model)
    return model:FindFirstChild("BoundingBox") or model.PrimaryPart
end

function VehicleLink._getNearestObj(self, p8)
    local HeliPickup = CollectionService:GetTagged("HeliPickup")
    local nearestObj

    for _, ancestor in ipairs(HeliPickup) do
        if not self.obj:IsDescendantOf(ancestor) then
            local primaryPart = VehicleLinkUtils.getPrimaryPart(ancestor)

            if primaryPart then
                local v2 = GeomUtils.closestPointInPart(primaryPart, self.obj.Position)
                local distance = (self.obj.Position - v2).Magnitude

                if distance < p8 then
                    p8 = distance
                    nearestObj = ancestor
                end
            end
        end
    end

    return nearestObj
end

function VehicleLink.GetOwner(self)
    local Value = self.manifest.networkOwnerIdObj.Value

    return (Players:GetPlayerByUserId(Value))
end

function VehicleLink.Unattach(self)
    self.manifest.reqUnlinkRemote:FireServer()
end

return ManifestBinder.new("VehicleLink", {
    reqLinkRemote = "ReqLink",
    reqUnlinkRemote = "ReqUnlink",
    networkOwnerIdObj = "NetworkOwnerId"
}, VehicleLink)
