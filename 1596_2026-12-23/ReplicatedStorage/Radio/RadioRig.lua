local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local RadioConsts = require(ReplicatedStorage.Radio.RadioConsts)
local RadioUtils = require(ReplicatedStorage.Radio.RadioUtils)

local function shape(p1, p2, p3)
    if p1 <= p2 then
        return p1 + (p2 - p1) * math.sin(p3 * 1.5707963267948966)
    end

    return p2 + (p1 - p2) * math.cos(p3 * 1.5707963267948966)
end

local function envelopeAt(envelope, p4)
    local v1 = #envelope

    if p4 <= envelope[1].t then
        return envelope[1].v
    end

    for i = 2, v1 do
        local v2 = envelope[i]

        if p4 < v2.t then
            local v3 = envelope[i - 1]
            local v = v3.v
            local v2 = v2.v
            local v4 = (p4 - v3.t) / (v2.t - v3.t)

            if v <= v2 then
                return v + (v2 - v) * math.sin(v4 * 1.5707963267948966)
            end

            return v2 + (v - v2) * math.cos(v4 * 1.5707963267948966)
        end
    end

    return envelope[v1].v
end

local function rampFrom(envelope, switchAt, v, p5)
    local t1 = {}

    for _, value in envelope do
        if value.t < switchAt then
            table.insert(t1, value)
        end
    end

    table.insert(t1, {
        t = switchAt,
        v = envelopeAt(envelope, switchAt)
    })
    table.insert(t1, {
        t = switchAt + math.max(p5, 0.001),
        v = v
    })

    return t1
end

local function prune(envelope, lateStartAt)
    while #envelope > 2 and envelope[2].t <= lateStartAt do
        table.remove(envelope, 1)
    end
end

local function newDeck(name, parent)
    local AudioPlayer = Instance.new("AudioPlayer")

    AudioPlayer.Name = name
    AudioPlayer.AutoLoad = true
    AudioPlayer.Looping = false
    AudioPlayer.Volume = 0
    AudioPlayer.Parent = parent

    return {
        assetId = nil,
        state = "empty",
        loadStartedAt = 0,
        startedAt = nil,
        region = nil,
        gain = 1,
        playing = false,
        stopAt = nil,
        ended = false,
        nextResync = 0,
        player = AudioPlayer,
        envelope = {
            {
                t = 0,
                v = 0
            }
        }
    }
end

local function wire(parent, sourceInstance, targetInstance)
    local Wire = Instance.new("Wire")

    Wire.Name = sourceInstance.Name .. "To" .. targetInstance.Name
    Wire.SourceInstance = sourceInstance
    Wire.TargetInstance = targetInstance
    Wire.Parent = parent

    return Wire
end

local RadioRig = {}

RadioRig.__index = RadioRig

