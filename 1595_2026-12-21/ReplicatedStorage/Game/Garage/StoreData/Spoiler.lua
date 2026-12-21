local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function GetInstance(p1)
    if p1.None then
        local Part = Instance.new("Part")

        Part.Transparency = 1
        Part.Anchored = true
        Part.CFrame = CFrame.new(0, 0, 0)

        return Part
    end

    local child = ReplicatedStorage.Resource.Spoiler:FindFirstChild(p1.Name)

    if not child then
        error("No Spoiler named: " .. p1.Name)
    end

    local clone = child:Clone()

    clone.Color = Color3.new(0.5, 0.5, 0.5)
    clone.CFrame = CFrame.new(0, 0, 0)

    if p1.ViewportFlipX then
        clone.CFrame *= CFrame.Angles(3.141592653589793, 0, 0)
    end

    return clone
end

return {
    Items = {
        {
            Name = "None",
            None = true,
            Price = 0
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "Guest417",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            NoTrade = true
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "8Billion",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Price = 88888,
            NoTrade = true
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "Ptero Aero",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 2,
            Name = "Boneclaw",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 33,
            SeasonIconId = 121737962642319
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 7,
            Name = "Ankylosaurus",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 33,
            SeasonIconId = 107064425162497
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "Tuneup",
            PctOffset = Vector3.new(0, -0.1, 0.07),
            PctScale = Vector3.new(0.07, 0.1, 0.1262)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "TimeAttack",
            PctOffset = Vector3.new(0, 0, 0.45),
            PctScale = Vector3.new(0.32, 0.27, 0.32)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "Streetfighter",
            PctOffset = Vector3.new(0, -0.05, 0.03),
            PctScale = Vector3.new(0.07, 0.2, 0.1262)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "Vice",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 5,
            Name = "Gap Cam",
            PctOffset = Vector3.new(0, 0, 0.031),
            PctScale = Vector3.new(-0.92, -0.92, -0.92),
            Season = 32,
            SeasonIconId = 101457251139322
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 8,
            Name = "Turbocharged",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 32,
            SeasonIconId = 104658773479937
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 2,
            Name = "X-treme Aero",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 32,
            SeasonIconId = 82486720494404
        },
        {
            FlipX = true,
            FlipY = false,
            FlipZ = false,
            Hidden = false,
            Name = "Stoplight",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 32,
            SeasonIconId = 134936681572488,
            TopPct = 2
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "Birdtail",
            PctOffset = Vector3.new(0, 0, -0.05),
            PctScale = Vector3.new(0.06, 0.27, 0.16),
            Price = 10000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "SuperAttack",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "Cassette",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0.1, 0.1, 0.1)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 9,
            Name = "MetalStinger",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0.2, 0.2, 0.2),
            Season = 31,
            SeasonIconId = 111989571551853
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 6,
            Name = "Skyline",
            PctOffset = Vector3.new(0, -0.01, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 31,
            SeasonIconId = 128628764345158
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "Holo",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 31,
            SeasonIconId = 131861829400252,
            TopPct = 2
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 7,
            Name = "Ghost Catcher",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 30,
            SeasonIconId = 113376709963675
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 4,
            Name = "Reaper",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 30,
            SeasonIconId = 126804609869173
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            TopPct = 2,
            Name = "King Reaper",
            PctOffset = Vector3.new(0, 0.1, -0.1),
            PctScale = Vector3.new(0, 0, 0),
            Season = 30,
            SeasonIconId = 88938261502317
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "BrickKar",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "Classic Jet",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 2,
            Name = "Roblox R",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 29,
            SeasonIconId = 95629258729275
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 9,
            Name = "Bloxxer Launcher",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 29,
            SeasonIconId = 72878605141582
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "Voltline",
            PctOffset = Vector3.new(0, 0, 0)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "Bleeding Edge",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 3,
            Name = "CyberPUNK",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Price = 0,
            Season = 28,
            SeasonIconId = 138480945024520
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 6,
            Name = "Stacked Cyberwing",
            PctOffset = Vector3.new(0, 0.28, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 28,
            SeasonIconId = 132638639986367
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "Dual WingBeat",
            PctOffset = Vector3.new(0, 0.5, 0.5),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "Parrot",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0.25, 0.25, 0.25)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 9,
            Name = "Cannonfire",
            PctOffset = Vector3.new(0, 0, -0.15),
            PctScale = Vector3.new(-0.1, -0.1, -0.1),
            Season = 27,
            SeasonIconId = 89988189832078
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 4,
            Name = "Yarg Cap",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 27,
            SeasonIconId = 80493246369445
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "Kraken Attack",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 27,
            SeasonIconId = 127812461375623,
            TopPct = 1
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "Rally Lights",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Price = 25000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 6,
            Name = "Snake Guard",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 26,
            SeasonIconId = 99553715087712
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 9,
            Name = "Bamboo Shooters",
            PctOffset = Vector3.new(0, -0.07, -0.2),
            PctScale = Vector3.new(-0.25, -0.25, -0.25),
            Season = 26,
            SeasonIconId = 135896935341739
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 5,
            Name = "ArcadeRacer",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 25,
            SeasonIconId = 131354928752393
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Name = "3Lives",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Price = 12000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 2,
            Name = "Voxel",
            PctOffset = Vector3.new(0, 0.15, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 25,
            SeasonIconId = 73178711317511
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 3,
            Name = "Hazards",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 24,
            SeasonIconId = 128010064136459
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 8,
            Name = "RallySpotlight",
            PctOffset = Vector3.new(0, 0, -0.3),
            PctScale = Vector3.new(-0.05, -0.05, -0.05),
            Season = 24,
            SeasonIconId = 94663435131699
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 4,
            Name = "Torero",
            PctOffset = Vector3.new(0, 0, -0.11),
            PctScale = Vector3.new(-0.08, -0.1, -0.2),
            Price = 0,
            Season = 23,
            SeasonIconId = 89658016447513
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 7,
            Name = "GuitarRiff",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Price = 0,
            Season = 23,
            SeasonIconId = 73598669549922
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "SkaterWing",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Price = 125000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Retired = true,
            Name = "JailbreakHills",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(-0.1, -0.1, -0.1)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Retired = true,
            Name = "Campout",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(-0.2, -0.2, -0.2)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 6,
            Name = "VintageWings",
            PctOffset = Vector3.new(0, 0, -0.4),
            PctScale = Vector3.new(0, 0, 0),
            Season = 22,
            SeasonIconId = 18128196701
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 3,
            Name = "WavingFlag",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(-0.25, -0.25, -0.25),
            Season = 22,
            SeasonIconId = 18128195172
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "LaserWire",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 7,
            Name = "GliderShop",
            PctOffset = Vector3.new(0, 0.08, 0),
            PctScale = Vector3.new(0.1, 0, 0),
            Season = 21,
            SeasonIconId = 17124573468
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 4,
            Name = "OG Rocket Thrusters",
            PctOffset = Vector3.new(0, -0.035, 0.01),
            PctScale = Vector3.new(0, 0, 0),
            Season = 21,
            SeasonIconId = 17124575630
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "XRKAero",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Price = 55000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "PoliceThatWay",
            PctOffset = Vector3.new(-0.085, 0, -0.15),
            PctScale = Vector3.new(0, 0, 0),
            Price = 75000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 5,
            Name = "Sawblade",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 20,
            SeasonIconId = 16176418780
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 2,
            Name = "Scythes",
            PctOffset = Vector3.new(0, 0.08, 0.3),
            PctScale = Vector3.new(0.25, 0.25, 0.25),
            Season = 20,
            SeasonIconId = 16176416595
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "Skull",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 20,
            SeasonIconId = 16176423829,
            TopPct = 2
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Name = "Carbonara",
            PctOffset = Vector3.new(0, -0.1, 0),
            PctScale = Vector3.new(0.1, 0.2, 0),
            Price = 99000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 2,
            Name = "SkiWing",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 19,
            SeasonIconId = 15624642947
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 5,
            Name = "SnowCannon",
            PctOffset = Vector3.new(0, 0.15, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 19,
            SeasonIconId = 15624645389
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "Wingo",
            PctOffset = Vector3.new(0, 0.05, 0),
            PctScale = Vector3.new(-0.2, -0.2, -0.2),
            Price = 37000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Name = "NitroTank",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Price = 100000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 5,
            Name = "Bull",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 18,
            SeasonIconId = 14952756859
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 3,
            Name = "Windmill",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 18,
            SeasonIconId = 14952755914
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 2,
            Name = "Native",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 18,
            SeasonIconId = 14952755136
        },
        {
            FlipX = true,
            FlipY = false,
            FlipZ = false,
            Hidden = true,
            Name = "BoxOCash",
            PctOffset = Vector3.new(0, 0.1, 0.15),
            PctScale = Vector3.new(-0.4, -0.3, -0.4),
            Price = 20000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 9,
            Name = "ColorsOfItaly",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 17,
            SeasonIconId = 14279339416
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Name = "LeaningWingOfPisa",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(-0.125, -0.125, -0.125),
            TopPct = 2,
            Season = 17,
            SeasonIconId = 14279341296
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "CatchMe",
            PctOffset = Vector3.new(0, -0.5, 0),
            PctScale = Vector3.new(0, 0, 0),
            Price = 50000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "TroubleWing",
            PctOffset = Vector3.new(0, 0.16, 0.2),
            PctScale = Vector3.new(0, 0, 0),
            Price = 100000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "Dragster",
            PctOffset = Vector3.new(0, 0.7, 0.55),
            PctScale = Vector3.new(0, 0, 0),
            Price = 25000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Name = "Tsutek",
            PctOffset = Vector3.new(0, 0, 0.15),
            PctScale = Vector3.new(0, 0, 0),
            Price = 20000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 9,
            Name = "ShellSpeaker",
            PctOffset = Vector3.new(0, 0, -0.3),
            PctScale = Vector3.new(-0.3, 0, 0),
            Season = 16,
            SeasonIconId = 13686305897
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 3,
            Name = "SurfboardRack",
            PctOffset = Vector3.new(0, 0.4, 0.3),
            PctScale = Vector3.new(0, 0, 0),
            Season = 16,
            SeasonIconId = 13686302184
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Name = "Shogun",
            Price = 25000
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 4,
            Name = "ToriiGate",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 15,
            SeasonIconId = 12995657619
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 5,
            Name = "JapaneseLantern",
            PctOffset = Vector3.new(0, 0.2, 0.5),
            PctScale = Vector3.new(0, 0.2, 0.5),
            Season = 15,
            SeasonIconId = 12995657980
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = false,
            Level = 9,
            Name = "EnduranceWing",
            PctOffset = Vector3.new(0, 0.3, -0.3),
            PctScale = Vector3.new(0, 0, 0),
            Season = 14,
            SeasonIconId = 12425000926
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 6,
            Name = "DoYouLift",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(0, 0, 0),
            Season = 14,
            SeasonIconId = 12424997471
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "MeteorMagnet",
            PctOffset = Vector3.new(0, 0.1, -0.25),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Hidden = true,
            Name = "Harpoon",
            PctOffset = Vector3.new(0, 0.05, 0),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 5,
            Name = "Flamethrower",
            Season = 13,
            SeasonIconId = 11811059762
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 3,
            Name = "Deathray",
            PctOffset = Vector3.new(0, 0.13, -0.37),
            PctScale = Vector3.new(0, 0, 0),
            Season = 13,
            SeasonIconId = 11811060525
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Name = "Mark5",
            PctOffset = Vector3.new(0, -0.02, 0.02),
            PctScale = Vector3.new(-0.12, -0.05, -0.02),
            Price = 29999
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Name = "6Billion",
            PctOffset = Vector3.new(0, 0, 0.1),
            PctScale = Vector3.new(-0.2, 0, 0),
            Hidden = true
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 7,
            Name = "Afterburner",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(-0.2, 0, -0.2),
            Season = 12,
            SeasonIconId = 11183661601
        },
        {
            FlipX = true,
            FlipY = true,
            FlipZ = false,
            Level = 2,
            Name = "Tank Wing",
            PctOffset = Vector3.new(0, 0.3, -0.3),
            PctScale = Vector3.new(-0.2, 0, 0),
            Season = 12,
            SeasonIconId = 11183657566
        },
        {
            FlipX = true,
            FlipY = false,
            FlipZ = false,
            Name = "Spares",
            PctOffset = Vector3.new(0, 0.65, 0.575),
            PctScale = Vector3.new(0, 0, 0),
            Price = 150000
        },
        {
            FlipX = true,
            FlipY = true,
            Hidden = true,
            Name = "Tesla",
            PctOffset = Vector3.new(0, 0, 0),
            PctScale = Vector3.new(-0.23499998, -0.2, -0.2)
        },
        {
            FlipX = true,
            FlipY = true,
            Name = "TurningKey",
            Season = 11,
            SeasonIconId = 10529388580,
            TopPct = 2,
            PctScale = Vector3.new(-0.33333334, -0.33333334, -0.33333334)
        },
        {
            FlipX = true,
            FlipY = true,
            Level = 9,
            Name = "Jetpack",
            Season = 11,
            SeasonIconId = 10529387305
        },
        {
            FlipX = true,
            FlipY = true,
            Hidden = false,
            Level = 7,
            Name = "WaterGun",
            PctOffset = Vector3.new(0, 0.1, -0.034),
            Season = 11,
            SeasonIconId = 10529386311
        },
        {
            FlipX = true,
            FlipY = true,
            Hidden = false,
            Level = 4,
            Name = "RemoteControl",
            Season = 11,
            SeasonIconId = 10529384551
        },
        {
            FlipX = true,
            FlipY = true,
            Name = "Terminator",
            PctScale = Vector3.new(-0.083333336, -0.083333336, -0.083333336)
        },
        {
            FlipX = true,
            FlipY = true,
            Name = "FlameSpitter"
        },
        {
            FlipX = true,
            FlipY = true,
            Hidden = true,
            Name = "AerialSupport"
        },
        {
            FlipX = true,
            FlipY = true,
            Retired = true,
            Name = "GTR",
            PctOffset = Vector3.new(0, 0.45, 0.2)
        },
        {
            FlipX = true,
            FlipY = true,
            Name = "Racer",
            PctOffset = Vector3.new(0, 0.3, 0.1),
            Price = 250000
        },
        {
            FlipX = true,
            FlipY = true,
            Name = "DragonBreath",
            Price = 150000
        },
        {
            FlipX = true,
            FlipY = true,
            Name = "King",
            PctOffset = Vector3.new(0, 0.07, 0),
            Price = 150000
        },
        {
            Name = "Sail",
            FlipX = true,
            FlipY = true,
            Hidden = true
        },
        {
            Name = "CashSpitter",
            FlipX = true,
            FlipY = true,
            Season = 10,
            Level = 7
        },
        {
            Name = "TrophyWings",
            FlipX = true,
            FlipY = true,
            Season = 10,
            Level = 2
        },
        {
            Name = "TravelCase",
            FlipX = true,
            FlipY = true,
            Season = 9,
            Level = 2,
            PctOffset = Vector3.new(0, 0.25, 0.35),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            Name = "Glider",
            FlipX = true,
            FlipY = true,
            Season = 9,
            Level = 7,
            PctOffset = Vector3.new(0, 0.25, 0),
            PctScale = Vector3.new(0, 0, 0)
        },
        {
            Name = "BicycleRack",
            FlipX = true,
            FlipY = true,
            Season = 9,
            Level = 9,
            PctOffset = Vector3.new(0.025, 0.65, 0.22),
            PctScale = Vector3.new(0, 0, 0.25)
        },
        {
            Name = "LiveGlider",
            FlipX = true,
            FlipY = true,
            Hidden = true,
            Tags = { "2022LiveEvent" }
        },
        {
            Name = "MechaArm",
            FlipX = true,
            FlipY = true,
            PctOffset = Vector3.new(0, 0, -0.35),
            PctScale = Vector3.new(0, 0, 0),
            Season = 8,
            Level = 5
        },
        {
            Name = "Overdrive",
            FlipX = true,
            FlipY = true,
            PctOffset = Vector3.new(0, 0.225, -0.02),
            PctScale = Vector3.new(-0.35, -0.15, -0.35),
            Season = 8,
            Level = 4
        },
        {
            Name = "DinoBone",
            FlipX = true,
            FlipY = true,
            Hidden = true,
            Tags = { "Soccer" }
        },
        {
            Name = "SnowShovel",
            FlipX = true,
            FlipY = true,
            Season = 7,
            Level = 7
        },
        {
            Name = "SnowLog",
            FlipX = true,
            FlipY = true,
            Season = 7,
            Level = 4
        },
        {
            Name = "Velocity",
            FlipX = true,
            FlipY = true,
            Season = 6,
            Level = 5
        },
        {
            Name = "JDM",
            FlipX = true,
            FlipY = true,
            Season = 6,
            Level = 6
        },
        {
            Name = "Clickbait",
            FlipX = true,
            FlipY = true,
            Season = 5,
            Level = 3
        },
        {
            Name = "Tuner",
            FlipX = true,
            FlipY = true,
            Season = 5,
            Level = 6
        },
        {
            Name = "Eternal Flame",
            FlipX = true,
            FlipY = true,
            Hidden = true,
            Tags = { "Robbery" }
        },
        {
            Name = "Tiki Torch",
            FlipX = true,
            Season = 4,
            Level = 9
        },
        {
            Name = "Deathtrap",
            FlipX = true,
            FlipY = true,
            Season = 4,
            Level = 6
        },
        {
            Price = 50000,
            Name = "5BFlag",
            FlipX = true,
            FlipY = true,
            Hidden = true
        },
        {
            Name = "VoltWing",
            FlipX = true,
            Season = 3,
            Level = 9
        },
        {
            Name = "StarWing",
            FlipX = true,
            FlipY = true,
            Hidden = true,
            Season = 2,
            Level = 4
        },
        {
            Name = "Thrusters",
            ViewportFlipX = true,
            FlipX = true,
            FlipY = true,
            Season = 2,
            Level = 9
        },
        {
            Name = "3Billion",
            Price = 30000,
            Hidden = true
        },
        {
            Name = "Block Wing",
            Price = 5000,
            ViewportFlipX = true
        },
        {
            Name = "Classic",
            Price = 7500
        },
        {
            Price = 10000,
            ViewportFlipX = true,
            Name = "Rocket"
        },
        {
            Name = "Boomerang",
            Price = 20000
        },
        {
            Price = 20000,
            ViewportFlipX = true,
            Name = "Racing Wing"
        },
        {
            Name = "Bat Wings",
            Price = 50000
        },
        {
            Price = 20000,
            ViewportFlipX = true,
            Name = "Tall Arch"
        },
        {
            Price = 15000,
            ViewportFlipX = true,
            Name = "Arch"
        },
        {
            Price = 25000,
            ViewportFlipX = true,
            Name = "Tailfin"
        },
        {
            Price = 15000,
            ViewportFlipX = true,
            Name = "Tiny Wing"
        },
        {
            Price = 30000,
            ViewportFlipX = true,
            Name = "Park Bench"
        },
        {
            Name = "UFO",
            Price = 30000,
            Season = 4,
            PrisonerLevel = 50,
            Hidden = true
        },
        {
            Name = "DualRockets",
            Price = 30000,
            Season = 4,
            PoliceLevel = 50,
            Hidden = true
        },
        {
            Name = "OrangeChute",
            Price = 20000,
            Season = 4,
            PrisonerLevel = 25,
            Hidden = true
        },
        {
            Name = "BlueChute",
            Price = 20000,
            Season = 4,
            PoliceLevel = 25,
            Hidden = true
        },
        {
            Name = "Robowing",
            Price = 10000,
            Season = 4,
            PrisonerLevel = 15,
            Hidden = true
        },
        {
            Name = "TripleFin",
            Price = 10000,
            Season = 4,
            PoliceLevel = 15,
            Hidden = true
        },
        {
            Price = 10000,
            Name = "EightLeg",
            Hidden = true,
            Season = 1
        },
        {
            Price = 10000,
            ViewportFlipX = true,
            Name = "5Star",
            Hidden = true,
            Season = 1
        },
        {
            Price = 1000,
            Name = "2Billion",
            Hidden = true,
            PctScale = Vector3.new(-0.6, -0.6, -0.6),
            Tags = { "Safes" }
        },
        {
            Price = 10000,
            Name = "Spare",
            Hidden = true,
            PctScale = Vector3.new(-0.5, -0.5, -0.5)
        },
        {
            Price = 10000,
            Name = "Brickset",
            Hidden = true
        },
        {
            Price = 1000,
            ViewportFlipX = true,
            Name = "Dual Flags",
            Hidden = true,
            Tags = { "Soccer" }
        }
    },
    GetInstance = GetInstance,
    Update = function(p2, p3)
        local v1 = os.clock() / 2
        local v2 = v1 % 6.283185307179586

        p2.CFrame = CFrame.Angles(0, v2, 0) * CFrame.Angles(math.sin(v1) * 0.5, 0, 0) * CFrame.new(0, 0, p3.Size.Magnitude * 0.707)
    end
}
