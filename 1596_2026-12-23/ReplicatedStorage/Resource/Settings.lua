local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local Signal = require(ReplicatedStorage.Std.Signal)
local VehicleData = require(ReplicatedStorage.Game.Garage.VehicleData)
local Enumer = require(ReplicatedStorage.Std.Enumer)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local EnvironmentConsts = require(ReplicatedStorage.Environment.EnvironmentConsts)
local t1 = {}

function t1.__index(p1, key)
    local t2 = {}

    for v1 in next, p1 do
        table.insert(t2, v1)
    end

    error("Invalid field: \"" .. key .. "\" [" .. table.concat(t2, ", ") .. "]")
end

local Settings = {}

Settings.EnumTeam = Enumer({ "Prisoner", "Criminal", "Police" })
Settings.Test = {
    NoStudioDataLoading = true,
    NoStudioDataSaving = true,
    NoStudioTestEZTests = true,
    StartStudioAsNewPlayer = false,
    NoVehicleTeamRestrict = true,
    SpotlightSeeSelf = false,
    GiveGarageItems = true,
    PopulateTestHome = true,
    GiveAllGamepasses = false,
    Give = nil,
    RegionSounds = false,
    Ambient = false,
    Cash = 1000000,
    NoVehicleLevelRequire = true,
    EnterVehicleWithoutOwning = true,
    AllowManualRespawn = true,
    SpawnInOilRig = false,
    GuardItemName = nil,
    ChooseTeamInitially = false,
    RobberySystem = true,
    GiveConsumables = {}
}
Settings.Team = setmetatable({
    Prisoner = "Prisoner",
    Police = "Police"
}, t1)
Settings.TeamColor = {
    [Settings.EnumTeam.Prisoner] = Color3.fromRGB(253, 123, 49),
    [Settings.EnumTeam.Criminal] = Color3.fromRGB(252, 40, 47),
    [Settings.EnumTeam.Police] = Color3.fromRGB(42, 204, 255)
}
Settings.EnableCriminalSpawnSystem = true
Settings.Perm = {
    Autopilot = {
        Group = 3059674,
        Rank = 100
    },
    Dev = {
        Group = 3059674,
        Rank = 100,
        Id = {
            ["319758610"] = true,
            ["25881764"] = true
        }
    },
    InjanHorn = {
        Id = {
            ["77195160"] = true
        }
    }
}
Settings.Cash = TableUtils.requireValidIndex({
    IncorrectArrest = -25,
    CorrectArrest = 400,
    SmallStoreRob = 750,
    MorningPolice = 1200,
    MorningCriminal = 50,
    MorningNoPickpocketBonus = 200,
    MorningGoodArrestBonus = 100,
    FireExtinguish = 100,
    EnterLevelSeason = 2500,
    DonateDropMax = 20000,
    DonateDropMin = 200,
    DonateDropMaxDaily = 50000,
    DonatePickupMaxDaily = 20000
})
Settings.Price = {}
Settings.VehicleLevel = {}

for _, value in next, VehicleData do
    Settings.Price[value.Make] = value.Price

    if value.PoliceLevel then
        Settings.VehicleLevel[value.Make] = {
            Level = value.PoliceLevel,
            Team = Settings.Team.Police
        }
    elseif value.PrisonerLevel then
        Settings.VehicleLevel[value.Make] = {
            Level = value.PrisonerLevel,
            Team = Settings.Team.Prisoner
        }
    elseif value.Level then
        Settings.VehicleLevel[value.Make] = {
            Level = value.Level,
            Team = Settings.Team.Prisoner
        }
    end
end

