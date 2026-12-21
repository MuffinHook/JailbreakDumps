local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CurrentCamera = workspace.CurrentCamera
local BountyBoardService = require(ReplicatedStorage.Bounty.BountyBoardService)
local MinimapConsts = require(ReplicatedStorage.App.MinimapConsts)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local Localization = require(ReplicatedStorage.Module.Localization)

local function comma(p1)
    local v1, v2, v3 = string.match(p1, "^([^%d]*%d)(%d*)(.-)$")

    return v1 .. v2:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v3
end

local function FormatMoney(p2)
    local v4 = if p2 >= 0 then "" else "-"
    local v5 = math.abs(p2)
    local v6, v7, v8 = string.match(v5, "^([^%d]*%d)(%d*)(.-)$")

    return v4 .. Localization:FormatByKey("General.Cash", { v6 .. v7:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v8 })
end

local function getMapConfig()
    local world = RunUtils.getWorld()

    return {
        imageId = MinimapConsts.MAP_IMAGE_ID[world],
        worldWidth = MinimapConsts.MAP_WORLD_WIDTH[world],
        worldHeight = MinimapConsts.MAP_WORLD_HEIGHT[world],
        centerX = MinimapConsts.MAP_WORLD_CENTER_X[world],
        centerZ = MinimapConsts.MAP_WORLD_CENTER_Y[world]
    }
end

local function worldToHologramLocal(p3: vector, p4, p5)
    local Size = p4.Size
    local x = (p3.X - p5.centerX) / p5.worldWidth * Size.X
    local z = (p3.Z - p5.centerZ) / p5.worldHeight * Size.Z

    return (Vector3.new(x, Size.Y * 0.5 + 0.1, z))
end

local function setupMapPart(parent, p6)
    parent.Size = Vector3.new(30, 1.2, 30)

    local Minimap = parent:FindFirstChild("Minimap")

    if not Minimap then
        Minimap = Instance.new("Decal")
        Minimap.Name = "Minimap"
        Minimap.Face = Enum.NormalId.Top
        Minimap.Rotation = 180
        Minimap.Parent = parent
    end

    Minimap.Texture = ("rbxassetid://%d"):format(p6.imageId)
end

local function MakeSystem(mapPart)
    local mapConfig = getMapConfig()

    mapPart.Size = Vector3.new(30, 1.2, 30)

    local Minimap = mapPart:FindFirstChild("Minimap")

    if not Minimap then
        Minimap = Instance.new("Decal")
        Minimap.Name = "Minimap"
        Minimap.Face = Enum.NormalId.Top
        Minimap.Rotation = 180
        Minimap.Parent = mapPart
    end

    Minimap.Texture = ("rbxassetid://%d"):format(mapConfig.imageId)

    local Folder = Instance.new("Folder")

    Folder.Name = "HologramMarkers"
    Folder.Parent = mapPart

    return {
        LastRender = 0,
        MapPart = mapPart,
        MapConfig = mapConfig,
        MarkersFolder = Folder,
        PlayerNodes = {}
    }
end

local systems = {}
local t1 = {}

local function DestroySystem(value)
    for i = #systems, 1, -1 do
        if systems[i] == value then
            table.remove(systems, i)
            break
        end
    end

    for _, playerNode in value.PlayerNodes do
        if playerNode.BountyGui then
            playerNode.BountyGui:Destroy()
        end

        if playerNode.Part then
            playerNode.Part:Destroy()
        end
    end

    local PlayerNodes = value.PlayerNodes

    table.clear(PlayerNodes)

    if value.MarkersFolder then
        value.MarkersFolder:Destroy()
    end
end

local function SetNodeColor(p7, color)
    local Part = p7.Part

    Part.Color = color

    local SelectionBox = Part:FindFirstChildOfClass("SelectionBox")

    if SelectionBox then
        local r = color.r
        local g = color.g
        local b = color.b

        SelectionBox.Color3 = Color3.new(r + 0.2, g + 0.2, b + 0.2)
    end
end

local function ConstructPlayerNode(playerNode, color)
    local Part = Instance.new("Part")

    Part.Size = Vector3.new(0.32, 0.08, 0.32)
    Part.Transparency = 0
    Part.Material = Enum.Material.Neon
    Part.CanCollide = false
    Part.Anchored = true
    Part.TopSurface = Enum.SurfaceType.Smooth
    Part.BottomSurface = Enum.SurfaceType.Smooth

    local SelectionBox = Instance.new("SelectionBox")

    SelectionBox.Parent = Part
    SelectionBox.Adornee = Part
    SelectionBox.LineThickness = 0.0001
    playerNode.Part = Part

    local Part2 = playerNode.Part

    Part2.Color = color

    local SelectionBox2 = Part2:FindFirstChildOfClass("SelectionBox")

    if SelectionBox2 then
        local r = color.r
        local g = color.g
        local b = color.b

        SelectionBox2.Color3 = Color3.new(r + 0.2, g + 0.2, b + 0.2)
    end
end

