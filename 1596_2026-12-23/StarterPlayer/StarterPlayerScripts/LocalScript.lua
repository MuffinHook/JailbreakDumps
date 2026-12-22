local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local isStudio = RunUtils.isStudio()
local UserInputService = game:GetService("UserInputService")
game:GetService("GuiService")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local R15IKv2 = require(ReplicatedStorage.Module.R15IKv2)
local UI = require(ReplicatedStorage.Module.UI)
local CollectionService = game:GetService("CollectionService")
local Joint = require(ReplicatedStorage.Std.Joint)
local Math = require(ReplicatedStorage.Module.Math)
local AlexParticles = require(ReplicatedStorage.Module.AlexParticles)
local AlexWM = require(ReplicatedStorage.Module.AlexWM)
local Settings = require(ReplicatedStorage.Resource.Settings)
local DynamicVehiclePriceUtils = require(ReplicatedStorage.Game.Garage.DynamicVehiclePriceUtils)
local StarterGui = game:GetService("StarterGui")
local Localization = require(ReplicatedStorage.Module.Localization)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local Audio = require(ReplicatedStorage.Std.Audio)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local RunConsts = require(ReplicatedStorage.App.RunConsts)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Binder = require(ReplicatedStorage.Std.Binder)
local TableUtils
local PartUtils
local Maid
local waitForChild
local GameSettingsService
local gameSettingType
local gameSettingCategory
local TradeService
local Handcuffs
local TradeUtils
local MovementConsts
local StreamingHelperUtils
local ItemUtils
local TextChatService
local RichTextUtils
local PlayerModuleService
local InputUtils
local EnvironmentConsts
local EnvironmentUtils
local HapticEffect
local RegionUtils
local VehicleSeatPose
local VehicleKickflip
local DealershipRobberyConsts
local Angles
local new
local cframe
local floor
local abs
local log
local max
local em

do
    TableUtils = require(ReplicatedStorage.Std.TableUtils)
    PartUtils = require(ReplicatedStorage.Std.PartUtils)
    Maid = require(ReplicatedStorage.Std.Maid)
    waitForChild = require(ReplicatedStorage.Std.waitForChild)
    GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
    gameSettingType = require(ReplicatedStorage.GameSettings.gameSettingType)
    gameSettingCategory = require(ReplicatedStorage.GameSettings.gameSettingCategory)
    TradeService = require(ReplicatedStorage.Trade.TradeService)
    Handcuffs = require(ReplicatedStorage.Game.ItemConfig.Handcuffs)
    TradeUtils = require(ReplicatedStorage.Trade.TradeUtils)
    MovementConsts = require(ReplicatedStorage.Movement.MovementConsts)

    require(ReplicatedStorage.HumanoidUnload.HumanoidUnloadUtils)
    require(ReplicatedStorage.Game.Destructible.DestructibleUtils)

    StreamingHelperUtils = require(ReplicatedStorage.App.StreamingHelperUtils)
    ItemUtils = require(ReplicatedStorage.App.ItemUtils)
    TextChatService = game:GetService("TextChatService")
    RichTextUtils = require(ReplicatedStorage.Std.RichTextUtils)
    PlayerModuleService = require(ReplicatedStorage.PlayerModule.PlayerModuleService)
    InputUtils = require(ReplicatedStorage.Std.InputUtils)
    EnvironmentConsts = require(ReplicatedStorage.Environment.EnvironmentConsts)
    EnvironmentUtils = require(ReplicatedStorage.Environment.EnvironmentUtils)

    require(ReplicatedStorage.Std.RateLimiter)

    HapticEffect = require(ReplicatedStorage.App.HapticEffect)
    RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
    VehicleSeatPose = require(ReplicatedStorage.Vehicle.VehicleSeatPose)
    VehicleKickflip = require(ReplicatedStorage.Vehicle.VehicleKickflip)
    DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
    Angles = CFrame.Angles
    new = Vector3.new
    cframe = CFrame.new(0, 0, 0)
    floor = math.floor
    abs = math.abs
    log = math.log
    max = math.max

    if not RunUtils.isStudio() then
        print("Build:", "22 Dec @ 11:52 AM EST @d3b65b3")
    end

    em = {}
end

local v1 = waitForChild(ReplicatedStorage, "GenericRemoteEvent", 30):catch(warn)
local v2

for _ = 1, 10 do
    local RemoteEvent = Instance.new("RemoteEvent")

    RemoteEvent.Name = Math.GUID()
    RemoteEvent.Parent = ReplicatedStorage.Resource
end

local v3
local event = {}
local FireServer = Instance.new("RemoteEvent").FireServer

local function EventFireServer(p1, ...)
    local v12 = v2

    if not v3 or not v3[p1] then
    end

    FireServer(v12, v13, ...)
end

function event.FireServer(_, p3, ...)
    return EventFireServer(p3, ...)
end

function em.bsqb553i(p4)
    em.hems = true
    v3 = p4
end

local function OnClientEvent(p5, ...)
    assert(em[p5], p5)(...)
end

local function ConnectEvents()
    local v14, v15 = v1:await()

    if not v14 then
        error("Bad error... could not find `GenericGameEvent`")
    end

    v15.Name = Math.GUID()
    v2 = v15
    v15.OnClientEvent:Connect(OnClientEvent)
end

local PlayerGui
local TeamValue
local screenGui
local productGui
local v4
local v5
local PlayerUtils
local InventoryItemUtils
local InventoryItemSystem
local ItemSystem

do
    StarterGui.ResetPlayerGuiOnSpawn = false
    PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
    TeamValue = LocalPlayer:WaitForChild("TeamValue")

    local function GetScreenGui(name)
        local screenGui = PlayerGui:FindFirstChild(name)

        if not screenGui then
            screenGui = ReplicatedStorage.StarterGui:FindFirstChild(name):Clone()
            screenGui.Parent = PlayerGui
        end

        return screenGui
    end

    screenGui = PlayerGui:FindFirstChild("MainGui")

    if not screenGui then
        screenGui = ReplicatedStorage.StarterGui:FindFirstChild("MainGui"):Clone()
        screenGui.Parent = PlayerGui
    end

    productGui = PlayerGui:FindFirstChild("ProductGui")

    if not productGui then
        productGui = ReplicatedStorage.StarterGui:FindFirstChild("ProductGui"):Clone()
        productGui.Parent = PlayerGui
    end

    v4 = PlayerGui:FindFirstChild("Particles")

    if not v4 then
        v4 = ReplicatedStorage.StarterGui:FindFirstChild("Particles"):Clone()
        v4.Parent = PlayerGui
    end

    v5 = PlayerGui:FindFirstChild("DeathGui")

    if not v5 then
        v5 = ReplicatedStorage.StarterGui:FindFirstChild("DeathGui"):Clone()
        v5.Parent = PlayerGui
    end

    local v16 = PlayerGui:FindFirstChild("CircleAction")

    if not v16 then
        v16 = ReplicatedStorage.StarterGui:FindFirstChild("CircleAction"):Clone()
        v16.Parent = PlayerGui
    end

    UI.CircleAction.Frame = v16.CircleAction
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
    PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
    PlayerUtils.init()
    InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
    InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
    ItemSystem = require(ReplicatedStorage.Game.ItemSystem.ItemSystem)
    ItemSystem.Init({
        em = em,
        Event = event
    })
    require(ReplicatedStorage.Game.AmmoGui).Init({
        GetScreenGui = GetScreenGui
    })

    local function childAdded(child)
        if child:GetAttribute("Required") then
            return
        end

        child:SetAttribute("Required", true)

        local module = require(child)

        if rawget(module, "Init") then
            module.Init({
                Event = event,
                em = em,
                ScreenGui = screenGui
            })
        end

        ItemSystem.Register(module)
    end

    for _, child in ReplicatedStorage.Game.Item:GetChildren() do
        childAdded(child)
    end

    ReplicatedStorage.Game.Item.ChildAdded:Connect(childAdded)
    require(ReplicatedStorage.Game.ItemSystem.ItemCamera).Init()
    require(ReplicatedStorage.Game.ItemSkin.ItemSkin).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.ItemSkin.UI.UI).Init()

    local PoliceReportUI = require(ReplicatedStorage.Game.PoliceReportUI.PoliceReportUI)

    PoliceReportUI.Init()

    function em.leemfqso(p6)
        PoliceReportUI.Display(p6)
    end
end

local t1 = {}

local function ThreadLoopAdd(i, c)
    local t7 = {
        t = 0,
        i = i,
        c = c
    }

    table.insert(t1, t7)
end

local WindowGroup
local CharacterBinder
local CharacterUtil
local t2
local vehicle
local nitroState
local v6
local v7
local v8
local v9
local EzUtils
local t3
local VehicleUtils
local VehicleStateBinder
local Classes

do
    local lastTime = os.clock()

    local function Stepped()
        local now = os.clock()
        local dt = now - lastTime

        lastTime = now
        debug.profilebegin("Thread Loop")

        for i = 1, #t1 do
            local v17 = t1[i]

            if now - v17.t > v17.i then
                v17.t = now
                v17.c(now, dt)
            end
        end

        debug.profileend()
    end

    RunService.Heartbeat:Connect(Stepped)

    local function HasPerm(perm)
        local v18 = false
        local ok, result = pcall(function()
            if perm.Group then
                v18 = true
                v18 = v18 and LocalPlayer:IsInGroup(perm.Group)

                if perm.Rank then
                    v18 = v18 and LocalPlayer:GetRankInGroup(perm.Group) >= perm.Rank
                end
            end

            if v18 then
                return
            end

            if perm.Id then
                v18 = true
                v18 = v18 and perm.Id[tostring(LocalPlayer.UserId)]
            end
        end)

        if not ok then
            print(result)
        end

        return ok and v18
    end

    WindowGroup = AlexWM.MakeWindowGroup()
    CharacterBinder = require(ReplicatedStorage.App.CharacterBinder)
    CharacterBinder:Start()
    CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
    require(ReplicatedStorage.Inventory.InventorySystem).init()

    local HotbarSystem = require(ReplicatedStorage.Hotbar.HotbarSystem)

    HotbarSystem.init()
    GameUtil.OnTeamChanged:Connect(function(p7)
        HotbarSystem.setColor(Settings.TeamColor[p7])
    end)
    require(ReplicatedStorage.Hotbar.HotbarItemBinder):GetClassAddedSignal():Connect(function()
        HotbarSystem.setColor(Settings.TeamColor[GameUtil.Team])
    end)
    Binder.new("BarbedWireClient", function(instance)
        local maid = Maid.new()
        local lastTime = 0

        maid:GiveTask(instance.Touched:Connect(function(hit)
            local Character = LocalPlayer.Character

            if not Character or hit.Parent ~= Character then
                return
            end

            local Humanoid = Character:FindFirstChild("Humanoid")

            if not Humanoid or Humanoid:GetLimb(hit) == Enum.Limb.Unknown then
                return
            end

            local now = os.clock()

            if now - lastTime < 0.3 then
                return
            end

            lastTime = now

            local n3 = 30
            local BarbedWireDamage = instance:GetAttribute("BarbedWireDamage")

            if BarbedWireDamage then
                assert(typeof(BarbedWireDamage) == "number")
                n3 = BarbedWireDamage
            end

            -- decoded: "l5as3lze"
            event:FireServer(
                "l" .. ("t0a5z3m8"):sub(3, 4):reverse() .. "" .. "" .. ("xsiszl3sbit"):sub(5, 8):reverse():reverse():reverse() .. "" .. "e",
                n3,
                "Wire"
            )
        end))

        return maid
    end):Start()
    t2 = {}
    vehicle = nil
    nitroState = {
        Nitro = 50,
        NitroLastMax = 50,
        VehiclesOwned = {},
        VehiclesRented = {}
    }
    v6 = Vector3.new(0, 0, 0)
    v7 = false
    v8 = false
    GameUtil.Schedule = "Yard"
    v9 = false
    EzUtils = require(ReplicatedStorage.EzUi.EzUtils)

    local function SelectIfGamepad(ifGamepad)
        EzUtils.selectIfGamepad(ifGamepad)
    end

    t3 = {}
    t3.MainWindowGroup = WindowGroup
    t3.ScreenGui = screenGui
    t3.ProductGui = productGui
    t3.Event = event
    t3.em = em
    t3.UI = UI
    t3.SelectIfGamepad = SelectIfGamepad

    function t3.GetVehiclePacket()
        return vehicle
    end

    VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
    VehicleUtils.Init({
        GetVehiclePacket = t3.GetVehiclePacket,
        em = em,
        Event = event,
        nitroState = nitroState
    })
    VehicleStateBinder = require(ReplicatedStorage.Game.VehicleStateBinder)
    VehicleStateBinder:Start()
    Classes = VehicleUtils.Classes
    Classes.Chassis = require(ReplicatedStorage.Module.AlexChassis)
    Classes.Chassis.init({
        ScreenGui = screenGui
    })
    Classes.Chassis.SetEvent(event)
    Classes.Chassis2 = require(ReplicatedStorage.Module.AlexChassis2)
    Classes.Chassis2.SetEvent(event)
    Classes.Volt = require(ReplicatedStorage.Game.Vehicle.Volt)
    Classes.Volt.Init({
        Event = event,
        em = em
    })
    Classes.Tank = require(ReplicatedStorage.Tank.TankService)
    Classes.Tank.init()
end

local n1 = 0

local function PromptPurchase(packet)
    local PassId = packet.PassId
    local v19 = n1 + 1

    n1 = v19

    if packet.OldPassId then
        MarketplaceService:PromptPurchase(LocalPlayer, packet.OldPassId)
    else
        MarketplaceService:PromptGamePassPurchase(LocalPlayer, PassId)
    end

    productGui.Gamepass.ContainerFrame.TextLabel.Text = packet.Text
    task.delay(0.4, function()
        if n1 == v19 then
            productGui.Gamepass.Visible = true
        end
    end)
end

local GamepassSystem
local GamepassUtils
local Notification
local SidebarUI
local DefaultActions
local Time
local VehicleSystem

do
    local function PromptGamePassPurchaseFinished(_, _, _)
        n1 += 1
        productGui.Gamepass.Visible = false
    end

    MarketplaceService.PromptGamePassPurchaseFinished:Connect(PromptGamePassPurchaseFinished)
    MarketplaceService.PromptPurchaseFinished:Connect(PromptGamePassPurchaseFinished)

    function em.ixmynf9r(packet)
        PromptPurchase(packet)
    end

    GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
    GamepassSystem.Init()
    GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
    GamepassUtils.Init({
        PromptPurchase = PromptPurchase
    })
    t3.PromptPurchase = PromptPurchase
    Notification = require(ReplicatedStorage.Game.Notification)
    Notification.Init({
        Event = event,
        em = em
    })
    SidebarUI = require(ReplicatedStorage.Game.SidebarUI)
    SidebarUI.Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.GameAnalytics).initClient()
    DefaultActions = require(ReplicatedStorage.Game.DefaultActions)
    require(ReplicatedStorage.CmdrExt.CmdrExtSystem).init()
    Time = require(ReplicatedStorage.Module.Time)
    Time.Init()
    require(ReplicatedStorage.Module.Confirmation).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.DisplayDamage).init()
    require(ReplicatedStorage.Game.CharacterAnim).init()
    require(ReplicatedStorage.Module.NetSync).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.OwnedPart.OwnedPartSystem).init()
    require(ReplicatedStorage.Game.TrainSystem).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.TrackSwitch).Init({
        Event = event,
        em = em
    })
    Classes.Heli = require(ReplicatedStorage.Game.Vehicle.Heli)(t3)
    require(ReplicatedStorage.Game.Museum)(t3, ItemSystem)
    require(ReplicatedStorage.Game.L18n)({
        ScreenGui = screenGui
    })
    require(ReplicatedStorage.Game.Level2.LevelSystem).init()
    require(ReplicatedStorage.Game.TurbineSystem).init()
    require(ReplicatedStorage.AirDrop.BriefcaseBinder):Start()
    require(ReplicatedStorage.Plane.PlaneBinder):Start()
    require(ReplicatedStorage.Game.Hologram).Init()
    require(ReplicatedStorage.Game.Codes).Init({
        MainWindowGroup = WindowGroup,
        Event = event
    })
    require(ReplicatedStorage.Game.SecretBases).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.Robbery.RobberyBank.RobberyBank).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Jewelry.RobberyJewelry).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.Robbery.RobberyCargoTrain).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.Robbery.RobberyPassengerTrain).Init({
        Event = event,
        em = em,
        ScreenGui = screenGui
    })
    require(ReplicatedStorage.Game.Robbery.RobberyCargoPlane).Init({
        Event = event,
        em = em,
        Team = TeamValue,
        ScreenGui = screenGui
    })
    require(ReplicatedStorage.Game.Cell).Init({
        Event = event,
        em = em,
        ScreenGui = screenGui
    })
    require(ReplicatedStorage.Game.MilitaryIsland).Init()

    local JetSki = require(ReplicatedStorage.Game.VehicleSystem.JetSki)

    require(ReplicatedStorage.Game.Plane.BaseUserControlledPlane).Init()

    local Jet = require(ReplicatedStorage.Game.Plane.Jet)

    Jet.Init({
        Event = event,
        em = em
    })

    local Stunt = require(ReplicatedStorage.Game.Plane.Stunt)

    VehicleSystem = require(ReplicatedStorage.Game.VehicleSystem)
    VehicleSystem.Init({
        Event = event,
        em = em
    })
    VehicleSystem.RegisterModule(JetSki)
    VehicleSystem.RegisterModule(Jet)
    VehicleSystem.RegisterModule(Stunt)

    function em.b01yxdqs(p11, p12)
        local v20 = VehicleSystem.WaitForVehiclePacket(LocalPlayer)

        if v20 == nil then
            error("No vehicle exists for LocalPlayer")
        end

        v20:UpdateMissileUI(p11, p12)
    end

    local Missile = require(ReplicatedStorage.Game.Missile)

    function em.fap2ubun(p13, p14, p15, p16)
        Missile.LaunchMissile(p13, p14, p15, p16)
    end

    require(ReplicatedStorage.Game.Robbery.PuzzleFlow).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.Robbery.PowerPlant.PowerPlant).Init({
        Event = event,
        em = em
    })

    local JetPack = require(ReplicatedStorage.Game.JetPack.JetPack)

    JetPack.Init({
        Event = event,
        em = em
    })
    JetPack.Signal.OnEquipped:Connect(function()
        InventoryItemSystem.unequipAll()
    end)

    local Streetlights = require(ReplicatedStorage.Game.Streetlights)

    Streetlights.init()

    function em.mscuiris()
        Streetlights.Flicker()
    end

    function em.o2uuz4bm(p17)
        Streetlights.SetEnabled(p17)
    end

    require(ReplicatedStorage.App.MinimapService).init()
    require(ReplicatedStorage.Game.RoadSpikeSystem).Init({
        Event = event
    })
    require(ReplicatedStorage.Game.WorldMarker.WorldMarkerSystem).init()
    require(ReplicatedStorage.Game.RobberyMarkerSystem).init()
    require(ReplicatedStorage.Game.LightningSystem).Init({
        em = em
    })
    require(ReplicatedStorage.Game.April2020LiveEventLoader).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.Boat.Boat).Init()

    local Sloop = require(ReplicatedStorage.Game.Boat.Sloop)

    VehicleSystem.RegisterModule(Sloop)

    local Cruiser = require(ReplicatedStorage.Game.Boat.Cruiser)

    VehicleSystem.RegisterModule(Cruiser)

    if RunUtils.isMainWorld() then
        require(ReplicatedStorage.Game.BoatScenery).Init()
    end

    require(ReplicatedStorage.Game.Lighthouse).Init()
    require(ReplicatedStorage.Game.Drawbridge).Init({
        em = em
    })
    require(ReplicatedStorage.Game.NukeControl).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.Robbery.CargoShip.CargoShipCoordinator).Init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.RobberyMoneyUI.RobberyMoneyUI).Init()
    require(ReplicatedStorage.Game.DuffelBag.DuffelBagBinder):Start()
    require(ReplicatedStorage.Game.GunShop.GunShopSystem).init()
    require(ReplicatedStorage.Game.GunShop.GunShopUI).init({
        Event = event,
        em = em
    })
    require(ReplicatedStorage.Game.ContextMessage.ContextMessageUI).init()
    require(ReplicatedStorage.Game.C4.C4System).init({
        em = em
    })
    require(ReplicatedStorage.Game.SmokeGrenade.SmokeGrenadeSystem).init()
    require(ReplicatedStorage.Game.Level2.LevelUISystem).init()
    require(ReplicatedStorage.Game.Contract.ContractSystem).init()
    require(ReplicatedStorage.Game.Contract.ContractUISystem).init()
    require(ReplicatedStorage.Game.Season.SeasonUISystem).init()
    require(ReplicatedStorage.Game.Season.SeasonSystem).init()
    require(ReplicatedStorage.Game.Robbery.MoneyTruck.MoneyTruckSystem).init()
    require(ReplicatedStorage.Game.NorthernLights).init()
    require(ReplicatedStorage.Game.Dog.DogSystem).init()
    require(ReplicatedStorage.Game.Adoption.AdoptionStandUI).init()
    require(ReplicatedStorage.Game.Adoption.AdoptionSystem).init()
    require(ReplicatedStorage.Home.HomeUI.HomeSaleUISystem).init()
    require(ReplicatedStorage.Home.HomeSystem).init()
    require(ReplicatedStorage.Home.ItemPlacer.ItemPlacerSystem).init()
    require(ReplicatedStorage.Home.Surface.SurfaceSystem).init()
    require(ReplicatedStorage.Home.HomeItem.HomeItemSystem).init()
    require(ReplicatedStorage.Home.HomeItem.Fabricate.Turret).init({
        Event = event
    })
    require(ReplicatedStorage.Home.HomeItem.Fabricate["Trapped Bookshelf"]).init({
        Event = event
    })
    require(ReplicatedStorage.Home.HomeItem.Fabricate["Trapped Spikes"]).init({
        Event = event
    })
    require(ReplicatedStorage.Game.Robbery.TombRobbery.TombRobberySystem).init({
        Event = event
    })
    require(ReplicatedStorage.Game.Cart.CartSystem).init()
    require(ReplicatedStorage.Game.ProximityCamShake.ProximityCamShakeSystem).init()
    require(ReplicatedStorage.Game.ProximitySound.ProximitySoundSystem).init()
    require(ReplicatedStorage.Game.DartDispenser.DartDispenserSystem).init()
    require(ReplicatedStorage.Game.Plank.PlankSystem).init()
    require(ReplicatedStorage.Game.MilitaryTurret.MilitaryTurretSystem).init({
        Event = event
    })
    require(ReplicatedStorage.Game.Destructible.DestructibleSystem).init()
    require(ReplicatedStorage.Game.PlayerMarkerSystem).init()
    require(ReplicatedStorage.Game.TopExpBoard.TopExpBoardSystem).init()
    require(ReplicatedStorage.Game.CatalogPurchaseSystem).init()
    require(ReplicatedStorage.CCTV.CCTVService).init()

    local ActionButtonLayoutService = require(ReplicatedStorage.ActionButton.ActionButtonLayoutService)
    local ActionButtonLayoutValidate = require(ReplicatedStorage.ActionButton.ActionButtonLayoutValidate)
    local ActionButtonKeybindValidate = require(ReplicatedStorage.GameSettings.ActionButtonKeybindValidate)
    local ActionButtonKeybindService = require(ReplicatedStorage.GameSettings.ActionButtonKeybindService)

    ActionButtonLayoutService.init({
        Event = event
    })
    ActionButtonKeybindService.init({
        Event = event
    })

    local t8 = {}
    local t9 = {}
    local t10 = {}

    function em.daesxmp8(p18)
        t9 = p18

        for key, value in pairs(p18) do
            if key == ActionButtonLayoutValidate.SETTING_KEY then
                ActionButtonLayoutService.applyFromSettings(value)
            elseif key == ActionButtonKeybindValidate.SETTING_KEY then
                ActionButtonKeybindService.applyFromSettings(value)
            else
                local setting = GameSettingsService.getSettingByName(key)

                if setting then
                    if not setting.noSave then
                        GameSettingsService.setValue(setting, value)
                    end
                else
                    t8[key] = value
                end
            end
        end
    end

    local function handleSetting(setting)
        local v21 = t8[setting.name]

        if v21 ~= nil then
            t8[setting.name] = nil

            if not setting.noSave then
                GameSettingsService.setValue(setting, v21)
            end
        end

        setting.onChanged:Connect(function(p19)
            if setting.noSave then
                return
            end

            local v22 = (t10[setting.name] or 0) + 1

            t10[setting.name] = v22

            if t9[setting.name] ~= p19 then
                t9[setting.name] = p19
                task.delay(0.25, function()
                    if t10[setting.name] == v22 then
                        -- decoded: "oxzjoa4v"
                        event:FireServer(
                            "o" .. ("vkd04aojzxc"):sub(5, 10):reverse():reverse():reverse():reverse():reverse() .. "" .. "v",
                            setting.name,
                            p19
                        )
                    end
                end)
            end
        end)
    end

    GameSettingsService.onAdded:Connect(handleSetting)

    for _, setting in ipairs(GameSettingsService.getAll()) do
        handleSetting(setting)
    end

    require(ReplicatedStorage.VehicleLink.VehicleLinkBinder):Start()
    require(ReplicatedStorage.Elevator.ElevatorBinder):Start()
    require(ReplicatedStorage.Casino.CasinoService).init()
    require(ReplicatedStorage.TransportJet.TransportJetService).init()
    require(ReplicatedStorage.DamageIndicator.DamageIndicatorService).init()
    require(ReplicatedStorage.Trade.TradeService).init({
        em = em
    })

    if RunUtils.isTradeWorld() then
        require(ReplicatedStorage.Trade.TradeDesireService).init()
    end

    require(ReplicatedStorage.RewardSpinner.RewardSpinnerService).init()
    require(ReplicatedStorage.HyperChrome.HyperChromeService).init()
    require(ReplicatedStorage.RobberyBonus.RobberyBonusService).init({
        em = em
    })
    require(ReplicatedStorage.Safes.SafesService).init({
        em = em
    })
    require(ReplicatedStorage.GuardNPC.GuardNPCBinder):Start()
    require(ReplicatedStorage.AirDrop.AirDropService).init({
        em = em
    })
    require(ReplicatedStorage.App.HoldEService).init()
    require(ReplicatedStorage.TargetingIndicator.TargetingIndicatorService).init()
    require(ReplicatedStorage.Forcefield.ForcefieldService).init()
    require(ReplicatedStorage.SpawnSelection.SpawnSelectionService).init()
    require(ReplicatedStorage.Consumables.ConsumablesService).init()
    require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleService).init()
    require(ReplicatedStorage.TrackingSpotlight.TrackingSpotlightService).init()
    require(ReplicatedStorage.GameMode.GameModeService).init({
        em = em
    })
    require(ReplicatedStorage.DragStrip.DragStripService).init()
    require(ReplicatedStorage.App.CircleActionBinder):Start()
    require(ReplicatedStorage.Turret2.TurretService).init()
    require(ReplicatedStorage.App.OnboardTutorialService).init()
    require(ReplicatedStorage.Commerce.CommerceService).init()

    if RunUtils.isMainWorld() then
        require(ReplicatedStorage.Walmart.WalmartService).init()
    end