Settings.Time = {
    BankRobberyGuilty = 60,
    WireBoxGuilty = 30,
    SeatGuilty = 10,
    PunchGuilty = 10,
    PickPocketGuilty = 20,
    BarbedWireGuilty = 5,
    ExplodeWallGuilty = 120,
    DamageInnocentCooldown = 1,
    Stunned = 1.875,
    BetweenSeats = 0.5,
    BetweenSeatsEjectCooldown = 4,
    Respawn = 4,
    Spotlight = 20,
    Receipt = 10,
    BetweenRobbery = 300,
    RobberyTimeout = 300,
    RobberyTimeoutFirstPlayer = 90,
    Cell = 5,
    FaultyAction = 60,
    HelpMessageCycle = 45,
    BetweenTeamChange = if RunUtils.isStudio() then 1 else 24
}
Settings.Scalar = {
    ShieldSWATDamageMult = 0.6,
    MoneyRobberyA = 8,
    MoneyRobberyk = 4,
    PunchesToOpenDoor = 8,
    NitroMax = 250,
    MilitaryBountyMin = 3500
}
Settings.Distance = {
    Spotlight = 500
}
Settings.PatDownItems = {
    Rifle = true,
    Pistol = true,
    Shotgun = true,
    Key = true,
    AK47 = true,
    Uzi = true,
    Flashlight = true,
    Binoculars = true,
    Glider = true,
    RocketLauncher = true,
    Grenade = true,
    Sword = true,
    Baton = true,
    ForcefieldLauncher = true,
    Sniper = true,
    PlasmaPistol = true,
    Revolver = true,
    RoadSpike = true,
    Flintlock = true,
    C4 = true,
    SmokeGrenade = true,
    NerfPistol = true,
    NerfRevolver = true,
    Juice = true,
    CCTV = true,
    PlasmaShotgun = true
}
Settings.MetalDetectItems = Settings.PatDownItems
Settings.Prism = {
    City = {
        s = Vector3.new(920.097, 11.938, 708.02),
        c = CFrame.new(134.049, 21.484, 1115.01)
    },
    Prison = {
        {
            s = Vector3.new(413.25, 130.9, 394.9),
            c = CFrame.new(-1389.14, 75.14, -1841.9)
        },
        {
            s = Vector3.new(397.55, 130.9, 267.9),
            c = CFrame.new(-1309.39, 75.14, -1783.9)
        },
        {
            s = Vector3.new(567.85, 130.9, 158.1),
            c = CFrame.new(-1295.84, 75.14, -1630.1)
        },
        {
            s = Vector3.new(497.35, 130.9, 183.3),
            c = CFrame.new(-1255.19, 75.14, -1475.7)
        },
        {
            s = Vector3.new(648.15, 126.7, 901.4),
            c = CFrame.new(-1251.39, -52.96, -1726.65)
        }
    },
    Guilty = {
        Parking3 = {
            s = Vector3.new(95.3, 99, 212.1),
            c = CFrame.new(-1547.78, 65.2, -1692.92)
        },
        Umbrella = {
            s = Vector3.new(136.3, 99, 411.2),
            c = CFrame.new(-1065.98, 65.2, -1747.67)
        },
        Sewers = {
            s = Vector3.new(680.8, 99, 1144.2),
            c = CFrame.new(-1018.76, -35.49, -1738.55)
        },
        Parking2 = {
            s = Vector3.new(110, 99, 146.7),
            c = CFrame.new(-1456.63, 65.2, -1581.82)
        },
        Parking1 = {
            s = Vector3.new(478.7, 99, 247.3),
            c = CFrame.new(-1237.18, 65.2, -1430.92)
        },
        Police = {
            s = Vector3.new(153.9, 99, 52.7),
            c = CFrame.new(-1206.38, 65.2, -1568.42)
        },
        Police2 = {
            s = Vector3.new(34.7, 99, 15.2),
            c = CFrame.new(-1173.18, 65.2, -1594.47)
        },
        Police3 = {
            s = Vector3.new(56.4, 99, 12),
            c = CFrame.new(-1251.23, 65.2, -1592.87)
        }
    }
}

if RunService:IsServer() then
    local PRISON_REGION = game:GetService("ServerStorage"):FindFirstChild("PRISON_REGION")

    if PRISON_REGION then
        local prison = {}

        for _, basePart in PRISON_REGION:QueryDescendants(">BasePart") do
            table.insert(prison, {
                c = basePart.CFrame,
                s = basePart.Size
            })
        end

        if #prison > 0 then
            Settings.Prism.Prison = prison
        end
    end
end

