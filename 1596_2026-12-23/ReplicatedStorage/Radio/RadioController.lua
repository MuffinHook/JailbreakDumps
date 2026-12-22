local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Roact = require(ReplicatedStorage.Roact)
local Window = require(ReplicatedStorage.Module.Window.Window)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local RadioRules = require(ReplicatedStorage.Radio.RadioRules)
local RadioService = require(ReplicatedStorage.Radio.RadioService)
local RadioStations = require(ReplicatedStorage.Radio.RadioStations)
local RadioApp = require(ReplicatedStorage.Radio.UI.RadioApp)
local RadioTheme = require(ReplicatedStorage.Radio.UI.RadioTheme)
local createElement = Roact.createElement

local function scaleFor(p1)
    local CANVAS_SIZE = RadioTheme.CANVAS_SIZE

    return (math.min(1, p1.X * 0.6 / CANVAS_SIZE.X, p1.Y * 0.55 / CANVAS_SIZE.Y))
end

local function stationIndex(id)
    for key, value in RadioStations.LIST do
        if value.id == id then
            return key
        end
    end

    return 1
end

local RadioWindow = Roact.Component:extend("RadioWindow")

function RadioWindow.init(self)
    local CurrentCamera = workspace.CurrentCamera
    local createBinding = Roact.createBinding
    local ViewportSize = CurrentCamera and CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local CANVAS_SIZE = RadioTheme.CANVAS_SIZE

    self.scale, self.setScale = createBinding((math.min(
        1,
        ViewportSize.X * 0.6 / CANVAS_SIZE.X,
        ViewportSize.Y * 0.55 / CANVAS_SIZE.Y
    )))
    self.volume, self.setVolume = Roact.createBinding(RadioService.getVolume())
    self.bass, self.setBass = Roact.createBinding(RadioService.getBass())
    self.playingStationId = RadioService.getStationId()
    self:setState({
        songIdText = "",
        revision = 0,
        viewedId = RadioService.getStationId()
    })
end

function RadioWindow.didMount(self)
    self.changedConn = RadioService.Changed:Connect(function()
        local stationId = RadioService.getStationId()
        local t1 = {
            revision = self.state.revision + 1
        }

        if stationId ~= self.playingStationId then
            self.playingStationId = stationId
            t1.viewedId = stationId
        end

        self:setState(t1)
    end)
end

function RadioWindow.willUnmount(self)
    self.changedConn:Disconnect()
end

function RadioWindow._addSong(self, p6, p7)
    local num = tonumber(p6)

    task.spawn(function()
        if RadioService.addCustom(num, p7) then
            self:setState({
                songIdText = ""
            })
        end
    end)
end

