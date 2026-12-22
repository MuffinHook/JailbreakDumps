local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)
local RadioTheme = require(ReplicatedStorage.Radio.UI.RadioTheme)
local RadioHeader = require(ReplicatedStorage.Radio.UI.RadioHeader)
local TunerRuler = require(ReplicatedStorage.Radio.UI.TunerRuler)
local StationCarousel = require(ReplicatedStorage.Radio.UI.StationCarousel)
local ControlBar = require(ReplicatedStorage.Radio.UI.ControlBar)
local RadioPlaylist = require(ReplicatedStorage.Radio.UI.RadioPlaylist)
local createElement = Roact.createElement
local RadioApp = Roact.PureComponent:extend("RadioApp")

RadioApp.defaultProps = {
    scale = 1,
    selectedIndex = 1,
    position = UDim2.fromScale(0.5, 0.5),
    anchorPoint = Vector2.new(0.5, 0.5),
    stations = {},
    tracks = {}
}

local function maxScroll(p1)
    return (math.max(0, p1 - 3))
end

local function scrollFor(p2, p3)
    return (math.clamp(p2 - 2, 0, (math.max(0, p3 - 3))))
end

function RadioApp.init(self)
    self.maid = Maid.new()

    local selectedIndex = self.props.selectedIndex
    local numStations = #self.props.stations
    local scrollTarget = math.clamp(selectedIndex - 2, 0, (math.max(0, numStations - 3)))

    self.tunerTarget = 0
    self.scrollTarget = scrollTarget
    self.tuner, self.setTuner = Roact.createBinding(0)
    self.scroll, self.setScroll = Roact.createBinding(scrollTarget)
end

function RadioApp.didMount(self)
    self.maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
        local v1 = 1 - math.exp(-dt * 12)
        local value = self.tuner:getValue()

        if math.abs(self.tunerTarget - value) > 0.01 then
            self.setTuner(value + (self.tunerTarget - value) * v1)
        end

        local value2 = self.scroll:getValue()

        if math.abs(self.scrollTarget - value2) > 0.0005 then
            self.setScroll(value2 + (self.scrollTarget - value2) * v1)
        end
    end))
end

function RadioApp.didUpdate(self, prevProps)
    local props = self.props

    if prevProps.selectedIndex ~= props.selectedIndex then
        self.tunerTarget -= (props.selectedIndex - prevProps.selectedIndex) * 16
    end

    if prevProps.selectedIndex ~= props.selectedIndex or #prevProps.stations ~= #props.stations then
        local selectedIndex = props.selectedIndex
        local numStations = #props.stations

        self.scrollTarget = math.clamp(selectedIndex - 2, 0, (math.max(0, numStations - 3)))
    end
end

function RadioApp._scrollTo(self, scrollTarget, p8)
    self.scrollTarget = scrollTarget

    if p8 then
        self.setScroll(scrollTarget)
    end
end

function RadioApp._showTile(self, p10)
    local v2 = p10 - 1
    local scrollTarget = self.scrollTarget

    if v2 < scrollTarget then
        scrollTarget = v2
    elseif scrollTarget + 3 - 1 < v2 then
        scrollTarget = v2 - 2
    end

    self:_scrollTo((math.clamp(scrollTarget, 0, (math.max(0, #self.props.stations - 3)))))
end

function RadioApp.willUnmount(self)
    self.maid:DoCleaning()
end

function RadioApp.render(self)
    local props = self.props
    local CANVAS_SIZE = RadioTheme.CANVAS_SIZE
    local station = props.stations[props.selectedIndex]

    return createElement("Frame", {
        BorderSizePixel = 0,
        Active = true,
        SelectionGroup = true,
        BackgroundColor3 = RadioTheme.WINDOW,
        BackgroundTransparency = RadioTheme.WINDOW_TRANSPARENCY,
        AnchorPoint = props.anchorPoint,
        Position = props.position,
        Size = UDim2.fromOffset(CANVAS_SIZE.X, CANVAS_SIZE.Y),
        SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
        SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
        SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
        SelectionBehaviorRight = Enum.SelectionBehavior.Stop
    }, {
        Scale = createElement("UIScale", {
            Scale = props.scale
        }),
        Corner = createElement("UICorner", {
            CornerRadius = RadioTheme.WINDOW_CORNER
        }),
        Header = createElement(RadioHeader, {
            position = UDim2.fromOffset(5, 6),
            size = UDim2.fromOffset(754, 57),
            stationTitle = station and station.title or "",
            onClose = props.onClose
        }),
        Stations = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = RadioTheme.BLACK,
            BackgroundTransparency = RadioTheme.PANEL_TRANSPARENCY,
            Position = UDim2.fromOffset(5, 78),
            Size = UDim2.fromOffset(558, 191)
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = RadioTheme.PANEL_CORNER
            }),
            Ruler = createElement(TunerRuler, {
                width = 558,
                height = 33,
                position = UDim2.fromOffset(0, 0),
                offset = self.tuner
            }),
            Carousel = createElement(StationCarousel, {
                width = 558,
                height = 158,
                position = UDim2.fromOffset(0, 33),
                stations = props.stations,
                selectedIndex = props.selectedIndex,
                scroll = self.scroll,
                maxScroll = math.max(0, #props.stations - 3),
                getScrollTarget = function()
                    return self.scrollTarget
                end,
                onScroll = function(scrollTarget, p13)
                    self:_scrollTo(scrollTarget, p13)
                end,
                onTileFocused = function(p14)
                    self:_showTile(p14)
                end,
                onStationSelected = props.onStationSelected
            })
        }),
        Controls = createElement(ControlBar, {
            width = 558,
            height = 52,
            position = UDim2.fromOffset(5, 282),
            hasRadioPass = props.hasRadioPass,
            isPlaying = props.isPlaying,
            songIdText = props.songIdText,
            volume = props.volume,
            bass = props.bass,
            onPlayToggled = props.onPlayToggled,
            onSongIdChanged = props.onSongIdChanged,
            onSongIdSubmitted = props.onSongIdSubmitted,
            onUpgrade = props.onUpgrade,
            onVolumeChanged = props.onVolumeChanged,
            onBassChanged = props.onBassChanged
        }),
        Playlist = createElement(RadioPlaylist, {
            width = 190,
            height = 256,
            position = UDim2.fromOffset(569, 78),
            tracks = props.tracks,
            currentTrackIndex = props.currentTrackIndex,
            editable = props.editable,
            locked = props.playlistLocked,
            forceHoverIndex = props.forceHoverIndex,
            onTrackSelected = props.onTrackSelected,
            onTrackRemoved = props.onTrackRemoved,
            onAddSong = props.onAddSong
        })
    })
end

return RadioApp