Settings.Textures = {
    Blank = nil,
    Blade = 739216272,
    Arachnid = 739216225,
    Turbine = 739216078,
    Halo = 794959081,
    Spinner = 839445173,
    Star = 961957441,
    Money = 1077086727,
    Spike = 1258755912,
    Snowflake = 1258755719,
    Flower = 1386165807,
    Bloxy = 1470417282,
    Billion = 1470417446,
    Cyclone = 1677705870,
    Jet = 1797145872,
    Hypno = 1890793642,
    Checkered = 743049278,
    Brickset = 2420419114,
    StarBadge = 2668233100,
    SpiderLeg = 2668233326,
    Soccer = 2928333546
}
Settings.Colors = {
    Vantablack = Color3.new(0, 0, 0),
    Matte = Color3.fromRGB(27, 42, 53),
    Blue = Color3.fromRGB(9, 79, 172),
    Cyan = Color3.fromRGB(15, 124, 141),
    Chrome = Color3.fromRGB(248, 248, 248),
    Grey = Color3.fromRGB(75, 79, 86),
    Gold = Color3.fromRGB(188, 155, 93),
    Pink = Color3.fromRGB(255, 152, 220),
    Purple = Color3.fromRGB(79, 25, 90),
    Red = Color3.fromRGB(150, 0, 2),
    Black = Color3.fromRGB(0, 0, 0),
    Green = Color3.fromRGB(136, 190, 60),
    ["Forest Green"] = Color3.fromRGB(9, 70, 7),
    Yellow = Color3.fromRGB(199, 168, 41),
    Orange = Color3.fromRGB(226, 117, 24),
    White = Color3.fromRGB(183, 184, 192),
    FallChrome = Color3.fromRGB(207, 96, 36),
    ["Hot Orange"] = Color3.fromRGB(252, 66, 7),
    ["Super Lime"] = Color3.fromRGB(161, 255, 40),
    ["Deep Purple"] = Color3.fromRGB(146, 0, 255),
    Sand = Color3.fromRGB(190, 176, 133),
    ["Pastel Green"] = Color3.fromRGB(113, 175, 114),
    ["Pastel Violet"] = Color3.fromRGB(122, 120, 192),
    ["Pastel Blue"] = Color3.fromRGB(138, 197, 204),
    ["Pastel Gray"] = Color3.fromRGB(159, 161, 172),
    ["Pastel Pink"] = Color3.fromRGB(186, 150, 192),
    ["Pastel Yellow"] = Color3.fromRGB(238, 231, 154),
    ["Pastel Orange"] = Color3.fromRGB(235, 123, 109),
    ["Pastel Brown"] = Color3.fromRGB(107, 75, 50)
}
Settings.Images = {
    Sword = "rbxassetid://700374040",
    CirclePolice = "rbxassetid://700374050",
    CirclePrisoner = "rbxassetid://700374057",
    Handcuffs = "rbxassetid://700374045",
    Ropecuffs = "rbxassetid://4904803313",
    Key = "rbxassetid://123906721882907",
    Taser = "rbxassetid://880310770",
    ShieldSWAT = "rbxassetid://731821219",
    CirclePoliceColor = Color3.fromRGB(63, 170, 224),
    CirclePrisonerColor = Color3.fromRGB(247, 176, 70),
    Donut = "rbxassetid://871077212",
    Flashlight = "rbxassetid://880310771",
    Binoculars = "rbxassetid://1388678084",
    Glider = "rbxassetid://1679785902",
    Grenade = "rbxassetid://2189707847",
    Baton = "rbxassetid://4036192185",
    RoadSpike = "rbxassetid://4572537288",
    C4 = "rbxassetid://6098428553",
    SmokeGrenade = "rbxassetid://6475595967",
    NerfPistol = "rbxassetid://6930018123",
    NerfRevolver = "rbxassetid://6930017845",
    Juice = "rbxassetid://7204318505",
    Bag = "rbxassetid://7894717823",
    Crate = "rbxassetid://7895297455",
    CCTV = "rbxassetid://8482263448",
    Gem = "rbxassetid://11452844009",
    Megaphone = "rbxassetid://104167277579499",
    CrimeKey = "rbxassetid://104402296470232",
    CarKeys = "rbxassetid://109700018626788",
    AK47 = "rbxassetid://16647909271",
    Flintlock = "rbxassetid://16647911211",
    ForcefieldLauncher = "rbxassetid://16647912007",
    Pistol = "rbxassetid://16647913398",
    PlasmaPistol = "rbxassetid://16647916237",
    PlasmaShotgun = "rbxassetid://17206667283",
    Revolver = "rbxassetid://16647917031",
    Rifle = "rbxassetid://16647917663",
    RocketLauncher = "rbxassetid://16647918515",
    Shotgun = "rbxassetid://16647919326",
    Sniper = "rbxassetid://16647920120",
    Uzi = "rbxassetid://16647920802",
    Eject = "rbxassetid://704079688",
    Grab = "rbxassetid://704079682",
    Lockpick = "rbxassetid://704079686",
    Drawer = "rbxassetid://704079690",
    Safe1 = "rbxassetid://4929032013",
    Safe2 = "rbxassetid://4929032265",
    Safe3 = "rbxassetid://4929032526",
    Safe4 = "rbxassetid://4929032754",
    Safe5 = "rbxassetid://4929032995",
    Safe6 = "rbxassetid://4929033199",
    Crawl = "rbxassetid://4939759147",
    Sprint = "rbxassetid://4939735995",
    CarFlip = "rbxassetid://4939737424",
    Drift = "rbxassetid://4939737110",
    HeliUp = "rbxassetid://4939737716",
    HeliDown = "rbxassetid://4939738083",
    Headlights = "rbxassetid://4939738413",
    Mute = "rbxassetid://4939738725",
    Unmute = "rbxassetid://4939739006",
    Horn = "rbxassetid://4939742186",
    Punch = "rbxassetid://4939740172",
    HeliRope = "rbxassetid://4939739616",
    Siren = "rbxassetid://4939739355",
    Radio = "rbxassetid://4970993126",
    Nitro = "rbxassetid://4939740976",
    Action = "rbxassetid://4939741296",
    HeliMissile = "rbxassetid://4939740665",
    CamToggle = "rbxassetid://4939741662",
    Aim = "rbxassetid://4939736720",
    Shoot = "rbxassetid://4939736393",
    Paintbrush = "rbxassetid://4986819790",
    MansionInvite = "rbxassetid://11816901119"
}
Settings.TextureIcon = {
    Peach = 897602287,
    ClassicVar1 = 897602216,
    ClassicVar3 = 897602238,
    Racer = 897602255,
    Scorch = 897602292,
    TwoSided = 897602298,
    Cow = 897602237,
    Swirl = 897602285,
    Diamond = 897602276,
    Camo = 897602230,
    Taxi = 897602277,
    Checker = 897602228,
    ClassicVar2 = 897602224,
    CandyCane = 897602223,
    Rainbow = 897602281,
    Wireframe = 897602304,
    Lines = 897602247,
    Frost = 904849571,
    Volcano = 904849602,
    Zebra = 904849591,
    Ice = 904849604,
    Galaxy = 961908072,
    Pixel = 976877590,
    Paint = 1262926758,
    Police = 1262927764,
    Volt = 1262926761,
    Speed = 1262926768,
    Frit = 1262926750,
    Ladybug = 1262926741,
    Donut = 1262926769,
    GalaxyWave = 1679554197,
    Field = 2003752214,
    Ball = 2003751347,
    OrangePixel = 2938743654,
    BluePixel = 2938743709,
    GlowingYellow = 2938743656,
    Hotdog = 2938743660,
    Wavy = 2938743659,
    Tiger = 2938743661,
    Lightning = 2938743705,
    Earth = 2938743711,
    Bacon = 2938743713,
    Armor = 2938743722,
    Money = 2938743727
}
Settings.Sounds = {
    Equip = 690572276,
    Horn = 9058828003,
    InjanHorn = 739735604,
    Punch = 690530166,
    Spotlight = 9058817031,
    Button = 690537495,
    Notification = 700153902,
    Door = 700180643,
    RifleReload = 690663102,
    RifleFire = 690893748,
    ShotgunFire = 9058786633,
    ShotgunPump = 700089214,
    PistolFire = 9058791467,
    PistolReload = 690572619,
    PrisonSiren = 9058779926,
    RobberyRinger = 9058779467,
    FireworkBang = 737592495,
    Taser = 754972373,
    Glass = 848150421,
    DoorSlam = 9058743683,
    LaserCut = 849939125,
    Nitro1 = 1386598740,
    NitroLoop = 9058734199,
    HatchOpen = 1791024087,
    HatchClose = 1791025004
}
Settings.AmbientIds = {
    SummerNight = 9063413793,
    Forest = 9063410557,
    Wind = 9063412821,
    Rain = if EnvironmentConsts.SNOW then 90535439010163 else 9063411694
}
Settings.Ambient = {
    Day = {
        Wind = 0.1,
        Leaves = 0.4,
        SummerNight = 0,
        Fire = 0,
        Forest = 0.2,
        BrownNoise = 0.1,
        Rain = if EnvironmentConsts.SNOW then 0.05 else 0,
        Vig = Color3.fromRGB(253, 102, 8),
        Minimap = Color3.fromRGB(219, 238, 243)
    },
    Night = {
        Wind = 0.13,
        Leaves = 0.3,
        SummerNight = 0.4,
        Fire = 0.1,
        Forest = 0,
        BrownNoise = 0.02,
        Rain = if EnvironmentConsts.SNOW then 0.05 else 0,
        Vig = Color3.fromRGB(0, 0, 0),
        Minimap = Color3.fromRGB(85, 130, 176)
    },
    Storm = {
        Wind = 0.2,
        Leaves = 0,
        SummerNight = 0,
        Fire = 0,
        Forest = 0,
        BrownNoise = 0.1,
        Rain = if EnvironmentConsts.SNOW then 0.65 else 0.5,
        Vig = Color3.fromRGB(253, 102, 8),
        Minimap = Color3.fromRGB(85, 130, 176)
    }
}

