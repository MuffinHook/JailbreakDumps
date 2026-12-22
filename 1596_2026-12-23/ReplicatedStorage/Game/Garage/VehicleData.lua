local function toUnix(p1)
    return DateTime.fromUniversalTime(p1.year, p1.month, p1.day, p1.hour - -5, p1.minute or 0).UnixTimestamp
end

local dynamicPrice = {
    days = 6,
    startPrice = 5000000,
    dropPerDay = 750000,
    floorPrice = 1250000,
    step = 10,
    buyPosition = Vector3.new(-229.538, 21.76, 72.338)
}
local t1 = {
    year = 2026,
    month = 12,
    day = 22,
    hour = 12,
    minute = 5
}

dynamicPrice.startAt = DateTime.fromUniversalTime(t1.year, t1.month, t1.day, t1.hour - -5, t1.minute or 0).UnixTimestamp

local t2 = {
    year = 2026,
    month = 12,
    day = 28,
    hour = 12,
    minute = 5
}

dynamicPrice.autoRetireAt = DateTime.fromUniversalTime(t2.year, t2.month, t2.day, t2.hour - -5, t2.minute or 0).UnixTimestamp

local t3 = {
    CategoryName = "Drift",
    ItemName = "Orbital Entry"
}
local t4 = {
    CategoryName = "Texture",
    ItemName = "Snowdrift"
}
local t5 = {
    CategoryName = "Rim",
    ItemName = "Zero-G"
}

dynamicPrice.rewardsByDay = {
    {
        founders = true,
        items = { t3, t4, t5 }
    },
    {
        items = { t3, t4, t5 }
    },
    {
        items = { t4, t5 }
    },
    {
        items = { t4, t5 }
    },
    {
        items = { t4 }
    },
    {
        items = {}
    }
}

