game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Telemetry = require(script.Parent.Telemetry)

local function AdDebugPrint(...)
    print("[AdDebug][PlayerRegionTracker]", ...)
end

local PlayerRegionTracker = {}

PlayerRegionTracker.__index = PlayerRegionTracker

local PromptCashBooster = ReplicatedStorage:WaitForChild("AdRewardSystem"):WaitForChild("AdRewardEvents"):WaitForChild("PromptCashBooster")

local function firePromptSignal(p1: string?)
    if PromptCashBooster then
        AdDebugPrint("firePromptSignal called with:", (tostring(p1)))
        PromptCashBooster:Fire(p1)
    end
end

function PlayerRegionTracker.new(player, regionFolder)
    local self = setmetatable({}, PlayerRegionTracker)

    self.Player = player
    self.RegionFolder = regionFolder
    self.Regions = {}
    self._running = false
    self._loopThread = nil
    self:_initRegions()
    self:_connectFolderChanges()

    return self
end

function PlayerRegionTracker:_initRegions()
    for _, child in ipairs(self.RegionFolder:GetChildren()) do
        if child:IsA("BasePart") then
            self:_addRegion(child)
        end
    end

    AdDebugPrint("Initialized regions; count=", #self.RegionFolder:GetChildren())
end

function PlayerRegionTracker:_connectFolderChanges()
    self.RegionFolder.ChildAdded:Connect(function(child)
        if child:IsA("BasePart") then
            self:_addRegion(child)
            AdDebugPrint("Region part added:", child:GetFullName())
        end
    end)
    self.RegionFolder.ChildRemoved:Connect(function(child)
        if child:IsA("BasePart") then
            self.Regions[child] = nil
            AdDebugPrint("Region part removed:", child:GetFullName())
        end
    end)
end

function PlayerRegionTracker:_addRegion(part)
    self.Regions[part] = {
        IsValid = true,
        IsPlayerInside = false,
        NextRecheckTime = 0,
        Part = part,
        Team = part:GetAttribute("Team")
    }
    AdDebugPrint("Tracking region part:", part:GetFullName(), "TeamAttr=", (tostring(part:GetAttribute("Team"))))
end

function PlayerRegionTracker:_getCharacter()
    local Character = self.Player.Character

    if not Character or not Character.Parent then
        return nil, nil, nil
    end

    local Humanoid = Character:FindFirstChildOfClass("Humanoid")
    local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

    if not Humanoid or not HumanoidRootPart then
        return nil, nil, nil
    end

    return Character, Humanoid, HumanoidRootPart
end

function PlayerRegionTracker:_forceLeaveAllRegions()
    for key, region in pairs(self.Regions) do
        if region.IsPlayerInside then
            region.IsPlayerInside = false

            local RegionTag = key:GetAttribute("RegionTag")

            if RegionTag then
                AdDebugPrint("Force leave region", RegionTag)
                Telemetry.send("ExitRegion_" .. RegionTag)
            end

            if PromptCashBooster then
                AdDebugPrint("firePromptSignal called with:", (tostring(nil)))
                PromptCashBooster:Fire(nil)
            end
        end
    end
end

function PlayerRegionTracker:_step()
    local v1, v2, v3 = self:_getCharacter()

    if not v1 or not v2 or v2.Health <= 0 or v2.Health < 100 then
        AdDebugPrint("Character invalid or below REQUIRED_HEALTH; forcing leave of all regions")
        self:_forceLeaveAllRegions()
    else
        local v4 = os.time()
        local Position = v3.Position
        local Team = self.Player.Team

        for key, region in pairs(self.Regions) do
            if not key or not key.Parent then
                self.Regions[key] = nil
                AdDebugPrint("Region part destroyed; removing from tracking")
            elseif not (v4 < (region.NextRecheckTime or 0)) then
                local distance = (key.Position - Position).Magnitude

                if distance > 1000 then
                    if region.IsPlayerInside then
                        region.IsPlayerInside = false

                        local RegionTag = key:GetAttribute("RegionTag")

                        if RegionTag then
                            AdDebugPrint("Leaving region due to distance:", RegionTag, "distance=", distance)
                            Telemetry.send("ExitRegion_" .. RegionTag)
                        end

                        if PromptCashBooster then
                            AdDebugPrint("firePromptSignal called with:", (tostring(nil)))
                            PromptCashBooster:Fire(nil)
                        end
                    end

                    region.IsValid = false
                else
                    region.IsValid = true

                    local v5 = key.Size * 0.5
                    local localPoint = key.CFrame:PointToObjectSpace(Position)

                    if math.abs(localPoint.X) <= v5.X
                        and math.abs(localPoint.Y) <= v5.Y
                        and math.abs(localPoint.Z) <= v5.Z then
                        if not region.IsPlayerInside then
                            local Team2 = region.Team
                            local v6 = false
                            local v7 = if Team ~= nil then Team.Name or tostring(Team) else "nil"
                            local Name = "nil"

                            if typeof(Team2) == "Instance" and Team2:IsA("Team") then
                                Name = Team2.Name

                                if Team and Team == Team2 then
                                    v6 = true
                                end
                            elseif typeof(Team2) == "string" then
                                Name = Team2

                                if Team and Team.Name == Team2 then
                                    v6 = true
                                end
                            elseif Team2 ~= nil then
                                Name = tostring(Team2)
                            end

                            if v6 then
                                region.IsPlayerInside = true

                                local RegionTag = key:GetAttribute("RegionTag")

                                if RegionTag then
                                    AdDebugPrint("EnterRegion", RegionTag, "playerTeam=", v7, "regionTeam=", Name)
                                    Telemetry.send("EnterRegion_" .. RegionTag)
                                end
                            else
                                AdDebugPrint("Team mismatch for region; playerTeam=", v7, "regionTeam=", Name)
                                region.IsValid = false
                                region.NextRecheckTime = v4 + 10
                            end
                        end
                    elseif region.IsPlayerInside then
                        region.IsPlayerInside = false

                        local RegionTag = key:GetAttribute("RegionTag")

                        if RegionTag then
                            AdDebugPrint("ExitRegion", RegionTag)
                            Telemetry.send("ExitRegion_" .. RegionTag)
                        end

                        if PromptCashBooster then
                            AdDebugPrint("firePromptSignal called with:", (tostring(nil)))
                            PromptCashBooster:Fire(nil)
                        end
                    end
                end
            end
        end
    end
end

function PlayerRegionTracker:Start()
    if self._running then
        return
    end

    self._running = true
    AdDebugPrint("Starting region tracker")
    self._loopThread = task.spawn(function()
        while self._running do
            self:_step()
            task.wait(2)
        end
    end)
end

function PlayerRegionTracker:Stop()
    self._running = false
    self._loopThread = nil
    AdDebugPrint("Stopping region tracker")
end

function PlayerRegionTracker:IsInAnyTeamMatchedRegion()
    for _, region in pairs(self.Regions) do
        if region.IsPlayerInside then
            return true
        end
    end

    return false
end

function PlayerRegionTracker:GetCurrentRegionTag()
    for key, region in pairs(self.Regions) do
        if region.IsPlayerInside then
            local RegionTag = key:GetAttribute("RegionTag")

            if RegionTag then
                return RegionTag
            end
        end
    end

    return nil
end

return PlayerRegionTracker
