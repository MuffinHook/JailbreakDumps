local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local RadioConsts = require(ReplicatedStorage.Radio.RadioConsts)
local RadioHosts = require(ReplicatedStorage.Radio.RadioHosts)
local RadioStations = require(ReplicatedStorage.Radio.RadioStations)
local RadioUtils = require(ReplicatedStorage.Radio.RadioUtils)
local isFiniteNumber = RadioUtils.isFiniteNumber
local isValidAssetId = RadioUtils.isValidAssetId
local t1 = {}
local seen = {}
local t2 = {}
local t3 = {}
local t4 = {}
local RadioStation = {}

RadioStation.__index = RadioStation

local function lineLength(p1)
    return p1.region.Max - p1.region.Min
end

local function sameEntry(p2, p3)
    return p2 ~= nil and p3 ~= nil and p2.track == p3.track and p2.startedAt == p3.startedAt
end

local function playingEntry(p4, p5)
    if not p4 then
        return nil
    end

    local next = p4.next

    if next and next.startedAt <= p5 then
        return next
    end

    return p4.current
end

function RadioStation.pickTrack(list, p6, p7, seen2, random)
    p7 = p7 or t1
    seen2 = seen2 or seen
    random = random or Random.new()

    local t5 = {}

    for _, value in list do
        if not seen2[value] and value ~= p6 then
            table.insert(t5, value)
        end
    end

    if #t5 == 0 then
        return if p6 and not seen2[p6] and table.find(list, p6) then p6 else nil
    end

    local n1 = (1/0)

    for _, value in t5 do
        n1 = math.min(n1, p7[value] or 0)
    end

    local value_3s = {}

    for _, value in t5 do
        if (p7[value] or 0) == n1 then
            table.insert(value_3s, value)
        end
    end

    return value_3s[random:NextInteger(1, #value_3s)]
end

function RadioStation.pickHostLine(self, list, isConditionMet, random)
    random = random or Random.new()

    local keys = {}

    for key, line in self.lines do
        if line.when == nil or isConditionMet and isConditionMet(line.when) then
            table.insert(keys, key)
        end
    end

    if #keys == 0 then
        return nil
    end

    local seen = {}
    local v1 = math.floor(#keys / 2)
    local v2 = math.max(1, #list - v1 + 1)

    for i = #list, v2, -1 do
        seen[list[i]] = true
    end

    local t6 = {}

    for _, key in keys do
        if not seen[key] then
            table.insert(t6, key)
        end
    end

    if #t6 == 0 then
        t6 = keys
    end

    local v3 = t6[random:NextInteger(1, #t6)]

    table.insert(list, v3)

    while #list > #self.lines do
        table.remove(list, 1)
    end

    return v3
end

function RadioStation.sanitizeState(self, state)
    if typeof(self) ~= "table" or not isFiniteNumber(state) then
        return nil
    end

    local station = self.station

    if typeof(station) ~= "string" or #station > 32 then
        return nil
    end

    local v4 = RadioStations.BY_ID[station]

    if not v4 then
        return nil
    end

    local host = v4.host and RadioHosts.get(v4.host)

    local function entry(p10, p11)
        if p10 == nil then
            return nil, true
        end

        if typeof(p10) ~= "table"
            or not isValidAssetId(p10.track)
            or not isFiniteNumber(p10.startedAt)
            or p10.startedAt > state + RadioConsts.MAX_SCHEDULE_AHEAD then
            return nil, false
        end

        local t7 = {
            track = p10.track,
            startedAt = p10.startedAt,
            fade = if isFiniteNumber(p10.fade) then math.clamp(p10.fade, 0, RadioConsts.CROSSFADE) else RadioConsts.CROSSFADE
        }

        if p11 and p10.hostLine ~= nil then
            local hostLine = p10.hostLine

            if host
                and typeof(hostLine) == "number"
                and hostLine == math.floor(hostLine)
                and RadioHosts.getLine(host, hostLine)
                and isFiniteNumber(p10.hostAt) then
                if math.abs(p10.hostAt - p10.startedAt) > RadioConsts.MAX_SCHEDULE_AHEAD then
                    return nil, false
                end

                t7.hostLine = hostLine
                t7.hostAt = p10.hostAt
            else
                return nil, false
            end
        end

        if t7.startedAt < state - RadioConsts.MAX_TRACK_SECONDS then
            return nil, true
        end

        return t7, true
    end

    local current, v5 = entry(self.current, false)
    local next, v6 = entry(self.next, true)

    return if v5 and v6 and (self.upcoming == nil or isValidAssetId(self.upcoming)) then {
        station = v4.id,
        current = current,
        next = next,
        upcoming = self.upcoming,
        paused = self.paused == true or nil
    } else nil
end

function RadioStation.new(rig, p12)
    p12 = p12 or {}

    local self = setmetatable({}, RadioStation)

    self._maid = Maid.new()
    self._rig = rig
    self._driver = p12.role == "driver"
    self._isConditionMet = p12.isConditionMet or function()
        return false
    end
    self._random = Random.new()
    self._state = nil
    self._applied = {}
    self._customTracks = {}
    self._pausedPosition = nil
    self._pauseFade = nil
    self._lastPlayingTrack = nil
    self._forcedHostLine = nil
    self._lastHostAt = nil
    self.StateChanged = Signal.new()
    self.Changed = Signal.new()
    self._maid:GiveTask(rig.TrackFailed:Connect(function(upcoming)
        self:_onTrackFailed(upcoming)
    end))
    self._maid:GiveTask(rig.TrackLoaded:Connect(function(upcoming, p13)
        self:_onTrackLoaded(upcoming, p13)
    end))
    self._maid:GiveTask(rig.TrackEnded:Connect(function(track)
        self:_onTrackEnded(track)
    end))
    self._maid:GiveTask(RunService.Heartbeat:Connect(function()
        self:_tick()
    end))

    return self
end

function RadioStation:tune(station, p15)
    assert(self._driver, "only a driver station can tune")
    p15 = p15 or {}

    local v7 = RadioStations.BY_ID[station]

    if not v7 then
        return false
    end

    local list = self:_tracks(v7)
    local _state = self._state
    local v8 = _state

    if v8 then
        local v9 = self:_now()

        if not _state then
            v8 = nil
        else
            local next = _state.next

            v8 = if next and next.startedAt <= v9 then next else _state.current
        end
    end

    local track = p15.track

    if not track or not table.find(list, track) or seen[track] then
        track = RadioStation.pickTrack(list, v8 and v8.track, t1, seen, self._random)
    end

    if not track then
        return false
    end

    local startedAt = self:_now()
    local host = v7.host and RadioHosts.get(v7.host)
    local next

    if host and p15.intro ~= false and not t2[v7.id] then
        t2[v7.id] = true

        local v10 = startedAt + RadioConsts.INTRO_LEAD

        self._lastHostAt = v10

        local t8 = {
            hostLine = 0,
            track = track,
            hostAt = v10
        }
        local intro = host.intro

        t8.startedAt = v10 + (intro.region.Max - intro.region.Min) - RadioConsts.HOST_OVERLAP
        t8.fade = RadioConsts.HOST_OVERLAP
        next = t8
    else
        next = {
            track = track,
            startedAt = startedAt,
            fade = RadioConsts.MANUAL_FADE
        }
    end

    t1[track] = (t1[track] or 0) + 1
    self._pausedPosition = nil
    self:_setState({
        station = v7.id,
        current = if _state and not _state.paused then v8 else nil,
        next = next,
        upcoming = RadioStation.pickTrack(list, track, t1, seen, self._random)
    })

    return true
end

function RadioStation:playTrack(track)
    assert(self._driver, "only a driver station can pick songs")

    local _state = self._state

    if not _state then
        return false
    end

    local list = self:_tracks(RadioStations.BY_ID[_state.station])

    if not table.find(list, track) then
        return false
    end

    local startedAt = self:_now()

    t1[track] = (t1[track] or 0) + 1
    self._pausedPosition = nil

    local state = {
        station = _state.station
    }
    local current

    if _state.paused or not _state then
        current = nil
    else
        local next = _state.next

        current = if next and next.startedAt <= startedAt then next else _state.current
    end

    state.current = current
    state.next = {
        track = track,
        startedAt = startedAt,
        fade = RadioConsts.MANUAL_FADE
    }
    state.upcoming = RadioStation.pickTrack(list, track, t1, seen, self._random)
    self:_setState(state)

    return true
end

function RadioStation:skip()
    local _state = self._state

    if not _state then
        return false
    end

    local v11 = self:_now()
    local current

    if not _state then
        current = nil
    else
        local next = _state.next

        current = if next and next.startedAt <= v11 then next else _state.current
    end

    local list = self:_tracks(RadioStations.BY_ID[_state.station])
    local upcoming = _state.upcoming

    if not upcoming or seen[upcoming] or not table.find(list, upcoming) or current and upcoming == current.track then
        upcoming = RadioStation.pickTrack(list, current and current.track, t1, seen, self._random)
    end

    if upcoming == nil or current and upcoming == current.track then
        return false
    end

    return self:playTrack(upcoming)
end

function RadioStation:pause(pauseFade: number?)
    assert(self._driver, "only a driver station can pause")

    local _state = self._state

    if not _state or _state.paused then
        return
    end

    local v12 = self:_now()
    local current

    if not _state then
        current = nil
    else
        local next = _state.next

        current = if next and next.startedAt <= v12 then next else _state.current
    end

    self._pausedPosition = self._rig:getPosition() or 0
    self._pauseFade = pauseFade
    self:_setState({
        paused = true,
        station = _state.station,
        current = current,
        upcoming = _state.upcoming
    })
    self._pauseFade = nil
end

function RadioStation:resume()
    assert(self._driver, "only a driver station can resume")

    local _state = self._state

    if not _state or not _state.paused then
        return
    end

    local current = _state.current

    if not current then
        self:tune(_state.station)
    else
        local _pausedPosition = self._pausedPosition or 0

        self._pausedPosition = nil
        self:_setState({
            station = _state.station,
            current = {
                track = current.track,
                startedAt = self:_now() - _pausedPosition,
                fade = RadioConsts.PAUSE_FADE
            },
            upcoming = _state.upcoming
        })
    end
end

function RadioStation:stop()
    assert(self._driver, "only a driver station can stop")
    self._pausedPosition = nil
    self:_setState(nil)
end

function RadioStation:setCustomTracks(p22)
    local customTracks = {}

    for _, value in p22 do
        if isValidAssetId(value) and not table.find(customTracks, value) then
            table.insert(customTracks, value)
        end
    end

    self._customTracks = customTracks

    local _state = self._state

    if _state
        and _state.upcoming
        and _state.station == RadioStations.CUSTOM_ID
        and not table.find(customTracks, _state.upcoming) then
        self:_setState(table.clone(_state), "upcoming")
    end
end

function RadioStation:apply(p24)
    local v13 = self:_now()
    local state = RadioStation.sanitizeState(p24, v13)

    if self._driver and p24 ~= nil and state == nil then
        warn("[Radio] the driver's own state failed sanitizeState; this is a bug")
    end

    if not self._driver then
        self._state = state
    end

    local _rig = self._rig
    local _applied = self._applied

    if state then
        local v14 = RadioStations.BY_ID[state.station]
        local host = v14.host and RadioHosts.get(v14.host)

        if host then
            _rig:preloadHost(host.asset)
        end

        if state.paused then
            if not _applied.paused then
                _rig:pause(self._pauseFade)
            end

            self._applied = {
                any = true,
                paused = true
            }
        else
            local current = state.current
            local next = state.next
            local v15 = next ~= nil and next.startedAt + next.fade <= v13

            if current and not v15 then
                local current2 = _applied.current

                if current == nil
                    or current2 == nil
                    or current.track ~= current2.track
                    or current.startedAt ~= current2.startedAt then
                    local next = _applied.next

                    if current == nil
                        or next == nil
                        or current.track ~= next.track
                        or current.startedAt ~= next.startedAt then
                        self:_playEntry(current, v13)
                    end
                end
            end

            if next then
                local next2 = _applied.next

                if next == nil or next2 == nil or next.track ~= next2.track or next.startedAt ~= next2.startedAt then
                    local current = _applied.current

                    if next == nil
                        or current == nil
                        or next.track ~= current.track
                        or next.startedAt ~= current.startedAt then
                        if next.hostLine and host then
                            local line = RadioHosts.getLine(host, next.hostLine)

                            if v13 < next.hostAt + (line.region.Max - line.region.Min) then
                                local v16 = next.hostLine == 0

                                _rig:playHostLine(host.asset, line.region, next.hostAt, v14.hostVolume, v16)
                            end
                        elseif next.fade < RadioConsts.JOIN_FADE then
                            _rig:stopHostLine((math.max(v13, next.startedAt)))
                        end

                        self:_playEntry(next, v13)
                    end
                end
            end

            if state.upcoming then
                _rig:preload(state.upcoming)
            end

            self._applied = {
                any = true,
                current = current,
                next = next
            }
        end
    else
        if _applied.any then
            _rig:stop()
        end

        self._applied = {}
    end

    self:_changed()
end

function RadioStation:seek(pausedPosition)
    assert(self._driver, "only a driver station can seek")

    local _state = self._state

    if not _state or not isFiniteNumber(pausedPosition) then
        return false
    end

    pausedPosition = math.max(pausedPosition, 0)

    if _state.paused then
        if not _state.current then
            return false
        end

        self._pausedPosition = pausedPosition
        self:_changed()

        return true
    end

    local v17 = self:_now()
    local current

    if not _state then
        current = nil
    else
        local next = _state.next

        current = if next and next.startedAt <= v17 then next else _state.current
    end

    if not current then
        return false
    end

    self:_setState({
        station = _state.station,
        current = {
            track = current.track,
            startedAt = v17 - pausedPosition,
            fade = RadioConsts.JOIN_FADE
        },
        upcoming = _state.upcoming
    })

    return true
end

function RadioStation:forceHostLine(forcedHostLine)
    self._forcedHostLine = forcedHostLine
end

function RadioStation:getForcedHostLine()
    return self._forcedHostLine
end

function RadioStation:switchNow()
    assert(self._driver, "only a driver station can switch")

    local _state = self._state
    local v18 = self:_now()

    if _state then
        if not _state.paused then
            local current

            do
                local next = _state.next

                current = if next and next.startedAt <= v18 then next else _state.current
            end

            if not current then
                return false, "off"
            end

            if _state.next and v18 < _state.next.startedAt then
                return false, "scheduled"
            end

            self:_advance(v18, true)

            return true
        end

        return false, "off"
    end

    return false, "off"
end

function RadioStation:getPosition()
    local _state = self._state

    if not _state then
        return nil
    end

    if _state.paused then
        return if _state.current then self._pausedPosition or 0 else nil
    end

    local v19 = self:_now()
    local current

    if not _state then
        current = nil
    else
        local next = _state.next

        current = if next and next.startedAt <= v19 then next else _state.current
    end

    if not current then
        return nil
    end

    if self._rig:getTrack() == current.track then
        return self._rig:getPosition()
    end

    return math.max(0, v19 - current.startedAt)
end

function RadioStation:getRig()
    return self._rig
end

function RadioStation.getSessionInfo()
    return {
        playCounts = t1,
        badTracks = seen,
        introPlayed = t2,
        recentLines = t3,
        trackLengths = t4
    }
end

function RadioStation.resetSession(p31)
    if p31 == "bad" or p31 == "all" then
        table.clear(seen)
    end

    if p31 == "intro" or p31 == "all" then
        table.clear(t2)
    end

    if p31 == "counts" or p31 == "all" then
        table.clear(t1)
        table.clear(t3)
    end
end

function RadioStation:getState()
    return self._state
end

function RadioStation:getStationId()
    return self._state and self._state.station
end

function RadioStation:getTrack()
    local _state = self._state
    local v20 = self:_now()
    local current

    if not _state then
        current = nil
    else
        local next = _state.next

        current = if next and next.startedAt <= v20 then next else _state.current
    end

    return current and current.track
end

function RadioStation:isPlaying()
    return self._state ~= nil and not self._state.paused
end

function RadioStation.isBadTrack(_, p37)
    return seen[p37] == true
end

function RadioStation:Destroy()
    self._maid:DoCleaning()
    self.StateChanged:DisconnectAll()
    self.Changed:DisconnectAll()
end

function RadioStation:_now()
    return self._rig:now()
end

function RadioStation:_tracks(p41)
    if p41.custom then
        return self._customTracks
    end

    return p41.trackIds
end

function RadioStation:_playEntry(p43, p44)
    local fade = p43.fade

    if p43.startedAt + fade + RadioConsts.JOIN_GRACE < p44 then
        fade = RadioConsts.JOIN_FADE
    end

    self._rig:playTrack(p43.track, p43.startedAt, fade)
end

function RadioStation:_setState(state, p46)
    if state and p46 == "upcoming" then
        local list = self:_tracks(RadioStations.BY_ID[state.station])
        local v21 = self:_now()
        local current

        if not state then
            current = nil
        else
            local next = state.next

            current = if next and next.startedAt <= v21 then next else state.current
        end

        state.upcoming = RadioStation.pickTrack(list, current and current.track, t1, seen, self._random)
    end

    self._state = state
    self:apply(state)
    self.StateChanged:Fire(state)
end

function RadioStation:_changed()
    local _state = self._state
    local v22 = self:_now()
    local current

    if not _state then
        current = nil
    else
        local next = _state.next

        current = if next and next.startedAt <= v22 then next else _state.current
    end

    self._lastPlayingTrack = current and current.track
    self.Changed:Fire()
end

function RadioStation:_advance(p49, p50)
    local _state = self._state
    local v23 = RadioStations.BY_ID[_state.station]
    local list = self:_tracks(v23)
    local v24 = self:_now()
    local current

    if not _state then
        current = nil
    else
        local next = _state.next

        current = if next and next.startedAt <= v24 then next else _state.current
    end

    local upcoming = _state.upcoming

    if not upcoming or seen[upcoming] or not table.find(list, upcoming) or current and upcoming == current.track then
        upcoming = RadioStation.pickTrack(list, current and current.track, t1, seen, self._random)
    end

    if not upcoming then
        self:stop()

        return
    end

    local t9
    local host = v23.host and RadioHosts.get(v23.host)

    if p50 and host then
        local _forcedHostLine = self._forcedHostLine

        self._forcedHostLine = nil

        local v25 = self._lastHostAt ~= nil and p49 - self._lastHostAt < RadioConsts.HOST_LINE_SPACING

        if _forcedHostLine == nil or RadioHosts.getLine(host, _forcedHostLine) == nil then
            t3[v23.host] = t3[v23.host] or {}
            _forcedHostLine = if v25 then nil else RadioStation.pickHostLine(host, t3[v23.host], self._isConditionMet, self._random)
        end

        if _forcedHostLine then
            self._lastHostAt = p49

            local t10 = {
                track = upcoming,
                hostLine = _forcedHostLine,
                hostAt = p49
            }
            local line = RadioHosts.getLine(host, _forcedHostLine)

            t10.startedAt = p49 + (line.region.Max - line.region.Min) - RadioConsts.HOST_OVERLAP
            t10.fade = RadioConsts.HOST_OVERLAP
            t9 = t10
        end
    end

    local next = t9

    if not next then
        next = {}
        next.track = upcoming
        next.startedAt = p49
        next.fade = if p50 then RadioConsts.CROSSFADE else RadioConsts.MANUAL_FADE
    end

    t1[upcoming] = (t1[upcoming] or 0) + 1
    self:_setState({
        station = _state.station,
        current = current,
        next = next,
        upcoming = RadioStation.pickTrack(list, upcoming, t1, seen, self._random)
    })
end

function RadioStation:_tick()
    local _state = self._state

    if not _state then
        return
    end

    local v26 = self:_now()
    local current

    if not _state then
        current = nil
    else
        local next = _state.next

        current = if next and next.startedAt <= v26 then next else _state.current
    end

    if (current and current.track) ~= self._lastPlayingTrack then
        self:_changed()
    end

    if not self._driver or _state.paused or not current then
        return
    end

    local next = _state.next

    if next and v26 < next.startedAt then
        return
    end

    local _rig = self._rig

    if _rig:getTrack() ~= current.track then
        return
    end

    local timeLength = _rig:getTimeLength()

    if not timeLength then
        return
    end

    if timeLength < RadioConsts.MIN_TRACK_SECONDS then
        seen[current.track] = true
        self:_advance(v26, false)
    else
        local v27 = current.startedAt + timeLength - RadioConsts.CROSSFADE

        if v27 - RadioConsts.SCHEDULE_AHEAD <= v26 then
            self:_advance(math.max(v27, v26), true)
        end
    end
end

function RadioStation:_onTrackLoaded(upcoming, p53)
    t4[upcoming] = p53

    if p53 < RadioConsts.MIN_TRACK_SECONDS then
        seen[upcoming] = true

        local _state = self._state

        if self._driver and _state and _state.upcoming == upcoming then
            self:_setState(table.clone(_state), "upcoming")
        end
    end
end

function RadioStation:_onTrackFailed(upcoming)
    seen[upcoming] = true

    local _state = self._state

    if not self._driver or not _state or _state.paused then
        return
    end

    local v28 = self:_now()

    if _state.next and _state.next.track == upcoming then
        local state = table.clone(_state)

        state.next = nil
        self._state = state
        self:_advance(v28, false)
    elseif not _state.next and _state.current and _state.current.track == upcoming then
        self._state = {
            station = _state.station,
            upcoming = _state.upcoming
        }
        self:_advance(v28, false)
    elseif _state.upcoming == upcoming then
        self:_setState(table.clone(_state), "upcoming")
    end
end

function RadioStation:_onTrackEnded(track)
    local _state = self._state

    if not self._driver or not _state or _state.paused then
        return
    end

    local v29 = self:_now()
    local current

    if not _state then
        current = nil
    else
        local next = _state.next

        current = if next and next.startedAt <= v29 then next else _state.current
    end

    local next = _state.next

    if current and current.track == track and not (next and v29 < next.startedAt) then
        self:_advance(v29, false)
    end
end

return RadioStation
