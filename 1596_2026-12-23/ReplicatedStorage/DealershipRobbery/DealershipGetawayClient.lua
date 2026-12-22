local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local MinimapService = require(ReplicatedStorage.App.MinimapService)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local DealershipRobberyUtils = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyUtils)
local DealershipGetawayCutscene = require(ReplicatedStorage.DealershipRobbery.DealershipGetawayCutscene)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Interval = require(ReplicatedStorage.Std.Interval)
local LocalPlayer = Players.LocalPlayer
local GETAWAY_TRACK_IDS = DealershipRobberyConsts.GETAWAY_TRACK_IDS
local color = Color3.fromRGB(0, 144, 81)
local color2 = Color3.fromRGB(158, 75, 0)
local DealershipGetawayClient = {}
local Sound, LocalVehicleModel, v1
local t1 = {}

local function getDrivenCar()
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    if LocalVehiclePacket
        and not LocalVehiclePacket.Passenger
        and LocalVehiclePacket.Model:HasTag(DealershipRobberyConsts.GETAWAY_TAG_NAME) then
        return LocalVehiclePacket.Model
    end

    return nil
end

local function getWaypointPosition()
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()
    local v2 = if LocalVehiclePacket and not LocalVehiclePacket.Passenger then if LocalVehiclePacket.Model:HasTag(DealershipRobberyConsts.GETAWAY_TAG_NAME) then LocalVehiclePacket.Model else nil else nil
    local destination = DealershipRobberyUtils.getDestination()

    if not v2
        or not destination
        or DealershipRobberyUtils.getGetawayDisabled(v2)
        or DealershipGetawayCutscene.isActive() then
        return nil
    end

    local teamId = PlayerUtils.getTeamId(LocalPlayer)

    if teamId == Settings.EnumTeam.Criminal then
        return DealershipRobberyUtils.getDestinationWaypoint(destination)
    end

    if teamId == Settings.EnumTeam.Police then
        return DealershipRobberyUtils.getDealershipWaypoint(destination)
    end

    return nil
end

local function getSeatedCar()
    local LocalVehicleModel = VehicleUtils.GetLocalVehicleModel()

    if LocalVehicleModel
        and LocalVehicleModel:HasTag(DealershipRobberyConsts.GETAWAY_TAG_NAME)
        and not DealershipRobberyUtils.getGetawayDisabled(LocalVehicleModel) then
        return LocalVehicleModel
    end

    return nil
end