function RadioRig.new(p6)
    p6 = p6 or {}

    local self = setmetatable({}, RadioRig)

    self._maid = Maid.new()
    self._clock = p6.clock or function()
        return workspace:GetServerTimeNow()
    end
    self.TrackLoaded = Signal.new()
    self.TrackFailed = Signal.new()
    self.TrackEnded = Signal.new()
    self.HostLineEnded = Signal.new()
    self._maid:GiveTask(self.TrackLoaded)
    self._maid:GiveTask(self.TrackFailed)
    self._maid:GiveTask(self.TrackEnded)
    self._maid:GiveTask(self.HostLineEnded)

    local Folder = Instance.new("Folder")

    Folder.Name = p6.name or "RadioRig"
    self._folder = Folder
    self._decks = { newDeck("DeckA", Folder), (newDeck("DeckB", Folder)) }
    self._host = newDeck("Host", Folder)
    self._active = nil
    self._pendingPreload = nil

    local AudioFader = Instance.new("AudioFader")

    AudioFader.Name = "Mix"
    AudioFader.Parent = Folder
    self._mix = AudioFader

    local AudioEqualizer = Instance.new("AudioEqualizer")

    AudioEqualizer.Name = "Bass"
    AudioEqualizer.Parent = Folder
    self._bass = AudioEqualizer

    local AudioLimiter = Instance.new("AudioLimiter")

    AudioLimiter.Name = "Limit"
    AudioLimiter.MaxLevel = RadioConsts.LIMITER_MAX_LEVEL
    AudioLimiter.Parent = Folder

    local AudioAnalyzer = Instance.new("AudioAnalyzer")

    AudioAnalyzer.Name = "Analyzer"
    AudioAnalyzer.Parent = Folder
    self._analyzer = AudioAnalyzer

    local AudioDeviceOutput = Instance.new("AudioDeviceOutput")

    AudioDeviceOutput.Name = "Output"
    AudioDeviceOutput.Parent = Folder
    self._output = AudioDeviceOutput

    for _, deck in self._decks do
        local player = deck.player
        local Wire = Instance.new("Wire")

        Wire.Name = player.Name .. "To" .. AudioFader.Name
        Wire.SourceInstance = player
        Wire.TargetInstance = AudioFader
        Wire.Parent = Folder
    end

    local player = self._host.player
    local Wire = Instance.new("Wire")

    Wire.Name = player.Name .. "To" .. AudioFader.Name
    Wire.SourceInstance = player
    Wire.TargetInstance = AudioFader
    Wire.Parent = Folder

    local Wire2 = Instance.new("Wire")

    Wire2.Name = AudioFader.Name .. "To" .. AudioEqualizer.Name
    Wire2.SourceInstance = AudioFader
    Wire2.TargetInstance = AudioEqualizer
    Wire2.Parent = Folder

    local Wire3 = Instance.new("Wire")

    Wire3.Name = AudioEqualizer.Name .. "To" .. AudioLimiter.Name
    Wire3.SourceInstance = AudioEqualizer
    Wire3.TargetInstance = AudioLimiter
    Wire3.Parent = Folder

    local Wire4 = Instance.new("Wire")

    Wire4.Name = AudioLimiter.Name .. "To" .. AudioAnalyzer.Name
    Wire4.SourceInstance = AudioLimiter
    Wire4.TargetInstance = AudioAnalyzer
    Wire4.Parent = Folder

    local Wire5 = Instance.new("Wire")

    Wire5.Name = AudioLimiter.Name .. "To" .. AudioDeviceOutput.Name
    Wire5.SourceInstance = AudioLimiter
    Wire5.TargetInstance = AudioDeviceOutput
    Wire5.Parent = Folder
    self._outWire = Wire5
    self._outWire.Name = "Out"
    self:setVolume(RadioConsts.DEFAULT_VOLUME)
    self:setBass(RadioConsts.DEFAULT_BASS)
    Folder.Parent = p6.parent or SoundService
    self._maid:GiveTask(Folder)
    self._maid:GiveTask(RunService.Heartbeat:Connect(function()
        self:_update()
    end))

    return self
end

function RadioRig:playTrack(assetId, startedAt, fade)
    if not RadioUtils.isValidAssetId(assetId) then
        return false
    end

    local v5 = self._clock()

    if startedAt == nil then
        startedAt = v5
    elseif not RadioUtils.isFiniteNumber(startedAt) then
        return false
    end

    fade = if RadioUtils.isFiniteNumber(fade) then math.max(fade, 0) else RadioConsts.CROSSFADE

    local switchAt = math.max(v5, startedAt)
    local _switch = self._switch

    if _switch then
        self._switch = nil
        self._active = _switch.from
    end

    local _active = self._active

    if _active and _active.assetId == assetId and _active.state ~= "failed" then
        if _switch then
            _switch.target.playing = false
            _switch.target.stopAt = nil
        end

        self:_start(_active, startedAt)
        _active.envelope = rampFrom(_active.envelope, switchAt, 1, fade)

        return true
    end

    local host = if _active == self._decks[1] then self._decks[2] else self._decks[1]
    local playing = host.playing and (_switch == nil or host ~= _switch.target)

    self:_load(host, assetId)
    self:_start(host, startedAt)
    self._active = host

    if playing and host.assetId == assetId then
        host.envelope = rampFrom(host.envelope, switchAt, 1, fade)

        if _active then
            self:_fadeOut(_active, switchAt, fade)
        end
    elseif host.state == "ready" or not _active or not _active.playing then
        self:_crossfade(host, _active, switchAt, fade)
    else
        host.envelope = {
            {
                t = 0,
                v = 0
            }
        }
        self._switch = {
            target = host,
            from = _active,
            switchAt = switchAt,
            fade = fade
        }
    end

    if self._pendingPreload == assetId then
        self._pendingPreload = nil
    end

    return true
