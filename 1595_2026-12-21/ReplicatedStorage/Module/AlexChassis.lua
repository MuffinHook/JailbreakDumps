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
local Time = require(ReplicatedStorage.Module.Time)
local Spring = require(ReplicatedStorage.Std.Spring)
local Audio = require(ReplicatedStorage.Std.Audio)
local Missile = require(ReplicatedStorage.Game.Missile)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
require(ReplicatedStorage.Module.Wheel.WheelWorld)
require(ReplicatedStorage.Module.Wheel.Wheel)
local CharacterAnim = require(ReplicatedStorage.Game.CharacterAnim)
local EnumMake = require(ReplicatedStorage.Game.Garage.EnumMake)
local Players = game:GetService("Players")
local HapticEffect = require(ReplicatedStorage.App.HapticEffect)
local PhysicsLagService = require(ReplicatedStorage.App.PhysicsLagService)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local LocalPlayer = Players.LocalPlayer
local EnvironmentUtils = require(ReplicatedStorage.Environment.EnvironmentUtils)
local EnvironmentConsts = require(ReplicatedStorage.Environment.EnvironmentConsts)
local SpeedometerUtils = require(ReplicatedStorage.Speedometer.SpeedometerUtils)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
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

local function SetRPM1(sounds, p6, _, enumMakeId)
    local volume
    local v12 = p6 / ((enumMakeId == EnumMake.Volt or enumMakeId == EnumMake.Volt4x4) and 10000
        or enumMakeId == EnumMake.Roadster and 12000 or 6000)
    local n6 = 1
    local n7 = 0

    if enumMakeId == EnumMake.DesertCrawler then
        n6 = 1.4
        n7 = 0.1
    elseif enumMakeId == EnumMake.BrickKar then
        n6 = 1.3
        n7 = 0.4
        volume = 1.4
    elseif enumMakeId == EnumMake.AdminNuke then
        n6 = 1.3
        n7 = -0.4
        volume = 1.4
    end

    local Idle = sounds.Idle
    local playbackSpeed = n7 + n6 * (p6 + 3000) / 8000

    if math.abs(Idle.PlaybackSpeed - playbackSpeed) > 0.001 then
        Idle.PlaybackSpeed = playbackSpeed
    end

    if not volume then
        volume = math.exp(-(1.1 - v12) ^ 2 / 0.5) * 0.2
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
    local n8 = 0.2
    local n9 = 0.2

    if engineSoundConfig.idleMult then
        n8 *= engineSoundConfig.idleMult
    end

    if engineSoundConfig.rpmMult then
        n9 *= engineSoundConfig.rpmMult
    end

    local volume = math.exp(-(v15 - 0) ^ 2 / 8) * n8
    local onLowVolume = math.exp(-(v15 - 1.5) ^ 2 / 2) * n9
    local onMidVolume = math.exp(-(v15 - 3.25) ^ 2 / 2) * n9
    local onHighVolume = (v15 <= 5 and math.exp(-(v15 - 5) ^ 2 / 2) or 1) * n9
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
    if soundType == "Electric" or soundType == "BrickKar" or soundType == "AdminNuke" then
        SetRPM1(sounds, p11, p12, enumMakeId)
    elseif engineSoundConfig then
        SetRPMNew(sounds, p11, p12, enumMakeId, gear, engineSoundConfig)
    else
        SetRPM3(sounds, p11, p12, enumMakeId)
    end
end