local function RenderSystem(system)
    local now = tick()
    local MapPart = system.MapPart
    local _CFrame = MapPart.CFrame
    local PlayerNodes = system.PlayerNodes
    local seen = {}

    for _, player in Players:GetPlayers() do
        local Name = player.Name
        local Character = player.Character

        if Character then
            local PrimaryPart = Character.PrimaryPart

            if PrimaryPart then
                seen[Name] = true

                local playerNode = PlayerNodes[Name]

                if not playerNode then
                    playerNode = {
                        IsPolice = false
                    }
                    PlayerNodes[Name] = playerNode
                    ConstructPlayerNode(playerNode, Color3.fromRGB(240, 20, 20))
                    playerNode.Part.Parent = system.MarkersFolder
                end

                local PrimaryPartPosition = PrimaryPart.Position
                local MapConfig = system.MapConfig
                local Size = MapPart.Size
                local x = (PrimaryPartPosition.X - MapConfig.centerX) / MapConfig.worldWidth * Size.X
                local z = (PrimaryPartPosition.Z - MapConfig.centerZ) / MapConfig.worldHeight * Size.Z
                local vector = Vector3.new(x, Size.Y * 0.5 + 0.1, z)
                local _, ry = PrimaryPart.CFrame:ToEulerAnglesYXZ()
                local y = (math.cos(8 * (now % 6.283185307179586)) * 0.5 + 0.5) * 0.08

                playerNode.Part.CFrame = _CFrame * CFrame.new(vector + Vector3.new(0, y, 0)) * CFrame.Angles(0, ry, 0)

                local TeamValue = player:FindFirstChild("TeamValue")

                if TeamValue then
                    local isPolice = TeamValue.Value == "Police"

                    if not playerNode.BountyGui then
                        local clone = ReplicatedStorage.Resource.HologramBounty:Clone()

                        clone.Parent = playerNode.Part
                        clone.Frame.Player.Text = player.DisplayName
                        playerNode.BountyGui = clone
                    end

                    if playerNode.Bounty and not isPolice then
                        playerNode.BountyGui.Frame.Bounty.Visible = true

                        local Bounty = playerNode.BountyGui.Frame.Bounty
                        local Bounty2 = playerNode.Bounty
                        local v9 = if Bounty2 >= 0 then "" else "-"
                        local v10 = math.abs(Bounty2)
                        local v11, v12, v13 = string.match(v10, "^([^%d]*%d)(%d*)(.-)$")

                        Bounty.Text = v9 .. Localization:FormatByKey("General.Cash", {
                            v11 .. v12:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v13
                        })
                    else
                        playerNode.BountyGui.Frame.Bounty.Visible = false
                    end

                    if playerNode.IsPolice ~= isPolice then
                        playerNode.IsPolice = isPolice

                        local v14 = isPolice and Color3.new(1, 1, 1) or Color3.fromRGB(240, 20, 20)
                        local Part = playerNode.Part

                        Part.Color = v14

                        local SelectionBox = Part:FindFirstChildOfClass("SelectionBox")

                        if SelectionBox then
                            local r = v14.r
                            local g = v14.g
                            local b = v14.b

                            SelectionBox.Color3 = Color3.new(r + 0.2, g + 0.2, b + 0.2)
                        end

                        playerNode.BountyGui.Frame.Player.TextColor3 = v14
                    end
                end
            end
        end
    end

    for key, playerNode in PlayerNodes do
        if not seen[key] then
            if playerNode.BountyGui then
                playerNode.BountyGui:Destroy()
            end

            playerNode.Part:Destroy()
            PlayerNodes[key] = nil
        end
    end
end

return {
    Init = function()
        BountyBoardService.onBountiesUpdated:Connect(function(p8)
            for _, system in systems do
                for _, v15 in p8 do
                    local playerNode = system.PlayerNodes[v15.Name]

                    if playerNode then
                        playerNode.Bounty = v15.Bounty
                    end
                end
            end
        end)

        local mapHolograms = {}

        local function AddedFun(mapHologram)
            table.insert(mapHolograms, mapHologram)
        end

        local function RemovedFun(mapHologram)
            for i = #mapHolograms, 1, -1 do
                if mapHolograms[i] == mapHologram then
                    table.remove(mapHolograms, i)

                    local value = t1[mapHologram]

                    if value then
                        t1[mapHologram] = nil
                        DestroySystem(value)
                    end

                    return
                end
            end
        end

        for _, mapHologram in CollectionService:GetTagged("MapHologram") do
            table.insert(mapHolograms, mapHologram)
        end

        CollectionService:GetInstanceAddedSignal("MapHologram"):Connect(AddedFun)
        CollectionService:GetInstanceRemovedSignal("MapHologram"):Connect(RemovedFun)

        local lastTime = tick()

        RunService.Heartbeat:Connect(function()
            debug.profilebegin("Hologram")

            local now = tick()

            if now - lastTime > 1 then
                lastTime = now

                for _, mapPart in mapHolograms do
                    local value = t1[mapPart]

                    if (mapPart.Position - CurrentCamera.CFrame.Position).Magnitude < 500 then
                        if not value then
                            local System = MakeSystem(mapPart)

                            table.insert(systems, System)
                            t1[mapPart] = System
                        end
                    elseif value then
                        t1[mapPart] = nil
                        DestroySystem(value)
                    end
                end
            end

            for _, system in systems do
                local n1 = 1
                local distance = (system.MapPart.Position - CurrentCamera.CFrame.Position).Magnitude

                if distance < 100 then
                    n1 = 0
                elseif distance < 300 then
                    n1 = 0.1
                elseif distance < 500 then
                    n1 = 0.2
                end

                if n1 < now - system.LastRender then
                    system.LastRender = now
                    RenderSystem(system)
                end
            end

            debug.profileend()
        end)
    end
}
