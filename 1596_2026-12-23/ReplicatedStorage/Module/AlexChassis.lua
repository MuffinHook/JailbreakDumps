local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UI = require(ReplicatedStorage.Module.UI)
local RunService = game:GetService("RunService")
game:GetService("Lighting")
local isStudio = require(ReplicatedStorage.App.RunUtils).isStudio()
local CurrentCamera = workspace.CurrentCamera
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local R15IKv2 = require(ReplicatedStorage.Module.R15IKv2)
require(ReplicatedStorage.Module.AlexWM)
local Region = require(ReplicatedStorage.Module.Region)
local Settings = require(ReplicatedStorage.Resource.Settings)
local ChassisShared = require(ReplicatedStorage.Module.ChassisShared)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local StableForceUtils = require(ReplicatedStorage.Vehicle.StableForceUtils)
local ChassisAngularVelocity = require(ReplicatedStorage.Vehicle.ChassisAngularVelocity)
local VehicleKickflip = require(ReplicatedStorage.Vehicle.VehicleKickflip)
local Time = require(ReplicatedStorage.Module.Time)
local Spring = require(ReplicatedStorage.Std.Spring)
local Audio = require(ReplicatedStorage.Std.Audio)
local Missile = require(ReplicatedStorage.Game.Missile)
local VehicleWeaponUtils = require(ReplicatedStorage.Game.Vehicle.VehicleWeaponUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
require(ReplicatedStorage.Module.Wheel.WheelWorld)
require(ReplicatedStorage.Module.Wheel.Wheel)
local CharacterAnim = require(ReplicatedStorage.Game.CharacterAnim)
local EnumMake = require(ReplicatedStorage.Game.Garage.EnumMake)
local Players = game:GetService("Players")
local HapticEffect = require(ReplicatedStorage.App.HapticEffect)
local PhysicsLagService = require(ReplicatedStorage.App.PhysicsLagService)
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local LocalPlayer = Players.LocalPlayer
local EnvironmentUtils = require(ReplicatedStorage.Environment.EnvironmentUtils)
local EnvironmentConsts = require(ReplicatedStorage.Environment.EnvironmentConsts)
local SpeedometerUtils = require(ReplicatedStorage.Speedometer.SpeedometerUtils)
local HyperChromeConsts = require(ReplicatedStorage.HyperChrome.HyperChromeConsts)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
require(ReplicatedStorage.Std.PartUtils)
local Vehicles = workspace:WaitForChild("Vehicles")

local function GetMoveVector()
    return (Vector3.new())
end

local ControlModule = LocalPlayer.PlayerScripts:WaitForChild("PlayerModule", 5).ControlModule

if ControlModule then
    ControlModule = require(ControlModule)

    function GetMoveVector()
        return ControlModule:GetMoveVector()
    end
end

local new = CFrame.new
local new2 = Vector3.new
local Angles = CFrame.Angles
local cframe = new(0, 0, 0)
local new3 = Ray.new
local FindPartOnRayWithIgnoreList = workspace.FindPartOnRayWithIgnoreList
local min = math.min
local max = math.max
local abs = math.abs
local tanh = math.tanh
local start = Color3.fromRGB(75, 52, 21)
local goal = Color3.fromRGB(226, 155, 64)
local raycastParams = RaycastParams.new()

raycastParams.RespectCanCollide = true
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.FilterDescendantsInstances = { Vehicles }

local raycastParams2 = RaycastParams.new()

raycastParams2.RespectCanCollide = true
raycastParams2.FilterType = Enum.RaycastFilterType.Exclude
raycastParams2.FilterDescendantsInstances = { Vehicles }

local remote, ScreenGui
local t1 = {}

t1.Echo = SoundService.Chassis.EchoSoundEffect
t1.Equalizer = SoundService.Chassis.EqualizerSoundEffect
t1.Reverb = SoundService.Chassis.ReverbSoundEffect

local t2 = {
    Echo = { "Delay", "DryLevel", "Feedback", "WetLevel" },
    Equalizer = { "HighGain", "LowGain", "MidGain" },
    Reverb = { "DecayTime", "Density", "Diffusion", "DryLevel", "WetLevel" }
}
local t4 = {
    Tunnel = {
        Echo = {
            Delay = 0.35,
            DryLevel = 0,
            Feedback = 0,
            WetLevel = -27
        },
        Equalizer = {
            HighGain = 0,
            LowGain = -2.5,
            MidGain = -2.5
        },
        Reverb = {
            DecayTime = 3.5,
            Density = 1,
            Diffusion = 0.6,
            DryLevel = 4,
            WetLevel = 0
        }
    },
    Outside = {
        Echo = {
            Delay = 1.5,
            DryLevel = 0,
            Feedback = 0,
            WetLevel = -42.2
        },
        Equalizer = {
            HighGain = 0,
            LowGain = 0,
            MidGain = 0
        },
        Reverb = {
            DecayTime = 10,
            Density = 1,
            Diffusion = 1,
            DryLevel = 0,
            WetLevel = -35
        }
    },
    City = {
        Echo = {
            Delay = 0.198,
            DryLevel = 0,
            Feedback = 0,
            WetLevel = -9.8
        },
        Equalizer = {
            HighGain = 0,
            LowGain = -8,
            MidGain = 0
        },
        Reverb = {
            DecayTime = 4.6,
            Density = 1,
            Diffusion = 0.6,
            DryLevel = 0,
            WetLevel = -28
        }
    }
}
local n1 = 0

local function f(p1, p2, p3)
    return (math.exp(-(p1 - p2) ^ 2 / (2 * p3 * p3)))
end

local function setVolume(sound, volume)
    if math.abs(sound.Volume - volume) > 0.001 then
        sound.Volume = volume
    end
end

local function setPlaybackSpeed(sound, playbackSpeed)
    if math.abs(sound.PlaybackSpeed - playbackSpeed) > 0.001 then
        sound.PlaybackSpeed = playbackSpeed
    end
end

local function SetRPM3(sounds, p4, p5, enumMakeId)
    local n2 = 0.2
    local n3 = 1
    local v3, v5, v6, v7, v8

    if enumMakeId == EnumMake.Lamborghini
        or enumMakeId == EnumMake.Bugatti
        or enumMakeId == EnumMake.Chiron
        or enumMakeId == EnumMake.Surus
        or enumMakeId == EnumMake.Challenger
        or enumMakeId == EnumMake.Beignet
        or enumMakeId == EnumMake.Macaron
        or enumMakeId == EnumMake.Monster
        or enumMakeId == EnumMake.TheBoulder
        or enumMakeId == EnumMake.Goliath
        or enumMakeId == EnumMake.ShellMark5
        or enumMakeId == EnumMake.Power1
        or enumMakeId == EnumMake.Successor
        or enumMakeId == EnumMake.OGLaMatador
        or enumMakeId == EnumMake.Maverick
        or enumMakeId == EnumMake.Wedge
        or enumMakeId == EnumMake.Revox then
        v3 = (p4 + 2000) / 5500 + 0.8
        v5 = p4 / 12000 + 0.5 + 0.07 - 0.1
        n3 = 0.5
        v6 = 1 + p4 / 12000 - 0.5 + 0.07 - 0.1
        v7 = 1 + p4 / 12000 - 0.3 + 0.25 - 0.1
        v8 = p4 / 12000 + 0.6 + 0.1 - 0.1
    elseif enumMakeId == EnumMake.OrionM42 then
        n2 *= 2.25
        v3 = (p4 + 6500) / 7500
        v5 = p4 / 5500 + 0.2295
        v6 = 1 + p4 / 6000 - 0.991
        v7 = 1 + p4 / 6000 - 1.218
        v8 = p4 / 5500 + 0.2295
    elseif enumMakeId == EnumMake.Blackbeard or enumMakeId == EnumMake.BlackWidow then
        n2 *= 3.75
        v3 = (p4 + 2700) / 6500
        v5 = p4 / 10500 + 0.085
        v6 = 1 + p4 / 12000 - 0.911
        v7 = 1 + p4 / 20500 - 0.818
        v8 = p4 / 10500 + 0.085
    elseif enumMakeId == EnumMake.Katana then
        n2 = 1
        v3 = (p4 + 9500) / 9500 - 0.1
        v5 = p4 / 3500 + 0.09
        v6 = p4 / 6200 + 0.05
        v7 = p4 / 6700 - 0.012
        v8 = p4 / 3500 + 0.09
    elseif enumMakeId == EnumMake.Samurai then
        n2 = 1
        v3 = ((p4 + 9500) / 9500 - 0.1) * 1.08
        v5 = (p4 / 3500 + 0.09) * 1.08
        v6 = (p4 / 6200 + 0.05) * 1.08
        v7 = (p4 / 6700 - 0.012) * 1.08
        v8 = (p4 / 3500 + 0.09) * 1.08
    elseif enumMakeId == EnumMake.WYNDR then
        v3 = (p4 + 1800) / 1800 + 0.3
        v5 = p4 / 6500 + 0.4
        v6 = 1 + p4 / 6500 - 0.28
        v7 = 1 + p4 / 7500 - 0.45
        v8 = p4 / 6500 + 0.4
    elseif enumMakeId == EnumMake.Carbonara then
        v3 = (p4 + 4900) / 4900 - 0.05
        v5 = p4 / 3600 + 0.04
        v6 = p4 / 4100 - 0.1
        v7 = p4 / 6200 + 0.022
        v8 = p4 / 3600 + 0.04
    elseif enumMakeId == EnumMake.Aperture then
        v3 = (p4 + 10800) / 10800 - 0.12
        v5 = p4 / 8500 + 0.22
        v6 = p4 / 9300 + 0.33
        v7 = p4 / 16500 + 0.31
        v8 = p4 / 8500 + 0.22
    elseif enumMakeId == EnumMake.SWATVan or enumMakeId == EnumMake.Sentinel then
        v3 = (p4 + 12500) / 12500 - 0.83
        v5 = p4 / 10000 + 0.205
        v6 = p4 / 13000 + 0.175
        v7 = p4 / 11500 - 0.15
        v8 = p4 / 10000 + 0.205
    elseif enumMakeId == EnumMake.Polaire then
        v3 = (p4 + 4300) / 4300 - 0.02
        v5 = p4 / 3500 + 0.235
        v6 = p4 / 6000 + 0.145
        v7 = p4 / 9500 + 0.315
        v8 = p4 / 3500 + 0.235
    elseif enumMakeId == EnumMake.Bluebird then
        v3 = (p4 + 7300) / 7300 - 0.2
        v5 = p4 / 4500 + 0.165
        v6 = p4 / 7500 + 0.145
        v7 = p4 / 10500 + 0.155
        v8 = p4 / 4500 + 0.165
    else
        v3 = (p4 + 1000) / 6000 + 0.8
        v5 = p4 / 10000 + 0.2
        n3 = 0.6
        v6 = 1 + p4 / 10000 - 0.7
        v7 = 1 + p4 / 10000 - 1
        v8 = p4 / 10000 + 0.2
    end

    local n4 = 0
    local n5 = 0

    if enumMakeId == EnumMake.TheRattler
        or enumMakeId == EnumMake.ShellClassic
        or enumMakeId == EnumMake.Bandit
        or enumMakeId == EnumMake.Longhorn
        or enumMakeId == EnumMake.Laviolette
        or enumMakeId == EnumMake.Hammerhead
        or enumMakeId == EnumMake.Delorean
        or enumMakeId == EnumMake.TowTruck then
        n4 = -0.3
        n5 = -0.3
    elseif enumMakeId == EnumMake.MCL36 or enumMakeId == EnumMake.MCL36FREE then
        n4 = 0.45
        n5 = 0.45
    elseif enumMakeId == EnumMake.Power1 then
        n4 = -0.3
        n5 = -0.3
    elseif enumMakeId == EnumMake.Blackbeard then
        n4 = -0.15
        n5 = 0
    end

    local Idle = sounds.Idle
    local playbackSpeed = v3 + n5

    if math.abs(Idle.PlaybackSpeed - playbackSpeed) > 0.001 then
        Idle.PlaybackSpeed = playbackSpeed
    end

    local OnLow = sounds.OnLow
    local onLowPlaybackSpeed = v5 + n4

    if math.abs(OnLow.PlaybackSpeed - onLowPlaybackSpeed) > 0.001 then
        OnLow.PlaybackSpeed = onLowPlaybackSpeed
    end

    local OnMid = sounds.OnMid
    local onMidPlaybackSpeed = v6 + n4

    if math.abs(OnMid.PlaybackSpeed - onMidPlaybackSpeed) > 0.001 then
        OnMid.PlaybackSpeed = onMidPlaybackSpeed
    end

    local OnHigh = sounds.OnHigh
    local onHighPlaybackSpeed = v7 + n4

    if math.abs(OnHigh.PlaybackSpeed - onHighPlaybackSpeed) > 0.001 then
        OnHigh.PlaybackSpeed = onHighPlaybackSpeed
    end

    local OffLow = sounds.OffLow
    local offLowPlaybackSpeed = v8 + n4

    if math.abs(OffLow.PlaybackSpeed - offLowPlaybackSpeed) > 0.001 then
        OffLow.PlaybackSpeed = offLowPlaybackSpeed
    end

    local v4 = p4 / 8000
    local volume = math.exp(-(-0.1 - v4) ^ 2 / 0.08000000000000002) * n2 * n3 * 1
    local onLowVolume = math.exp(-(0.3 - v4) ^ 2 / 0.020000000000000004) * n2 * 1
    local onMidVolume = math.exp(-(0.6 - v4) ^ 2 / 0.08000000000000002) * n2 * 1
    local onHighVolume = (v4 < 0.9 and math.exp(-(0.9 - v4) ^ 2 / 0.045) or 1) * n2 * 1
    local Idle2 = sounds.Idle

    if math.abs(Idle2.Volume - volume) > 0.001 then
        Idle2.Volume = volume
    end

    if p5 > 0 then
        local OnLow = sounds.OnLow

        if math.abs(OnLow.Volume - onLowVolume) > 0.001 then
            OnLow.Volume = onLowVolume
        end

        local OnMid = sounds.OnMid

        if math.abs(OnMid.Volume - onMidVolume) > 0.001 then
            OnMid.Volume = onMidVolume
        end

        local OnHigh = sounds.OnHigh

        if math.abs(OnHigh.Volume - onHighVolume) > 0.001 then
            OnHigh.Volume = onHighVolume
        end

        local OffLow = sounds.OffLow

        if math.abs(OffLow.Volume - 0) > 0.001 then
            OffLow.Volume = 0
        end
    else
        local OnLow = sounds.OnLow
        local v9 = onLowVolume * 0.5

        if math.abs(OnLow.Volume - v9) > 0.001 then
            OnLow.Volume = v9
        end

        local OnMid = sounds.OnMid
        local v10 = onMidVolume * 1

        if math.abs(OnMid.Volume - v10) > 0.001 then
            OnMid.Volume = v10
        end

        local OnHigh = sounds.OnHigh
        local v11 = onHighVolume * 1

        if math.abs(OnHigh.Volume - v11) > 0.001 then
            OnHigh.Volume = v11
        end

        local OffLow = sounds.OffLow
        local offLowVolume = onLowVolume * 0.5

        if math.abs(OffLow.Volume - offLowVolume) > 0.001 then
            OffLow.Volume = offLowVolume
        end
    end
end

local function SetRPM1(sounds, p6, _, enumMakeId, engineSoundConfig)
    local n6 = 0.2
    local volume
    local v12 = p6 / ((enumMakeId == EnumMake.Volt or enumMakeId == EnumMake.Volt4x4) and 10000
        or (enumMakeId == EnumMake.Roadster or enumMakeId == EnumMake.Stardust) and 12000 or 6000)
    local n7 = 1
    local n8 = 0

    if enumMakeId == EnumMake.DesertCrawler then
        n7 = 1.4
        n8 = 0.1
    elseif enumMakeId == EnumMake.BrickKar then
        n7 = 1.3
        n8 = 0.4
        volume = 1.4
    elseif enumMakeId == EnumMake.AdminNuke then
        n7 = 1.3
        n8 = -0.4
        volume = 1.4
    elseif enumMakeId == EnumMake.Stardust then
        n6 = 1.012
    end

    if engineSoundConfig and engineSoundConfig.idleMult then
        n6 *= engineSoundConfig.idleMult
    end

    local Idle = sounds.Idle
    local playbackSpeed = n8 + n7 * (p6 + 3000) / 8000

    if math.abs(Idle.PlaybackSpeed - playbackSpeed) > 0.001 then
        Idle.PlaybackSpeed = playbackSpeed
    end

    if not volume then
        volume = math.exp(-(1.1 - v12) ^ 2 / 0.5) * n6
    end

    local Idle2 = sounds.Idle

    if math.abs(Idle2.Volume - volume) > 0.001 then
        Idle2.Volume = volume
    end
end

local function SetRPMNew(sounds, p8, _, _, gear, engineSoundConfig)
    local v13 = gear / 6
    local v14 = p8 / 6300
    local v15 = 5 * v14
    local n9 = 0.2
    local n10 = 0.2

    if engineSoundConfig.idleMult then
        n9 *= engineSoundConfig.idleMult
    end

    if engineSoundConfig.rpmMult then
        n10 *= engineSoundConfig.rpmMult
    end

    local volume = math.exp(-(v15 - 0) ^ 2 / 8) * n9
    local onLowVolume = math.exp(-(v15 - 1.5) ^ 2 / 2) * n10
    local onMidVolume = math.exp(-(v15 - 3.25) ^ 2 / 2) * n10
    local onHighVolume = (v15 <= 5 and math.exp(-(v15 - 5) ^ 2 / 2) or 1) * n10
    local low = engineSoundConfig.low
    local mid = engineSoundConfig.mid
    local high = engineSoundConfig.high
    local v16 = 0.1 + 1.15 * ((1 + v13) * (v14 - 0.4 * v13))
    local onLowPlaybackSpeed = v16 * 2 ^ (-low / 12)
    local onMidPlaybackSpeed = v16 * 2 ^ (-mid / 12)
    local onHighPlaybackSpeed = v16 * 2 ^ (-high / 12)
    local playbackSpeed = (v16 * 0.75 + 1) * 2 ^ (-(engineSoundConfig.idle or 0) / 12)
    local Idle = sounds.Idle

    if math.abs(Idle.Volume - volume) > 0.001 then
        Idle.Volume = volume
    end

    local OnLow = sounds.OnLow

    if math.abs(OnLow.Volume - onLowVolume) > 0.001 then
        OnLow.Volume = onLowVolume
    end

    local OnMid = sounds.OnMid

    if math.abs(OnMid.Volume - onMidVolume) > 0.001 then
        OnMid.Volume = onMidVolume
    end

    local OnHigh = sounds.OnHigh

    if math.abs(OnHigh.Volume - onHighVolume) > 0.001 then
        OnHigh.Volume = onHighVolume
    end

    local Idle2 = sounds.Idle

    if math.abs(Idle2.PlaybackSpeed - playbackSpeed) > 0.001 then
        Idle2.PlaybackSpeed = playbackSpeed
    end

    local OnLow2 = sounds.OnLow

    if math.abs(OnLow2.PlaybackSpeed - onLowPlaybackSpeed) > 0.001 then
        OnLow2.PlaybackSpeed = onLowPlaybackSpeed
    end

    local OnMid2 = sounds.OnMid

    if math.abs(OnMid2.PlaybackSpeed - onMidPlaybackSpeed) > 0.001 then
        OnMid2.PlaybackSpeed = onMidPlaybackSpeed
    end

    local OnHigh2 = sounds.OnHigh

    if math.abs(OnHigh2.PlaybackSpeed - onHighPlaybackSpeed) > 0.001 then
        OnHigh2.PlaybackSpeed = onHighPlaybackSpeed
    end
end

local function SetRPM(soundType, enumMakeId, sounds, p11, p12, gear, engineSoundConfig)
    if soundType == "Electric" or soundType == "BrickKar" or soundType == "AdminNuke" or soundType == "Stardust" then
        SetRPM1(sounds, p11, p12, enumMakeId, engineSoundConfig)
    elseif engineSoundConfig then
        SetRPMNew(sounds, p11, p12, enumMakeId, gear, engineSoundConfig)
    else
        SetRPM3(sounds, p11, p12, enumMakeId)
    end
end

local function updateFanClimb(sound, p13)
    local v17 = math.clamp((SpeedometerUtils.sToH(SpeedometerUtils.studsToMi(p13)) - 120) / 80, 0, 1)

    sound.Volume = v17 * 0.4375
    sound.PlaybackSpeed = v17 * 0.3500000000000001 + 0.75
end

local function UpdateGearsAndRPM(vehicle, p14, p15, p16, p17)
    local v18 = math.abs(p15)
    local Gear = vehicle.Gear
    local LastGear = vehicle.LastGear
    local t3 = vehicle.t3
    local LastRPM = vehicle.LastRPM

    if vehicle.ManualGear then
        if vehicle._shiftUp then
            vehicle.Gear += 1
            vehicle._shiftUp = nil
        end

        if vehicle._shiftDown then
            vehicle.Gear -= 1
            vehicle._shiftDown = nil
        end

        vehicle.Gear = math.clamp(vehicle.Gear, 1, #p14 - 2)
        Gear = vehicle.Gear
    end

    local UpshiftRPM = vehicle.UpshiftRPM or 6000
    local DownshiftRPM = vehicle.DownshiftRPM or 3400
    local ShiftTime = vehicle.ShiftTime or 0.26

    if ShiftTime <= 0 then
        ShiftTime = 0.26
    end

    local SmartDownshiftBuffer = vehicle.SmartDownshiftBuffer
    local v19 = v18 / (vehicle.Wheels[1].Model.PrimaryPart.Size.Y / 2.9) * 1000 / 3600 / 0.34
    local v20

    if LastGear ~= Gear then
        v20 = p14[2 + LastGear] * (1 - t3 * t3) + p14[2 + Gear] * t3 * t3
        t3 += p17 / ShiftTime
        vehicle.t3 = t3

        if t3 >= 1 then
            vehicle.LastGear = Gear
            vehicle.t3 = 0
        end
    else
        v20 = p14[2 + Gear]
    end

    local rpmVisual = v19 * p14[1] * v20 * 60 / 6.283185307179586
    local lastRPM = v19 * p14[1] * p14[2 + Gear] * 60 / 6.283185307179586
    local v21 = v19 * p14[1] * p14[1 + Gear] * 60 / 6.283185307179586
    local v22 = lastRPM - LastRPM

    if not vehicle.NoGears and not vehicle.ManualGear then
        if p15 < 0 then
            if v22 > 0 and UpshiftRPM < lastRPM then
                if Gear < #p14 - 2 then
                    vehicle.Gear = Gear + 1

                    if vehicle.onGearShift then
                        vehicle:onGearShift(vehicle.Gear, Gear)
                    end
                elseif p16 == 1 and SmartDownshiftBuffer then
                    if v21 < UpshiftRPM - SmartDownshiftBuffer and Gear > 1 and p14[1 + Gear] > p14[2 + Gear]
                        or (p16 ~= 1 or not SmartDownshiftBuffer) and v22 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                        vehicle.Gear = Gear - 1

                        if vehicle.onGearShift then
                            vehicle:onGearShift(vehicle.Gear, Gear)
                        end
                    end
                elseif p16 == 1 then
                    if not SmartDownshiftBuffer and v22 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                        vehicle.Gear = Gear - 1

                        if vehicle.onGearShift then
                            vehicle:onGearShift(vehicle.Gear, Gear)
                        end
                    end
                elseif v22 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                    vehicle.Gear = Gear - 1

                    if vehicle.onGearShift then
                        vehicle:onGearShift(vehicle.Gear, Gear)
                    end
                end
            elseif p16 == 1 then
                if SmartDownshiftBuffer
                    and v21 < UpshiftRPM - SmartDownshiftBuffer
                    and Gear > 1
                    and p14[1 + Gear] > p14[2 + Gear]
                    or (p16 ~= 1 or not SmartDownshiftBuffer) and v22 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                    vehicle.Gear = Gear - 1

                    if vehicle.onGearShift then
                        vehicle:onGearShift(vehicle.Gear, Gear)
                    end
                end
            elseif (p16 ~= 1 or not SmartDownshiftBuffer) and v22 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                vehicle.Gear = Gear - 1

                if vehicle.onGearShift then
                    vehicle:onGearShift(vehicle.Gear, Gear)
                end
            end
        elseif p16 == 1 and SmartDownshiftBuffer then
            if v21 < UpshiftRPM - SmartDownshiftBuffer and Gear > 1 and p14[1 + Gear] > p14[2 + Gear]
                or (p16 ~= 1 or not SmartDownshiftBuffer) and v22 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                vehicle.Gear = Gear - 1

                if vehicle.onGearShift then
                    vehicle:onGearShift(vehicle.Gear, Gear)
                end
            end
        elseif p16 == 1 then
            if not SmartDownshiftBuffer and v22 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                vehicle.Gear = Gear - 1

                if vehicle.onGearShift then
                    vehicle:onGearShift(vehicle.Gear, Gear)
                end
            end
        elseif v22 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
            vehicle.Gear = Gear - 1

            if vehicle.onGearShift then
                vehicle:onGearShift(vehicle.Gear, Gear)
            end
        end
    end

    local v23 = rpmVisual

    if p15 > 0 and vehicle.ReverseRPMPitchMult then
        v23 *= vehicle.ReverseRPMPitchMult
    end

    SetRPM(vehicle.SoundType, vehicle.EnumMakeId, vehicle.Sounds, v23, p16, Gear, vehicle.engineSoundConfig)

    if vehicle.Sounds.FanClimb then
        local FanClimb = vehicle.Sounds.FanClimb
        local v24 = -p15
        local v25 = math.clamp((SpeedometerUtils.sToH(SpeedometerUtils.studsToMi(v24)) - 120) / 80, 0, 1)

        FanClimb.Volume = v25 * 0.4375
        FanClimb.PlaybackSpeed = v25 * 0.3500000000000001 + 0.75
    end

    vehicle.rpmVisual = rpmVisual
    vehicle.rpmVisualMax = 7000
    vehicle.LastRPM = lastRPM

    if vehicle.ManualGear then
        local _rpmLimit = vehicle._rpmLimit or 6000

        vehicle._rpmLimitMult = if lastRPM <= _rpmLimit then 1 else math.clamp(_rpmLimit / lastRPM, 0, 1)
    end

    if vehicle.turboIntakeSound then
        local v26 = math.clamp(vehicle.rpmVisual / vehicle.rpmVisualMax, 0, 1) ^ 3

        if p16 <= 0 then
            v26 = 0
        end

        local v27 = v26 * vehicle.maxTurboIntakeSoundVolume

        vehicle.turboIntakeSound.Volume = vehicle.turboIntakeSound.Volume + (v27 - vehicle.turboIntakeSound.Volume) * 0.1

        if Gear < vehicle.Gear and vehicle.turboBlowOff then
            vehicle.turboBlowOff.PlaybackSpeed = 1 + (math.random() * 0.15 - 0.075)
            vehicle.turboBlowOff:Play()
        end
    end

    return Gear, v20
end

local function updateFOV(vehicle)
    local LastFakeGear = vehicle.LastFakeGear or 1
    local speed = vehicle.Model.Engine.AssemblyLinearVelocity.Magnitude
    local v28 = LastFakeGear ^ 0.5 * (speed / 120)

    if v28 ~= v28 then
        v28 = 0
    end

    local v29 = math.clamp(v28, 0, 3)
    local v30 = (v29 < 0.825155 and v29 * v29 * v29 or 1 - math.exp(-v29)) * 30 + 70
    local FieldOfView = CurrentCamera.FieldOfView

    CurrentCamera.FieldOfView = FieldOfView + (v30 - FieldOfView) * 0.7
end

local AlexChassis = {}
local t5 = { 0, 0, 0, 0, 0, 0 }
local handBrake = false
local v1 = false
local v2 = false
local PoliceLights = false

local function GetMass(instance)
    local total = 0

    for _, descendant in ipairs(instance:GetDescendants()) do
        if descendant:IsA("BasePart") then
            total += descendant:GetMass()
        end
    end

    return total
end

function AlexChassis.setForward(forward)
    t5[1] = if forward then 1 else 0
end

function AlexChassis.setBackward(backward)
    t5[3] = if backward then 1 else 0
end

function AlexChassis.onGearShift(vehicle, gear, p18)
    if vehicle.EnumMakeId == EnumMake.Venom
        or vehicle.EnumMakeId == EnumMake.Polaire
        or vehicle.EnumMakeId == EnumMake.Samurai then
        Audio.ObjectLocal(vehicle.Model.PrimaryPart, 18128231812, {
            Volume = 0.5,
            Pitch = 1
        })

        local Model = vehicle.Model
        local Color

        if vehicle.EnumMakeId == EnumMake.Samurai then
            local Body = Model.Model:FindFirstChild("Body")

            if Body then
                Color = Body.Color

                local v31 = Body:GetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME)
                    and Body:FindFirstChild("HyperChromeTop")

                if v31 then
                    local _Color3 = v31.Color3

                    Color = Color3.new(math.min(_Color3.R, 1), math.min(_Color3.G, 1), (math.min(_Color3.B, 1)))
                end
            end
        end

        for _, child in Model.Model.Metal:GetChildren() do
            if child:IsA("Attachment") then
                local ParticleEmitter = child:FindFirstChildWhichIsA("ParticleEmitter")

                if ParticleEmitter then
                    if Color then
                        ParticleEmitter.Color = ColorSequence.new(Color)
                    end

                    ParticleEmitter:Emit(3)
                end
            end
        end
    end

    local GearShiftRemote = vehicle.Model:FindFirstChild("GearShiftRemote")

    if GearShiftRemote then
        GearShiftRemote:FireServer(gear, p18)
    end
end

function AlexChassis.toggleSirens()
    PoliceLights = not PoliceLights
    -- decoded: "jf0zgtjm"
    remote:FireServer(
        "j" .. ("slra0fcib"):sub(5, 6):reverse() .. "" .. "" .. ("nzxb"):sub(2, 2):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("zgd8d"):sub(2, 2):reverse():reverse():reverse() .. "" .. "" .. ("mjtv"):sub(2, 3):reverse() .. "" .. "m",
        "PoliceLights",
        PoliceLights
    )
end

function AlexChassis.toggleHeadlights()
    -- decoded: "jf0zgtjm"
    remote:FireServer("j" .. ("z0vutgz0fq5s4"):sub(5, 9):reverse():reverse():reverse() .. "" .. "jm", "Lights")
end

function AlexChassis.setHandbrakeEnabled(handBrake2)
    handBrake = handBrake2
    ChassisShared.HandBrake = handBrake2
end

function AlexChassis.DriveToPosition(vehicle, driveToPosition, p19)
    p19 = p19 or {}
    vehicle.DriveToPosition = driveToPosition
    vehicle.DriveToPositionArrivalRadius = p19.arrivalRadius or 4
    vehicle.DriveToPositionOnReached = p19.onReached
    vehicle.DriveToPositionMaxSpeed = p19.maxSpeed
end

function AlexChassis.StopDriveToPosition(vehicle)
    vehicle.DriveToPosition = nil
    vehicle.DriveToPositionOnReached = nil
    vehicle.DriveToPositionMaxSpeed = nil
end

function AlexChassis.runAction(p20)
    if p20 then
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

        if LocalVehiclePacket.Make == "Firetruck" then
            -- decoded: "jf0zgtjm"
            remote:FireServer(
                "j" .. ("mbpz0fp"):sub(4, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "gtjm",
                "FiretruckWater",
                true
            )
        elseif LocalVehiclePacket.Make == "TheAgent" then
            AlexChassis.AttemptFireMissile(LocalVehiclePacket)
        else
            if p20 == "Jump" then
                if LocalVehiclePacket.AreTiresPopped
                    or VehicleKickflip.isActive(LocalVehiclePacket)
                    or LocalPlayer:GetAttribute(DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME) then
                    return
                end

                local v32 = VehicleKickflip.tryStart(LocalVehiclePacket, t5[2] - t5[4])

                if v32 then
                    VehicleUtils.vehicleEffect("Jump", LocalVehiclePacket.Model)
                    -- decoded: "jf0zgtjm"
                    remote:FireServer(
                        "j" .. "" .. ("atgz0fix"):sub(2, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "jm",
                        "Jump",
                        v32
                    )
                    LocalVehiclePacket._lastJumpAt = os.clock()

                    return true
                end

                local Engine = LocalVehiclePacket.Model.Engine
                local v33 = math.abs((Engine.Velocity:Dot(Engine.CFrame.LookVector)))
                local v34 = SpeedometerUtils.sToH(SpeedometerUtils.studsToMi(v33))
                local launchSpeed = VehicleKickflip.getLaunchSpeed(VehicleKickflip.getConfig(LocalVehiclePacket), v34)

                Engine:ApplyImpulse(Vector3.new(0, launchSpeed, 0) * Engine.AssemblyMass)
                VehicleUtils.vehicleEffect("Jump", LocalVehiclePacket.Model)
                -- decoded: "jf0zgtjm"
                remote:FireServer(
                    "j" .. ("t1y0fq9is"):sub(4, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("mfzjixr"):sub(3, 3):reverse() .. "" .. "" .. ("kv5tgcg"):sub(4, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("l2jodbx"):sub(3, 3):reverse():reverse():reverse() .. "" .. "m",
                    "Jump"
                )
                LocalVehiclePacket._lastJumpAt = os.clock()

                return true
            end

            remote:FireServer("jf0zgtjm", "Action")
        end
    elseif ChassisShared.VehicleMake == "Firetruck" then
        -- decoded: "jf0zgtjm"
        remote:FireServer(
            "j" .. ("utsxft"):sub(5, 5):reverse() .. "" .. "" .. ("w52ez0co"):sub(5, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("i122gtur"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("mujts"):sub(3, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "m",
            "FiretruckWater",
            false
        )
    end
end

local function getTransparencyPredicateForHumanoid(humanoid)
    assert(humanoid, "missing humanoid")

    local Parent = humanoid.Parent and humanoid.Parent:FindFirstChild("JetPack")

    return function(p21)
        if Parent and p21:IsDescendantOf(Parent) then
            return false
        end

        if p21.Parent ~= humanoid.Parent then
            return true
        end

        local Limb = humanoid:GetLimb(p21)

        if Limb ~= Enum.Limb.LeftArm and Limb ~= Enum.Limb.RightArm then
            return true
        end

        return false
    end
end

local function getGapCamAttachment(instance)
    local SpoilerPart = instance:FindFirstChild("SpoilerPart")

    if SpoilerPart == nil or not SpoilerPart:GetAttribute("GapCam") then
        return nil
    end

    return SpoilerPart:FindFirstChild("CamAttachment", true)
end

local function getLockedInsideCameraCFrame(vehicle)
    local Model = vehicle.Model

    if vehicle.InsideCameraLockMode == "gap" then
        local SpoilerPart = Model:FindFirstChild("SpoilerPart")
        local CamAttachment = if SpoilerPart == nil or not SpoilerPart:GetAttribute("GapCam") then nil else SpoilerPart:FindFirstChild("CamAttachment", true)

        if CamAttachment then
            return CamAttachment.WorldCFrame
        end
    end

    local InsideCamera = Model:FindFirstChild("InsideCamera")

    return if InsideCamera then InsideCamera.CFrame else nil
end

function AlexChassis.unlockInsideCamera(vehicle)
    vehicle = vehicle or VehicleUtils.GetLocalVehiclePacket()

    if not vehicle or not vehicle.IsCameraLocked then
        return
    end

    AlexChassis.UnlockCamera(vehicle)
    vehicle.InsideCameraLockMode = nil

    local Character = LocalPlayer.Character

    if Character then
        local Humanoid = Character:FindFirstChild("Humanoid")
        local popInvisible = CharacterUtils.popInvisible

        assert(Humanoid, "missing humanoid")

        local Parent = Humanoid.Parent and Humanoid.Parent:FindFirstChild("JetPack")

        popInvisible(Character, function(p21)
            if Parent and p21:IsDescendantOf(Parent) then
                return false
            end

            if p21.Parent ~= Humanoid.Parent then
                return true
            end

            local Limb = Humanoid:GetLimb(p21)

            if Limb ~= Enum.Limb.LeftArm and Limb ~= Enum.Limb.RightArm then
                return true
            end

            return false
        end)
    end
end

function AlexChassis.toggleInsideCamera(vehicle)
    vehicle = vehicle or VehicleUtils.GetLocalVehiclePacket()

    if not vehicle or vehicle.Passenger then
        return
    end

    if vehicle.IsCameraLocked then
        if (vehicle.InsideCameraLockMode or "inside") == "inside" then
            local SpoilerPart = vehicle.Model:FindFirstChild("SpoilerPart")

            if if SpoilerPart == nil or not SpoilerPart:GetAttribute("GapCam") then nil else SpoilerPart:FindFirstChild("CamAttachment", true) then
                vehicle.InsideCameraLockMode = "gap"

                return
            end
        end

        AlexChassis.unlockInsideCamera(vehicle)
    elseif not LocalPlayer:GetAttribute(DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME) then
        AlexChassis.LockCamera(vehicle)

        local Character = LocalPlayer.Character

        if Character then
            local Humanoid = Character:FindFirstChild("Humanoid")
            local setInvisible = CharacterUtils.setInvisible

            assert(Humanoid, "missing humanoid")

            local Parent = Humanoid.Parent and Humanoid.Parent:FindFirstChild("JetPack")

            setInvisible(Character, function(p21)
                if Parent and p21:IsDescendantOf(Parent) then
                    return false
                end

                if p21.Parent ~= Humanoid.Parent then
                    return true
                end

                local Limb = Humanoid:GetLimb(p21)

                if Limb ~= Enum.Limb.LeftArm and Limb ~= Enum.Limb.RightArm then
                    return true
                end

                return false
            end)
        end
    end
end

function AlexChassis.init(p22)
    ScreenGui = p22.ScreenGui
end

function AlexChassis.SetGravity(vehicle, gravity)
    local v35 = vehicle.Model:FindFirstChild("Engine").AssemblyMass * 9.81 * 20
    local v36 = 1 - gravity / 196.20000000000002

    if v35 ~= v35 then
        v35 = 0
    end

    if v36 ~= v36 then
        v36 = 0
    end

    vehicle.gravityOffset = v35 * v36
end

function AlexChassis.VehicleEnter(vehicle)
    local Passenger = vehicle.Passenger
    local Character = LocalPlayer.Character
    local Humanoid = Character.Humanoid
    local seatMaid = vehicle.seatMaid

    seatMaid:GiveTask(function()
        if not Character then
            return
        end

        local Head = Character:FindFirstChild("Head")

        if Head then
            local Decal = Head:FindFirstChildOfClass("Decal")

            if Decal then
                Decal.Transparency = 0
            end
        end
    end)
    seatMaid:GiveTask(RunService.Heartbeat:Connect(function()
        updateFOV(vehicle)
    end))
    vehicle.EnumMakeId = EnumMake[vehicle.Make]

    local v37 = true

    if vehicle.EnumMakeId == EnumMake.ATV or vehicle.EnumMakeId == EnumMake.Volt then
        vehicle.NoLook = true
    elseif vehicle.Seat:FindFirstChild("Turret") then
        v37 = false
        task.delay(0.1, function()
            for _, playingAnimationTrack in ipairs(Humanoid:GetPlayingAnimationTracks()) do
                playingAnimationTrack:Stop()
            end

            local idleTrack = CharacterAnim.getIdleTrack()

            idleTrack:Play()
            seatMaid:GiveTask(function()
                idleTrack:Stop()
            end)
        end)
    end

    if v37 then
        local carSitTrack = CharacterAnim.getCarSitTrack()

        carSitTrack:Play()
        seatMaid:GiveTask(function()
            carSitTrack:Stop()
        end)
    end

    local Steer = vehicle.Model:FindFirstChild("Steer")

    if Steer then
        local Offset = Steer:FindFirstChild("Offset")

        if Offset then
            vehicle.SteerOffset = Offset.Value
        end
    end

    local Model = vehicle.Model

    if not vehicle.Seat:FindFirstChild("Visible") then
        local Head = Character:FindFirstChild("Head")

        if Head then
            local Decal = Head:FindFirstChildOfClass("Decal")

            if Decal then
                Decal.Transparency = 1
            end
        end
    end

    ChassisShared.VehicleMake = vehicle.Make

    if Passenger then
        return
    end

    t5 = { 0, 0, 0, 0, 0, 0 }
    handBrake = false
    v1 = false
    ChassisShared.HandBrake = false
    v2 = false

    local Engine = Model.Engine

    PoliceLights = vehicle.PoliceLights
    AlexChassis.SetGravity(vehicle, 100)

    local Rotate = ChassisAngularVelocity.new(Engine, "Rotate")

    Rotate.AngularVelocity = Vector3.new(0, 0, 0)
    Rotate.MaxTorque = new2(vehicle.Mass, (1/0), vehicle.Mass)
    vehicle.Rotate = Rotate
    vehicle.Traction = 1
    vehicle.LastForward = 0
    vehicle.RotY = 0
    vehicle.LastDrift = 0
    vehicle.vHeading = 0
    vehicle.vGrass = 0
    vehicle.vAsphalt = 0
    vehicle.vSandstone = 0
    vehicle.Gear = 1
    vehicle.LastGear = 1
    vehicle.LastRPM = 0
    vehicle.t3 = 0
    vehicle.AreTiresPopped = false
    vehicle.PopTires = AlexChassis.PopTires
    vehicle._flagBrakelightsEnabled = false
    vehicle._flagHeadlightsEnabled = false

    if vehicle.Make ~= "Volt" then
        vehicle.IK = R15IKv2.BuildPacketArms(Character)
    end

    if vehicle.Make == "TheRattler" then
        vehicle.SpringEngineRattle = Spring.new(Vector3.new(), Vector3.new(), 0.6, 30)
        vehicle.SpringEngineFlaps = Spring.new(0, 0, 0.8, 15)
        vehicle.LastEngineRattle = os.clock()
        vehicle.RattleFire = {}
        vehicle.RattleSmoke = {}

        for _, child in ipairs(Model.Preset.RattlerEngine.EngineGold:GetChildren()) do
            if child:IsA("Attachment") then
                table.insert(vehicle.RattleFire, child.Fire)
                table.insert(vehicle.RattleSmoke, child.Smoke)
                child.Fire.Enabled = false
                child.Smoke.Enabled = false
            end
        end
    elseif vehicle.Make == "Blackbeard" then
        vehicle.LastEngineRattle = os.clock()
        vehicle.RattleMotors = {}
        vehicle.SpringEngineRattle = Spring.new(Vector3.new(), Vector3.new(), 0.6, 30)
        vehicle.RattleParticles = {}

        for _, child in Model.Preset.RattlerEngine:GetChildren() do
            local Motor = child:FindFirstChildOfClass("Motor")

            if Motor and Motor.Name:match("Engine$") then
                table.insert(vehicle.RattleMotors, {
                    motor = Motor
                })
            end
        end

        for _, child in Model.Preset.RattlerEngine.SecondBody:GetChildren() do
            if child:IsA("Attachment") then
                local ParticleEmitter = child:FindFirstChildWhichIsA("ParticleEmitter")

                if ParticleEmitter then
                    table.insert(vehicle.RattleParticles, ParticleEmitter)
                    ParticleEmitter.Enabled = false
                end
            end
        end
    elseif vehicle.Make == "Shogun" then
        vehicle.LastEngineRattle = os.clock()
        vehicle.RattleMotors = {}
        vehicle.SpringEngineRattle = Spring.new(Vector3.new(), Vector3.new(), 0.6, 30)

        for _, child in Model.Preset.RattlerEngine:GetChildren() do
            local Motor = child:FindFirstChildOfClass("Motor")

            if Motor and Motor.Name:match("Engine$") then
                table.insert(vehicle.RattleMotors, {
                    motor = Motor
                })
            end
        end

        vehicle.RattleParticles = {}

        for _, descendant in Model.Model:FindFirstChild("SecondBody"):GetDescendants() do
            if descendant:IsA("ParticleEmitter") then
                table.insert(vehicle.RattleParticles, descendant)
                descendant.Enabled = false
            end
        end

        vehicle.BrakeTrails = {}

        for _, child in Model.Model:FindFirstChild("BrakelightGlass"):GetChildren() do
            if child:IsA("Trail") then
                table.insert(vehicle.BrakeTrails, child)
                child.Enabled = false
            end
        end
    elseif vehicle.Make == "BlackWidow" or vehicle.Make == "Renesis" then
        vehicle.LastEngineRattle = os.clock()
        vehicle.RattleMotors = {}
        vehicle.SpringEngineRattle = Spring.new(Vector3.new(), Vector3.new(), 0.6, 30)

        for _, child in Model.Preset.RattlerEngine:GetChildren() do
            local Motor = child:FindFirstChildOfClass("Motor")

            if Motor and Motor.Name:match("Engine$") then
                table.insert(vehicle.RattleMotors, {
                    motor = Motor
                })
            end
        end

        vehicle.RattleParticles = {}

        for _, particleEmitter in Model.Preset.RattlerEngine.Metal:QueryDescendants("ParticleEmitter") do
            table.insert(vehicle.RattleParticles, particleEmitter)
            particleEmitter.Enabled = false
        end
    elseif vehicle.Make == "Bluebird" then
        vehicle.SpringEngineRattle = Spring.new(Vector3.new(), Vector3.new(), 0.6, 30)
        vehicle.SpringEngineFlaps = Spring.new(0, 0, 0.8, 15)
        vehicle.LastEngineRattle = os.clock()
        vehicle.RattleFire = {}

        for _, child in ipairs(Model.Preset.RattlerEngine.EngineMetal:GetChildren()) do
            if child:IsA("Attachment") then
                local Fire = child:FindFirstChild("Fire")

                if Fire then
                    table.insert(vehicle.RattleFire, Fire)
                    Fire.Enabled = false
                end
            end
        end

        vehicle.BluebirdSupercharger = Audio.ObjectLocal(Model.Engine, 78492749956905, {
            Volume = 0,
            Looped = true,
            RollOffMaxDistance = 352
        })
        seatMaid:GiveTask(function()
            if vehicle.BluebirdSupercharger then
                vehicle.BluebirdSupercharger:Destroy()
            end
        end)
    elseif vehicle.Make == "JBX0031" then
        vehicle.ThrusterFlames = true
        AlexChassis.UpdateThrusterFlames(Model, 0, 0, 0, {
            vehicleEnter = true
        })
    elseif vehicle.Make == "Velociraptor" then
        local CaveFire = Model.Model:FindFirstChild("CaveFire")

        if CaveFire then
            vehicle.CaveFireGlow = CaveFire
            vehicle.CaveFireGlowAlpha = 0
            vehicle.RattleParticles = {}

            for _, child in CaveFire:GetChildren() do
                if child:IsA("Attachment") then
                    for _, child in child:GetChildren() do
                        if child:IsA("ParticleEmitter") then
                            table.insert(vehicle.RattleParticles, child)
                            child.Enabled = false
                        end
                    end
                end
            end
        end
    elseif vehicle.Make == "Wedge"
        or vehicle.Make == "Manta"
        or vehicle.Make == "Katana"
        or vehicle.Make == "WYNDR"
        or vehicle.Make == "Polaire"
        or vehicle.Make == "Samurai"
        or vehicle.Make == "Gromitt" then
        local sound = Audio.ObjectLocal(Model.Engine, 132884974895700, {
            Volume = 0,
            Looped = true,
            RollOffMinDistance = 16,
            RollOffMaxDistance = 512,
            RollOffMode = Enum.RollOffMode.InverseTapered
        })

        vehicle.maxTurboIntakeSoundVolume = 0.2

        if vehicle.Make == "Manta" or vehicle.Make == "Polaire" or vehicle.Make == "Samurai" then
            vehicle.maxTurboIntakeSoundVolume = 0.1
        elseif vehicle.Make == "Gromitt" then
            vehicle.maxTurboIntakeSoundVolume = 0.05
        end

        local sound2 = Audio.ObjectLocal(Model.Engine, 118282536530342, {
            Volume = 0.2,
            DoNotPlay = true,
            RollOffMinDistance = 16,
            RollOffMaxDistance = 512,
            RollOffMode = Enum.RollOffMode.InverseTapered
        })

        vehicle.turboIntakeSound = sound
        vehicle.turboBlowOff = sound2
        seatMaid:GiveTask(function()
            sound:Destroy()
            sound2:Destroy()
        end)
    end

    if vehicle.Make == "Renesis" then
        vehicle.BrakeTrails = {}

        local Brakelights = Model.Model:FindFirstChild("Brakelights")

        if Brakelights then
            for _, child in Brakelights:GetChildren() do
                if child:IsA("Trail") then
                    table.insert(vehicle.BrakeTrails, child)
                    child.Enabled = false
                end
            end
        end

        local sound3 = Audio.ObjectLocal(Model.Engine, 132884974895700, {
            Volume = 0,
            Looped = true,
            RollOffMinDistance = 16,
            RollOffMaxDistance = 512,
            RollOffMode = Enum.RollOffMode.InverseTapered
        })

        vehicle.maxTurboIntakeSoundVolume = 0.1

        local sound4 = Audio.ObjectLocal(Model.Engine, 118282536530342, {
            Volume = 0.2,
            DoNotPlay = true,
            RollOffMinDistance = 16,
            RollOffMaxDistance = 512,
            RollOffMode = Enum.RollOffMode.InverseTapered
        })

        vehicle.turboIntakeSound = sound3
        vehicle.turboBlowOff = sound4
        seatMaid:GiveTask(function()
            sound3:Destroy()
            sound4:Destroy()
        end)
    end

    vehicle.Sounds.DriftSqueal.Volume = 0

    for _, sound5 in pairs(vehicle.Sounds) do
        if not sound5.IsPlaying then
            sound5:Play()
        end
    end

    vehicle.setForward = AlexChassis.setForward
    vehicle.setBackward = AlexChassis.setBackward
    vehicle.onGearShift = AlexChassis.onGearShift
    raycastParams.IgnoreWater = vehicle.EnumMakeId ~= EnumMake.Delorean and vehicle.EnumMakeId ~= EnumMake.Blackbeard
end

function AlexChassis.VehicleLeave(vehicle)
    local Passenger = vehicle.Passenger

    CurrentCamera.FieldOfView = 70

    if vehicle.Sounds then
        local Outside = t4.Outside

        for key, value in next, t2 do
            for _, v38 in next, value do
                t1[key][v38] = Outside[key][v38]
            end
        end

        for _, sound in pairs(vehicle.Sounds) do
            sound.Volume = 0
        end

        vehicle.Sounds.DriftSqueal:Stop()
    end

    AlexChassis.unlockInsideCamera(vehicle)

    if Passenger then
        return
    end

    vehicle.Rotate:Destroy()
    vehicle.Lift.Force = Vector3.new(0, 0, 0)

    for _, engineThruster in vehicle.EngineThrusters do
        engineThruster.Drive.Force = Vector3.new(0, 0, 0)
        engineThruster.Friction.Force = Vector3.new(0, 0, 0)
    end

    vehicle.IK = nil

    for _, wheel in vehicle.Wheels do
        wheel.Thruster.Force = Vector3.new(0, 0, 0)
    end

    if vehicle.RattleSmoke then
        for _, value in vehicle.RattleSmoke do
            value.Enabled = false
        end
    end

    if vehicle.RattleFire then
        for _, value in vehicle.RattleFire do
            value.Enabled = false
        end
    end

    if vehicle.RattleParticles then
        for _, rattleParticle in vehicle.RattleParticles do
            rattleParticle.Enabled = false
        end
    end

    if vehicle.ThrusterFlames then
        AlexChassis.UpdateThrusterFlames(vehicle.Model, 0, 0, 0, {
            vehicleLeave = true
        })
    end

    if vehicle.CaveFireGlow then
        vehicle.CaveFireGlowAlpha = 0
        vehicle.CaveFireGlow.Color = start
    end

    if vehicle.BrakeTrails then
        for _, brakeTrail in vehicle.BrakeTrails do
            brakeTrail.Enabled = false
        end
    end

    VehicleUtils.setBrakelightsEnabled(vehicle.Model, false)

    local Parent = vehicle.Model.Parent and vehicle.Model.Preset:FindFirstChild("Rudder")

    if Parent then
        DoorUtils.setPctOpen(Parent, 0.5)
    end

    if vehicle._haptic then
        vehicle._haptic:Destroy()
        vehicle._haptic = nil
    end
end

local color = Color3.fromRGB(204, 142, 105)
local color2 = Color3.fromRGB(68, 54, 43)
local t6 = {}

local function getThrusterLightsState(vehicle)
    local thrusterLightsState = t6[vehicle]

    if not thrusterLightsState then
        thrusterLightsState = {
            part = nil,
            activeTween = nil,
            isOn = false,
            hotUntil = 0
        }
        t6[vehicle] = thrusterLightsState
    end

    if thrusterLightsState.part ~= nil and thrusterLightsState.part.Parent ~= nil then
        return thrusterLightsState
    end

    local ThrusterLights = vehicle.Model:FindFirstChild("ThrusterLights")

    if ThrusterLights and ThrusterLights:IsA("BasePart") then
        thrusterLightsState.part = ThrusterLights
    else
        thrusterLightsState.part = nil
    end

    return thrusterLightsState
end

local function setThrusterLightsEnabled(vehicle, isOn)
    local thrusterLightsState = getThrusterLightsState(vehicle)
    local part = thrusterLightsState.part

    if not part or thrusterLightsState.isOn == isOn then
        return
    end

    if thrusterLightsState.activeTween then
        thrusterLightsState.activeTween:Cancel()
        thrusterLightsState.activeTween = nil
    end

    thrusterLightsState.isOn = isOn
    thrusterLightsState.activeTween = TweenService:Create(
        part,
        TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            Color = isOn and color or color2
        }
    )
    thrusterLightsState.activeTween:Play()
end

local t7 = {}

function AlexChassis.UpdateThrusterFlames(vehicle, p23, p24, p25, p26)
    p26 = p26 or {}

    local t11 = t7[vehicle]

    if not t11 then
        local Thrusters = vehicle.Model:FindFirstChild("Thrusters")

        if not Thrusters then
            return 0
        end

        local CenterAttachment = Thrusters:FindFirstChild("CenterAttachment")
        local RightAttachment = Thrusters:FindFirstChild("RightAttachment")
        local LeftAttachment = Thrusters:FindFirstChild("LeftAttachment")

        if not (CenterAttachment and RightAttachment) or not LeftAttachment then
            return 0
        end

        local Flame = CenterAttachment:FindFirstChild("Flame")
        local Flame2 = RightAttachment:FindFirstChild("Flame")
        local Flame3 = LeftAttachment:FindFirstChild("Flame")

        if not (Flame and Flame2) or not Flame3 then
            return 0
        end

        t11 = {
            thrusters = Thrusters,
            centerFlame = Flame,
            rightFlame = Flame2,
            leftFlame = Flame3,
            thrusterSound = Thrusters:FindFirstChild("ThrusterSound")
        }
        t7[vehicle] = t11
    end

    local centerFlame = t11.centerFlame
    local rightFlame = t11.rightFlame
    local leftFlame = t11.leftFlame
    local total = 0
    local v39, v40, v41

    if p24 > 0 or p26.client and t5[2] > 0 then
        v40 = true
        total += 1
    end

    if p24 < 0 or p26.client and t5[4] > 0 then
        v41 = true
        total += 1
    end

    if p23 > 0 then
        v39 = true
        total += 1
    elseif p25 < 1 and p25 > -1 then
        v41 = nil
        v40 = nil
        total = 0
    end

    centerFlame.Enabled = v39 == true

    if p23 > 0 or p25 < 0 then
        rightFlame.Enabled = v41 == true
        leftFlame.Enabled = v40 == true
    else
        rightFlame.Enabled = v40 == true
        leftFlame.Enabled = v41 == true
    end

    local thrusterSound = t11.thrusterSound

    if thrusterSound then
        local volume = if total > 0 then 0.175 else 0

        if math.abs(thrusterSound.Volume - volume) > 0.001 then
            thrusterSound.Volume = volume
        end

        local playbackSpeed = (total - 1) * 0.1 + 0.7

        if math.abs(thrusterSound.PlaybackSpeed - playbackSpeed) > 0.001 then
            thrusterSound.PlaybackSpeed = playbackSpeed
        end
    end

    local thrusterLightsState = getThrusterLightsState(vehicle)

    if p26.vehicleLeave then
        t7[vehicle] = nil
        thrusterLightsState.hotUntil = 0
        setThrusterLightsEnabled(vehicle, false)
        task.delay(0.25, function()
            if t6[vehicle] == thrusterLightsState and not thrusterLightsState.isOn then
                t6[vehicle] = nil
            end
        end)

        return total
    end

    if p26.vehicleEnter then
        thrusterLightsState.hotUntil = os.clock() + 2.5
        setThrusterLightsEnabled(vehicle, true)
    else
        local now = os.clock()

        if total > 0 then
            thrusterLightsState.hotUntil = now + 2.5
        end

        setThrusterLightsEnabled(vehicle, total > 0 or now < thrusterLightsState.hotUntil)
    end

    return total
end

function AlexChassis.UpdateWheelLowQuality(_, p28, p29, p30)
    local Engine = p29.Engine
    local _CFrame = Engine.CFrame
    local Part = p29.Part
    local _CFrame2 = Part.CFrame
    local v42 = _CFrame:ToObjectSpace(_CFrame2)
    local lateralRotateOffset = p29.lateralRotateOffset or 0
    local lateralOffset = p29.lateralOffset or 0
    local v43 = if v42.X > 0 then 1 else -1
    local cframe2 = CFrame.new(lateralRotateOffset * v43, 0, 0)

    _CFrame2 *= CFrame.new(lateralOffset * v43, 0, 0)

    local cframe = _CFrame2 * cframe2
    local p = cframe.p
    local Motor = Part.Motor
    local raycastResult = workspace:Raycast(p, cframe:VectorToWorldSpace(Vector3.new(0, -1, 0)) * p28, raycastParams2)
    local Position = if raycastResult then raycastResult.Position else nil
    local v44 = if Position then (Position - p).magnitude else p28
    local v45 = -min(v44, p28) + Motor.Part0.Size.Y * 0.5
    local cframe3 = new(0, v45, 0)

    if v42.Z < 0 then
        cframe3 *= Angles(0, Engine.AssemblyAngularVelocity.Y * 0.5, 0)
    end

    Motor.C1 = cframe3 * cframe2 * Angles(p30, 0, 0)

    local BridgeMotor = Part:FindFirstChild("BridgeMotor")

    if BridgeMotor then
        local bridgeXOffset = p29.bridgeXOffset or 0
        local bridgeYOffset = p29.bridgeYOffset or 0
        local bridgeLocalYOffset = p29.bridgeLocalYOffset or 0

        BridgeMotor.C1 = CFrame.new(bridgeXOffset * v43, bridgeYOffset + bridgeLocalYOffset, 0) * CFrame.lookAt(
            Vector3.new(0, 0, 0),
            (Vector3.new(v42.X, v45 - bridgeLocalYOffset, 0))
        )
    end
end

function AlexChassis.UpdateSoundLowQuality(vehicle, p31, p32)
    if vehicle.EnumMakeId == nil then
        vehicle.EnumMakeId = EnumMake[vehicle.Make]
    end

    UpdateGearsAndRPM(vehicle, p31, p32.Z, -math.sign(p32.Z), 0.016666666666666666)
end

local function IsNaN(p33)
    return p33 ~= p33
end

local function UpdateThruster(vehicle, wheel, engineThruster, p34)
    local Part = wheel.Part
    local Engine = wheel.Engine
    local _CFrame = Engine.CFrame
    local _CFrame2 = Part.CFrame
    local v46 = _CFrame:ToObjectSpace(_CFrame2)
    local lateralRotateOffset = wheel.lateralRotateOffset or 0
    local lateralOffset = wheel.lateralOffset or 0
    local v47 = if v46.X > 0 then 1 else -1
    local cframe2 = CFrame.new(lateralRotateOffset * v47, 0, 0)
    local cframe3 = CFrame.new(lateralOffset * v47, 0, 0)

    _CFrame2 *= cframe3

    local cframe_2 = _CFrame2 * cframe2
    local p = cframe_2.p
    local Velocity = Part.Velocity
    local Motor = Part.Motor
    local Thruster = wheel.Thruster
    local v48 = Part.AssemblyMass * 9.81 * 20
    local Suspension = vehicle.Suspension
    local Bounce = vehicle.Bounce
    local v49 = v48 * Suspension

    if v49 ~= v49 then
        v49 = 0
    end

    local v50 = v49 / Bounce

    if v50 ~= v50 then
        v50 = 0
    end

    local localVelocity = cframe_2:VectorToObjectSpace(Velocity)
    local Height = vehicle.Height
    local GarageSuspensionHeight = vehicle.Model:GetAttribute("GarageSuspensionHeight")

    if GarageSuspensionHeight then
        Height += GarageSuspensionHeight
    end

    local _heightOffset = wheel._heightOffset or 0

    _heightOffset += ((Part:GetAttribute("ThrusterHeightOffset") or 0) - _heightOffset) * (1 - 0.9 ^ (p34 * 60))
    wheel._heightOffset = _heightOffset

    local v51 = Height + _heightOffset

    if vehicle.AreTiresPopped then
        v51 = vehicle.Height - 0.5
    end

    local Instance, Position
    local raycastResult = workspace:Raycast(p, cframe_2:VectorToObjectSpace(Vector3.new(0, -1, 0)) * v51, raycastParams)

    if raycastResult then
        Instance = raycastResult.Instance
        Position = raycastResult.Position
    end

    local v52 = if Position then (Position - p).Magnitude else v51
    local v53 = vehicle.AreTiresPopped and Part.Parent:FindFirstChild("Rim") or Part.Parent:FindFirstChild("TireMesh")
    local v54 = if v53 then v53.Size.Y else 0
    local v55 = -min(v52, v51) + v54 * 0.5
    local Y = Motor.C1.Y
    local v56 = Y + (v55 - Y) * 0.5
    local v57 = new(0, v56, 0) * cframe3
    local Drift = Part:FindFirstChild("Drift")

    if v46.Z < 0 then
        v57 *= Angles(0, vehicle.RotY * 0.4 + Engine.RotVelocity.Y * 0.2, 0)
    elseif Drift and Instance and (handBrake or vehicle.Drift) then
        vehicle._didAnyWheelDrift = true
        Drift.C0 = CFrame.new(0, -v56 + v54 * 0.5, 0)

        for _, child in Drift.Part0:GetChildren() do
            if child:IsA("ParticleEmitter") then
                local v60 = (child:GetAttribute("DriftAccum") or 0) + child.Rate * p34
                local count = math.floor(v60)

                if count > 0 then
                    child:Emit(count)
                end

                child:SetAttribute("DriftAccum", v60 - count)
            end
        end
    end

    local v58 = v57 * cframe2
    local WheelRotation = engineThruster.WheelRotation or 0
    local c1 = v58 * Angles(WheelRotation, 0, 0)

    if c1.x ~= c1.x or c1.y ~= c1.y or c1.z ~= c1.z or abs(c1.x + c1.y + c1.z) > 100 then
        c1 = cframe
    end

    Motor.C1 = c1

    local v59 = 4 / wheel.NumWheels

    if Instance then
        local v61 = localVelocity * v50
        local v62 = v48 * 0.5
        local v63 = -v48 * 0.5
        local v64 = (v51 - min(v52, v51)) ^ 2 * (v49 / v51 ^ 2)

        if localVelocity.magnitude > 0.01 then
            v64 -= v61.Y
        end

        if v64 ~= v64 then
            v64 = 0
        end

        local v65 = v62 < v64 and v62 or v64 < v63 and v63 or v64
        local n11 = 1
        local estimatedPhysicsStepsMult = PhysicsLagService.getEstimatedPhysicsStepsMult()

        if estimatedPhysicsStepsMult >= 1 then
            n11 /= estimatedPhysicsStepsMult
        end

        Thruster.Force = new2(0, v65 * math.clamp(n11, 0, 1) * v59, 0)
    else
        Thruster.Force = Vector3.new(0, 0, 0)
    end

    local BridgeMotor = Part:FindFirstChild("BridgeMotor")

    if BridgeMotor then
        local bridgeXOffset = wheel.bridgeXOffset or 0
        local bridgeYOffset = wheel.bridgeYOffset or 0
        local bridgeLocalYOffset = wheel.bridgeLocalYOffset or 0

        BridgeMotor.C1 = CFrame.new(bridgeXOffset * v47, bridgeYOffset + bridgeLocalYOffset, 0) * CFrame.lookAt(
            Vector3.new(0, 0, 0),
            (Vector3.new(v46.X, v56 - bridgeLocalYOffset, 0))
        )
    end
end

local function fpor2Autopilot(p35, p36, model)
    local magnitude = p36.magnitude

    p36 = p36.unit

    local current = p35
    local magnitude2 = 0
    local ignoreList = { model }
    local n12 = 0
    local position, normal, hit

    repeat
        n12 += 1

        local ray = new3(current, p36 * (magnitude - magnitude2))

        hit, position, normal = FindPartOnRayWithIgnoreList(workspace, ray, ignoreList, false, true)

        if not (hit and hit.CanCollide and hit.Material == Enum.Material.Asphalt) then
            table.insert(ignoreList, hit)
        end

        magnitude2 = (p35 - position).magnitude
        current = position
    until v66 or magnitude - magnitude2 <= 0.001 or n12 > 4

    if not hit then
        position = p35 + p36 * magnitude
        normal = Vector3.new(0, -1, 0)
    end

    return hit, position, normal
end

local t8 = {
    [EnumMake.Proto8] = true,
    [EnumMake.Parisian] = true,
    [EnumMake.Semi] = true,
    [EnumMake.PrisonBus] = true,
    [EnumMake.Aperture] = true,
    [EnumMake.Fiasco] = true
}
local t9 = {
    [EnumMake.Firetruck] = 450,
    [EnumMake.Surus] = 450,
    [EnumMake.BankTruck] = 450,
    [EnumMake.Volt4x4] = 450,
    [EnumMake.Interrogator] = 450,
    [EnumMake.Sentinel] = 450,
    [EnumMake.TheCamper] = 450,
    [EnumMake.Roadster] = 450,
    [EnumMake.Stardust] = 450,
    [EnumMake.Boxer] = 450,
    [EnumMake.Ray9] = 450,
    [EnumMake.JackRabbit] = 450,
    [EnumMake.ShellClassic] = 450,
    [EnumMake.Bandit] = 450,
    [EnumMake.Parisian] = 450,
    [EnumMake.Carbonara] = 450,
    [EnumMake.Laviolette] = 450,
    [EnumMake.Venom] = 450,
    [EnumMake.Beignet] = 450,
    [EnumMake.Snake] = 450,
    [EnumMake.MoltenM12] = 450,
    [EnumMake.Scorpio] = 450,
    [EnumMake.Iceborn] = 300,
    [EnumMake.OrionM42] = 450,
    [EnumMake.Polaire] = 175,
    [EnumMake.Renesis] = 175,
    [EnumMake.Gromitt] = 450,
    [EnumMake.Challenger] = 175,
    [EnumMake.Deja] = 175,
    [EnumMake.Shogun] = 148.75,
    [EnumMake.Bugatti] = 175,
    [EnumMake.Stormrider] = 175,
    [EnumMake.Revox] = 175,
    [EnumMake.Badger] = 175,
    [EnumMake.Mustang] = 175,
    [EnumMake.TheAgent] = 175,
    [EnumMake.Blackbeard] = 175,
    [EnumMake.WYNDR] = 175,
    [EnumMake.MCL36] = 550,
    [EnumMake.MCL36FREE] = 550,
    [EnumMake.Manta] = 550,
    [EnumMake.Striker] = 175,
    [EnumMake.XRK] = 450,
    [EnumMake.Maverick] = 175,
    [EnumMake.BananaCar] = 100,
    [EnumMake.Power1] = 450,
    [EnumMake.Successor] = 450,
    [EnumMake.Bluebird] = 175,
    [EnumMake.JBX0031] = 175,
    [EnumMake.Proto8] = 450,
    [EnumMake.Goliath] = 550,
    [EnumMake.TheBoulder] = 550,
    [EnumMake.Velociraptor] = 450,
    [EnumMake.PizzaDelivery] = 100,
    [EnumMake.BrickKar] = 450
}

t9[EnumMake.TheCamper] = 300
t9[EnumMake.AdminNuke] = 900

function AlexChassis.UpdateEngine(vehicle, engineThruster, p37)
    local Model = vehicle.Model
    local CanDrive = engineThruster.CanDrive
    local Engine = engineThruster.Engine
    local _CFrame = Engine.CFrame
    local v67 = Engine.Size * 0.5
    local Rotate = vehicle.Rotate
    local Height = vehicle.Height
    local v68 = Engine.AssemblyMass * 9.81 * 20
    local TurnSpeed = vehicle.TurnSpeed
    local EnumMakeId = vehicle.EnumMakeId
    local localVelocity = _CFrame:VectorToObjectSpace(Engine.AssemblyLinearVelocity)
    local Magnitude = localVelocity.Magnitude
    local now = os.clock()
    local _spinOutAt = vehicle._spinOutAt and now - vehicle._spinOutAt < 3
    local v69 = t5[1] - t5[3]
    local v70 = t5[2] - t5[4]

    if InputUtils.isTouch() then
        if vehicle._useGyroscope and UserInputService.GyroscopeEnabled then
            local Position = UserInputService:GetDeviceGravity().Position
            local v98 = if CurrentCamera.ViewportSize.Y < CurrentCamera.ViewportSize.X then if Position.X >= 0 then Position.Z else -Position.Z else Position.X

            if abs(v98) > 1.5 then
                v98 /= 9.81
            end

            local v99 = math.clamp(v98 * vehicle._useGyroscope, -1, 1)

            v70 = v99 * abs(v99)
        else
            local v100 = math.clamp(GetMoveVector().X, -1, 1)

            v70 = -v100 * abs(v100)
        end
    end

    if _spinOutAt then
        v69 *= 0.5

        if vehicle.AreTiresPopped and vehicle._spinOutLeft ~= nil then
            TurnSpeed = vehicle._pitTurnSpeed or 2
            v70 = if vehicle._spinOutLeft then 1 else -1
        end
    end

    local ForceHardBraking = Model:GetAttribute("ForceHardBraking") == true

    if ForceHardBraking then
        handBrake = true
    end

    if vehicle.LockMovement or Model:GetAttribute("LockMovement") then
        v69 = 0
        v70 = 0
    end

    if vehicle.DriveToPosition and v69 == 0 and v70 == 0 then
        local DriveToPosition = vehicle.DriveToPosition
        local p = _CFrame.p
        local vector = new2(DriveToPosition.X - p.X, 0, DriveToPosition.Z - p.Z)
        local Magnitude = vector.Magnitude
        local DriveToPositionArrivalRadius = vehicle.DriveToPositionArrivalRadius or 4

        if Magnitude <= DriveToPositionArrivalRadius then
            local DriveToPositionOnReached = vehicle.DriveToPositionOnReached

            vehicle.DriveToPosition = nil
            vehicle.DriveToPositionOnReached = nil
            vehicle.DriveToPositionMaxSpeed = nil

            if DriveToPositionOnReached then
                DriveToPositionOnReached:Fire()
            end

            v69 = 0
            v70 = 0
        else
            local LookVector = _CFrame.LookVector
            local direction = new2(LookVector.X, 0, LookVector.Z).Unit
            local direction2 = vector.Unit
            local dot = direction:Dot(direction2)

            v70 = math.clamp(-(direction.X * direction2.Z - direction.Z * direction2.X) * 2.5, -1, 1)

            if dot > 0.3 then
                v69 = math.min(1, 0.3 + 0.7 * dot)
            else
                v69 = if dot < -0.3 then math.max(-1, -0.3 + 0.7 * dot) else 0
            end

            local DriveToPositionMaxSpeed = vehicle.DriveToPositionMaxSpeed

            if DriveToPositionMaxSpeed and v69 > 0 then
                local v101 = -localVelocity.Z

                v69 = math.clamp(
                    (math.min(
                        DriveToPositionMaxSpeed,
                        (math.sqrt(math.max(Magnitude - DriveToPositionArrivalRadius, 0) * 24))
                    ) - v101) * 0.25,
                    -1,
                    v69
                )
            end
        end
    elseif vehicle.Autopilot then
        local cross = _CFrame.lookVector:Cross(Vector3.new(0, 1, 0))
        local part = fpor2Autopilot(
            _CFrame * new2(0, 0, -v67.Z - abs(localVelocity.Z) * 16 * p37),
            Vector3.new(0, -10, 0),
            Model
        )

        if part then
            local v102 = math.floor((part.CFrame:toObjectSpace(_CFrame).X + part.Size.X * 0.5) / 12)
            local v103 = -part.Size.X * 0.5 + v102 * 12 + 6
            local v104 = if _CFrame.lookVector:Dot(part.CFrame.lookVector) > 0 then 1 else -1
            local dot = (part.CFrame * new2(v103, 0, -part.Size.Z * 0.5 * v104) - _CFrame.p).unit:Dot(cross)
            local v105 = dot * 4

            v70 -= v105 < -1 and -1 or v105 > 1 and 1 or v105

            local v106 = v69 + (1 - abs(dot) ^ 0.16666666666666666) - abs(dot) ^ 4 * 0.3

            v70 = v70 > 1 and 1 or v70 < -1 and -1 or v70
            v69 = v106 > 1 and 1 or v106 < -1 and -1 or v106
        end
    end

    local vHeading = vehicle.vHeading
    local v71 = vHeading + v70 * p37 * 60 - vHeading * (if v70 == 0 then 0.3 else 0.16) * p37 * 60

    vehicle.vHeading = v71
    v71 *= 0.16

    local Cd = vehicle.Cd
    local Crr = vehicle.Crr
    local Cb = vehicle.Cb
    local v72
    local DisableDuration = vehicle.DisableDuration
    local TirePopProportion = vehicle.TirePopProportion
    local VehicleTiresLastPop = Model:GetAttribute("VehicleTiresLastPop") or 0
    local v73 = math.min((Time.GetNowSync() - VehicleTiresLastPop) / DisableDuration, 1)
    local areTiresPopped = v73 < 0.999 and vehicle.Make ~= "AdminNuke"

    if areTiresPopped then
        local v107 = if v73 < TirePopProportion then 0 else (v73 - TirePopProportion) / (1 - TirePopProportion)
        local v108 = (1 - v107) * 200 + v107 * 500

        v72 = v68 * ((Vector3.new(0, 0, 0) - localVelocity) / v108)
        v69 = 0

        if Magnitude > 30 then
            vehicle.LastDrift = tick()
        end
    end

    vehicle.AreTiresPopped = areTiresPopped

    if v70 ~= 0 and v70 / abs(v70) ~= localVelocity.X / abs(localVelocity.X) and abs(localVelocity.X) > 8 then
        vehicle.LastDrift = tick()
    end

    local drift = tick() - vehicle.LastDrift < 0.3

    if EnumMakeId == EnumMake.Volt then
        handBrake = false
        drift = false
    end

    vehicle.Drift = drift

    local v74 = Magnitude > 50 and (handBrake or vehicle.Drift)

    if v74 and vehicle._haptic == nil then
        vehicle._haptic = HapticEffect.basic(0.2, (1/0))
    elseif vehicle._haptic and not v74 then
        vehicle._haptic:Destroy()
        vehicle._haptic = nil
    end

    local n13 = 0
    local Volume = vehicle.Sounds.DriftSqueal.Volume

    if Magnitude > 30 and (drift or handBrake and v70 ~= 0) or _spinOutAt or vehicle.LaunchSpeedMult then
        Volume += (0.3 - Volume) * 0.06
    else
        Volume += (n13 - Volume) * 0.1
    end

    vehicle.Sounds.DriftSqueal.Volume = Volume
    AlexChassis.UpdateForces(vehicle, engineThruster, p37)

    local v75 = localVelocity.Z * p37

    if v75 ~= v75 then
        v75 = 0
    end

    engineThruster.WheelRotation = ((engineThruster.WheelRotation or 0) + v75 / (vehicle.Wheels[1].Model.PrimaryPart.Size.Y * 0.5)) % 6.283185307179586

    local v76 = tanh(abs(localVelocity.magnitude) * 0.03)
    local Traction = vehicle.Traction
    local v77 = (handBrake or drift) and (1 - v76) ^ 2 or 1

    if EnvironmentUtils.getPrecipitation() == EnvironmentConsts.PRECIPITATION_ENUM.Rain then
        v77 *= 0.4
    end

    if _spinOutAt then
        v77 *= 0.6
    end

    local v78 = if v77 < 0.07 then 0.07 else v77
    local v79 = if v78 < Traction then 0.2 else 0.01

    Traction += (v78 - Traction) * v79 * p37 * 60

    if Traction < 0 then
        Traction = 0
    end

    vehicle.Traction = Traction

    local Gears = vehicle.Gears
    local v80 = math.abs(localVelocity.Z)
    local v81, lastFakeGear = UpdateGearsAndRPM(vehicle, Gears, localVelocity.Z, v69, p37)

    vehicle.LastFakeGear = lastFakeGear

    local Instance, Material
    local raycastResult = workspace:Raycast(
        _CFrame * new2(0, 0, v67.Z - 1),
        _CFrame:vectorToWorldSpace(Vector3.new(0, -1, 0)) * Height * 2,
        raycastParams
    )

    if raycastResult then
        Instance = raycastResult.Instance
        Material = raycastResult.Material
    end

    local v82 = vehicle.CanLaunchControl == true

    if v82 and t5[1] == 1 and t5[3] == 1 and v80 < 10 and not vehicle.LaunchSpeedMult and not vehicle.AreTiresPopped then
        if vehicle.LaunchHeldSince == nil then
            vehicle.LaunchHeldSince = os.clock()
        end

        if vehicle.LaunchHoldSound == nil then
            vehicle.LaunchHoldSound = Audio.ObjectLocal(Model.Engine, 115412433949268, {
                Volume = 0,
                Looped = true,
                RollOffMinDistance = 16,
                RollOffMaxDistance = 512,
                RollOffMode = Enum.RollOffMode.InverseTapered
            })
        end

        local volume = math.clamp(vehicle.LaunchHoldSound.Volume + p37 * 0.8, 0, 0.6)

        vehicle.LaunchHoldSound.Volume = volume
        vehicle.LastDrift = tick()
    elseif v82 and vehicle.LaunchHeldSince and os.clock() - vehicle.LaunchHeldSince >= 2 and v69 == 1 then
        print("LAUNCH!")
        vehicle.LaunchHeldSince = nil
        vehicle.LaunchStartedAt = os.clock()
        vehicle.LaunchSpeedMult = 4
        Audio.ObjectLocal(Model.Engine, 15684233147, {
            Volume = 1.5,
            RollOffMaxDistance = 128,
            RollOffMinDistance = 32
        })
    elseif v82 then
        vehicle.LaunchHeldSince = nil

        if vehicle.LaunchHoldSound then
            vehicle.LaunchHoldSound.Volume = 0
        end

        if vehicle.LaunchSpeedMult then
            vehicle.LaunchSpeedMult -= p37 * 3

            if vehicle.LaunchSpeedMult < 1 then
                vehicle.LaunchSpeedMult = nil
            end
        end
    end

    if not vehicle.TractionMag then
        vehicle.TractionMag = t9[EnumMakeId] or 300
    end

    local TractionMag = vehicle.TractionMag
    local v83 = -Cd * localVelocity * Magnitude * new2(0, 0, if v69 < 0 then 80 else 1)
    local v84 = -Crr * localVelocity * Vector3.new(0, 0, 1)
    local v85 = TractionMag * Traction * 150 / 588600 * v68

    v85 *= StableForceUtils.getDamperScale(v85, v68 / 196.20000000000002, StableForceUtils.getExtraHoldTime(p37))

    local vector = -new2(math.clamp(localVelocity.X, -150, 150), 0, 0) * v85

    if EnumMakeId == EnumMake.ATV and math.abs(v84.X) > v68 * 0.05 then
        v84 = Vector3.new(math.clamp(v84.X, -v68 * 0.05, v68 * 0.05), 0, v84.Z)
    end

    local v86 = v68 / 196.20000000000002
    local v87 = -(Cb * (1 + vehicle.GarageBrakes)) * localVelocity.Z / abs(localVelocity.Z)

    if v87 ~= v87 then
        v87 = 0
    end

    local v88 = v87 / 18000 * v86 * Vector3.new(0, 0, 1)

    if ForceHardBraking then
        v88 *= 40
    end

    local v89 = -Cb * 0.3 * localVelocity * Vector3.new(1, 0, 0)
    local Nitro = vehicle.Nitro
    local v90 = (Nitro and 0.17 * v68 or 0) * Vector3.new(0, -0.1, -1)
    local v91 = not (vehicle._lastJumpAt and os.clock() - vehicle._lastJumpAt < 2 or VehicleKickflip.isActive(vehicle))
        and not (vehicle.LockMovement or Model:GetAttribute("LockMovement"))

    if Nitro then
        if not vehicle.Nitrof1 and v91 then
            vehicle.Nitrof1 = true
            AlexChassis.SetGravity(vehicle, 20)
        elseif not v91 and vehicle.Nitrof1 then
            vehicle.Nitrof1 = false
            AlexChassis.SetGravity(vehicle, 100)
        end
    elseif (not Nitro or not v91) and vehicle.Nitrof1 then
        vehicle.Nitrof1 = false
        AlexChassis.SetGravity(vehicle, 100)
    end

    local v92 = v69 * Vector3.new(0, 0, -1) * Gears[1] * 1 / 0.34 * 750
    local v93 = if vehicle.NoGears then v69 > 0 and Gears[1] or Gears[2] else v69 > 0 and Gears[2 + v81] or Gears[2]
    local n14: vector = 4.4

    if EnumMakeId == EnumMake.Lamborghini or EnumMakeId == EnumMake.OGLaMatador or EnumMakeId == EnumMake.Hammerhead then
        n14 = 5.5
    elseif EnumMakeId == EnumMake.Ambulance then
        n14 = 5
    elseif EnumMakeId == EnumMake.Bandit then
        n14 = 11.399999999999999 * v86 / 4300
    elseif EnumMakeId == EnumMake.FrostCrawler then
        n14 = 2.485 * v86 / 4600
    elseif EnumMakeId == EnumMake.Laviolette then
        n14 = 3 * v86 / 4300
    elseif EnumMakeId == EnumMake.Crown then
        n14 = 11.2 * v86 / 3304
    elseif EnumMakeId == EnumMake.DesertCrawler then
        n14 = 9 * v86 / 3894
    elseif EnumMakeId == EnumMake.ShellMark5 then
        n14 = 6.6 * v86 / 3089
    elseif EnumMakeId == EnumMake.Goliath then
        n14 = 2.6 * v86 / 12720 * 4
    elseif EnumMakeId == EnumMake.Bloxy then
        n14 = 6.6 * v86 / 3948
    elseif EnumMakeId == EnumMake.TinyToy then
        n14 = 1.02 * v86 / 720
    elseif EnumMakeId == EnumMake.ShellClassic then
        n14 = 5.5 * v86 / 2250
    elseif EnumMakeId == EnumMake.Snake then
        n14 = 13.3 * v86 / 5449 * 1.39
    elseif EnumMakeId == EnumMake.Scorpio then
        n14 = 25.27 * v86 / 12583
    elseif EnumMakeId == EnumMake.Successor then
        n14 = 9.545689999999999 * v86 / 3018
    elseif EnumMakeId == EnumMake.Macaron then
        n14 = 9.182440218957073 * v86 / 5543 * 1.6
    elseif EnumMakeId == EnumMake.JackRabbit then
        n14 = 3.331709741550696 * v86 / 3047
    elseif EnumMakeId == EnumMake.Poseidon then
        n14 = 5.43452380952381 * v86 / 3024
    elseif EnumMakeId == EnumMake.MCL36 or EnumMakeId == EnumMake.MCL36FREE then
        n14 = 132500 / v86
    elseif EnumMakeId == EnumMake.TowTruck then
        n14 = 6.6 * v86 / 4000 * 2
    elseif EnumMakeId == EnumMake.NASCAR1 then
        n14 = 11.407
    elseif EnumMakeId == EnumMake.NASCAR2 or EnumMakeId == EnumMake.NASCAR75th then
        n14 = 6.039
    elseif EnumMakeId == EnumMake.Trailblazer then
        n14 = 12.552631578947368
    elseif EnumMakeId == EnumMake.Velociraptor then
        n14 = 12.552631578947368 * 2.1
    elseif EnumMakeId == EnumMake.Concept then
        n14 = 9.636363636363637
    elseif EnumMakeId == EnumMake.Torero then
        n14 = 15.847
    elseif EnumMakeId == EnumMake.Beignet then
        n14 = 10.794242074927956
    elseif EnumMakeId == EnumMake.Ray9 then
        n14 = 5.4
    elseif EnumMakeId == EnumMake.TheRattler then
        n14 = 5.5
    elseif EnumMakeId == EnumMake.Ferrari then
        n14 = 6
    elseif EnumMakeId == EnumMake.BananaCar then
        n14 = 18
    elseif EnumMakeId == EnumMake.Challenger then
        n14 = 5.459999999999999
    elseif EnumMakeId == EnumMake.Surus then
        n14 = 6
    elseif EnumMakeId == EnumMake.MoltenM12 then
        n14 = 6.56
    elseif EnumMakeId == EnumMake.Bugatti then
        n14 = 8
    elseif EnumMakeId == EnumMake.Parisian then
        n14 = 24.8
    elseif EnumMakeId == EnumMake.Chiron then
        n14 = 8.8 * v86 / 3303
    elseif EnumMakeId == EnumMake.Model3 then
        n14 = 4.2
    elseif EnumMakeId == EnumMake.Roadster then
        n14 = 9
    elseif EnumMakeId == EnumMake.Stardust then
        n14 = 21.150000000000002
    elseif EnumMakeId == EnumMake.IceBreaker then
        n14 = 8.5
    elseif EnumMakeId == EnumMake.Proto8 then
        n14 = 6.73
    elseif EnumMakeId == EnumMake.Monster then
        n14 = 5.75
    elseif EnumMakeId == EnumMake.TheBoulder then
        n14 = 5.75 * 3
    elseif EnumMakeId == EnumMake.OGMonster then
        n14 = 5
    elseif EnumMakeId == EnumMake.Firetruck then
        n14 = 10 * v86 / 10418
    elseif EnumMakeId == EnumMake.ATV then
        n14 = 1.5
    elseif EnumMakeId == EnumMake.BankTruck then
        n14 = 16.8
    elseif EnumMakeId == EnumMake.BeamHybrid then
        n14 = 6.5
    elseif EnumMakeId == EnumMake.AirTail then
        n14 = 7.5
    elseif EnumMakeId == EnumMake.Volt4x4 then
        n14 = 20
    elseif EnumMakeId == EnumMake.TheAgent then
        n14 = 8.5
    elseif EnumMakeId == EnumMake.Interrogator then
        n14 = 6
    elseif EnumMakeId == EnumMake.Sentinel then
        n14 = 7
    elseif EnumMakeId == EnumMake.TheCamper then
        n14 = 18.974999999999998
    elseif EnumMakeId == EnumMake.R8 then
        n14 = 6.072
    elseif EnumMakeId == EnumMake.Semi then
        n14 = 4.928000000000001
    elseif EnumMakeId == EnumMake.Stormrider then
        n14 = 19.712000000000003
    elseif EnumMakeId == EnumMake.Shogun then
        n14 = 4.95 * v86 / 3010 * 1.8
    elseif EnumMakeId == EnumMake.PrisonBus then
        n14 = 5
    elseif EnumMakeId == EnumMake.Power1 then
        n14 = 7.700000000000001 * v86 / 2267 * 0.95
    elseif EnumMakeId == EnumMake.Aperture then
        n14 = 7.2 * v86 / 2242
    elseif EnumMakeId == EnumMake.Fiasco then
        n14 = 12.32
    elseif EnumMakeId == EnumMake.Longhorn then
        n14 = 10.26
    elseif EnumMakeId == EnumMake.Carbonara then
        n14 = 7.6 * v86 / 2601
    elseif EnumMakeId == EnumMake.XRK then
        n14 *= 1.44256
    elseif EnumMakeId == EnumMake.Striker then
        n14 *= 0.7
    elseif EnumMakeId == EnumMake.SWATVan then
        n14 *= 1.32
    elseif EnumMakeId == EnumMake.Wedge then
        n14 *= 1.3
    elseif EnumMakeId == EnumMake.Manta then
        n14 *= 9.2
    elseif EnumMakeId == EnumMake.Iceborn then
        n14 *= v86 / 2250 * 1.0093333333333334 * 1.05
    elseif EnumMakeId == EnumMake.Tanker then
        n14 *= 3
    elseif EnumMakeId == EnumMake.Revox then
        n14 *= 1.830907534246575
    elseif EnumMakeId == EnumMake.Deja then
        n14 *= 2
    elseif EnumMakeId == EnumMake.McLaren then
        n14 *= 1.3
    elseif EnumMakeId == EnumMake.Cobra then
        n14 *= 1.7
    elseif EnumMakeId == EnumMake.Expeditioner then
        n14 *= 1.6
    elseif EnumMakeId == EnumMake.Wraith then
        n14 *= 1.3
    elseif EnumMakeId == EnumMake.Badger then
        n14 *= 1.5
    elseif EnumMakeId == EnumMake.Mustang then
        n14 *= 1.25
    elseif EnumMakeId == EnumMake.Blackbeard then
        n14 *= 2.508
    elseif EnumMakeId == EnumMake.OrionM42 then
        n14 *= 0.768
    elseif EnumMakeId == EnumMake.Maverick then
        n14 *= 1.6
    elseif EnumMakeId == EnumMake.Katana then
        n14 *= 2.3
    elseif EnumMakeId == EnumMake.WYNDR then
        n14 *= 1.6
    elseif EnumMakeId == EnumMake.PizzaDelivery then
        n14 *= 10
    elseif EnumMakeId == EnumMake.BrickKar then
        n14 *= 6.8
    elseif EnumMakeId == EnumMake.Polaire then
        n14 *= 5.7
    elseif EnumMakeId == EnumMake.BlackWidow then
        n14 *= 1.55
    elseif EnumMakeId == EnumMake.AdminNuke then
        n14 = 60
    elseif EnumMakeId == EnumMake.Bluebird then
        n14 = 44.6
    elseif EnumMakeId == EnumMake.Renesis then
        n14 *= 3
    elseif EnumMakeId == EnumMake.Fatalita then
        n14 *= 1.3860000000000001
    elseif EnumMakeId == EnumMake.Samurai then
        n14 *= 1.1
    end

    if vehicle.EngineSpeedMult then
        n14 *= vehicle.EngineSpeedMult
    end

    if vehicle.LaunchSpeedMult then
        n14 *= vehicle.LaunchSpeedMult
    end

    local trueEngineSpeed = n14 + vehicle.GarageEngineSpeed

    if not t8[EnumMakeId] then
        trueEngineSpeed += 0.5
    end

    vehicle.TrueEngineSpeed = trueEngineSpeed

    local v94 = v92 * v93 * trueEngineSpeed

    if Material and Material == Enum.Material.Water and raycastParams.IgnoreWater then
        v94 *= 0.625
    end

    if vehicle.ManualGear and vehicle._rpmLimitMult then
        v94 *= vehicle._rpmLimitMult
    end

    local v95 = v83 + v84

    if v69 ~= 0 and v69 == v69 then
        v95 += v94
        vehicle.LastForward = v69 / abs(v69)
    end

    if v69 == 0 then
        if Magnitude <= 1 and Instance then
            Engine.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        else
            v95 += v88
        end
    end

    if handBrake and v70 == 0 and v69 == 0 then
        v95 = v95 + v88 * 3 + v89
    end

    local n15 = 0
    local n16 = 0
    local n17 = 0
    local RotY = vehicle.RotY

    RotY += (v70 - RotY) * 0.1
    vehicle.RotY = RotY

    if vehicle.driveInAir then
        Material = Enum.Material.SmoothPlastic
    end

    if Instance or vehicle.driveInAir then
        if Material == Enum.Material.Grass then
            n15 = 0.4
        elseif Material == Enum.Material.Concrete
            or Material == Enum.Material.Basalt
            or Material == Enum.Material.Asphalt then
            n16 = 0.94
        elseif Material == Enum.Material.Sandstone or Material == Enum.Material.Sand then
            n17 = 0.5
        end

        local v109 = math.exp(-max(localVelocity.magnitude, 120) / 400) * (if handBrake then 1.5 else 1.2)
        local lastForward = -localVelocity.Z / abs(localVelocity.Z)

        if lastForward ~= lastForward then
            lastForward = 0
        end

        if vehicle.LastForward ~= lastForward and abs(localVelocity.Z) > 2 and not handBrake then
            vehicle.LastForward = lastForward
        end

        if v70 ~= 0 then
            Rotate.MaxTorque = new2(0, v68 * 30, 0)
        elseif localVelocity.Z < 0 and not handBrake then
            Rotate.MaxTorque = new2(0, v68 * 2, 0)
        end

        Rotate.AngularVelocity = new2(0, v71 * TurnSpeed * vehicle.LastForward * v109 * v76, 0)
    else
        v95 = Vector3.new(0, 0, 0)
        vector = Vector3.new(0, 0, 0)
        Rotate.MaxTorque = new2(v68 * 0.5, v68, v68 * 0.5)
    end

    local force = v95 + v90

    if v72 ~= nil then
        force += v72
    end

    local Grass = vehicle.Sounds.Grass
    local Asphalt = vehicle.Sounds.Asphalt
    local Sandstone = vehicle.Sounds.Sandstone

    vehicle.vGrass = vehicle.vGrass + (n15 - vehicle.vGrass) * 0.03
    vehicle.vAsphalt = vehicle.vAsphalt + (n16 - vehicle.vAsphalt) * 0.03
    vehicle.vSandstone = vehicle.vSandstone + (n17 - vehicle.vSandstone) * 0.03

    local v96 = (Magnitude < 60 and Magnitude / 60 or 1) * 0.25

    Grass.Volume = vehicle.vGrass * v96
    Asphalt.Volume = vehicle.vAsphalt * v96
    Sandstone.Volume = vehicle.vSandstone * v96

    local playbackSpeed = Magnitude > 0 and (Magnitude / 120) ^ 0.5 or 0

    Grass.PlaybackSpeed = playbackSpeed
    Asphalt.PlaybackSpeed = playbackSpeed
    Sandstone.PlaybackSpeed = playbackSpeed

    local flagBrakelightsEnabled = handBrake or v69 < 1e-6

    if vehicle._flagBrakelightsEnabled ~= flagBrakelightsEnabled then
        vehicle._flagBrakelightsEnabled = flagBrakelightsEnabled
        VehicleUtils.setBrakelightsEnabled(vehicle.Model, flagBrakelightsEnabled)
    end

    if CanDrive then
        engineThruster.Drive.Force = force
    end

    engineThruster.Friction.Force = _CFrame:VectorToWorldSpace(vector)

    local _, _, _, _, _, _, _, r11 = _CFrame:GetComponents()

    if r11 < -0.25 and not VehicleKickflip.isActive(vehicle) then
        if not vehicle.UpsideDownTime then
            vehicle.UpsideDownTime = tick()
        elseif tick() - vehicle.UpsideDownTime > 2 then
            vehicle.UpsideDownTime = nil
            -- decoded: "ucsq3gqu"
            remote:FireServer("u" .. ("ipwcw"):sub(4, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("mak3qsnbg"):sub(4, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "gqu")
        end
    else
        vehicle.UpsideDownTime = nil
    end

    local v97

    if not isStudio or isStudio and Settings.Test.RegionSounds then
        local City = Settings.Prism.City

        if Region.CastPoint(City, Engine.Position) then
            v97 = "City"
        end
    end

    local lastEnvironment = if workspace:Raycast(_CFrame * new2(0, 0, v67.Z - 1), _CFrame:VectorToWorldSpace(Vector3.new(0, 1, 0)) * 20, raycastParams) then "Tunnel" else v97 or "Outside"

    if vehicle.LastEnvironment ~= lastEnvironment then
        vehicle.TransitionSpeed = 1 / (if lastEnvironment == "Tunnel" or vehicle.LastEnvironment == "Tunnel" then 0.5 else 4)
        vehicle.EnvironmentTransition = true
        vehicle.LastEnvironment = lastEnvironment
        n1 = 0

        for key, value in pairs(t2) do
            vehicle[key] = {}

            for _, v110 in pairs(value) do
                vehicle[key][v110] = t1[key][v110]
            end
        end
    end

    if vehicle.EnvironmentTransition then
        local v111 = t4[lastEnvironment]

        n1 += p37 * vehicle.TransitionSpeed

        for key, value in pairs(t2) do
            for _, value in pairs(value) do
                local start2 = vehicle[key][value]
                local goal2 = v111[key][value]

                t1[key][value] = start2 * (1 - n1) + goal2 * n1
            end
        end

        if n1 >= 1 then
            vehicle.EnvironmentTransition = false
        end
    end

    if EnumMakeId == EnumMake.Bluebird then
        local lastEngineRattle = os.clock()
        local enabled = v69 > 0.01

        if lastEngineRattle - vehicle.LastEngineRattle > (if enabled then 0.1 else 0.2) then
            vehicle.LastEngineRattle = lastEngineRattle
            vehicle.SpringEngineRattle:Accelerate(Vector3.new(
                math.random() * 2 - 1,
                math.random() * 2 - 1,
                math.random() * 2 - 1
            ) * (if enabled then 4 else 2))
        end

        local v112 = if enabled then vehicle.SpringEngineFlaps:SetTarget(1) else vehicle.SpringEngineFlaps:SetTarget(0)
        local engineRattle = vehicle.SpringEngineRattle:Update()

        Model.Preset.RattlerEngine.EngineMetal["EngineMetal->Engine"].C1 = CFrame.new(engineRattle)

        local EngineFlapsEngine = Model.Preset.RattlerEngine.EngineFlaps["EngineFlaps->Engine"]

        EngineFlapsEngine.C1 = EngineFlapsEngine.C0:Inverse() * CFrame.Angles(v112 * -3.141592653589793 * 0.45, 0, 0) * EngineFlapsEngine.C0

        for _, value in ipairs(vehicle.RattleFire) do
            value.Enabled = enabled
        end

        if vehicle.BluebirdSupercharger then
            local rpmVisual = vehicle.rpmVisual or 0

            if v69 > 0 then
                local volume = math.clamp(rpmVisual / 4000 * 0.15, 0, 0.15)

                vehicle.BluebirdSupercharger.Volume = volume
                vehicle.BluebirdSupercharger.PlaybackSpeed = math.clamp(rpmVisual / 8000 * 0.8, 0, 0.8)
            elseif vehicle.BluebirdSupercharger.Volume > 0 then
                local volume = math.max(0, vehicle.BluebirdSupercharger.Volume - p37 * 0.3)

                vehicle.BluebirdSupercharger.Volume = volume
            end
        end
    elseif EnumMakeId == EnumMake.TheRattler then
        local lastEngineRattle = os.clock()
        local enabled = math.abs(v69) > 0.01

        if lastEngineRattle - vehicle.LastEngineRattle > (if enabled then 0.1 else 0.2) then
            vehicle.LastEngineRattle = lastEngineRattle
            vehicle.SpringEngineRattle:Accelerate(Vector3.new(
                math.random() * 2 - 1,
                math.random() * 2 - 1,
                math.random() * 2 - 1
            ) * (if enabled then 4 else 2))
        end

        local v113 = if enabled then vehicle.SpringEngineFlaps:SetTarget(1) else vehicle.SpringEngineFlaps:SetTarget(0)
        local engineRattle = vehicle.SpringEngineRattle:Update()

        Model.Preset.RattlerEngine.EngineBody["EngineBody->Engine"].C1 = CFrame.new(engineRattle)

        local EngineFlapsEngine = Model.Preset.RattlerEngine.EngineFlaps["EngineFlaps->Engine"]

        EngineFlapsEngine.C1 = EngineFlapsEngine.C0:Inverse() * CFrame.Angles(v113 * -3.141592653589793 * 0.45, 0, 0) * EngineFlapsEngine.C0

        for _, value in ipairs(vehicle.RattleSmoke) do
            value.Enabled = not enabled
        end

        for _, value in ipairs(vehicle.RattleFire) do
            value.Enabled = enabled
        end
    end

    if EnumMakeId == EnumMake.Polaire then
        local TiltWing = Model.Preset:FindFirstChild("TiltWing")

        if TiltWing then
            local v114 = v70 < -0.5 and -1 or v70 > 0.5 and 1 or 0

            DoorUtils.setPctOpen(TiltWing, v114)
        end
    end

    local Rudder = vehicle.Model.Preset:FindFirstChild("Rudder")

    if Rudder then
        local v115 = if math.abs(v70) > 0.5 then v70 > 0 and 0 or 1 else 0.5

        DoorUtils.setPctOpen(Rudder, v115)
    end

    if vehicle.RattleMotors then
        local lastEngineRattle = os.clock()
        local v116 = math.abs(v69) > 0.01

        if lastEngineRattle - vehicle.LastEngineRattle > (if v116 then 0.05 else 0.1) then
            vehicle.LastEngineRattle = lastEngineRattle
            vehicle.SpringEngineRattle:Accelerate(Vector3.new(
                math.random() * 2 - 1,
                math.random() * 2 - 1,
                math.random() * 2 - 1
            ) * (if v116 then 3 else 2))
        end

        local engineRattle = vehicle.SpringEngineRattle:Update()

        for _, rattleMotor in vehicle.RattleMotors do
            rattleMotor.motor.C1 = CFrame.new(engineRattle)
        end
    end

    if vehicle.RattleParticles then
        local enabled = math.abs(v69) > 0.01

        for _, rattleParticle in vehicle.RattleParticles do
            rattleParticle.Enabled = enabled
        end
    end

    if vehicle.CaveFireGlow then
        local v117 = math.clamp((vehicle.rpmVisual or 0) / (vehicle.rpmVisualMax or 7000), 0, 1)
        local v118 = if v69 > 0 then v117 else v117 * 0.25
        local caveFireGlowAlpha = vehicle.CaveFireGlowAlpha + (v118 - vehicle.CaveFireGlowAlpha) * math.clamp(p37 * 6, 0, 1)

        vehicle.CaveFireGlowAlpha = caveFireGlowAlpha
        vehicle.CaveFireGlow.Color = start:Lerp(goal, caveFireGlowAlpha)
    end

    if vehicle.ThrusterFlames then
        AlexChassis.UpdateThrusterFlames(vehicle.Model, v69, v70, localVelocity.Z, {
            client = true
        })
    end

    if vehicle.BrakeTrails then
        for _, brakeTrail in vehicle.BrakeTrails do
            brakeTrail.Enabled = vehicle._flagBrakelightsEnabled
        end
    end

    local gravityOffset = vehicle.gravityOffset

    if vehicle.Model:FindFirstChild("IsPickedUp") then
        gravityOffset = 0
    end

    vehicle.Lift.Force = new2(0, gravityOffset, 0)
end

function AlexChassis.Update(vehicle, p38)
    vehicle._didAnyWheelDrift = false

    local isAccelHeld = t5[1] - t5[3] > 0

    if not isAccelHeld
        and vehicle.isAccelHeld ~= isAccelHeld
        and vehicle.Model.PrimaryPart.AssemblyLinearVelocity.Magnitude > 50 then
        local now = os.clock()

        if vehicle.turboBlowOff and now - (vehicle.lastTurboBlowOff or 0) > 1 then
            vehicle.lastTurboBlowOff = now
            vehicle.turboBlowOff.PlaybackSpeed = 1 + (math.random() * 0.1 - 0.05)
            vehicle.turboBlowOff:Play()
        end
    end

    vehicle.isAccelHeld = isAccelHeld

    for _, engineThruster in vehicle.EngineThrusters do
        AlexChassis.UpdateEngine(vehicle, engineThruster, p38)
    end

    VehicleKickflip.step(vehicle, p38)

    local VehicleIsDrifting = vehicle.Model:GetAttribute("VehicleIsDrifting")

    if vehicle._didAnyWheelDrift ~= VehicleIsDrifting then
        vehicle.Model:SetAttribute("VehicleIsDrifting", vehicle._didAnyWheelDrift)
        vehicle.Model:FindFirstChild("RelayDriftingRemote"):FireServer(vehicle._didAnyWheelDrift)
    end
end

function AlexChassis.UpdateStepped(vehicle)
    local Model = vehicle.Model

    if vehicle.IK then
        local v119 = 0.6 * vehicle.RotY

        vehicle.WeldSteer.C0 = Angles(0, v119, 0)

        local CFrame = Model.Steer.CFrame
        local v120 = Model.Steer.Size.X * 0.5 - 0.2
        local SteerOffset = vehicle.SteerOffset
        local IK = vehicle.IK
        local vector = new2(v120, 0.1, 0)

        if SteerOffset then
            vector += SteerOffset
        end

        local vector2 = new2(-v120, 0.1, 0)

        if SteerOffset then
            vector2 += SteerOffset
        end

        IK.RightArm = CFrame * vector
        IK.LeftArm = CFrame * vector2
        IK.RightAngle = -v119 - 0.6
        IK.LeftAngle = -v119 + 0.6
        R15IKv2.Arms(IK)
    end
end

function AlexChassis.UpdateForces(vehicle, engineThruster, p39)
    for _, wheel in vehicle.Wheels do
        UpdateThruster(vehicle, wheel, engineThruster, p39)
    end
end

function AlexChassis.Halt(vehicle)
    for _, engineThruster in vehicle.EngineThrusters do
        engineThruster.Drive.Force = Vector3.new(0, 0, 0)
        engineThruster.Friction.Force = Vector3.new(0, 0, 0)
    end

    vehicle.Rotate.MaxTorque = Vector3.new(0, 0, 0)
end

function AlexChassis.SpinOut(vehicle, spinOutLeft)
    vehicle._spinOutLeft = spinOutLeft
    vehicle._spinOutAt = os.clock()
end

function AlexChassis.AttemptFireMissile(vehicle)
    local Missiles = vehicle.Missiles

    if not Missiles then
        return false
    end

    local missileCooldown = VehicleWeaponUtils.getMissileCooldown(vehicle.Make)
    local ServerTimeNow = workspace:GetServerTimeNow()

    if Missiles.LastMissile and ServerTimeNow - Missiles.LastMissile < missileCooldown then
        return false
    end

    Missiles.LastMissile = ServerTimeNow
    VehicleWeaponUtils.startLocalCooldown(vehicle.Model, missileCooldown)

    local part = Missiles.Parts[Missiles.i]

    part.Transparency = 1
    task.delay(missileCooldown, function()
        part.Transparency = 0
    end)

    local CFrame = part.CFrame
    local Velocity = part.Velocity

    if Velocity.Magnitude < 0.01 then
        Velocity = Vector3.new(0, 0, 0)
    end

    local ignoreList = { vehicle.Model, LocalPlayer.Character }
    local direction = (vehicle.Model.Engine.CFrame.LookVector * 60 - Vector3.new(0, 2, 0)).Unit
    local _, position = RayCast.RayIgnoreNonCollideWithIgnoreList(CFrame.p, direction, 999, ignoreList)
    local NowSync = Time.GetNowSync()

    remote:FireServer("sd01naah", CFrame, Velocity, position, NowSync, "RocketPart2", 0)
    Missile.LaunchMissile(CFrame, Velocity, position, NowSync, "RocketPart2", 0, ignoreList)
    Missiles.i = Missiles.i % #Missiles.Parts + 1
end

local t10 = {
    [Enum.KeyCode.A] = 2,
    [Enum.KeyCode.D] = 4,
    [Enum.KeyCode.Q] = 5,
    [Enum.KeyCode.E] = 6,
    [Enum.KeyCode.ButtonR2] = 1,
    [Enum.KeyCode.ButtonL2] = 3,
    [Enum.KeyCode.Left] = 2,
    [Enum.KeyCode.Right] = 4
}

local function startStardustHud(model)
    local InsideCamera = model.InsideCamera
    local HUD = model.Preset.HUD
    local clone = HUD:Clone()

    clone.Name = "StardustHud"

    local maid = Maid.new()

    maid:GiveTask(clone)

    local Part = Instance.new("Part")

    Part.Name = "InsideCamera"
    Part.Anchored = true
    Part.CanCollide = false
    Part.CanTouch = false
    Part.CanQuery = false
    Part.Transparency = 1
    Part.CFrame = InsideCamera.CFrame

    for _, child in InsideCamera:GetChildren() do
        if child:IsA("Attachment") then
            child:Clone().Parent = Part
        end
    end

    local descendants = {}
    local t12 = {}

    for _, descendant in clone:GetDescendants() do
        if descendant:IsA("JointInstance") then
            descendant:Destroy()
        elseif descendant:IsA("BasePart") then
            descendant.Anchored = false
            table.insert(descendants, descendant)
        elseif descendant:IsA("Beam") then
            descendant.Enabled = true

            local child = HUD:FindFirstChild(descendant.Parent.Name)
            local instance = child and child:FindFirstChild(descendant.Name)

            if instance then
                maid:GiveTask(instance:GetPropertyChangedSignal("Color"):Connect(function()
                    descendant.Color = instance.Color
                end))
            end
        elseif descendant:IsA("Constraint") then
            descendant.Enabled = true

            local _ = { "Attachment0", "Attachment1" }

            for _, v121 in {} do
                local v122 = descendant[v121]

                if v122 and v122.Parent == InsideCamera then
                    descendant[v121] = Part:FindFirstChild(v122.Name)
                end
            end

            if descendant:IsA("AlignOrientation") and descendant.Mode == Enum.OrientationAlignmentMode.OneAttachment then
                t12[descendant] = descendant.CFrame
            end
        end
    end

    Part.Parent = clone
    clone.Parent = workspace

    local identity = CFrame.identity

    maid:GiveTask(RunService.PostSimulation:Connect(function()
        local _CFrame = InsideCamera.CFrame
        local v123 = _CFrame.Position - Part.Position

        Part.CFrame = _CFrame

        for _, descendant in descendants do
            descendant.CFrame += v123
        end

        local v124 = _CFrame.LookVector * Vector3.new(1, 0, 1)

        if v124.Magnitude > 0.001 then
            identity = CFrame.lookAt(Vector3.new(0, 0, 0), v124)
        end

        for key, value in t12 do
            key.CFrame = identity * value
        end
    end))

    return function()
        maid:Destroy()
    end
end

function AlexChassis.LockCamera(vehicle)
    assert(not vehicle.IsCameraLocked)

    local Model = vehicle.Model
    local WorldCFrame

    if vehicle.InsideCameraLockMode == "gap" then
        local SpoilerPart = Model:FindFirstChild("SpoilerPart")
        local CamAttachment = if SpoilerPart == nil or not SpoilerPart:GetAttribute("GapCam") then nil else SpoilerPart:FindFirstChild("CamAttachment", true)

        if CamAttachment then
            WorldCFrame = CamAttachment.WorldCFrame
        else
            local InsideCamera = Model:FindFirstChild("InsideCamera")

            WorldCFrame = if InsideCamera then InsideCamera.CFrame else nil
        end
    else
        local InsideCamera = Model:FindFirstChild("InsideCamera")

        WorldCFrame = if InsideCamera then InsideCamera.CFrame else nil
    end

    if WorldCFrame == nil then
        return
    end

    vehicle.InsideCameraLockMode = "inside"
    vehicle.IsCameraLocked = true
    vehicle.Model:SetAttribute("IsCameraLocked", true)

    if vehicle.Make == "Stardust" then
        vehicle.seatMaid.stardustHud = startStardustHud(vehicle.Model)
    end

    CurrentCamera.CameraType = Enum.CameraType.Scriptable
    vehicle.seatMaid.cameraLockRenderStepped = RunService.RenderStepped:Connect(function()
        local Model = vehicle.Model
        local cframe

        if vehicle.InsideCameraLockMode == "gap" then
            local SpoilerPart = Model:FindFirstChild("SpoilerPart")
            local CamAttachment = if SpoilerPart == nil or not SpoilerPart:GetAttribute("GapCam") then nil else SpoilerPart:FindFirstChild("CamAttachment", true)

            if CamAttachment then
                cframe = CamAttachment.WorldCFrame
            else
                local InsideCamera = Model:FindFirstChild("InsideCamera")

                cframe = if InsideCamera then InsideCamera.CFrame else nil
            end
        else
            local InsideCamera = Model:FindFirstChild("InsideCamera")

            cframe = if InsideCamera then InsideCamera.CFrame else nil
        end

        if cframe then
            CurrentCamera.CFrame = cframe
        end
    end)

    function vehicle.seatMaid.cameraUnlock()
        CurrentCamera.CameraType = Enum.CameraType.Custom
    end
end

function AlexChassis.UnlockCamera(vehicle)
    assert(vehicle.IsCameraLocked)
    vehicle.InsideCameraLockMode = nil
    vehicle.IsCameraLocked = false
    vehicle.Model:SetAttribute("IsCameraLocked", false)
    CurrentCamera.CameraType = Enum.CameraType.Custom
    vehicle.seatMaid.cameraLockRenderStepped = nil
    vehicle.seatMaid.cameraUnlock = nil
    vehicle.seatMaid.stardustHud = nil
end

function AlexChassis.InputBegan(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local KeyCode = input.KeyCode

        if t10[KeyCode] then
            t5[t10[KeyCode]] = 1
        end
    end
end

function AlexChassis.InputEnded(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local KeyCode = input.KeyCode

        if t10[KeyCode] then
            t5[t10[KeyCode]] = 0
        end
    elseif input.UserInputType == Enum.UserInputType.Gamepad1 then
        local KeyCode = input.KeyCode

        if KeyCode == Enum.KeyCode.ButtonR2 or KeyCode == Enum.KeyCode.ButtonL2 then
            t5[t10[KeyCode]] = 0
        end
    end
end

function AlexChassis.InputChanged(input)
    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        local KeyCode = input.KeyCode

        if KeyCode == Enum.KeyCode.Thumbstick1 then
            local Position = input.Position
            local X = Position.X

            t5[2] = X < -0.24 and (-X) ^ 2 or 0
            t5[4] = X > 0.24 and X ^ 2 or 0
        elseif KeyCode == Enum.KeyCode.ButtonR2 or KeyCode == Enum.KeyCode.ButtonL2 then
            local Z = input.Position.Z

            t5[t10[KeyCode]] = Z > 0.05 and Z ^ 0.5 or 0
        end
    end
end

function AlexChassis.SetEvent(event)
    remote = event
end

local CircleAction = UI.CircleAction

local function Action(p40, p41)
    if p41 then
        remote:FireServer("iyqierqg", p40.Part)
    end

    return true
end

local function AddedFun(part)
    local t13 = {
        Name = "Move Ladder",
        NoRay = true,
        Timed = true,
        Duration = 0.25,
        Dist = 10,
        Part = part,
        Callback = Action
    }

    CircleAction.Add(t13, part)
end

local function RemovedFun(firetruck_Ladder)
    CircleAction.Remove(firetruck_Ladder)
end

for _, firetruck_Ladder in ipairs(CollectionService:GetTagged("Firetruck_Ladder")) do
    local t14 = {
        Name = "Move Ladder",
        NoRay = true,
        Timed = true,
        Duration = 0.25,
        Dist = 10,
        Part = firetruck_Ladder,
        Callback = Action
    }

    CircleAction.Add(t14, firetruck_Ladder)
end

CollectionService:GetInstanceAddedSignal("Firetruck_Ladder"):Connect(AddedFun)
CollectionService:GetInstanceRemovedSignal("Firetruck_Ladder"):Connect(RemovedFun)

return AlexChassis