local GamepassData = require(ReplicatedStorage.Gamepass.GamepassData)

Settings.Gamepass = {}

for _, value2 in ipairs(GamepassData) do
    Settings.Gamepass[value2.Title] = value2
end

Settings.Badge = {
    MVP = {
        i = 958186367
    },
    TopGun = {
        i = 958186842,
        Team = Settings.Team.Police
    },
    BankBust = {
        i = 958186941,
        MinPlayers = 3,
        Team = Settings.Team.Police
    },
    DrillSergeant = {
        i = 958187053,
        MinPlayers = 5,
        Team = Settings.Team.Police,
        ServerStart = tick()
    },
    MasterCriminal = {
        i = 958187226,
        Team = Settings.Team.Prisoner,
        Places = { "Jewelry", "Bank", "Donut Shop", "Gas Station" }
    },
    BonnieClyde = {
        i = 958187343,
        Team = Settings.Team.Prisoner
    },
    SmoothCriminal = {
        i = 958187470,
        MinPlayers = 5,
        MinBounty = 500,
        Team = Settings.Team.Prisoner
    },
    BeatCEO = {
        i = 2129891386
    }
}

for name, value3 in next, Settings.Badge do
    value3.Name = name
end

Settings.DevProduct = {
    {
        Id = 1894552543,
        Type = "Cash",
        Index = 1,
        Cash = 10000
    },
    {
        Id = 1894553755,
        Type = "Cash",
        Index = 2,
        Cash = 25000
    },
    {
        Id = 1894553754,
        Type = "Cash",
        Index = 3,
        Cash = 100000
    },
    {
        Id = 1894553756,
        Type = "Cash",
        Index = 4,
        Cash = 250000
    },
    {
        Id = 1894553753,
        Type = "Cash",
        Index = 5,
        Cash = 1000000
    },
    {
        Id = 144034773,
        Type = "Nitro",
        Name = "Tier1"
    },
    {
        Id = 144035019,
        Type = "Nitro",
        Name = "Tier2"
    },
    {
        Id = 144035583,
        Type = "Nitro",
        Name = "Tier3"
    },
    {
        Id = 437705749,
        Type = "Rent",
        Make = "Lamborghini",
        Time = 86400
    },
    {
        Id = 464183005,
        Type = "ServerControl",
        Name = "Train"
    },
    {
        Id = 464183060,
        Type = "ServerControl",
        Name = "AirDrop"
    },
    {
        Id = 513037729,
        Type = "ServerControl",
        Name = "Party"
    },
    {
        Id = 580270772,
        Type = "JetPack",
        Name = "JetPackRocketFuel",
        FuelType = "Rocket"
    },
    {
        Id = 980194938,
        Type = "Nuke"
    },
    {
        Id = 1109061749,
        Type = "DuffelBagUpgrade",
        Tier = 2,
        AmountMult = 1.3333333333333333,
        TestId = {
            [708709673] = 1115124952,
            [5141682374] = 1115127356
        }
    },
    {
        Id = 1109061774,
        Type = "DuffelBagUpgrade",
        Tier = 3,
        AmountMult = 1.6666666666666665,
        TestId = {
            [708709673] = 1115125442,
            [5141682374] = 1115127371
        }
    },
    {
        Id = 1109061792,
        Type = "DuffelBagUpgrade",
        Tier = 4,
        AmountMult = 2,
        TestId = {
            [708709673] = 1115125480,
            [5141682374] = 1115127400
        }
    },
    {
        Id = 1127648291,
        Type = "SeasonPass",
        TestId = {
            [5141682374] = 3223782787
        }
    }
}

