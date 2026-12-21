local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.TargetingIndicator.TargetingIndicatorConsts)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ArrestZoneSystem = require(ReplicatedStorage.App.ArrestZoneSystem)
local Maid = require(ReplicatedStorage.Std.Maid)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local Settings = require(ReplicatedStorage.Resource.Settings)
require(ReplicatedStorage.Tag.TagUtils)
local TargetingIndicators = ReplicatedStorage.Resource:FindFirstChild("TargetingIndicators")
local Taser = require(ReplicatedStorage.Game.ItemConfig.Taser)
local Handcuffs = require(ReplicatedStorage.Game.ItemConfig.Handcuffs)
local t1 = {}
local TargetingIndicatorService = {}

function TargetingIndicatorService.init()
    local t2 = {}

    local function getClosestPlayer(owner)
        if not owner or not owner.Character or not owner.Character.PrimaryPart then
            return nil, nil, nil, nil
        end

        local PrimaryPartPosition = owner.Character.PrimaryPart.Position
        local child, Magnitude, Magnitude2, Y

        for _, child2 in Players:GetChildren() do
            if child2 ~= owner then
                local Character = child2.Character

                if Character
                    and Character.PrimaryPart ~= nil
                    and child2.TeamValue.Value == Settings.Team.Prisoner
                    and not Character:GetAttribute("HasHandcuffs") then
                    local v1 = Character.PrimaryPart.Position - PrimaryPartPosition
                    local Magnitude3 = v1.Magnitude
                    local Magnitude4 = Vector3.new(v1.X, 0, v1.Z).Magnitude
                    local Y2 = v1.Y

                    if not Magnitude or Magnitude3 < Magnitude then
                        Magnitude = Magnitude3
                        child = child2
                        Magnitude2 = Magnitude4
                        Y = Y2
                    end
                end
            end
        end

        return child, Magnitude, Magnitude2, Y
    end

    InventoryItemSystem.onInventoryItemUnequipped:Connect(function(p1)
        local obj = p1.obj
        local owner = InventoryItemUtils.getOwner(obj)

        if not owner then
            return false
        end

        local v2 = t1[owner.UserId]

        if v2 then
            v2:Destroy()
        end

        return true
    end)
    InventoryItemSystem.onInventoryItemEquipped:Connect(function(p2)
        local obj = p2.obj
        local name = InventoryItemUtils.getName(obj)
        local Range, ArrestDistance, v3

        if name == "Taser" then
            Range = Taser.Range
        else
            if name ~= "Handcuffs" then
                return
            end

            ArrestDistance = Handcuffs.ArrestDistance
            v3 = Handcuffs.ArrestDistance * Handcuffs.VerticalDistMult
        end

        local owner = InventoryItemUtils.getOwner(obj)

        if owner then
            local v4 = t1[owner.UserId]

            if v4 then
                v4:Destroy()
            end

            local maid = Maid.new()

            t1[owner.UserId] = maid
            maid:GiveTask(RunService.Heartbeat:Connect(function()
                local player, v9, v10, v11 = getClosestPlayer(owner)
                local v5 = t2[owner.UserId] or {}

                t2[owner.UserId] = v5

                local Player = v5.Player
                local ItemName = v5.ItemName
                local v6 = ArrestDistance ~= nil and v10 ~= nil and v10 <= ArrestDistance
                local v7 = v3 ~= nil and v11 ~= nil and v11 <= v3
                local v8 = if Range ~= nil then v9 ~= nil and v9 <= Range else v6 and v7

                if player and v8 then
                    local v12 = if ArrestZoneSystem.isPlayerInZone("ContentionZone", owner) then Handcuffs.ContentionDistMult else 1

                    ArrestDistance = Handcuffs.ArrestDistance * v12
                    v3 = Handcuffs.ArrestDistance * Handcuffs.VerticalDistMult * v12

                    local PrimaryPartPosition = owner.Character.PrimaryPart.Position
                    local v13 = player.Character.PrimaryPart.Position - PrimaryPartPosition
                    local Magnitude = v13.Magnitude

                    if Magnitude ~= 0 then
                        local direction = v13.Unit

                        if name == "Taser" and owner.Character.PrimaryPart.CFrame.LookVector:Dot(direction) < 0.9 then
                            maid.targetingMaid = nil

                            return
                        end

                        local raycastParams = RaycastParams.new()

                        raycastParams.FilterDescendantsInstances = { owner.Character }

                        local hit = Raycast.collidable(PrimaryPartPosition, direction, Magnitude, raycastParams)

                        if hit and hit.Instance:IsDescendantOf(player.Character) then
                            if player and v8 and (Player ~= player or ItemName ~= name) then
                                local maid2 = Maid.new()

                                maid.targetingMaid = maid2

                                local v14, v15

                                if name == "Taser" then
                                    v14 = TargetingIndicators:FindFirstChild("TaserBeam")
                                    v15 = TargetingIndicators:FindFirstChild("TaserFlash")
                                elseif name == "Handcuffs" then
                                    v14 = TargetingIndicators:FindFirstChild("HandcuffsBeam")
                                    v15 = TargetingIndicators:FindFirstChild("HandcuffsFlash")
                                else
                                    error("Unknown item")
                                end

                                t2[owner.UserId] = {
                                    Player = player,
                                    ItemName = name,
                                    Maid = maid2
                                }
                                maid2:GiveTask(function()
                                    t2[owner.UserId] = nil
                                end)

                                local clone = v14:Clone()

                                clone:FindFirstChild("Targeter").CanCollide = false
                                clone:FindFirstChild("Targeter").CanQuery = false

                                local clone2 = v15:Clone()

                                clone2.CanCollide = false
                                clone2.CanQuery = false
                                clone.Parent = workspace
                                clone2.Parent = workspace
                                maid2:GiveTask(clone)
                                maid2:GiveTask(clone2)

                                local startTime = os.clock()

                                maid2:GiveTask(RunService.Heartbeat:Connect(function()
                                    local Character = player.Character
                                    local Character2 = owner.Character

                                    if not Character or not Character2 then
                                        return
                                    end

                                    if name == "Taser" then
                                        if ArrestZoneSystem.isPlayerInZone("NoTase", owner) then
                                            maid.targetingMaid = nil

                                            return
                                        end
                                    elseif name == "Handcuffs" and ArrestZoneSystem.isPlayerInZone("NoArrest", owner) then
                                        maid.targetingMaid = nil

                                        return
                                    end

                                    local UpperTorso = Character:FindFirstChild("UpperTorso")
                                    local UpperTorso2 = Character2:FindFirstChild("UpperTorso")

                                    if not UpperTorso or not UpperTorso2 then
                                        return
                                    end

                                    local v16 = Character.PrimaryPart.Position - Vector3.new(
                                        0,
                                        Character.Humanoid.HipHeight + Character.PrimaryPart.Size.Y / 2,
                                        0
                                    )
                                    local Targeter = clone:FindFirstChild("Targeter")
                                    local Attachment = Targeter:FindFirstChild("Attachment")
                                    local AttachmentEnd = Targeter:FindFirstChild("AttachmentEnd")

                                    Attachment.WorldPosition = UpperTorso2.Position
                                    AttachmentEnd.WorldPosition = UpperTorso.Position

                                    local v17 = 6.283185307179586 * (os.clock() % 2) / 2

                                    clone2.CFrame = CFrame.new(v16) * CFrame.Angles(0, v17, 0)

                                    local transparency = math.min(0.9, 1 - (math.cos(os.clock() - startTime) + 1) / 2)

                                    clone2.Decal.Transparency = transparency
                                end))
                            end

                            return
                        end
                    end
                end

                maid.targetingMaid = nil
            end))
        end
    end)
end

return TargetingIndicatorService