local function UpdateGearsAndRPM(vehiclePacket, p13, p14, p15, p16)
    local v17 = math.abs(p14)
    local Gear = vehiclePacket.Gear
    local LastGear = vehiclePacket.LastGear
    local t3 = vehiclePacket.t3
    local LastRPM = vehiclePacket.LastRPM

    if vehiclePacket.ManualGear then
        if vehiclePacket._shiftUp then
            vehiclePacket.Gear += 1
            vehiclePacket._shiftUp = nil
        end

        if vehiclePacket._shiftDown then
            vehiclePacket.Gear -= 1
            vehiclePacket._shiftDown = nil
        end

        vehiclePacket.Gear = math.clamp(vehiclePacket.Gear, 1, #p13 - 2)
        Gear = vehiclePacket.Gear
    end

    local UpshiftRPM = vehiclePacket.UpshiftRPM or 6000
    local DownshiftRPM = vehiclePacket.DownshiftRPM or 3400
    local ShiftTime = vehiclePacket.ShiftTime or 0.26

    if ShiftTime <= 0 then
        ShiftTime = 0.26
    end

    local SmartDownshiftBuffer = vehiclePacket.SmartDownshiftBuffer
    local v18 = v17 / (vehiclePacket.Wheels[1].Model.PrimaryPart.Size.Y / 2.9) * 1000 / 3600 / 0.34
    local v19

    if LastGear ~= Gear then
        v19 = p13[2 + LastGear] * (1 - t3 * t3) + p13[2 + Gear] * t3 * t3
        t3 += p16 / ShiftTime
        vehiclePacket.t3 = t3

        if t3 >= 1 then
            vehiclePacket.LastGear = Gear
            vehiclePacket.t3 = 0
        end
    else
        v19 = p13[2 + Gear]
    end

    local rpmVisual = v18 * p13[1] * v19 * 60 / 6.283185307179586
    local lastRPM = v18 * p13[1] * p13[2 + Gear] * 60 / 6.283185307179586
    local v20 = v18 * p13[1] * p13[1 + Gear] * 60 / 6.283185307179586
    local v21 = lastRPM - LastRPM

    if not vehiclePacket.NoGears and not vehiclePacket.ManualGear then
        if p14 < 0 then
            if v21 > 0 and UpshiftRPM < lastRPM then
                if Gear < #p13 - 2 then
                    vehiclePacket.Gear = Gear + 1

                    if vehiclePacket.onGearShift then
                        vehiclePacket:onGearShift(vehiclePacket.Gear, Gear)
                    end
                elseif p15 == 1 and SmartDownshiftBuffer then
                    if v20 < UpshiftRPM - SmartDownshiftBuffer and Gear > 1 and p13[1 + Gear] > p13[2 + Gear]
                        or (p15 ~= 1 or not SmartDownshiftBuffer) and v21 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                        vehiclePacket.Gear = Gear - 1

                        if vehiclePacket.onGearShift then
                            vehiclePacket:onGearShift(vehiclePacket.Gear, Gear)
                        end
                    end
                elseif p15 == 1 then
                    if not SmartDownshiftBuffer and v21 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                        vehiclePacket.Gear = Gear - 1

                        if vehiclePacket.onGearShift then
                            vehiclePacket:onGearShift(vehiclePacket.Gear, Gear)
                        end
                    end
                elseif v21 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                    vehiclePacket.Gear = Gear - 1

                    if vehiclePacket.onGearShift then
                        vehiclePacket:onGearShift(vehiclePacket.Gear, Gear)
                    end
                end
            elseif p15 == 1 then
                if SmartDownshiftBuffer
                    and v20 < UpshiftRPM - SmartDownshiftBuffer
                    and Gear > 1
                    and p13[1 + Gear] > p13[2 + Gear]
                    or (p15 ~= 1 or not SmartDownshiftBuffer) and v21 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                    vehiclePacket.Gear = Gear - 1

                    if vehiclePacket.onGearShift then
                        vehiclePacket:onGearShift(vehiclePacket.Gear, Gear)
                    end
                end
            elseif (p15 ~= 1 or not SmartDownshiftBuffer) and v21 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                vehiclePacket.Gear = Gear - 1

                if vehiclePacket.onGearShift then
                    vehiclePacket:onGearShift(vehiclePacket.Gear, Gear)
                end
            end
        elseif p15 == 1 and SmartDownshiftBuffer then
            if v20 < UpshiftRPM - SmartDownshiftBuffer and Gear > 1 and p13[1 + Gear] > p13[2 + Gear]
                or (p15 ~= 1 or not SmartDownshiftBuffer) and v21 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                vehiclePacket.Gear = Gear - 1

                if vehiclePacket.onGearShift then
                    vehiclePacket:onGearShift(vehiclePacket.Gear, Gear)
                end
            end
        elseif p15 == 1 then
            if not SmartDownshiftBuffer and v21 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
                vehiclePacket.Gear = Gear - 1

                if vehiclePacket.onGearShift then
                    vehiclePacket:onGearShift(vehiclePacket.Gear, Gear)
                end
            end
        elseif v21 < 0 and lastRPM < DownshiftRPM and Gear > 1 then
            vehiclePacket.Gear = Gear - 1

            if vehiclePacket.onGearShift then
                vehiclePacket:onGearShift(vehiclePacket.Gear, Gear)
            end
        end
    end

    local v22 = rpmVisual

    if p14 > 0 and vehiclePacket.ReverseRPMPitchMult then
        v22 *= vehiclePacket.ReverseRPMPitchMult
    end

    SetRPM(
        vehiclePacket.SoundType,
        vehiclePacket.EnumMakeId,
        vehiclePacket.Sounds,
        v22,
        p15,
        Gear,
        vehiclePacket.engineSoundConfig
    )
    vehiclePacket.rpmVisual = rpmVisual
    vehiclePacket.rpmVisualMax = 7000
    vehiclePacket.LastRPM = lastRPM

    if vehiclePacket.ManualGear then
        local _rpmLimit = vehiclePacket._rpmLimit or 6000

        vehiclePacket._rpmLimitMult = if lastRPM <= _rpmLimit then 1 else math.clamp(_rpmLimit / lastRPM, 0, 1)
    end

    if vehiclePacket.turboIntakeSound then
        local v23 = math.clamp(vehiclePacket.rpmVisual / vehiclePacket.rpmVisualMax, 0, 1) ^ 3

        if p15 <= 0 then
            v23 = 0
        end

        local v24 = v23 * vehiclePacket.maxTurboIntakeSoundVolume

        vehiclePacket.turboIntakeSound.Volume = vehiclePacket.turboIntakeSound.Volume + (v24 - vehiclePacket.turboIntakeSound.Volume) * 0.1

        if Gear < vehiclePacket.Gear and vehiclePacket.turboBlowOff then
            vehiclePacket.turboBlowOff.PlaybackSpeed = 1 + (math.random() * 0.15 - 0.075)
            vehiclePacket.turboBlowOff:Play()
        end
    end

    return Gear, v19
end

local function updateFOV(vehiclePacket)
    local LastFakeGear = vehiclePacket.LastFakeGear or 1
    local speed = vehiclePacket.Model.Engine.AssemblyLinearVelocity.Magnitude
    local v25 = LastFakeGear ^ 0.5 * (speed / 120)

    if v25 ~= v25 then
        v25 = 0
    end

    local v26 = math.clamp(v25, 0, 3)
    local v27 = (v26 < 0.825155 and v26 * v26 * v26 or 1 - math.exp(-v26)) * 30 + 70
    local FieldOfView = CurrentCamera.FieldOfView

    CurrentCamera.FieldOfView = FieldOfView + (v27 - FieldOfView) * 0.7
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

function AlexChassis.onGearShift(vehiclePacket, gear, p17)
    if vehiclePacket.EnumMakeId == EnumMake.Venom
        or vehiclePacket.EnumMakeId == EnumMake.Polaire
        or vehiclePacket.EnumMakeId == EnumMake.Samurai then
        Audio.ObjectLocal(vehiclePacket.Model.PrimaryPart, 18128231812, {
            Volume = 0.5,
            Pitch = 1
        })

        local Model = vehiclePacket.Model
        local Color

        if vehiclePacket.EnumMakeId == EnumMake.Samurai then
            local Body = Model.Model:FindFirstChild("Body")

            if Body then
                Color = Body.Color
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

    local GearShiftRemote = vehiclePacket.Model:FindFirstChild("GearShiftRemote")

    if GearShiftRemote then
        GearShiftRemote:FireServer(gear, p17)
    end
end

function AlexChassis.toggleSirens()
    PoliceLights = not PoliceLights
    -- decoded: "fbwzh3ml"
    remote:FireServer(
        "f" .. "" .. ("uqixbk"):sub(5, 5):reverse() .. "" .. "" .. ("n1izwk1wr"):sub(4, 5):reverse():reverse():reverse() .. "" .. "h3ml",
        "PoliceLights",
        PoliceLights
    )
end

function AlexChassis.toggleHeadlights()
    remote:FireServer("fbwzh3ml", "Lights")
end

function AlexChassis.setHandbrakeEnabled(handBrake2)
    handBrake = handBrake2
    ChassisShared.HandBrake = handBrake2
end

function AlexChassis.DriveToPosition(vehiclePacket, driveToPosition, p18)
    p18 = p18 or {}
    vehiclePacket.DriveToPosition = driveToPosition
    vehiclePacket.DriveToPositionArrivalRadius = p18.arrivalRadius or 4
    vehiclePacket.DriveToPositionOnReached = p18.onReached
end

function AlexChassis.StopDriveToPosition(vehiclePacket)
    vehiclePacket.DriveToPosition = nil
    vehiclePacket.DriveToPositionOnReached = nil
end

function AlexChassis.runAction(p19)
    if p19 then
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

        if LocalVehiclePacket.Make == "Firetruck" then
            -- decoded: "fbwzh3ml"
            remote:FireServer(
                "f" .. ("ybkuwq"):sub(2, 2):reverse() .. "" .. "" .. ("m2wylta"):sub(3, 3):reverse() .. "" .. "" .. ("qzh4dm"):sub(2, 2):reverse():reverse():reverse() .. "" .. "h3ml",
                "FiretruckWater",
                true
            )
        elseif LocalVehiclePacket.Make == "TheAgent" then
            AlexChassis.AttemptFireMissile(LocalVehiclePacket)
        else
            if p19 == "Jump" then
                if LocalVehiclePacket.AreTiresPopped then
                    return
                end

                local Engine = LocalVehiclePacket.Model.Engine
                local v28 = math.abs((Engine.Velocity:Dot(Engine.CFrame.LookVector)))
                local v29 = SpeedometerUtils.sToH(SpeedometerUtils.studsToMi(v28))
                local jumpMaxMph = LocalVehiclePacket.jumpMaxMph or 500
                local jumpBaseAmount = LocalVehiclePacket.jumpBaseAmount or 40
                local jumpMaxAmount = LocalVehiclePacket.jumpMaxAmount or 75
                local v30 = math.clamp(v29 / jumpMaxMph, 0, 1)
                local y = jumpMaxAmount - (jumpMaxAmount - jumpBaseAmount) * v30

                Engine:ApplyImpulse(Vector3.new(0, y, 0) * Engine.AssemblyMass)
                VehicleUtils.vehicleEffect("Jump", LocalVehiclePacket.Model)
                -- decoded: "fbwzh3ml"
                remote:FireServer("f" .. ("bwbl2kz"):sub(2, 3):reverse():reverse():reverse() .. "" .. "zh3ml", "Jump")
                LocalVehiclePacket._lastJumpAt = os.clock()

                return true
            end

            -- decoded: "fbwzh3ml"
            remote:FireServer(
                "f" .. ("hc6awbr"):sub(5, 6):reverse() .. "" .. "" .. ("kzj0xt"):sub(2, 2):reverse():reverse():reverse() .. "" .. "" .. ("h4ghj"):sub(4, 4):reverse():reverse():reverse() .. "" .. "" .. ("gpo3n"):sub(4, 4):reverse():reverse():reverse() .. "" .. "ml",
                "Action"
            )
        end
    elseif ChassisShared.VehicleMake == "Firetruck" then
        -- decoded: "fbwzh3ml"
        remote:FireServer(
            "f" .. ("nby"):sub(2, 2):reverse():reverse():reverse() .. "" .. "" .. ("yzwtht"):sub(2, 3):reverse() .. "" .. "" .. ("qsp3hqq"):sub(4, 5):reverse():reverse():reverse() .. "" .. "ml",
            "FiretruckWater",
            false
        )
    end
end

local function getTransparencyPredicateForHumanoid(humanoid)
    assert(humanoid, "missing humanoid")

    return function(p20)
        if p20.Parent ~= humanoid.Parent then
            return true
        end

        local Limb = humanoid:GetLimb(p20)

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

local function getLockedInsideCameraCFrame(vehiclePacket)
    local Model = vehiclePacket.Model

    if vehiclePacket.InsideCameraLockMode == "gap" then
        local SpoilerPart = Model:FindFirstChild("SpoilerPart")
        local CamAttachment = if SpoilerPart == nil or not SpoilerPart:GetAttribute("GapCam") then nil else SpoilerPart:FindFirstChild("CamAttachment", true)

        if CamAttachment then
            return CamAttachment.WorldCFrame
        end
    end

    local InsideCamera = Model:FindFirstChild("InsideCamera")

    return if InsideCamera then InsideCamera.CFrame else nil
end

function AlexChassis.unlockInsideCamera(vehiclePacket)
    vehiclePacket = vehiclePacket or VehicleUtils.GetLocalVehiclePacket()

    if not vehiclePacket or not vehiclePacket.IsCameraLocked then
        return
    end

    AlexChassis.UnlockCamera(vehiclePacket)
    vehiclePacket.InsideCameraLockMode = nil

    local Character = LocalPlayer.Character

    if Character then
        local Humanoid = Character:FindFirstChild("Humanoid")
        local popInvisible = CharacterUtils.popInvisible

        assert(Humanoid, "missing humanoid")
        popInvisible(Character, function(p20)
            if p20.Parent ~= Humanoid.Parent then
                return true
            end

            local Limb = Humanoid:GetLimb(p20)

            if Limb ~= Enum.Limb.LeftArm and Limb ~= Enum.Limb.RightArm then
                return true
            end

            return false
        end)
    end
end

function AlexChassis.toggleInsideCamera(vehiclePacket)
    vehiclePacket = vehiclePacket or VehicleUtils.GetLocalVehiclePacket()

    if not vehiclePacket or vehiclePacket.Passenger then
        return
    end

    if vehiclePacket.IsCameraLocked then
        if (vehiclePacket.InsideCameraLockMode or "inside") == "inside" then
            local SpoilerPart = vehiclePacket.Model:FindFirstChild("SpoilerPart")

            if if SpoilerPart == nil or not SpoilerPart:GetAttribute("GapCam") then nil else SpoilerPart:FindFirstChild("CamAttachment", true) then
                vehiclePacket.InsideCameraLockMode = "gap"

                return
            end
        end

        AlexChassis.unlockInsideCamera(vehiclePacket)
    else
        AlexChassis.LockCamera(vehiclePacket)

        local Character = LocalPlayer.Character

        if Character then
            local Humanoid = Character:FindFirstChild("Humanoid")
            local setInvisible = CharacterUtils.setInvisible

            assert(Humanoid, "missing humanoid")
            setInvisible(Character, function(p20)
                if p20.Parent ~= Humanoid.Parent then
                    return true
                end

                local Limb = Humanoid:GetLimb(p20)

                if Limb ~= Enum.Limb.LeftArm and Limb ~= Enum.Limb.RightArm then
                    return true
                end

                return false
            end)
        end
    end
end

function AlexChassis.init(p21)
    ScreenGui = p21.ScreenGui
end

function AlexChassis.SetGravity(vehiclePacket, gravity)
    local v31 = vehiclePacket.Model:FindFirstChild("Engine").AssemblyMass * 9.81 * 20
    local v32 = 1 - gravity / 196.20000000000002

    if v31 ~= v31 then
        v31 = 0
    end

    if v32 ~= v32 then
        v32 = 0
    end

    vehiclePacket.gravityOffset = v31 * v32
end

function AlexChassis.VehicleEnter(vehiclePacket)
    local Passenger = vehiclePacket.Passenger
    local Character = LocalPlayer.Character
    local Humanoid = Character.Humanoid
    local seatMaid = vehiclePacket.seatMaid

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
        updateFOV(vehiclePacket)
    end))
    vehiclePacket.EnumMakeId = EnumMake[vehiclePacket.Make]

    local v33 = true

    if vehiclePacket.EnumMakeId == EnumMake.ATV or vehiclePacket.EnumMakeId == EnumMake.Volt then
        vehiclePacket.NoLook = true
    elseif vehiclePacket.Seat:FindFirstChild("Turret") then
        v33 = false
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

    if v33 then
        local carSitTrack = CharacterAnim.getCarSitTrack()

        carSitTrack:Play()
        seatMaid:GiveTask(function()
            carSitTrack:Stop()
        end)
    end

    local Steer = vehiclePacket.Model:FindFirstChild("Steer")

    if Steer then
        local Offset = Steer:FindFirstChild("Offset")

        if Offset then
            vehiclePacket.SteerOffset = Offset.Value
        end
    end

    local Model = vehiclePacket.Model

    if not vehiclePacket.Seat:FindFirstChild("Visible") then
        local Head = Character:FindFirstChild("Head")

        if Head then
            local Decal = Head:FindFirstChildOfClass("Decal")

            if Decal then
                Decal.Transparency = 1
            end
        end
    end

    ChassisShared.VehicleMake = vehiclePacket.Make

    if Passenger then
        return
    end

    t5 = { 0, 0, 0, 0, 0, 0 }
    handBrake = false
    v1 = false
    ChassisShared.HandBrake = false
    v2 = false

    local Engine = Model.Engine

    PoliceLights = vehiclePacket.PoliceLights
    AlexChassis.SetGravity(vehiclePacket, 100)

    local Rotate = ChassisAngularVelocity.new(Engine, "Rotate")

    Rotate.AngularVelocity = Vector3.new(0, 0, 0)
    Rotate.MaxTorque = new2(vehiclePacket.Mass, (1/0), vehiclePacket.Mass)
    vehiclePacket.Rotate = Rotate
    vehiclePacket.Traction = 1
    vehiclePacket.LastForward = 0
    vehiclePacket.RotY = 0
    vehiclePacket.LastDrift = 0
    vehiclePacket.vHeading = 0
    vehiclePacket.vGrass = 0
    vehiclePacket.vAsphalt = 0
    vehiclePacket.vSandstone = 0
    vehiclePacket.Gear = 1
    vehiclePacket.LastGear = 1
    vehiclePacket.LastRPM = 0
    vehiclePacket.t3 = 0
    vehiclePacket.AreTiresPopped = false
    vehiclePacket.PopTires = AlexChassis.PopTires
    vehiclePacket._flagBrakelightsEnabled = false
    vehiclePacket._flagHeadlightsEnabled = false

    if vehiclePacket.Make ~= "Volt" then
        vehiclePacket.IK = R15IKv2.BuildPacketArms(Character)
    end

    if vehiclePacket.Make == "TheRattler" then
        vehiclePacket.SpringEngineRattle = Spring.new(Vector3.new(), Vector3.new(), 0.6, 30)
        vehiclePacket.SpringEngineFlaps = Spring.new(0, 0, 0.8, 15)
        vehiclePacket.LastEngineRattle = os.clock()
        vehiclePacket.RattleFire = {}
        vehiclePacket.RattleSmoke = {}

        for _, child in ipairs(Model.Preset.RattlerEngine.EngineGold:GetChildren()) do
            if child:IsA("Attachment") then
                table.insert(vehiclePacket.RattleFire, child.Fire)
                table.insert(vehiclePacket.RattleSmoke, child.Smoke)
                child.Fire.Enabled = false
                child.Smoke.Enabled = false
            end
        end
    elseif vehiclePacket.Make == "Blackbeard" then
        vehiclePacket.LastEngineRattle = os.clock()
        vehiclePacket.RattleMotors = {}
        vehiclePacket.SpringEngineRattle = Spring.new(Vector3.new(), Vector3.new(), 0.6, 30)
        vehiclePacket.RattleParticles = {}

        for _, child in Model.Preset.RattlerEngine:GetChildren() do
            local Motor = child:FindFirstChildOfClass("Motor")

            if Motor and Motor.Name:match("Engine$") then
                table.insert(vehiclePacket.RattleMotors, {
                    motor = Motor
                })
            end
        end

        for _, child in Model.Preset.RattlerEngine.SecondBody:GetChildren() do
            if child:IsA("Attachment") then
                local ParticleEmitter = child:FindFirstChildWhichIsA("ParticleEmitter")

                if ParticleEmitter then
                    table.insert(vehiclePacket.RattleParticles, ParticleEmitter)
                    ParticleEmitter.Enabled = false
                end
            end
        end
    elseif vehiclePacket.Make == "Shogun" then
        vehiclePacket.LastEngineRattle = os.clock()
        vehiclePacket.RattleMotors = {}
        vehiclePacket.SpringEngineRattle = Spring.new(Vector3.new(), Vector3.new(), 0.6, 30)

        for _, child in Model.Preset.RattlerEngine:GetChildren() do
            local Motor = child:FindFirstChildOfClass("Motor")

            if Motor and Motor.Name:match("Engine$") then
                table.insert(vehiclePacket.RattleMotors, {
                    motor = Motor
                })
            end
        end

        vehiclePacket.RattleParticles = {}

        for _, descendant in Model.Model:FindFirstChild("SecondBody"):GetDescendants() do
            if descendant:IsA("ParticleEmitter") then
                table.insert(vehiclePacket.RattleParticles, descendant)
                descendant.Enabled = false
            end
        end

        vehiclePacket.BrakeTrails = {}

        for _, child in Model.Model:FindFirstChild("BrakelightGlass"):GetChildren() do
            if child:IsA("Trail") then
                table.insert(vehiclePacket.BrakeTrails, child)
                child.Enabled = false
            end
        end
    elseif vehiclePacket.Make == "BlackWidow" or vehiclePacket.Make == "Renesis" then
        vehiclePacket.LastEngineRattle = os.clock()
        vehiclePacket.RattleMotors = {}
        vehiclePacket.SpringEngineRattle = Spring.new(Vector3.new(), Vector3.new(), 0.6, 30)

        for _, child in Model.Preset.RattlerEngine:GetChildren() do
            local Motor = child:FindFirstChildOfClass("Motor")

            if Motor and Motor.Name:match("Engine$") then
                table.insert(vehiclePacket.RattleMotors, {
                    motor = Motor
                })
            end
        end

        vehiclePacket.RattleParticles = {}

        for _, particleEmitter in Model.Preset.RattlerEngine.Metal:QueryDescendants("ParticleEmitter") do
            table.insert(vehiclePacket.RattleParticles, particleEmitter)
            particleEmitter.Enabled = false
        end
    elseif vehiclePacket.Make == "Bluebird" then
        vehiclePacket.SpringEngineRattle = Spring.new(Vector3.new(), Vector3.new(), 0.6, 30)
        vehiclePacket.SpringEngineFlaps = Spring.new(0, 0, 0.8, 15)
        vehiclePacket.LastEngineRattle = os.clock()
        vehiclePacket.RattleFire = {}

        for _, child in ipairs(Model.Preset.RattlerEngine.EngineMetal:GetChildren()) do
            if child:IsA("Attachment") then
                local Fire = child:FindFirstChild("Fire")

                if Fire then
                    table.insert(vehiclePacket.RattleFire, Fire)
                    Fire.Enabled = false
                end
            end
        end

        vehiclePacket.BluebirdSupercharger = Audio.ObjectLocal(Model.Engine, 78492749956905, {
            Volume = 0,
            Looped = true,
            RollOffMaxDistance = 352
        })
        seatMaid:GiveTask(function()
            if vehiclePacket.BluebirdSupercharger then
                vehiclePacket.BluebirdSupercharger:Destroy()
            end
        end)
    elseif vehiclePacket.Make == "JBX0031" then
        vehiclePacket.ThrusterFlames = true
        AlexChassis.UpdateThrusterFlames(Model, 0, 0, 0, {
            vehicleEnter = true
        })
    elseif vehiclePacket.Make == "Velociraptor" then
        local CaveFire = Model.Model:FindFirstChild("CaveFire")

        if CaveFire then
            vehiclePacket.CaveFireGlow = CaveFire
            vehiclePacket.CaveFireGlowAlpha = 0
            vehiclePacket.RattleParticles = {}

            for _, child in CaveFire:GetChildren() do
                if child:IsA("Attachment") then
                    for _, child in child:GetChildren() do
                        if child:IsA("ParticleEmitter") then
                            table.insert(vehiclePacket.RattleParticles, child)
                            child.Enabled = false
                        end
                    end
                end
            end
        end
    elseif vehiclePacket.Make == "Wedge"
        or vehiclePacket.Make == "Manta"
        or vehiclePacket.Make == "Katana"
        or vehiclePacket.Make == "WYNDR"
        or vehiclePacket.Make == "Polaire"
        or vehiclePacket.Make == "Samurai"
        or vehiclePacket.Make == "Gromitt" then
        local sound = Audio.ObjectLocal(Model.Engine, 132884974895700, {
            Volume = 0,
            Looped = true,
            RollOffMinDistance = 16,
            RollOffMaxDistance = 512,
            RollOffMode = Enum.RollOffMode.InverseTapered
        })

        vehiclePacket.maxTurboIntakeSoundVolume = 0.2

        if vehiclePacket.Make == "Manta" or vehiclePacket.Make == "Polaire" or vehiclePacket.Make == "Samurai" then
            vehiclePacket.maxTurboIntakeSoundVolume = 0.1
        elseif vehiclePacket.Make == "Gromitt" then
            vehiclePacket.maxTurboIntakeSoundVolume = 0.05
        end

        local sound2 = Audio.ObjectLocal(Model.Engine, 118282536530342, {
            Volume = 0.2,
            DoNotPlay = true,
            RollOffMinDistance = 16,
            RollOffMaxDistance = 512,
            RollOffMode = Enum.RollOffMode.InverseTapered
        })

        vehiclePacket.turboIntakeSound = sound
        vehiclePacket.turboBlowOff = sound2
        seatMaid:GiveTask(function()
            sound:Destroy()
            sound2:Destroy()
        end)
    end

    if vehiclePacket.Make == "Renesis" then
        vehiclePacket.BrakeTrails = {}

        local Brakelights = Model.Model:FindFirstChild("Brakelights")

        if Brakelights then
            for _, child in Brakelights:GetChildren() do
                if child:IsA("Trail") then
                    table.insert(vehiclePacket.BrakeTrails, child)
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

        vehiclePacket.maxTurboIntakeSoundVolume = 0.1

        local sound4 = Audio.ObjectLocal(Model.Engine, 118282536530342, {
            Volume = 0.2,
            DoNotPlay = true,
            RollOffMinDistance = 16,
            RollOffMaxDistance = 512,
            RollOffMode = Enum.RollOffMode.InverseTapered
        })

        vehiclePacket.turboIntakeSound = sound3
        vehiclePacket.turboBlowOff = sound4
        seatMaid:GiveTask(function()
            sound3:Destroy()
            sound4:Destroy()
        end)
    end

    vehiclePacket.Sounds.DriftSqueal.Volume = 0

    for _, sound5 in pairs(vehiclePacket.Sounds) do
        if not sound5.IsPlaying then
            sound5:Play()
        end
    end

    vehiclePacket.setForward = AlexChassis.setForward
    vehiclePacket.setBackward = AlexChassis.setBackward
    vehiclePacket.onGearShift = AlexChassis.onGearShift
    raycastParams.IgnoreWater = vehiclePacket.EnumMakeId ~= EnumMake.Delorean
        and vehiclePacket.EnumMakeId ~= EnumMake.Blackbeard