if game.PlaceId ~= 606849621 then
    for _, value3 in ipairs(Settings.DevProduct) do
        if value3.TestId and value3.TestId[game.PlaceId] then
            value3.Id = value3.TestId[game.PlaceId]
        end
    end
end

function Settings.getFirstProductByType(p2)
    assert(p2 ~= nil)

    for _, value in ipairs(Settings.DevProduct) do
        if value.Type == p2 then
            return value
        end
    end
end

for _, value3 in ipairs(GamepassData) do
    if value3.GiftProductId ~= nil then
        table.insert(Settings.DevProduct, {
            Type = "GiftGamepass",
            Id = value3.GiftProductId,
            Name = value3.Title
        })
    end
end

Settings.OnProductsFetched = Signal.new()

function Settings.FetchProducts()
    task.spawn(function()
        Settings.FetchedMarketplace = false

        local n1 = 0

        for _, value in pairs(Settings.DevProduct) do
            n1 += 1
            task.spawn(function()
                local Type = value.Type
                local Id = value.Id

                if Type == "Nitro" then
                    local ProductInfo = MarketplaceService:GetProductInfoAsync(Id, Enum.InfoType.Product)
                    local num = tonumber((ProductInfo.Name:gsub("[^%d]+", "")))

                    value.Robux = ProductInfo.PriceInRobux
                    value.Fuel = num
                elseif Type == "Cash" or Type == "Rent" or Type == "SeasonPass" or Type == "GiftGamepass" then
                    local ProductInfo = MarketplaceService:GetProductInfoAsync(Id, Enum.InfoType.Product)

                    value.Robux = ProductInfo.PriceInRobux
                    value.ImageId = ProductInfo.IconImageAssetId
                end

                n1 -= 1
            end)
        end

        for _, value2 in pairs(GamepassData) do
            if value2.PassId then
                n1 += 1
                task.spawn(function()
                    local GetProductInfo = MarketplaceService.GetProductInfo
                    local PassId = value2.PassId
                    local ok, result = pcall(GetProductInfo, MarketplaceService, PassId, Enum.InfoType.GamePass)

                    if ok then
                        value2.ImageId = result.IconImageAssetId
                        value2.PriceInRobux = result.PriceInRobux
                    else
                        warn("Failed to fetch gamepass info for " .. value2.Title .. " with id " .. value2.PassId)
                    end

                    n1 -= 1
                end)
            end
        end

        while n1 > 0 do
            task.wait()
        end

        Settings.FetchedMarketplace = true
        Settings.OnProductsFetched:Fire()
    end)