function RadioWindow.render(self)
    local viewedId = self.state.viewedId
    local v1 = RadioStations.BY_ID[viewedId]
    local hasPass = RadioService.hasPass()
    local tracks = RadioService.getTracks(viewedId)
    local stationId = RadioService.getStationId()
    local isPlaying = RadioService.isPlaying()
    local stations = {}

    for key, value in RadioStations.LIST do
        stations[key] = {
            title = value.name,
            color = value.color,
            image = value.image,
            locked = not RadioRules.canUseStation(hasPass, value.id)
        }
    end

    local appPropsTracks = {}

    for key, track in tracks do
        local trackName = RadioService.getTrackName(track)

        if RadioService.isBadTrack(track) then
            trackName ..= " (unavailable)"
        end

        appPropsTracks[key] = {
            title = trackName,
            assetId = track
        }
    end

    local index = if stationId == viewedId and RadioService.getState() then table.find(tracks, RadioService.getTrack()) else nil
    local canUseStation = RadioRules.canUseStation(hasPass, viewedId)
    local editable = v1.custom == true and hasPass
    local screenGuiName = "ScreenGui"
    local props = {
        Name = "RadioGui",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 5,
        [Roact.Change.AbsoluteSize] = function(gui)
            local setScale = self.setScale
            local AbsoluteSize = gui.AbsoluteSize
            local CANVAS_SIZE = RadioTheme.CANVAS_SIZE

            setScale((math.min(1, AbsoluteSize.X * 0.6 / CANVAS_SIZE.X, AbsoluteSize.Y * 0.55 / CANVAS_SIZE.Y)))
        end
    }
    local children = {}
    local appProps = {
        scale = self.scale,
        stations = stations
    }
    local selectedIndex

    for v2, value in RadioStations.LIST do
        if value.id ~= viewedId then
            continue
        end

        selectedIndex = v2
        appProps.selectedIndex = selectedIndex
        appProps.tracks = appPropsTracks
        appProps.currentTrackIndex = index
        appProps.editable = editable
        appProps.playlistLocked = not canUseStation
        appProps.hasRadioPass = hasPass
        appProps.isPlaying = isPlaying
        appProps.songIdText = self.state.songIdText
        appProps.volume = self.volume
        appProps.bass = self.bass
        appProps.onClose = self.props.onClose
        appProps.onStationSelected = function(p9)
            local v3 = RadioStations.LIST[p9]

            if not RadioRules.canUseStation(hasPass, v3.id) then
                RadioService.promptPass()
            else
                self:setState({
                    viewedId = v3.id
                })
                RadioService.tune(v3.id)
            end
        end
        appProps.onPlayToggled = function()
            if isPlaying and stationId == viewedId then
                RadioService.pause()
            elseif RadioService.getState() and stationId == viewedId then
                RadioService.play()
            else
                RadioService.tune(viewedId)
            end
        end
        appProps.onSongIdChanged = function(str)
            local songIdText = str:gsub("%D", "")

            if songIdText ~= self.state.songIdText then
                self:setState({
                    songIdText = songIdText
                })
            end
        end
        appProps.onSongIdSubmitted = function(str)
            local v4 = str:gsub("%D", "")

            if v4 ~= "" then
                self:_addSong(v4, true)
            end
        end
        appProps.onUpgrade = function()
            RadioService.promptPass()
        end
        appProps.onVolumeChanged = function(p10)
            RadioService.setVolume(p10)
            self.setVolume(RadioService.getVolume())
        end
        appProps.onBassChanged = function(p11)
            RadioService.setBass(p11)
            self.setBass(RadioService.getBass())
        end
        appProps.onTrackSelected = function(p12)
            local track = tracks[p12]

            if track then
                RadioService.playTrack(viewedId, track)
            end
        end
        appProps.onTrackRemoved = function(p13)
            local track = tracks[p13]

            if track then
                task.spawn(RadioService.removeCustom, track)
            end
        end
        appProps.onAddSong = function()
            local songIdText = self.state.songIdText

            if songIdText ~= "" then
                self:_addSong(songIdText, false)
            elseif RadioService.getTrack() then
                self:_addSong(tostring(RadioService.getTrack()), false)
            end
        end
        children.App = createElement(RadioApp, appProps)

        return createElement(screenGuiName, props, children)
    end

    appProps.selectedIndex = 1
    appProps.tracks = appPropsTracks
    appProps.currentTrackIndex = index
    appProps.editable = editable
    appProps.playlistLocked = not canUseStation
    appProps.hasRadioPass = hasPass
    appProps.isPlaying = isPlaying
    appProps.songIdText = self.state.songIdText
    appProps.volume = self.volume
    appProps.bass = self.bass
    appProps.onClose = self.props.onClose
    appProps.onStationSelected = function(p9)
        local v3 = RadioStations.LIST[p9]

        if not RadioRules.canUseStation(hasPass, v3.id) then
            RadioService.promptPass()
        else
            self:setState({
                viewedId = v3.id
            })
            RadioService.tune(v3.id)
        end
    end
    appProps.onPlayToggled = function()
        if isPlaying and stationId == viewedId then
            RadioService.pause()
        elseif RadioService.getState() and stationId == viewedId then
            RadioService.play()
        else
            RadioService.tune(viewedId)
        end
    end
    appProps.onSongIdChanged = function(str)
        local songIdText = str:gsub("%D", "")

        if songIdText ~= self.state.songIdText then
            self:setState({
                songIdText = songIdText
            })
        end
    end
    appProps.onSongIdSubmitted = function(str)
        local v4 = str:gsub("%D", "")

        if v4 ~= "" then
            self:_addSong(v4, true)
        end
    end
    appProps.onUpgrade = function()
        RadioService.promptPass()
    end
    appProps.onVolumeChanged = function(p10)
        RadioService.setVolume(p10)
        self.setVolume(RadioService.getVolume())
    end
    appProps.onBassChanged = function(p11)
        RadioService.setBass(p11)
        self.setBass(RadioService.getBass())
    end
    appProps.onTrackSelected = function(p12)
        local track = tracks[p12]

        if track then
            RadioService.playTrack(viewedId, track)
        end
    end
    appProps.onTrackRemoved = function(p13)
        local track = tracks[p13]

        if track then
            task.spawn(RadioService.removeCustom, track)
        end
    end
    appProps.onAddSong = function()
        local songIdText = self.state.songIdText

        if songIdText ~= "" then
            self:_addSong(songIdText, false)
        elseif RadioService.getTrack() then
            self:_addSong(tostring(RadioService.getTrack()), false)
        end
    end
    children.App = createElement(RadioApp, appProps)

    return createElement(screenGuiName, props, children)
end

local RadioController = {}
local window, RadioGui, v5
local maid = Maid.new()

local function getGui()
    return Players.LocalPlayer.PlayerGui:FindFirstChild("RadioGui")
end

local function isInRadio(radio)
    local RadioGui = Players.LocalPlayer.PlayerGui:FindFirstChild("RadioGui")

    return radio ~= nil and RadioGui ~= nil and radio:IsDescendantOf(RadioGui)
end

