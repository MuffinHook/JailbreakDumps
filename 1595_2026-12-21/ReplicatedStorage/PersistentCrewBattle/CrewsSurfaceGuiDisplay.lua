local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PersistentCrewBattleConsts = require(script.Parent.PersistentCrewBattleConsts)
local persistentCrewBattleStore = require(script.Parent.persistentCrewBattleStore)
local PersistentCrewConsts = require(ReplicatedStorage.PersistentCrew.PersistentCrewConsts)
local persistentCrewStore = require(ReplicatedStorage.PersistentCrew.persistentCrewStore)
local CrewLeaderboard = require(ReplicatedStorage.PersistentCrewBattle.UI.CrewLeaderboard)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Interval = require(ReplicatedStorage.Std.Interval)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local createElement = Roact.createElement
local CrewsSurfaceGuiDisplay = {}

CrewsSurfaceGuiDisplay.ClassName = "CrewsSurfaceGuiDisplay"
CrewsSurfaceGuiDisplay.__index = CrewsSurfaceGuiDisplay

function CrewsSurfaceGuiDisplay.new(model, displayType)
    if not PersistentCrewBattleConsts.LEADERBOARD_DISPLAY_TYPE_ENUM:GetValueFromEnum(displayType) then
        error("Invalid displayType: " .. tostring(displayType))
    end

    local self = BaseObject.new(model)

    setmetatable(self, CrewsSurfaceGuiDisplay)
    RxInstanceUtils.yieldForProperty(model, "PrimaryPart")

    local function attemptViewClanId(p1)
        ReplicatedStorage:FindFirstChild(PersistentCrewConsts.VIEW_CLAN_REMOTE_NAME):FireServer(p1)
        persistentCrewStore:dispatch({
            type = "setGroupVisible",
            value = true
        })
    end

    local enabled, updateEnabled = Roact.createBinding(true)

    self.maid:GiveTask(Interval.every(1):Connect(function()
        local Character = Players.LocalPlayer.Character
        local value = enabled:getValue()

        local function setCurrEnabled(currEnabled)
            if currEnabled ~= value then
                updateEnabled(currEnabled)
            end
        end

        if not Character then
            if value ~= false then
                updateEnabled(false)
            end

            return
        end

        local PrimaryPart = Character.PrimaryPart

        if not PrimaryPart or (PrimaryPart.Position - model.PrimaryPart.Position).Magnitude >= PersistentCrewBattleConsts.UNRENDER_LEADERBOARD_DISPLAY_DISTANCE then
            if value ~= false then
                updateEnabled(false)
            end
        elseif value ~= true then
            updateEnabled(true)
        end
    end))

    local aspectRatio = self.obj.PrimaryPart.Size.X / self.obj.PrimaryPart.Size.Y
    local v1 = RoactRodux.connect(function(state, _)
        local leaderboardInfo

        if displayType == PersistentCrewBattleConsts.LEADERBOARD_DISPLAY_TYPE_ENUM.CrewsInServer then
            leaderboardInfo = state.crewsInServerDisplayInfo
        elseif displayType == PersistentCrewBattleConsts.LEADERBOARD_DISPLAY_TYPE_ENUM.Leaderboard then
            leaderboardInfo = state.leaderboardInfo
        else
            error("Invalid displayType: " .. tostring(displayType))
        end

        return {
            leaderboardInfo = leaderboardInfo
        }
    end)(CrewLeaderboard)
    local pixelsPerStud = if self.obj.PrimaryPart.Size.Y < 30 then 80 else 20
    local element = createElement("SurfaceGui", {
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Adornee = self.obj.PrimaryPart,
        Face = Enum.NormalId.Front,
        SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
        PixelsPerStud = pixelsPerStud,
        Enabled = enabled
    }, {
        Display = createElement(v1, {
            displayType = displayType,
            aspectRatio = aspectRatio,
            attemptViewClanId = attemptViewClanId
        })
    })
    local element2 = Roact.createElement(RoactRodux.StoreProvider, {
        store = persistentCrewBattleStore
    }, { element })
    local CrewsInServerGui = Roact.mount(element2, Players.LocalPlayer.PlayerGui, "CrewsInServerGui")

    self.maid:GiveTask(function()
        Roact.unmount(CrewsInServerGui)
    end)

    return self
end

return CrewsSurfaceGuiDisplay