end

if RunUtils.isMainWorld() then
    Settings.Lighting = {
        Day = {
            Brightness = 1,
            AtmoDensity = 0.225,
            AtmoGlare = 0.75,
            AtmoHaze = 1.8,
            CloudsCover = 0.4,
            CloudsDensity = 0.5,
            GlobalWind = Vector3.new(-40, -33, 100),
            EnvironmentDiffuseScale = 0.1,
            ExposureCompensation = 0.36,
            Ambient = Color3.fromRGB(90, 90, 90),
            ColorShift_Top = Color3.fromRGB(236, 234, 255),
            OutdoorAmbient = Color3.fromRGB(102, 135, 164),
            AtmoColor = Color3.fromRGB(136, 149, 183),
            CloudsColor = Color3.fromRGB(131, 154, 191),
            CCTint = Color3.fromRGB(255, 255, 255)
        },
        Night = {
            Brightness = 1,
            AtmoDensity = 0.325,
            AtmoGlare = 0,
            AtmoHaze = 1.5,
            CloudsCover = 0.625,
            CloudsDensity = 0.5,
            GlobalWind = Vector3.new(-30, -33, 82),
            EnvironmentDiffuseScale = 0.25,
            ExposureCompensation = 0.2,
            Ambient = Color3.fromRGB(110, 110, 110),
            ColorShift_Top = Color3.fromRGB(0, 0, 0),
            OutdoorAmbient = Color3.fromRGB(0, 136, 190),
            AtmoColor = Color3.fromRGB(0, 127, 198),
            CloudsColor = Color3.fromRGB(0, 24, 56),
            CCTint = Color3.fromRGB(255, 255, 255)
        },
        Storm = {
            Brightness = 0.4,
            AtmoGlare = 1,
            AtmoHaze = 2.06,
            CloudsCover = 0.75,
            CloudsDensity = 1,
            GlobalWind = Vector3.new(-550, -333, 200),
            EnvironmentDiffuseScale = 0.2,
            ExposureCompensation = 0.2,
            Ambient = Color3.fromRGB(110, 110, 110),
            ColorShift_Top = Color3.fromRGB(158, 216, 255),
            OutdoorAmbient = Color3.fromRGB(103, 120, 152),
            AtmoDensity = if EnvironmentConsts.SNOW then 0.3 else 0.3,
            AtmoColor = if EnvironmentConsts.SNOW then Color3.fromRGB(158, 172, 202) else Color3.fromRGB(117, 142, 174),
            CloudsColor = Color3.fromRGB(57, 68, 87),
            CCTint = Color3.fromRGB(255, 255, 255)
        }
    }
