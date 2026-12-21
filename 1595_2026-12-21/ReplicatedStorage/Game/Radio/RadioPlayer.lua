local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local Math = require(ReplicatedStorage.Module.Math)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local RadioConfig = require(script.Parent.RadioConfig)
local RadioUtils = require(script.Parent.RadioUtils)
local Music = SoundService:FindFirstChild("Music")
local Event
local RadioPlayer = {}

RadioPlayer.CacheMapNamePlaylist = {}
RadioPlayer.CurrentSound = nil
RadioPlayer.CurrentSoundId = nil
RadioPlayer.FadeInConn = nil
RadioPlayer.PlayRandomSongAfter = true
RadioPlayer.Maid = Maid.new()
RadioPlayer.OnSongStarted = Signal.new()
RadioPlayer.OnSongStopped = Signal.new()
RadioPlayer.OnSongEnded = Signal.new()
RadioPlayer.OnPlaylistUpdated = Signal.new()

function RadioPlayer.Init(p1)
    Event = p1.Event

    local em = p1.em

    VehicleUtils.OnVehicleEntered:Connect(function()
        if RadioPlayer.IsPlaying() then
            RadioPlayer.PlayId(RadioPlayer.CurrentSoundId, RadioPlayer.CurrentSound.TimePosition, true)
        end
    end)

    local lastTime = os.clock()

    VehicleUtils.OnVehicleJumpExited:Connect(function()
        if RadioPlayer.IsPlayingThirdPerson() and os.clock() - lastTime > 0.5 then
            lastTime = os.clock()
            RadioPlayer.PlayId(RadioPlayer.CurrentSoundId, RadioPlayer.CurrentSound.TimePosition, false)
        end
    end)
    RadioPlayer.OnPlaylistUpdated:Connect(function(p2)
        if p2.Persist then
            Event:FireServer("egdnbage", p2.Title, p2.Songs)
        end
    end)

    function em.dwl3ccke(p3)
        for key, songs in pairs(p3) do
            RadioPlayer.GetPlaylist(key).Songs = songs
        end
    end
end

function RadioPlayer.PlayId(currentSoundId, timePosition, p4)
    assert(currentSoundId)
    assert(type(currentSoundId) == "number")
    assert(currentSoundId > 0)

    if p4 and not RadioUtils.HasSteroGamepass() then
        print("Requested third person, but no gamepass....")
        p4 = false
    end

    if MarketplaceService:GetProductInfo(currentSoundId).AssetTypeId ~= Enum.AssetType.Audio.Value then
        error(("AssetId `%d` is not a valid audio asset."):format(currentSoundId))

        return false
    end

    RadioPlayer.Stop()
    RadioPlayer.CurrentSoundId = currentSoundId

    local Volume = RadioConfig.Volume
    local RadioSound

    if p4 then
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

        assert(LocalVehiclePacket)
        RadioSound = LocalVehiclePacket.RadioSound
        assert(RadioSound)
        RadioSound.Volume = 0
        -- decoded: "vokru0ic"
        Event:FireServer(
            "v" .. ("jurkox"):sub(2, 5):reverse():reverse():reverse() .. "" .. "0ic",
            currentSoundId,
            timePosition
        )
    else
        RadioSound = Audio.ObjectLocal(LocalPlayer, currentSoundId, {
            DoNotPlay = true,
            Volume = 0
        })

        if timePosition ~= nil then
            RadioSound.TimePosition = timePosition
        end
    end

    RadioPlayer.CurrentSound = RadioSound
    RadioPlayer.Maid.EndedConn = RadioSound.Ended:Connect(function()
        RadioPlayer.Stop()
        RadioPlayer.OnSongEnded:Fire()
    end)
    RadioSound.SoundGroup = Music
    RadioSound.PlaybackSpeed = RadioConfig.PlaybackSpeed

    if not p4 then
        task.spawn(RadioSound.Play, RadioSound)
    end

    RadioPlayer.Maid.FadeInConn = Audio.FadeTo(RadioSound, Volume, 1, function()
        RadioPlayer.Maid.FadeInConn = nil
    end)
    RadioConfig.MapSoundIdPlays[currentSoundId] = RadioPlayer.GetPlays(currentSoundId) + 1
    RadioPlayer.OnSongStarted:Fire(currentSoundId)
end

function RadioPlayer.PlayRandomSong()
    local songs = assert(RadioPlayer.GetPlaylist(RadioConfig.Playlist).Songs)

    if #songs == 0 then
        return
    end

    local t1 = {}

    for i, song in ipairs(songs) do
        t1[i] = RadioPlayer.GetPlays(song.AssetId)
    end

    local v1 = math.min(unpack(t1))
    local t2 = {}

    for i, value in ipairs(t1) do
        t2[i] = if value <= v1 then 1 else 0
    end

    local v2 = songs[Math.WeightedRandom(t2)]
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    RadioPlayer.PlayId(
        v2.AssetId,
        nil,
        RadioPlayer.IsPlayingThirdPerson() or LocalVehiclePacket ~= nil and not LocalVehiclePacket.Passenger
    )
end

function RadioPlayer.GetPlaylist(playlist)
    if RadioPlayer.CacheMapNamePlaylist[playlist] then
        return RadioPlayer.CacheMapNamePlaylist[playlist]
    end

    RadioPlayer.CacheMapNamePlaylist[playlist] = require(script.Parent.PlaylistData[playlist])

    return RadioPlayer.CacheMapNamePlaylist[playlist]
end

function RadioPlayer.GetPlays(p5)
    return RadioConfig.MapSoundIdPlays[p5] or 0
end

function RadioPlayer.SetVolume(volume)
    if RadioPlayer.IsPlaying() then
        RadioPlayer.CurrentSound.Volume = volume
    end
end

function RadioPlayer.SetBass(bass)
    bass = 1 - bass

    local v3 = 1 - bass
    local lowGain = bass * -5 + v3 * 5
    local midGain = v3 * -1.5 + bass * 1.5
    local highGain = v3 * -1.5 + bass * 1.5

    Music.EqualizerSoundEffect.LowGain = lowGain
    Music.EqualizerSoundEffect.MidGain = midGain
    Music.EqualizerSoundEffect.HighGain = highGain
end

function RadioPlayer.Stop()
    RadioPlayer.Maid.FadeInConn = nil

    if RadioPlayer.CurrentSound ~= nil then
        RadioPlayer.CurrentSoundId = nil

        local CurrentSound = RadioPlayer.CurrentSound

        RadioPlayer.CurrentSound = nil

        if CurrentSound:IsDescendantOf(workspace) then
            -- decoded: "cpomgz2g"
            Event:FireServer("c" .. ("rxhpcdv"):sub(4, 4):reverse() .. "" .. "" .. ("ojpumowzkr"):sub(5, 6):reverse() .. "" .. "" .. ("iazgqruj"):sub(3, 4):reverse() .. "" .. "" .. ("u02voo"):sub(3, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "g")
        else
            Audio.FadeTo(CurrentSound, 0, 1, function()
                CurrentSound:Destroy()
            end)
        end

        RadioPlayer.OnSongStopped:Fire()
    end
end

function RadioPlayer.IsPlaying()
    return RadioPlayer.CurrentSound ~= nil
end

function RadioPlayer.IsPlayingThirdPerson()
    return RadioPlayer.IsPlaying() and RadioPlayer.CurrentSound:IsDescendantOf(workspace)
end

return RadioPlayer
