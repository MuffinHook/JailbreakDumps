local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local GameUtil = require(script.Parent.GameUtil)
local PlayerUtils = require(script.Parent.PlayerUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local Promise = require(ReplicatedStorage.Std.Promise)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local WorldMarkerGroup = require(ReplicatedStorage.Game.WorldMarker.WorldMarkerGroup)
local WorldMarkerSystem = require(ReplicatedStorage.Game.WorldMarker.WorldMarkerSystem)
local WorldMarker = require(ReplicatedStorage.Game.WorldMarker.WorldMarker)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
local gameSettingType = require(ReplicatedStorage.GameSettings.gameSettingType)
local gameSettingCategory = require(ReplicatedStorage.GameSettings.gameSettingCategory)
local store = require(ReplicatedStorage.App.store)
local Settings = require(ReplicatedStorage.Resource.Settings)
local ROBBERY_STATE_FOLDER_NAME = RobberyConsts.ROBBERY_STATE_FOLDER_NAME
local RobberyMarkerSystem = {}
local t1 = {
    [RobberyConsts.ENUM_ROBBERY.MONEY_TRUCK] = Settings.EnumTeam.Police
}
local t2 = {
    [RobberyConsts.ENUM_ROBBERY.MONEY_TRUCK] = true
}
local t3 = { 4, { 48, 0 }, { 192, 24 }, { (1/0), 10 } }

RobberyMarkerSystem._enabled = true

function RobberyMarkerSystem.init()
    local startTime = os.clock()
    local t4 = {}
    local t5 = {}

    for _, value in ipairs(RobberyConsts.LIST_ROBBERY) do
        local robberyId = RobberyConsts.ENUM_ROBBERY[value]
        local v1 = RobberyConsts.DATA_ROBBERY[robberyId]

        if v1.markerName then
            local t7 = {
                RobberyId = robberyId,
                Name = assert(v1.markerName, "missing markerName"),
                ImageId = assert(v1.imageId, "missing imageId"),
                _stateId = RobberyConsts.ENUM_STATUS.CLOSED,
                _stateIncr = 0
            }

            t5[t7.Name] = t7
            t4[t7.RobberyId] = t7
        end
    end

    local worldMarkerGroup = WorldMarkerGroup.new()

    local function setRobberyMarkerState(num, value)
        local v2 = t4[num]

        if not v2 then
            return
        end

        local stateIncr = v2._stateIncr + 1

        v2._stateIncr = stateIncr

        local _listWorldMarker = v2._listWorldMarker

        if not _listWorldMarker then
            return
        end

        for _, worldMarker in pairs(_listWorldMarker) do
            if worldMarker._maid.robberyMarkerFx ~= nil then
                worldMarker._maid.robberyMarkerFx = nil
                worldMarker.Frame.ImageColor3 = Color3.new(0, 0, 0)
            end
        end

        local minimapLabels = store:getState().minimapLabels
        local minimapLabel

        for _, minimapLabel2 in ipairs(minimapLabels) do
            if minimapLabel2.title == v2.Name then
                minimapLabel = minimapLabel2
                break
            end
        end

        local _enabled = RobberyMarkerSystem._enabled
        local v3 = t1[num]

        if v3 and PlayerUtils.getTeamId(Players.LocalPlayer) ~= v3 and value == RobberyConsts.ENUM_STATUS.OPENED then
            _enabled = false
            v3 = false
        end

        local v4 = false

        if value == RobberyConsts.ENUM_STATUS.OPENED then
            local function func()
                if v2._stateIncr ~= stateIncr then
                    return
                end

                v4 = true

                for _, worldMarker in _listWorldMarker do
                    worldMarker:SetEnabled(_enabled)
                    worldMarker.FrameInner.ImageColor3 = Color3.new(0, 1, 0)
                end

                if minimapLabel then
                    minimapLabel.updateMarkerColor(Color3.new(0, 1, 0))
                end
            end

            if GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.BOSS) or os.clock() - startTime < 66 or t2[num] then
                func()
            else
                Promise.delay(RobberyConsts.NON_BOSS_DELAY):andThen(func)
            end
        elseif value == RobberyConsts.ENUM_STATUS.CLOSED then
            for _, worldMarker2 in _listWorldMarker do
                worldMarker2:SetEnabled(false)
                worldMarker2.FrameInner.ImageColor3 = Color3.new(1, 0, 0)
            end

            if minimapLabel then
                minimapLabel.updateMarkerColor(Color3.new(1, 0, 0))
            end
        elseif value == RobberyConsts.ENUM_STATUS.STARTED then
            local function func()
                if v2._stateIncr ~= stateIncr then
                    return
                end

                v4 = true

                for _, worldMarker in ipairs(_listWorldMarker) do
                    worldMarker:SetEnabled(_enabled)
                    worldMarker.FrameInner.ImageColor3 = Color3.new(0, 1, 0)

                    if minimapLabel then
                        minimapLabel.updateMarkerColor(Color3.new(0, 1, 0))
                    end

                    worldMarker._maid.robberyMarkerFx = RunService.Heartbeat:Connect(function()
                        local v5 = math.cos(os.clock() * 3) * 0.5 + 0.5

                        worldMarker.Frame.ImageColor3 = Color3.new(0, v5, 0)
                        worldMarker.FrameInner.ImageColor3 = Color3.new(v5, 1, v5)

                        if minimapLabel then
                            minimapLabel.updateMarkerColor(Color3.new(v5, 1, v5))
                        end
                    end)
                end
            end

            if GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.BOSS) or os.clock() - startTime < 66 or t2[num] then
                func()
            else
                Promise.delay(RobberyConsts.NON_BOSS_DELAY):andThen(func)
            end
        end

        return v4 and v3 ~= false
    end

    local function addRobberyMarker(robberyMarker)
        local v6 = t5[robberyMarker.Name]

        if not v6 then
            error(("Missing robbery marker entry for: %s"):format(robberyMarker.Name))
        end

        local ImageId = v6.ImageId

        assert(ImageId)

        local worldMarker = WorldMarker.new()

        worldMarker:SetScreenGui(WorldMarkerSystem.gui)
        worldMarker:SetAdornee(robberyMarker)
        worldMarker:SetIcon(ImageId, Color3.fromRGB(0, 0, 0))
        worldMarker:SetSizes(t3)
        worldMarker.FrameInner.ImageColor3 = Color3.new(1, 0, 0)

        if not v6._listWorldMarker then
            v6._listWorldMarker = { worldMarker }
        else
            table.insert(v6._listWorldMarker, worldMarker)
        end

        worldMarkerGroup:Add(worldMarker)

        local position, updatePosition = Roact.createBinding(worldMarker:GetPosition())
        local markerColor, updateMarkerColor = Roact.createBinding(Color3.new(1, 0, 0))

        store:dispatch({
            type = "addMinimapLabel",
            title = robberyMarker.Name,
            imageId = ImageId,
            position = position,
            updatePosition = updatePosition,
            markerColor = markerColor,
            updateMarkerColor = updateMarkerColor
        })
        worldMarker._maid:GiveTask(function()
            store:dispatch({
                type = "removeMinimapLabel",
                title = robberyMarker.Name
            })
        end)
        worldMarker._maid:GiveTask(Interval.every(0.3333333333333333):Connect(function()
            updatePosition(robberyMarker.Position)
        end))

        local child = ReplicatedStorage:FindFirstChild(ROBBERY_STATE_FOLDER_NAME)
        local v7 = false

        if child then
            local child2 = child:FindFirstChild(v6.RobberyId)

            if child2 then
                local num = tonumber(child2.Name)
                local Value = child2.Value

                if setRobberyMarkerState(num, Value) == true then
                    v7 = true
                end
            end
        end

        if not v7 then
            worldMarker:SetEnabled(false)
        end
    end

    for _, robberyMarker in ipairs(CollectionService:GetTagged("RobberyMarker")) do
        addRobberyMarker(robberyMarker)
    end

    CollectionService:GetInstanceAddedSignal("RobberyMarker"):Connect(addRobberyMarker)

    local function cleanupAfterRobberyMarker(robberyMarker)
        local v8 = t5[robberyMarker.Name]

        for i = #v8._listWorldMarker, 1, -1 do
            local worldMarker = v8._listWorldMarker[i]

            if worldMarker:GetAdornee() == robberyMarker then
                worldMarkerGroup:Remove(worldMarker)
                worldMarker:Destroy()
                table.remove(v8._listWorldMarker, i)

                if #v8._listWorldMarker == 0 then
                    v8._listWorldMarker = nil

                    return
                end
                break
            end
        end
    end

    CollectionService:GetInstanceRemovedSignal("RobberyMarker"):Connect(cleanupAfterRobberyMarker)
    WorldMarkerSystem.addGroup(worldMarkerGroup)
    RxInstanceUtils.waitForChild(ReplicatedStorage, ROBBERY_STATE_FOLDER_NAME):andThen(function(p1)
        RxInstanceUtils.observeChildren(p1, function(p2, maid)
            local num = tonumber(p2.Name)

            assert(num)

            local function update(value)
                assert(value)
                assert(typeof(value) == "number")
                setRobberyMarkerState(num, value)
            end

            maid:GiveTask(p2.Changed:Connect(update))

            local Value = p2.Value

            assert(Value)
            assert(typeof(Value) == "number")
            setRobberyMarkerState(num, Value)
        end)
    end)

    local function updateAllRobberyStatus()
        local child = ReplicatedStorage:FindFirstChild(ROBBERY_STATE_FOLDER_NAME)

        if child then
            for _, child in child:GetChildren() do
                local num = tonumber(child.Name)

                assert(num)

                local Value = child.Value

                setRobberyMarkerState(num, Value)
            end
        end
    end

    local t6 = {
        name = "robberyMarkers",
        title = "Robbery Markers",
        defaultValue = true,
        order = 41,
        type = gameSettingType.Checkbox,
        category = gameSettingCategory.Markers
    }

    GameSettingsService.add(t6)

    local function handleSetting(enabled)
        RobberyMarkerSystem._enabled = enabled
        updateAllRobberyStatus()
    end

    RobberyMarkerSystem._enabled = t6:getValue()
    updateAllRobberyStatus()
    t6.onChanged:Connect(handleSetting)
    GameUtil.OnTeamChanged:Connect(updateAllRobberyStatus)
end

return RobberyMarkerSystem