end

function AlexChassis.VehicleLeave(vehiclePacket)
    local Passenger = vehiclePacket.Passenger

    CurrentCamera.FieldOfView = 70

    if vehiclePacket.Sounds then
        local Outside = t4.Outside

        for key, value in next, t2 do
            for _, v34 in next, value do
                t1[key][v34] = Outside[key][v34]
            end
        end

        for _, sound in pairs(vehiclePacket.Sounds) do
            sound.Volume = 0
        end

        vehiclePacket.Sounds.DriftSqueal:Stop()
    end

    AlexChassis.unlockInsideCamera(vehiclePacket)

    if Passenger then
        return
    end

    vehiclePacket.Rotate:Destroy()
    vehiclePacket.Lift.Force = Vector3.new(0, 0, 0)

    for _, engineThruster in vehiclePacket.EngineThrusters do
        engineThruster.Drive.Force = Vector3.new(0, 0, 0)
        engineThruster.Friction.Force = Vector3.new(0, 0, 0)
    end

    vehiclePacket.IK = nil

    for _, wheel in vehiclePacket.Wheels do
        wheel.Thruster.Force = Vector3.new(0, 0, 0)
    end

    if vehiclePacket.RattleSmoke then
        for _, value in vehiclePacket.RattleSmoke do
            value.Enabled = false
        end
    end

    if vehiclePacket.RattleFire then
        for _, value in vehiclePacket.RattleFire do
            value.Enabled = false
        end
    end

    if vehiclePacket.RattleParticles then
        for _, rattleParticle in vehiclePacket.RattleParticles do
            rattleParticle.Enabled = false
        end
    end

    if vehiclePacket.ThrusterFlames then
        AlexChassis.UpdateThrusterFlames(vehiclePacket.Model, 0, 0, 0, {
            vehicleLeave = true
        })
    end

    if vehiclePacket.CaveFireGlow then
        vehiclePacket.CaveFireGlowAlpha = 0
        vehiclePacket.CaveFireGlow.Color = start
    end

    if vehiclePacket.BrakeTrails then
        for _, brakeTrail in vehiclePacket.BrakeTrails do
            brakeTrail.Enabled = false
        end
    end

    VehicleUtils.setBrakelightsEnabled(vehiclePacket.Model, false)

    local Parent = vehiclePacket.Model.Parent and vehiclePacket.Model.Preset:FindFirstChild("Rudder")

    if Parent then
        DoorUtils.setPctOpen(Parent, 0.5)
    end

    if vehiclePacket._haptic then
        vehiclePacket._haptic:Destroy()
        vehiclePacket._haptic = nil
    end