local VehicleData = {
    {
        Type = "Chassis",
        Make = "Stardust",
        NoTrade = true,
        ExcludeFromSale = true,
        Price = dynamicPrice.startPrice,
        DynamicPrice = dynamicPrice,
        AutoRetireAt = dynamicPrice.autoRetireAt
    },
    {
        Type = "Chassis",
        Make = "TheBoulder",
        Hidden = true
    },
    {
        Type = "Chassis",
        Make = "Velociraptor",
        Season = 33,
        Level = 10,
        SeasonIconId = 82926904612776
    },
    {
        Type = "Motorcycle",
        Make = "Reaper",
        Price = 166000
    },
    {
        Type = "Chassis",
        Make = "Gromitt",
        Price = 175000
    },
    {
        Type = "Chassis",
        Make = "Fatalita",
        Price = 1000000
    },
    {
        Type = "Chassis",
        Make = "Renesis",
        Price = 200000
    },
    {
        Type = "Chassis",
        Make = "Samurai",
        Season = 32,
        Level = 10,
        SeasonIconId = 121478072818975
    },
    {
        Type = "Chassis",
        Make = "Bluebird",
        Hidden = true
    },
    {
        Type = "Chassis",
        Make = "JBX0031",
        Season = 31,
        Level = 10,
        SeasonIconId = 129670585059455
    },
    {
        Type = "Chassis",
        Make = "AdminNuke",
        Retired = true,
        NoGarageUI = true,
        NoTrade = true,
        DoNotGive = true
    },
    {
        Type = "Chassis",
        Make = "Polaire",
        Price = 850000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "BlackWidow",
        Season = 30,
        Level = 10,
        SeasonIconId = 84258261610895
    },
    {
        Type = "Heli",
        Make = "Bionic",
        Price = 1000000,
        AerialSpawn = true
    },
    {
        Type = "Chassis",
        Make = "PizzaDelivery",
        Hidden = true
    },
    {
        Type = "Chassis",
        Make = "BrickKar",
        Season = 29,
        SeasonIconId = 131867014795235,
        Level = 10
    },
    {
        Type = "Chassis",
        Make = "WYNDR",
        Hidden = true
    },
    {
        Type = "Chassis",
        Make = "Katana",
        Season = 28,
        Level = 10,
        SeasonIconId = 96705351809392
    },
    {
        Type = "Chassis",
        Make = "OrionM42",
        Hidden = true,
        ExcludeFromSale = true
    },
    {
        Type = "Chassis",
        Make = "Blackbeard",
        Season = 27,
        Level = 10,
        SeasonIconId = 78142656767840
    },
    {
        Type = "Chassis",
        Make = "Cobra",
        Season = 26,
        Level = 10,
        SeasonIconId = 133407953333770
    },
    {
        Type = "Chassis",
        Make = "Expeditioner",
        Hidden = true
    },
    {
        Type = "Chassis",
        Make = "Revox",
        Season = 25,
        Level = 10,
        SeasonIconId = 134904400574650
    },
    {
        Type = "Chassis",
        Make = "Manta",
        Hidden = true
    },
    {
        Type = "Chassis",
        Make = "Stormrider",
        Season = 24,
        SeasonIconId = 132412640219795,
        Level = 10
    },
    {
        Type = "Chassis",
        Make = "Tanker",
        Price = 80000,
        NoTradeWorldGarageSpawn = true
    },
    {
        Type = "Chassis",
        Make = "Iceborn",
        Price = 675000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Wedge",
        Season = 23,
        SeasonIconId = 106450572784202,
        Level = 10
    },
    {
        Type = "Chassis",
        Make = "Scorpio",
        Retired = true,
        NoTrade = false
    },
    {
        Type = "Chassis",
        Make = "Hammerhead",
        Hidden = true
    },
    {
        Type = "Chassis",
        Make = "Maverick",
        Season = 22,
        SeasonIconId = 18128198711,
        Level = 10
    },
    {
        Type = "Chassis",
        Make = "Venom",
        Hidden = true
    },
    {
        Type = "Chassis",
        Make = "OGLaMatador",
        Hidden = true
    },
    {
        Type = "Chassis",
        Make = "OGMonster",
        Level = 10,
        Season = 21,
        SeasonIconId = 17137444170
    },
    {
        Type = "Chassis",
        Make = "XRK",
        Price = 250000
    },
    {
        Type = "Chassis",
        Make = "Striker",
        Season = 20,
        SeasonIconId = 16176423092,
        Level = 10
    },
    {
        Type = "Chassis",
        Make = "Carbonara",
        Price = 800000,
        Retired = true
    },
    {
        Type = "Chassis3",
        Make = "SpeedYacht",
        Price = 250000
    },
    {
        Type = "Chassis",
        Make = "FrostCrawler",
        Season = 19,
        SeasonIconId = 15624648397,
        Level = 10
    },
    {
        Type = "Motorcycle",
        Make = "FalconS",
        Price = 80000
    },
    {
        Type = "Chassis",
        Make = "Successor",
        Price = 500000
    },
    {
        Type = "Chassis",
        Make = "Laviolette",
        Hidden = true
    },
    {
        Type = "Chassis",
        Make = "Longhorn",
        Season = 18,
        SeasonIconId = 14952760017,
        Level = 10
    },
    {
        Type = "Chassis",
        Make = "Fiasco",
        Hidden = true,
        Lite = true
    },
    {
        Type = "Chassis",
        Make = "Aperture",
        Price = 899000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Power1",
        Season = 17,
        Level = 10,
        SeasonIconId = 14279340201
    },
    {
        Type = "Chassis",
        Make = "PrisonBus",
        Price = 150000
    },
    {
        Type = "Chassis",
        Make = "Poseidon",
        Season = 16,
        Level = 10,
        SeasonIconId = 13686306316
    },
    {
        Type = "Chassis",
        Make = "Shogun",
        Season = 15,
        Level = 10,
        SeasonIconId = 12995659550
    },
    {
        Type = "Chassis",
        Make = "NASCAR75th",
        Hidden = true,
        NoGarageSpawnUnlessOwned = true
    },
    {
        Type = "Chassis",
        Make = "Semi",
        Price = 80000,
        Lite = true,
        NoPhysicalGarageSpawn = true,
        AllowCustomizeAnywhere = true
    },
    {
        Type = "Chassis",
        Make = "Parisian",
        Price = 720000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Proto8",
        Season = 14,
        Level = 10,
        SeasonIconId = 12425001512
    },
    {
        Type = "Chassis",
        Make = "Crown",
        Price = 400000
    },
    {
        Type = "Chassis",
        Make = "Bandit",
        Season = 13,
        Level = 10,
        SeasonIconId = 11811058057
    },
    {
        Type = "Heli",
        Make = "EscapeBot",
        Hidden = true,
        AerialSpawn = true
    },
    {
        Type = "Chassis",
        Make = "Javelin",
        Price = 929929,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "DesertCrawler",
        Price = 230000
    },
    {
        Type = "Chassis",
        Make = "ShellMark5",
        Price = 92000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Goliath",
        Season = 12,
        Level = 10,
        SeasonIconId = 11183663040
    },
    {
        Type = "Chassis",
        Make = "ShellClassic",
        Hidden = true,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Bloxy",
        Season = 11,
        Level = 10,
        SeasonIconId = 10529387816
    },
    {
        Type = "Chassis",
        Make = "TinyToy",
        Season = 11,
        Level = 8,
        SeasonIconId = 10529386892
    },
    {
        Type = "Chassis",
        Make = "Snake",
        Price = 649000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Macaron",
        Season = 10,
        Level = 10
    },
    {
        Type = "Chassis",
        Make = "JackRabbit",
        Season = 9,
        Level = 8
    },
    {
        Type = "Chassis",
        Make = "TowTruck",
        Price = 75000
    },
    {
        Type = "Chassis",
        Make = "MCL36",
        Price = 200000,
        Retired = true,
        NoTrade = true
    },
    {
        Type = "Chassis",
        Make = "MCL36FREE",
        NoMainWorldGarageSpawn = true,
        Retired = true,
        NoTrade = true,
        NoGarageUI = true
    },
    {
        Type = "Heli",
        Make = "Celsior",
        Season = 8,
        Level = 10
    },
    {
        Type = "Chassis",
        Make = "Badger",
        Price = 30000
    },
    {
        Type = "Chassis",
        Make = "IceBreaker",
        Price = 500000,
        Season = 7,
        Level = 10
    },
    {
        Type = "Custom",
        Make = "Tank",
        Price = 1000000
    },
    {
        Type = "Chassis",
        Make = "NASCAR2",
        Lite = true,
        Retired = true,
        NoTrade = true
    },
    {
        Type = "Chassis",
        Make = "NASCAR1",
        Price = 100000,
        Retired = true,
        NoTrade = true
    },
    {
        Type = "Chassis",
        Make = "Beignet",
        Price = 500000,
        Season = 6,
        Level = 10,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Concept",
        Price = 2500000
    },
    {
        Type = "Chassis",
        Make = "Torero",
        Price = 599000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Trailblazer",
        Price = 1000000
    },
    {
        Type = "Chassis",
        Make = "Ray9",
        Price = 200000
    },
    {
        Type = "Chassis",
        Make = "TheCamper",
        Price = 60000
    },
    {
        Type = "Chassis",
        Make = "BananaCar",
        Price = 100000,
        Season = 5,
        Level = 10,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Sentinel",
        Price = 250000
    },
    {
        Type = "Chassis",
        Make = "TheRattler",
        Price = 100000,
        Season = 4,
        Level = 10,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "TheAgent",
        Price = 600000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Interrogator",
        Price = 25000
    },
    {
        Type = "Chassis",
        Make = "Volt4x4",
        Price = 100000,
        Season = 3,
        Level = 10,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "AirTail",
        Price = 600000,
        Retired = true
    },
    {
        Type = "Heli",
        Make = "CrewCapsule",
        Price = 100000,
        Season = 2,
        Level = 10,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "BeamHybrid",
        Price = 100000,
        Season = 1,
        Level = 10,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Delorean",
        Price = 120000
    },
    {
        Type = "Heli",
        Make = "Drone",
        Price = 1000000,
        AerialSpawn = true,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Boxer",
        Price = 50000
    },
    {
        Type = "Chassis",
        Make = "MoltenM12",
        Price = 599000,
        Retired = true
    },
    {
        Type = "Heli",
        Make = "Lia",
        Price = 1000000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Deja",
        Price = 5000,
        Lite = true
    },
    {
        Type = "Chassis",
        Make = "Ray",
        Price = 25000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Challenger",
        Price = 50000
    },
    {
        Type = "Chassis",
        Make = "Surus",
        Price = 109000,
        Retired = true
    },
    {
        Type = "Heli",
        Make = "LittleBird",
        Price = 190000,
        AerialSpawn = true
    },
    {
        Type = "Chassis3",
        Make = "Sloop",
        Price = 1000000
    },
    {
        Type = "Chassis3",
        Make = "Cruiser",
        Price = 0,
        NoTrade = true
    },
    {
        Type = "Chassis",
        Make = "Chiron",
        Price = 500000
    },
    {
        Type = "Chassis",
        Make = "Cybertruck",
        Price = 100000
    },
    {
        Type = "Chassis",
        Make = "Roadster",
        Price = 600000
    },
    {
        Type = "Chassis3",
        Make = "Jet",
        Price = 1000000,
        NoMainWorldGarageSpawn = true
    },
    {
        Type = "Chassis3",
        Make = "Stunt",
        Price = 300000,
        NoMainWorldGarageSpawn = true
    },
    {
        Type = "Chassis",
        Make = "Raptor",
        Price = 150000,
        Season = 3,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "R8",
        Price = 200000,
        Season = 3,
        Retired = true
    },
    {
        Type = "Chassis3",
        Make = "JetSki",
        Price = 50000,
        NoMainWorldGarageSpawn = true
    },
    {
        Type = "Motorcycle",
        Make = "Patrol",
        Price = 45000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Jeep",
        Price = 0,
        Lite = true,
        NoTrade = true
    },
    {
        Type = "Chassis",
        Make = "Firetruck",
        Price = 120000
    },
    {
        Type = "Chassis",
        Make = "Arachnid",
        Price = 750000,
        Season = 2,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Torpedo",
        Price = 750000,
        Season = 2,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Ambulance",
        Price = 80000
    },
    {
        Type = "Chassis",
        Make = "Wraith",
        Gamepass = "BOSS",
        NoTrade = true
    },
    {
        Type = "Chassis",
        Make = "Classic",
        Price = 50000,
        Retired = true
    },
    {
        Type = "Heli",
        Make = "BlackHawk",
        Price = 1000000,
        AerialSpawn = true
    },
    {
        Type = "Heli",
        Make = "UFO",
        Price = 500000,
        AerialSpawn = true
    },
    {
        Type = "Chassis",
        Make = "SUV",
        Price = 40000,
        Retired = true
    },
    {
        Type = "Custom",
        Make = "Volt",
        Price = 1000000
    },
    {
        Type = "Chassis",
        Make = "McLaren",
        Price = 300000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "ATV",
        Price = 35000
    },
    {
        Type = "Chassis",
        Make = "Monster",
        Price = 1000000
    },
    {
        Type = "Chassis",
        Make = "Ferrari",
        Price = 200000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Mustang",
        Price = 50000,
        Retired = true
    },
    {
        Type = "DuneBuggy",
        Make = "DuneBuggy",
        Price = 45000,
        Retired = true
    },
    {
        Type = "Motorcycle",
        Make = "Dirtbike",
        Price = 35000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Bugatti",
        Price = 500000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "MiniCooper",
        Price = 25000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "Porsche",
        Price = 70000,
        Retired = true
    },
    {
        Type = "Chassis",
        Make = "SWATVan",
        Gamepass = "SWAT",
        NoTrade = true
    },
    {
        Type = "Chassis",
        Make = "Pickup",
        Price = 9000,
        Lite = true
    },
    {
        Type = "Chassis",
        Make = "Lamborghini",
        Price = 100000
    },
    {
        Type = "Heli",
        Make = "Heli",
        Price = 0,
        NoTrade = true,
        AerialSpawn = true
    },
    {
        Type = "Chassis",
        Make = "Model3",
        Price = 16000,
        Lite = true
    },
    {
        Type = "Chassis",
        Make = "Camaro",
        Price = 0,
        Lite = true,
        NoTrade = true
    },
    {
        Type = "Chassis",
        Make = "BankTruck",
        Price = 0,
        NoGarageSpawn = true,
        NoGarageUI = true,
        NoTrade = true
    },
    {
        Make = "JetPack",
        Price = 50000,
        NoMainWorldGarageSpawn = true,
        NoGarageUI = true,
        NoTrade = true
    }
}

for _, value in VehicleData do
    if value.Price ~= nil and value.Price <= 100000 and value.Level ~= 10 and value.Type ~= "Heli" then
        value.Lite = true
    end
end

local function updateAutoRetire()
    for _, value in VehicleData do
        if value.AutoRetireAt and not value.Retired and value.AutoRetireAt - workspace:GetServerTimeNow() <= 0 then
            value.Retired = true
        end
    end
end

updateAutoRetire()
task.spawn(function()
    while true do
        task.wait(10)
        updateAutoRetire()
    end
end)

return VehicleData