end

function RadioRig:playHostLine(assetId, region, p9, p10, p11)
    if not RadioUtils.isValidAssetId(assetId)
        or typeof(region) ~= "NumberRange"
        or region.Min < 0
        or region.Max <= region.Min
        or not RadioUtils.isFiniteNumber(p9) then
        return nil
    end

    local _host = self._host

    self:_load(_host, assetId)
    _host.region = region
    _host.gain = if RadioUtils.isFiniteNumber(p10) then math.clamp(p10, 0, RadioConsts.MAX_HOST_VOLUME) else RadioConsts.HOST_VOLUME
    self:_start(_host, p9)

    local v6 = region.Max - region.Min
    local stopAt = p9 + v6
    local v7 = math.min(RadioConsts.HOST_EDGE_FADE, v6 / 4)

    _host.envelope = {
        {
            v = 0,
            t = p9
        },
        {
            v = 1,
            t = p9 + v7
        },
        {
            v = 1,
            t = stopAt - v7
        },
        {
            v = 0,
            t = stopAt
        }
    }
    _host.stopAt = stopAt

    local deck = if self._switch then self._switch.from else self._active

    if deck and deck.playing and p11 then
        self:_fadeOut(deck, p9, 0)
    elseif deck and deck.playing then
        local v8 = p9 + RadioConsts.HOST_DUCK_TIME + RadioConsts.HOST_OUTRO
        local envelope = rampFrom(deck.envelope, p9, RadioConsts.HOST_DUCK_LEVEL, RadioConsts.HOST_DUCK_TIME)

        table.insert(envelope, {
            v = 0,
            t = v8
        })
        deck.envelope = envelope
        deck.stopAt = v8
    end

    return stopAt
end

function RadioRig:preload(assetId)
    if not RadioUtils.isValidAssetId(assetId) then
        return
    end

    local _active = self._active

    if _active and _active.assetId == assetId then
        return
    end

    local host = if _active == self._decks[1] then self._decks[2] else self._decks[1]

    if host.playing then
        self._pendingPreload = assetId
    else
        self._pendingPreload = nil
        self:_load(host, assetId)
    end
end

function RadioRig:stopHostLine(switchAt)
    local _host = self._host

    if not _host.playing then
        return
    end

    if not RadioUtils.isFiniteNumber(switchAt) then
        switchAt = self._clock()
    end

    if not (_host.stopAt and _host.stopAt <= switchAt) then
        self:_fadeOut(_host, switchAt, 0)
    end
end

function RadioRig:preloadHost(assetId)
    if not RadioUtils.isValidAssetId(assetId) then
        return
    end

    local _host = self._host

    if not (_host.playing and _host.assetId ~= assetId) then
        self:_load(_host, assetId)
    end
end

function RadioRig:pause(fade)
    fade = if RadioUtils.isFiniteNumber(fade) then math.max(fade, 0) else RadioConsts.PAUSE_FADE

    local position = self:getPosition()
    local switchAt = self._clock()

    self._switch = nil

    for _, deck in self:_allDecks() do
        if deck.playing then
            self:_fadeOut(deck, switchAt, fade)
        end
    end

    return position
end

function RadioRig:stop(fade)
    self:pause(fade)
    self._active = nil
    self._pendingPreload = nil
end

