local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RadioApp = require(ReplicatedStorage.Radio.UI.RadioApp)
local createElement = Roact.createElement

local function mockStations()
    return {
        {
            title = "Drive Station",
            tracks = {
                {
                    title = "First Snowfall"
                },
                {
                    title = "New Worlds"
                },
                {
                    title = "World Ender"
                },
                {
                    title = "Lurking"
                }
            }
        },
        {
            title = "Lawn Reality",
            tracks = {
                {
                    title = "Sunny Lawn"
                },
                {
                    title = "Sprinklers"
                },
                {
                    title = "Mowing Day"
                }
            }
        },
        {
            title = "Heist Radio",
            requiresPass = true,
            tracks = {
                {
                    title = "Tech War"
                },
                {
                    title = "The Robbery"
                },
                {
                    title = "Getaway"
                }
            }
        },
        {
            title = "Custom",
            requiresPass = true,
            isCustom = true,
            tracks = {
                {
                    title = "First Snowfall"
                },
                {
                    title = "New Worlds"
                },
                {
                    title = "World Ender"
                },
                {
                    title = "Lurking"
                }
            }
        }
    }
end

local RadioStoryHarness = Roact.Component:extend("RadioStoryHarness")

RadioStoryHarness.defaultProps = {
    hasRadioPass = true,
    selectedIndex = 1,
    currentTrackIndex = 3
}

function RadioStoryHarness.init(self)
    self.volume, self.setVolume = Roact.createBinding(0.68)
    self.bass, self.setBass = Roact.createBinding(0.75)
    self:setState({
        open = true,
        isPlaying = false,
        songIdText = "42887018234299",
        hasRadioPass = self.props.hasRadioPass,
        stations = mockStations(),
        selectedIndex = self.props.selectedIndex,
        currentTrackIndex = self.props.currentTrackIndex
    })
end

function RadioStoryHarness._log(_, ...)
    print("[RadioStory]", ...)
end

function RadioStoryHarness.render(self)
    local state = self.state

    if not state.open then
        return createElement("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(160, 44),
            Text = "Reopen radio",
            TextSize = 22,
            [Roact.Event.Activated] = function()
                self:setState({
                    open = true
                })
            end
        })
    end

    local station = state.stations[state.selectedIndex]
    local editable = station.isCustom == true and state.hasRadioPass
    local stations = {}

    for key, station2 in state.stations do
        stations[key] = {
            title = station2.title,
            color = station2.color,
            locked = station2.requiresPass and not state.hasRadioPass
        }
    end

    return createElement(RadioApp, {
        scale = self.props.scale,
        stations = stations,
        selectedIndex = state.selectedIndex,
        tracks = station.tracks,
        currentTrackIndex = state.currentTrackIndex,
        editable = editable,
        playlistLocked = not editable,
        hasRadioPass = state.hasRadioPass,
        isPlaying = state.isPlaying,
        songIdText = state.songIdText,
        volume = self.volume,
        bass = self.bass,
        forceHoverIndex = self.props.forceHoverIndex,
        onClose = function()
            self:_log("close")
            self:setState({
                open = false
            })
        end,
        onStationSelected = function(selectedIndex)
            local station = state.stations[selectedIndex]

            if station.requiresPass and not state.hasRadioPass then
                self:_log("station locked, would prompt pass:", station.title)
            else
                self:_log("station", selectedIndex, station.title)
                self:setState({
                    selectedIndex = selectedIndex,
                    currentTrackIndex = if #station.tracks > 0 then 1 else Roact.None,
                    isPlaying = #station.tracks > 0
                })
            end
        end,
        onPlayToggled = function()
            self:_log("play toggled ->", not state.isPlaying)
            self:setState({
                isPlaying = not state.isPlaying
            })
        end,
        onSongIdChanged = function(songIdText)
            if songIdText ~= state.songIdText then
                self:setState({
                    songIdText = songIdText
                })
            end
        end,
        onSongIdSubmitted = function(p5)
            self:_log("play song id", p5)

            if p5 ~= "" then
                self:setState({
                    isPlaying = true
                })
            end
        end,
        onUpgrade = function()
            self:_log("upgrade pressed, simulating pass purchase")
            self:setState({
                hasRadioPass = true
            })
        end,
        onVolumeChanged = function(p6)
            self.setVolume(p6)
        end,
        onBassChanged = function(p7)
            self.setBass(p7)
        end,
        onTrackSelected = function(currentTrackIndex)
            self:_log("track", currentTrackIndex, station.tracks[currentTrackIndex].title)
            self:setState({
                isPlaying = true,
                currentTrackIndex = currentTrackIndex
            })
        end,
        onTrackRemoved = function(p8)
            self:_log("remove track", p8, station.tracks[p8].title)

            local tracks = table.clone(station.tracks)

            table.remove(tracks, p8)
            station.tracks = tracks

            local currentTrackIndex = state.currentTrackIndex

            if currentTrackIndex then
                if currentTrackIndex == p8 then
                    currentTrackIndex = nil
                elseif p8 < currentTrackIndex then
                    currentTrackIndex -= 1
                end
            end

            self:setState({
                stations = table.clone(state.stations),
                currentTrackIndex = currentTrackIndex or Roact.None
            })
        end,
        onAddSong = function()
            if state.songIdText == "" then
                self:_log("add song: song id box is empty")

                return
            end

            self:_log("add song", state.songIdText)

            local tracks = table.clone(station.tracks)

            table.insert(tracks, {
                title = state.songIdText
            })
            station.tracks = tracks
            self:setState({
                stations = table.clone(state.stations)
            })
        end
    })
end

return RadioStoryHarness
