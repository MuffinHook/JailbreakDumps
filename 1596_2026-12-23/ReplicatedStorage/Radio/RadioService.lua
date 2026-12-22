local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Signal = require(ReplicatedStorage.Std.Signal)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RadioConsts = require(ReplicatedStorage.Radio.RadioConsts)
local RadioRig = require(ReplicatedStorage.Radio.RadioRig)
local RadioRules = require(ReplicatedStorage.Radio.RadioRules)
local RadioSourceBinder = require(ReplicatedStorage.Radio.RadioSourceBinder)
local RadioStation = require(ReplicatedStorage.Radio.RadioStation)
local RadioStations = require(ReplicatedStorage.Radio.RadioStations)
local RadioUtils = require(ReplicatedStorage.Radio.RadioUtils)
local v1 = GamepassUtils.EnumGamepass[RadioRules.PASS_TITLE]
local id = RadioStations.LIST[1].id
local t1 = {
    passenger = "Only the driver can change the radio.",
    onFoot = "Get in a car, or get the Car Stereo pass to play music anywhere!",
    locked = "This needs the Car Stereo pass.",
    emptyCustom = "Add a song ID to your playlist first.",
    invalidId = "That isn't a valid song ID.",
    notAudio = "That ID isn't an audio asset.",
    blocked = "That isn't a valid song ID.",
    busy = "Slow down! Try again in a moment.",
    tooManyNew = "You're adding new songs too fast. Wait a little and try again.",
    failed = "Couldn't update your playlist. Try again later.",
    full = ("Your playlist is full (%d songs)."):format(RadioConsts.MAX_CUSTOM_TRACKS)
}
local RadioService = {}

RadioService.Changed = Signal.new()
RadioService.StateChanged = Signal.new()

local radioRig, radioStation
local initialized = false
local v2 = false
local v3 = id
local t2 = {}
local v4 = false
local v5
local v6 = false
local t3 = {}

for _, value in RadioStations.LIST do
    for _, track in value.tracks do
        if track.name then
            t3[track.id] = track.name
        end
    end
end

local customRemote, sourceRemote, v8, v9, instance, connection
local n1 = (-1/0)
local v7 = false

local function changed()
    RadioService.Changed:Fire()
end

local t4 = {
    JewelryOpen = function()
        local robberyStateFolder = ReplicatedStorage:FindFirstChild(RobberyConsts.ROBBERY_STATE_FOLDER_NAME)
        local v10 = robberyStateFolder
            and robberyStateFolder:FindFirstChild((tostring(RobberyConsts.ENUM_ROBBERY.JEWELRY)))

        return v10 ~= nil and v10.Value == RobberyConsts.ENUM_STATUS.OPENED
    end
}

local function readVehicleRole()
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    if LocalVehiclePacket == nil then
        return nil
    end

    if LocalVehiclePacket.Passenger then
        return "passenger"
    end

    return "driver"
end

function RadioService.canControl()
    if v5 == "passenger" then
        return false, t1.passenger
    end

    if v5 == nil and instance == nil and not RadioRules.canPlayOnFoot(v2) then
        return false, t1.onFoot
    end

    return true
end

local function attempt(callback)
    local v11, v12 = RadioService.canControl()

    if not v11 then
        v8(v12)

        return false
    end

    return callback()
end

local function shown()
    if v5 == "passenger" then
        return RadioSourceBinder.getFirstPersonStation()
    end

    if radioStation and not radioStation:isPlaying() then
        return RadioSourceBinder.getFirstPersonStation() or radioStation
    end

    return radioStation
end

function RadioService.getStationId()
    local v13 = if v5 == "passenger" then RadioSourceBinder.getFirstPersonStation() else radioStation and not radioStation:isPlaying() and RadioSourceBinder.getFirstPersonStation() or radioStation

    return v13 and v13:getStationId() or v3
end

function RadioService.isPlaying()
    local v14 = if v5 == "passenger" then if v5 == "passenger" then RadioSourceBinder.getFirstPersonStation() else radioStation and not radioStation:isPlaying() and RadioSourceBinder.getFirstPersonStation() or radioStation else radioStation

    return v14 ~= nil and v14:isPlaying()
end

function RadioService.getTrack()
    local v15 = if v5 == "passenger" then RadioSourceBinder.getFirstPersonStation() else radioStation and not radioStation:isPlaying() and RadioSourceBinder.getFirstPersonStation() or radioStation

    return v15 and v15:getTrack()
end

function RadioService.hasPass()
    return v2
end

function RadioService.getVehicleRole()
    return v5
end

function RadioService.getVolume()
    return radioRig and radioRig:getVolume() or RadioConsts.DEFAULT_VOLUME