end

local color = Color3.fromRGB(204, 142, 105)
local color2 = Color3.fromRGB(68, 54, 43)
local t6 = {}

local function getThrusterLightsState(vehiclePacket)
    local thrusterLightsState = t6[vehiclePacket]

    if not thrusterLightsState then
        thrusterLightsState = {
            part = nil,
            activeTween = nil,
            isOn = false,
            hotUntil = 0
        }
        t6[vehiclePacket] = thrusterLightsState
    end

    if thrusterLightsState.part ~= nil and thrusterLightsState.part.Parent ~= nil then
        return thrusterLightsState
    end

    local ThrusterLights = vehiclePacket.Model:FindFirstChild("ThrusterLights")

    if ThrusterLights and ThrusterLights:IsA("BasePart") then
        thrusterLightsState.part = ThrusterLights
    else
        thrusterLightsState.part = nil
    end

    return thrusterLightsState
end

local function setThrusterLightsEnabled(vehiclePacket, isOn)
    local thrusterLightsState = getThrusterLightsState(vehiclePacket)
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

function AlexChassis.UpdateThrusterFlames(vehiclePacket, p22, p23, p24, p25)
    p25 = p25 or {}

    local t11 = t7[vehiclePacket]

    if not t11 then
        local Thrusters = vehiclePacket.Model:FindFirstChild("Thrusters")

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
        t7[vehiclePacket] = t11
    end

    local centerFlame = t11.centerFlame
    local rightFlame = t11.rightFlame
    local leftFlame = t11.leftFlame
    local total = 0
    local v35, v36, v37

    if p23 > 0 or p25.client and t5[2] > 0 then
        v36 = true
        total += 1
    end

    if p23 < 0 or p25.client and t5[4] > 0 then
        v37 = true
        total += 1
    end

    if p22 > 0 then
        v35 = true
        total += 1
    elseif p24 < 1 and p24 > -1 then
        v37 = nil
        v36 = nil
        total = 0
    end

    centerFlame.Enabled = v35 == true

    if p22 > 0 or p24 < 0 then
        rightFlame.Enabled = v37 == true
        leftFlame.Enabled = v36 == true
    else
        rightFlame.Enabled = v36 == true
        leftFlame.Enabled = v37 == true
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

    local thrusterLightsState = getThrusterLightsState(vehiclePacket)

    if p25.vehicleLeave then
        t7[vehiclePacket] = nil
        thrusterLightsState.hotUntil = 0
        setThrusterLightsEnabled(vehiclePacket, false)
        task.delay(0.25, function()
            if t6[vehiclePacket] == thrusterLightsState and not thrusterLightsState.isOn then
                t6[vehiclePacket] = nil
            end
        end)

        return total
    end

    if p25.vehicleEnter then
        thrusterLightsState.hotUntil = os.clock() + 2.5
        setThrusterLightsEnabled(vehiclePacket, true)
    else
        local now = os.clock()

        if total > 0 then
            thrusterLightsState.hotUntil = now + 2.5
        end

        setThrusterLightsEnabled(vehiclePacket, total > 0 or now < thrusterLightsState.hotUntil)
    end

    return total
end

function AlexChassis.UpdateWheelLowQuality(_, p27, p28, p29)
    local Engine = p28.Engine
    local _CFrame = Engine.CFrame
    local Part = p28.Part
    local _CFrame2 = Part.CFrame
    local v38 = _CFrame:ToObjectSpace(_CFrame2)
    local lateralRotateOffset = p28.lateralRotateOffset or 0
    local lateralOffset = p28.lateralOffset or 0
    local v39 = if v38.X > 0 then 1 else -1
    local cframe2 = CFrame.new(lateralRotateOffset * v39, 0, 0)

    _CFrame2 *= CFrame.new(lateralOffset * v39, 0, 0)

    local cframe = _CFrame2 * cframe2
    local p = cframe.p
    local Motor = Part.Motor
    local raycastResult = workspace:Raycast(p, cframe:VectorToWorldSpace(Vector3.new(0, -1, 0)) * p27, raycastParams2)
    local Position = if raycastResult then raycastResult.Position else nil
    local v40 = if Position then (Position - p).magnitude else p27
    local v41 = -min(v40, p27) + Motor.Part0.Size.Y * 0.5
    local cframe3 = new(0, v41, 0)

    if v38.Z < 0 then
        cframe3 *= Angles(0, Engine.AssemblyAngularVelocity.Y * 0.5, 0)
    end

    Motor.C1 = cframe3 * cframe2 * Angles(p29, 0, 0)

    local BridgeMotor = Part:FindFirstChild("BridgeMotor")

    if BridgeMotor then
        local bridgeXOffset = p28.bridgeXOffset or 0
        local bridgeYOffset = p28.bridgeYOffset or 0
        local bridgeLocalYOffset = p28.bridgeLocalYOffset or 0

        BridgeMotor.C1 = CFrame.new(bridgeXOffset * v39, bridgeYOffset + bridgeLocalYOffset, 0) * CFrame.lookAt(
            Vector3.new(0, 0, 0),
            (Vector3.new(v38.X, v41 - bridgeLocalYOffset, 0))
        )
    end
end

function AlexChassis.UpdateSoundLowQuality(vehiclePacket, p30, p31)
    if vehiclePacket.EnumMakeId == nil then
        vehiclePacket.EnumMakeId = EnumMake[vehiclePacket.Make]
    end

    UpdateGearsAndRPM(vehiclePacket, p30, p31.Z, -math.sign(p31.Z), 0.016666666666666666)
end

local function IsNaN(p32)
    return p32 ~= p32
end

local function UpdateThruster(vehiclePacket, wheel, engineThruster, p33)
    local Part = wheel.Part
    local Engine = wheel.Engine
    local _CFrame = Engine.CFrame
    local _CFrame2 = Part.CFrame
    local v42 = _CFrame:ToObjectSpace(_CFrame2)
    local lateralRotateOffset = wheel.lateralRotateOffset or 0
    local lateralOffset = wheel.lateralOffset or 0
    local v43 = if v42.X > 0 then 1 else -1
    local cframe2 = CFrame.new(lateralRotateOffset * v43, 0, 0)
    local cframe3 = CFrame.new(lateralOffset * v43, 0, 0)

    _CFrame2 *= cframe3

    local cframe_2 = _CFrame2 * cframe2
    local p = cframe_2.p
    local Velocity = Part.Velocity
    local Motor = Part.Motor
    local Thruster = wheel.Thruster
    local v44 = Part.AssemblyMass * 9.81 * 20
    local Suspension = vehiclePacket.Suspension
    local Bounce = vehiclePacket.Bounce
    local v45 = v44 * Suspension

    if v45 ~= v45 then
        v45 = 0
    end

    local v46 = v45 / Bounce

    if v46 ~= v46 then
        v46 = 0
    end

    local localVelocity = cframe_2:VectorToObjectSpace(Velocity)
    local Height = vehiclePacket.Height
    local GarageSuspensionHeight = vehiclePacket.Model:GetAttribute("GarageSuspensionHeight")

    if GarageSuspensionHeight then
        Height += GarageSuspensionHeight
    end

    local _heightOffset = wheel._heightOffset or 0

    _heightOffset += ((Part:GetAttribute("ThrusterHeightOffset") or 0) - _heightOffset) * (1 - 0.9 ^ (p33 * 60))
    wheel._heightOffset = _heightOffset

    local v47 = Height + _heightOffset

    if vehiclePacket.AreTiresPopped then
        v47 = vehiclePacket.Height - 0.5
    end

    local Instance, Position
    local raycastResult = workspace:Raycast(p, cframe_2:VectorToObjectSpace(Vector3.new(0, -1, 0)) * v47, raycastParams)

    if raycastResult then
        Instance = raycastResult.Instance
        Position = raycastResult.Position
    end

    local v48 = if Position then (Position - p).Magnitude else v47
    local v49 = vehiclePacket.AreTiresPopped and Part.Parent:FindFirstChild("Rim")
        or Part.Parent:FindFirstChild("TireMesh")
    local v50 = if v49 then v49.Size.Y else 0
    local v51 = -min(v48, v47) + v50 * 0.5
    local Y = Motor.C1.Y
    local v52 = Y + (v51 - Y) * 0.5
    local v53 = new(0, v52, 0) * cframe3
    local Drift = Part:FindFirstChild("Drift")

    if v42.Z < 0 then
        v53 *= Angles(0, vehiclePacket.RotY * 0.4 + Engine.RotVelocity.Y * 0.2, 0)
    elseif Drift and Instance and (handBrake or vehiclePacket.Drift) then
        vehiclePacket._didAnyWheelDrift = true
        Drift.C0 = CFrame.new(0, -v52 + v50 * 0.5, 0)

        for _, child in Drift.Part0:GetChildren() do
            if child:IsA("ParticleEmitter") then
                local v56 = (child:GetAttribute("DriftAccum") or 0) + child.Rate * p33
                local count = math.floor(v56)

                if count > 0 then
                    child:Emit(count)
                end

                child:SetAttribute("DriftAccum", v56 - count)
            end
        end
    end

    local v54 = v53 * cframe2
    local WheelRotation = engineThruster.WheelRotation or 0
    local c1 = v54 * Angles(WheelRotation, 0, 0)

    if c1.x ~= c1.x or c1.y ~= c1.y or c1.z ~= c1.z or abs(c1.x + c1.y + c1.z) > 100 then
        c1 = cframe
    end

    Motor.C1 = c1

    local v55 = 4 / wheel.NumWheels

    if Instance then
        local v57 = localVelocity * v46
        local v58 = v44 * 0.5
        local v59 = -v44 * 0.5
        local v60 = (v47 - min(v48, v47)) ^ 2 * (v45 / v47 ^ 2)

        if localVelocity.magnitude > 0.01 then
            v60 -= v57.Y
        end

        if v60 ~= v60 then
            v60 = 0
        end

        local v61 = v58 < v60 and v58 or v60 < v59 and v59 or v60
        local n10 = 1
        local estimatedPhysicsStepsMult = PhysicsLagService.getEstimatedPhysicsStepsMult()

        if estimatedPhysicsStepsMult >= 1 then
            n10 /= estimatedPhysicsStepsMult
        end

        Thruster.Force = new2(0, v61 * math.clamp(n10, 0, 1) * v55, 0)
    else
        Thruster.Force = Vector3.new(0, 0, 0)
    end

    local BridgeMotor = Part:FindFirstChild("BridgeMotor")

    if BridgeMotor then
        local bridgeXOffset = wheel.bridgeXOffset or 0
        local bridgeYOffset = wheel.bridgeYOffset or 0
        local bridgeLocalYOffset = wheel.bridgeLocalYOffset or 0

        BridgeMotor.C1 = CFrame.new(bridgeXOffset * v43, bridgeYOffset + bridgeLocalYOffset, 0) * CFrame.lookAt(
            Vector3.new(0, 0, 0),
            (Vector3.new(v42.X, v52 - bridgeLocalYOffset, 0))
        )
    end
