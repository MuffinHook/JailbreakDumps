local ReplicatedStorage = game:GetService("ReplicatedStorage")
local store = require(ReplicatedStorage.App.store)
local WorldMarker = require(ReplicatedStorage.Game.WorldMarker.WorldMarker)
local WorldMarkerGroup = require(ReplicatedStorage.Game.WorldMarker.WorldMarkerGroup)
local WorldMarkerSystem = require(ReplicatedStorage.Game.WorldMarker.WorldMarkerSystem)
local GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
local gameSettingType = require(ReplicatedStorage.GameSettings.gameSettingType)
local gameSettingCategory = require(ReplicatedStorage.GameSettings.gameSettingCategory)
local Roact = require(ReplicatedStorage.Roact)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local Interval = require(ReplicatedStorage.Std.Interval)
local String = require(ReplicatedStorage.Std.String)
local ImportantLocationMarkerSystem = {}

function ImportantLocationMarkerSystem.init()
    local value = true
    local t1 = {
        Gun = {
            ImageId = 15632538723,
            Color = Color3.fromRGB(141, 81, 255)
        },
        Garage = {
            ImageId = 117787277684275,
            Color = Color3.fromRGB(217, 66, 120)
        }
    }
    local worldMarkerGroup = WorldMarkerGroup.new()

    WorldMarkerSystem.addGroup(worldMarkerGroup)

    local self = {}

    self.__index = self
    setmetatable(self, BaseObject)

    function self.new(adornee)
        local v1 = BaseObject.new(adornee)

        setmetatable(v1, self)

        local v2 = t1[adornee.Name]

        if not v2 then
            error(("Missing important location marker entry for: %s"):format(adornee.Name))
        end

        local ImageId = v2.ImageId
        local title: string = adornee.Name .. String.base85UUID(10)

        assert(ImageId)

        local worldMarker = WorldMarker.new()

        worldMarker:SetScreenGui(WorldMarkerSystem.gui)
        worldMarker:SetAdornee(adornee)
        worldMarker:SetIcon(ImageId)
        worldMarker.FrameInner.ImageColor3 = v2.Color
        worldMarkerGroup:Add(worldMarker)
        v1.maid:GiveTask(function()
            worldMarkerGroup:Remove(worldMarker)
        end)
        v1.worldMarker = worldMarker

        local position, updatePosition = Roact.createBinding(worldMarker:GetPosition())
        local markerColor, updateMarkerColor = Roact.createBinding(v2.Color)

        store:dispatch({
            type = "addMinimapLabel",
            title = title,
            imageId = ImageId,
            position = position,
            updatePosition = updatePosition,
            markerColor = markerColor,
            updateMarkerColor = updateMarkerColor
        })
        worldMarker._maid:GiveTask(function()
            store:dispatch({
                type = "removeMinimapLabel",
                title = title
            })
        end)
        worldMarker._maid:GiveTask(Interval.every(0.3333333333333333):Connect(function()
            updatePosition(adornee.Position)
        end))
        worldMarker:SetEnabled(value)

        return v1
    end

    Binder.new("ImportantLocationMarker", self):Start()

    local function setEnabled()
        worldMarkerGroup:SetEnabled(value)
    end

    local t2 = {
        name = "locationMarkers",
        title = "Location Markers",
        defaultValue = true,
        order = 41,
        type = gameSettingType.Checkbox,
        category = gameSettingCategory.Markers
    }

    GameSettingsService.add(t2)

    local function handleSetting(setting)
        value = setting
        worldMarkerGroup:SetEnabled(value)
    end

    value = t2:getValue()
    worldMarkerGroup:SetEnabled(value)
    t2.onChanged:Connect(handleSetting)
end

return ImportantLocationMarkerSystem