end

function RadioService.getBass()
    return radioRig and radioRig:getBass() or RadioConsts.DEFAULT_BASS
end

function RadioService.getRig()
    return radioRig
end

function RadioService.getState()
    local v16 = if v5 == "passenger" then RadioSourceBinder.getFirstPersonStation() else radioStation and not radioStation:isPlaying() and RadioSourceBinder.getFirstPersonStation() or radioStation

    return v16 and v16:getState()
end

function RadioService.getTracks(p1)
    local v17 = RadioStations.BY_ID[p1]

    if not v17 then
        return {}
    end

    if v17.custom then
        return t2
    end

    return v17.trackIds
end

function RadioService.getCustomTracks()
    return t2
end

function RadioService.isCustomLoaded()
    return v4
end

function RadioService.isBadTrack(track)
    return radioStation ~= nil and radioStation:isBadTrack(track)
end

function RadioService.getSource()
    return v9
end

function RadioService.getTrackName(p2)
    local v18 = t3[p2]

    if v18 then
        return v18
    end

    if v18 == nil and RadioUtils.isValidAssetId(p2) then
        t3[p2] = false
        task.spawn(function()
            local GetProductInfo = MarketplaceService.GetProductInfo
            local ok, result = pcall(GetProductInfo, MarketplaceService, p2, Enum.InfoType.Asset)

            if ok and typeof(result) == "table" and typeof(result.Name) == "string" and result.Name ~= "" then
                t3[p2] = result.Name
                RadioService.Changed:Fire()
            end
        end)
    end

    return tostring(p2)
end

function RadioService.getStation()
    return radioStation
end

function RadioService.getDebugInfo()
    return {
        shown = if v5 == "passenger" then RadioSourceBinder.getFirstPersonStation() else radioStation and not radioStation:isPlaying() and RadioSourceBinder.getFirstPersonStation() or radioStation,
        role = v5,
        source = v9,
        homeSource = instance,
        lastSendAt = if n1 > (-1/0) then n1 else nil
    }
end

function RadioService.play()
    return attempt(function()
        local state = radioStation:getState()

        if state and state.paused then
            radioStation:resume()

            return true
        end

        if state then
            return true
        end

        return RadioService._tune(v3)
    end)
end

function RadioService.pause(p3: number?)
    if v5 == "passenger" then
        v8(t1.passenger)
    elseif radioStation:getState() then
        radioStation:pause(p3)
    end
end

function RadioService.togglePlay()
    if radioStation:isPlaying() then
        RadioService.pause()

        return true
    end

    return RadioService.play()
end

function RadioService._tune(p4)
    if not RadioRules.canUseStation(v2, p4) then
        RadioService.promptPass()

        return false
    end

    if #RadioService.getTracks(p4) == 0 then
        v3 = p4
        RadioService.Changed:Fire()

        if RadioStations.BY_ID[p4].custom then
            v8(t1.emptyCustom)
        end

        return false
    end

    v3 = p4

    local v19 = radioStation:tune(p4)

    RadioService.Changed:Fire()

    return v19
end

function RadioService.tune(p5)
    if not RadioStations.BY_ID[p5] then
        return false
    end

    if not RadioRules.canUseStation(v2, p5) then
        RadioService.promptPass()

        return false
    end

    if radioStation:getStationId() == p5 and radioStation:isPlaying() then
        return true
    end

    return attempt(function()
        return RadioService._tune(p5)
    end)
end

function RadioService.playTrack(p6, p7)
    if not RadioRules.canUseStation(v2, p6) then
        RadioService.promptPass()

        return false
    end

    return attempt(function()
        local state = radioStation:getState()

        if state and state.station == p6 and not state.paused then
            return radioStation:playTrack(p7)
        end

        if not RadioService._tune(p6) then
            return false
        end

        return radioStation:playTrack(p7)
    end)
end

function RadioService.playStationTrack(p8, p9)
    if not RadioStations.BY_ID[p8] or not RadioRules.canUseStation(v2, p8) then
        return false
    end

    return attempt(function()
        v3 = p8

        local v20 = radioStation:tune(p8, {
            intro = false,
            track = p9
        })

        RadioService.Changed:Fire()

        return v20
    end)
end

function RadioService.skip()
    return attempt(function()
        return radioStation:skip()
    end)
end

function RadioService.setVolume(volume)
    radioRig:setVolume(volume)
    RadioSourceBinder.updateVolumes()
end

function RadioService.setBass(bass)
    radioRig:setBass(bass)
end

function RadioService.promptPass()
    GamepassUtils.PromptGamepass(v1)