end

local function fpor2Autopilot(p34, p35, model)
    local magnitude = p35.magnitude

    p35 = p35.unit

    local current = p34
    local magnitude2 = 0
    local ignoreList = { model }
    local n11 = 0
    local position, normal, hit

    repeat
        n11 += 1

        local ray = new3(current, p35 * (magnitude - magnitude2))

        hit, position, normal = FindPartOnRayWithIgnoreList(workspace, ray, ignoreList, false, true)

        if not (hit and hit.CanCollide and hit.Material == Enum.Material.Asphalt) then
            table.insert(ignoreList, hit)
        end

        magnitude2 = (p34 - position).magnitude
        current = position
    until v62 or magnitude - magnitude2 <= 0.001 or n11 > 4

    if not hit then
        position = p34 + p35 * magnitude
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

function AlexChassis.UpdateEngine(vehiclePacket, engineThruster, p36)
    local Model = vehiclePacket.Model
    local CanDrive = engineThruster.CanDrive
    local Engine = engineThruster.Engine
    local _CFrame = Engine.CFrame
    local v63 = Engine.Size * 0.5
    local Rotate = vehiclePacket.Rotate
    local Height = vehiclePacket.Height
    local v64 = Engine.AssemblyMass * 9.81 * 20
    local TurnSpeed = vehiclePacket.TurnSpeed
    local EnumMakeId = vehiclePacket.EnumMakeId
    local localVelocity = _CFrame:VectorToObjectSpace(Engine.AssemblyLinearVelocity)
    local Magnitude = localVelocity.Magnitude
    local now = os.clock()
    local _spinOutAt = vehiclePacket._spinOutAt and now - vehiclePacket._spinOutAt < 3
    local v65 = t5[1] - t5[3]
    local v66 = t5[2] - t5[4]

    if InputUtils.isTouch() then
        if vehiclePacket._useGyroscope and UserInputService.GyroscopeEnabled then
            local Position = UserInputService:GetDeviceGravity().Position
            local v93 = if CurrentCamera.ViewportSize.Y < CurrentCamera.ViewportSize.X then if Position.X >= 0 then Position.Z else -Position.Z else Position.X

            if abs(v93) > 1.5 then
                v93 /= 9.81
            end

            local v94 = math.clamp(v93 * vehiclePacket._useGyroscope, -1, 1)

            v66 = v94 * abs(v94)
        else
            local v95 = math.clamp(GetMoveVector().X, -1, 1)

            v66 = -v95 * abs(v95)
        end
    end

    if _spinOutAt then
        v65 *= 0.5

        if vehiclePacket.AreTiresPopped and vehiclePacket._spinOutLeft ~= nil then
            TurnSpeed = vehiclePacket._pitTurnSpeed or 2
            v66 = if vehiclePacket._spinOutLeft then 1 else -1
        end
    end

    local ForceHardBraking = Model:GetAttribute("ForceHardBraking") == true

    if ForceHardBraking then
        handBrake = true
    end

    if vehiclePacket.LockMovement or Model:GetAttribute("LockMovement") then
        v65 = 0
        v66 = 0
    end

    if vehiclePacket.DriveToPosition and v65 == 0 and v66 == 0 then
        local DriveToPosition = vehiclePacket.DriveToPosition
        local p = _CFrame.p
        local vector = new2(DriveToPosition.X - p.X, 0, DriveToPosition.Z - p.Z)

        if vector.Magnitude <= (vehiclePacket.DriveToPositionArrivalRadius or 4) then
            local DriveToPositionOnReached = vehiclePacket.DriveToPositionOnReached

            vehiclePacket.DriveToPosition = nil
            vehiclePacket.DriveToPositionOnReached = nil

            if DriveToPositionOnReached then
                DriveToPositionOnReached:Fire()
            end

            v65 = 0
            v66 = 0
        else
            local LookVector = _CFrame.LookVector
            local direction = new2(LookVector.X, 0, LookVector.Z).Unit
            local direction2 = vector.Unit
            local dot = direction:Dot(direction2)

            v66 = math.clamp(-(direction.X * direction2.Z - direction.Z * direction2.X) * 2.5, -1, 1)

            if dot > 0.3 then
                v65 = math.min(1, 0.3 + 0.7 * dot)
            else
                v65 = if dot < -0.3 then math.max(-1, -0.3 + 0.7 * dot) else 0
            end
        end
    elseif vehiclePacket.Autopilot then
        local cross = _CFrame.lookVector:Cross(Vector3.new(0, 1, 0))
        local part = fpor2Autopilot(
            _CFrame * new2(0, 0, -v63.Z - abs(localVelocity.Z) * 16 * p36),
            Vector3.new(0, -10, 0),
            Model
        )

        if part then
            local v96 = math.floor((part.CFrame:toObjectSpace(_CFrame).X + part.Size.X * 0.5) / 12)
            local v97 = -part.Size.X * 0.5 + v96 * 12 + 6
            local v98 = if _CFrame.lookVector:Dot(part.CFrame.lookVector) > 0 then 1 else -1
            local dot = (part.CFrame * new2(v97, 0, -part.Size.Z * 0.5 * v98) - _CFrame.p).unit:Dot(cross)
            local v99 = dot * 4

            v66 -= v99 < -1 and -1 or v99 > 1 and 1 or v99

            local v100 = v65 + (1 - abs(dot) ^ 0.16666666666666666) - abs(dot) ^ 4 * 0.3

            v66 = v66 > 1 and 1 or v66 < -1 and -1 or v66
            v65 = v100 > 1 and 1 or v100 < -1 and -1 or v100
        end
    end

    local vHeading = vehiclePacket.vHeading
    local v67 = vHeading + v66 * p36 * 60 - vHeading * (if v66 == 0 then 0.3 else 0.16) * p36 * 60

    vehiclePacket.vHeading = v67
    v67 *= 0.16

    local Cd = vehiclePacket.Cd
    local Crr = vehiclePacket.Crr
    local Cb = vehiclePacket.Cb
    local v68
    local DisableDuration = vehiclePacket.DisableDuration
    local TirePopProportion = vehiclePacket.TirePopProportion
    local VehicleTiresLastPop = Model:GetAttribute("VehicleTiresLastPop") or 0
    local v69 = math.min((Time.GetNowSync() - VehicleTiresLastPop) / DisableDuration, 1)
    local areTiresPopped = v69 < 0.999 and vehiclePacket.Make ~= "AdminNuke"

    if areTiresPopped then
        local v101 = if v69 < TirePopProportion then 0 else (v69 - TirePopProportion) / (1 - TirePopProportion)
        local v102 = (1 - v101) * 200 + v101 * 500

        v68 = v64 * ((Vector3.new(0, 0, 0) - localVelocity) / v102)
        v65 = 0

        if Magnitude > 30 then
            vehiclePacket.LastDrift = tick()
        end
    end

    vehiclePacket.AreTiresPopped = areTiresPopped

    if v66 ~= 0 and v66 / abs(v66) ~= localVelocity.X / abs(localVelocity.X) and abs(localVelocity.X) > 8 then
        vehiclePacket.LastDrift = tick()
    end

    local drift = tick() - vehiclePacket.LastDrift < 0.3

    if EnumMakeId == EnumMake.Volt then
        handBrake = false
        drift = false
    end

    vehiclePacket.Drift = drift

    local v70 = Magnitude > 50 and (handBrake or vehiclePacket.Drift)

    if v70 and vehiclePacket._haptic == nil then
        vehiclePacket._haptic = HapticEffect.basic(0.2, (1/0))
    elseif vehiclePacket._haptic and not v70 then
        vehiclePacket._haptic:Destroy()
        vehiclePacket._haptic = nil
    end

    local n12 = 0
    local Volume = vehiclePacket.Sounds.DriftSqueal.Volume

    if Magnitude > 30 and (drift or handBrake and v66 ~= 0) or _spinOutAt or vehiclePacket.LaunchSpeedMult then
        Volume += (0.3 - Volume) * 0.06
    else
        Volume += (n12 - Volume) * 0.1
    end

    vehiclePacket.Sounds.DriftSqueal.Volume = Volume
    AlexChassis.UpdateForces(vehiclePacket, engineThruster, p36)

    local v71 = localVelocity.Z * p36

    if v71 ~= v71 then
        v71 = 0
    end

    engineThruster.WheelRotation = ((engineThruster.WheelRotation or 0) + v71 / (vehiclePacket.Wheels[1].Model.PrimaryPart.Size.Y * 0.5)) % 6.283185307179586

    local v72 = tanh(abs(localVelocity.magnitude) * 0.03)
    local Traction = vehiclePacket.Traction
    local v73 = (handBrake or drift) and (1 - v72) ^ 2 or 1

    if EnvironmentUtils.getPrecipitation() == EnvironmentConsts.PRECIPITATION_ENUM.Rain then
        v73 *= 0.4
    end

    if _spinOutAt then
        v73 *= 0.6
    end

    local v74 = if v73 < 0.07 then 0.07 else v73
    local v75 = if v74 < Traction then 0.2 else 0.01

    Traction += (v74 - Traction) * v75 * p36 * 60

    if Traction < 0 then
        Traction = 0
    end

    vehiclePacket.Traction = Traction

    local Gears = vehiclePacket.Gears
    local v76 = math.abs(localVelocity.Z)
    local v77, lastFakeGear = UpdateGearsAndRPM(vehiclePacket, Gears, localVelocity.Z, v65, p36)

    vehiclePacket.LastFakeGear = lastFakeGear

    local Instance, Material
    local raycastResult = workspace:Raycast(
        _CFrame * new2(0, 0, v63.Z - 1),
        _CFrame:vectorToWorldSpace(Vector3.new(0, -1, 0)) * Height * 2,
        raycastParams
    )

    if raycastResult then
        Instance = raycastResult.Instance
        Material = raycastResult.Material
    end

    local v78 = vehiclePacket.CanLaunchControl == true

    if v78
        and t5[1] == 1
        and t5[3] == 1
        and v76 < 10
        and not vehiclePacket.LaunchSpeedMult
        and not vehiclePacket.AreTiresPopped then
        if vehiclePacket.LaunchHeldSince == nil then
            vehiclePacket.LaunchHeldSince = os.clock()
        end

        if vehiclePacket.LaunchHoldSound == nil then
            vehiclePacket.LaunchHoldSound = Audio.ObjectLocal(Model.Engine, 115412433949268, {
                Volume = 0,
                Looped = true,
                RollOffMinDistance = 16,
                RollOffMaxDistance = 512,
                RollOffMode = Enum.RollOffMode.InverseTapered
            })
        end

        local volume = math.clamp(vehiclePacket.LaunchHoldSound.Volume + p36 * 0.8, 0, 0.6)

        vehiclePacket.LaunchHoldSound.Volume = volume
        vehiclePacket.LastDrift = tick()
    elseif v78 and vehiclePacket.LaunchHeldSince and os.clock() - vehiclePacket.LaunchHeldSince >= 2 and v65 == 1 then
        print("LAUNCH!")
        vehiclePacket.LaunchHeldSince = nil
        vehiclePacket.LaunchStartedAt = os.clock()
        vehiclePacket.LaunchSpeedMult = 4
        Audio.ObjectLocal(Model.Engine, 15684233147, {
            Volume = 1.5,
            RollOffMaxDistance = 128,
            RollOffMinDistance = 32
        })
    elseif v78 then
        vehiclePacket.LaunchHeldSince = nil

        if vehiclePacket.LaunchHoldSound then
            vehiclePacket.LaunchHoldSound.Volume = 0
        end

        if vehiclePacket.LaunchSpeedMult then
            vehiclePacket.LaunchSpeedMult -= p36 * 3

            if vehiclePacket.LaunchSpeedMult < 1 then
                vehiclePacket.LaunchSpeedMult = nil
            end
        end
    end

    if not vehiclePacket.TractionMag then
        vehiclePacket.TractionMag = t9[EnumMakeId] or 300
    end

    local TractionMag = vehiclePacket.TractionMag
    local v79 = -Cd * localVelocity * Magnitude * new2(0, 0, if v65 < 0 then 80 else 1)
    local v80 = -Crr * localVelocity * Vector3.new(0, 0, 1)
    local v81 = TractionMag * Traction * 150 / 588600 * v64

    v81 *= StableForceUtils.getDamperScale(v81, v64 / 196.20000000000002, StableForceUtils.getExtraHoldTime(p36))

    local vector = -new2(math.clamp(localVelocity.X, -150, 150), 0, 0) * v81

    if EnumMakeId == EnumMake.ATV and math.abs(v80.X) > v64 * 0.05 then
        v80 = Vector3.new(math.clamp(v80.X, -v64 * 0.05, v64 * 0.05), 0, v80.Z)
    end

    local v82 = v64 / 196.20000000000002
    local v83 = -(Cb * (1 + vehiclePacket.GarageBrakes)) * localVelocity.Z / abs(localVelocity.Z)

    if v83 ~= v83 then
        v83 = 0
    end

    local v84 = v83 / 18000 * v82 * Vector3.new(0, 0, 1)

    if ForceHardBraking then
        v84 *= 40
    end

    local v85 = -Cb * 0.3 * localVelocity * Vector3.new(1, 0, 0)
    local Nitro = vehiclePacket.Nitro
    local v86 = (Nitro and 0.17 * v64 or 0) * Vector3.new(0, -0.1, -1)
    local _lastJumpAt = vehiclePacket._lastJumpAt and os.clock() - vehiclePacket._lastJumpAt < 2

    if Nitro then
        if not vehiclePacket.Nitrof1 and not _lastJumpAt then
            vehiclePacket.Nitrof1 = true
            AlexChassis.SetGravity(vehiclePacket, 20)
        elseif _lastJumpAt and vehiclePacket.Nitrof1 then
            vehiclePacket.Nitrof1 = false
            AlexChassis.SetGravity(vehiclePacket, 100)
        end
    elseif (not Nitro or _lastJumpAt) and vehiclePacket.Nitrof1 then
        vehiclePacket.Nitrof1 = false
        AlexChassis.SetGravity(vehiclePacket, 100)
    end

    local v87 = v65 * Vector3.new(0, 0, -1) * Gears[1] * 1 / 0.34 * 750
    local v88 = if vehiclePacket.NoGears then v65 > 0 and Gears[1] or Gears[2] else v65 > 0 and Gears[2 + v77] or Gears[2]
    local n13 = 4.4

    if EnumMakeId == EnumMake.Lamborghini or EnumMakeId == EnumMake.OGLaMatador or EnumMakeId == EnumMake.Hammerhead then
        n13 = 5.5
    elseif EnumMakeId == EnumMake.Ambulance then
        n13 = 5
    elseif EnumMakeId == EnumMake.Bandit then
        n13 = 11.399999999999999 * v82 / 4300
    elseif EnumMakeId == EnumMake.FrostCrawler then
        n13 = 2.485 * v82 / 4600
    elseif EnumMakeId == EnumMake.Laviolette then
        n13 = 3 * v82 / 4300
    elseif EnumMakeId == EnumMake.Crown then
        n13 = 11.2 * v82 / 3304
    elseif EnumMakeId == EnumMake.DesertCrawler then
        n13 = 9 * v82 / 3894
    elseif EnumMakeId == EnumMake.ShellMark5 then
        n13 = 6.6 * v82 / 3089
    elseif EnumMakeId == EnumMake.Goliath then
        n13 = 2.6 * v82 / 12720 * 4
    elseif EnumMakeId == EnumMake.Bloxy then
        n13 = 6.6 * v82 / 3948
    elseif EnumMakeId == EnumMake.TinyToy then
        n13 = 1.02 * v82 / 720
    elseif EnumMakeId == EnumMake.ShellClassic then
        n13 = 5.5 * v82 / 2250
    elseif EnumMakeId == EnumMake.Snake then
        n13 = 13.3 * v82 / 5449 * 1.39
    elseif EnumMakeId == EnumMake.Scorpio then
        n13 = 25.27 * v82 / 12583
    elseif EnumMakeId == EnumMake.Successor then
        n13 = 9.545689999999999 * v82 / 3018
    elseif EnumMakeId == EnumMake.Macaron then
        n13 = 9.182440218957073 * v82 / 5543 * 1.6
    elseif EnumMakeId == EnumMake.JackRabbit then
        n13 = 3.331709741550696 * v82 / 3047
    elseif EnumMakeId == EnumMake.Poseidon then
        n13 = 5.43452380952381 * v82 / 3024
    elseif EnumMakeId == EnumMake.MCL36 or EnumMakeId == EnumMake.MCL36FREE then
        n13 = 132500 / v82
    elseif EnumMakeId == EnumMake.TowTruck then
        n13 = 6.6 * v82 / 4000 * 2
    elseif EnumMakeId == EnumMake.NASCAR1 then
        n13 = 11.407
    elseif EnumMakeId == EnumMake.NASCAR2 or EnumMakeId == EnumMake.NASCAR75th then
        n13 = 6.039
    elseif EnumMakeId == EnumMake.Trailblazer then
        n13 = 12.552631578947368
    elseif EnumMakeId == EnumMake.Velociraptor then
        n13 = 12.552631578947368 * 2.1
    elseif EnumMakeId == EnumMake.Concept then
        n13 = 9.636363636363637
    elseif EnumMakeId == EnumMake.Torero then
        n13 = 15.847
    elseif EnumMakeId == EnumMake.Beignet then
        n13 = 10.794242074927956
    elseif EnumMakeId == EnumMake.Ray9 then
        n13 = 5.4
    elseif EnumMakeId == EnumMake.TheRattler then
        n13 = 5.5
    elseif EnumMakeId == EnumMake.Ferrari then
        n13 = 6
    elseif EnumMakeId == EnumMake.BananaCar then
        n13 = 18
    elseif EnumMakeId == EnumMake.Challenger then
        n13 = 5.459999999999999
    elseif EnumMakeId == EnumMake.Surus then
        n13 = 6
    elseif EnumMakeId == EnumMake.MoltenM12 then
        n13 = 6.56
    elseif EnumMakeId == EnumMake.Bugatti then
        n13 = 8
    elseif EnumMakeId == EnumMake.Parisian then
        n13 = 24.8
    elseif EnumMakeId == EnumMake.Chiron then
        n13 = 8.8 * v82 / 3303
    elseif EnumMakeId == EnumMake.Model3 then
        n13 = 4.2
    elseif EnumMakeId == EnumMake.Roadster then
        n13 = 9
    elseif EnumMakeId == EnumMake.IceBreaker then
        n13 = 8.5
    elseif EnumMakeId == EnumMake.Proto8 then
        n13 = 6.73
    elseif EnumMakeId == EnumMake.Monster then
        n13 = 5.75
    elseif EnumMakeId == EnumMake.TheBoulder then
        n13 = 5.75 * 3
    elseif EnumMakeId == EnumMake.OGMonster then
        n13 = 5
    elseif EnumMakeId == EnumMake.Firetruck then
        n13 = 10 * v82 / 10418
    elseif EnumMakeId == EnumMake.ATV then
        n13 = 1.5
    elseif EnumMakeId == EnumMake.BankTruck then
        n13 = 16.8
    elseif EnumMakeId == EnumMake.BeamHybrid then
        n13 = 6.5
    elseif EnumMakeId == EnumMake.AirTail then
        n13 = 7.5
    elseif EnumMakeId == EnumMake.Volt4x4 then
        n13 = 20
    elseif EnumMakeId == EnumMake.TheAgent then
        n13 = 8.5
    elseif EnumMakeId == EnumMake.Interrogator then
        n13 = 6
    elseif EnumMakeId == EnumMake.Sentinel then
        n13 = 7
    elseif EnumMakeId == EnumMake.TheCamper then
        n13 = 18.974999999999998
    elseif EnumMakeId == EnumMake.R8 then
        n13 = 6.072
    elseif EnumMakeId == EnumMake.Semi then
        n13 = 4.928000000000001
    elseif EnumMakeId == EnumMake.Stormrider then
        n13 = 19.712000000000003
    elseif EnumMakeId == EnumMake.Shogun then
        n13 = 4.95 * v82 / 3010 * 1.8
    elseif EnumMakeId == EnumMake.PrisonBus then
        n13 = 5
    elseif EnumMakeId == EnumMake.Power1 then
        n13 = 7.700000000000001 * v82 / 2267 * 0.95
    elseif EnumMakeId == EnumMake.Aperture then
        n13 = 7.2 * v82 / 2242
    elseif EnumMakeId == EnumMake.Fiasco then
        n13 = 12.32
    elseif EnumMakeId == EnumMake.Longhorn then
        n13 = 10.26
    elseif EnumMakeId == EnumMake.Carbonara then
        n13 = 7.6 * v82 / 2601
    elseif EnumMakeId == EnumMake.XRK then
        n13 *= 1.44256
    elseif EnumMakeId == EnumMake.Striker then
        n13 *= 0.7
    elseif EnumMakeId == EnumMake.SWATVan then
        n13 *= 1.32
    elseif EnumMakeId == EnumMake.Wedge then
        n13 *= 1.3
    elseif EnumMakeId == EnumMake.Manta then
        n13 *= 9.2
    elseif EnumMakeId == EnumMake.Iceborn then
        n13 *= v82 / 2250 * 1.0093333333333334 * 1.05
    elseif EnumMakeId == EnumMake.Tanker then
        n13 *= 3
    elseif EnumMakeId == EnumMake.Revox then
        n13 *= 1.830907534246575
    elseif EnumMakeId == EnumMake.Deja then
        n13 *= 2
    elseif EnumMakeId == EnumMake.McLaren then
        n13 *= 1.3
    elseif EnumMakeId == EnumMake.Cobra then
        n13 *= 1.7
    elseif EnumMakeId == EnumMake.Expeditioner then
        n13 *= 1.6
    elseif EnumMakeId == EnumMake.Wraith then
        n13 *= 1.3
    elseif EnumMakeId == EnumMake.Badger then
        n13 *= 1.5
    elseif EnumMakeId == EnumMake.Mustang then
        n13 *= 1.25
    elseif EnumMakeId == EnumMake.Blackbeard then
        n13 *= 2.508
    elseif EnumMakeId == EnumMake.OrionM42 then
        n13 *= 0.768
    elseif EnumMakeId == EnumMake.Maverick then
        n13 *= 1.6
    elseif EnumMakeId == EnumMake.Katana then
        n13 *= 2.3
    elseif EnumMakeId == EnumMake.WYNDR then
        n13 *= 1.6
    elseif EnumMakeId == EnumMake.PizzaDelivery then
        n13 *= 10
    elseif EnumMakeId == EnumMake.BrickKar then
        n13 *= 6.8
    elseif EnumMakeId == EnumMake.Polaire then
        n13 *= 5.7
    elseif EnumMakeId == EnumMake.BlackWidow then
        n13 *= 1.55
    elseif EnumMakeId == EnumMake.AdminNuke then
        n13 = 60
    elseif EnumMakeId == EnumMake.Bluebird then
        n13 = 44.6
    elseif EnumMakeId == EnumMake.Renesis then
        n13 *= 3
    elseif EnumMakeId == EnumMake.Fatalita then
        n13 *= 1.3860000000000001
    elseif EnumMakeId == EnumMake.Samurai then
        n13 *= 1.1
    end

    if vehiclePacket.EngineSpeedMult then
        n13 *= vehiclePacket.EngineSpeedMult
    end

    if vehiclePacket.LaunchSpeedMult then
        n13 *= vehiclePacket.LaunchSpeedMult
    end

    local trueEngineSpeed = n13 + vehiclePacket.GarageEngineSpeed

    if not t8[EnumMakeId] then
        trueEngineSpeed += 0.5
    end

    vehiclePacket.TrueEngineSpeed = trueEngineSpeed

    local v89 = v87 * v88 * trueEngineSpeed

    if Material and Material == Enum.Material.Water and raycastParams.IgnoreWater then
        v89 *= 0.625
    end

    if vehiclePacket.ManualGear and vehiclePacket._rpmLimitMult then
        v89 *= vehiclePacket._rpmLimitMult
    end

    local v90 = v79 + v80

    if v65 ~= 0 and v65 == v65 then
        v90 += v89
        vehiclePacket.LastForward = v65 / abs(v65)
    end

    if v65 == 0 then
        if Magnitude <= 1 then
            Engine.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        else
            v90 += v84
        end
    end

    if handBrake and v66 == 0 and v65 == 0 then
        v90 = v90 + v84 * 3 + v85
    end

    local n14 = 0
    local n15 = 0
    local n16 = 0
    local RotY = vehiclePacket.RotY

    RotY += (v66 - RotY) * 0.1
    vehiclePacket.RotY = RotY

    if vehiclePacket.driveInAir then
        Material = Enum.Material.SmoothPlastic
    end

    if Instance or vehiclePacket.driveInAir then
        if Material == Enum.Material.Grass then
            n14 = 0.4
        elseif Material == Enum.Material.Concrete
            or Material == Enum.Material.Basalt
            or Material == Enum.Material.Asphalt then
            n15 = 0.94
        elseif Material == Enum.Material.Sandstone or Material == Enum.Material.Sand then
            n16 = 0.5
        end

        local v103 = math.exp(-max(localVelocity.magnitude, 120) / 400) * (if handBrake then 1.5 else 1.2)
        local lastForward = -localVelocity.Z / abs(localVelocity.Z)

        if lastForward ~= lastForward then
            lastForward = 0
        end

        if vehiclePacket.LastForward ~= lastForward and abs(localVelocity.Z) > 2 and not handBrake then
            vehiclePacket.LastForward = lastForward
        end

        if v66 ~= 0 then
            Rotate.MaxTorque = new2(0, v64 * 30, 0)
        elseif localVelocity.Z < 0 and not handBrake then
            Rotate.MaxTorque = new2(0, v64 * 2, 0)
        end

        Rotate.AngularVelocity = new2(0, v67 * TurnSpeed * vehiclePacket.LastForward * v103 * v72, 0)
    else
        v90 = Vector3.new(0, 0, 0)
        vector = Vector3.new(0, 0, 0)
        Rotate.MaxTorque = new2(v64 * 0.5, v64, v64 * 0.5)
    end

    local force = v90 + v86

    if v68 ~= nil then
        force += v68
    end

    local Grass = vehiclePacket.Sounds.Grass
    local Asphalt = vehiclePacket.Sounds.Asphalt
    local Sandstone = vehiclePacket.Sounds.Sandstone

    vehiclePacket.vGrass = vehiclePacket.vGrass + (n14 - vehiclePacket.vGrass) * 0.03
    vehiclePacket.vAsphalt = vehiclePacket.vAsphalt + (n15 - vehiclePacket.vAsphalt) * 0.03
    vehiclePacket.vSandstone = vehiclePacket.vSandstone + (n16 - vehiclePacket.vSandstone) * 0.03

    local v91 = (Magnitude < 60 and Magnitude / 60 or 1) * 0.25

    Grass.Volume = vehiclePacket.vGrass * v91
    Asphalt.Volume = vehiclePacket.vAsphalt * v91
    Sandstone.Volume = vehiclePacket.vSandstone * v91

    local playbackSpeed = Magnitude > 0 and (Magnitude / 120) ^ 0.5 or 0

    Grass.PlaybackSpeed = playbackSpeed
    Asphalt.PlaybackSpeed = playbackSpeed
    Sandstone.PlaybackSpeed = playbackSpeed

    local flagBrakelightsEnabled = handBrake or v65 < 1e-6

    if vehiclePacket._flagBrakelightsEnabled ~= flagBrakelightsEnabled then
        vehiclePacket._flagBrakelightsEnabled = flagBrakelightsEnabled
        VehicleUtils.setBrakelightsEnabled(vehiclePacket.Model, flagBrakelightsEnabled)
    end

    if CanDrive then
        engineThruster.Drive.Force = force
    end

    engineThruster.Friction.Force = _CFrame:VectorToWorldSpace(vector)

    local _, _, _, _, _, _, _, r11 = _CFrame:GetComponents()

    if r11 < -0.25 then
        if not vehiclePacket.UpsideDownTime then
            vehiclePacket.UpsideDownTime = tick()
        elseif tick() - vehiclePacket.UpsideDownTime > 2 then
            vehiclePacket.UpsideDownTime = nil
            -- decoded: "tyy6jf6e"
            remote:FireServer("t" .. ("sqyvluz"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("rign6ygw6"):sub(5, 6):reverse():reverse():reverse() .. "" .. "jf6e")
        end
    else
        vehiclePacket.UpsideDownTime = nil
    end

    local v92

    if not isStudio or isStudio and Settings.Test.RegionSounds then
        local City = Settings.Prism.City

        if Region.CastPoint(City, Engine.Position) then
            v92 = "City"
        end
    end

    local lastEnvironment = if workspace:Raycast(_CFrame * new2(0, 0, v63.Z - 1), _CFrame:VectorToWorldSpace(Vector3.new(0, 1, 0)) * 20, raycastParams) then "Tunnel" else v92 or "Outside"

    if vehiclePacket.LastEnvironment ~= lastEnvironment then
        vehiclePacket.TransitionSpeed = 1 / (if lastEnvironment == "Tunnel" or vehiclePacket.LastEnvironment == "Tunnel" then 0.5 else 4)
        vehiclePacket.EnvironmentTransition = true
        vehiclePacket.LastEnvironment = lastEnvironment
        n1 = 0

        for key, value in pairs(t2) do
            vehiclePacket[key] = {}

            for _, v104 in pairs(value) do
                vehiclePacket[key][v104] = t1[key][v104]
            end
        end
    end

    if vehiclePacket.EnvironmentTransition then
        local v105 = t4[lastEnvironment]

        n1 += p36 * vehiclePacket.TransitionSpeed

        for key, value in pairs(t2) do
            for _, value in pairs(value) do
                local start2 = vehiclePacket[key][value]
                local goal2 = v105[key][value]

                t1[key][value] = start2 * (1 - n1) + goal2 * n1
            end
        end

        if n1 >= 1 then
            vehiclePacket.EnvironmentTransition = false
        end
    end

    if EnumMakeId == EnumMake.Bluebird then
        local lastEngineRattle = os.clock()
        local enabled = v65 > 0.01

        if lastEngineRattle - vehiclePacket.LastEngineRattle > (if enabled then 0.1 else 0.2) then
            vehiclePacket.LastEngineRattle = lastEngineRattle
            vehiclePacket.SpringEngineRattle:Accelerate(Vector3.new(
                math.random() * 2 - 1,
                math.random() * 2 - 1,
                math.random() * 2 - 1
            ) * (if enabled then 4 else 2))
        end

        local v106 = if enabled then vehiclePacket.SpringEngineFlaps:SetTarget(1) else vehiclePacket.SpringEngineFlaps:SetTarget(0)
        local engineRattle = vehiclePacket.SpringEngineRattle:Update()

        Model.Preset.RattlerEngine.EngineMetal["EngineMetal->Engine"].C1 = CFrame.new(engineRattle)

        local EngineFlapsEngine = Model.Preset.RattlerEngine.EngineFlaps["EngineFlaps->Engine"]

        EngineFlapsEngine.C1 = EngineFlapsEngine.C0:Inverse() * CFrame.Angles(v106 * -3.141592653589793 * 0.45, 0, 0) * EngineFlapsEngine.C0

        for _, value in ipairs(vehiclePacket.RattleFire) do
            value.Enabled = enabled
        end

        if vehiclePacket.BluebirdSupercharger then
            local rpmVisual = vehiclePacket.rpmVisual or 0

            if v65 > 0 then
                local volume = math.clamp(rpmVisual / 4000 * 0.15, 0, 0.15)

                vehiclePacket.BluebirdSupercharger.Volume = volume
                vehiclePacket.BluebirdSupercharger.PlaybackSpeed = math.clamp(rpmVisual / 8000 * 0.8, 0, 0.8)
            elseif vehiclePacket.BluebirdSupercharger.Volume > 0 then
                local volume = math.max(0, vehiclePacket.BluebirdSupercharger.Volume - p36 * 0.3)

                vehiclePacket.BluebirdSupercharger.Volume = volume
            end
        end
    elseif EnumMakeId == EnumMake.TheRattler then
        local lastEngineRattle = os.clock()
        local enabled = math.abs(v65) > 0.01

        if lastEngineRattle - vehiclePacket.LastEngineRattle > (if enabled then 0.1 else 0.2) then
            vehiclePacket.LastEngineRattle = lastEngineRattle
            vehiclePacket.SpringEngineRattle:Accelerate(Vector3.new(
                math.random() * 2 - 1,
                math.random() * 2 - 1,
                math.random() * 2 - 1
            ) * (if enabled then 4 else 2))
        end

        local v107 = if enabled then vehiclePacket.SpringEngineFlaps:SetTarget(1) else vehiclePacket.SpringEngineFlaps:SetTarget(0)
        local engineRattle = vehiclePacket.SpringEngineRattle:Update()

        Model.Preset.RattlerEngine.EngineBody["EngineBody->Engine"].C1 = CFrame.new(engineRattle)

        local EngineFlapsEngine = Model.Preset.RattlerEngine.EngineFlaps["EngineFlaps->Engine"]

        EngineFlapsEngine.C1 = EngineFlapsEngine.C0:Inverse() * CFrame.Angles(v107 * -3.141592653589793 * 0.45, 0, 0) * EngineFlapsEngine.C0

        for _, value in ipairs(vehiclePacket.RattleSmoke) do
            value.Enabled = not enabled
        end

        for _, value in ipairs(vehiclePacket.RattleFire) do
            value.Enabled = enabled
        end
    end

    if EnumMakeId == EnumMake.Polaire then
        local TiltWing = Model.Preset:FindFirstChild("TiltWing")

        if TiltWing then
            local v108 = v66 < -0.5 and -1 or v66 > 0.5 and 1 or 0

            DoorUtils.setPctOpen(TiltWing, v108)
        end
    end

    local Rudder = vehiclePacket.Model.Preset:FindFirstChild("Rudder")

    if Rudder then
        local v109 = if math.abs(v66) > 0.5 then v66 > 0 and 0 or 1 else 0.5

        DoorUtils.setPctOpen(Rudder, v109)
    end

    if vehiclePacket.RattleMotors then
        local lastEngineRattle = os.clock()
        local v110 = math.abs(v65) > 0.01

        if lastEngineRattle - vehiclePacket.LastEngineRattle > (if v110 then 0.05 else 0.1) then
            vehiclePacket.LastEngineRattle = lastEngineRattle
            vehiclePacket.SpringEngineRattle:Accelerate(Vector3.new(
                math.random() * 2 - 1,
                math.random() * 2 - 1,
                math.random() * 2 - 1
            ) * (if v110 then 3 else 2))
        end

        local engineRattle = vehiclePacket.SpringEngineRattle:Update()

        for _, rattleMotor in vehiclePacket.RattleMotors do
            rattleMotor.motor.C1 = CFrame.new(engineRattle)
        end
    end

    if vehiclePacket.RattleParticles then
        local enabled = math.abs(v65) > 0.01

        for _, rattleParticle in vehiclePacket.RattleParticles do
            rattleParticle.Enabled = enabled
        end
    end

    if vehiclePacket.CaveFireGlow then
        local v111 = math.clamp((vehiclePacket.rpmVisual or 0) / (vehiclePacket.rpmVisualMax or 7000), 0, 1)
        local v112 = if v65 > 0 then v111 else v111 * 0.25
        local caveFireGlowAlpha = vehiclePacket.CaveFireGlowAlpha + (v112 - vehiclePacket.CaveFireGlowAlpha) * math.clamp(p36 * 6, 0, 1)

        vehiclePacket.CaveFireGlowAlpha = caveFireGlowAlpha
        vehiclePacket.CaveFireGlow.Color = start:Lerp(goal, caveFireGlowAlpha)
    end

    if vehiclePacket.ThrusterFlames then
        AlexChassis.UpdateThrusterFlames(vehiclePacket.Model, v65, v66, localVelocity.Z, {
            client = true
        })
    end

    if vehiclePacket.BrakeTrails then
        for _, brakeTrail in vehiclePacket.BrakeTrails do
            brakeTrail.Enabled = vehiclePacket._flagBrakelightsEnabled
        end
    end

    local gravityOffset = vehiclePacket.gravityOffset

    if vehiclePacket.Model:FindFirstChild("IsPickedUp") then
        gravityOffset = 0
    end

    vehiclePacket.Lift.Force = new2(0, gravityOffset, 0)
end

function AlexChassis.Update(vehiclePacket, p37)
    vehiclePacket._didAnyWheelDrift = false

    local isAccelHeld = t5[1] - t5[3] > 0

    if not isAccelHeld
        and vehiclePacket.isAccelHeld ~= isAccelHeld
        and vehiclePacket.Model.PrimaryPart.AssemblyLinearVelocity.Magnitude > 50 then
        local now = os.clock()

        if vehiclePacket.turboBlowOff and now - (vehiclePacket.lastTurboBlowOff or 0) > 1 then
            vehiclePacket.lastTurboBlowOff = now
            vehiclePacket.turboBlowOff.PlaybackSpeed = 1 + (math.random() * 0.1 - 0.05)
            vehiclePacket.turboBlowOff:Play()
        end
    end

    vehiclePacket.isAccelHeld = isAccelHeld

    for _, engineThruster in vehiclePacket.EngineThrusters do
        AlexChassis.UpdateEngine(vehiclePacket, engineThruster, p37)
    end

    local VehicleIsDrifting = vehiclePacket.Model:GetAttribute("VehicleIsDrifting")

    if vehiclePacket._didAnyWheelDrift ~= VehicleIsDrifting then
        vehiclePacket.Model:SetAttribute("VehicleIsDrifting", vehiclePacket._didAnyWheelDrift)
        vehiclePacket.Model:FindFirstChild("RelayDriftingRemote"):FireServer(vehiclePacket._didAnyWheelDrift)
    end
end

function AlexChassis.UpdateStepped(vehiclePacket)
    local Model = vehiclePacket.Model

    if vehiclePacket.IK then
        local v113 = 0.6 * vehiclePacket.RotY

        vehiclePacket.WeldSteer.C0 = Angles(0, v113, 0)

        local CFrame = Model.Steer.CFrame
        local v114 = Model.Steer.Size.X * 0.5 - 0.2
        local SteerOffset = vehiclePacket.SteerOffset
        local IK = vehiclePacket.IK
        local vector = new2(v114, 0.1, 0)

        if SteerOffset then
            vector += SteerOffset
        end

        local vector2 = new2(-v114, 0.1, 0)

        if SteerOffset then
            vector2 += SteerOffset
        end

        IK.RightArm = CFrame * vector
        IK.LeftArm = CFrame * vector2
        IK.RightAngle = -v113 - 0.6
        IK.LeftAngle = -v113 + 0.6
        R15IKv2.Arms(IK)
    end
end

function AlexChassis.UpdateForces(vehiclePacket, engineThruster, p38)
    for _, wheel in vehiclePacket.Wheels do
        UpdateThruster(vehiclePacket, wheel, engineThruster, p38)
    end
end

function AlexChassis.Halt(vehiclePacket)
    for _, engineThruster in vehiclePacket.EngineThrusters do
        engineThruster.Drive.Force = Vector3.new(0, 0, 0)
        engineThruster.Friction.Force = Vector3.new(0, 0, 0)
    end

    vehiclePacket.Rotate.MaxTorque = Vector3.new(0, 0, 0)
end

function AlexChassis.SpinOut(vehiclePacket, spinOutLeft)
    vehiclePacket._spinOutLeft = spinOutLeft
    vehiclePacket._spinOutAt = os.clock()
end

function AlexChassis.AttemptFireMissile(vehiclePacket)
    local Missiles = vehiclePacket.Missiles

    if not Missiles then
        return false
    end

    if LocalPlayer:GetAttribute("MissileCount") <= 0 then
        VehicleUtils.promptMissileBuy()

        return false
    end

    local now = tick()
    local dt = now - Missiles.LastFire

    if dt < 2 and dt > 0 then
        return false
    end

    Missiles.LastFire = now

    local part = Missiles.Parts[Missiles.i]

    part.Transparency = 1
    delay(2, function()
        part.Transparency = 0
    end)

    local CFrame = part.CFrame
    local Velocity = part.Velocity

    if Velocity.Magnitude < 0.01 then
        Velocity = Vector3.new(0, 0, 0)
    end

    local ignoreList = { vehiclePacket.Model, LocalPlayer.Character }
    local direction = (vehiclePacket.Model.Engine.CFrame.LookVector * 60 - Vector3.new(0, 2, 0)).Unit
    local _, position = RayCast.RayIgnoreNonCollideWithIgnoreList(CFrame.p, direction, 999, ignoreList)
    local NowSync = Time.GetNowSync()

    -- decoded: "iqg3wojy"
    remote:FireServer(
        "i" .. ("yxgqa2"):sub(3, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("kjow3ghm"):sub(2, 5):reverse() .. "" .. "y",
        CFrame,
        Velocity,
        position,
        NowSync,
        "RocketPart2",
        0
    )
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

function AlexChassis.LockCamera(vehiclePacket)
    assert(not vehiclePacket.IsCameraLocked)

    local Model = vehiclePacket.Model
    local WorldCFrame

    if vehiclePacket.InsideCameraLockMode == "gap" then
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

    vehiclePacket.InsideCameraLockMode = "inside"
    vehiclePacket.IsCameraLocked = true
    vehiclePacket.Model:SetAttribute("IsCameraLocked", true)
    CurrentCamera.CameraType = Enum.CameraType.Scriptable
    vehiclePacket.seatMaid.cameraLockRenderStepped = RunService.RenderStepped:Connect(function()
        local Model = vehiclePacket.Model
        local cframe

        if vehiclePacket.InsideCameraLockMode == "gap" then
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

    function vehiclePacket.seatMaid.cameraUnlock()
        CurrentCamera.CameraType = Enum.CameraType.Custom
    end
end

function AlexChassis.UnlockCamera(vehiclePacket)
    assert(vehiclePacket.IsCameraLocked)
    vehiclePacket.InsideCameraLockMode = nil
    vehiclePacket.IsCameraLocked = false
    vehiclePacket.Model:SetAttribute("IsCameraLocked", false)
    CurrentCamera.CameraType = Enum.CameraType.Custom
    vehiclePacket.seatMaid.cameraLockRenderStepped = nil
    vehiclePacket.seatMaid.cameraUnlock = nil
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

local function Action(p39, p40)
    if p40 then
        -- decoded: "qag5q9yw"
        remote:FireServer("q" .. ("q5gang"):sub(2, 4):reverse() .. "" .. "q9yw", p39.Part)
    end

    return true
end

local function AddedFun(part)
    local t12 = {
        Name = "Move Ladder",
        NoRay = true,
        Timed = true,
        Duration = 0.25,
        Dist = 10,
        Part = part,
        Callback = Action
    }

    CircleAction.Add(t12, part)
end

local function RemovedFun(firetruck_Ladder)
    CircleAction.Remove(firetruck_Ladder)
end

for _, firetruck_Ladder in ipairs(CollectionService:GetTagged("Firetruck_Ladder")) do
    local t13 = {
        Name = "Move Ladder",
        NoRay = true,
        Timed = true,
        Duration = 0.25,
        Dist = 10,
        Part = firetruck_Ladder,
        Callback = Action
    }

    CircleAction.Add(t13, firetruck_Ladder)
end

CollectionService:GetInstanceAddedSignal("Firetruck_Ladder"):Connect(AddedFun)
CollectionService:GetInstanceRemovedSignal("Firetruck_Ladder"):Connect(RemovedFun)

return AlexChassis