else
    Settings.Lighting = {
        Day = {
            Brightness = 4.5,
            AtmoDensity = 0.3,
            AtmoGlare = 0,
            AtmoHaze = 0,
            CloudsCover = 0.554,
            CloudsDensity = 1,
            Ambient = Color3.fromRGB(100, 100, 100),
            OutdoorAmbient = Color3.fromRGB(50, 50, 50),
            ColorShift_Top = Color3.fromRGB(0, 0, 0),
            AtmoColor = Color3.fromRGB(199, 199, 199),
            CloudsColor = Color3.fromRGB(125, 143, 179),
            CCTint = Color3.fromRGB(255, 255, 255)
        },
        Night = {
            Brightness = 3,
            AtmoDensity = 0.35,
            AtmoGlare = 0,
            AtmoHaze = 2,
            CloudsCover = 0.554,
            CloudsDensity = 1,
            Ambient = Color3.fromRGB(100, 100, 100),
            OutdoorAmbient = Color3.fromRGB(50, 50, 50),
            ColorShift_Top = Color3.fromRGB(55, 145, 255),
            AtmoColor = Color3.fromRGB(102, 116, 140),
            CloudsColor = Color3.fromRGB(84, 111, 159),
            CCTint = Color3.fromRGB(255, 255, 255)
        },
        Storm = {
            Brightness = 2,
            AtmoDensity = 0.4,
            AtmoGlare = 0,
            AtmoHaze = 2.14,
            CloudsCover = 0.75,
            CloudsDensity = 1,
            Ambient = Color3.fromRGB(100, 100, 100),
            OutdoorAmbient = Color3.fromRGB(50, 50, 50),
            ColorShift_Top = Color3.fromRGB(176, 203, 255),
            AtmoColor = Color3.fromRGB(157, 148, 154),
            CloudsColor = Color3.fromRGB(84, 111, 159),
            CCTint = Color3.fromRGB(255, 255, 255)
        }
    }
end

local function Round(p3, p4)
    return math.floor(p3 / p4 + 0.5) * p4
end

local function SkewNumber(p5)
    local v2 = -p5 * 0.4
    local v3 = p5 * 0.2

    return math.floor((p5 + (math.random() * (v3 - v2) + v2)) / 50 + 0.5) * 50
end

Settings.ItemTypeToPlayerTable = {
    Texture = "Textures",
    Rim = "Rims",
    Glow = "Glows",
    BodyColor = "BodyColors",
    WindowColor = "WindowColors",
    WheelColor = "WheelColors",
    Engine = "Engine",
    SuspensionHeight = "SuspensionHeight",
    Brakes = "Brakes",
    HeadlightColor = "HeadlightColors",
    Spoiler = "Spoilers",
    SpoilerColor = "SpoilerColors",
    Color = "Colors"
}

return Settings