end

local function setCustomTracks(customTracks)
    local allCustomTracks = {}

    if typeof(customTracks) == "table" then
        for _, customTrack in customTracks do
            if RadioUtils.isValidAssetId(customTrack) and not table.find(allCustomTracks, customTrack) then
                table.insert(allCustomTracks, customTrack)
            end

            if #allCustomTracks >= RadioConsts.MAX_CUSTOM_TRACKS then
                break
            end
        end
    end

    t2 = allCustomTracks
    v4 = true
    radioStation:setCustomTracks(allCustomTracks)
    RadioService.Changed:Fire()
end

local function callCustom(p10, p11)
    if not customRemote then
        return false, "failed"
    end

    local InvokeServer = customRemote.InvokeServer
    local v21, v23, customTracks = pcall(InvokeServer, customRemote, p10, p11)

    if not v21 then
        return false, "failed"
    end

    if v23 then
        setCustomTracks(customTracks)

        return true
    end

    local v22 = false

    if typeof(customTracks) == "string" and t1[customTracks] then
        return v22, customTracks
    end

    return v22, "failed"
end

function RadioService.addCustom(p12, p13)
    if not v2 then
        RadioService.promptPass()

        return false
    end

    if not RadioUtils.isValidAssetId(p12) then
        v8(t1.invalidId)

        return false
    end

    if not table.find(t2, p12) then
        local v24, v25

        if not customRemote then
            v24 = false
            v25 = "failed"
        else
            local InvokeServer = customRemote.InvokeServer
            local v26, v27, customTracks = pcall(InvokeServer, customRemote, "add", p12)

            if not v26 then
                v24 = false
                v25 = "failed"
            elseif v27 then
                setCustomTracks(customTracks)
                v24 = true
                v25 = nil
            else
                v24 = false
                v25 = if typeof(customTracks) == "string" and t1[customTracks] then customTracks else "failed"
            end
        end

        if not v24 then
            v8(t1[v25])

            return false
        end
    end

    if p13 then
        RadioService.playTrack(RadioStations.CUSTOM_ID, p12)
    end

    return true
end

function RadioService.removeCustom(custom)
    if not table.find(t2, custom) then
        return false
    end

    local v28, v29

    if not customRemote then
        v28 = false
        v29 = "failed"
    else
        local InvokeServer = customRemote.InvokeServer
        local v30, v31, customTracks = pcall(InvokeServer, customRemote, "remove", custom)

        if not v30 then
            v28 = false
            v29 = "failed"
        elseif v31 then
            setCustomTracks(customTracks)
            v28 = true
            v29 = nil
        else
            v28 = false
            v29 = if typeof(customTracks) == "string" and t1[customTracks] then customTracks else "failed"
        end
    end

    if not v28 then
        v8(t1[v29])
    end

    return v28
end

local function isController(instance)
    return instance:GetAttribute(RadioConsts.CONTROLLER_ATTR) == Players.LocalPlayer.UserId
end

local function queueSend()
    if not v9 or not sourceRemote or v7 then
        return
    end

    v7 = true
    task.delay(math.max(0, n1 + RadioConsts.SEND_INTERVAL - os.clock()), function()
        v7 = false

        if v9 then
            n1 = os.clock()
            sourceRemote:FireServer(v9, radioStation:getState())
        end
    end)
end

local function wantedSource()
    if v5 == "driver" then
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

        return LocalVehiclePacket and LocalVehiclePacket.Model
    end

    return if v5 == nil then instance else nil
end

local function refreshSource()
    local v32

    if v5 == "driver" then
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

        v32 = LocalVehiclePacket and LocalVehiclePacket.Model
    else
        v32 = if v5 == nil then instance else nil
    end

    if v32 == v9 then
        return
    end

    local v33 = v9

    v9 = v32

    if v33
        and sourceRemote
        and v33.Parent
        and v33:GetAttribute(RadioConsts.CONTROLLER_ATTR) == Players.LocalPlayer.UserId then
        sourceRemote:FireServer(v33, nil)
    end

    if v32 and radioStation:getState() then
        queueSend()
    end
end

local function leaveHomeSource(p14)
    if connection then
        connection:Disconnect()
        connection = nil
    end

    instance = nil
    refreshSource()

    if p14 and radioStation:isPlaying() and v5 == nil and not RadioRules.canPlayOnFoot(v2) then
        radioStation:pause()
    end

    RadioService.Changed:Fire()
end

