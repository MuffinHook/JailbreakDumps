local Players = game:GetService("Players")
local VRService = game:GetService("VRService")
local t1 = { "BasePart", "Decal", "Beam", "ParticleEmitter", "Trail", "Fire", "Smoke", "Sparkles", "Explosion" }
local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
local ok, result = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserHideCharacterParticlesInFirstPerson")
end)
local v1 = ok and result
local TransparencyController = {}

TransparencyController.__index = TransparencyController

function TransparencyController.new()
    local self = setmetatable({}, TransparencyController)

    self.transparencyDirty = false
    self.enabled = false
    self.lastTransparency = nil
    self.descendantAddedConn = nil
    self.descendantRemovingConn = nil
    self.toolDescendantAddedConns = {}
    self.toolDescendantRemovingConns = {}
    self.cachedParts = {}

    return self
end

function TransparencyController:HasToolAncestor(toolAncestor)
    if toolAncestor.Parent == nil then
        return false
    end

    assert(toolAncestor.Parent, "")

    return toolAncestor.Parent:IsA("Tool") or self:HasToolAncestor(toolAncestor.Parent)
end

function TransparencyController:IsValidPartToModify(descendant)
    if v1 then
        for _, className in t1 do
            if descendant:IsA(className) then
                return not self:HasToolAncestor(descendant)
            end
        end
    else
        if not descendant:IsA("BasePart") and not descendant:IsA("Decal") then
            return false
        end

        return not self:HasToolAncestor(descendant)
    end

    return false
end

function TransparencyController:CachePartsRecursive(descendant)
    if descendant then
        if self:IsValidPartToModify(descendant) then
            self.cachedParts[descendant] = true
            self.transparencyDirty = true
        end

        for _, child in pairs(descendant:GetChildren()) do
            self:CachePartsRecursive(child)
        end
    end
end

function TransparencyController:TeardownTransparency()
    for key, _ in pairs(self.cachedParts) do
        key.LocalTransparencyModifier = 0
    end

    self.cachedParts = {}
    self.transparencyDirty = true
    self.lastTransparency = nil

    if self.descendantAddedConn then
        self.descendantAddedConn:disconnect()
        self.descendantAddedConn = nil
    end

    if self.descendantRemovingConn then
        self.descendantRemovingConn:disconnect()
        self.descendantRemovingConn = nil
    end

    for key, toolDescendantAddedConn in pairs(self.toolDescendantAddedConns) do
        toolDescendantAddedConn:Disconnect()
        self.toolDescendantAddedConns[key] = nil
    end

    for key, toolDescendantRemovingConn in pairs(self.toolDescendantRemovingConns) do
        toolDescendantRemovingConn:Disconnect()
        self.toolDescendantRemovingConns[key] = nil
    end
end

function TransparencyController:SetupTransparency(parent)
    self:TeardownTransparency()

    if self.descendantAddedConn then
        self.descendantAddedConn:disconnect()
    end

    self.descendantAddedConn = parent.DescendantAdded:Connect(function(descendant)
        if self:IsValidPartToModify(descendant) then
            self.cachedParts[descendant] = true
            self.transparencyDirty = true
        elseif descendant:IsA("Tool") then
            if self.toolDescendantAddedConns[descendant] then
                self.toolDescendantAddedConns[descendant]:Disconnect()
            end

            self.toolDescendantAddedConns[descendant] = descendant.DescendantAdded:Connect(function(descendant)
                self.cachedParts[descendant] = nil

                if descendant:IsA("BasePart") or descendant:IsA("Decal") then
                    descendant.LocalTransparencyModifier = 0
                end
            end)

            if self.toolDescendantRemovingConns[descendant] then
                self.toolDescendantRemovingConns[descendant]:disconnect()
            end

            self.toolDescendantRemovingConns[descendant] = descendant.DescendantRemoving:Connect(function(descendant)
                wait()

                if parent and descendant and descendant:IsDescendantOf(parent) and self:IsValidPartToModify(descendant) then
                    self.cachedParts[descendant] = true
                    self.transparencyDirty = true
                end
            end)
        end
    end)

    if self.descendantRemovingConn then
        self.descendantRemovingConn:disconnect()
    end

    self.descendantRemovingConn = parent.DescendantRemoving:connect(function(descendant)
        if self.cachedParts[descendant] then
            self.cachedParts[descendant] = nil
            descendant.LocalTransparencyModifier = 0
        end
    end)
    self:CachePartsRecursive(parent)
end

function TransparencyController:Enable(enabled: boolean)
    if self.enabled ~= enabled then
        self.enabled = enabled
    end
end

function TransparencyController:SetSubject(instance)
    local Parent = if instance and instance:IsA("Humanoid") then instance.Parent else nil

    if instance and (instance:IsA("VehicleSeat") or instance:GetAttribute("VehicleSeatCam")) then
        Parent = if instance:IsA("VehicleSeat") and instance.Occupant then instance.Occupant.Parent else Players.LocalPlayer.Character
    end

    if Parent then
        self:SetupTransparency(Parent)
    else
        self:TeardownTransparency()
    end
end

function TransparencyController:Update(p9)
    local CurrentCamera = workspace.CurrentCamera

    if CurrentCamera and self.enabled then
        local distance = (CurrentCamera.Focus.p - CurrentCamera.CoordinateFrame.p).magnitude
        local v2 = distance < 2 and 1 - (distance - 0.5) / 1.5 or 0

        if v2 < 0.5 then
            v2 = 0
        end

        if self.lastTransparency and v2 < 1 and self.lastTransparency < 0.95 then
            local v4 = v2 - self.lastTransparency
            local v5 = 2.8 * p9
            local v6 = math.clamp(v4, -v5, v5)

            v2 = self.lastTransparency + v6
        else
            self.transparencyDirty = true
        end

        local v3 = math.clamp(CameraUtils.Round(v2, 2), 0, 1)

        if self.transparencyDirty or self.lastTransparency ~= v3 then
            for key, _ in pairs(self.cachedParts) do
                if VRService.VREnabled and VRService.AvatarGestures then
                    local t2 = {
                        [Enum.AccessoryType.Hat] = true,
                        [Enum.AccessoryType.Hair] = true,
                        [Enum.AccessoryType.Face] = true,
                        [Enum.AccessoryType.Eyebrow] = true,
                        [Enum.AccessoryType.Eyelash] = true
                    }

                    if key.Parent:IsA("Accessory") and t2[key.Parent.AccessoryType] or key.Name == "Head" then
                        key.LocalTransparencyModifier = v3
                    else
                        key.LocalTransparencyModifier = 0
                    end
                else
                    key.LocalTransparencyModifier = v3
                end
            end

            self.transparencyDirty = false
            self.lastTransparency = v3
        end
    end
end

return TransparencyController