local function pickTrack(p1: number?)
    local v3

    repeat
        v3 = GETAWAY_TRACK_IDS[math.random(#GETAWAY_TRACK_IDS)]
    until v3 ~= p1 or #GETAWAY_TRACK_IDS < 2

    return v3
end

local function updateMusic()
    local LocalVehicleModel2 = VehicleUtils.GetLocalVehicleModel()

    if not (LocalVehicleModel2 and LocalVehicleModel2 ~= v1)
        or not LocalVehicleModel2:HasTag(DealershipRobberyConsts.GETAWAY_TAG_NAME)
        or PlayerUtils.getTeamId(LocalPlayer) ~= Settings.EnumTeam.Criminal then
        LocalVehicleModel2 = nil
    end

    if Sound and not LocalVehicleModel:IsDescendantOf(workspace) then
        Sound:Destroy()
        Sound = nil
        LocalVehicleModel = nil
    end

    if Sound then
        Sound.Playing = LocalVehicleModel2 == LocalVehicleModel
    end

    if not LocalVehicleModel2 or LocalVehicleModel2 == LocalVehicleModel then
        return
    end

    if Sound then
        Sound:Destroy()
    end

    Sound = nil
    LocalVehicleModel = LocalVehicleModel2

    if LocalVehicleModel2 then
        local v4 = pickTrack(nil)
        local Sound2 = Instance.new("Sound")

        Sound2.SoundId = "rbxassetid://" .. v4
        Sound2.Looped = true
        Sound2.Volume = DealershipRobberyConsts.GETAWAY_MUSIC_VOLUME
        Sound2.SoundGroup = SoundService:FindFirstChild("RobberyMusic")
        Sound2.DidLoop:Connect(function()
            v4 = pickTrack(v4)
            Sound2.SoundId = "rbxassetid://" .. v4
            Sound2.TimePosition = 0
            Sound2:Play()
        end)
        Sound2.Parent = SoundService
        Sound2:Play()
        Sound = Sound2
    end
end

local function makeTimer(parent)
    local BillboardGui = Instance.new("BillboardGui")

    BillboardGui.ClipsDescendants = true
    BillboardGui.MaxDistance = 200
    BillboardGui.Size = UDim2.fromScale(3.857, 2.667)
    BillboardGui.StudsOffsetWorldSpace = Vector3.new(0, parent.Size.Y * 0.5 + 2, 0)

    local TextLabel = Instance.new("TextLabel")

    TextLabel.BackgroundTransparency = 1
    TextLabel.FontFace = Font.new("rbxasset://fonts/families/Oswald.json")
    TextLabel.RichText = true
    TextLabel.Size = UDim2.fromScale(1, 1)
    TextLabel.TextColor3 = color
    TextLabel.TextScaled = true
    TextLabel.TextStrokeTransparency = 0

    local UIStroke = Instance.new("UIStroke")

    UIStroke.Color = Color3.fromRGB(33, 33, 33)
    UIStroke.Thickness = 2.8
    UIStroke.Parent = TextLabel
    TextLabel.Parent = BillboardGui
    BillboardGui.Parent = parent

    return {
        billboard = BillboardGui,
        label = TextLabel
    }
end

local function updateTimers()
    for key, value in t1 do
        if not key:IsDescendantOf(workspace) or not key:HasTag(DealershipRobberyConsts.GETAWAY_TAG_NAME) then
            value.billboard:Destroy()
            t1[key] = nil
        end
    end

    local ServerTimeNow = workspace:GetServerTimeNow()

    for _, v5 in CollectionService:GetTagged(DealershipRobberyConsts.GETAWAY_TAG_NAME) do
        local getawayExpires = DealershipRobberyUtils.getGetawayExpiresAt(v5)
        local BoundingBox = v5:FindFirstChild("BoundingBox")
        local timer = t1[v5]

        if getawayExpires and BoundingBox and not DealershipRobberyUtils.getGetawayDisabled(v5) then
            if not timer or timer.billboard.Parent ~= BoundingBox then
                if timer then
                    timer.billboard:Destroy()
                end

                timer = makeTimer(BoundingBox)
                t1[v5] = timer
            end

            local v6 = math.max(math.ceil(getawayExpires - ServerTimeNow), 0)

            if v6 <= 60 then
                timer.label.Text = tostring(v6)
                timer.label.TextColor3 = color2
            else
                timer.label.Text = string.format("%d:%02d", v6 // 60, v6 % 60)
                timer.label.TextColor3 = color
            end
        elseif timer then
            timer.billboard:Destroy()
            t1[v5] = nil
        end
    end
end

local function makeBarricades(name: string)
    local clone = ReplicatedStorage.DealershipRobbery.Res.Barricades:Clone()

    for _, child in clone:GetChildren() do
        if child.Name ~= name and child.Name ~= "Permanent" then
            child:Destroy()
        end
    end

    clone.Parent = workspace

    return clone
end

function DealershipGetawayClient.init()
    local v7, waypointPosition, barricades, v8

    Interval.every(0.25):Connect(function()
        local LocalVehicleModel = VehicleUtils.GetLocalVehicleModel()
        local v9 = if LocalVehicleModel then if LocalVehicleModel:HasTag(DealershipRobberyConsts.GETAWAY_TAG_NAME)
            and not DealershipRobberyUtils.getGetawayDisabled(LocalVehicleModel) then LocalVehicleModel else nil else nil

        updateMusic()
        updateTimers()

        if v9 and v9 ~= v8 then
            if not barricades then
                barricades = makeBarricades(DealershipRobberyUtils.getBarricadeGroup(v9)
                    or DealershipRobberyUtils.getRandomBarricadeGroup())
            end

            v8 = v9
        end

        if barricades and not v8:IsDescendantOf(workspace) then
            barricades:Destroy()
            barricades = nil
            v8 = nil
        end

        local waypointPosition2 = getWaypointPosition()

        if waypointPosition2 ~= waypointPosition then
            if v7 then
                v7()
                v7 = nil
            end

            waypointPosition = waypointPosition2

            if waypointPosition2 then
                v7 = MinimapService.addWaypoint({
                    name = "DealershipGetaway",
                    priority = 1000,
                    minDist = 0,
                    position = waypointPosition2
                })
            end
        end
    end)
end

function DealershipGetawayClient.takeMusic(p2)
    v1 = p2

    if LocalVehicleModel ~= p2 then
        return nil
    end

    Sound = nil
    LocalVehicleModel = nil

    return Sound
end

return DealershipGetawayClient