function RadioService.useHomeRadio(instance2)
    if instance == instance2 then
        return
    end

    if instance then
        if connection then
            connection:Disconnect()
            connection = nil
        end

        instance = nil
        refreshSource()
        RadioService.Changed:Fire()
    end

    instance = instance2
    connection = instance2:GetAttributeChangedSignal(RadioConsts.CONTROLLER_ATTR):Connect(function()
        local Attribute = instance2:GetAttribute(RadioConsts.CONTROLLER_ATTR)

        if Attribute ~= nil and Attribute ~= Players.LocalPlayer.UserId and v9 == instance2 then
            v9 = nil
            radioStation:pause()
            RadioService.Changed:Fire()
        end
    end)
    refreshSource()
    RadioService.Changed:Fire()
end

function RadioService.leaveHomeRadio(p15)
    if instance == p15 then
        leaveHomeSource(true)
    end
end

local function onVehicleEntered()
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()
    local v34 = if LocalVehiclePacket == nil then nil else LocalVehiclePacket.Passenger and "passenger" or "driver"

    v5 = v34

    if v34 == "passenger" and RadioService.isPlaying() then
        v6 = true
        radioStation:pause()
    end

    refreshSource()
    RadioService.Changed:Fire()
end

local function onVehicleExited(_, p17)
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    v5 = if LocalVehiclePacket == nil then nil else LocalVehiclePacket.Passenger and "passenger" or "driver"
    refreshSource()

    if v5 == nil then
        if p17 then
            if v6 and RadioRules.canPlayOnFoot(v2) then
                radioStation:resume()
            end
        elseif radioStation:isPlaying() and instance == nil and not RadioRules.canPlayOnFoot(v2) then
            radioStation:pause()
        end

        v6 = false
    end

    RadioService.Changed:Fire()
end

function RadioService.init()
    assert(not initialized, "RadioService.init called twice")
    initialized = true

    local Notification = require(ReplicatedStorage.Game.Notification)

    local function v35(text)
        if text then
            Notification.new({
                Text = text
            })
        end
    end

    v8 = v35
    radioRig = RadioRig.new({
        name = "MyRadio",
        parent = SoundService
    })
    radioRig:setVolume(RadioConsts.DEFAULT_VOLUME)
    radioRig:setBass(RadioConsts.DEFAULT_BASS)
    radioStation = RadioStation.new(radioRig, {
        role = "driver",
        isConditionMet = function(p18)
            local v36 = t4[p18]

            return v36 ~= nil and v36()
        end
    })
    radioStation.Changed:Connect(changed)
    radioStation.StateChanged:Connect(function(oldState)
        RadioService.StateChanged:Fire(oldState)

        if v9 == nil and instance ~= nil and v5 == nil and radioStation:isPlaying() then
            v9 = instance
        end

        queueSend()
    end)
    RadioSourceBinder.init({
        getOwnSource = function()
            return if radioStation:isPlaying() then v9 else nil
        end,
        getOwnVolume = function()
            return radioRig:getVolume()
        end
    })
    RadioSourceBinder.FirstPersonChanged:Connect(changed)
    v2 = GamepassSystem.DoesPlayerOwn(v1)
    GamepassSystem.OnAnyOwned:Connect(function(p19)
        if p19 == v1 and not v2 then
            v2 = true
            RadioService.Changed:Fire()
        end
    end)

    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    v5 = if LocalVehiclePacket == nil then nil else LocalVehiclePacket.Passenger and "passenger" or "driver"
    task.spawn(function()
        sourceRemote = ReplicatedStorage.Radio:WaitForChild(RadioConsts.SOURCE_REMOTE_NAME, 60)
        refreshSource()
    end)
    VehicleUtils.OnVehicleEntered:Connect(onVehicleEntered)
    VehicleUtils.OnVehicleExited:Connect(onVehicleExited)
    task.spawn(function()
        customRemote = ReplicatedStorage.Radio:WaitForChild(RadioConsts.CUSTOM_REMOTE_NAME, 60)

        if not customRemote then
            warn("[Radio] the Custom playlist remote is missing (is ServerRadioService running?)")
        else
            local v37, v38

            if not customRemote then
                v37 = false
                v38 = "failed"
            else
                local InvokeServer = customRemote.InvokeServer
                local v39, v40, customTracks = pcall(InvokeServer, customRemote, "get", nil)

                if not v39 then
                    v37 = false
                    v38 = "failed"
                elseif v40 then
                    setCustomTracks(customTracks)
                    v37 = true
                    v38 = nil
                else
                    v37 = false
                    v38 = if typeof(customTracks) == "string" and t1[customTracks] then customTracks else "failed"
                end
            end

            if not v37 then
                warn("[Radio] couldn't load the Custom playlist: " .. tostring(v38))
            end
        end
    end)
end

return RadioService