function RadioRig:setOutput(parent)
    if parent == nil then
        self._outWire.TargetInstance = self._output
        self._maid.emitter = nil

        return
    end

    assert(
        typeof(parent) == "Instance" and (parent:IsA("BasePart") or parent:IsA("Attachment")),
        "RadioRig:setOutput expects nil, a BasePart or an Attachment"
    )

    local AudioEmitter = Instance.new("AudioEmitter")

    AudioEmitter.Name = "RadioEmitter"
    AudioEmitter:SetDistanceAttenuation(RadioConsts.EMITTER_ATTENUATION)
    AudioEmitter.Parent = parent
    self._outWire.TargetInstance = AudioEmitter
    self._maid.emitter = AudioEmitter
end

function RadioRig:getOutput()
    local TargetInstance = self._outWire.TargetInstance

    if TargetInstance and TargetInstance:IsA("AudioEmitter") then
        return TargetInstance.Parent
    end

    return nil
end

function RadioRig:setVolume(volume)
    if RadioUtils.isFiniteNumber(volume) then
        self._mix.Volume = math.clamp(volume, 0, RadioConsts.MAX_VOLUME)
    end
end

function RadioRig:getVolume()
    return self._mix.Volume
end

function RadioRig:setBass(bassValue)
    if not RadioUtils.isFiniteNumber(bassValue) then
        return
    end

    bassValue = math.clamp(bassValue, 0, 1)
    self._bassValue = bassValue
    self._bass.LowGain = (bassValue - 0.5) * RadioConsts.BASS_LOW_RANGE
    self._bass.MidGain = (0.5 - bassValue) * RadioConsts.BASS_MID_RANGE
    self._bass.HighGain = (0.5 - bassValue) * RadioConsts.BASS_HIGH_RANGE
end

function RadioRig:getBass()
    return self._bassValue
end

function RadioRig:getLoudness()
    return self._analyzer.RmsLevel
end

function RadioRig:getTrack()
    local _active = self._active

    return _active and _active.assetId
end

function RadioRig:getPosition()
    local _active = self._active

    if not _active or not _active.startedAt or _active.state == "failed" then
        return nil
    end

    local position = self._clock() - _active.startedAt

    if position < 0 then
        return nil
    end

    local v9 = self:_length(_active)

    if v9 then
        return (math.min(position, v9))
    end

    return position
end

function RadioRig:getTimeLength()
    local _active = self._active

    return _active and self:_length(_active)
end

function RadioRig:isPlaying()
    local _active = self._active

    return _active ~= nil and _active.playing and _active.stopAt == nil
end

function RadioRig:now()
    return self._clock()
end

function RadioRig:getFolder()
    return self._folder
end

function RadioRig:Destroy()
    self._maid:DoCleaning()
end

function RadioRig:_allDecks()
    return { self._decks[1], self._decks[2], self._host }
end

function RadioRig._load(self, host, assetId)
    if host.assetId == assetId and host.state ~= "failed" then
        return
    end

    host.player:Stop()
    host.assetId = assetId
    host.state = "loading"
    host.loadStartedAt = os.clock()
    host.region = nil
    host.player.PlaybackRegion = NumberRange.new(0, 0)
    host.player.Asset = RadioUtils.toAssetUri(assetId)
end

function RadioRig._start(self, p34, startedAt)
    p34.startedAt = startedAt
    p34.playing = p34.state ~= "failed"
    p34.stopAt = nil
    p34.ended = false
    p34.nextResync = 0
    p34.lateStartAt = nil
end

function RadioRig:_crossfade(p36, deck, switchAt, fade)
    p36.envelope = {
        {
            v = 0,
            t = switchAt
        },
        {
            v = 1,
            t = switchAt + math.max(fade, 0.001)
        }
    }

    if deck then
        self:_fadeOut(deck, switchAt, fade)
    end
end

function RadioRig._fadeOut(self, deck, switchAt, fade)
    deck.envelope = rampFrom(deck.envelope, switchAt, 0, fade)
    deck.stopAt = switchAt + math.max(fade, 0.001)