end

local CashBuyUI = require(ReplicatedStorage.Game.CashBuyUI)

CashBuyUI.Init({
    Event = event,
    em = em
})
Settings.FetchProducts()

local Falling = require(ReplicatedStorage.Game.Falling)

Falling.Init({
    Event = event,
    em = em
})

local Paraglide = require(ReplicatedStorage.Game.Paraglide)

do
    Paraglide.Init({
        Event = event,
        em = em
    })

    local function comma(p20)
        local v23, v24, v25 = string.match(p20, "^([^%d]*%d)(%d*)(.-)$")

        return v23 .. v24:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v25
    end

    local function FormatMoney(p21)
        local v26 = if p21 >= 0 then "" else "-"
        local v27 = abs(p21)
        local v28, v29, v30 = string.match(v27, "^([^%d]*%d)(%d*)(.-)$")

        return v26 .. Localization:FormatByKey("General.Cash", {
            v28 .. v29:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v30
        })
    end
end

local function LerpTable(p22, goals, n4)
    local t11 = {}

    for key, goal in next, goals do
        local start = p22[key]

        t11[key] = if type(goal) == "number" then (1 - n4) * start + n4 * goal else start:lerp(goal, n4)
    end

    return t11
end

local t4 = {}

local function PlaySound(p23, p24, p25)
    if not p24.Source then
        return
    end

    p24.Play = true

    if not p25 then
        event:FireServer("iz11vd9l", p23, p24)
    end

    em.iz11vd9l(LocalPlayer.Name, p23, p24)
end

local function StopSound(p26, p27)
    local t12 = {}

    if not p27 then
        event:FireServer("iz11vd9l", p26, t12)
    end

    em.iz11vd9l(LocalPlayer.Name, p26, t12)
end

do
    local n5 = 0

    function em.iz11vd9l(p28, p29, p30)
        local Source = p30.Source
        local Volume = p30.Volume or 0.5

        if Volume > 2 then
            Volume = 2
        end

        if Volume ~= Volume then
            Volume = 0.5
        end

        local Pitch = p30.Pitch or 1
        local MaxTime = p30.MaxTime or 1
        local Looped = p30.Looped
        local Play = p30.Play
        local TimeStart = p30.TimeStart
        local Delay = p30.Delay
        local EmitterSize = p30.EmitterSize or 10

        if p30.TimeStop then
            MaxTime = TimeStart + p30.TimeStop
        end

        local proxy = n5 + 1

        n5 = proxy

        local name = p30.Multi and ("%s_%s_%d"):format(p28, p29, proxy) or ("%s_%s"):format(p28, p29)
        local v31 = t4[name]

        if v31 then
            v31.Object:Stop()
            v31.Object:Destroy()
            t4[name] = nil
        end

        if not Play or not Source then
            return
        end

        local sound = Settings.Sounds[p29]

        if not sound then
            return
        end

        local Sound = Instance.new("Sound")

        Sound.SoundId = "rbxassetid://" .. sound

        if TimeStart then
            Sound.TimePosition = TimeStart
        end

        if p30.SoundGroup then
            Sound.SoundGroup = p30.SoundGroup
        end

        Sound.Name = name
        Sound.Looped = Looped
        Sound.Volume = Volume
        Sound.PlaybackSpeed = Pitch
        Sound.EmitterSize = EmitterSize
        Sound.MaxDistance = 400
        Sound.Parent = Source

        if Delay then
            delay(Delay, function()
                Sound:Play()
            end)
        else
            Sound:Play()
        end

        t4[name] = {
            Object = Sound,
            Proxy = proxy
        }

        local function Expire()
            local v32 = t4[name]

            if not v32 or proxy < v32.Proxy then
                return
            end

            v32.Object:Stop()
            v32.Object:Destroy()
            t4[name] = nil
        end

        delay(MaxTime, Expire)
    end
end

local function Fireworks(count)
    local State = AlexParticles.MakeState()

    State.Frame = v4.Particles
    AlexParticles.EasySimulate(State, 4)

    local AbsoluteSize = State.Frame.AbsoluteSize
    local X = AbsoluteSize.X
    local Y = AbsoluteSize.Y

    local function OnDestroy(_)
        if count <= 4 or math.random() > 0.2 then
            PlaySound("FireworkBang", {
                Multi = true,
                Source = screenGui,
                Volume = 0.2 + math.random() * 0.3
            }, true)
        end
    end

    for _ = 1, count do
        local v33 = Y * 0.3 + Y * 0.6 * math.random()
        local v34 = Vector3.new(0, -400, 0) + Math.Uniform2D(150)
        local ttl = (Y - v33) / v34.magnitude
        local v35 = AlexParticles.Firework(State, new(math.random() * X, Y, 0), v34, Vector3.new(0, 0, 0))

        v35.ttl = ttl
        v35.OnDestroy = OnDestroy
        wait(0.1 + math.random() * 0.1 * 0.5)
    end
end

local v10

do
    function em.eodszlbu(count)
        assert(count <= 50)
        Fireworks(count)
    end

    t3.Fireworks = Fireworks
    require(ReplicatedStorage.Game.Party).Init({
        Fireworks = Fireworks
    })

    function t3.AttemptArrest(p32)
        -- decoded: "mj0g2v0s"
        event:FireServer("m" .. ("p9huv2g0jb1a"):sub(5, 9):reverse() .. "" .. "0s", p32)
    end

    v10 = nil

    local function beginArrestHold(p33)
        v10 = math.random(1, 1073741824)
        -- decoded: "zvzijm2j"
        event:FireServer("z" .. ("ogmjizvpx5"):sub(3, 7):reverse() .. "" .. "2j", p33, v10)
    end
end

local function finishArrestHold()
    if not v10 then
        return false
    end

    -- decoded: "mj0g2v0s"
    event:FireServer(
        "m" .. "" .. ("ufvjo"):sub(4, 4):reverse() .. "" .. "" .. ("ub8v2g0z"):sub(4, 7):reverse():reverse():reverse() .. "" .. "0s",
        v10
    )
    v10 = nil

    return true
end

function em.e44k3bsk(p34)
    if p34.Bribed then
        em.cacmb4z9({
            Title = "Arrest",
            Text = ("You are bribed! Wait %d seconds."):format(p34.Bribed)
        })
    end
end