local function selectStation()
    local RadioGui = Players.LocalPlayer.PlayerGui:FindFirstChild("RadioGui")
    local gui = RadioGui and RadioGui:FindFirstChild("Carousel", true)

    if not gui then
        return
    end

    local stationId = RadioService.getStationId()
    local v6

    for v7, value in RadioStations.LIST do
        if value.id == stationId then
            v6 = v7

            if gui.AbsoluteSize.X <= 0 then
                GuiService.SelectedObject = gui:FindFirstChild("Station" .. v6)

                return
            end

            local X = gui.AbsolutePosition.X
            local v8 = X + gui.AbsoluteSize.X
            local selectedObject
            local n1 = (1/0)

            for _, child in gui:GetChildren() do
                local num = tonumber(child.Name:match("^Station(%d+)$"))
                local v9 = child:IsA("GuiObject") and child.AbsolutePosition.X

                if num and v9 and v9 < v8 and X < v9 + child.AbsoluteSize.X then
                    local v10 = math.abs(num - v6)

                    if v10 < n1 then
                        selectedObject = child
                        n1 = v10
                    end
                end
            end

            if selectedObject then
                GuiService.SelectedObject = selectedObject
            end

            return
        end
    end

    v6 = 1

    if gui.AbsoluteSize.X <= 0 then
        GuiService.SelectedObject = gui:FindFirstChild("Station" .. v6)

        return
    end

    AbsolutePosition = gui.AbsolutePosition
    X = AbsolutePosition.X
    AbsoluteSize = gui.AbsoluteSize
    X2 = AbsoluteSize.X
    v8 = X + X2
    selectedObject = nil
    n1 = (1/0)

    for _, child in gui:GetChildren() do
        local num = tonumber(child.Name:match("^Station(%d+)$"))
        local v9 = child:IsA("GuiObject") and child.AbsolutePosition.X

        if num and v9 and v9 < v8 and X < v9 + child.AbsoluteSize.X then
            local v10 = math.abs(num - v6)

            if v10 < n1 then
                selectedObject = child
                n1 = v10
            end
        end
    end

    if selectedObject then
        GuiService.SelectedObject = selectedObject
    end
end

local function bindController()
    local lastTime

    maid:GiveTask(UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.ButtonSelect then
            local SelectedObject = GuiService.SelectedObject
            local RadioGui2 = Players.LocalPlayer.PlayerGui:FindFirstChild("RadioGui")

            if SelectedObject ~= nil and RadioGui2 ~= nil and SelectedObject:IsDescendantOf(RadioGui2) then
                return
            end

            local startTime = os.clock()

            lastTime = startTime
            task.delay(0.3, function()
                if lastTime == startTime then
                    lastTime = nil

                    if RadioGui then
                        selectStation()
                    end
                end
            end)
        end
    end))
    maid:GiveTask(GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
        if lastTime and GuiService.SelectedObject and os.clock() - lastTime < 0.3 then
            lastTime = nil
            selectStation()
        end
    end))
    ContextActionService:BindActionAtPriority("RadioCloseWithB", function(_, userInputState)
        local SelectedObject = GuiService.SelectedObject
        local RadioGui = Players.LocalPlayer.PlayerGui:FindFirstChild("RadioGui")

        if SelectedObject == nil or RadioGui == nil or not SelectedObject:IsDescendantOf(RadioGui) then
            return Enum.ContextActionResult.Pass
        end

        if userInputState == Enum.UserInputState.Begin then
            task.defer(RadioController.close)
        end

        return Enum.ContextActionResult.Sink
    end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.ButtonB)
    maid:GiveTask(function()
        ContextActionService:UnbindAction("RadioCloseWithB")
    end)

    if RadioService.getVehicleRole() ~= "driver" and InputUtils.isGamepad() then
        selectStation()
    end
end

local function open()
    RadioGui = Roact.mount(
        createElement(RadioWindow, {
            onClose = function()
                RadioController.close()
            end
        }),
        Players.LocalPlayer:WaitForChild("PlayerGui"),
        "RadioGui"
    )
    v5 = ActionButtonService.pushHide()
    bindController()
end

local function close()
    maid:DoCleaning()

    local SelectedObject = GuiService.SelectedObject
    local RadioGui2 = Players.LocalPlayer.PlayerGui:FindFirstChild("RadioGui")

    if SelectedObject ~= nil and RadioGui2 ~= nil and SelectedObject:IsDescendantOf(RadioGui2) then
        GuiService.SelectedObject = nil
    end

    if RadioGui then
        Roact.unmount(RadioGui)
        RadioGui = nil
    end

    if v5 then
        v5()
        v5 = nil
    end
end

function RadioController.init()
    window = Window.new()
    window:GetOnOpenedSignal():Connect(open)
    window:GetOnClosedSignal():Connect(close)
    GameUtil.getCenterWindowGroup():Add(window)
end

function RadioController.open()
    if window and not window:IsOpen() then
        window:Open()
    end
end

function RadioController.close()
    if window and window:IsOpen() then
        window:Close()
    end
end

function RadioController.isOpen()
    return window ~= nil and window:IsOpen()
end

function RadioController.getOnClosedSignal()
    return window:GetOnClosedSignal()
end

function RadioController.toggle()
    if RadioController.isOpen() then
        RadioController.close()
    else
        RadioController.open()
    end
end

return RadioController