end

function RadioRig._length(self, active)
    if active.state ~= "ready" then
        return nil
    end

    local TimeLength = active.player.TimeLength

    if active.region then
        return (math.max(0, math.min(active.region.Max, TimeLength) - active.region.Min))
    end

    return TimeLength
end

function RadioRig:_update()
    local lateStartAt = self._clock()
    local _switch = self._switch

    if _switch and _switch.switchAt <= lateStartAt and _switch.target.state == "ready" then
        self._switch = nil
        self:_crossfade(_switch.target, _switch.from, lateStartAt, _switch.fade)
    end

    for _, active in self:_allDecks() do
        self:_updateDeck(active, lateStartAt)
    end

    local _pendingPreload = self._pendingPreload

    if _pendingPreload then
        local host = if self._active == self._decks[1] then self._decks[2] else self._decks[1]

        if not host.playing then
            self._pendingPreload = nil
            self:_load(host, _pendingPreload)
        end
    end
end

function RadioRig:_updateDeck(active, lateStartAt)
    local player = active.player
    local v10 = active == self._host

    if active.state == "loading" then
        if player.IsReady and player.TimeLength > 0 then
            active.state = "ready"

            if v10 then
                player.PlaybackRegion = active.region or NumberRange.new(0, 0)
            else
                self.TrackLoaded:Fire(active.assetId, player.TimeLength)
            end
        elseif os.clock() - active.loadStartedAt > RadioConsts.LOAD_TIMEOUT then
            active.state = "failed"
            active.playing = false

            local _switch = self._switch

            if _switch and _switch.target == active then
                self._switch = nil

                if _switch.from and _switch.from.playing then
                    self._active = _switch.from
                end
            end

            self.TrackFailed:Fire(active.assetId)
        end
    elseif v10 and active.state == "ready" and active.region and player.PlaybackRegion ~= active.region then
        player.PlaybackRegion = active.region
    end

    prune(active.envelope, lateStartAt)

    local v11 = envelopeAt(active.envelope, lateStartAt)

    if active.lateStartAt then
        local v12 = (lateStartAt - active.lateStartAt) / RadioConsts.PAUSE_FADE

        if v12 >= 1 then
            active.lateStartAt = nil
        else
            v11 *= v12
        end
    end

    player.Volume = v11 * active.gain

    if active.stopAt and active.stopAt <= lateStartAt then
        active.stopAt = nil
        active.playing = false

        if v10 and not active.ended then
            active.ended = true
            self.HostLineEnded:Fire()
        end
    end

    local playing = active.playing
        and active.state == "ready"
        and active.startedAt ~= nil
        and active.startedAt <= lateStartAt

    if playing then
        local v13 = lateStartAt - active.startedAt

        if self:_length(active) <= v13 then
            playing = false
            active.playing = false

            if not active.ended then
                active.ended = true

                if v10 then
                    self.HostLineEnded:Fire()
                elseif active == self._active then
                    self.TrackEnded:Fire(active.assetId)
                end
            end
        else
            local timePosition = v13 + (if active.region then active.region.Min else 0)

            if not player.IsPlaying then
                local t2 = active.envelope[#active.envelope].t

                if v11 > 0.05 and RadioConsts.JOIN_GRACE < v13 and lateStartAt - t2 > RadioConsts.JOIN_GRACE then
                    active.lateStartAt = lateStartAt
                end

                player.TimePosition = timePosition
                player:Play()
                active.nextResync = lateStartAt + RadioConsts.RESYNC_INTERVAL
            elseif active.nextResync <= lateStartAt then
                active.nextResync = lateStartAt + RadioConsts.RESYNC_INTERVAL

                if math.abs(player.TimePosition - timePosition) > RadioConsts.RESYNC_THRESHOLD then
                    player.TimePosition = timePosition
                end
            end
        end
    end

    if not playing and player.IsPlaying then
        player:Stop()
    end
end

return RadioRig