local function AttemptPickPocket(p35)
    -- decoded: "epzbiz9q"
    event:FireServer(
        "e" .. ("oa9bzpkt"):sub(4, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "iz9q",
        p35.Name
    )
end

local function AttemptBreakout(p36)
    -- decoded: "puc3rhts"
    event:FireServer(
        "p" .. ("ywurdo1"):sub(3, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("kfg2ctx"):sub(5, 5):reverse():reverse():reverse() .. "" .. "" .. ("vbthr3eew2"):sub(3, 6):reverse():reverse():reverse() .. "" .. "s",
        p36.Name
    )
end

function em.vcapi4xl(p37)
    if p37.Cooldown then
        em.cacmb4z9({
            Title = "Breakout",
            Text = ("Wait %d seconds."):format(p37.Cooldown)
        })
    end
end

local function AttemptTrade(player)
    if TradeService.checkAlreadyInitiated(player, LocalPlayer) then
        TradeService.acceptInitiation(player.UserId)
    else
        TradeService.sendInitiation(player.UserId)
    end
end

function t3.AttemptVehicleEject(p38)
    -- decoded: "aivwcivz"
    event:FireServer(
        "a" .. ("dnxix"):sub(4, 4):reverse():reverse():reverse() .. "" .. "" .. ("um3vicwvx"):sub(4, 8):reverse() .. "" .. "z",
        p38
    )
end

local function ejectVehicleOccupant(part)
    -- decoded: "aivwcivz"
    event:FireServer(
        "a" .. "" .. ("qiqpmy"):sub(2, 2):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("rvfpr"):sub(2, 2):reverse():reverse():reverse() .. "" .. "" .. ("uicww"):sub(2, 4):reverse():reverse():reverse() .. "" .. "vz",
        part
    )
end

local function AttemptVehicleHotwire(parent, p39)
    -- decoded: "ikm8fbrq"
    event:FireServer(
        "i" .. "" .. ("x5kn"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("bgmfy"):sub(3, 3):reverse() .. "" .. "" .. ("i8if"):sub(2, 2):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("rjbfa3s"):sub(3, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("wyrs"):sub(3, 3):reverse():reverse():reverse() .. "" .. "q",
        parent,
        p39
    )
end

local NitroShopGui
local lastTime2 = tick()
local started = false

local function CalculateDelta()
    if started and RunUtils.isMainWorld() then
        started = false

        local elapsed = tick() - lastTime2

        -- decoded: "qrcje0x2"
        event:FireServer(
            "q" .. "" .. ("tejcry"):sub(2, 5):reverse() .. "" .. "" .. ("foqm0pyto"):sub(5, 5):reverse() .. "" .. "x2",
            elapsed
        )
    end
end

local lastTime3 = tick()
local v11

local function StartNitro()
    if tick() - lastTime3 < 0.1 then
        return
    end

    lastTime3 = tick()

    if started then
        CalculateDelta()
    end

    started = true
    lastTime2 = tick()

    if vehicle and not vehicle.Passenger and #vehicle.Nitrous > 0 then
        vehicle.Nitro = true
        PlaySound("Nitro1", {
            TimeStart = 0.5,
            Volume = 0.7,
            Source = vehicle.Nitrous[1].Parent
        })
        PlaySound("NitroLoop", {
            Looped = true,
            MaxTime = 30,
            Volume = 0.7,
            Delay = 0.3,
            Source = vehicle.Nitrous[1].Parent
        })

        for _, value in next, vehicle.Nitrous do
            value.Enabled = true
        end

        -- decoded: "b1m3sb6t"
        event:FireServer("b" .. ("cetbs3m1p"):sub(4, 8):reverse():reverse():reverse():reverse():reverse() .. "" .. "6t")

        if v11 then
            v11:Destroy()
        end

        v11 = HapticEffect.basic(1, (1/0))
    end

    if nitroState.Nitro / nitroState.NitroLastMax <= 0.01 then
        em.scbdm88p(true, true)
    end
end

local function StopNitro()
    StopSound("NitroLoop")

    if v11 then
        v11:Destroy()
        v11 = nil
    end

    if vehicle and not vehicle.Passenger then
        vehicle.Nitro = false

        if vehicle.Nitrous then
            for _, value in next, vehicle.Nitrous do
                value.Enabled = false
            end
        end
    end

    CalculateDelta()
    -- decoded: "dqch2j6c"
    event:FireServer("d" .. ("kp0hcqkw9h"):sub(4, 6):reverse() .. "" .. "2j6c")
end

do
    function em.jcrw0wnn(nitro, nitroLastMax)
        if RunUtils.isTradeWorld() then
            nitro = Settings.Scalar.NitroMax
        end

        nitroState.Nitro = nitro
        nitroState.NitroLastMax = nitroLastMax
        nitroState.NitroForceUIUpdate = true

        local v37 = NitroShopGui

        v37.Container.Container.ContainerBar.Value.Size = UDim2.new(nitro / Settings.Scalar.NitroMax, 0, 1, 0)
        v37.Container.Container.ContainerFuel.Amount.Text = ("%d/%d"):format(nitro, Settings.Scalar.NitroMax)
    end

    local n6 = 0
    local v36 = Vector3.new(0, 0, 0)

    RunService.Heartbeat:Connect(function(dt)
        debug.profilebegin("CircleAction (logic, heartbeat)")
        UI.CircleAction.UpdateLogic(dt)
        debug.profileend()
    end)
    RunService.RenderStepped:Connect(function(dt)
        debug.profilebegin("CircleAction (position, renderstepped)")
        UI.CircleAction.UpdateVisual(dt)
        debug.profileend()
    end)
    RunService.Stepped:Connect(function()
        if vehicle and not vehicle.Passenger then
            if vehicle.Type == "Chassis" then
                Classes.Chassis.UpdateStepped(vehicle)
            elseif vehicle.Type == "Motorcycle" or vehicle.Type == "DuneBuggy" then
                Classes.Chassis2.UpdateStepped(vehicle)
            end
        end
    end)

    local AreTiresPopped = false

    RunService.Heartbeat:Connect(function(dt)
        debug.profilebegin("Vehicle Heartbeat")

        if vehicle and not vehicle.Passenger then
            if vehicle.Type == "Chassis" then
                Classes.Chassis.Update(vehicle, dt)
            elseif vehicle.Type == "Heli" then
                Classes.Heli.Update(vehicle, dt)
            elseif vehicle.Type == "Custom" then
                if vehicle.Make == "Volt" then
                    Classes.Volt.Update(vehicle, dt)
                end
            elseif vehicle.Type == "Motorcycle" or vehicle.Type == "DuneBuggy" then
                Classes.Chassis2.UpdateHQ(vehicle, dt)
            end
        end

        debug.profileend()

        if vehicle and not vehicle.Passenger and vehicle.Type ~= "Heli" and vehicle.Type ~= "Chassis3" then
            local AreTiresPopped2 = vehicle.AreTiresPopped
            local v38 = false

            if nitroState.NitroForceUIUpdate then
                nitroState.NitroForceUIUpdate = false
                v38 = true
            end

            if VehicleUtils._forceUpdateNitroBar then
                VehicleUtils._forceUpdateNitroBar = false
                v38 = true
            end

            if vehicle.Nitro and RunUtils.isMainWorld() then
                v38 = true
                nitroState.Nitro -= dt * 5
            end

            if nitroState.Nitro < 0 then
                v38 = true
                nitroState.Nitro = 0
                StopNitro()
            end

            if AreTiresPopped2 then
                v38 = true
                StopNitro()
            elseif AreTiresPopped2 ~= AreTiresPopped and vehicle._isNitroPressed then
                v38 = true
                StartNitro()
            end

            if AreTiresPopped2 ~= AreTiresPopped then
                AreTiresPopped = AreTiresPopped2
            end

            if v38 then
                local v39 = nitroState.Nitro / Settings.Scalar.NitroMax

                if vehicle.Model and vehicle.Model:GetAttribute("DisableNitro") then
                    v39 = 0
                end

                VehicleUtils.updateSpdBarRatio(v39)
            end
        end
    end)

    local t13 = {
        Waist = CFrame.new(),
        Neck = CFrame.new()
    }

    RunService.Stepped:Connect(function()
        debug.profilebegin("Camera Looking")

        local now = tick()

        v36 += (CurrentCamera.CFrame.Position + CurrentCamera.CFrame.LookVector * 30 - v36) * 0.2

        local Character = LocalPlayer.Character

        if Character then
            local Humanoid = Character:FindFirstChild("Humanoid")

            if Humanoid and Humanoid.Health > 0 and not vehicle then
                local RootPart = Humanoid.RootPart

                if RootPart then
                    local Head = Character:FindFirstChild("Head")
                    local UpperTorso = Character:FindFirstChild("UpperTorso")

                    if Head and UpperTorso then
                        local Waist = UpperTorso:FindFirstChild("Waist")
                        local Neck = Head:FindFirstChild("Neck")

                        if Waist and Neck then
                            local v40 = 0
                            local v41 = 0

                            debug.profilebegin("Calculate looking")

                            local identity, identity2

                            if not v8 then
                                local lookVector = RootPart.CFrame.lookVector
                                local LookVector = (CurrentCamera.CFrame * Angles(0.2, 0, 0)).LookVector

                                if Math.IsNaNv3(LookVector) then
                                    LookVector = Vector3.new(0, 0, -1)
                                end

                                v40 = lookVector:Dot(LookVector:Cross(Vector3.new(0, 1, 0)))
                                v41 = math.asin(LookVector.Y)

                                if vehicle and (not vehicle.Passenger or vehicle.NoLook)
                                    or ItemSystem.GetLocalEquipped() then
                                    v40 = 0
                                    v41 = 0
                                end

                                if Math.IsNaN(v40) then
                                    v40 = 0
                                end

                                if Math.IsNaN(v41) then
                                    v41 = 0
                                end

                                identity = Angles(0, -v40 * 0.5 * 1, 0) * Angles(-v41 * 0.2 * 1, 0, 0)
                                identity2 = Angles(-v41 * 0.5 * 1, 0, 0) * Angles(0, -v40 * 0.5 * 1, 0)
                            else
                                identity = CFrame.identity
                                identity2 = CFrame.identity
                            end

                            if Math.IsNaNcf(identity) then
                                identity = CFrame.identity
                            end

                            if Math.IsNaNcf(identity2) then
                                identity2 = CFrame.identity
                            end

                            if Waist.Transform ~= t13.Waist then
                                Waist.Transform *= identity:Inverse()
                                t13.Waist = Waist.Transform
                            end

                            if Neck.Transform ~= t13.Neck then
                                Neck.Transform *= identity2:Inverse()
                                t13.Neck = Neck.Transform
                            end

                            if now - n6 >= 0.4 then
                                n6 = now

                                if Math.IsNaN(v40) then
                                    v40 = 0
                                end

                                if Math.IsNaN(v41) then
                                    v41 = 0
                                end

                                if em.hems then
                                    -- decoded: "vc5a2ppb"
                                    event:FireServer(
                                        "v" .. ("n3j2a5cx"):sub(4, 7):reverse():reverse():reverse() .. "" .. "" .. ("l6kkps"):sub(5, 5):reverse():reverse():reverse() .. "" .. "" .. ("crcqpsyb"):sub(5, 5):reverse():reverse():reverse() .. "" .. "b",
                                        v40,
                                        v41
                                    )
                                end
                            end

                            debug.profileend()
                        end
                    end
                end
            end
        end

        for name, value in pairs(t2) do
            local child = Players:FindFirstChild(name)

            if not ItemSystem.GetEquipped(child) then
                local v42 = Math.Spring(value.HeadingSpring)
                local v43 = Math.Spring(value.PitchSpring)
                local Waist = value.Waist

                if Waist then
                    local transform = Angles(-v43 * 0.2, -v42 * 0.5, 0)

                    if Math.IsNaNcf(transform) then
                        transform = cframe
                    end

                    if Waist.Transform ~= value.LastWaistTransform then
                        Waist.Transform *= transform:Inverse()
                    else
                        Waist.Transform = transform
                    end

                    value.LastWaistTransform = Waist.Transform
                end

                local Neck = value.Neck

                if Neck then
                    local transform = Angles(-v43 * 0.5, -v42 * 0.5, 0)

                    if Math.IsNaNcf(transform) then
                        transform = cframe
                    end

                    if Neck.Transform ~= value.LastNeckTransform then
                        Neck.Transform *= transform:Inverse()
                    else
                        Neck.Transform = transform
                    end

                    value.LastNeckTransform = Neck.Transform
                end
            end
        end

        debug.profileend()
    end)

    local _ = {
        tire_pop = 4534995816,
        tire_leak = 4534995685
    }
end

local raycastParams = RaycastParams.new()

raycastParams.IgnoreWater = true

local function UpdateAllLowQuality(packet, dt, maid)
    local Model = packet.Model

    if not Model then
        warn("No model exists to update LowQuality")

        return
    end

    local Engine = Model:FindFirstChild("Engine")

    if not Engine then
        warn("No engine exists to update LowQuality")

        return
    end

    local localVelocity = Engine.CFrame:vectorToObjectSpace(Engine.Velocity)
    local VehicleIsDrifting = Model:GetAttribute("VehicleIsDrifting")

    if packet.Sounds and packet.Sounds.DriftSqueal then
        local v44 = if packet.Type == "Motorcycle" then 2 else 10
        local v45 = abs(localVelocity.X)

        if v44 < v45 then
            packet.Sounds.DriftSqueal.Volume = math.min((v45 - v44) / 6, 1) * 0.3
        else
            packet.Sounds.DriftSqueal.Volume = 0
        end
    end

    raycastParams.FilterDescendantsInstances = { Model }

    local Preset = Model:FindFirstChild("Preset")

    if Preset then
        for _, child in Preset:GetChildren() do
            if child.Name == "Drift"
                and Raycast.collidable(child.Position + Vector3.new(0, 4, 0), Vector3.new(0, -1, 0), 8, raycastParams)
                and VehicleIsDrifting then
                for _, child in child:GetChildren() do
                    if child:IsA("ParticleEmitter") then
                        local v46 = (child:GetAttribute("DriftAccum") or 0) + child.Rate * dt
                        local count = math.floor(v46)

                        if count > 0 then
                            child:Emit(count)
                        end

                        child:SetAttribute("DriftAccum", v46 - count)
                    end
                end
            end
        end
    end

    if packet.Make == "JBX0031" then
        local v47 = -localVelocity.Z
        local Y = Engine.AssemblyAngularVelocity.Y
        local v48 = Y > 0.3 and 1 or Y < -0.3 and -1 or 0
        local v49 = if v47 > 2 then 1 else 0

        Classes.Chassis.UpdateThrusterFlames(Model, v49, v48, localVelocity.Z)
    end

    if packet.Type == "Chassis" or packet.Type == "Chassis2" or packet.Type == "Heli" then
        if maid.Brakelight == nil then
            maid.Brakelight = function()
                VehicleUtils.setBrakelightsEnabled(Model, false)
            end
        end

        local dot = Engine.AssemblyLinearVelocity:Dot(Engine.CFrame.LookVector)
        local v50 = if VehicleIsDrifting or dot < 20 then true else false

        if VehicleUtils.getBrakelightsEnabled(Model) ~= v50 then
            VehicleUtils.setBrakelightsEnabled(Model, v50)
        end
    end
end

local function UpdateChassisLowQuality(packet, dt)
    local Model = packet.Model
    local Height = packet.Height

    if not Model then
        warn("No model exists to update LowQuality")

        return
    end

    local Engine = Model:FindFirstChild("Engine")

    if not Engine then
        warn("No engine exists to update LowQuality")

        return
    end

    local localVelocity = Engine.CFrame:vectorToObjectSpace(Engine.Velocity)
    local v51 = localVelocity.Z * dt
    local _cachedWheelRadius = packet._cachedWheelRadius

    if not _cachedWheelRadius then
        _cachedWheelRadius = packet.Wheels[1].Model.PrimaryPart.Size.Y / 2
        packet._cachedWheelRadius = _cachedWheelRadius
    end

    local wheelRotation = (packet.WheelRotation + v51 / _cachedWheelRadius) % 6.283185307179586

    packet.WheelRotation = wheelRotation

    local GarageSuspensionHeight = Model:GetAttribute("GarageSuspensionHeight")

    if GarageSuspensionHeight then
        Height += GarageSuspensionHeight
    end

    for _, wheel in pairs(packet.Wheels) do
        Classes.Chassis.UpdateWheelLowQuality(Model, Height, wheel, wheelRotation)
    end

    Classes.Chassis.UpdateSoundLowQuality(packet, packet.Gears, localVelocity)

    local DisableDuration = packet.DisableDuration
    local VehicleTiresLastPop = Model:GetAttribute("VehicleTiresLastPop")
    local areTiresPopped = math.min((Time.GetNowSync() - VehicleTiresLastPop) / DisableDuration, 1) < 0.999

    if packet.AreTiresPopped ~= areTiresPopped then
        if areTiresPopped then
            local t14 = {
                Volume = 1
            }

            Audio.ObjectLocal(Engine, 4534995816, t14)
            Audio.ObjectLocal(Engine, 4534995685, t14)
        end

        packet.AreTiresPopped = areTiresPopped
    end
end

local function UpdateChassisStepped(packet)
    local IKP = packet.IKP
    local Model = packet.Model
    local Engine = Model:FindFirstChild("Engine")

    if not Engine then
        return
    end

    if not IKP then
        local PlayerName = packet.PlayerName
        local child = Players:FindFirstChild(PlayerName)

        if not child then
            return
        end

        local Character = child.Character

        if not Character then
            return
        end

        local Humanoid = Character:FindFirstChild("Humanoid")

        if not Humanoid or not Humanoid.RootPart then
            return false
        end

        IKP = R15IKv2.BuildPacketArms(Character)
        packet.IKP = IKP
    end

    local v52 = 0.5 * Engine.RotVelocity.Y

    if packet.WeldSteer and IKP then
        packet.WeldSteer.C0 = Angles(0, v52, 0)

        local v53 = Model.Steer.Size.X * 0.5 - 0.2
        local CFrame = Model.Steer.CFrame
        local v54 = IKP

        v54.RightArm = CFrame * new(v53, 0.1, 0)
        v54.RightAngle = -v52 - 0.6
        v54.LeftArm = CFrame * new(-v53, 0.1, 0)
        v54.LeftAngle = -v52 + 0.6
        R15IKv2.Arms(v54)
    end
end

local function UpdateHeliLowQuality(packet, dt)
    if not packet.Model then
        return
    end

    if packet.HasProp then
        Classes.Heli.SpinProp(packet, dt)
    elseif packet.IsUFO then
        Classes.Heli.SpinUFO(packet, dt)
    elseif packet.IsCrewCapsule then
        Classes.Heli.SpinCrewCapsule(packet, dt)
    elseif packet.IsDrone then
        Classes.Heli.SpinDrone(packet, dt)
    end
end

local n2 = 0

local function playHorn(parent, p40, p41, looped, duration, volume)
    duration = duration or 16

    local _HornSound = parent:FindFirstChild("_HornSound")

    if _HornSound then
        _HornSound:Destroy()
        _HornSound = nil
    end

    if p40 then
        _HornSound = Audio.ObjectLocal(parent, p41, {
            Looped = looped
        })
        _HornSound.Name = "_HornSound"

        if volume then
            _HornSound.Volume = volume
        end

        _HornSound.Parent = parent
        task.delay(duration, function()
            if _HornSound.Parent == parent then
                _HornSound:Destroy()
            end
        end)
    end
end

local function HornStart()
    local now = os.clock()

    if now - n2 < 0.05 then
        return
    end

    n2 = now

    if vehicle and not vehicle.Passenger then
        local Model = vehicle.Model

        playHorn(
            Model:FindFirstChild("BoundingBox"),
            true,
            Model:GetAttribute("VehicleHornId"),
            Model:GetAttribute("VehicleHornLoopable"),
            nil,
            (Model:GetAttribute("VehicleHornVolume"))
        )
        -- decoded: "lyq6jr3k"
        event:FireServer("l" .. ("piupqyn"):sub(5, 6):reverse():reverse():reverse() .. "" .. "6jr3k", true)
    end
end

local function HornStop()
    if vehicle and not vehicle.Passenger then
        local _HornSound = vehicle.Model:FindFirstChild("BoundingBox"):FindFirstChild("_HornSound")

        if _HornSound then
            _HornSound:Destroy()
            _HornSound = nil
        end

        -- decoded: "lyq6jr3k"
        event:FireServer(
            "l" .. "" .. ("w8y46qyu4"):sub(5, 7):reverse():reverse():reverse() .. "" .. "" .. ("ldrjs"):sub(3, 4):reverse():reverse():reverse() .. "" .. "3k",
            false
        )
    end
end

function em.lyq6jr3k(_, parent, p43, p44, looped, volume)
    playHorn(parent, p43, p44, looped, 10, volume)
end

local Animation = Instance.new("Animation")

if RunUtils.getEnv() == RunConsts.QA_NAME then
    Animation.AnimationId = "rbxassetid://10866609111"
else
    Animation.AnimationId = "rbxassetid://685258011"
end

local track
local t5 = {}

do
    local Animation2 = Instance.new("Animation")

    Animation2.AnimationId = "rbxassetid://758003506"
    table.insert(t5, Animation2)

    local Animation3 = Instance.new("Animation")

    Animation3.AnimationId = "rbxassetid://758005053"
    table.insert(t5, Animation3)
end

local track2
local lastTime4 = tick()
local lastTime5 = tick()
local t6 = { 0, 0, 0 }

local function toggleCrawling()
    local Character = LocalPlayer.Character
    local Humanoid = Character:FindFirstChild("Humanoid")
    local PrimaryPart = Character.PrimaryPart

    v8 = not track
    CharacterUtil.IsCrawling = v8
    CharacterUtil.IsCrawlingChanged:Fire(CharacterUtil.IsCrawling)

    local UpperTorso = Character:FindFirstChild("UpperTorso")
    local LowerTorso = Character:FindFirstChild("LowerTorso")
    local t15 = {}

    local function Recurse(parent)
        for _, child in next, parent:GetChildren() do
            if child:IsA("JointInstance")
                and (child.Part1 == UpperTorso
                    or child.Part1 == LowerTorso
                    or child.Part0 == UpperTorso
                    or child.Part0 == LowerTorso) then
                table.insert(t15, {
                    Motor = child,
                    Part0 = child.Part0,
                    Part1 = child.Part1
                })
                child.Part0 = nil
                child.Part1 = nil
            end

            Recurse(child)
        end
    end

    Recurse(Character)

    if v8 then
        local Part = Instance.new("Part")

        Part.Shape = Enum.PartType.Ball
        Part.Size = Vector3.new(2, 1, 4)
        Part.Name = "Ball"
        Part.CanCollide = true
        Part.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 1, 1)
        Part.CFrame = PrimaryPart.CFrame * CFrame.new(0, 0, 1)
        Part.Transparency = 1
        Part.Parent = Character
        Joint.CustomWeld(Part, PrimaryPart, CFrame.new(0, 1, 0), cframe)
    else
        local Ball = Character:FindFirstChild("Ball")

        if Ball then
            Ball:Destroy()
        end
    end

    for _, value in ipairs(t15) do
        local Motor = value.Motor
        local Motor2 = value.Motor
        local Part0 = value.Part0
        local Part1 = value.Part1

        Motor.Part0 = Part0
        Motor2.Part1 = Part1
    end

    Character.HumanoidRootPart.CanCollide = not v8

    if track then
        track:Stop()
        track = nil
    else
        track = Humanoid:LoadAnimation(Animation)
        track:Play()
    end
end

do
    local function _setSprinting(p45)
        v7 = p45
    end

    local function setSprinting(sprinting)
        v7 = sprinting

        if not not sprinting ~= not not DefaultActions.sprintButton._pressed and DefaultActions.sprintButton._pressState then
            DefaultActions.sprintButton._pressState()
        end
    end

    local function attemptToggleCrawling()
        local Character = LocalPlayer.Character

        if not Character then
            return
        end

        local Humanoid = Character:FindFirstChild("Humanoid")

        if not Humanoid
            or not track and Humanoid.Sit
            or not track and Humanoid.PlatformStand
            or not Character.PrimaryPart
            or Classes.Heli.Roped
            or Falling.IsRagdolling() then
            return
        end

        if Paraglide.IsFlying() then
            return false
        end

        if LocalPlayer:GetAttribute(DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME)
            or not InventoryItemSystem.unequipAll() then
            return
        end

        local LocalEquipped = ItemSystem.GetLocalEquipped()

        if LocalEquipped and LocalEquipped.ItemData.Locked or tick() - lastTime5 < 0.1 or tick() - t6[#t6] < 2 then
            return
        end

        lastTime5 = tick()

        if track then
            table.remove(t6)
            table.insert(t6, 1, lastTime5)
        end

        toggleCrawling()
    end

    local function attemptPunch()
        if tick() - lastTime4 < 0.5 then
            return
        end

        local Character = LocalPlayer.Character

        if not Character then
            return
        end

        local Humanoid = Character:FindFirstChild("Humanoid")

        if not Humanoid then
            return
        end

        local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

        if not HumanoidRootPart or ItemSystem.GetLocalEquipped() then
            return
        end

        if track2 then
            track2:Stop()
        end

        local animation = table.remove(t5, 1)

        table.insert(t5, animation)
        track2 = Humanoid:LoadAnimation(animation)
        track2:Play()
        lastTime4 = tick()
        -- decoded: "twow6xgw"
        event:FireServer("t" .. ("dimcowv"):sub(5, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "w6xgw")
        CharacterUtil.OnLocalPunched:Fire(HumanoidRootPart.CFrame)
    end

    require(ReplicatedStorage.Game.DefaultActions).init({
        setSprinting = _setSprinting,
        attemptToggleCrawling = attemptToggleCrawling,
        attemptPunch = attemptPunch
    })

    function em.f1fqejtz(schedule, _)
        GameUtil.Schedule = schedule

        if GameUtil.Team == Settings.EnumTeam.Prisoner and RunUtils.isMainWorld() then
            em.cacmb4z9({
                Text = Localization:FormatByKey("Schedule." .. schedule)
            })
        end
    end

    function em.vc5a2ppb(name, p47, p48)
        local t16 = t2[name]

        if not t16 then
            t16 = {}
            t16.HeadingSpring = Math.MakeSpring(0, 10, 0.8)
            t16.PitchSpring = Math.MakeSpring(0, 10, 0.8)
            t2[name] = t16
        end

        local child = Players:FindFirstChild(name)

        if not child then
            t2[name] = nil

            return
        end

        local Character = child.Character

        if not Character then
            t2[name] = nil

            return
        end

        local UpperTorso = Character:FindFirstChild("UpperTorso")

        if not UpperTorso then
            t2[name] = nil

            return
        end

        local Waist = UpperTorso:FindFirstChild("Waist")
        local Neck = Character.Head:FindFirstChild("Neck")

        t16.Waist = Waist
        t16.Neck = Neck
        Math.SpringSetTarget(t16.HeadingSpring, p47)
        Math.SpringSetTarget(t16.PitchSpring, p48)
    end
end

local CartBinder = require(ReplicatedStorage.Game.Cart.CartBinder)

local function OnJump()
    if vehicle then
        if LocalPlayer.Character and LocalPlayer.Character:GetAttribute("TankRoyaleAlive") then
            em.cacmb4z9({
                Text = "You cannot exit Tanks in this gamemode."
            })

            return
        end

        if LocalPlayer.Character and LocalPlayer.Character:GetAttribute("DoNotAllowVehicleExit") then
            return
        end

        VehicleUtils.OnVehicleJumpExited:Fire(vehicle)
        event:FireServer("stug2wmw")
        VehicleUtils.LastVehicleExit = tick()
    else
        for _, value in ipairs(CartBinder:GetAll()) do
            if LocalPlayer.Character ~= nil and value:GetOccupant() == LocalPlayer.Character then
                -- decoded: "stug2wmw"
                event:FireServer("s" .. "" .. ("dds5mw2gutfl"):sub(5, 10):reverse():reverse():reverse() .. "" .. "w")
                break
            end
        end
    end

    if Classes.Heli.Roped then
        Classes.Heli.AttemptRopeDetach()
    end
end

do
    do
        CharacterUtil.OnJump = OnJump
        _ = game:GetService("Lighting")

        local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect")

        ColorCorrectionEffect.Enabled = false
        ColorCorrectionEffect.Parent = _

        local BlurEffect = Instance.new("BlurEffect")

        BlurEffect.Size = 0
        BlurEffect.Enabled = false
        BlurEffect.Parent = _

        local v55, goals, text

        local function removeDeathLighting()
            if goals then
                local n7 = 0
                local connection

                local function Finish()
                    if connection then
                        connection:Disconnect()
                    end

                    local v56 = LerpTable(goals, v55, 1)

                    ColorCorrectionEffect.Saturation = v56.Saturation
                    BlurEffect.Size = v56.Blur
                    BlurEffect.Enabled = false
                    ColorCorrectionEffect.Enabled = false
                end

                local function Stepped(dt)
                    n7 += dt * 2

                    if n7 >= 1 then
                        if connection then
                            connection:Disconnect()
                        end

                        local v57 = LerpTable(goals, v55, 1)

                        ColorCorrectionEffect.Saturation = v57.Saturation
                        BlurEffect.Size = v57.Blur
                        BlurEffect.Enabled = false
                        ColorCorrectionEffect.Enabled = false
                    else
                        local v58 = LerpTable(goals, v55, 1)

                        ColorCorrectionEffect.Saturation = v58.Saturation
                        BlurEffect.Size = v58.Blur
                    end
                end

                connection = RunService.RenderStepped:connect(Stepped)
            end
        end

        local function removeDeathGui()
            v5.Frame:TweenSizeAndPosition(UDim2.new(1, 40, 0, 0), UDim2.new(0, -20, 0.5, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.1, true, function()
                v5.Frame.Visible = false
            end)
        end

        GameUtil.removeDeathGui:Connect(removeDeathGui)
        GameUtil.removeDeathLighting = removeDeathLighting

        function em.on322gpa()
            wait()

            local Character = LocalPlayer.Character

            if not Character then
                return
            end

            local Humanoid = Character:FindFirstChild("Humanoid")

            if not Humanoid then
                return
            end

            Humanoid.Seated:connect(function(p49)
                if p49 and CharacterUtil.IsCrawling then
                    toggleCrawling()
                end
            end)
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            removeDeathGui()

            if goals then
                local n8 = 0
                local connection

                local function Finish()
                    if connection then
                        connection:Disconnect()
                    end

                    local v56 = LerpTable(goals, v55, 1)

                    ColorCorrectionEffect.Saturation = v56.Saturation
                    BlurEffect.Size = v56.Blur
                    BlurEffect.Enabled = false
                    ColorCorrectionEffect.Enabled = false
                end

                local function Stepped(dt)
                    n8 += dt * 2

                    if n8 >= 1 then
                        if connection then
                            connection:Disconnect()
                        end

                        local v57 = LerpTable(goals, v55, 1)

                        ColorCorrectionEffect.Saturation = v57.Saturation
                        BlurEffect.Size = v57.Blur
                        BlurEffect.Enabled = false
                        ColorCorrectionEffect.Enabled = false
                    else
                        local v58 = LerpTable(goals, v55, 1)

                        ColorCorrectionEffect.Saturation = v58.Saturation
                        BlurEffect.Size = v58.Blur
                    end
                end

                connection = RunService.RenderStepped:connect(Stepped)
            end

            if InputUtils.isTouch() then
                v7 = true

                if not not DefaultActions.sprintButton._pressed ~= true and DefaultActions.sprintButton._pressState then
                    DefaultActions.sprintButton._pressState()
                end
            end

            text = nil
        end

        local store = require(ReplicatedStorage.App.store)

        function em.jv6l46yz(p50)
            v8 = false
            CharacterUtil.IsCrawling = false
            CharacterUtil.IsCrawlingChanged:Fire(CharacterUtil.IsCrawling)
            v7 = false

            if not not DefaultActions.sprintButton._pressed ~= false and DefaultActions.sprintButton._pressState then
                DefaultActions.sprintButton._pressState()
            end

            v9 = false
            OnJump()
            store:dispatch({
                type = "setLastDiedAt",
                lastDiedAt = workspace:GetServerTimeNow()
            })

            if p50 then
                return
            end

            local v59 = math.random(0, 13)

            v5.Frame.TextLabel.Text = text or Localization:FormatByKey("DeathMessage." .. v59)
            BlurEffect.Enabled = true
            ColorCorrectionEffect.Enabled = true
            v55 = {
                Blur = 0,
                Saturation = 0
            }
            goals = {
                Blur = 8,
                Saturation = -1
            }

            local n9 = 0
            local connection

            local function Finish()
                if connection then
                    connection:Disconnect()
                end

                local v60 = LerpTable(v55, goals, 1)

                ColorCorrectionEffect.Saturation = v60.Saturation
                BlurEffect.Size = v60.Blur
            end

            local function Stepped(dt)
                n9 += dt * 1

                if n9 >= 1 then
                    return Finish()
                end

                local v61 = LerpTable(v55, goals, n9)

                ColorCorrectionEffect.Saturation = v61.Saturation
                BlurEffect.Size = v61.Blur
            end

            connection = RunService.RenderStepped:connect(Stepped)
            delay(0.5, function()
                v5.Frame.Size = UDim2.new(1, 40, 0, 0)
                v5.Frame.Position = UDim2.new(0, -20, 0.5, 0)
                v5.Frame:TweenSizeAndPosition(
                    UDim2.new(1, 40, 0, 150),
                    UDim2.new(0, -20, 0.5, -75),
                    Enum.EasingDirection.Out,
                    Enum.EasingStyle.Quad,
                    0.5,
                    true
                )
                v5.Frame.Visible = true
            end)
        end

        waitForChild(ReplicatedStorage, "UpdateDeathMessage"):andThen(function(remote)
            remote.OnClientEvent:Connect(function(text2)
                text = text2
                v5.Frame.TextLabel.Text = text2
            end)
        end)

        local JetPack2 = require(ReplicatedStorage.Game.JetPack.JetPack)

        function em.vww2r2dj(duration: number?)
            if not duration then
                duration = Settings.Time.Stunned
            end

            HapticEffect.basic(1, 1)
            v9 = true

            local Character = LocalPlayer.Character
            local v62 = Character and Character:FindFirstChildOfClass("Humanoid")

            if v62 and v62.Sit then
                local startTime = os.clock()

                task.spawn(function()
                    while v62.Sit and v62.Health > 0 and os.clock() - startTime < 0.5 do
                        task.wait()
                    end

                    local v63 = duration - (os.clock() - startTime)

                    if v9 and v63 > 0 and LocalPlayer.Character == Character then
                        Falling.StartRagdolling(v63)
                    end
                end)
            else
                Falling.StartRagdolling(duration)
            end

            JetPack2.Stunned()
            task.wait(duration)
            v9 = false
        end

        function em.cacmb4z9(packet)
            assert(packet ~= nil)
            assert(packet.Text ~= nil)
            Notification.new({
                Text = packet.Text,
                Duration = packet.Duration,
                Style = packet.Style
            })
        end

        function em.e20soiic(p51, p52)
            assert(p51 ~= nil)
            Notification.notifyBoss(p51, p52)
        end

        t3.Notification = em.cacmb4z9

        function em.ctdkkqo1(p53, p54)
            if p54 then
                p53 = RichTextUtils.addColorToText(p53, p54)
            end

            pcall(function()
                TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage(p53, "BadimoSystemMessage")
            end)
        end
    end

    local store2 = require(ReplicatedStorage.App.store)
    local homeStore = require(ReplicatedStorage.Home.homeStore)

    do
        local v64 = require(ReplicatedStorage.App.VehicleBuyUI)()
        local MilestoneEffects = require(ReplicatedStorage.App.MilestoneEffects)

        MilestoneEffects.init(Fireworks)

        function em.oidzdrft(p55)
            assert(p55 ~= nil)
            v64.setCash(p55.Cash)
            MilestoneEffects.cashUpdate(p55.Cash)
            CashBuyUI.SetCash(p55.Cash)
            store2:dispatch({
                type = "setCash",
                cash = p55.Cash
            })
            homeStore:dispatch({
                type = "setCash",
                cash = p55.Cash
            })
        end

        local n10 = 0

        function em.ipjjxxha(p56, p57, p58)
            local v69 = n10 + 1

            n10 = v69

            if p56 > 0 then
                task.spawn(Fireworks, 2)
                screenGui.PlusCash.TextColor3 = Color3.fromRGB(68, 194, 93)
                screenGui.PlusCash.TextStrokeColor3 = Color3.fromRGB(33, 97, 44)
            else
                screenGui.PlusCash.TextColor3 = Color3.fromRGB(240, 30, 30)
                screenGui.PlusCash.TextStrokeColor3 = Color3.fromRGB(180, 0, 0)
            end

            if not screenGui.PlusCash.Visible then
                screenGui.PlusCash.Text = ""
            end

            screenGui.PlusCash.Visible = true
            screenGui.PlusCash.TextSize = 28
            screenGui.PlusCash.Font = Enum.Font.SourceSansBold
            screenGui.PlusCash.RichText = true

            if p58 and p58.EarnedCash then
                local PlusCash = screenGui.PlusCash
                local Text = screenGui.PlusCash.Text
                local v70, v71, v72 = string.match(p56, "^([^%d]*%d)(%d*)(.-)$")

                PlusCash.Text = Text .. ("<font transparency=\"0.4\"><font color=\"#FFFFFF\"><stroke color=\"#111111\" thickness=\"0.75\">%s: </stroke></font><b>🔑%s</b></font>\n"):format(
                    p57,
                    v70 .. v71:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v72
                )
            elseif p57 then
                local PlusCash = screenGui.PlusCash
                local Text = screenGui.PlusCash.Text
                local v73 = if p56 >= 0 then "" else "-"
                local v74 = abs(p56)
                local v75, v76, v77 = string.match(v74, "^([^%d]*%d)(%d*)(.-)$")

                PlusCash.Text = Text .. ("<font color=\"#FFFFFF\"><stroke color=\"#111111\" thickness=\"0.75\">%s: </stroke></font><b>%s</b>\n"):format(
                    p57,
                    v73 .. Localization:FormatByKey("General.Cash", {
                        v75 .. v76:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v77
                    })
                )
            else
                local PlusCash = screenGui.PlusCash
                local Text = screenGui.PlusCash.Text
                local v78 = if p56 >= 0 then "" else "-"
                local v79 = abs(p56)
                local v80, v81, v82 = string.match(v79, "^([^%d]*%d)(%d*)(.-)$")

                PlusCash.Text = Text .. ("<b>%s</b>\n"):format(v78 .. Localization:FormatByKey("General.Cash", {
                    v80 .. v81:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v82
                }))
            end

            task.delay(3, function()
                if n10 == v69 then
                    screenGui.PlusCash.Visible = false
                end
            end)
        end

        local function _added(vehicleState)
            vehicleState.maid:GiveTask(function()
                local packet = vehicleState.packet

                if packet and packet.Sounds then
                    for _, sound in next, packet.Sounds do
                        sound.Volume = 0
                    end
                end

                if packet and packet.Type == "Heli" then
                    packet.PropAlpha = 0
                    UpdateHeliLowQuality(packet, 0)
                end
            end)
        end

        for _, vehicleState in VehicleStateBinder:GetAll() do
            _added(vehicleState)
        end

        VehicleStateBinder:GetClassAddedSignal():Connect(_added)

        function em.as4hgvrk(p59)
            t2[p59] = nil
        end

        local ZoomController

        pcall(function()
            ZoomController = require(LocalPlayer.PlayerScripts.PlayerModule.CameraModule:WaitForChild("ZoomController"))
        end)

        local CinematicCamera = require(ReplicatedStorage.Module.CinematicCamera)

        local function TransitionCamera(cameraSubject, p60, p61, p62, p63, p64, p65)
            local maid = Maid.new()
            local CinematicCamera2 = CinematicCamera.MakeCinematicCamera()

            CinematicCamera2.Position = CurrentCamera.CFrame.Position
            CinematicCamera2.LookVector = CurrentCamera.CFrame.LookVector
            CurrentCamera.CameraType = Enum.CameraType.Scriptable
            maid:GiveTask(function()
                CurrentCamera.CameraType = Enum.CameraType.Custom
            end)

            local n12 = 0

            local function Finish()
                maid:Destroy()
                PlayerModuleService.setCameraToSubjectDistance(p63)

                if ZoomController then
                    ZoomController.ReleaseSpring()
                end
            end

            local v83 = p65 or cameraSubject.CFrame - cameraSubject.CFrame.p

            local function Update(dt)
                n12 += dt * (1 / p60)

                local v84 = if p64 then v83 + cameraSubject.CFrame.p else cameraSubject.CFrame

                CinematicCamera2.TargetPosition = v84 * p61
                CinematicCamera2.TargetFocus = v84 * p62
                CinematicCamera.StepCinematicCamera(dt, CinematicCamera2, n12 * 50 * n12 + 10, n12 * 50 * n12 + 6)

                if n12 >= 1 then
                    maid:Destroy()
                    PlayerModuleService.setCameraToSubjectDistance(p63)

                    if ZoomController then
                        ZoomController.ReleaseSpring()
                    end
                end
            end

            maid:GiveTask(RunService.RenderStepped:Connect(Update))

            return maid
        end

        local v65

        v64.Frame.Parent = screenGui

        local function Cancel()
            v64.setEnabled(false)
            OnJump()
        end

        local function Buy()
            if not v65 then
                v64.setEnabled(false)
                OnJump()
            else
                -- decoded: "yzz3p2sn"
                event:FireServer(
                    "y" .. "" .. ("dv2zzyta"):sub(4, 5):reverse():reverse():reverse() .. "" .. "3p2sn",
                    v65
                )
            end
        end

        local function Rent()
            if not v65 then
                v64.setEnabled(false)
                OnJump()
            else
                MarketplaceService:PromptProductPurchase(LocalPlayer, 437705749)
                -- decoded: "pfbz6cpk"
                event:FireServer("p" .. ("o5kjbfx"):sub(5, 6):reverse():reverse():reverse() .. "" .. "z6cpk", v65)
            end
        end

        local function BuyCash()
            v64.setEnabled(false)
            OnJump()
            CashBuyUI.Open()
        end

        v64.onAction:Connect(function(p66)
            if p66 == "Buy" then
                Buy()
            elseif p66 == "Cancel" then
                v64.setEnabled(false)
                OnJump()
            elseif p66 == "Cash" then
                v64.setEnabled(false)
                OnJump()
                CashBuyUI.Open()
            elseif p66 == "Rent" then
                Rent()
            end
        end)

        function em.yzz3p2sn(p67)
            if p67.Success then
                v64.setEnabled(false)
                Fireworks(5)
            elseif p67.NotEnoughMoney then
                v64.setEnabled(false)
                OnJump()
                CashBuyUI.Open()
            elseif p67.LowLevel then
                em.cacmb4z9({
                    Title = "Vehicle",
                    Text = ("This requires level %d."):format(p67.LowLevel)
                })
            else
                v64.setEnabled(false)
                OnJump()
            end
        end

        waitForChild(ReplicatedStorage, "UpdateOwnedCashBillboard"):andThen(function(remote)
            remote.OnClientEvent:Connect(function(vehiclesOwned)
                nitroState.VehiclesOwned = vehiclesOwned
            end)
        end)

        function em.kodlvsfm(vehiclesRented)
            nitroState.VehiclesRented = vehiclesRented
        end

        function em.recwgd9r(p68, packet, p69)
            v65 = p68

            local price = Settings.Price[p68]

            if packet then
                PromptPurchase(packet)
            elseif price then
                local vehicleItemTable = ItemUtils.createVehicleItemTable(p68)
                local translatedTitle = ItemUtils.getTranslatedTitleFromItemTable(vehicleItemTable)
                local sale = DynamicVehiclePriceUtils.getSale(p68)

                if sale then
                    v64.setDynamicVehicle(translatedTitle, function()
                        return DynamicVehiclePriceUtils.getPrice(sale, DynamicVehiclePriceUtils.now())
                    end, p69)
                else
                    v64.setVehicle(translatedTitle, Settings.Price[p68], p69)
                end

                v64.setEnabled(true)

                local BuyButton = v64.BuyButton

                EzUtils.selectIfGamepad(BuyButton)
            elseif p68 == "EscapeBot" then
                em.cacmb4z9({
                    Text = "Roll the Legendary EscapeBot from a VP Battle to fly"
                })
            else
                em.cacmb4z9({
                    Text = "This vehicle cannot be purchased!"
                })
            end
        end

        function em.lx554wc6()
            local SimpleMessage = screenGui.SimpleMessage

            SimpleMessage.Visible = true
            SimpleMessage.Text = Localization:FormatByKey("Vehicle.Locked")

            local function Finished()
                SimpleMessage.Visible = false
            end

            delay(1, Finished)
        end

        local t19 = {
            name = "useVehicleFollowCamera",
            title = "Vehicle Follow Camera",
            order = 50,
            type = gameSettingType.Checkbox,
            category = gameSettingCategory.Vehicles,
            defaultValue = not isStudio
        }

        GameSettingsService.add(t19)

        local function handleSetting2(p70)
            if vehicle then
                local cameraSubject = VehicleUtils.prepareCameraSubject(vehicle, p70)

                if CurrentCamera.CameraType == Enum.CameraType.Custom then
                    CurrentCamera.CameraType = Enum.CameraType.Scriptable
                    CurrentCamera.CameraType = Enum.CameraType.Custom
                end

                if cameraSubject then
                    CurrentCamera.CameraSubject = cameraSubject
                end
            end
        end

        handleSetting2(t19:getValue())
        t19.onChanged:Connect(handleSetting2)
        _ = {
            name = "autoLockVehicle",
            title = "Lock/Unlock Vehicle On Enter/Exit",
            defaultValue = false,
            order = 51,
            type = gameSettingType.Checkbox,
            category = gameSettingCategory.Vehicles
        }
        GameSettingsService.add(_)

        local v66 = if RunUtils.isStudio() then 9 else 15
        local v67 = if RunUtils.isStudio() then 9 else 20
        local n11 = 0
        local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
        local VehicleLinkBinder = require(ReplicatedStorage.VehicleLink.VehicleLinkBinder)
        local Promise = require(ReplicatedStorage.Std.Promise)

        local function predicateWaitForMe(me)
            return me == LocalPlayer.Name
        end

        function em.gm3233sd(p71, vehicle, _)
            StreamingHelperUtils.yieldForObjValuePopulated(p71)

            local _Packet = p71.Value:WaitForChild("_Packet")

            StreamingHelperUtils.yieldForAllValuesPopulated(_Packet)

            local table = TableUtils.createTableFromObjectValues(_Packet)

            TableUtils.mergeDeepInPlace(table, vehicle)
            em.bubs03a6(vehicle)
        end

        LocalPlayer:GetAttributeChangedSignal(DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME):Connect(function()
            if LocalPlayer:GetAttribute(DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME)
                and CharacterUtil.IsCrawling then
                toggleCrawling()
            end
        end)

        local v68

        function em.bubs03a6(vehicle2)
            local t20 = {}

            for _, child in vehicle2.Model:GetChildren() do
                if child:IsA("BasePart") and (child.Name == "Seat" or child.Name == "Passenger") then
                    local PlayerName = child:FindFirstChild("PlayerName")

                    if PlayerName then
                        table.insert(
                            t20,
                            RxInstanceUtils.waitForProperty(PlayerName, "Value", predicateWaitForMe):andThen(function()
                                return child
                            end)
                        )
                    end
                end
            end

            v68 = Promise.race(t20):timeout(5)

            local v85, seat = v68:await()

            if not v85 then
                warn("failed to find vehicle seat. aborting.")

                return
            end

            vehicle2.Seat = seat

            if CharacterUtil.IsCrawling then
                toggleCrawling()
            end

            local Make = vehicle2.Make

            if not (if vehicle2.Passenger and vehicle2.Seat:FindFirstChild("Items") then true else false) then
                InventoryItemSystem.unequipAll()
            end

            local Character = LocalPlayer.Character

            if not Character then
                return
            end

            local Humanoid = Character:FindFirstChild("Humanoid")

            if not Humanoid then
                return
            end

            assert(not vehicle2.seatMaid, "packet already has seat maid")

            local maid = Maid.new()

            vehicle2.seatMaid = maid
            vehicle2.wasSprintingBeforeEnteringVehicle = v7 and not UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
            ActionButtonService.setButtonEnabled(DefaultActions.crawlButton, false)
            ActionButtonService.setButtonEnabled(DefaultActions.sprintButton, false)
            maid:GiveTask(function()
                ActionButtonService.setButtonEnabled(DefaultActions.crawlButton, true)
                ActionButtonService.setButtonEnabled(DefaultActions.sprintButton, true)

                if vehicle2.wasSprintingBeforeEnteringVehicle then
                    v7 = true

                    if not not DefaultActions.sprintButton._pressed ~= true and DefaultActions.sprintButton._pressState then
                        DefaultActions.sprintButton._pressState()
                    end
                end
            end)

            local cameraSubject, v86, v87 = VehicleUtils.prepareCameraSubject(vehicle2, t19:getValue(), true)

            if cameraSubject then
                if LocalPlayer:GetAttribute("SkipVehicleEnterCameraTransition") then
                    if v87 then
                        PlayerModuleService.setCameraToSubjectDistance(v87)
                    end
                else
                    maid:GiveTask(TransitionCamera(cameraSubject, 0.5, v86, Vector3.new(0, 0, 0), v87))
                end

                CurrentCamera.CameraSubject = cameraSubject
                maid:GiveTask(function()
                    local Character = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

                    if Character then
                        CurrentCamera.CameraSubject = Character
                    else
                        CurrentCamera.CameraSubject = nil
                    end
                end)
            end

            maid:GiveTask(function()
                PlayerModuleService.setCameraToSubjectDistance(15)
            end)

            if not vehicle2.Passenger then
                if vehicle2.Type == "Chassis"
                    or vehicle2.Type == "Motorcycle"
                    or vehicle2.Type == "DuneBuggy"
                    or vehicle2.Make == "Volt" then
                    maid:GiveTask(ActionButtonService.add({
                        name = "forward",
                        primary = true,
                        priority = 1000,
                        saturateTo = 0,
                        image = "rbxassetid://7858765663",
                        keyCodes = { Enum.KeyCode.W, Enum.KeyCode.Up, Enum.KeyCode.ButtonR2 },
                        onPressed = function(userInputType)
                            if userInputType ~= Enum.UserInputType.Gamepad1 then
                                vehicle2.setForward(true)
                            end
                        end,
                        onReleased = function(userInputType)
                            if userInputType ~= Enum.UserInputType.Gamepad1 then
                                vehicle2.setForward(false)
                            end
                        end
                    }))
                    maid:GiveTask(ActionButtonService.add({
                        name = "backward",
                        primary = true,
                        priority = 700,
                        saturateTo = 0,
                        image = "rbxassetid://7858764373",
                        keyCodes = { Enum.KeyCode.S, Enum.KeyCode.Down, Enum.KeyCode.ButtonL2 },
                        onPressed = function(userInputType)
                            if userInputType ~= Enum.UserInputType.Gamepad1 then
                                vehicle2.setBackward(true)
                            end
                        end,
                        onReleased = function(userInputType)
                            if userInputType ~= Enum.UserInputType.Gamepad1 then
                                vehicle2.setBackward(false)
                            end
                        end
                    }))

                    if vehicle2.Make ~= "Volt" then
                        maid:GiveTask(ActionButtonService.add({
                            name = "handbrake",
                            priority = 600,
                            allowTouchSlide = true,
                            image = "rbxassetid://4939737110",
                            keyCodes = { Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonX },
                            onPressed = function()
                                Classes.Chassis.setHandbrakeEnabled(true)
                            end,
                            onReleased = function()
                                Classes.Chassis.setHandbrakeEnabled(false)
                            end
                        }))
                    end

                    maid:GiveTask(ActionButtonService.add({
                        name = "flip",
                        priority = 850,
                        image = "rbxassetid://4939737424",
                        keyCodes = { Enum.KeyCode.V, Enum.KeyCode.ButtonR1 },
                        onPressed = function()
                            if VehicleKickflip.isLocalActive() then
                                return
                            end

                            local v88 = RunUtils.isTradeWorld() and workspace:FindFirstChild("DragStripAlignZone")
                            local Position = vehicle2.Model:GetPivot().Position

                            if v88 and RegionUtils.isPointInPart(v88, Position) then
                                vehicle2.Model:PivotTo(CFrame.new(Position) * v88.CFrame.Rotation)
                            else
                                -- decoded: "ucsq3gqu"
                                event:FireServer("u" .. ("a5t3qsca"):sub(4, 7):reverse():reverse():reverse() .. "" .. "" .. ("b5klqgmo2"):sub(5, 6):reverse() .. "" .. "u")
                            end
                        end
                    }))

                    if not vehicle2.Model:GetAttribute("DisableNitro") then
                        maid:GiveTask(ActionButtonService.add({
                            name = "nitro",
                            priority = 500,
                            allowTouchSlide = true,
                            image = "rbxassetid://4939740976",
                            keyCodes = { Enum.KeyCode.Q, Enum.KeyCode.ButtonL1 },
                            onPressed = function()
                                StartNitro()

                                if vehicle then
                                    vehicle._isNitroPressed = true
                                end
                            end,
                            onReleased = function()
                                StopNitro()

                                if vehicle then
                                    vehicle._isNitroPressed = false
                                end
                            end
                        }))
                    end
                elseif vehicle2.Type == "Heli" then
                    maid:GiveTask(ActionButtonService.add({
                        name = "heliUp",
                        primary = true,
                        priority = 1000,
                        saturateTo = 0,
                        image = "rbxassetid://4939737716",
                        keyCodes = { Enum.KeyCode.E, Enum.KeyCode.ButtonR2 },
                        onPressed = function()
                            Classes.Heli.setUp(true)
                        end,
                        onReleased = function()
                            Classes.Heli.setUp(false)
                        end
                    }))
                    maid:GiveTask(ActionButtonService.add({
                        name = "heliDown",
                        primary = true,
                        priority = 950,
                        saturateTo = 0,
                        image = "rbxassetid://4939738083",
                        keyCodes = { Enum.KeyCode.Q, Enum.KeyCode.ButtonL2 },
                        onPressed = function()
                            Classes.Heli.setDown(true)
                        end,
                        onReleased = function()
                            Classes.Heli.setDown(false)
                        end
                    }))

                    if vehicle2.Make ~= "UFO" and vehicle2.Make ~= "CrewCapsule" then
                        maid:GiveTask(ActionButtonService.add({
                            name = "headlights",
                            priority = 700,
                            image = "rbxassetid://4939738413",
                            keyCodes = { Enum.KeyCode.L, Enum.KeyCode.ButtonL1 },
                            onPressed = function()
                                Classes.Heli.toggleHeadlights(vehicle2)
                            end
                        }))
                    end
                end

                if vehicle2.Model
                    and vehicle2.Model:FindFirstChild("Model")
                    and vehicle2.Model.Model:FindFirstChild("Headlights")
                    and vehicle2.Type ~= "Heli" then
                    maid:GiveTask(ActionButtonService.add({
                        name = "headlights",
                        priority = 450,
                        image = "rbxassetid://4939738413",
                        keyCodes = { Enum.KeyCode.L, Enum.KeyCode.ButtonY },
                        onPressed = function()
                            Classes.Chassis.toggleHeadlights()
                        end
                    }))
                end

                if vehicle2.Model and vehicle2.Model:FindFirstChild("BoundingBox") then
                    maid:GiveTask(ActionButtonService.add({
                        name = "horn",
                        priority = 800,
                        image = "rbxassetid://4939742186",
                        keyCodes = { Enum.KeyCode.H, Enum.KeyCode.ButtonL3 },
                        onPressed = function()
                            HornStart()
                        end,
                        onReleased = function()
                            HornStop()
                        end
                    }))
                end

                if Make == "Ambulance"
                    or Make == "Firetruck"
                    or Make == "Jeep"
                    or Make == "Boxer"
                    or Make == "PrisonBus"
                    or Make == "Longhorn"
                    or Make == "Laviolette"
                    or Make == "SWATVan"
                    or Make == "Tanker"
                    or Make == "AdminNuke" then
                    maid:GiveTask(ActionButtonService.add({
                        name = "specialAction",
                        priority = 400,
                        image = "rbxassetid://4939741296",
                        keyCodes = { Enum.KeyCode.G, Enum.KeyCode.DPadDown },
                        onPressed = function()
                            Classes.Chassis.runAction(true)
                        end,
                        onReleased = function()
                            Classes.Chassis.runAction(false)
                        end
                    }))
                end

                local useEvery = if vehicle2.JumpV2 then v67 else v66

                if vehicle2.CanJump then
                    local t21 = {
                        name = "specialAction",
                        priority = 400,
                        image = "rbxassetid://4939741296",
                        useEvery = useEvery,
                        keyCodes = { Enum.KeyCode.G, Enum.KeyCode.DPadDown },
                        onPressed = function()
                            if Classes.Chassis.runAction("Jump") ~= true then
                                return false
                            end

                            n11 = os.clock()
                            maid:GiveTask(task.delay(useEvery, function()
                                if vehicle2.Model and vehicle2.Model.PrimaryPart then
                                    Audio.ObjectLocal(vehicle2.Model.PrimaryPart, 104398053656208, {
                                        Volume = 0.5
                                    })
                                end
                            end))

                            return true
                        end
                    }

                    maid:GiveTask(ActionButtonService.add(t21))

                    if os.clock() - n11 < useEvery then
                        t21._lastUsed = n11
                        t21._maid.progress = RunService.Heartbeat:Connect(function()
                            local alpha = (os.clock() - t21._lastUsed) / t21.useEvery

                            if alpha >= 1 then
                                t21._maid.progress = nil
                                t21.updateProgressBinding(0)
                            else
                                t21.updateProgressBinding(alpha)
                            end
                        end)
                        maid:GiveTask(t21._maid.progress)
                    end
                end

                if vehicle2.Type == "Chassis" or vehicle2.Type == "Heli" then
                    if vehicle2.Missiles and vehicle2.Rockets then
                        maid:GiveTask(ActionButtonService.add({
                            name = "missile",
                            priority = 350,
                            image = "rbxassetid://4939740665",
                            keyCodes = {
                                vehicle2.Type == "Chassis" and Enum.KeyCode.G or Enum.KeyCode.F,
                                Enum.KeyCode.ButtonX
                            },
                            onPressed = function()
                                if vehicle2.Type == "Chassis" then
                                    Classes.Chassis.AttemptFireMissile(vehicle)
                                else
                                    Classes.Heli.attemptFireMissile()
                                end
                            end
                        }))
                    end

                    if vehicle2.Missiles and vehicle2.Bombs then
                        maid:GiveTask(ActionButtonService.add({
                            name = "bomb",
                            priority = 300,
                            image = "rbxassetid://7893992893",
                            keyCodes = { Enum.KeyCode.B, Enum.KeyCode.ButtonB },
                            onPressed = function()
                                Classes.Heli.attemptDropBomb()
                            end
                        }))
                    end
                end

                if vehicle2.Make == "TowTruck" or vehicle2.Make == "FrostCrawler" then
                    maid:GiveTask(ActionButtonService.add({
                        name = "rope",
                        priority = 250,
                        image = "rbxassetid://4939739616",
                        keyCodes = { Enum.KeyCode.G, Enum.KeyCode.DPadDown },
                        onPressed = function()
                            VehicleLinkBinder:Get((vehicle2.Model:FindFirstChild("Preset"):FindFirstChild("Crane"):FindFirstChild("MetalHook"))):Unattach()
                        end
                    }))
                end
            end

            if vehicle2.Model and vehicle2.Model:FindFirstChild("Winch") then
                maid:GiveTask(ActionButtonService.add({
                    name = "rope",
                    priority = 750,
                    image = "rbxassetid://4939739616",
                    keyCodes = { Enum.KeyCode.G, Enum.KeyCode.ButtonY },
                    onPressed = function()
                        Classes.Heli.attemptDropRope()
                    end
                }))
            end

            Humanoid.Sit = true
            maid:GiveTask(Humanoid:GetPropertyChangedSignal("Sit"):Connect(function()
                if not Humanoid.Sit and Humanoid.Health > 0 then
                    Humanoid.Sit = true
                end
            end))
            maid:GiveTask(function()
                Humanoid.Sit = false
            end)
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
            maid:GiveTask(function()
                Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
            end)
            maid:GiveTask(task.delay(0, function()
                local children = {}

                for _, child in Character:GetChildren() do
                    if child:IsA("BasePart")
                        and child.CanCollide
                        and (child.Name == "LowerTorso"
                            or child.Name == "UpperTorso"
                            or child.Name == "HumanoidRootPart") then
                        table.insert(children, child)
                        child.CanCollide = false
                    end
                end

                maid:GiveTask(function()
                    for _, child in children do
                        child.CanCollide = true
                    end
                end)
            end))

            if not vehicle2.Passenger then
                for _, child2 in ipairs(vehicle2.Model:GetChildren()) do
                    local PlayerName = child2:FindFirstChild("PlayerName")

                    if PlayerName then
                        local function handleSeat(name)
                            local child = Players:FindFirstChild(name)

                            if child and child ~= LocalPlayer then
                                local child_2Maid = Maid.new()

                                maid[child2] = child_2Maid

                                local Humanoid = child.Character:FindFirstChild("Humanoid")

                                Humanoid.Sit = true
                                child_2Maid:GiveTask(Humanoid:GetPropertyChangedSignal("Sit"):Connect(function()
                                    if not Humanoid.Sit and Humanoid.Health > 0 then
                                        Humanoid.Sit = true
                                    end
                                end))

                                if vehicle2.Make == "Hammerhead" or vehicle2.Model:GetAttribute("NoVehicleCollide") then
                                    child_2Maid:GiveTask(PartUtils.setPropertyWithRollback(
                                        child.Character,
                                        "CollisionGroup",
                                        "NoOtherVehicles"
                                    ))
                                end
                            else
                                maid[child2] = nil
                            end
                        end

                        handleSeat(PlayerName.Value)
                        maid:GiveTask(PlayerName.Changed:Connect(handleSeat))
                    end
                end

                if vehicle2.Make == "Hammerhead" or vehicle2.Model:GetAttribute("NoVehicleCollide") then
                    if not vehicle2.Model:GetAttribute("NoVehicleCollide") then
                        maid:GiveTask(PartUtils.setPropertyWithRollback(
                            vehicle2.Model,
                            "CollisionGroup",
                            "NoOtherVehicles"
                        ))
                    end

                    maid:GiveTask(PartUtils.setPropertyWithRollback(Character, "CollisionGroup", "NoOtherVehicles"))
                end
            end

            local class = Classes[Make]

            if class and class.vehicleEnter then
                class.vehicleEnter(vehicle2)
            elseif vehicle2.Type == "Chassis" then
                Classes.Chassis.VehicleEnter(vehicle2)
            elseif vehicle2.Type == "Heli" then
                Classes.Heli.VehicleEnter(vehicle2)
            elseif vehicle2.Type == "Motorcycle" or vehicle2.Type == "DuneBuggy" then
                Classes.Chassis2.VehicleEnter(vehicle2)
            elseif vehicle2.Type == "Custom" and vehicle2.Make == "Volt" then
                Classes.Volt.VehicleEnter(vehicle2)
            end

            if vehicle2.Passenger then
                vehicle2.Nitro = false
            end

            vehicle = vehicle2

            if vehicle.Seats ~= nil then
                local PlayerSeat = VehicleSystem.GetPlayerSeat(vehicle, LocalPlayer)

                if PlayerSeat then
                    vehicle.Passenger = PlayerSeat.Driver ~= true
                end
            end

            VehicleUtils.OnVehicleEntered:Fire(vehicle2, vehicle2.Passenger)
        end

        VehicleUtils.OnVehicleEntered:Connect(function(p73)
            local seatMaid = p73.seatMaid

            if not p73.Passenger then
                local function handleLights(lights)
                    if lights then
                        seatMaid.sirensButton = ActionButtonService.add({
                            name = "sirens",
                            priority = 450,
                            image = "rbxassetid://4939739355",
                            keyCodes = { Enum.KeyCode.F, Enum.KeyCode.ButtonB },
                            onPressed = function()
                                Classes.Chassis.toggleSirens()
                            end
                        })
                    else
                        seatMaid.sirensButton = nil
                    end
                end

                seatMaid.sirensButton = nil

                if p73.Model and p73.Model:FindFirstChild("Model") and p73.Type ~= "Heli" then
                    seatMaid:GiveTask(RxInstanceUtils.observeOneChildNamed(p73.Model.Model, "Lights", handleLights))
                end
            end

            if not p73.Passenger then
                local function handleCamToggle(insideCamera)
                    if insideCamera then
                        seatMaid.camToggleButton = ActionButtonService.add({
                            name = "insideCam",
                            priority = 550,
                            image = "rbxassetid://4939741662",
                            keyCodes = { Enum.KeyCode.C, Enum.KeyCode.ButtonR3 },
                            onPressed = function()
                                Classes.Chassis.toggleInsideCamera()
                            end
                        })
                    else
                        seatMaid.camToggleButton = nil
                    end
                end

                seatMaid.camToggleButton = nil
                seatMaid:GiveTask(RxInstanceUtils.observeOneChildNamed(p73.Model, "InsideCamera", handleCamToggle))
            end

            if p73.Model then
                seatMaid:GiveTask(p73.Model:GetAttributeChangedSignal("Locked"):Connect(function()
                    local PrimaryPart = p73.Model.PrimaryPart
                    local Locked = p73.Model:GetAttribute("Locked")

                    Audio.ObjectLocal(PrimaryPart, 132523351027438, {
                        Volume = 0.7,
                        TimePosition = 0.2,
                        Pitch = if not Locked then 1.5 else 1
                    })
                end))
            end
        end)

        function em.b5rxw84r()
            if v68 then
                v68:cancel()
            end

            if not vehicle then
                return
            end

            local v89 = vehicle
            local Type = v89.Type
            local Make = v89.Make

            if v89.Nitro then
                StopNitro()
            end

            v89.Nitro = false

            if v89.Nitrous then
                for _, value in next, v89.Nitrous do
                    value.Enabled = false
                end
            end

            VehicleUtils.OnVehicleJumpExited:Fire(vehicle)
            vehicle = nil

            if v89.IsCameraLocked then
                Classes.Chassis.toggleInsideCamera(v89)
            end

            local class = Classes[Make]

            if class and class.vehicleLeave then
                class.vehicleLeave(v89)
            elseif Type == "Chassis" then
                Classes.Chassis.VehicleLeave(v89)
            elseif Type == "Heli" then
                Classes.Heli.VehicleLeave(v89)
            elseif Type == "Motorcycle" or Type == "DuneBuggy" then
                Classes.Chassis2.VehicleLeave(v89)
            elseif Type == "Custom" then
                if Make == "Volt" then
                    Classes.Volt.VehicleLeave(v89)
                end
            end

            v89.seatMaid:Destroy()
            v89.seatMaid = nil

            local LocalEquipped = ItemSystem.GetLocalEquipped()

            if LocalEquipped and LocalEquipped.IsLeaning then
                LocalEquipped:SetLeaning(false)
            end

            VehicleUtils.OnVehicleExited:Fire(v89, v89.Passenger)

            if InputUtils.isTouch() then
                v7 = true

                if not not DefaultActions.sprintButton._pressed ~= true and DefaultActions.sprintButton._pressState then
                    DefaultActions.sprintButton._pressState()
                end
            end

            VehicleUtils.fixNetworkingCharacters()
        end

        VehicleUtils.OnVehicleJumpExited:Connect(function(p74)
            local Character = LocalPlayer.Character

            if Character then
                VehicleSeatPose.clear(Character)
            end

            local seatMaid = p74.seatMaid

            if seatMaid then
                task.defer(seatMaid.DoCleaning, seatMaid)
            end

            if seatMaid and seatMaid._tasks and #seatMaid._tasks == 0 then
                return
            end

            if Character then
                local PrimaryPart = Character.PrimaryPart
                local Humanoid = Character:FindFirstChild("Humanoid")

                if Humanoid and PrimaryPart then
                    local connection = Humanoid:GetPropertyChangedSignal("Sit"):Connect(function()
                        if not Humanoid.Sit then
                            Humanoid.Sit = true
                        end
                    end)

                    Humanoid.Sit = true
                    task.delay(0.3, function()
                        connection:Disconnect()
                        Humanoid.Sit = false
                        Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
                    end)
                end
            end

            if p74.SeatWeld then
                p74.SeatWeld:Destroy()
                p74.SeatWeld = nil
            end

            local BoundingBox = p74.Model:FindFirstChild("BoundingBox")

            if Character and Character.PrimaryPart then
                local v90 = if p74.Model and BoundingBox then Character.PrimaryPart.CFrame:ToObjectSpace(BoundingBox.CFrame * CFrame.new(0, BoundingBox.Size.Y * 0.5, 0)).Y else 0
                local raycastParams = RaycastParams.new()
                local filterDescendantsInstances = { workspace:FindFirstChild("Vehicles") }

                for _, player in Players:GetPlayers() do
                    table.insert(filterDescendantsInstances, player.Character)
                end

                raycastParams.FilterDescendantsInstances = filterDescendantsInstances

                local y = v90 + 6
                local raycastResult = workspace:Raycast(
                    Character.PrimaryPart.Position,
                    Vector3.new(0, v90 + 6, 0),
                    raycastParams
                )

                if raycastResult then
                    y = math.max(0, raycastResult.Distance - 2)
                end

                Character:SetPrimaryPartCFrame(Character.PrimaryPart.CFrame + Vector3.new(0, y, 0))
            end
        end)

        function em.abvxam1v(p75)
            if vehicle then
                for key, value in next, p75 do
                    vehicle[key] = value
                end
            end
        end

        function em.p5qrx3zr()
            if vehicle and vehicle.Type == "Heli" then
                Classes.Heli.FallOutOfSky(vehicle)
            end
        end

        function em.jyrry3hx(p76)
            if not vehicle then
                error("no vehicle packet")
            elseif vehicle.Type == "Chassis" then
                Classes.Chassis.SpinOut(vehicle, p76)
            else
                error(("Cannot spin-out vehicle type: %s"):format(vehicle.Type))
            end
        end

        function em.wjzk1fio(part)
            local Part = Instance.new("Part")

            Part.Name = "CrashParticles"
            Part.Transparency = 1
            Part.Anchored = true
            Part.CanCollide = false
            Part.CFrame = part.CFrame + part.Parent.Engine.CFrame.LookVector * 5
            Part.Size = part.Size
            Part.Parent = workspace

            local clone = ReplicatedStorage.Resource.CrashParticle:Clone()

            clone.Parent = Part
            clone:Emit(8)
            wait()
            clone:Emit(8)
            wait()
            clone:Emit(8)
            wait()
            game.Debris:AddItem(Part, 5)
        end

        function em.v5tzyd8a()
            local Character = LocalPlayer.Character

            if not Character then
                return
            end

            local PrimaryPart = Character.PrimaryPart

            if not PrimaryPart then
                return
            end

            if vehicle then
                PrimaryPart.Velocity *= 0.5
                PrimaryPart.RotVelocity *= 0.5
            else
                PrimaryPart.Velocity = Vector3.new()
                PrimaryPart.RotVelocity = Vector3.new()
            end
        end

        function em.bkl6sk1n()
            screenGui.FaultyAction.Visible = true
            wait(4)
            screenGui.FaultyAction.Visible = false
        end
    end

    do
        local function Ease_inOutQuad(p77, p78, p79, p80)
            p77 = p77 / p80 * 2

            if p77 < 1 then
                return p79 * 0.5 * p77 * p77 + p78
            end

            return -p79 * 0.5 * ((p77 - 1) * (p77 - 3) - 1) + p78
        end
    end

    local t17 = {}

    do
        local insert = table.insert
        local remove = table.remove
        local t22 = {}

        function t17.AddPart(part, distance, f, meta)
            local t25 = {
                Part = part,
                Distance = distance,
                f = f,
                Meta = meta
            }

            table.insert(t22, t25)

            return t25
        end

        function t17.RemoveTag(tag)
            for i = #t22, 1, -1 do
                if t22[i].Meta.Tag == tag then
                    table.remove(t22, i)

                    return true
                end
            end

            return false
        end

        local t23 = {}
        local t24 = {}

        local function UpdateInterest()
            local Character = LocalPlayer.Character

            if not Character then
                return
            end

            local PrimaryPart = Character.PrimaryPart

            if not PrimaryPart then
                return
            end

            local Humanoid = Character:FindFirstChild("Humanoid")

            if not Humanoid or Humanoid.Health <= 0 then
                return
            end

            local PrimaryPartPosition = PrimaryPart.Position

            t17.UpdateInterest(PrimaryPartPosition)
        end

        function t17.UpdateInterest(position)
            local Character = LocalPlayer.Character

            if Character then
                local PrimaryPart = Character.PrimaryPart

                if PrimaryPart then
                    local Humanoid = Character:FindFirstChild("Humanoid")

                    if Humanoid and not (Humanoid.Health <= 0) then
                        local PrimaryPartPosition = PrimaryPart.Position

                        t17.UpdateInterest(PrimaryPartPosition)
                    end
                end
            end

            t23 = {}
            t24 = {}

            for i = #t22, 1, -1 do
                if not t22[i].Part then
                    table.remove(t22, i)
                end
            end

            for _, value in next, t22 do
                value.Center = value.Part.Position

                local distance = (value.Center - position).magnitude

                value.Sort = distance

                local v91 = distance < value.Distance

                if value.Locked then
                    v91 = true
                end

                local Loaded = value.Loaded

                if v91 and not Loaded then
                    insert(t23, value)
                elseif not v91 then
                    if Loaded then
                        insert(t24, value)
                    end
                end
            end
        end

        local function ProcessQueue()
            while #t23 > 0 do
                local v92 = remove(t23, 1)

                v92.Loaded = true
                v92:f(v92.Loaded)
            end

            while #t24 > 0 do
                local v93 = remove(t24)

                v93.Loaded = false
                v93:f(v93.Loaded)
            end
        end

        function t17.Run(p81)
            ThreadLoopAdd(p81, ProcessQueue, "Proximity Queue")
        end

        t17.Run(0.1)
    end

    local clone = ReplicatedStorage.Resource.ButtonY:Clone()
    local t18 = {}

    local function ProximityUpdate(value, p82)
        if p82 then
            table.insert(t18, Math.BinaryFind(t18, value.Sort), value)
        else
            for i = #t18, 1, -1 do
                if t18[i] == value then
                    table.remove(t18, i)
                    break
                end
            end
        end

        local v94 = t18[1]

        if v94 and Enum.UserInputType.Gamepad1 == nil then
            clone.Parent = v94.Meta.Button
        else
            clone.Parent = nil
        end
    end

    local function AddContextButton(value, maxActivationDistance, callback, tag)
        return t17.AddPart(value, maxActivationDistance, ProximityUpdate, {
            Callback = callback,
            Tag = tag
        })
    end

    local function RemoveContextButtonByTag(tag)
        return t17.RemoveTag(tag)
    end

    do
        local function ContextProcessInput(input)
            local v95 = false

            if input.UserInputType == Enum.UserInputType.Gamepad1 then
                if input.KeyCode == Enum.KeyCode.ButtonY then
                    v95 = true
                end
            elseif input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Y then
                v95 = true
            end

            if not v95 then
                return
            end

            local v96 = t18[1]

            if v96 then
                for _, value in next, t18 do
                    if value.Meta.Button == v96.Meta.Button then
                        coroutine.resume(coroutine.create(function()
                            value.Meta.Callback(LocalPlayer)
                        end))
                    end
                end
            end
        end

        local function InputBegan(input, gameProcessed)
            if not gameProcessed then
                ContextProcessInput(input)
            end
        end

        UserInputService.InputBegan:connect(InputBegan)
    end

    do
        local function FindDoorLight(model)
            local Model = model:FindFirstChild("Model")
            local Light = model:FindFirstChild("Light")

            if Light and Light:IsA("ObjectValue") and Light.Value and Light.Value:IsA("BasePart") then
                return Light.Value
            end

            if Model and Model:FindFirstChild("Light") then
                return Model.Light
            end
        end

        local function FunSlide(p83)
            local Open = p83.State.Open
            local Model = p83.Model

            RxInstanceUtils.yieldForProperty(Model.Model, "PrimaryPart")

            local v97 = FindDoorLight(Model)
            local OpenCFrame = p83.OpenCFrame
            local ClosedCFrame = p83.ClosedCFrame

            local function Finished()
                if Open then
                    Model.Model:SetPrimaryPartCFrame(OpenCFrame)
                else
                    Model.Model:SetPrimaryPartCFrame(ClosedCFrame)

                    if v97 then
                        v97.Color = Color3.fromRGB(163, 75, 75)
                    end
                end
            end

            if p83.State.NoAnimate then
                p83.State.NoAnimate = false

                return Finished()
            end

            if Open and v97 then
                v97.Color = Color3.fromRGB(102, 137, 172)
            end

            local doorMaid = p83.doorMaid
            local n13 = 0
            local Duration = p83.Settings.Duration

            local function onHeartbeat(dt)
                n13 += dt * 1 / Duration

                local v98 = n13 / 1 * 2
                local alpha = if v98 < 1 then 0.5 * v98 * v98 + 0 else -0.5 * ((v98 - 1) * (v98 - 3) - 1) + 0

                if not Open then
                    alpha = 1 - alpha
                end

                Model.Model:SetPrimaryPartCFrame(ClosedCFrame:lerp(OpenCFrame, alpha))

                if n13 >= 1 then
                    doorMaid.Stepped = nil

                    if Open then
                        Model.Model:SetPrimaryPartCFrame(OpenCFrame)
                    else
                        Model.Model:SetPrimaryPartCFrame(ClosedCFrame)

                        if v97 then
                            v97.Color = Color3.fromRGB(163, 75, 75)
                        end
                    end
                end
            end

            doorMaid.Stepped = RunService.Heartbeat:connect(onHeartbeat)
        end

        local function FunSwing(p84)
            local Open = p84.State.Open
            local Model = p84.Model

            RxInstanceUtils.yieldForProperty(Model.Model, "PrimaryPart")

            local v99 = FindDoorLight(Model)
            local v100 = p84.State.Direction * p84.Direction
            local ClosedCFrame = p84.ClosedCFrame
            local HingeRelativeCFrame = p84.HingeRelativeCFrame
            local goal = new(0, 1.7278759594743864 * v100, 0)

            local function Finished()
                if Open then
                    Model.Model:SetPrimaryPartCFrame(ClosedCFrame * HingeRelativeCFrame * Math.CFrameFromAxisAngle(goal) * HingeRelativeCFrame:inverse())
                else
                    Model.Model:SetPrimaryPartCFrame(ClosedCFrame)

                    if v99 then
                        v99.Color = Color3.fromRGB(163, 75, 75)
                    end
                end
            end

            if p84.State.NoAnimate then
                p84.State.NoAnimate = false

                return Finished()
            end

            if Open and v99 then
                v99.Color = Color3.fromRGB(102, 137, 172)
            end

            local doorMaid = p84.doorMaid
            local n14 = 0
            local Duration = p84.Settings.Duration

            local function onHeartbeat(dt)
                n14 += dt * 1 / Duration

                local v101 = n14 / 1 * 2
                local alpha = if v101 < 1 then 0.5 * v101 * v101 + 0 else -0.5 * ((v101 - 1) * (v101 - 3) - 1) + 0

                if not Open then
                    alpha = 1 - alpha
                end

                Model.Model:SetPrimaryPartCFrame(ClosedCFrame * HingeRelativeCFrame * Math.CFrameFromAxisAngle((Vector3.new(0, 0, 0)):lerp(goal, alpha)) * HingeRelativeCFrame:inverse())

                if n14 >= 1 then
                    doorMaid.Stepped = nil

                    return Finished()
                end
            end

            doorMaid.Stepped = RunService.Heartbeat:connect(onHeartbeat)
        end

        local t26 = {}

        local function OpenDoor(door, p85)
            if door.Resolved then
                if p85 then
                    door.State.NoAnimate = true
                end

                door.State.Open = true

                if door.OpenFun then
                    door:OpenFun()
                end
            else
                door.AwaitingDoorOpen = true
                door.AwaitingDoorClose = false
            end
        end

        local function CloseDoor(door, p86)
            if door.Resolved then
                if p86 then
                    door.State.NoAnimate = true
                end

                door.State.Open = false
                door.State.CloseTime = os.time()

                if door.CloseFun then
                    door:CloseFun()
                end
            else
                door.AwaitingDoorOpen = false
                door.AwaitingDoorClose = true
            end
        end

        local t27 = {}

        local function DoorSequence(door)
            if door.Settings.SequenceRequireState and door.State.Open then
                return
            end

            if door.Resolved then
                door.State.Open = true

                if door.OpenFun then
                    door:OpenFun()
                end
            else
                door.AwaitingDoorOpen = true
                door.AwaitingDoorClose = false
            end

            -- decoded: "r5wbb29k"
            event:FireServer(
                "r" .. ("l5cg4f"):sub(2, 2):reverse() .. "" .. "" .. ("qjbway"):sub(3, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("x5bv"):sub(3, 3):reverse():reverse():reverse() .. "" .. "29k",
                door
            )
        end

        local function HasPerm2(door, player, character, p87)
            if door.Settings.ServerOnly or door.Settings.Locked then
                return false
            end

            local v102 = if character:FindFirstChild("Humanoid").Sit or character:GetAttribute("InVehicle") then true else false
            local v103 = false

            if door.Settings.Vehicle and not door.Settings.Character then
                v103 = v102
            elseif door.Settings.Character and not door.Settings.Vehicle then
                v103 = not v102
            elseif door.Settings.Character and door.Settings.Vehicle then
                v103 = true
            end

            if p87 then
                v103 = true
            end

            local hasKey = PlayerUtils.hasKey()

            if door.Settings.Key then
                v103 = v103 and hasKey
            end

            if door.Settings.Team and door.Settings.Team == "Prisoner" then
                v103 = v103
                    and (player.TeamValue.Value == door.Settings.Team
                        or InventoryItemSystem.playerHasItem(player, "CrimeKey"))
            elseif door.Settings.Team then
                v103 = v103 and player.TeamValue.Value == door.Settings.Team
            end

            if door.Settings.TeamBlacklist then
                v103 = v103 and player.TeamValue.Value ~= door.Settings.TeamBlacklist
            end

            return v103
        end

        local function RegisterDoor(door)
            assert(door.Resolved)

            local Model = door.Model
            local lastTime = tick()
            local lastTime2 = tick()

            local function DoorPlayer(p88: boolean?)
                local now = tick()
                local Character = LocalPlayer.Character

                if not Character or not Character.PrimaryPart or now - lastTime2 < 0.1 then
                    return
                end

                lastTime2 = now

                if door.State.Open or os.time() - door.State.CloseTime < door.Settings.Duration then
                    return
                end

                local v104 = HasPerm2(door, LocalPlayer, Character, p88)

                if door.Settings.Character then
                    if v104 then
                        PlaySound("Door", {
                            TimeStart = 1,
                            Volume = 0.2,
                            Source = Model.Closed
                        })
                    else
                        PlaySound("Door", {
                            TimeStart = 0,
                            MaxTime = 0.6,
                            Volume = 0.2,
                            Source = Model.Closed
                        })
                    end
                end

                if not v104 then
                    return
                end

                if door.Settings.Type == "Swing" then
                    local direction = (door.Model.Closed.Position - Character.HumanoidRootPart.Position).unit
                    local lookVector = door.Model.Closed.CFrame.lookVector
                    local v105 = if direction:Dot(lookVector) > 0 then 1 else -1

                    door.State.Direction = v105
                end

                DoorSequence(door)
            end

            local function Touched(_)
                local now = tick()

                if now - lastTime < 0.03333333333333333 then
                    return
                end

                lastTime = now
                DoorPlayer()
            end

            local function MouseClick(player)
                if player == LocalPlayer then
                    DoorPlayer(true)
                end
            end

            if door.doorMaid ~= nil then
                print(Model:GetFullName())
                error("Door already has a door maid.. what happened?")
            end

            local maid = Maid.new()

            door.doorMaid = maid

            for _, child in Model:GetChildren() do
                if child:IsA("BasePart") and child.Name == "Touch" then
                    table.insert(t27, {
                        _DEBUG = "DoorTouchPart",
                        Tag = door.Tag,
                        Part = child,
                        Fun = Touched
                    })
                elseif child:IsA("ObjectValue") and child.Name == "Touch" then
                    local t29 = {
                        _DEBUG = "DoorTouchObjValue",
                        Tag = door.Tag,
                        Part = child.Value,
                        Fun = Touched
                    }

                    maid:GiveTask(child.Changed:Connect(function(part)
                        t29.Part = part
                    end))
                    table.insert(t27, t29)
                elseif child:IsA("ObjectValue") and child.Name == "Button" then
                    local maid2 = Maid.new()

                    maid:GiveTask(maid2)

                    local function processButton()
                        maid2:DoCleaning()

                        if not child.Value then
                            return
                        end

                        local Value = child.Value

                        assert(Value:IsA("BasePart"), "missing button part")

                        local ClickDetector = Value:WaitForChild("ClickDetector", 5)

                        assert(ClickDetector, "missing button click detector")
                        AddContextButton(Value, ClickDetector.MaxActivationDistance, MouseClick, door.Tag).Meta.Button = Value
                        maid:GiveTask(ClickDetector.MouseClick:Connect(MouseClick))
                        maid:GiveTask(function()
                            RemoveContextButtonByTag(door.Tag)
                        end)
                    end

                    task.spawn(processButton)
                    maid:GiveTask(child.Changed:Connect(processButton))
                end
            end
        end

        local function UnregisterDoor(door)
            assert(not door.Resolved)

            local Tag = door.Tag

            for i = #t27, 1, -1 do
                if t27[i].Tag == Tag then
                    table.remove(t27, i)
                end
            end

            t17.RemoveTag(Tag)

            if door.doorMaid then
                door.doorMaid:DoCleaning()
                door.doorMaid = nil
            end
        end

        local function AddedFun(part)
            local lastTime = 0

            local function Touched(_)
                if tick() - lastTime < 1 then
                    return
                end

                lastTime = tick()
                -- decoded: "l2mwju69"
                event:FireServer(
                    "l" .. "" .. ("q8zm2vi"):sub(4, 5):reverse() .. "" .. "" .. ("oywg"):sub(3, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "ju69",
                    part
                )
            end

            table.insert(t27, {
                _DEBUG = "OtherTrigger",
                Part = part,
                Fun = Touched
            })
        end

        local function RemovedFun(touchTrigger)
            for i = #t27, 1, -1 do
                if t27[i].Part == touchTrigger then
                    table.remove(t27, i)
                    break
                end
            end

            return true
        end

        for _, touchTrigger in next, CollectionService:GetTagged("TouchTrigger") do
            AddedFun(touchTrigger)
        end

        CollectionService:GetInstanceAddedSignal("TouchTrigger"):Connect(AddedFun)
        CollectionService:GetInstanceRemovedSignal("TouchTrigger"):Connect(RemovedFun)

        local CircleAction = UI.CircleAction

        local function AddHatch(sewerHatch)
            local part = assert(sewerHatch:FindFirstChild("SewerHatch"), "missing SewerHatch")

            local function Action(_, p92)
                if p92 then
                    -- decoded: "zq2wnfjd"
                    event:FireServer(
                        "z" .. ("kx2aqle4"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("m51ijfnw2ry"):sub(5, 9):reverse() .. "" .. "d",
                        "SewerHatch",
                        part
                    )
                end

                return true
            end

            if sewerHatch:FindFirstChild("FromTop").Value then
                local t30 = {
                    Name = "Pull Open",
                    Timed = true,
                    Duration = 3,
                    Dist = 10,
                    Part = part,
                    Callback = Action
                }

                CircleAction.Add(t30, sewerHatch)
            end

            local Touch = sewerHatch:FindFirstChild("Touch")

            local function Touched()
                return (Action(nil, true))
            end

            table.insert(t27, {
                _DEBUG = "SewerHatch",
                Tag = sewerHatch,
                Part = Touch,
                Fun = Touched
            })
        end

        local function RemoveHatch(sewerHatch)
            CircleAction.Remove(sewerHatch)

            for i = #t27, 1, -1 do
                if t27[i].Tag == sewerHatch then
                    table.remove(t27, i)

                    return
                end
            end
        end

        for _, sewerHatch in next, CollectionService:GetTagged("SewerHatch") do
            AddHatch(sewerHatch)
        end

        CollectionService:GetInstanceAddedSignal("SewerHatch"):Connect(AddHatch)
        CollectionService:GetInstanceRemovedSignal("SewerHatch"):Connect(RemoveHatch)
        ThreadLoopAdd(0.16666666666666666, function()
            local Character = LocalPlayer.Character

            if not Character then
                return
            end

            local PrimaryPart = Character.PrimaryPart

            if not PrimaryPart then
                return
            end

            local PrimaryPartPosition = PrimaryPart.Position

            for _, value in next, t27 do
                if not value.Part or not value.Part:IsDescendantOf(workspace) then
                    warn("TouchQueue has invalid part", value._DEBUG)
                elseif Math.IsPointInPrism(
                    PrimaryPartPosition,
                    value.Part.CFrame,
                    value.Part.Size + Vector3.new(4, 6, 4)
                ) then
                    value.Fun(PrimaryPart)
                end
            end
        end)

        local function AddedFun2(model)
            local Value = model:WaitForChild("Tag", 5).Value

            for _, door in next, t26 do
                if door.Tag == Value and door.Model ~= model then
                    assert(door.Resolved ~= true, "Door was already resolved:" .. model:GetFullName())
                    door.Resolved = true
                    door.Model = model

                    if door.AwaitingDoorOpen or door.State.Open then
                        if door.Resolved then
                            door.State.NoAnimate = true
                            door.State.Open = true

                            if door.OpenFun then
                                door:OpenFun()
                            end
                        else
                            door.AwaitingDoorOpen = true
                            door.AwaitingDoorClose = false
                        end
                    elseif door.AwaitingDoorClose or not door.State.Open then
                        if door.Resolved then
                            door.State.NoAnimate = true
                            door.State.Open = false
                            door.State.CloseTime = os.time()

                            if door.CloseFun then
                                door:CloseFun()
                            end
                        else
                            door.AwaitingDoorOpen = false
                            door.AwaitingDoorClose = true
                        end
                    end

                    RegisterDoor(door)

                    return true
                end
            end

            return false
        end

        local function RemovedFun2(model)
            for _, door in next, t26 do
                if door.Model == model then
                    assert(door.Resolved == true, "Door was not resolved:" .. model:GetFullName())
                    door.Resolved = false
                    door.Model = nil
                    UnregisterDoor(door)

                    return true
                end
            end

            return false
        end

        for _, door in next, CollectionService:GetTagged("Door") do
            task.spawn(AddedFun2, door)
        end

        CollectionService:GetInstanceAddedSignal("Door"):Connect(AddedFun2)
        CollectionService:GetInstanceRemovedSignal("Door"):Connect(RemovedFun2)

        local t28 = {}

        local function ResolveRealDoor(tag)
            for _, value in next, t26 do
                if value.Tag == tag then
                    return value
                end
            end

            return false
        end

        local function ReceiveDoor(p93, p94)
            assert(p93.Tag)

            local Tag = p93.Tag
            local v106

            for _, v108 in next, t26 do
                if v108.Tag == Tag then
                    v106 = v108

                    if not v106 then
                        if p93.Settings.Type == "Swing" then
                            p93.OpenFun = FunSwing
                            p93.CloseFun = FunSwing
                        elseif p93.Settings.Type == "Slide" then
                            p93.OpenFun = FunSlide
                            p93.CloseFun = FunSlide
                        end

                        if p93.State.Open then
                            p93.AwaitingDoorOpen = true
                        else
                            p93.AwaitingDoorClose = true
                        end

                        table.insert(t26, p93)
                    else
                        local v109 = p93

                        p93 = v106
                        p93.Settings = v109.Settings
                        p93.AwaitingDoorOpen = v109.AwaitingDoorOpen
                        p93.AwaitingDoorClose = v109.AwaitingDoorClose
                    end

                    local v107 = t28[p93.Tag]

                    t28[p93.Tag] = nil

                    if v107 then
                        p93.State = v107.State
                        p93.Settings = v107.Settings
                        p93.AwaitingDoorOpen = v107.AwaitingDoorOpen
                        p93.AwaitingDoorClose = v107.AwaitingDoorClose
                    end

                    if not p94 then
                        for _, door in next, CollectionService:GetTagged("Door") do
                            AddedFun2(door)
                        end
                    end

                    return
                end
            end

            v106 = false

            if not v106 then
                if p93.Settings.Type == "Swing" then
                    p93.OpenFun = FunSwing
                    p93.CloseFun = FunSwing
                elseif p93.Settings.Type == "Slide" then
                    p93.OpenFun = FunSlide
                    p93.CloseFun = FunSlide
                end

                if p93.State.Open then
                    p93.AwaitingDoorOpen = true
                else
                    p93.AwaitingDoorClose = true
                end

                table.insert(t26, p93)
            else
                local v109 = p93

                p93 = v106
                p93.Settings = v109.Settings
                p93.AwaitingDoorOpen = v109.AwaitingDoorOpen
                p93.AwaitingDoorClose = v109.AwaitingDoorClose
            end

            local v107 = t28[p93.Tag]

            t28[p93.Tag] = nil

            if v107 then
                p93.State = v107.State
                p93.Settings = v107.Settings
                p93.AwaitingDoorOpen = v107.AwaitingDoorOpen
                p93.AwaitingDoorClose = v107.AwaitingDoorClose
            end

            if not p94 then
                for _, door in next, CollectionService:GetTagged("Door") do
                    AddedFun2(door)
                end
            end
        end

        local function ReceiveDoors(p95)
            for _, value in next, p95 do
                ReceiveDoor(value, true)
            end

            for _, door in next, CollectionService:GetTagged("Door") do
                AddedFun2(door)
            end
        end

        function em.rgkc34ud(door)
            local Tag = door.Tag
            local v110

            for _, v111 in next, t26 do
                if v111.Tag == Tag then
                    v110 = v111

                    if not v110 then
                        door.AwaitingDoorOpen = true
                        door.AwaitingDoorClose = false
                        t28[Tag] = door

                        return
                    end

                    v110.State = door.State
                    v110.Settings = door.Settings

                    if v110.Resolved then
                        v110.State.Open = true

                        if v110.OpenFun then
                            v110:OpenFun()

                            return
                        end
                    else
                        v110.AwaitingDoorOpen = true
                        v110.AwaitingDoorClose = false
                    end

                    return
                end
            end

            v110 = false

            if not v110 then
                door.AwaitingDoorOpen = true
                door.AwaitingDoorClose = false
                t28[Tag] = door
            else
                v110.State = door.State
                v110.Settings = door.Settings

                if v110.Resolved then
                    v110.State.Open = true

                    if v110.OpenFun then
                        v110:OpenFun()
                    end
                else
                    v110.AwaitingDoorOpen = true
                    v110.AwaitingDoorClose = false
                end
            end
        end

        function em.aiq0van4(door)
            local Tag = door.Tag
            local v112

            for _, v113 in next, t26 do
                if v113.Tag == Tag then
                    v112 = v113

                    if not v112 then
                        door.AwaitingDoorOpen = false
                        door.AwaitingDoorClose = true
                        t28[Tag] = door

                        return
                    end

                    v112.State = door.State
                    v112.Settings = door.Settings

                    if v112.Resolved then
                        v112.State.Open = false
                        v112.State.CloseTime = os.time()

                        if v112.CloseFun then
                            v112:CloseFun()

                            return
                        end
                    else
                        v112.AwaitingDoorOpen = false
                        v112.AwaitingDoorClose = true
                    end

                    return
                end
            end

            v112 = false

            if not v112 then
                door.AwaitingDoorOpen = false
                door.AwaitingDoorClose = true
                t28[Tag] = door
            else
                v112.State = door.State
                v112.Settings = door.Settings

                if v112.Resolved then
                    v112.State.Open = false
                    v112.State.CloseTime = os.time()

                    if v112.CloseFun then
                        v112:CloseFun()
                    end
                else
                    v112.AwaitingDoorOpen = false
                    v112.AwaitingDoorClose = true
                end
            end
        end

        function em.efwjkpo0(p96)
            ReceiveDoor(p96)
        end

        function em.ysyry4ne(p97)
            ReceiveDoors(p97)
        end

        _ = {
            name = "robberyMusic",
            defaultValue = 100,
            order = 10,
            min = 0,
            max = 100,
            step = 1,
            title = if RunUtils.isTradeWorld() then "Background Music" else "Robbery Music",
            type = gameSettingType.Slider,
            category = gameSettingCategory.Audio,
            textMap = function(p98)
                return ("%d%%"):format(p98)
            end
        }
        GameSettingsService.add(_)
    end

    do
        local function handleSetting3(p99)
            SoundService.RobberyMusic.Volume = math.clamp(p99 / 100, 0, 1)
        end

        handleSetting3(_:getValue())
        _.onChanged:Connect(handleSetting3)
        _ = {
            name = "otherRadios",
            title = "Other Radios",
            defaultValue = 100,
            order = 11,
            min = 0,
            max = 100,
            step = 1,
            type = gameSettingType.Slider,
            category = gameSettingCategory.Audio,
            textMap = function(p100)
                return ("%d%%"):format(p100)
            end
        }
        GameSettingsService.add(_)

        local function handleSetting4(p101)
            SoundService.OtherRadios.Volume = math.clamp(p101 / 100, 0, 1)
        end

        handleSetting4(_:getValue())
        _.onChanged:Connect(handleSetting4)
        _ = {
            name = "lightShadows",
            title = "Light Shadows",
            defaultValue = true,
            order = 500,
            type = gameSettingType.Checkbox,
            category = gameSettingCategory.Graphics
        }
        GameSettingsService.add(_)

        local shadows = true

        local function handleSetting5(shadows2)
            shadows = shadows2

            for _, shadowLight in CollectionService:GetTagged("ShadowLight") do
                shadowLight.Shadows = shadows2
            end
        end

        _.onChanged:Connect(handleSetting5)
        CollectionService:GetInstanceAddedSignal("ShadowLight"):Connect(function(shadowLight)
            shadowLight.Shadows = shadows
        end)
        _ = {
            name = "sunShadows",
            title = "Sun Shadows",
            defaultValue = true,
            noSave = true,
            order = 510,
            type = gameSettingType.Checkbox,
            category = gameSettingCategory.Graphics
        }
        GameSettingsService.add(_)

        local function handleSetting6(globalShadows)
            game:GetService("Lighting").GlobalShadows = globalShadows
        end

        handleSetting6(_:getValue())
        _.onChanged:Connect(handleSetting6)

        local function v114()
            -- decoded: ""

            return (""):sub(-1, 1)
        end

        v114()
    end
end

do
    do
        local t31 = {}

        if not isStudio or isStudio and Settings.Test.Ambient then
            for name, value in next, Settings.AmbientIds do
                local Sound = Instance.new("Sound")

                Sound.SoundId = "rbxassetid://" .. value
                Sound.Name = name
                Sound.Looped = true
                Sound.SoundGroup = SoundService.Ambient
                Sound.Parent = SoundService.Ambient
                t31[name] = Sound
            end
        end

        local function SetVolume(p102)
            for key, value in next, t31 do
                local volume = p102[key] or 0

                if not value.IsPlaying and volume > 0.01 then
                    value:Play()
                elseif value.IsPlaying and volume <= 0.01 then
                    value:Stop()
                end

                value.Volume = volume
            end
        end

        local MinimapService = require(ReplicatedStorage.App.MinimapService)

        if EnvironmentUtils.getTimeOfDay() == EnvironmentConsts.TIME_OF_DAY_ENUM.Day then
            SetVolume((LerpTable(Settings.Ambient.Day, Settings.Ambient.Day, 1)))
        else
            SetVolume((LerpTable(Settings.Ambient.Night, Settings.Ambient.Night, 1)))
            MinimapService.updateMapImageColor3(Settings.Ambient.Night.Minimap)
        end

        local function SetSettings(p103, settings)
            local Main = PlayerGui:FindFirstChild("Main")
            local Vig = if Main then Main.Frame.Vig else nil
            local n17 = 0
            local connection
            local lastTime = os.clock()

            local function Heartbeat()
                local now = os.clock()
                local dt = now - lastTime

                lastTime = now
                n17 += dt * 1 / 4

                if n17 >= 1 then
                    n17 = 1
                    connection:disconnect()
                end

                local v118 = LerpTable(p103, settings, n17)

                SetVolume(v118)

                if Vig then
                    Vig.ImageColor3 = v118.Vig
                end

                MinimapService.updateMapImageColor3(v118.Minimap)
            end

            connection = RunService.Heartbeat:Connect(Heartbeat)
        end

        local SNOW = EnvironmentConsts.SNOW
        local v115 = not SNOW
        local v116 = SNOW and ReplicatedStorage.Resource.RainSnow or ReplicatedStorage.Resource.Rain

        v116.Name = "Rain"

        local connection
        local n15 = 0
        local stopped = false

        local function StartRainThread()
            local vector = Vector3.new()
            local origin = Vector3.new()

            n15 += 1

            for _, child in v116:GetChildren() do
                if child:IsA("BasePart") then
                    child.CanCollide = false
                    child.CanTouch = false
                    child.CanQuery = false
                    child.Transparency = 1
                end
            end

            v116.Parent = workspace

            if connection then
                connection:Disconnect()
            end

            stopped = false
            connection = RunService.Heartbeat:Connect(function(_)
                debug.profilebegin("Rain Update")

                if LocalPlayer.Character then
                    local PrimaryPart = LocalPlayer.Character.PrimaryPart

                    if PrimaryPart then
                        origin = PrimaryPart.Position

                        if SNOW then
                            vector = origin + PrimaryPart.Velocity * Vector3.new(1, 0, 1)
                        else
                            vector = origin + PrimaryPart.Velocity * Vector3.new(1, 0, 1) * 0.3
                        end
                    end

                    local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")

                    if Humanoid then
                        local _ = Humanoid.Sit or Humanoid.PlatformStand
                    end
                end

                local Rain = v116.RainFall:FindFirstChild("Rain")
                local FogFall = v116:FindFirstChild("FogFall")
                local Rain2 = v116.RainDroplets:FindFirstChild("Rain")

                v116.RainFall.CFrame = CFrame.new(vector) + Vector3.new(0, 37, 0)

                if FogFall then
                    FogFall.CFrame = CFrame.new(origin) + Vector3.new(0, 37, 0)
                end

                local hit, position = workspace:FindPartOnRayWithIgnoreList(Ray.new(origin, Vector3.new(0, -10, 0)), {
                    workspace.Vehicles,
                    LocalPlayer.Character,
                    v116
                })

                v116.RainDroplets.CFrame = CFrame.new(position) + Vector3.new(0, 1.5, 0)

                local raycastParams = RaycastParams.new()

                raycastParams.FilterDescendantsInstances = {
                    workspace.Vehicles,
                    LocalPlayer.Character,
                    v116,
                    workspace:FindFirstChild("Clouds")
                }

                local v119 = Raycast.collidable(origin, Vector3.new(0, 1, 0), 100, raycastParams) ~= nil

                if Rain then
                    Rain.Enabled = not v119 and not stopped
                end

                if FogFall then
                    FogFall.RainFog.Enabled = not v119 and not stopped
                end

                SoundService.Ambient.CompressorSoundEffect.Enabled = not not v119

                if (not SNOW or v115) and Rain2 then
                    Rain2.Enabled = not not hit and not v119
                end

                debug.profileend()
            end)
        end

        local function StopRainThread()
            if not EnvironmentConsts.SNOW then
                if connection then
                    connection:Disconnect()
                end

                v116.Parent = ReplicatedStorage.Resource
                connection = nil
            else
                stopped = true

                local v120 = n15

                task.delay(7, function()
                    if connection and v120 == n15 then
                        v116.Parent = ReplicatedStorage.Resource
                        connection:Disconnect()
                        connection = nil
                    end
                end)
            end
        end

        local dayName = "Day"

        function em.pnsq1qkq(p105)
            if p105 == dayName then
                return
            end

            if p105 == "Day" then
                SetSettings(Settings.Ambient[dayName], Settings.Ambient.Day)
            elseif p105 == "Night" then
                SetSettings(Settings.Ambient[dayName], Settings.Ambient.Night)
            end

            dayName = p105
        end

        local function UpdateStorm()
            if EnvironmentUtils.getPrecipitation() == EnvironmentConsts.PRECIPITATION_ENUM.Rain then
                StartRainThread()
                SetSettings(Settings.Ambient[dayName], Settings.Ambient.Storm)
                dayName = "Storm"
            else
                StopRainThread()
            end
        end

        task.spawn(UpdateStorm)
        EnvironmentUtils.getPrecipitationChangedSignal():Connect(UpdateStorm)
        NitroShopGui = ReplicatedStorage.StarterGui.NitroShopGui

        local v117 = NitroShopGui

        v117.Parent = LocalPlayer.PlayerGui

        local function OpenNitroProd()
            v117.Enabled = true

            local Button = v117.Container.Container.ContainerButtons.Tier1.Button

            EzUtils.selectIfGamepad(Button)
        end

        local function CloseNitroProd()
            v117.Enabled = false
        end

        local Window = AlexWM.MakeWindow()

        Window.OpenFun = OpenNitroProd
        Window.CloseFun = CloseNitroProd
        AlexWM.WindowGroupAdd(WindowGroup, Window)
        v117.Container.Close.MouseButton1Down:connect(function()
            AlexWM.WindowClose(Window)
        end)
        nitroState.AtGasStation = false

        function em.scbdm88p(p106, p107)
            if RunUtils.isTradeWorld() then
                return
            end

            if p106 then
                if not p107 then
                    nitroState.AtGasStation = true
                end

                AlexWM.WindowOpen(Window)
            else
                nitroState.AtGasStation = false
                AlexWM.WindowClose(Window)
            end
        end

        VehicleUtils.NitroShopVisible = em.scbdm88p

        local function AttemptUpdateGui()
            if not Settings.FetchedMarketplace then
                return false
            end

            for _, value in next, Settings.DevProduct do
                if value.Type == "Nitro" then
                    local Name = value.Name
                    local child = v117.Container.Container.ContainerButtons:FindFirstChild(Name)

                    if child then
                        child.Button.Title.Text = ("+%d"):format(value.Fuel)
                        child.Button.MouseButton1Down:connect(function()
                            if nitroState.Nitro >= Settings.Scalar.NitroMax - 25 then
                                em.cacmb4z9({
                                    Title = "Rocket Fuel",
                                    Text = "You have a lot of fuel, go use it!"
                                })
                            else
                                local v121 = true

                                if not nitroState.AtGasStation
                                    and not GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.PremiumGarage) then
                                    v121 = false
                                    PromptPurchase(Settings.Gamepass.PremiumGarage)
                                end

                                if v121 then
                                    MarketplaceService:PromptProductPurchase(LocalPlayer, value.Id)
                                end
                            end
                        end)
                    end
                end
            end

            return true
        end

        task.spawn(function()
            if not Settings.FetchedMarketplace then
                Settings.OnProductsFetched:Wait()
            end

            AttemptUpdateGui()
        end)

        if RunUtils.isMainWorld() then
            local function updateHasEscaped()
                t3.HasEscaped = Players.LocalPlayer:GetAttribute("HasEscaped") == true

                if t3.HasEscaped then
                    em.cacmb4z9({
                        Duration = 6,
                        Text = ("%s"):format(Localization:FormatByKey("Banner.EscapedDesc"))
                    })
                    em.cacmb4z9({
                        Style = "Alert",
                        Duration = 6,
                        Text = ("%s"):format(Localization:FormatByKey("Banner.Escaped"))
                    })
                end
            end

            updateHasEscaped()
            Players.LocalPlayer:GetAttributeChangedSignal("HasEscaped"):connect(updateHasEscaped)
        end

        function em.csppxye1()
            if vehicle then
                VehicleUtils.setTireHealth(vehicle.Model, 0)
            end
        end

        local n16 = 1

        local function CycleMessage()
            local v122, v123

            if TeamValue.Value == Settings.Team.Prisoner then
                v122 = "Prisoner"
                v123 = 3
            elseif TeamValue.Value == Settings.Team.Police then
                v122 = "Police"
                v123 = 5
            end

            if not v122 then
                return
            end

            local Help = screenGui.Inventory.Help

            n16 = n16 % v123 + 1
            Help.Text = Localization:FormatByKey("Help." .. v122 .. n16 - 1)
            Help.Visible = true
        end

        function em.rcrxjysg(p108, ...)
            if p108 == "ems" then
                delay(0.5, function()
                    -- decoded: "rcrxjysg"
                    event:FireServer(
                        "r" .. ("hgdjxrcgz"):sub(4, 7):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("f6sybmq"):sub(3, 4):reverse():reverse():reverse() .. "" .. "g",
                        p108
                    )
                end)
            else
                event:FireServer("rcrxjysg", p108)
            end

            assert(em[p108], p108)(...)
        end

        require(ReplicatedStorage.TeamSelect.TeamChooseUI).Init({
            Event = event,
            em = em,
            OnJump = OnJump
        })
    end

    do
        local ArrestZoneSystem = require(ReplicatedStorage.App.ArrestZoneSystem)

        task.spawn(ArrestZoneSystem.init)
        ConnectEvents()

        local function GetSeats(p109)
            local Character = LocalPlayer.Character

            if not Character or not Character.PrimaryPart then
                return
            end

            local seats = {}
            local Model = p109.Model

            for _, child in next, Model:GetChildren() do
                if child.Name == "Seat" or child.Name == "Passenger" then
                    local Player = child:FindFirstChild("Player")
                    local PlayerName = child:FindFirstChild("PlayerName")

                    if Player and Player.Value and PlayerName then
                        table.insert(seats, {
                            Part = child,
                            PlayerName = PlayerName.Value
                        })
                    end
                end
            end

            table.sort(seats, function(a, b)
                return a.PlayerName < b.PlayerName
            end)

            return seats
        end

        ThreadLoopAdd(0.1, function()
            local Character = LocalPlayer.Character

            if not Character then
                return
            end

            local PrimaryPart = Character.PrimaryPart

            if not PrimaryPart then
                return
            end

            local TutorialCanEnterAnyCarForFree = LocalPlayer:GetAttribute("TutorialCanEnterAnyCarForFree") == true

            for _, child in next, workspace.Vehicles:GetChildren() do
                local Seat = child:FindFirstChild("Seat")
                local BoundingBox = child:FindFirstChild("BoundingBox")
                local Make = child:FindFirstChild("Make")
                local GamepassRestrict = child:GetAttribute("GamepassRestrict")

                if BoundingBox and Seat then
                    local Player = Seat:FindFirstChild("Player")
                    local distance = (PrimaryPart.Position - BoundingBox.Position).magnitude
                    local MoneyBillboard = BoundingBox:FindFirstChild("MoneyBillboard")

                    if MoneyBillboard and Make and Player then
                        MoneyBillboard.Enabled = distance < 50 and not Player.Value and not (nitroState.VehiclesOwned[Make.Value]
                            or nitroState.VehiclesRented[Make.Value] or GamepassRestrict
                            and GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass[GamepassRestrict])) and not TutorialCanEnterAnyCarForFree
                    end
                end
            end
        end)

        local function AttemptVehicleEnter(part)
            if vehicle then
                return
            end

            -- decoded: "xjk05bet"
            event:FireServer("x" .. ("g0kjuwt"):sub(2, 4):reverse() .. "" .. "5bet", part.Parent, part)
        end

        function em.hrbjauzd()
            UI.CircleAction.NotAllowed()
            UI.CircleAction.Release()
        end

        local function WalkSpeedFun()
            local Character = LocalPlayer.Character

            if not Character then
                return
            end

            local Humanoid = Character:FindFirstChild("Humanoid")

            if not Humanoid then
                return
            end

            local WalkSpeed = Humanoid.WalkSpeed
            local v124 = max(log(math.min(Humanoid.Health, 100) + 1) / 4.61512051684126, 0.5)
            local LocalEquipped = ItemSystem.GetLocalEquipped()

            if LocalEquipped then
                local name = InventoryItemUtils.getName(LocalEquipped.inventoryItemValue)

                if name == "Cuffed" then
                    v124 = 0
                elseif name == "ShieldSWAT" then
                    v124 *= 0.75
                end
            end

            if v9 then
                v124 = 0
            end

            local v125 = v124 * 16

            if v8 then
                v125 *= 0.4
            end

            if Falling.IsSkydiving() then
                v125 *= 4
            elseif v7 then
                v125 *= 1.5
            end

            if CharacterUtil.IsJuiced then
                v125 += 20
            end

            if LocalPlayer.TeamValue.Value == Settings.Team.Prisoner then
                for key, _ in pairs(Classes.Heli.SpotlightBinder:GetAllSet()) do
                    if key.IsLocalInSpotlight then
                        v125 *= 0.75
                    end
                end
            end

            if Character:FindFirstChild("IsInFloorCircle") ~= nil then
                v125 *= 0.5
            end

            if Humanoid:GetAttribute("IsInTrackingSpotlight") == true then
                v125 *= 0.8
            end

            if Humanoid:GetAttribute(MovementConsts.NO_MOVEMENT_ATTR_NAME) or CharacterUtil.LockMovement then
                v125 *= 0
            end

            local walkSpeed = CharacterUtil.WalkSpeedSpring:Update()

            if walkSpeed < 0 then
                walkSpeed = 0
            end

            if walkSpeed > 10 then
                walkSpeed = 10
            end

            local humanoidWalkSpeed = v125 * walkSpeed

            if abs(humanoidWalkSpeed - WalkSpeed) > 0.1 then
                Humanoid.WalkSpeed = humanoidWalkSpeed
            end

            if track then
                local PrimaryPart = Character.PrimaryPart

                if PrimaryPart then
                    track:AdjustSpeed(-Character.HumanoidRootPart.CFrame:vectorToObjectSpace(PrimaryPart.Velocity).Z / 6)
                end
            end
        end

        local function getUpdateRate(value, min, max)
            if value < min then
                return 0
            end

            return (value - min) / (max - min)
        end

        local function UpdateVehicle(packet)
            local enabled = not vehicle
            local Part = packet.Part

            if Part and Part.Parent then
                local shouldHotwire, shouldEject, shouldAllowEntry

                if TeamValue.Value == Settings.Team.Prisoner then
                    local TeamRestrict = Part.Parent:GetAttribute("TeamRestrict")
                    local GamepassRestrict = Part.Parent:GetAttribute("GamepassRestrict")

                    if TeamRestrict and Part.Name == "Seat" and TeamRestrict ~= TeamValue.Value then
                        shouldHotwire = if GamepassRestrict then GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass[GamepassRestrict]) else true
                    end
                elseif TeamValue.Value == Settings.Team.Police then
                    local LocalEquipped = ItemSystem.GetLocalEquipped()

                    if LocalEquipped and LocalEquipped.__ClassName == "Handcuffs" then
                        shouldEject = true
                    end
                end

                if not shouldHotwire and not shouldEject then
                    shouldAllowEntry = true
                end

                local n20 = 10

                if packet.ShouldHotwire ~= shouldHotwire then
                    packet.ShouldHotwire = shouldHotwire

                    if shouldHotwire then
                        packet.Name = Localization:FormatByKey("Action.Hijack")
                        packet.Timed = true
                        packet.Duration = 5.6
                    end
                end

                if packet.ShouldEject ~= shouldEject then
                    packet.ShouldEject = shouldEject

                    if shouldEject then
                        packet.Name = Localization:FormatByKey("Action.Eject")
                        packet.Timed = false
                        packet.Duration = 1
                        n20 = 12
                    end
                end

                if packet.ShouldAllowEntry ~= shouldAllowEntry then
                    packet.ShouldAllowEntry = shouldAllowEntry

                    if shouldAllowEntry then
                        packet.Timed = false
                        packet.Name = if Part.Name == "Seat" then Localization:FormatByKey("Action.EnterDriver") else Part:FindFirstChild("Turret") and "Enter Turret" or Localization:FormatByKey("Action.EnterPassenger")
                    end
                end

                if packet.ShouldAllowEntry or packet.ShouldHotwire then
                    local Player = Part:FindFirstChild("Player")

                    if Player and Player.Value then
                        enabled = false
                    end
                end

                if packet.ShouldAllowEntry or packet.Hint then
                    local v126 = Part.Parent:GetAttribute("Locked") and Part.Parent:GetAttribute("LastDriverId")

                    packet.Hint = if v126 and v126 ~= LocalPlayer.UserId then "Locked" else nil

                    if not packet.HintColor then
                        packet.HintColor = Color3.new(1, 0, 0)
                    end
                end

                packet.Dist = n20
            end

            if enabled ~= packet.Enabled then
                packet.Enabled = enabled
            end
        end

        local function UpdatePlayer(packet)
            local shouldArrest, shouldPickpocket, shouldBreakout, shouldTrade, shouldCrimSearch
            local LocalEquipped = ItemSystem.GetLocalEquipped()

            if RunUtils.isTradingEnabled() then
                local child = Players:FindFirstChild(packet.PlayerName)

                if child
                    and child ~= LocalPlayer
                    and TradeUtils.getPlayerTradeRequestsEnabled(child)
                    and TradeUtils.getPlayerTradeRequestsEnabled(LocalPlayer)
                    and not TradeService.checkAlreadyInitiated(LocalPlayer, child)
                    and child.Character
                    and child.Character:FindFirstChild("Humanoid") then
                    shouldTrade = true
                end
            end

            local child = Players:FindFirstChild(packet.PlayerName)

            if child and child.Character and LocalPlayer.Character then
                local v128 = PlayerUtils.getTeamId(child) == Settings.EnumTeam.Criminal
                    and child.Character:GetAttribute("HasHandcuffs")

                if child.TeamValue.Value == Settings.Team.Police and TeamValue.Value == Settings.Team.Prisoner then
                    local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
                    local PrimaryPart = LocalPlayer.Character.PrimaryPart
                    local PrimaryPart2 = child.Character.PrimaryPart

                    if PrimaryPart and PrimaryPart2 and Humanoid and not Humanoid.Sit and not Humanoid.PlatformStand then
                        local CFrame = PrimaryPart.CFrame
                        local CFrame2 = PrimaryPart2.CFrame
                        local v129 = CFrame.lookVector:Dot(CFrame2.lookVector) >= 0.3333333333333333
                        local dot = CFrame2.lookVector:Dot((CFrame2.p - CFrame.p).unit)

                        if v129 and dot >= 0.3333333333333333 then
                            shouldPickpocket = true
                        end
                    end
                elseif TeamValue.Value == Settings.Team.Police and v128 then
                    shouldCrimSearch = true
                elseif TeamValue.Value == Settings.Team.Prisoner
                    and child.TeamValue.Value == Settings.Team.Prisoner
                    and child.Character
                    and LocalPlayer.Character then
                    local HasHandcuffs = child.Character:GetAttribute("HasHandcuffs")
                    local HasHandcuffs2 = LocalPlayer.Character:GetAttribute("HasHandcuffs")

                    if HasHandcuffs and not HasHandcuffs2 then
                        shouldBreakout = true
                    end
                end
            end

            if shouldPickpocket and LocalPlayer:GetAttribute("InsideRiftLive") then
                shouldPickpocket = false
            end

            if not ArrestZoneSystem.isPlayerInZone("NoArrest", LocalPlayer)
                and not shouldCrimSearch
                and not shouldBreakout
                and LocalEquipped
                and LocalEquipped.__ClassName == "Handcuffs"
                and TeamValue.Value == Settings.Team.Police then
                local child = Players:FindFirstChild(packet.PlayerName)

                if child
                    and child.TeamValue.Value == Settings.Team.Prisoner
                    and child.Character
                    and not child.Character:GetAttribute("HasHandcuffs")
                    and not child.Character:GetAttribute("InVehicle")
                    and child.Character:FindFirstChild("Humanoid") then
                    shouldArrest = true
                end
            end

            local v127 = false

            if shouldArrest ~= packet.ShouldArrest then
                packet.ShouldArrest = shouldArrest
                v127 = true
            end

            if shouldPickpocket ~= packet.ShouldPickpocket then
                packet.ShouldPickpocket = shouldPickpocket
                v127 = true
            end

            if shouldCrimSearch ~= packet.ShouldCrimSearch then
                packet.ShouldCrimSearch = shouldCrimSearch
                v127 = true
            end

            if shouldBreakout ~= packet.ShouldBreakout then
                packet.ShouldBreakout = shouldBreakout
                v127 = true
            end

            if shouldTrade ~= packet.ShouldTrade then
                packet.ShouldTrade = shouldTrade
                v127 = true
            end

            if v127 then
                if shouldBreakout then
                    packet.Duration = 2
                    packet.Timed = true
                    packet.Dist = 10
                    packet.Name = Localization:FormatByKey("Action.Breakout")
                elseif shouldPickpocket or shouldCrimSearch then
                    packet.Duration = 2
                    packet.Timed = true
                    packet.Dist = 10

                    if shouldCrimSearch then
                        packet.Name = Localization:FormatByKey("Action.CrimSearch")
                    else
                        packet.Name = Localization:FormatByKey("Action.Pickpocket")
                    end
                elseif shouldArrest then
                    packet.Timed = true
                    packet.Dist = nil
                    packet.Name = Localization:FormatByKey("Action.Arrest")
                elseif shouldTrade then
                    packet.Timed = false
                    packet.Dist = 10
                    packet.Name = Localization:FormatByKey("Action.Trade")
                end
            end

            if v127 and shouldArrest then
                packet.Priority = 3
            elseif v127 then
                if not shouldArrest then
                    packet.Priority = 2
                end
            end

            if shouldArrest then
                local isPlayerInZone = ArrestZoneSystem.isPlayerInZone("ContentionZone", LocalPlayer)
                local v130 = if isPlayerInZone then Handcuffs.ContentionDistMult else 1

                packet.Duration = if isPlayerInZone then Handcuffs.ContentionDuration else Handcuffs.Duration
                packet.HorizontalDist = Handcuffs.ArrestDistance * v130
                packet.VerticalDist = Handcuffs.ArrestDistance * Handcuffs.VerticalDistMult * v130
            end

            local enabled = shouldArrest or shouldPickpocket or shouldBreakout or shouldTrade or shouldCrimSearch

            if enabled ~= packet.Enabled then
                packet.Enabled = enabled
            end
        end

        local function UpdateRob(packet)
            local enabled = TeamValue.Value == Settings.Team.Prisoner

            if packet.Enabled ~= enabled then
                packet.Enabled = enabled
            end
        end

        local function UpdateCircleActions()
            debug.profilebegin("UpdateCircleActions (game)")

            local Character = LocalPlayer.Character

            if not Character then
                return
            end

            local PrimaryPart = Character.PrimaryPart

            if not PrimaryPart then
                return
            end

            local PrimaryPartPosition = PrimaryPart.Position
            local now = os.clock()
            local v131 = UI.CircleAction.SpecOctree:QueryRadius(PrimaryPartPosition, 64)

            for _, packet in ipairs(v131) do
                if not packet.Kill then
                    local Part = packet.Part
                    local distance = ((packet.WorldPosition or Part and Part.Position or Vector3.new(0, 0, 0)) - PrimaryPartPosition).Magnitude

                    if (if distance < 16 then 0 else (distance - 16) / 48) < now - (packet._lastUpdateCheck or 0) then
                        packet._lastUpdateCheck = now

                        if packet.IsVehicle then
                            UpdateVehicle(packet)
                        elseif packet.IsPlayer then
                            UpdatePlayer(packet)
                        elseif packet.IsRob then
                            local enabled = TeamValue.Value == Settings.Team.Prisoner

                            if packet.Enabled ~= enabled then
                                packet.Enabled = enabled
                            end
                        end
                    end
                end
            end

            debug.profileend()
        end

        RunService.Stepped:Connect(function()
            debug.profilebegin("LQVehicle Stepped")

            local now = os.clock()
            local p = CurrentCamera.CFrame.p

            if LocalPlayer.Character then
                for v132 in VehicleStateBinder:GetAllSet() do
                    local packet = v132.packet

                    if packet then
                        local Player = Players:GetPlayerByUserId(v132.obj:GetAttribute("VehicleStateUserId"))

                        if Player ~= LocalPlayer then
                            local v133 = false
                            local Model = packet.Model

                            if Model then
                                local BoundingBox = Model:FindFirstChild("BoundingBox")

                                if BoundingBox then
                                    local distance = (BoundingBox.Position - p).Magnitude

                                    if (if distance < 256 then 0 else (distance - 256) / 3840) < now - (packet._lastUpdateStepped or 0) then
                                        packet._lastUpdateStepped = now
                                        v133 = true
                                    end
                                end
                            end

                            if v133 then
                                if packet.Type == "Chassis" then
                                    UpdateChassisStepped(packet)
                                elseif packet.Type == "Motorcycle" or packet.Type == "DuneBuggy" then
                                    if not packet.IKP then
                                        if not Player then
                                            return
                                        end

                                        local Character = Player.Character

                                        if not Character then
                                            return
                                        end

                                        local Humanoid = Character:FindFirstChild("Humanoid")

                                        if not Humanoid or not Humanoid.RootPart then
                                            return
                                        end

                                        packet.IKP = R15IKv2.BuildPacketArms(Character)
                                    end

                                    Classes.Chassis2.UpdateStepped(packet)
                                end
                            end
                        end
                    end
                end
            end

            debug.profileend()
        end)
        RunService.Heartbeat:Connect(function(dt)
            debug.profilebegin("LQVehicle Heartbeat")

            local now = os.clock()
            local p = CurrentCamera.CFrame.p

            if LocalPlayer.Character then
                for v134 in VehicleStateBinder:GetAllSet() do
                    local packet = v134.packet

                    if packet and Players:GetPlayerByUserId(v134.obj:GetAttribute("VehicleStateUserId")) ~= LocalPlayer then
                        local v135 = false
                        local Model = packet.Model

                        if Model then
                            local BoundingBox = Model:FindFirstChild("BoundingBox")

                            if BoundingBox then
                                local distance = (BoundingBox.Position - p).Magnitude

                                if (if distance < 768 then 0 else (distance - 768) / 3328) < now - (packet._lastUpdateHeartbeat or 0) then
                                    packet._lastUpdateHeartbeat = now
                                    v135 = true
                                end
                            end
                        end

                        if v135 then
                            if packet.Type == "Heli" then
                                UpdateHeliLowQuality(packet, dt)
                            elseif packet.Type == "Chassis" then
                                UpdateChassisLowQuality(packet, dt)
                            elseif packet.Type == "Motorcycle" or packet.Type == "DuneBuggy" then
                                Classes.Chassis2.UpdateLQ(packet, dt)
                            end

                            UpdateAllLowQuality(packet, dt, v134.maid)
                        end
                    end
                end
            end

            debug.profileend()
        end)

        local n18 = 0
        local n19 = 0

        RunService.Heartbeat:Connect(function(_)
            UpdateCircleActions()

            local Value = TeamValue.Value
            local team = if Value == Settings.Team.Prisoner then if t3.HasEscaped then Settings.EnumTeam.Criminal else Settings.EnumTeam.Prisoner elseif Value == Settings.Team.Police then Settings.EnumTeam.Police else nil

            if GameUtil.Team ~= team then
                GameUtil.Team = team
                GameUtil.OnTeamChanged:Fire(team)
            end

            WalkSpeedFun()
            debug.profilebegin("Time/UI")

            local Time = workspace:FindFirstChild("Time")

            if Time then
                Time = Time.Value

                local v136 = Time >= 12
                local v137 = Time % 1
                local v138 = Time - v137
                local v139 = floor(floor(v137 * 60 + 0.5) / 15) * 15

                if v139 >= 60 then
                    v139 -= 60
                    v138 += 1
                end

                if v138 > 12 then
                    v138 -= 12
                end

                if v138 == 0 then
                    v138 = 12
                end

                if v138 ~= n18 or v139 ~= n19 then
                    n18 = v138
                    n19 = v139

                    local v140 = ("%d:%02d %s"):format(v138, v139, if v136 then "PM" else "AM")

                    SidebarUI.SetTime(v140)
                end
            end

            debug.profileend()
        end)

        local function InputChanged(input)
            if vehicle then
                if vehicle.Type == "Chassis" then
                    Classes.Chassis.InputChanged(input, nil)
                elseif vehicle.Type == "Heli" then
                    Classes.Heli.InputChanged(input, nil)
                elseif vehicle.Type == "Custom" and vehicle.Make == "Volt" then
                    Classes.Volt.InputChanged(input, nil)
                end
            end

            if input.UserInputType == Enum.UserInputType.MouseMovement then
                v6 = input.Position
            end
        end

        local function InputBegan2(input, gameProcessed)
            if gameProcessed then
                if input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonA then
                    if vehicle then
                        if vehicle.Type == "Chassis" then
                            Classes.Chassis.InputBegan(input)
                        elseif vehicle.Type == "Heli" then
                            Classes.Heli.InputBegan(input)
                        elseif vehicle.Type == "Custom" and vehicle.Make == "Volt" then
                            Classes.Volt.InputBegan(input)
                        end
                    end

                    if input.UserInputType == Enum.UserInputType.Keyboard
                        and input.KeyCode == Enum.KeyCode.E
                        and vehicle
                        and vehicle.Type ~= "Heli" then
                        OnJump()
                    end

                    return
                end

                if input.KeyCode ~= Enum.KeyCode.Left and input.KeyCode ~= Enum.KeyCode.Right then
                    return
                end
            end

            if vehicle then
                if vehicle.Type == "Chassis" then
                    Classes.Chassis.InputBegan(input)
                elseif vehicle.Type == "Heli" then
                    Classes.Heli.InputBegan(input)
                elseif vehicle.Type == "Custom" and vehicle.Make == "Volt" then
                    Classes.Volt.InputBegan(input)
                end
            end

            if input.UserInputType == Enum.UserInputType.Keyboard
                and input.KeyCode == Enum.KeyCode.E
                and vehicle
                and vehicle.Type ~= "Heli" then
                OnJump()
            end
        end

        local function InputEnded(input, gameProcessed)
            if gameProcessed then
                if input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonA then
                    if vehicle then
                        if vehicle.Type == "Chassis" then
                            Classes.Chassis.InputEnded(input)

                            return
                        end

                        if vehicle.Type == "Heli" then
                            Classes.Heli.InputEnded(input)

                            return
                        end

                        if vehicle.Type == "Custom" and vehicle.Make == "Volt" then
                            Classes.Volt.InputEnded(input)
                        end
                    end

                    return
                end

                if input.KeyCode ~= Enum.KeyCode.Left and input.KeyCode ~= Enum.KeyCode.Right then
                    return
                end
            end

            if vehicle then
                if vehicle.Type == "Chassis" then
                    Classes.Chassis.InputEnded(input)
                elseif vehicle.Type == "Heli" then
                    Classes.Heli.InputEnded(input)
                elseif vehicle.Type == "Custom" and vehicle.Make == "Volt" then
                    Classes.Volt.InputEnded(input)
                end
            end
        end

        UserInputService.InputBegan:connect(InputBegan2)
        UserInputService.InputEnded:connect(InputEnded)
        UserInputService.InputChanged:connect(InputChanged)

        local CircleAction2 = UI.CircleAction

        local function Action(packet, p111)
            if p111 then
                if packet.ShouldHotwire then
                    AttemptVehicleHotwire(packet.Part.Parent, true)
                elseif packet.ShouldEject then
                    local Part = packet.Part

                    ejectVehicleOccupant(Part)
                else
                    AttemptVehicleEnter(packet.Part)
                end

                return true
            end

            if packet.ShouldHotwire then
                AttemptVehicleHotwire(packet.Part.Parent)
                em.cacmb4z9({
                    Title = "Vehicle",
                    Text = "Vehicle protected. Hold to hijack."
                })
            end
        end

        local function AddedFun3(part)
            local t32 = {
                Name = "Enter",
                Timed = false,
                Duration = 1,
                Dist = 10,
                Part = part,
                ValidRoot = part.Parent,
                Callback = Action,
                IsVehicle = true
            }

            CircleAction2.Add(t32, part)
        end

        local function RemovedFun3(vehicleSeat)
            CircleAction2.Remove(vehicleSeat)
        end

        for _, vehicleSeat in next, CollectionService:GetTagged("VehicleSeat") do
            AddedFun3(vehicleSeat)
        end

        CollectionService:GetInstanceAddedSignal("VehicleSeat"):Connect(AddedFun3)
        CollectionService:GetInstanceRemovedSignal("VehicleSeat"):Connect(RemovedFun3)
    end

    do
        local CircleAction3 = UI.CircleAction

        local function UseHandcuffs(packet)
            local LocalEquipped = ItemSystem.GetLocalEquipped()

            if not LocalEquipped
                or LocalEquipped.__ClassName ~= "Handcuffs"
                or LocalEquipped.Reloading
                or TeamValue.Value ~= Settings.Team.Police then
                return
            end

            local child = Players:FindFirstChild(packet.PlayerName)

            if not child then
                return
            end

            local Value = child.TeamValue.Value

            if vehicle or Value ~= Settings.Team.Prisoner then
                return
            end

            local Character = LocalPlayer.Character

            if not Character then
                return
            end

            local Humanoid = Character:FindFirstChild("Humanoid")

            if not Humanoid or Humanoid.Health <= 0 then
                return
            end

            return finishArrestHold()
        end

        local function UsePickpocket(packet)
            local child = Players:FindFirstChild(packet.PlayerName)

            if not child then
                return
            end

            AttemptPickPocket(child)

            return true
        end

        local function UseBreakout(packet)
            local child = Players:FindFirstChild(packet.PlayerName)

            if not child then
                return
            end

            AttemptBreakout(child)

            return true
        end

        local function UseTrade(packet)
            local child = Players:FindFirstChild(packet.PlayerName)

            if not child then
                return
            end

            AttemptTrade(child)

            return true
        end

        local function Action2(packet, p112)
            if packet.ShouldArrest and not p112 then
                local child = Players:FindFirstChild(packet.PlayerName)

                if child then
                    v10 = math.random(1, 1073741824)
                    -- decoded: "zvzijm2j"
                    event:FireServer("z" .. ("ogmjizvpx5"):sub(3, 7):reverse() .. "" .. "2j", child, v10)
                end
            end

            if packet.ShouldBreakout and not p112 then
                local child = Players:FindFirstChild(packet.PlayerName)

                if child and not child:GetAttribute("SentBreakoutRequest") then
                    child:SetAttribute("SentBreakoutRequest", true)
                    -- decoded: "ofe2vnvo"
                    event:FireServer(
                        "o" .. ("nln2efwq"):sub(4, 6):reverse():reverse():reverse() .. "" .. "" .. ("uim2vnvg"):sub(5, 7):reverse():reverse():reverse() .. "" .. "o",
                        child.Name
                    )
                    task.delay(10, function()
                        child:SetAttribute("SentBreakoutRequest", nil)
                    end)
                end
            end

            if not p112 then
                return true
            end

            local v141

            if packet.ShouldArrest then
                v141 = UseHandcuffs(packet)
            elseif packet.ShouldPickpocket or packet.ShouldCrimSearch then
                local child2 = Players:FindFirstChild(packet.PlayerName)

                if not child2 then
                    v141 = nil
                else
                    AttemptPickPocket(child2)
                    v141 = true
                end
            elseif packet.ShouldBreakout then
                local child2 = Players:FindFirstChild(packet.PlayerName)

                if not child2 then
                    v141 = nil
                else
                    AttemptBreakout(child2)
                    v141 = true
                end
            end

            if packet.ShouldTrade then
                if not RunUtils.isTradeWorld() and v141 then
                    return v141
                end

                local child2 = Players:FindFirstChild(packet.PlayerName)

                if not child2 then
                    return nil
                end

                AttemptTrade(child2)
                v141 = true
            end

            return v141
        end

        local function AddedFun4(validRoot)
            if validRoot ~= LocalPlayer.Character then
                local t33 = {
                    Name = "Player",
                    Timed = true,
                    Duration = 0.5,
                    Dist = 15,
                    Priority = 2,
                    Part = validRoot:WaitForChild("UpperTorso", 3),
                    ValidRoot = validRoot,
                    Callback = Action2,
                    PlayerName = validRoot.Name,
                    IsPlayer = true
                }

                CircleAction3.Add(t33, validRoot)
            end
        end

        local function RemovedFun4(p113)
            if p113 ~= LocalPlayer.Character then
                CircleAction3.Remove(p113)
            end
        end

        local function onCharacterAdded(character)
            AddedFun4(character.obj)
            character.maid:GiveTask(function()
                local obj = character.obj

                if obj ~= LocalPlayer.Character then
                    CircleAction3.Remove(obj)
                end
            end)
        end

        for _, character in CharacterBinder:GetAll() do
            onCharacterAdded(character)
        end

        CharacterBinder:GetClassAddedSignal():Connect(onCharacterAdded)

        local CircleAction4 = UI.CircleAction

        local function Action3(packet, p114)
            local PartParent = packet.Part.Parent

            if p114 then
                -- decoded: "yrmrto0k"
                event:FireServer(
                    "y" .. ("c1cmrizx"):sub(4, 5):reverse():reverse():reverse() .. "" .. "" .. ("lra1q"):sub(2, 2):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("t6kottf"):sub(4, 5):reverse():reverse():reverse() .. "" .. "0k",
                    PartParent
                )

                return true
            end
        end

        local GunShopUtils = require(ReplicatedStorage.Game.GunShop.GunShopUtils)

        local function AddedFun5(part)
            local Parent = part.Parent
            local t34 = {
                Timed = true,
                Duration = 0.5,
                Dist = 5,
                Part = part,
                ValidRoot = Parent,
                Name = ("Pick up %s"):format(GunShopUtils.getTranslatedTitleFromName(Parent.Name)),
                Callback = Action3
            }

            CircleAction4.Add(t34, part)
        end

        isStudio = require(ReplicatedStorage.Game.ItemSystem.ItemDropConsts)
        _ = isStudio.DROPPED_ITEM_TAG

        for _, part in next, CollectionService:GetTagged(_) do
            AddedFun5(part)
        end

        CollectionService:GetInstanceAddedSignal(isStudio.DROPPED_ITEM_TAG):Connect(AddedFun5)
        CollectionService:GetInstanceRemovedSignal(isStudio.DROPPED_ITEM_TAG):Connect(CircleAction4.Remove)

        local lastTime6 = tick()

        local function onJumpDebounce()
            local now = tick()

            if now - lastTime6 < 0.1 then
                return false
            end

            lastTime6 = now
            OnJump()
        end

        require(ReplicatedStorage.Game.DefaultActions).onJumpPressed:Connect(onJumpDebounce)

        local function CharacterDied()
            Falling.StartRagdolling(10)
        end

        local function CharacterAdded(character)
            local Humanoid = character:WaitForChild("Humanoid")
            local connection

            connection = Humanoid.Died:Connect(function()
                connection:Disconnect()
                Falling.StartRagdolling(10)
            end)
        end

        LocalPlayer.CharacterAdded:Connect(CharacterAdded)

        local BindableEvent = Instance.new("BindableEvent")

        BindableEvent.Event:connect(function()
            event:FireServer("egw9kvkb")
        end)
        delay(2, function()
            local ok, result = pcall(function()
                StarterGui:SetCore("ResetButtonCallback", BindableEvent)
            end)

            if not ok then
                print("MANUAL RESET ERROR")
                print(result)
            end
        end)
        isStudio = Instance.new("Part")
        isStudio.Anchored = true
        isStudio.Transparency = 1
        isStudio.CanCollide = false
        isStudio.Size = Vector3.new(1, 1, 1)
        isStudio.Archivable = false
        isStudio.Parent = workspace

        local function c()
            while true do
            end
        end

        isStudio:GetPropertyChangedSignal("Archivable"):connect(c)
        delay(10, function()
            local KreeksTimeMachine = workspace:FindFirstChild("KreeksTimeMachine")

            if KreeksTimeMachine and LocalPlayer.UserId == 140258990 then
                KreeksTimeMachine:Destroy()
            end
        end)
    end

    do
        local v142 = false
        local connection2
        local n21 = 0
        local n22 = 0
        local v143 = false

        local function CharacterAdded2(character)
            local Humanoid = character:WaitForChild("Humanoid", 1)

            if not Humanoid or not character:WaitForChild("HumanoidRootPart", 1) then
                return
            end

            v143 = false
            n22 = Math.TimeAccumAdd(n22, 2)

            if connection2 then
                connection2:Disconnect()
                connection2 = nil
            end

            connection2 = Humanoid.StateChanged:Connect(function(_, humanoidStateType)
                if humanoidStateType == Enum.HumanoidStateType.StrafingNoPhysics then
                    n21 = Math.TimeAccumAdd(n21, 1)

                    if Math.TimeAccumDiff(n21) > 10 then
                        n21 = 0

                        if v142 then
                            return
                        end

                        v142 = true
                        -- decoded: "el83a1ay"
                        EventFireServer(
                            "e" .. ("ceexlbr"):sub(5, 5):reverse():reverse():reverse() .. "" .. "" .. ("g38s5"):sub(2, 3):reverse():reverse():reverse() .. "" .. "" .. ("rkc0ag1w"):sub(5, 5):reverse():reverse():reverse() .. "" .. "" .. ("xa1v"):sub(2, 3):reverse() .. "" .. "y",
                            "NoClip StrafingNoPhysics",
                            false
                        )
                    end
                end
            end)
        end

        if LocalPlayer.Character then
            CharacterAdded2(LocalPlayer.Character)
        end

        LocalPlayer.CharacterAdded:Connect(CharacterAdded2)
        spawn(function()
            local ok, result = pcall(function()
                LocalPlayer:WaitForChild("Backpack", 20).ChildAdded:Connect(function(child)
                    if child:IsA("BackpackItem") then
                        if v142 then
                            return
                        end

                        v142 = true
                        -- decoded: "el83a1ay"
                        EventFireServer(
                            "e" .. ("bepj38lwtji"):sub(5, 7):reverse() .. "" .. "" .. ("bzaac8"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("a1et"):sub(2, 2):reverse() .. "" .. "ay",
                            "BackpackTool",
                            false
                        )
                    end
                end)
            end)

            if not ok then
                warn("BACKPACK FAIL", result)
            end
        end)
        isStudio = { "B", "o", "d", "y", "P", "o", "s", "i", "t", "i", "o", "n" }
        isStudio = { "B", "o", "d", "y", "G", "y", "r", "o" }
        isStudio = Instance.new("Model").FindFirstChildWhichIsA

        local _xpcall = xpcall
        local seen = {}

        local function CheatCheck()
            if v142 then
                return
            end

            local Character = LocalPlayer.Character

            if not Character then
                return
            end

            local Humanoid = Character:FindFirstChild("Humanoid")

            if not Humanoid then
                return
            end

            if Humanoid.Health <= 0.001 then
                if not v143 then
                    n22 = Math.TimeAccumAdd(n22, 3)
                end

                v143 = true

                return
            end

            local v144 = false
            local v145

            if Humanoid.JumpPower > 60 then
                v144 = true
                v145 = "JumpPower"
            end

            local t35 = {
                { "MainNitro", PlayerGui:FindFirstChild("Nitro"), "Inf Nitro" },
                { "ProductNitro", productGui:FindFirstChild("Nitro"), "Inf Nitro" }
            }

            for _, value in next, t35 do
                local v147 = value[1]
                local v148 = value[2]
                local v149 = value[3]

                if v148 then
                    seen[v147] = true
                elseif seen[v147] then
                    v144 = true
                    v145 = v149
                end
            end

            local t36 = { "Workspace", "Players", "ReplicatedStorage" }

            for _, value in next, t36 do
                if game:GetService(value).Name ~= value then
                    seen[value] = true
                elseif seen[value] then
                    v144 = true
                    v145 = "Renamed Service"
                end
            end

            local success = pcall(function()
            end)

            if not RunService:IsStudio() and success then
                v144 = true
                v145 = "game.GetObjects"
            end

            if _G.antiarrest ~= nil then
                v144 = true
                v145 = "_G.antiarrest"
            end

            if xpcall ~= _xpcall then
                v144 = true
                v145 = "Xpcall pointer changed"
            end

            local v146 = false

            xpcall(function()
                return game[{}]
            end, function()
                v146 = true
            end)

            if not v146 then
                v144 = true
                v145 = "VisDetect"
            end

            if debug.getupvalues then
                v144 = true
                v145 = "Getupvalues"
            end

            if v144 then
                v142 = true
                -- decoded: "el83a1ay"
                EventFireServer(
                    "e" .. ("mqzlxl8t"):sub(4, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("uxgm8n"):sub(5, 5):reverse() .. "" .. "" .. ("pa1a3r"):sub(2, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "y",
                    v145,
                    false
                )
            end
        end

        ThreadLoopAdd(1, function()
            if not pcall(CheatCheck) then
                v142 = true
                -- decoded: "el83a1ay"
                EventFireServer(
                    "e" .. ("g28lv"):sub(3, 4):reverse() .. "" .. "" .. ("rfa3rq"):sub(3, 4):reverse():reverse():reverse() .. "" .. "1ay",
                    "FailedPcall",
                    false
                )
            end
        end)
        require(ReplicatedStorage.App.ImportantLocationMarkerSystem).init()
    end
end
